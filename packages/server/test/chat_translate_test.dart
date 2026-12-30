import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:core_models/core_models.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:server/src/chat_translate.dart';
import 'package:server/src/state_store.dart';
import 'package:test/test.dart';

/// DB 흉내 — 번역 표 · 하루 글자 수.
class _Store extends StateStore {
  _Store(this.bodies) : super(supabaseUrl: 'http://x', serviceRoleKey: 'k');

  final Map<int, String> bodies;

  /// 길드 글 번호 → 길드(없으면 전체 글).
  final guildOf = <int, String>{};
  final saved = <String, String>{};
  int used = 0;
  bool broken = false;
  bool saveFails = false;

  @override
  Future<Map<int, String>> chatBodies(
    List<int> ids, {
    required DateTime since,
    String? guildId,
  }) async => {
    for (final id in ids)
      if (guildOf[id] == guildId) id: ?bodies[id],
  };

  @override
  Future<Map<int, String>> chatTranslations(
    List<int> ids,
    String lang, {
    String? guildId,
  }) async => {
    for (final id in ids)
      if (guildOf[id] == guildId) id: ?saved['$lang:$id'],
  };

  @override
  Future<bool> reserveTranslateChars(String day, int chars, int max) async {
    if (broken) throw StateStoreException('표 없음');
    if (used + chars > max) return false;
    used += chars;
    return true;
  }

  @override
  Future<void> saveChatTranslations(Map<int, String> rows, String lang) async {
    if (saveFails) throw StateStoreException('저장 실패');
    rows.forEach((id, b) => saved['$lang:$id'] = b);
  }
}

