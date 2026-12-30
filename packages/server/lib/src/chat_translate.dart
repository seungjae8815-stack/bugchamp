import 'dart:convert';
import 'dart:io' show stderr;

import 'package:core_models/core_models.dart';
import 'package:http/http.dart' as http;

import 'state_store.dart';

/// 글 여러 개를 [lang] 으로 번역한다. [source] = 원래 언어(null 이면 알아서 판정). 결과는 같은 순서·같은 개수.
typedef TranslateTexts =
    Future<List<String>> Function(
      List<String> texts,
      String lang,
      String? source,
    );

/// 전체·길드 채팅 번역(2026-12-29 사장님) — 글마다 언어당 한 번만 번역해 저장하고, 하루 글자 수를 무료 한도 안으로 묶는다.
///
/// 한도 확인을 못 하거나(SQL 미적용 · DB 오류) 번역이 실패하면 빈 결과 — 앱은 원문을 보여 준다.
class ChatTranslator {
  ChatTranslator({
    required this.store,
    required this.rules,
    required this.now,
    this.names = const [],
    TranslateTexts? translate,
  }) : _translate = translate ?? GoogleTranslate().call;

  final StateStore store;
  final ChatRules rules;
  final DateTime Function() now;

  /// 곤충 이름(ko·en·ja) — 번역기가 엉뚱하게 옮겨서(장수풍뎅이 → 長寿スカラ) 번역 전에 게임 속 이름으로 바꿔 넣는다.
  final List<LocalizedText> names;
  final TranslateTexts _translate;

  static const langs = {'ko', 'en', 'ja'};
  static const maxIds = 50;

  /// 새 글은 보고 있던 모두가 같은 순간에 요청한다 — 번역 중인 글은 그 결과를 나눠 쓴다.
  /// shortcut: 인스턴스마다 따로라 서버가 여럿이면 같은 글을 겹쳐 번역할 수 있다(하루 상한은 DB 가 지킨다).
  final _running = <String, Future<Map<int, String>>>{};

  /// [guildId] = 이 길드의 글만(부르는 쪽이 구성원인지 확인한 길드), null = 전체 채팅 글만.
  Future<Map<int, String>> translate(
    Iterable<int> ids,
    String lang, {
    String? guildId,
  }) async {
    String key(int id) => '$lang:${guildId ?? ''}:$id';
    final want = ids.toSet().take(maxIds).toList();
    if (want.isEmpty ||
        rules.translateDailyChars <= 0 ||
        !langs.contains(lang)) {
      return const {};
    }
    final waits = <Future<Map<int, String>>>{};
    final fresh = <int>[];
    for (final id in want) {
      final f = _running[key(id)];
      f == null ? fresh.add(id) : waits.add(f);
    }
    if (fresh.isNotEmpty) {
      final f = _run(fresh, lang, guildId);
      for (final id in fresh) {
        _running[key(id)] = f;
      }
      waits.add(
        f.whenComplete(() {
          for (final id in fresh) {
            _running.remove(key(id));
          }
        }),
      );
    }
    final all = {for (final m in await Future.wait(waits)) ...m};
    return {for (final id in want) id: ?all[id]};
  }

  /// 운영자용 한국어 번역(텔레그램 `/chat`·채팅 요약) — [rows] 는 `id`·`guild_id`. 길드 글도 번역하므로 유저에게 열지 않는다.
  Future<Map<int, String>> koreanFor(Iterable<Map> rows) async {
    final byGuild = <String?, List<int>>{};
    for (final r in rows) {
      (byGuild[r['guild_id'] as String?] ??= []).add((r['id'] as num).toInt());
    }
    final out = <int, String>{};
    for (final MapEntry(key: guildId, value: ids) in byGuild.entries) {
      for (var i = 0; i < ids.length; i += maxIds) {
        out.addAll(
          await translate(ids.skip(i).take(maxIds), 'ko', guildId: guildId),
        );
      }
    }
    return out;
  }

