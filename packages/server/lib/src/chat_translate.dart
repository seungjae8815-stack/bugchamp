import 'dart:convert';
import 'dart:io' show stderr;

import 'package:core_models/core_models.dart';
import 'package:http/http.dart' as http;

import 'state_store.dart';

/// 글 여러 개를 [lang] 으로 번역한다. 결과는 같은 순서·같은 개수.
typedef TranslateTexts =
    Future<List<String>> Function(List<String> texts, String lang);

/// 전체 채팅 번역(2026-12-29 사장님) — 글마다 언어당 한 번만 번역해 저장하고, 하루 글자 수를 무료 한도 안으로 묶는다.
///
/// 한도 확인을 못 하거나(SQL 미적용 · DB 오류) 번역이 실패하면 빈 결과 — 앱은 원문을 보여 준다.
class ChatTranslator {
  ChatTranslator({
    required this.store,
    required this.rules,
    required this.now,
    TranslateTexts? translate,
  }) : _translate = translate ?? GoogleTranslate().call;

  final StateStore store;
  final ChatRules rules;
  final DateTime Function() now;
  final TranslateTexts _translate;

  static const langs = {'ko', 'en', 'ja'};
  static const maxIds = 50;

  /// 새 글은 보고 있던 모두가 같은 순간에 요청한다 — 번역 중인 글은 그 결과를 나눠 쓴다.
  /// shortcut: 인스턴스마다 따로라 서버가 여럿이면 같은 글을 겹쳐 번역할 수 있다(하루 상한은 DB 가 지킨다).
  final _running = <String, Future<Map<int, String>>>{};

  Future<Map<int, String>> translate(Iterable<int> ids, String lang) async {
    final want = ids.toSet().take(maxIds).toList();
    if (want.isEmpty ||
        rules.translateDailyChars <= 0 ||
        !langs.contains(lang)) {
      return const {};
    }
    final waits = <Future<Map<int, String>>>{};
    final fresh = <int>[];
    for (final id in want) {
      final f = _running['$lang:$id'];
      f == null ? fresh.add(id) : waits.add(f);
    }
    if (fresh.isNotEmpty) {
      final f = _run(fresh, lang);
      for (final id in fresh) {
        _running['$lang:$id'] = f;
      }
      waits.add(
        f.whenComplete(() {
          for (final id in fresh) {
            _running.remove('$lang:$id');
          }
        }),
      );
    }
    final all = {for (final m in await Future.wait(waits)) ...m};
    return {for (final id in want) id: ?all[id]};
  }

  Future<Map<int, String>> _run(List<int> ids, String lang) async {
    var out = <int, String>{};
    try {
      out = await store.chatTranslations(ids, lang);
      final left = [
        for (final id in ids)
          if (!out.containsKey(id)) id,
      ];
      if (left.isEmpty) return out;
      final t = now().toUtc();
      final bodies = await store.publicChatBodies(
        left,
        since: t.subtract(const Duration(days: 7)),
      );
      bodies.removeWhere(
        (_, b) => !chatNeedsTranslation(b, lang) || rules.hasBannedWord(b),
      );
      if (bodies.isEmpty) return out;
      final chars = bodies.values.fold(0, (n, b) => n + b.length);
      // 번역을 부르기 **전에** 잡는다 — 실패해도 돌려놓지 않는다(요금이 나왔는지 알 수 없다).
      if (!await store.reserveTranslateChars(
        t.toIso8601String().substring(0, 10),
        chars,
        rules.translateDailyChars,
      )) {
        return out;
      }
      final texts = await _translate(bodies.values.toList(), lang);
      if (texts.length != bodies.length) return out;
      final done = Map.fromIterables(bodies.keys, texts);
      out = {...out, ...done};
      await store.saveChatTranslations(done, lang);
    } catch (e) {
      stderr.writeln('[chat-translate] $e');
    }
    return out;
  }
}

/// 구글 Cloud Translation(Basic v2). 열쇠를 따로 두지 않고 Cloud Run 서비스 계정 토큰을 쓴다.
class GoogleTranslate {
  GoogleTranslate({http.Client? client}) : _http = client ?? http.Client();

  final http.Client _http;
  static const _timeout = Duration(seconds: 8);

  Future<List<String>> call(List<String> texts, String lang) async {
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
          body: jsonEncode({'q': texts, 'target': lang, 'format': 'text'}),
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