void main() {
  late List<List<String>> calls;
  setUp(() => calls = []);

  ChatTranslator make(
    _Store store, {
    int max = 100,
    TranslateTexts? translate,
  }) => ChatTranslator(
    store: store,
    rules: ChatRules(translateDailyChars: max, bannedWords: const ['나쁜말']),
    now: () => DateTime.utc(2026, 12, 29),
    translate:
        translate ??
        (texts, lang, source) async {
          calls.add(texts);
          return [for (final t in texts) '$lang<$t>'];
        },
  );

  test('다른 언어 글만 한 번 번역하고 저장본을 다시 쓴다', () async {
    final store = _Store({1: '안녕하세요', 2: 'こんにちは', 3: 'ㅋㅋㅋ', 4: '나쁜말입니다'});
    final t = make(store);
    expect(await t.translate([1, 2, 3, 4, 9], 'ja'), {1: 'ja<안녕하세요>'});
    expect(store.used, 5);
    expect(await t.translate([1], 'ja'), {1: 'ja<안녕하세요>'});
    expect(calls, [
      ['안녕하세요'],
    ]);
  });

  test('길드 글은 그 길드로 물을 때만 — 저장된 번역도 남에게 안 준다', () async {
    final store = _Store({1: '안녕하세요', 2: '반갑습니다'})..guildOf[1] = 'g1';
    final t = make(store);
    expect(await t.translate([1, 2], 'ja'), {2: 'ja<반갑습니다>'});
    expect(await t.translate([1, 2], 'ja', guildId: 'g1'), {1: 'ja<안녕하세요>'});
    expect(await t.translate([1], 'ja', guildId: 'g2'), isEmpty);
    expect(await t.translate([1], 'ja'), isEmpty);
    // 같은 순간에 물어도 남의 결과를 나눠 받지 않는다.
    final all = await Future.wait([
      t.translate([1], 'en', guildId: 'g1'),
      t.translate([1], 'en'),
    ]);
    expect(all, [
      {1: 'en<안녕하세요>'},
      isEmpty,
    ]);
  });

  test('운영자용 한국어 번역 — 길드 글까지, 50개가 넘어도 모두', () async {
    final store = _Store({for (var i = 1; i <= 120; i++) i: 'こんにちは'})
      ..guildOf[1] = 'g1';
    final out = await make(store, max: 10000).koreanFor([
      for (var i = 1; i <= 120; i++) {'id': i, 'guild_id': store.guildOf[i]},
    ]);
    expect(out, hasLength(120));
    expect(out[1], 'ko<こんにちは>');
  });

  test('DB 에 묻는 범위 — 전체는 is.null · 길드는 eq', () async {
    final asked = <Uri>[];
    final store = StateStore(
      supabaseUrl: 'http://x',
      serviceRoleKey: 'k',
      client: MockClient((req) async {
        asked.add(req.url);
        return http.Response('[]', 200);
      }),
    );
    for (final g in [null, 'g1']) {
      await store.chatTranslations([1], 'ja', guildId: g);
      await store.chatBodies([1], since: DateTime.utc(2026), guildId: g);
    }
    expect(
      [
        for (final u in asked)
          u.queryParameters['chat_messages.guild_id'] ??
              u.queryParameters['guild_id'],
      ],
      ['is.null', 'is.null', 'eq.g1', 'eq.g1'],
    );
  });

  test('여럿이 같은 순간에 물어도 번역은 한 번', () async {
    final store = _Store({1: '안녕하세요'});
    final t = make(store);
    final all = await Future.wait([
      for (var i = 0; i < 20; i++) t.translate([1], 'en'),
    ]);
    expect(all.every((m) => m[1] == 'en<안녕하세요>'), isTrue);
    expect(calls.length, 1);
    expect(store.used, 5);
  });

  test('하루 상한을 넘으면 번역을 부르지 않는다 · 0 이면 꺼짐', () async {
    final store = _Store({1: '안녕하세요', 2: '반갑습니다'});
    final t = make(store, max: 7);
    expect(await t.translate([1], 'ja'), hasLength(1));
    expect(await t.translate([2], 'ja'), isEmpty);
    expect(calls.length, 1);
    expect(await make(store, max: 0).translate([2], 'ja'), isEmpty);
    expect(await t.translate([2], 'fr'), isEmpty);
  });

  test('한도를 확인하지 못하면 번역하지 않는다(SQL 전 · DB 오류)', () async {
    final store = _Store({1: '안녕하세요'})..broken = true;
    expect(await make(store).translate([1], 'ja'), isEmpty);
    expect(calls, isEmpty);
  });

  test('번역이 실패하면 빈 결과 · 저장만 실패하면 번역은 보여 준다', () async {
    final store = _Store({1: '안녕하세요'})..saveFails = true;
    expect(
      await make(
        store,
        translate: (_, _, _) async => throw StateError('x'),
      ).translate([1], 'ja'),
      isEmpty,
    );
    expect(await make(store).translate([1], 'ja'), hasLength(1));
  });

  test('곤충 이름은 게임 속 이름으로 바꿔 보내고 원래 언어를 알려 준다', () async {
    final raw =
        jsonDecode(File('../app/assets/data/species.json').readAsStringSync())
            as Map<String, dynamic>;
    final names = [
      for (final s in raw['species'] as List)
        LocalizedText.fromJson(
          (s as Map<String, dynamic>)['name'] as Map<String, dynamic>,
        ),
    ];
    Future<String?> sent(String body, String lang) async {
      final out = await ChatTranslator(
        store: _Store({1: body}),
        rules: const ChatRules(translateDailyChars: 1000),
        names: names,
        now: () => DateTime.utc(2026, 12, 29),
        translate: (texts, _, source) async => ['$source:${texts.single}'],
      ).translate([1], lang);
      return out[1];
    }

    expect(await sent('왕사슴벌레가 장수풍뎅이 이겼어', 'ja'), 'ko:オオクワガタ가 カブトムシ 이겼어');
    expect(await sent('전설장수풍뎅이 떴다', 'en'), 'ko:전설Rhinoceros Beetle 떴다');
    expect(await sent('カブトムシの伝説が出ました', 'ko'), 'ja:장수풍뎅이の伝説が出ました');
    expect(
      await sent('My giant stag beetle won again', 'ko'),
      'en:My 왕사슴벌레 won again',
    );
    expect(await sent('여치 잡았어요', 'ja'), 'ko:キリギリス 잡았어요');
    expect(await sent('자꾸 보여치고 싶다', 'ja'), 'ko:자꾸 보여치고 싶다');
    expect(await sent('Привет всем', 'ko'), 'null:Привет всем');
  });

  test('구글 번역 요청·응답 모양', () async {
    final g = GoogleTranslate(
      client: MockClient((req) async {
        if (req.url.host == 'metadata.google.internal') {
          expect(req.headers['Metadata-Flavor'], 'Google');
          return http.Response(jsonEncode({'access_token': 'tok'}), 200);
        }
        expect(req.headers['Authorization'], 'Bearer tok');
        expect(jsonDecode(req.body), {
          'q': ['안녕'],
          'source': 'ko',
          'target': 'ja',
          'format': 'text',
        });
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'data': {
                'translations': [
                  {'translatedText': 'こんにちは', 'detectedSourceLanguage': 'ko'},
                ],
              },
            }),
          ),
          200,
        );
      }),
    );
    expect(await g(['안녕'], 'ja', 'ko'), ['こんにちは']);
  });
}