  Future<Map<int, String>> _run(
    List<int> ids,
    String lang,
    String? guildId,
  ) async {
    var out = <int, String>{};
    try {
      out = await store.chatTranslations(ids, lang, guildId: guildId);
      final left = [
        for (final id in ids)
          if (!out.containsKey(id)) id,
      ];
      if (left.isEmpty) return out;
      final t = now().toUtc();
      final bodies = await store.chatBodies(
        left,
        guildId: guildId,
        since: t.subtract(const Duration(days: 7)),
      );
      bodies.removeWhere(
        (_, b) => !chatNeedsTranslation(b, lang) || rules.hasBannedWord(b),
      );
      if (bodies.isEmpty) return out;
      // 이름을 바꾸면 글자 종류가 섞여 번역기가 언어를 잘못 안다 — 원래 언어는 바꾸기 전 글로 정해 함께 보낸다.
      final groups = <String?, Map<int, String>>{};
      bodies.updateAll((id, b) {
        final source = chatLanguageOf(b);
        final text = _withNames(b, source, lang);
        (groups[source] ??= {})[id] = text;
        return text;
      });
      final chars = bodies.values.fold(0, (n, b) => n + b.length);
      // 번역을 부르기 **전에** 잡는다 — 실패해도 돌려놓지 않는다(요금이 나왔는지 알 수 없다).
      if (!await store.reserveTranslateChars(
        t.toIso8601String().substring(0, 10),
        chars,
        rules.translateDailyChars,
      )) {
        return out;
      }
      for (final g in groups.entries) {
        final texts = await _translate(g.value.values.toList(), lang, g.key);
        if (texts.length != g.value.length) continue;
        final done = Map.fromIterables(g.value.keys, texts);
        out = {...out, ...done};
        await store.saveChatTranslations(done, lang);
      }
    } catch (e) {
      stderr.writeln('[chat-translate] $e');
    }
    return out;
  }

  /// 원래 언어마다 이름을 찾는 식(긴 이름 먼저 — 왕사슴벌레를 "왕" + 사슴벌레로 자르지 않게).
  late final _nameFinder = {
    for (final source in langs)
      if (names.isNotEmpty)
        source: RegExp(
          (names.map((n) => n.resolve(source)).toList()
                ..sort((a, b) => b.length.compareTo(a.length)))
              .map((n) {
                final p = RegExp.escape(n);
                if (source == 'en') return '\\b$p\\b';
                // 두 글자 이름(여치)은 다른 낱말 속에서도 나온다("보여치고") — 앞이 한글이면 이름이 아니다.
                return n.length <= 2 ? '(?<![가-힣])$p' : p;
              })
              .join('|'),
          caseSensitive: false,
        ),
  };

  String _withNames(String text, String? source, String lang) {
    final finder = _nameFinder[source];
    if (finder == null) return text;
    return text.replaceAllMapped(finder, (m) {
      final hit = m[0]!.toLowerCase();
      return names
          .firstWhere((n) => n.resolve(source!).toLowerCase() == hit)
          .resolve(lang);
    });
  }
}

/// 구글 Cloud Translation(Basic v2). 열쇠를 따로 두지 않고 Cloud Run 서비스 계정 토큰을 쓴다.
class GoogleTranslate {
  GoogleTranslate({http.Client? client}) : _http = client ?? http.Client();

  final http.Client _http;
  static const _timeout = Duration(seconds: 8);

  Future<List<String>> call(
    List<String> texts,
    String lang,
    String? source,
  ) async {
    final tokenRes = await _http
        .get(
          Uri.parse(
            'http://metadata.google.internal/computeMetadata/v1/instance/'
            'service-accounts/default/token',
          ),
          headers: {'Metadata-Flavor': 'Google'},
        )
        .timeout(_timeout);
    if (tokenRes.statusCode != 200) {
      throw StateError('토큰 실패: ${tokenRes.statusCode}');
    }
    final token = (jsonDecode(tokenRes.body) as Map)['access_token'];
    final res = await _http
        .post(
          Uri.parse('https://translation.googleapis.com/language/translate/v2'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'q': texts,
            'source': ?source,
            'target': lang,
            'format': 'text',
          }),
        )
        .timeout(_timeout);
    if (res.statusCode != 200) {
      throw StateError('번역 실패: ${res.statusCode} ${res.body}');
    }
    final data = (jsonDecode(utf8.decode(res.bodyBytes)) as Map)['data'] as Map;
    return [
      for (final t in data['translations'] as List)
        '${(t as Map)['translatedText']}',
    ];
  }
}
