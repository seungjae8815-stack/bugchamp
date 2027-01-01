import 'dart:convert';
import 'dart:io';

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:http/http.dart' as http;
import 'package:server/src/actions.dart';
import 'package:server/src/app.dart';
import 'package:server/src/game_config.dart';
import 'package:server/src/guild_gift_store.dart';
import 'package:server/src/guild_mission_store.dart';
import 'package:server/src/guild_store.dart';
import 'package:server/src/state_store.dart';
import 'package:server/src/support.dart';
import 'package:server/src/verifier.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

import 'auth_test.dart' show makeToken, signingKey, verifierFor;

const _url = 'https://proj.supabase.co';
final _t = DateTime.utc(2026, 7, 20, 12);

/// Supabase REST 를 흉내내는 가짜 — saves 읽기/쓰기와 defenders 읽기를 지원.
class _Fake extends http.BaseClient {
  _Fake(
    this.saves, {
    this.defenders = const {},
    this.notices = const [],
    this.mail = const [],
    this.codes = const [],
    this.rpc = const {},
  });

  final Map<String, Map<String, dynamic>> saves;

  /// RPC 이름 → 돌려줄 JSON(결투 리그 순위 등). 없는 RPC 는 예전처럼 행 삽입으로 다룬다.
  final Map<String, Object?> rpc;
  final Map<String, List<Map<String, dynamic>>> defenders;

  /// 공지·우편·선물코드 테이블(운영이 SQL 로 넣는 행들).
  final List<Map<String, dynamic>> notices;
  final List<Map<String, dynamic>> mail;
  final List<Map<String, dynamic>> codes;

  /// 최근 채팅(운영 모더레이션 목록).
  final List<Map<String, dynamic>> chat = const [];

  /// 운영 패널이 지운 행(URL 그대로).
  final List<String> deleted = [];

  /// ops_settings(텔레그램 확인 대기·채팅 요약 기준).
  final Map<String, String> settings = {};

  /// 이미 처리된 1회성 행 — 기본키 중복(409)을 흉내낸다.
  final Set<String> claimedMail = {};
  final Set<String> redeemedCodes = {};

  /// 마지막으로 저장된 행 — "세이브를 건드렸는가"를 확인하는 데 쓴다.
  Map<String, dynamic>? lastSaved;

  /// 수동 전투 세션 — 수와 수 사이에 살아남아야 한다.
  Map<String, Map<String, dynamic>> sessions = {};
  final List<(String, Object?)> patched = [];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final path = request.url.path;
    if (request.method == 'PATCH') {
      final body = jsonDecode(await request.finalize().bytesToString());
      patched.add((request.url.toString(), body));
      if (path.contains('/battle_sessions')) {
        // 조건부 마감 — 아직 안 끝난 행만 바꾸고, 바꾼 행을 돌려준다.
        final row =
            sessions[request.url.queryParameters['id']?.replaceFirst(
              'eq.',
              '',
            )];
        final flag = request.url.query.contains('used') ? 'used' : 'finished';
        final hit = row != null && (row['data'] as Map)[flag] == false;
        if (hit) row['data'] = (body as Map)['data'];
        return http.StreamedResponse(
          Stream.value(
            utf8.encode(
              jsonEncode([
                if (hit) {'id': row['id']},
              ]),
            ),
          ),
          200,
        );
      }
      return http.StreamedResponse(Stream.value(utf8.encode('')), 204);
    }
    if (request.method == 'DELETE') {
      if (path.contains('/ops_settings')) {
        settings.remove(
          request.url.queryParameters['key']?.replaceFirst('eq.', ''),
        );
      }
      deleted.add(request.url.toString());
      return http.StreamedResponse(Stream.value(utf8.encode('')), 204);
    }
    if (request.method == 'POST') {
      final raw = await request.finalize().bytesToString();
      if (path.contains('/rpc/bump_gift_code')) {
        return http.StreamedResponse(Stream.value(utf8.encode('null')), 200);
      }
      for (final e in rpc.entries) {
        if (path.endsWith('/rpc/${e.key}')) {
          return http.StreamedResponse(
            Stream.value(utf8.encode(jsonEncode(e.value))),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
      }
      final row = (jsonDecode(raw) as List).first as Map<String, dynamic>;
      // 1회성 삽입: 이미 있으면 409(기본키 충돌) — 서버가 이걸로 중복을 막는다.
      if (path.contains('/mail_claims')) {
        final key = '${row['mail_id']}|${row['user_id']}';
        final fresh = claimedMail.add(key);
        return http.StreamedResponse(
          Stream.value(utf8.encode('')),
          fresh ? 201 : 409,
        );
      }
      if (path.contains('/code_redemptions')) {
        final key = '${row['code']}|${row['user_id']}';
        final fresh = redeemedCodes.add(key);
        return http.StreamedResponse(
          Stream.value(utf8.encode('')),
          fresh ? 201 : 409,
        );
      }
      if (path.contains('/ops_settings')) {
        settings['${row['key']}'] = '${row['value']}';
        return http.StreamedResponse(Stream.value(utf8.encode('')), 201);
      }
      if (path.contains('/battle_sessions')) {
        sessions[row['id'].toString()] = row;
      } else {
        lastSaved = row;
      }
      return http.StreamedResponse(Stream.value(utf8.encode('[]')), 201);
    }
    final id = request.url.queryParameters['id']?.replaceFirst('eq.', '');
    final Object body;
    if (path.contains('/ops_settings')) {
      final k = request.url.queryParameters['key']?.replaceFirst('eq.', '');
      final v = settings[k];
      body = v == null
          ? []
          : [
              {'value': v},
            ];
    } else if (path.contains('/chat_messages')) {
      body = chat;
    } else if (path.contains('/notices')) {
      body = notices;
    } else if (path.contains('/user_mail')) {
      body = mail;
    } else if (path.contains('/mail_claims')) {
      final uid = request.url.queryParameters['user_id']?.replaceFirst(
        'eq.',
        '',
      );
      body = [
        for (final k in claimedMail)
          if (k.endsWith('|$uid')) {'mail_id': k.split('|').first},
      ];
    } else if (path.contains('/gift_codes')) {
      final want = request.url.queryParameters['code']?.replaceFirst('eq.', '');
      body = [
        for (final c in codes)
          if (c['code'] == want) c,
      ];
    } else if (path.contains('/battle_sessions')) {
      final row = sessions[id];
      body = row == null ? [] : [row];
    } else if (path.contains('/defenders')) {
      final team = defenders[id];
      body = team == null
          ? []
          : [
              {'team': team},
            ];
    } else {
      final data = saves[id];
      body = data == null
          ? []
          : [
              {'data': data},
            ];
    }
    return http.StreamedResponse(
      Stream.value(utf8.encode(jsonEncode(body))),
      200,
      headers: {'content-type': 'application/json'},
    );
  }
}

Map<String, dynamic> _readJson(String name) =>
    jsonDecode(File('../app/assets/data/$name').readAsStringSync())
        as Map<String, dynamic>;

/// 다른 유저의 토큰 클레임.
Map<String, dynamic> _claimsFor(String sub) => {
  'sub': sub,
  'iss': '$_url/auth/v1',
  'exp':
      DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/
      1000,
};

/// 방어팀 1마리 스냅샷.
Map<String, dynamic> _defender({
  double hp = 100,
  double atk = 10,
  double def = 10,
  double spd = 10,
}) => {
  'sp': 'a',
  'el': 'fire',
  'tm': 'aggressive',
  'hp': hp,
  'atk': atk,
  'def': def,
  'spd': spd,
};

void main() {
  final species = Species.fromJson({
    'id': 'a',
    'name': {'ko': '테스트벌레', 'en': 'T', 'ja': 'T'},
    'grade': 'common',
    'specialty': 'strike',
    'baseStats': {'hp': 100, 'atk': 40, 'def': 30, 'spd': 20},
    'sizeMinMm': 20,
    'sizeMaxMm': 60,
  });

  final gameConfig = GameConfig(
    // 운영 우편 요정 재료(속성석·가속기 키 검사)에 쓴다.
    fairy: FairyConfig.fromJson(
      jsonDecode(File('../app/assets/data/fairies.json').readAsStringSync())
          as Map<String, dynamic>,
    ),
    guild: const GuildConfig(
      gift: GuildGiftConfig(
        sizes: [
          GuildGiftSize(id: 'small', coins: 10, fossil: 20, rareShards: 2),
        ],
      ),
      // 출석 표 — 엔드포인트 테스트는 1일차부터 큰 보상이 나오게(세이브 지급 경로를 본다).
      attend: GuildAttendConfig(
        cycleDays: 35,
        bonuses: [GuildAttendBonus(day: 1, coins: 5, fossil: 3, fairyDust: 4)],
      ),
      shop: [
        GuildShopItem(
          id: 'fossil',
          kind: 'fossil',
          amount: 20,
          cost: 30,
          limit: 5,
        ),
      ],
    ),
    iap: IapConfig.fromJson(_readJson('iap.json')),
    battle: BattleConfig.fromJson(_readJson('battle.json')),
    run: RunConfig.fromJson(_readJson('run_config.json')),
    pet: PetConfig.fromJson(_readJson('pets.json')),
    mission: MissionConfig.fromJson(_readJson('missions.json')),
    gift: GiftConfig.fromJson(_readJson('gifts.json')),
    daily: DailyConfig.fromJson(_readJson('daily.json')),
    roadmap: RoadmapConfig.fromJson(_readJson('roadmap.json')),
    speciesById: {'a': species},
  );

  final mySave = SaveGame.initial(createdAt: _t).copyWith(
    bugs: [
      IndividualBug(
        id: 'mine-1',
        speciesId: 'a',
        sizeMm: 40,
        potential: 3,
        temperament: Temperament.aggressive,
        sex: Sex.male,
        element: Element.wood,
        stage: LifeStage.adult,
        stageSince: _t.subtract(const Duration(days: 30)),
      ),
    ],
  );

  late _Fake fake;

  Handler handler({
    VerifyVerdict verdict = VerifyVerdict.valid,
    String? purchaseKey,
    Map<String, List<Map<String, dynamic>>> defenders = const {},
    bool serverHasSave = true,
    SaveGame? save,
    List<Map<String, dynamic>> notices = const [],
    List<Map<String, dynamic>> mail = const [],
    List<Map<String, dynamic>> codes = const [],
    GuildStore? guildStore,
    GuildMissionStore? guildMissionStore,
    GuildGiftStore? guildGiftStore,
    Map<String, Map<String, dynamic>> otherSaves = const {},
    Map<String, Object?> rpc = const {},
    int minSaveFeat = 0,
    Map<String, Map<String, dynamic>>? sessions,
    DateTime? at,
  }) {
    fake = _Fake(
      {if (serverHasSave) 'user-1': (save ?? mySave).toJson(), ...otherSaves},
      rpc: rpc,
      defenders: defenders,
      notices: notices,
      mail: mail,
      codes: codes,
    );
    if (sessions != null) fake.sessions = sessions;
    return buildHandler(
      config: ServerConfig(
        supabaseUrl: _url,
        serviceRoleKey: 'service-role',
        anonKey: 'anon',
      ),
      store: StateStore(
        supabaseUrl: _url,
        serviceRoleKey: 'service-role',
        client: fake,
      ),
      jwtVerifier: verifierFor(signingKey),
      gameConfig: gameConfig,
      speciesById: {'a': species},
      receiptVerifier: FixedVerifier(verdict, purchaseKey: purchaseKey),
      clock: () => at ?? _t,
      guildStore: guildStore ?? MemoryGuildStore(clock: () => _t),
      guildMissionStore: guildMissionStore ?? MemoryGuildMissionStore(),
      guildGiftStore:
          guildGiftStore ??
          MemoryGuildGiftStore(MemoryGuildStore(), clock: () => _t),
      minSaveFeat: minSaveFeat,
    );
  }

  Future<Response> get(Handler h, String path, {String? token}) async => h(
    Request(
      'GET',
      Uri.parse('http://localhost$path'),
      headers: {if (token != null) 'authorization': 'Bearer $token'},
    ),
  );

  Future<Response> post(
    Handler h,
    String path,
    Object body, {
    String? token,
  }) async => h(
    Request(
      'POST',
      Uri.parse('http://localhost$path'),
      headers: {
        if (token != null) 'authorization': 'Bearer $token',
        'content-type': 'application/json',
      },
      body: jsonEncode(body),
    ),
  );

  group('구매 엔드포인트', () {
    test('인증 없이는 불가', () async {
      final res = await post(handler(), '/purchase', {
        'productId': 'jelly_m',
        'purchaseToken': 'tok',
      });
      expect(res.statusCode, 401);
    });

    test('위조 영수증은 지급되지 않고 세이브도 안 건드린다', () async {
      final h = handler(verdict: VerifyVerdict.invalid);
      final res = await post(h, '/purchase', {
        'productId': 'jelly_m',
        'purchaseToken': 'fake',
      }, token: makeToken());
      expect(res.statusCode, 402);
      expect(fake.lastSaved, isNull);
    });

    test('검증 불가면 지급 보류 — 정상 구매자가 손해 보지 않게', () async {
      final h = handler(verdict: VerifyVerdict.unknown);
      final res = await post(h, '/purchase', {
        'productId': 'jelly_m',
        'purchaseToken': 'tok',
      }, token: makeToken());
      expect(res.statusCode, 503);
      expect(fake.lastSaved, isNull);
    });

    test('길드원이 사면 길드 선물이 하나 생기고, 받으면 세이브에 들어온다', () async {
      final guilds = MemoryGuildStore(clock: () => _t);
      await guilds.insertGuild(
        name: '선물길드',
        lang: 'ko',
        leader: 'user-1',
        maxMembers: 10,
        joinMode: GuildJoinMode.open,
      );
      await guilds.insertMember('g1', 'user-1', GuildRole.leader);
      final gifts = MemoryGuildGiftStore(guilds, clock: () => _t);
      final h = handler(guildStore: guilds, guildGiftStore: gifts);
      for (var i = 0; i < 2; i++) {
        final res = await post(h, '/purchase', {
          'productId': 'jelly_m',
          'purchaseToken': 'tok-g',
        }, token: makeToken());
        expect(res.statusCode, 200);
        fake.saves['user-1'] = fake.lastSaved!['data'] as Map<String, dynamic>;
      }
      expect(gifts.rows, hasLength(1), reason: '같은 영수증은 한 번');
      final view = await get(h, '/guild/gifts', token: makeToken());
      expect(view.statusCode, 200);
      expect(jsonDecode(await view.readAsString())['ready'], 1);
      final before = SaveGame.fromJson(
        Map<String, dynamic>.from(fake.saves['user-1'] as Map),
      );
      final res = await post(h, '/guild/gift/claim', {}, token: makeToken());
      expect(res.statusCode, 200);
      final after = SaveGame.fromJson(
        jsonDecode(await res.readAsString())['save'] as Map<String, dynamic>,
      );
      expect(
        after.materialCount(MaterialKind.fossil),
        before.materialCount(MaterialKind.fossil) + 20,
      );
      expect(
        after.skillGradeShards['rare'],
        (before.skillGradeShards['rare'] ?? 0) + 2,
      );
      expect(guilds.memberRows['user-1']!.coins, 10);
    });

    test('정상 영수증이면 지급되고 저장된다', () async {
      final h = handler();
      final res = await post(h, '/purchase', {
        'productId': 'jelly_m',
        'purchaseToken': 'tok-1',
      }, token: makeToken());
      expect(res.statusCode, 200);
      final saved = SaveGame.fromJson(
        fake.lastSaved!['data'] as Map<String, dynamic>,
      );
      expect(saved.materialCount(MaterialKind.jelly), greaterThan(0));
      expect(saved.redeemedPurchases, contains('tok-1'));
    });

    // 2026-11-09: iOS 영수증 문자열은 갱신마다 바뀐다 — 검증 함수가 준 거래 키로 지급 기록을 남겨야
    // 같은 거래를 새 영수증으로 다시 내도 한 번만 받는다.
    test('iOS 같은 거래를 다른 영수증 문자열로 다시 내도 한 번만 지급된다', () async {
      final h = handler(purchaseKey: 'ios:T1');
      final before = SaveGame.fromJson(
        Map<String, dynamic>.from(fake.saves['user-1'] as Map),
      );
      final r1 = await post(h, '/purchase', {
        'productId': 'jelly_m',
        'purchaseToken': 'receipt-A',
        'transactionId': 'T1',
      }, token: makeToken());
      expect(r1.statusCode, 200);
      final first = SaveGame.fromJson(
        fake.lastSaved!['data'] as Map<String, dynamic>,
      );
      expect(first.redeemedPurchases, contains('ios:T1'));
      expect(first.redeemedPurchases, isNot(contains('receipt-A')));
      // 새 지급은 저장 횟수를 올린다(2026-11-25) — 응답이 끊겨도 낡은 업로드가 지급분을 덮지 못하게.
      expect(first.saveRev, before.saveRev + GameActions.serverRevJump);
      fake.saves['user-1'] = first.toJson();
      final r2 = await post(h, '/purchase', {
        'productId': 'jelly_m',
        'purchaseToken': 'receipt-B',
        'transactionId': 'T1',
      }, token: makeToken());
      expect(r2.statusCode, 200);
      final body = jsonDecode(await r2.readAsString()) as Map<String, dynamic>;
      expect(body['alreadyGranted'], isTrue);
      final second = SaveGame.fromJson(body['save'] as Map<String, dynamic>);
      expect(
        second.materialCount(MaterialKind.jelly),
        first.materialCount(MaterialKind.jelly),
      );
      expect(second.saveRev, first.saveRev, reason: '이미 지급된 거래는 올리지 않는다');
    });

    test('없는 상품 id 로는 재화를 만들 수 없다', () async {
      final h = handler();
      final res = await post(h, '/purchase', {
        'productId': 'free_jelly_9999',
        'purchaseToken': 'tok',
      }, token: makeToken());
      expect(res.statusCode, 400);
      expect(fake.lastSaved, isNull);
    });
  });

  group('전투 엔드포인트', () {
    test('상대가 없으면 전투 불가', () async {
      final res = await post(handler(), '/battle', {
        'teamBugIds': ['mine-1'],
        'opponentUserId': 'ghost',
      }, token: makeToken());
      expect(res.statusCode, 404);
    });

    test('내 곤충이 아니면 출전 불가', () async {
      final h = handler(
        defenders: {
          'foe': [_defender()],
        },
      );
      final res = await post(h, '/battle', {
        'teamBugIds': ['someone-elses-bug'],
        'opponentUserId': 'foe',
      }, token: makeToken());
      expect(res.statusCode, 400);
      expect(fake.lastSaved, isNull);
    });

    test('전투가 성립하면 결과가 저장된다', () async {
      final h = handler(
        defenders: {
          'foe': [_defender()],
        },
      );
      final res = await post(h, '/battle', {
        'teamBugIds': ['mine-1'],
        'opponentUserId': 'foe',
      }, token: makeToken());
      expect(res.statusCode, 200);
      final body = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
      expect(body['outcome'], isNotNull);
      expect(body['seed'], isNotNull);
      expect(fake.lastSaved, isNotNull);
    });

    test('클라이언트가 보낸 상대 스탯은 무시된다 (서버가 DB 에서 읽음)', () async {
      // DB 의 상대는 압도적으로 강하다.
      final h = handler(
        defenders: {
          'foe': [_defender(hp: 99999, atk: 9999, def: 9999, spd: 9999)],
        },
      );
      // 클라가 "상대는 약해요"라고 우겨도 서버는 DB 값을 쓴다.
      final res = await post(h, '/battle', {
        'teamBugIds': ['mine-1'],
        'opponentUserId': 'foe',
        'foeTeam': [
          {'hp': 1, 'atk': 1, 'def': 1, 'spd': 1},
        ],
      }, token: makeToken());
      expect(res.statusCode, 200);
      final body = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
      expect(body['outcome'], isNot('teamA'));
    });
  });

  group('결투 상대 이색·스킨 표시', () {
    IndividualBug adult(String id, {BugVariant v = BugVariant.none}) =>
        IndividualBug(
          id: id,
          speciesId: 'a',
          sizeMm: 40,
          potential: 3,
          temperament: Temperament.aggressive,
          sex: Sex.male,
          element: Element.wood,
          stage: LifeStage.adult,
          stageSince: _t.subtract(const Duration(days: 30)),
          variant: v,
        );
    // 상대: 첫 곤충만 무지개, 나머지 둘은 평범(스킨 'gold' 로 등록).
    final foeSave = SaveGame.initial(createdAt: _t).copyWith(
      bugs: [
        adult('f1', v: BugVariant.rainbow),
        adult('f2'),
        adult('f3'),
      ],
      pvpDefenseIds: const ['f1', 'f2', 'f3'],
    );
    final me3 = SaveGame.initial(
      createdAt: _t,
    ).copyWith(bugs: [adult('m1'), adult('m2'), adult('m3')]);
    final foeDefenders = {
      'foe-1': [
        {..._defender(), 'skin': 'gold'},
      ],
    };
    final leagueRpc = <String, Object?>{
      'pvp_league_rank_of': const [],
      'pvp_league_count': 1,
      'pvp_league_range': [
        {'user_id': 'foe-1', 'rank': 1, 'nickname': '상대', 'trophies': 10},
      ],
      'pvp_league_idle': const [],
    };

    test('/pvp/profile — 이색 키와 능력치(bug)가 실린다', () async {
      final h = handler(otherSaves: {'foe-1': foeSave.toJson()});
      final res = await get(h, '/pvp/profile?user=foe-1', token: makeToken());
      expect(res.statusCode, 200);
      final body = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
      final team = (body['team'] as List).cast<Map<String, dynamic>>();
      expect(team, hasLength(3));
      expect(team[0]['variant'], 'rainbow');
      // 이색이 아니면 키 자체가 없다(구버전 앱·응답 크기).
      expect(team[1].containsKey('variant'), isFalse);
      expect(team[0]['bug'], isA<Map<String, dynamic>>());
    });

    test('/duel/offer — 이색은 variant, 평범한 곤충은 스킨이 실린다', () async {
      final h = handler(
        save: me3,
        defenders: foeDefenders,
        otherSaves: {'foe-1': foeSave.toJson()},
        rpc: leagueRpc,
      );
      final res = await post(h, '/duel/offer', {}, token: makeToken());
      expect(res.statusCode, 200);
      final body = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
      final slot = (body['slots'] as List)
          .cast<Map<String, dynamic>>()
          .firstWhere((s) => s['userId'] == 'foe-1');
      final team = (slot['team'] as List).cast<Map<String, dynamic>>();
      expect(team[0]['variant'], 'rainbow');
      expect(team[0].containsKey('skin'), isFalse); // 이색이면 스킨 대신 이색
      // 예전 버그: `variant != null`(늘 참)이라 세이브 상대의 스킨이 늘 지워졌다.
      expect(team[1]['skin'], 'gold');
      expect(team[1].containsKey('variant'), isFalse);
    });

    test(
      '옛 /battle/manual/step 에 다른 종류 세션(결투 제안) id 를 넣으면 404(no_session)',
      () async {
        final h = handler(
          save: me3,
          defenders: foeDefenders,
          otherSaves: {'foe-1': foeSave.toJson()},
          rpc: leagueRpc,
        );
        final res = await post(h, '/duel/offer', {}, token: makeToken());
        expect(res.statusCode, 200);
        final body =
            jsonDecode(await res.readAsString()) as Map<String, dynamic>;
        final offerId = body['offerId'];
        expect(offerId, isNotNull);
        final step = await post(h, '/battle/manual/step', {
          'sessionId': offerId,
          'stance': 'attack',
        }, token: makeToken());
        expect(step.statusCode, 404);
        expect(
          (jsonDecode(await step.readAsString()) as Map)['error'],
          'no_session',
        );
      },
    );

    test('/duel/start 응답의 상대에도 이색·스킨이 실린다', () async {
      final h = handler(
        save: me3,
        defenders: foeDefenders,
        otherSaves: {'foe-1': foeSave.toJson()},
        rpc: leagueRpc,
      );
      final offer =
          jsonDecode(
                await (await post(
                  h,
                  '/duel/offer',
                  {},
                  token: makeToken(),
                )).readAsString(),
              )
              as Map<String, dynamic>;
      final slot = (offer['slots'] as List)
          .cast<Map<String, dynamic>>()
          .firstWhere((s) => s['userId'] == 'foe-1');
      final res = await post(h, '/duel/start', {
        'teamBugIds': ['m1', 'm2', 'm3'],
        'offerId': offer['offerId'],
        'pick': slot['i'],
      }, token: makeToken());
      final text = await res.readAsString();
      expect(res.statusCode, 200, reason: text);
      final foe = ((jsonDecode(text) as Map)['foe'] as List)
          .cast<Map<String, dynamic>>();
      expect(foe[0]['variant'], 'rainbow');
      expect(foe[1]['skin'], 'gold');
    });

    test('결투를 끝내면 상대에게 방어 기록이 남고, 하루 3번이면 결투 상자가 열린다', () async {
      const foeId = '11111111-2222-3333-4444-555555555555';
      var me = me3;
      final sessions = <String, Map<String, dynamic>>{};
      Future<Map<String, dynamic>> call(String path, Object body) async {
        final h = handler(
          save: me,
          defenders: {foeId: foeDefenders['foe-1']!},
          otherSaves: {foeId: foeSave.toJson()},
          rpc: {
            ...leagueRpc,
            'pvp_league_range': [
              {'user_id': foeId, 'rank': 1, 'nickname': '상대', 'trophies': 10},
            ],
          },
          sessions: sessions,
        );
        final res = await post(h, path, body, token: makeToken());
        final j = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
        if (j['save'] case final Map<String, dynamic> s) {
          // 다친 곤충을 바로 낫게 해서 세 경기를 이어서 본다.
          me = SaveGame.fromJson({...s, 'injured': <String, dynamic>{}});
        }
        return {...j, 'status': res.statusCode};
      }

      final fossil0 = me.materials[MaterialKind.fossil] ?? 0;
      var won = 0;
      for (var fight = 0; fight < 3; fight++) {
        expect(
          (await call('/offer/claim', {'kind': 'duelChest'}))['error'],
          'nothing_to_claim',
        );
        final offer = await call('/duel/offer', {});
        final slot = (offer['slots'] as List)
            .cast<Map<String, dynamic>>()
            .firstWhere((s) => s['userId'] == foeId);
        final startBody = {
          'teamBugIds': ['m1', 'm2', 'm3'],
          'offerId': offer['offerId'],
          'pick': slot['i'],
        };
        // 같은 후보로 동시에 두 번 — 한 경기만 열린다(2026-12-29 점검).
        final starts = await Future.wait([
          call('/duel/start', startBody),
          call('/duel/start', startBody),
        ]);
        expect([for (final r in starts) r['status']]..sort(), [200, 409]);
        final start = starts.firstWhere((r) => r['status'] == 200);
        var done = false;
        for (var bout = 0; bout < 5 && !done; bout++) {
          final r = await call('/duel/throw', {
            'sessionId': start['sessionId'],
            'launch': 0.5,
          });
          expect(r['status'], 200, reason: '$r');
          done = r['done'] == true;
          if (done) won += r['winsA'] as int;
        }
        expect(done, isTrue);
        // 야생 상대는 방어 기록이 없으므로 실제 유저 줄만 쌓인다.
        final h = handler(
          otherSaves: {foeId: foeSave.toJson()},
          sessions: sessions,
        );
        final log =
            (jsonDecode(
                      await (await get(
                        h,
                        '/duel/defense',
                        token: makeToken(claims: _claimsFor(foeId)),
                      )).readAsString(),
                    )
                    as Map)['log']
                as List;
        expect(log, hasLength(fight + 1));
        expect((log.first['w'] as int) + (log.first['l'] as int), isPositive);
      }
      // 종별 승수(도감 세트) — 내가 이긴 판 수와 같다.
      expect(speciesDuelWins(me).values.fold(0, (a, n) => a + n), won);
      final got = await call('/offer/claim', {'kind': 'duelChest'});
      expect(got['status'], 200, reason: '$got');
      expect(me.materials[MaterialKind.fossil], greaterThan(fossil0));
      expect(
        (await call('/offer/claim', {'kind': 'duelChest'}))['error'],
        'nothing_to_claim',
      );
    });

    test('정산 기간엔 연습 결투도 결투 상자 판수에 센다 · 평소엔 세지 않는다', () async {
      Future<Map<String, dynamic>> practice(DateTime at) async {
        final sessions = <String, Map<String, dynamic>>{};
        final h = handler(
          save: me3,
          defenders: foeDefenders,
          otherSaves: {'foe-1': foeSave.toJson()},
          sessions: sessions,
          at: at,
        );
        final token = makeToken();
        Future<Map<String, dynamic>> call(String path, Object body) async =>
            jsonDecode(
                  await (await post(
                    h,
                    path,
                    body,
                    token: token,
                  )).readAsString(),
                )
                as Map<String, dynamic>;
        final start = await call('/duel/practice', {
          'teamBugIds': ['m1', 'm2', 'm3'],
          'opponentId': 'foe-1',
        });
        expect(start['practice'], isTrue, reason: '$start');
        for (var i = 0; i < 5; i++) {
          // 같은 판을 한꺼번에 세 번 — 마지막 판은 한 번만 인정한다(2026-12-29 점검).
          final rs = await Future.wait([
            for (var k = 0; k < 3; k++)
              call('/duel/throw', {
                'sessionId': start['sessionId'],
                'launch': 0.5,
              }),
          ]);
          final done = rs.where((r) => r['done'] == true).toList();
          if (done.isEmpty) continue;
          expect(done, hasLength(1));
          expect(
            rs.where((r) => r['error'] == 'already_finished'),
            hasLength(2),
          );
          return done.single;
        }
        fail('끝나지 않았다');
      }

      // 월요일 21시(KST) — 시즌 중.
      expect((await practice(_t)).containsKey('offers'), isFalse);
      // 일요일 21시(KST) — 정산 기간.
      final r = await practice(DateTime.utc(2026, 7, 26, 12));
      expect((r['offers'] as Map)['dlN'], '1');
      expect(r.containsKey('save'), isFalse);
    });

    group('월드 보스(2026-12-27)', () {
      Map<String, Object?> view({num hits = 1, num damage = 1500000}) => {
        'goal': 5000000,
        'damage': damage,
        'people': 3,
        'myDamage': 9000,
        'myHits': hits,
        'dayHits': 1,
        'myRank': 1,
        'top': <Object?>[],
      };

      test('공격 — 화석을 받고 저장 횟수가 뛴다 · 다친 곤충도 나간다', () async {
        final h = handler(
          save: me3.copyWith(injured: {'m1': _t.add(const Duration(hours: 9))}),
          rpc: {
            'world_boss_hit': {'ok': true, 'damage': 9000, 'dayHits': 1},
          },
        );
        final res = await post(h, '/worldboss/attack', {
          'bugIds': ['m1', 'm2'],
        }, token: makeToken());
        final j = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
        expect(res.statusCode, 200, reason: '$j');
        expect(j['dealt'], 9000);
        final s = SaveGame.fromJson(j['save'] as Map<String, dynamic>);
        expect(
          s.materialCount(MaterialKind.fossil) -
              me3.materialCount(MaterialKind.fossil),
          gameConfig.battle.worldBoss.attackFossil,
        );
        expect(worldBossHitsToday(s, gameConfig.battle, _t), 1);
        expect(s.saveRev, greaterThan(me3.saveRev));
      });

      test('오늘 다 쳤으면 409 · 마릿수가 틀리면 400 · 남의 곤충은 거절', () async {
        final h = handler(
          save: me3,
          rpc: {
            'world_boss_hit': {'ok': false},
          },
        );
        Future<int> call(List<String> ids) async => (await post(
          h,
          '/worldboss/attack',
          {'bugIds': ids},
          token: makeToken(),
        )).statusCode;
        expect(await call(['m1']), 409);
        expect(await call([]), 400);
        expect(await call(['m1', 'm1']), 400);
        expect(await call(['m1', 'm2', 'm3', 'm4']), 400);
        expect(await call(['none']), 400);
        expect(fake.lastSaved, isNull);
      });

      test('상자 — 공격한 사람만, 한 번만 받는다', () async {
        final none = await post(
          handler(save: me3, rpc: {'world_boss_view': view(hits: 0)}),
          '/worldboss/claim',
          {},
          token: makeToken(),
        );
        expect(none.statusCode, 409);
        final res = await post(
          handler(save: me3, rpc: {'world_boss_view': view()}),
          '/worldboss/claim',
          {},
          token: makeToken(),
        );
        expect(res.statusCode, 200);
        final s = SaveGame.fromJson(
          (jsonDecode(await res.readAsString()) as Map)['save']
              as Map<String, dynamic>,
        );
        // 가짜 DB 가 이번 주·지난주에 같은 값을 준다 — 첫 상자(화석 100)가 주마다 하나.
        expect(
          s.materialCount(MaterialKind.fossil) -
              me3.materialCount(MaterialKind.fossil),
          200,
        );
        final again = await post(
          handler(save: s, rpc: {'world_boss_view': view()}),
          '/worldboss/claim',
          {},
          token: makeToken(),
        );
        expect(again.statusCode, 409);
      });
    });

    // 스킨 뱃지(2026-10-08) — 산 **곤충 스킨**만 이름 옆에 보인다(아레나 테마 제외).
    final skinnedFoe = foeSave.copyWith(
      ownedSkins: const {'arena_theme', 'albino_stag', 'gold_rhino'},
    );

    test('/pvp/profile — 곤충 스킨만 skins 로 실린다(비곤충 제외)', () async {
      final h = handler(otherSaves: {'foe-1': skinnedFoe.toJson()});
      final res = await get(h, '/pvp/profile?user=foe-1', token: makeToken());
      expect(res.statusCode, 200);
      final body = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
      // iap.json skins 순서대로, arena_theme 은 빠진다.
      expect(body['skins'], ['gold_rhino', 'albino_stag']);
    });

    test('/pvp/profile — 스킨이 없거나 비곤충뿐이면 키가 없다', () async {
      final h = handler(
        otherSaves: {
          'foe-1': foeSave.copyWith(ownedSkins: const {'arena_theme'}).toJson(),
        },
      );
      final res = await get(h, '/pvp/profile?user=foe-1', token: makeToken());
      final body = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
      expect(body.containsKey('skins'), isFalse);
    });

    test('/duel/offer · /duel/start — 상대 skins 가 실린다', () async {
      final h = handler(
        save: me3,
        defenders: foeDefenders,
        otherSaves: {'foe-1': skinnedFoe.toJson()},
        rpc: leagueRpc,
      );
      final offer =
          jsonDecode(
                await (await post(
                  h,
                  '/duel/offer',
                  {},
                  token: makeToken(),
                )).readAsString(),
              )
              as Map<String, dynamic>;
      final slot = (offer['slots'] as List)
          .cast<Map<String, dynamic>>()
          .firstWhere((s) => s['userId'] == 'foe-1');
      expect(slot['skins'], ['gold_rhino', 'albino_stag']);
      final res = await post(h, '/duel/start', {
        'teamBugIds': ['m1', 'm2', 'm3'],
        'offerId': offer['offerId'],
        'pick': slot['i'],
      }, token: makeToken());
      final text = await res.readAsString();
      expect(res.statusCode, 200, reason: text);
      expect((jsonDecode(text) as Map)['skins'], ['gold_rhino', 'albino_stag']);
    });

    // 탭 반격(훈련 v2 §4) 라우트 — 멈춘 판이 없으면 /duel/clutch 는 409. 던지기는 실데이터 clutchEnabled 를
    // 따른다(1.0.18 출시 때 true): 위기에서 멈추면 맞는 번호로 점수를 넣어 이어 가고, 꺼져 있거나 위기가 없으면
    // 멈추지 않는다. seed 가 서버 비밀 난수라 두 갈래를 다 받아 준다. 켬·끔 각각의 규칙은 duel_clutch_test.
    test(
      '/duel/throw(clutch: true) · /duel/clutch — 멈춘 판이 없으면 거부, 멈추면 점수로 이어진다',
      () async {
        final h = handler(
          save: me3,
          defenders: foeDefenders,
          otherSaves: {'foe-1': foeSave.toJson()},
          rpc: leagueRpc,
        );
        final offer =
            jsonDecode(
                  await (await post(
                    h,
                    '/duel/offer',
                    {},
                    token: makeToken(),
                  )).readAsString(),
                )
                as Map<String, dynamic>;
        final slot = (offer['slots'] as List)
            .cast<Map<String, dynamic>>()
            .firstWhere((s) => s['userId'] == 'foe-1');
        final start =
            jsonDecode(
                  await (await post(h, '/duel/start', {
                    'teamBugIds': ['m1', 'm2', 'm3'],
                    'offerId': offer['offerId'],
                    'pick': slot['i'],
                  }, token: makeToken())).readAsString(),
                )
                as Map<String, dynamic>;
        final sid = start['sessionId'];
        final bad = await post(h, '/duel/clutch', {
          'sessionId': sid,
          'score': 1,
        }, token: makeToken());
        expect(bad.statusCode, 400);
        final none = await post(h, '/duel/clutch', {
          'sessionId': sid,
          'index': 0,
          'score': 1,
        }, token: makeToken());
        expect(none.statusCode, 409);
        expect(
          (jsonDecode(await none.readAsString()) as Map)['error'],
          'no_clutch',
        );
        final thr = await post(h, '/duel/throw', {
          'sessionId': sid,
          'launch': 0.7,
          'clutch': true,
        }, token: makeToken());
        final body =
            jsonDecode(await thr.readAsString()) as Map<String, dynamic>;
        expect(thr.statusCode, 200, reason: '$body');
        final clutch = body['clutch'] as Map<String, dynamic>?;
        if (clutch == null) {
          expect((body['bout'] as Map).containsKey('pc'), isFalse);
        } else {
          final wrong = await post(h, '/duel/clutch', {
            'sessionId': sid,
            'index': (clutch['index'] as num).toInt() + 1,
            'score': 1,
          }, token: makeToken());
          expect(wrong.statusCode, 409, reason: '앞질러 넣은 번호는 거부');
          final ok = await post(h, '/duel/clutch', {
            'sessionId': sid,
            'index': clutch['index'],
            'score': 1,
          }, token: makeToken());
          expect(ok.statusCode, 200, reason: await ok.readAsString());
        }
      },
    );
  });

  group('결투 티켓 엔드포인트', () {
    final noTickets = mySave.copyWith(pvpTickets: 0, ticketsAt: _t);

    test('티켓이 없으면 전투를 시작할 수 없다', () async {
      final h = handler(
        save: noTickets,
        defenders: {
          'foe': [_defender()],
        },
      );
      final res = await post(h, '/battle', {
        'teamBugIds': ['mine-1'],
        'opponentUserId': 'foe',
      }, token: makeToken());
      expect(res.statusCode, 400);
      final body = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
      expect(body['error'], 'no_tickets');
      // 거절할 때 **서버가 아는 잔량**을 함께 준다 — 앱이 화면을 즉시 맞춘다.
      expect(body['tickets'], 0);
      expect(body['ticketsAt'], isNotNull);
      expect(fake.lastSaved, isNull); // 전투도, 저장도 없었다
    });

    test('수동 전투도 시작할 때 티켓을 쓴다', () async {
      final h = handler(
        defenders: {
          'foe': [_defender()],
        },
      );
      final res = await post(h, '/battle/manual/start', {
        'teamBugIds': ['mine-1'],
        'opponentUserId': 'foe',
      }, token: makeToken());
      expect(res.statusCode, 200);
      final body = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
      expect(body['tickets'], kDefaultPvpTickets - 1);
      // 세이브에도 반영돼야 한다 — 중간에 나가도 티켓은 이미 쓴 것.
      expect(fake.lastSaved, isNotNull);
    });

    test('인증 없이는 티켓을 충전할 수 없다', () async {
      expect(
        (await post(handler(), '/pvp/ticket/ad', const {})).statusCode,
        401,
      );
      expect(
        (await post(handler(), '/pvp/ticket/refill', const {})).statusCode,
        401,
      );
    });

    test('광고 충전은 서버가 지급하고 시청 횟수를 센다', () async {
      final h = handler(save: noTickets);
      final res = await post(h, '/pvp/ticket/ad', const {}, token: makeToken());
      expect(res.statusCode, 200);
      final body = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
      expect(body['tickets'], gameConfig.battle.ticketAdGrant);
      expect(body['adUsed'], 1);
      // 응답에 세이브를 싣지 않는다(이그레스 절약).
      expect(body.containsKey('save'), isFalse);
    });

    test('젤리가 없으면 즉시 충전이 거부된다', () async {
      final h = handler(save: noTickets);
      final res = await post(
        h,
        '/pvp/ticket/refill',
        const {},
        token: makeToken(),
      );
      expect(res.statusCode, 400);
      expect(jsonDecode(await res.readAsString())['error'], 'insufficient');
    });

    test('젤리가 있으면 만땅이 되고 값이 빠진다', () async {
      final h = handler(
        save: noTickets.copyWith(materials: {MaterialKind.jelly: 50}),
      );
      final res = await post(
        h,
        '/pvp/ticket/refill',
        const {},
        token: makeToken(),
      );
      expect(res.statusCode, 200);
      final body = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
      expect(body['tickets'], gameConfig.battle.ticketMax);
      expect(body['jelly'], 50 - gameConfig.battle.ticketRefillJelly);
    });
  });

  group('세이브 부트스트랩', () {
    test('서버에 세이브가 없으면 액션이 409 로 거부된다 (빈 세이브를 만들지 않음)', () async {
      final h = handler(serverHasSave: false);
      final res = await post(h, '/purchase', {
        'productId': 'jelly_m',
        'purchaseToken': 'tok',
      }, token: makeToken());
      expect(res.statusCode, 409);
      // 🔴 여기서 빈 세이브를 만들어 저장하면 로컬 진행도가 날아간다.
      expect(fake.lastSaved, isNull);
    });

    test('최초 업로드로 로컬 세이브를 서버에 이관한다', () async {
      final h = handler(serverHasSave: false);
      final res = await post(h, '/state', {
        'save': mySave.toJson(),
      }, token: makeToken());
      expect(res.statusCode, 200);
      final body = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
      expect(body['bootstrapped'], isTrue);
      final saved = SaveGame.fromJson(
        fake.lastSaved!['data'] as Map<String, dynamic>,
      );
      expect(saved.bugs.length, 1);
      expect(saved.bugs.first.id, 'mine-1');
    });

    test('부트스트랩은 트로피·IAP 위조를 리셋한다(솔로 진행은 유지)', () async {
      final h = handler(serverHasSave: false);
      final cheat = mySave.copyWith(
        gold: 12345,
        pvpTrophies: 999999,
        starterBought: true,
      );
      final res = await post(h, '/state', {
        'save': cheat.toJson(),
      }, token: makeToken());
      expect(res.statusCode, 200);
      final saved = SaveGame.fromJson(
        fake.lastSaved!['data'] as Map<String, dynamic>,
      );
      expect(saved.gold, 12345); // 솔로 진행 유지
      expect(saved.pvpTrophies, 0); // 위조 리셋
      expect(saved.starterBought, isFalse);
    });

    test('이미 서버 세이브가 있으면 덮어쓰지 못한다 (클라가 상태를 밀어넣는 것 차단)', () async {
      final h = handler(); // 서버에 이미 세이브 있음
      final evil = SaveGame.initial(createdAt: _t).copyWith(gold: 99999999);
      final res = await post(h, '/state', {
        'save': evil.toJson(),
      }, token: makeToken());
      expect(res.statusCode, 409);
      expect(fake.lastSaved, isNull);
      // 서버 것을 돌려줘 앱이 그걸 채택하게 한다.
      final body = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
      expect(body['alreadyExists'], isTrue);
      expect((body['save'] as Map)['gold'], isNot(99999999));
    });

    test('망가진 세이브는 저장하지 않는다', () async {
      final h = handler(serverHasSave: false);
      final res = await post(h, '/state', {
        'save': {'schemaVersion': 'not-a-number'},
      }, token: makeToken());
      expect(res.statusCode, 400);
      expect(fake.lastSaved, isNull);
    });
  });

  group('수동 전투 엔드포인트', () {
    Handler withFoe() => handler(
      defenders: {
        'foe': [_defender(), _defender(), _defender()],
      },
    );

    Future<Map<String, dynamic>> start(Handler h, {String? token}) async {
      final res = await post(h, '/battle/manual/start', {
        'teamBugIds': ['mine-1'],
        'opponentUserId': 'foe',
      }, token: token ?? makeToken());
      return jsonDecode(await res.readAsString()) as Map<String, dynamic>;
    }

    test('인증 없이는 시작 불가', () async {
      final res = await post(handler(), '/battle/manual/start', {
        'teamBugIds': ['mine-1'],
        'opponentUserId': 'foe',
      });
      expect(res.statusCode, 401);
    });

    test('상대가 없으면 시작 불가', () async {
      final res = await post(handler(), '/battle/manual/start', {
        'teamBugIds': ['mine-1'],
        'opponentUserId': 'ghost',
      }, token: makeToken());
      expect(res.statusCode, 404);
    });

    test('내 곤충이 아니면 출전 불가', () async {
      final res = await post(withFoe(), '/battle/manual/start', {
        'teamBugIds': ['someone-elses-bug'],
        'opponentUserId': 'foe',
      }, token: makeToken());
      expect(res.statusCode, 400);
    });

    test('시작해도 시드는 주지 않는다 — 상대 수를 미리 계산하지 못하게', () async {
      final body = await start(withFoe());
      expect(body['sessionId'], isNotNull);
      expect(body['foe'], isNotEmpty);
      expect(body['energyA'], 1);
      // 시드가 새면 심리전이 무의미해진다.
      expect(body.containsKey('seed'), isFalse);
      expect(jsonEncode(body), isNot(contains('seed')));
    });

    test('한 수 진행하면 그 라운드 결과만 온다', () async {
      final h = withFoe();
      final sid = (await start(h))['sessionId'];
      final res = await post(h, '/battle/manual/step', {
        'sessionId': sid,
        'stance': 'attack',
      }, token: makeToken());
      expect(res.statusCode, 200);
      final body = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
      expect(body['round'], 1);
      // 연출에 필요한 이벤트가 통째로 와야 한다.
      final ev = body['event'] as Map<String, dynamic>;
      for (final k in ['aStance', 'bStance', 'aHp', 'bHp', 'healToA', 'rps']) {
        expect(ev.containsKey(k), isTrue, reason: '이벤트에 $k 가 없다');
      }
      expect(body['energyA'], isNotNull);
      // 미결착 라운드에 보상이 새면 안 된다.
      expect(body.containsKey('gold'), isFalse);
    });

    test('남의 세션은 진행시킬 수 없다', () async {
      final h = withFoe();
      final sid = (await start(h))['sessionId'];
      final res = await post(h, '/battle/manual/step', {
        'sessionId': sid,
        'stance': 'attack',
      }, token: makeToken(claims: _claimsFor('user-2')));
      expect(res.statusCode, 403);
    });

    test('없는 세션은 거부', () async {
      final res = await post(withFoe(), '/battle/manual/step', {
        'sessionId': 'nope',
        'stance': 'attack',
      }, token: makeToken());
      expect(res.statusCode, 404);
    });

    test('결착까지 진행하면 보상이 확정되고, 세션은 다시 못 돈다', () async {
      final h = withFoe();
      final sid = (await start(h))['sessionId'];

      Map<String, dynamic>? last;
      for (var i = 0; i < kMaxBattleRounds * 3 + 5; i++) {
        final res = await post(h, '/battle/manual/step', {
          'sessionId': sid,
          'stance': 'attack',
        }, token: makeToken());
        expect(res.statusCode, 200, reason: '${i + 1}수째에서 실패');
        last = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
        if (last['done'] == true) break;
      }
      expect(last, isNotNull);
      expect(last!['done'], isTrue);
      expect(last['outcome'], isNotNull);
      expect(last['gold'], isNotNull);
      expect(last['save'], isNotNull);
      expect(fake.lastSaved, isNotNull);

      // 끝난 세션을 또 돌려 보상을 두 번 받을 수 없다.
      final again = await post(h, '/battle/manual/step', {
        'sessionId': sid,
        'stance': 'attack',
      }, token: makeToken());
      expect(again.statusCode, 409);
    });
  });

  group('야생 상대', () {
    /// battle.json 의 첫 스카우트 티어 id.
    final tierId = gameConfig.battle.scoutTiers.first.id;

    test('티어 id 로만 받는다 — 임의 배율을 넣지 못하게', () async {
      final res = await post(handler(), '/battle', {
        'teamBugIds': ['mine-1'],
        'tierId': 'made-up-tier',
      }, token: makeToken());
      expect(res.statusCode, 400);
      expect(fake.lastSaved, isNull);
    });

    test('상대도 티어도 없으면 거부', () async {
      final res = await post(handler(), '/battle', {
        'teamBugIds': ['mine-1'],
      }, token: makeToken());
      expect(res.statusCode, 400);
    });

    test('야생 전투가 성립하고, 서버가 만든 상대를 돌려준다', () async {
      final res = await post(handler(), '/battle', {
        'teamBugIds': ['mine-1'],
        'tierId': tierId,
      }, token: makeToken());
      expect(res.statusCode, 200);
      final body = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
      expect(body['outcome'], isNotNull);
      expect(body['seed'], isNotNull);

      // 앱이 **서버가 싸운 그 상대**를 그리려면 종·스탯·기질이 다 필요하다.
      final foe = body['foe'] as List;
      expect(foe, hasLength(3));
      for (final f in foe.cast<Map<String, dynamic>>()) {
        for (final k in ['id', 'sp', 'el', 'tm', 'stance', 'hp', 'atk']) {
          expect(f.containsKey(k), isTrue, reason: '상대에 $k 가 없다');
        }
        expect(f['sp'], isNotEmpty, reason: '종 id 가 없으면 스프라이트를 못 그린다');
      }
    });

    test('내 곤충이 아니면 야생전도 불가', () async {
      final res = await post(handler(), '/battle', {
        'teamBugIds': ['someone-elses-bug'],
        'tierId': tierId,
      }, token: makeToken());
      expect(res.statusCode, 400);
      expect(fake.lastSaved, isNull);
    });

    test('성충이 없으면 야생 상대를 만들 수 없다', () async {
      final h = handler(serverHasSave: false);
      final res = await post(h, '/battle', {
        'teamBugIds': ['mine-1'],
        'tierId': tierId,
      }, token: makeToken());
      // 세이브가 없으면 409, 있으나 로스터가 비면 400 — 어느 쪽이든 전투는 없다.
      expect(res.statusCode, anyOf(400, 409));
      expect(fake.lastSaved, isNull);
    });

    test('수동 야생 전투도 서버가 상대를 만든다', () async {
      final h = handler();
      final res = await post(h, '/battle/manual/start', {
        'teamBugIds': ['mine-1'],
        'tierId': tierId,
      }, token: makeToken());
      expect(res.statusCode, 200);
      final body = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
      expect(body['sessionId'], isNotNull);
      expect(body['foe'], hasLength(3));
      expect((body['foe'] as List).first['sp'], isNotEmpty);
      // 여기서도 시드는 새면 안 된다.
      expect(jsonEncode(body), isNot(contains('seed')));
    });

    test('야생 티어마다 보상 배율이 다르게 적용된다', () async {
      final tiers = gameConfig.battle.scoutTiers;
      expect(tiers.length, greaterThan(1), reason: '티어가 하나뿐이면 검증 불가');

      final golds = <double>[];
      for (final t in [tiers.first, tiers.last]) {
        final res = await post(handler(), '/battle', {
          'teamBugIds': ['mine-1'],
          'tierId': t.id,
        }, token: makeToken());
        final b = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
        golds.add((b['gold'] as num).toDouble() / t.rewardMult);
      }
      // 배율을 걷어내면 같은 기준액이 나와야 한다(승패에 따라 0 일 수 있다).
      expect(
        golds.first == 0 || golds.last == 0 || golds.first == golds.last,
        isTrue,
      );
    });
  });

  group('돌파 엔드포인트', () {
    test('인증 없이는 시작 불가', () async {
      final res = await post(handler(), '/breakthrough', {'bugId': 'mine-1'});
      expect(res.statusCode, 401);
    });

    test('상한 미달이면 400 (mine-1 은 레벨 1)', () async {
      final res = await post(handler(), '/breakthrough', {
        'bugId': 'mine-1',
      }, token: makeToken());
      expect(res.statusCode, 400);
      final body = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
      expect(body['error'], 'cap_not_reached');
      expect(fake.lastSaved, isNull); // 실패 시 세이브를 건드리지 않는다
    });

    test('bugId 가 없으면 400', () async {
      final res = await post(
        handler(),
        '/breakthrough',
        {},
        token: makeToken(),
      );
      expect(res.statusCode, 400);
    });

    test('돌파 중이 아닌데 완료 요청하면 400', () async {
      final res = await post(handler(), '/breakthrough/complete', {
        'bugId': 'mine-1',
      }, token: makeToken());
      expect(res.statusCode, 400);
      final body = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
      expect(body['error'], 'not_breaking');
    });
  });

  group('보상 수령 엔드포인트', () {
    test('인증 없이는 미션 수령 불가', () async {
      final res = await post(handler(), '/mission/claim', {
        'missionId': 'hunt',
      });
      expect(res.statusCode, 401);
    });

    test('목표 미달 미션은 400 (mine 세이브는 진행도 0)', () async {
      final res = await post(handler(), '/mission/claim', {
        'missionId': 'hunt',
      }, token: makeToken());
      expect(res.statusCode, 400);
      final b = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
      expect(b['error'], 'goal_not_reached');
      expect(fake.lastSaved, isNull);
    });

    test('선물이 없으면 400', () async {
      final res = await post(handler(), '/gift/claim', {
        'giftId': 'nope',
      }, token: makeToken());
      expect(res.statusCode, 400);
    });

    test('일일보상 첫 수령은 성공하고 세이브가 바뀐다', () async {
      final res = await post(handler(), '/daily/claim', {
        'rewardId': 'lunch',
      }, token: makeToken());
      expect(res.statusCode, 200);
      final b = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
      expect(b['save'], isNotNull);
      expect(fake.lastSaved, isNotNull);
    });

    test('로드맵 수령은 스테이지 미달이면 빈 목록(200)', () async {
      final res = await post(
        handler(),
        '/roadmap/claim',
        {},
        token: makeToken(),
      );
      expect(res.statusCode, 200);
      final b = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
      expect(b['cleared'], isEmpty);
    });
  });

  // 한 기기만 접속(2026-10-03, 1.0.16) — 두 기기를 같이 켜 두면 나중에 올린 쪽이
  // 다른 기기의 진행을 덮고 골드가 상한에 잘렸다(운영 요약 `골드 ×2`).
  group('한 기기만 접속(/session/claim · /save)', () {
    const phone = 'phone-session-01';
    const tablet = 'tablet-session-02';
    SaveGame savedNow() =>
        SaveGame.fromJson(fake.lastSaved!['data'] as Map<String, dynamic>);

    test('켤 때 표식을 쥔다 — 나중에 켠 기기가 이긴다', () async {
      final res = await post(
        handler(save: mySave.copyWith(activeSession: phone)),
        '/session/claim',
        {'session': tablet},
        token: makeToken(),
      );
      expect(res.statusCode, 200);
      expect(savedNow().activeSession, tablet);
    });

    test('표식이 이상하면 400', () async {
      final res = await post(handler(), '/session/claim', {
        'session': 'x',
      }, token: makeToken());
      expect(res.statusCode, 400);
    });

    test('새 계정이면 쥘 게 없다 — 첫 이관이 채운다', () async {
      final h = handler(serverHasSave: false);
      final res = await post(h, '/session/claim', {
        'session': phone,
      }, token: makeToken());
      expect(res.statusCode, 200);
      expect(jsonDecode(await res.readAsString())['claimed'], isFalse);
      final boot = await post(h, '/state', {
        'save': mySave.toJson(),
        'session': phone,
      }, token: makeToken());
      expect(boot.statusCode, 200);
      expect(savedNow().activeSession, phone);
    });

    test('밀려난 기기의 업로드는 거절하고 저장하지 않는다', () async {
      final res = await post(
        handler(save: mySave.copyWith(activeSession: tablet)),
        '/save',
        {'save': mySave.copyWith(gold: 999).toJson(), 'session': phone},
        token: makeToken(),
      );
      expect(res.statusCode, 409);
      expect(jsonDecode(await res.readAsString())['error'], 'session_taken');
      expect(fake.lastSaved, isNull);
    });

    test('쥔 기기의 업로드는 통과하고, 표식은 앱이 못 바꾼다', () async {
      final res = await post(
        handler(save: mySave.copyWith(activeSession: tablet)),
        '/save',
        {
          'save': mySave.copyWith(gold: 999, activeSession: phone).toJson(),
          'session': tablet,
        },
        token: makeToken(),
      );
      expect(res.statusCode, 200);
      expect(savedNow().gold, 999);
      expect(savedNow().activeSession, tablet);
    });

    // 2026-11-12 — 낡은 기기 세이브가 최신 저장본을 덮고, 진짜 기기의 다음 업로드가 골드 +48조로 잘렸다.
    test('저장 횟수가 저장본보다 낮은 업로드는 거절하고 저장본을 돌려준다', () async {
      final stored = mySave.copyWith(activeSession: phone, saveRev: 500);
      final res = await post(handler(save: stored), '/save', {
        'save': mySave.copyWith(gold: 1, saveRev: 400).toJson(),
        'session': phone,
      }, token: makeToken());
      expect(res.statusCode, 409);
      final body = jsonDecode(await res.readAsString()) as Map;
      expect(body['error'], 'stale_save');
      expect((body['save'] as Map)['rev'], 500);
      expect(fake.lastSaved, isNull);
    });

    test('낡은 업로드라도 구버전 앱(feat 29)에는 "다른 기기에서 접속 중"으로 답한다', () async {
      final old = mySave.copyWith(gold: 1, saveRev: 400).toJson()
        ..['feat'] = 29;
      final res = await post(
        handler(save: mySave.copyWith(activeSession: phone, saveRev: 500)),
        '/save',
        {'save': old, 'session': phone},
        token: makeToken(),
      );
      expect(res.statusCode, 409);
      expect(jsonDecode(await res.readAsString())['error'], 'session_taken');
      expect(fake.lastSaved, isNull);
    });

    test('저장 횟수가 같거나 높으면 통과 · 횟수를 안 보내는 구버전도 통과', () async {
      final stored = mySave.copyWith(activeSession: phone, saveRev: 500);
      final same = await post(handler(save: stored), '/save', {
        'save': mySave.copyWith(gold: 999, saveRev: 500).toJson(),
        'session': phone,
      }, token: makeToken());
      expect(same.statusCode, 200);
      final noRev = mySave.copyWith(gold: 999).toJson()..remove('rev');
      final legacy = await post(handler(save: stored), '/save', {
        'save': noRev,
        'session': phone,
      }, token: makeToken());
      expect(legacy.statusCode, 200);
    });

    // 2026-10-18 — 강제 업데이트 뒤에도 켜 둔 1.0.21 앱이 몇 시간씩 올렸다(정수 잘림).
    test('MIN_SAVE_FEAT 미만 업로드는 밀려난 기기처럼 거절하고 저장하지 않는다', () async {
      final old = mySave.copyWith(gold: 999).toJson()
        ..['feat'] = kSaveFeatureLevel - 1;
      final res = await post(
        handler(
          save: mySave.copyWith(activeSession: phone),
          minSaveFeat: kSaveFeatureLevel,
        ),
        '/save',
        {'save': old, 'session': phone},
        token: makeToken(),
      );
      expect(res.statusCode, 409);
      expect(jsonDecode(await res.readAsString())['error'], 'session_taken');
      expect(fake.lastSaved, isNull);
    });

    test('feat 이 문턱 이상이면 통과 · 문턱 0 이면 옛 feat 도 통과', () async {
      final res = await post(
        handler(
          save: mySave.copyWith(activeSession: phone),
          minSaveFeat: kSaveFeatureLevel,
        ),
        '/save',
        {'save': mySave.copyWith(gold: 999).toJson(), 'session': phone},
        token: makeToken(),
      );
      expect(res.statusCode, 200);
      expect(savedNow().gold, 999);

      final old = mySave.copyWith(gold: 777).toJson()
        ..['feat'] = kSaveFeatureLevel - 1;
      final off = await post(
        handler(save: mySave.copyWith(activeSession: phone)),
        '/save',
        {'save': old, 'session': phone},
        token: makeToken(),
      );
      expect(off.statusCode, 200);
    });

    test('표식을 안 보내는 구버전 앱은 지금처럼 통과한다', () async {
      final res = await post(
        handler(save: mySave.copyWith(activeSession: tablet)),
        '/save',
        {'save': mySave.copyWith(gold: 999).toJson()},
        token: makeToken(),
      );
      expect(res.statusCode, 200);
      expect(savedNow().activeSession, tablet);
    });

    test('아무도 안 쥐었으면 첫 업로드가 쥔다', () async {
      final res = await post(handler(), '/save', {
        'save': mySave.toJson(),
        'session': phone,
      }, token: makeToken());
      expect(res.statusCode, 200);
      expect(savedNow().activeSession, phone);
    });
  });

  group('세이브 업로드 엔드포인트(/save)', () {
    test('인증 없이는 불가', () async {
      final res = await post(handler(), '/save', {'save': mySave.toJson()});
      expect(res.statusCode, 401);
    });

    test('저장본이 없으면 409 (부트스트랩이 먼저)', () async {
      final res = await post(handler(serverHasSave: false), '/save', {
        'save': mySave.toJson(),
      }, token: makeToken());
      expect(res.statusCode, 409);
    });

    test('솔로 필드는 수용, 트로피 위조는 서버 값 유지', () async {
      final cheat = mySave.copyWith(gold: 12345, pvpTrophies: 999999);
      final res = await post(handler(), '/save', {
        'save': cheat.toJson(),
      }, token: makeToken());
      expect(res.statusCode, 200);
      final saved = SaveGame.fromJson(
        fake.lastSaved!['data'] as Map<String, dynamic>,
      );
      expect(saved.gold, 12345); // 솔로 필드 수용
      expect(saved.pvpTrophies, mySave.pvpTrophies); // 위조 무시
    });

    // ── 비용 회귀 방지(2026-07 장애) ──────────────────────────────
    // 13.6MB 세이브를 10초마다 왕복시켜 Cloud Run 요금이 폭증했다.
    // 아래 셋이 그 재발 경로를 각각 막는다.

    test('평시 응답에 세이브 전체를 싣지 않는다 — 왕복 이그레스 차단', () async {
      final res = await post(handler(), '/save', {
        'save': mySave.toJson(),
      }, token: makeToken());
      expect(res.statusCode, 200);
      final b = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
      expect(b['ok'], isTrue);
      expect(b.containsKey('save'), isFalse);
    });

    test('상한 초과 세이브는 서버가 잘라 저장하고, 클라가 채택하도록 돌려준다', () async {
      // 구버전 앱·조작된 업로드를 흉내낸다 — 클라 상한을 우회한 경우.
      final bloated = mySave.copyWith(
        bugs: [
          for (var i = 0; i < 500; i++)
            mySave.bugs.first.copyWith(id: 'bloat-$i'),
        ],
      );
      final res = await post(handler(), '/save', {
        'save': bloated.toJson(),
      }, token: makeToken());
      expect(res.statusCode, 200);

      final saved = SaveGame.fromJson(
        fake.lastSaved!['data'] as Map<String, dynamic>,
      );
      expect(saved.bugs, hasLength(kDefaultStorageCapacity));

      // clamped 여야 클라이언트가 잘린 세이브를 채택한다 — 아니면 다음 주기에
      // 다시 500마리를 올려 무한히 되풀이된다.
      final b = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
      expect(b['clamped'], isTrue);
      expect((b['save'] as Map)['bugs'], hasLength(kDefaultStorageCapacity));
    });

    test('칸 수 자체를 위조해도 설정 상한으로 잘린다', () async {
      final cheat = mySave.copyWith(storageCapacity: 999999);
      await post(handler(), '/save', {
        'save': cheat.toJson(),
      }, token: makeToken());
      final saved = SaveGame.fromJson(
        fake.lastSaved!['data'] as Map<String, dynamic>,
      );
      expect(saved.storageCapacity, gameConfig.pet.storageSlotsMax);
    });
  });

  group('공지 · 운영 우편 · 선물코드', () {
    Map<String, dynamic> mailRow({
      Object id = 1,
      int jelly = 100,
      int gold = 0,
      String? endsAt,
      Map<String, dynamic>? fairy,
    }) => {
      'id': id,
      'title': '점검 보상',
      'body': '불편을 드려 죄송합니다',
      'gold': gold,
      'jelly': jelly,
      'chitin': 0,
      'mineral': 0,
      'sap': 0,
      'fairy': ?fairy,
      'starts_at': null,
      'ends_at': endsAt,
      'created_at': _t.toIso8601String(),
    };

    Map<String, dynamic> codeRow(
      String code, {
      int jelly = 10,
      int gold = 0,
      int? maxUses,
      int used = 0,
      String? endsAt,
    }) => {
      'code': code,
      'gold': gold,
      'jelly': jelly,
      'chitin': 0,
      'mineral': 0,
      'sap': 0,
      'max_uses': maxUses,
      'used_count': used,
      'ends_at': endsAt,
    };

    test('인증 없이는 공지·우편·코드에 접근할 수 없다', () async {
      expect((await get(handler(), '/notices')).statusCode, 401);
      expect((await get(handler(), '/mail')).statusCode, 401);
      final r = await post(handler(), '/code/redeem', {'code': 'X'});
      expect(r.statusCode, 401);
    });

    test('기간이 지났거나 아직 시작 안 한 공지는 빠진다', () async {
      final h = handler(
        notices: [
          {'id': 1, 'title': '현재', 'body': '', 'pinned': true},
          {
            'id': 2,
            'title': '지난',
            'body': '',
            'ends_at': _t.subtract(const Duration(days: 1)).toIso8601String(),
          },
          {
            'id': 3,
            'title': '예약',
            'body': '',
            'starts_at': _t.add(const Duration(days: 1)).toIso8601String(),
          },
        ],
      );
      final res = await get(h, '/notices', token: makeToken());
      expect(res.statusCode, 200);
      final body = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
      expect((body['notices'] as List).map((e) => e['title']), ['현재']);
    });

    test('우편 수령: 재화가 지급되고 세이브가 저장된다', () async {
      final h = handler(mail: [mailRow()]);
      final res = await post(h, '/mail/claim', {'id': 1}, token: makeToken());
      expect(res.statusCode, 200);
      final b = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
      expect((b['granted'] as Map)['jelly'], 100);
      // 지급은 **서버가** 한다 — 앱이 더하면 골드 급증 상한에 걸린다.
      final saved = SaveGame.fromJson(
        fake.lastSaved!['data'] as Map<String, dynamic>,
      );
      expect(saved.materialCount(MaterialKind.jelly), 100);
    });

    test('우편 수령: 요정 재료(가루·속성석·가속기)도 서버가 지급한다', () async {
      final h = handler(
        mail: [
          mailRow(
            jelly: 0,
            gold: 1000000000000,
            fairy: {
              'dust': 5000,
              'stones': {'attack': 3},
              'accelerators': {'acc2h': 2},
            },
          ),
        ],
      );
      final res = await post(h, '/mail/claim', {'id': 1}, token: makeToken());
      expect(res.statusCode, 200);
      final saved = SaveGame.fromJson(
        fake.lastSaved!['data'] as Map<String, dynamic>,
      );
      expect(
        saved.gold,
        greaterThanOrEqualTo(1000000000000),
      ); // 1조 — integer 칸을 넘는 값
      expect(saved.fairy.dust, 5000);
      expect(saved.fairy.stones['attack'], 3);
      expect(saved.fairy.accelerators['acc2h'], 2);
    });

    test('같은 우편을 두 번 받을 수 없다', () async {
      final h = handler(mail: [mailRow()]);
      final first = await post(h, '/mail/claim', {'id': 1}, token: makeToken());
      expect(first.statusCode, 200);
      final second = await post(h, '/mail/claim', {
        'id': 1,
      }, token: makeToken());
      expect(second.statusCode, 404);
      expect(
        jsonDecode(await second.readAsString())['error'],
        'mail_not_found',
      );
    });

    test('기한이 지난 우편은 받을 수 없다', () async {
      final h = handler(
        mail: [
          mailRow(
            endsAt: _t.subtract(const Duration(days: 1)).toIso8601String(),
          ),
        ],
      );
      final res = await post(h, '/mail/claim', {'id': 1}, token: makeToken());
      expect(res.statusCode, 404);
    });

    test('선물코드: 대소문자·공백을 무시하고 지급한다', () async {
      final h = handler(
        codes: [codeRow('BUGCHAMP100', jelly: 100, gold: 50000)],
      );
      final res = await post(h, '/code/redeem', {
        'code': ' bugchamp100 ',
      }, token: makeToken());
      expect(res.statusCode, 200);
      final granted =
          (jsonDecode(await res.readAsString()) as Map)['granted'] as Map;
      expect(granted['jelly'], 100);
      expect(granted['gold'], 50000);
    });

    test('같은 코드 재사용은 거절 · 없는 코드는 404', () async {
      final h = handler(codes: [codeRow('ONCE')]);
      final first = await post(h, '/code/redeem', {
        'code': 'ONCE',
      }, token: makeToken());
      expect(first.statusCode, 200);
      final again = await post(h, '/code/redeem', {
        'code': 'ONCE',
      }, token: makeToken());
      expect(again.statusCode, 409);
      expect(
        jsonDecode(await again.readAsString())['error'],
        'code_already_used',
      );
      final nope = await post(h, '/code/redeem', {
        'code': 'NOPE',
      }, token: makeToken());
      expect(nope.statusCode, 404);
    });

    test('만료·소진된 코드는 거절된다', () async {
      final h = handler(
        codes: [
          codeRow(
            'OLD',
            endsAt: _t.subtract(const Duration(days: 1)).toIso8601String(),
          ),
          codeRow('FULL', maxUses: 5, used: 5),
        ],
      );
      final old = await post(h, '/code/redeem', {
        'code': 'OLD',
      }, token: makeToken());
      expect(old.statusCode, 410);
      final full = await post(h, '/code/redeem', {
        'code': 'FULL',
      }, token: makeToken());
      expect(full.statusCode, 409);
    });

    test('음수 보상은 무시된다 — 운영 실수로 재화를 뺏지 않는다', () async {
      final h = handler(mail: [mailRow(jelly: -50, gold: -1000)]);
      final res = await post(h, '/mail/claim', {'id': 1}, token: makeToken());
      expect(res.statusCode, 200);
      final saved = SaveGame.fromJson(
        fake.lastSaved!['data'] as Map<String, dynamic>,
      );
      expect(saved.gold, mySave.gold);
      expect(saved.materialCount(MaterialKind.jelly), 0);
    });
  });

  group('버전 게이트(플랫폼별)', () {
    // 스토어 승인 시점이 달라 iOS 와 안드로이드의 권장 버전이 갈린다.
    // 앱이 platform 을 보내면 그쪽 값을, 없으면 공용 값을 쓴다(구버전 호환).
    test('platform 을 안 보내면 공용 값으로 답한다', () async {
      final res = await get(handler(), '/version');
      expect(res.statusCode, 200);
      final b = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
      expect(b.containsKey('min'), isTrue);
      expect(b.containsKey('latest'), isTrue);
      expect(b['maintenance'], isFalse);
    });

    test('알 수 없는 platform 이어도 깨지지 않는다', () async {
      final res = await get(handler(), '/version?platform=windows');
      expect(res.statusCode, 200);
    });

    test('platform 별 값이 없으면 공용 값으로 떨어진다', () async {
      // 테스트 환경엔 LATEST_VERSION_IOS 가 없다 → 공용과 같아야 한다.
      final common =
          jsonDecode(await (await get(handler(), '/version')).readAsString())
              as Map<String, dynamic>;
      final ios =
          jsonDecode(
                await (await get(
                  handler(),
                  '/version?platform=ios',
                )).readAsString(),
              )
              as Map<String, dynamic>;
      expect(ios['latest'], common['latest']);
      expect(ios['min'], common['min']);
    });
  });

  test('채팅 번역 — 로그인해야 하고 잘못된 요청은 400', () async {
    final h = handler();
    const ok = {
      'ids': [1],
      'lang': 'ja',
    };
    expect((await post(h, '/chat/translate', ok)).statusCode, 401);
    final res = await post(h, '/chat/translate', ok, token: makeToken());
    expect(res.statusCode, 200);
    expect(jsonDecode(await res.readAsString()), {'t': <String, dynamic>{}});
    final bad = await post(h, '/chat/translate', {
      'ids': 'x',
    }, token: makeToken());
    expect(bad.statusCode, 400);
  });

  group('운영 관리 패널(/admin)', () {
    const key = 'test-admin-key-0123456789';

    Handler adminHandler({String? withKey = key}) {
      fake = _Fake({'user-1': mySave.toJson()});
      return buildHandler(
        config: ServerConfig(
          supabaseUrl: _url,
          serviceRoleKey: 'service-role',
          anonKey: 'anon',
        ),
        store: StateStore(
          supabaseUrl: _url,
          serviceRoleKey: 'service-role',
          client: fake,
        ),
        jwtVerifier: verifierFor(signingKey),
        gameConfig: gameConfig,
        speciesById: {'a': species},
        clock: () => _t,
        adminKey: withKey,
        adminChatUserId: 'ffffffff-0000-0000-0000-000000000001',
      );
    }

    Future<Response> adminPost(
      Handler h,
      String path,
      Object body, {
      String? k = key,
    }) async => h(
      Request(
        'POST',
        Uri.parse('http://localhost$path'),
        headers: {
          if (k != null) 'x-admin-key': k,
          'content-type': 'application/json',
        },
        body: jsonEncode(body),
      ),
    );

    test('패널 HTML 은 키 없이 열린다(로그인 폼이므로)', () async {
      final res = await get(adminHandler(), '/admin');
      expect(res.statusCode, 200);
      expect(await res.readAsString(), contains('ADMIN KEY'));
    });

    test('키가 없거나 틀리면 데이터에 못 닿는다', () async {
      final h = adminHandler();
      final noKey = await h(
        Request('GET', Uri.parse('http://localhost/admin/data')),
      );
      expect(noKey.statusCode, 401);
      final wrong = await adminPost(h, '/admin/notice', {
        'title': 'x',
      }, k: 'wrong-key-wrong-key-wrong');
      expect(wrong.statusCode, 401);
    });

    test('시크릿에 딸려온 BOM·줄바꿈이 있어도 로그인된다', () async {
      // PowerShell 로 시크릿을 만들면 값 앞뒤에 BOM·CRLF 가 붙는다.
      // 실제로 40자 키가 46바이트로 저장돼 계속 "키가 올바르지 않다"가 났다.
      final bom = String.fromCharCode(0xFEFF);
      final h = adminHandler(withKey: '$bom$key\r\n');
      final res = await adminPost(h, '/admin/notice', {'title': '공백 테스트'});
      expect(res.statusCode, 200);
      // 붙여넣기에 딸려온 공백도 통과해야 한다.
      final pasted = await adminPost(h, '/admin/notice', {
        'title': '공백 테스트2',
      }, k: '  $key ');
      expect(pasted.statusCode, 200);
    });

    test('ADMIN_KEY 가 비어 있으면 패널이 아예 잠긴다', () async {
      // 환경변수를 깜빡한 배포가 재화를 뿌릴 수 있는 문을 열어두면 안 된다.
      final h = adminHandler(withKey: '');
      final res = await adminPost(h, '/admin/mail', {
        'title': '보상',
        'jelly': 100,
      }, k: '');
      expect(res.statusCode, 401);
    });

    test('공지 등록 — 제목이 없으면 거절', () async {
      final h = adminHandler();
      expect(
        (await adminPost(h, '/admin/notice', {'body': '본문만'})).statusCode,
        400,
      );
      final ok = await adminPost(h, '/admin/notice', {
        'title': '점검 안내',
        'body': '오늘 밤 점검합니다',
        'pinned': true,
      });
      expect(ok.statusCode, 200);
      expect(fake.lastSaved!['title'], '점검 안내');
      expect(fake.lastSaved!['pinned'], true);
    });

    test('공지 등록 — 영어·일본어는 적었을 때만 넣는다(2026-10-03)', () async {
      final h = adminHandler();
      final both = await adminPost(h, '/admin/notice', {
        'title': '요정 안내',
        'titleEn': 'Fairy guide',
        'bodyEn': 'English body',
        'titleJa': '妖精ガイド',
        'bodyJa': '',
      });
      expect(both.statusCode, 200);
      expect(fake.lastSaved!['title_en'], 'Fairy guide');
      expect(fake.lastSaved!['body_en'], 'English body');
      expect(fake.lastSaved!['title_ja'], '妖精ガイド');
      // 비운 칸은 키째 빠진다 — 언어 칸 SQL 이 없어도 한국어 공지는 올라가게.
      expect(fake.lastSaved!.containsKey('body_ja'), isFalse);

      final koOnly = await adminPost(h, '/admin/notice', {'title': '한국어만'});
      expect(koOnly.statusCode, 200);
      expect(fake.lastSaved!.keys.where((k) => k.contains('_en')), isEmpty);
      expect(fake.lastSaved!.keys.where((k) => k.contains('_ja')), isEmpty);
    });

    test('전체 발송 우편 — user_id 가 null 로 들어간다', () async {
      final h = adminHandler();
      final res = await adminPost(h, '/admin/mail', {
        'title': '점검 보상',
        'jelly': 100,
        'gold': 50000,
      });
      expect(res.statusCode, 200);
      expect(fake.lastSaved!['user_id'], isNull); // null = 전체 대상
      expect(fake.lastSaved!['jelly'], 100);
    });

    test('상한을 넘는 지급은 거절한다 — 오타 한 번으로 뿌리지 않게', () async {
      final h = adminHandler();
      final tooMuch = await adminPost(h, '/admin/mail', {
        'title': '실수',
        'jelly': 1000000,
      });
      expect(tooMuch.statusCode, 400);
      expect(
        jsonDecode(await tooMuch.readAsString())['error'],
        'jelly_too_large',
      );
      expect(fake.lastSaved, isNull); // 저장 자체가 없었다
    });

    test('골드·재료 1조도 보낼 수 있다(2026-10-05 상한 1,000조)', () async {
      final h = adminHandler();
      final res = await adminPost(h, '/admin/mail', {
        'title': '큰 보상',
        'gold': 1000000000000,
        'chitin': 1000000000000,
      });
      expect(res.statusCode, 200);
      expect(fake.lastSaved!['gold'], 1000000000000);
      expect(fake.lastSaved!['chitin'], 1000000000000);
      expect(
        fake.lastSaved!.containsKey('fairy'),
        isFalse,
      ); // 요정 재료가 없으면 칸을 싣지 않는다
    });

    test('요정 재료 우편 — 아는 키만, 0 은 빼고 저장한다', () async {
      final h = adminHandler();
      final res = await adminPost(h, '/admin/mail', {
        'title': '요정 보상',
        'fairy': {
          'dust': 100,
          'stones': {'attack': 2, 'hp': 0},
          'accelerators': {'acc8h': 1},
        },
      });
      expect(res.statusCode, 200);
      expect(fake.lastSaved!['fairy'], {
        'dust': 100,
        'stones': {'attack': 2},
        'accelerators': {'acc8h': 1},
      });
      final bad = await adminPost(h, '/admin/mail', {
        'title': '오타',
        'fairy': {
          'stones': {'atack': 2},
        },
      });
      expect(bad.statusCode, 400);
      expect(
        jsonDecode(await bad.readAsString())['error'],
        'fairy_stone_invalid',
      );
    });

    test('공지 고정 풀기 — pinned:false 로 그 공지만 고친다', () async {
      final h = adminHandler();
      final res = await adminPost(h, '/admin/notice/pin', {
        'id': '7',
        'pinned': false,
      });
      expect(res.statusCode, 200);
      expect(fake.patched.single.$1, contains('/notices?id=eq.7'));
      expect(fake.patched.single.$2, {'pinned': false});
      final bad = await adminPost(h, '/admin/notice/pin', {'id': '7'});
      expect(bad.statusCode, 400);
    });

    test('음수 지급은 0으로 — 운영 실수로 재화를 뺏지 않는다', () async {
      final h = adminHandler();
      final res = await adminPost(h, '/admin/mail', {
        'title': '음수',
        'gold': -5000,
        'jelly': -1,
      });
      expect(res.statusCode, 200);
      expect(fake.lastSaved!['gold'], 0);
      expect(fake.lastSaved!['jelly'], 0);
    });

    test('선물코드 — 형식이 틀리면 거절, 맞으면 대문자로 저장', () async {
      final h = adminHandler();
      for (final bad in ['ab', '한글코드', 'has space', 'lower-case!']) {
        final res = await adminPost(h, '/admin/code', {'code': bad});
        expect(res.statusCode, 400, reason: bad);
      }
      final ok = await adminPost(h, '/admin/code', {
        'code': 'summer2026',
        'jelly': 50,
        'maxUses': 100,
      });
      expect(ok.statusCode, 200);
      expect(fake.lastSaved!['code'], 'SUMMER2026');
      expect(fake.lastSaved!['max_uses'], 100);
    });

    test('운영자 채팅 — 키가 없으면 못 보낸다', () async {
      final res = await adminPost(handler(), '/admin/chat', {
        'body': '안녕하세요',
      }, k: null);
      expect(res.statusCode, 401);
    });

    test('운영자 채팅 — 본문이 없으면 거절', () async {
      final h = adminHandler();
      final res = await adminPost(h, '/admin/chat', {'nickname': '운영자'});
      expect(res.statusCode, 400);
      expect(fake.lastSaved, isNull);
    });

    test('운영자 채팅 — is_admin 을 붙여 저장한다(사칭 방지의 근거)', () async {
      final h = adminHandler();
      final res = await adminPost(h, '/admin/chat', {'body': '점검 안내드립니다'});
      expect(res.statusCode, 200);
      expect(fake.lastSaved!['is_admin'], true);
      expect(fake.lastSaved!['nickname'], '운영자'); // 기본 표시 이름
      // 보내는 계정은 **실재하는 uuid** 여야 한다 — 앱의 채팅 목록은 한 줄만
      // 파싱에 실패해도 전체가 빈 목록이 된다.
      expect(fake.lastSaved!['user_id'], isNotNull);
    });

    test('삭제 — 채팅도 지울 수 있다(모더레이션)', () async {
      // 유저는 RLS 로 본인 글만 지운다 → 부적절한 글은 서버가 대신 지운다.
      final h = adminHandler();
      final res = await adminPost(h, '/admin/delete', {
        'kind': 'chat',
        'id': '42',
      });
      expect(res.statusCode, 200);
      expect(fake.deleted.single, contains('chat_messages'));
      expect(fake.deleted.single, contains('id=eq.42'));
    });

    test('삭제 — 알 수 없는 종류는 거절', () async {
      final h = adminHandler();
      expect(
        (await adminPost(h, '/admin/delete', {
          'kind': 'saves',
          'id': 'user-1',
        })).statusCode,
        400,
      );
      expect(
        (await adminPost(h, '/admin/delete', {
          'kind': 'notice',
          'id': '1',
        })).statusCode,
        200,
      );
    });
  });

  group('요청 크기 가드', () {
    test('상한을 넘는 본문은 읽기 전에 413 — DB 까지 가지 않는다', () async {
      final huge = 'x' * (kMaxRequestBytes + 1024);
      final res = await handler()(
        Request(
          'POST',
          Uri.parse('http://localhost/save'),
          headers: {
            'authorization': 'Bearer ${makeToken()}',
            'content-type': 'application/json',
          },
          body: jsonEncode({'blob': huge}),
        ),
      );
      expect(res.statusCode, 413);
      expect(fake.lastSaved, isNull);
    });

    test('정상 크기 요청은 통과한다', () async {
      final res = await post(handler(), '/save', {
        'save': mySave.toJson(),
      }, token: makeToken());
      expect(res.statusCode, 200);
    });
  });
  group('텔레그램 답장 → 우편(/telegram/webhook)', () {
    const secret = 'webhook-secret-123';
    const uid = '3f2a0000-1111-2222-3333-444455556666';
    late List<Map<String, dynamic>> sent; // 봇이 방에 보낸 메시지

    Handler hookHandler({String webhookSecret = secret}) {
      fake = _Fake({'user-1': mySave.toJson()});
      sent = [];
      final telegram = _TelegramFake(sent);
      return buildHandler(
        config: ServerConfig(
          supabaseUrl: _url,
          serviceRoleKey: 'service-role',
          anonKey: 'anon',
        ),
        store: StateStore(
          supabaseUrl: _url,
          serviceRoleKey: 'service-role',
          client: fake,
        ),
        jwtVerifier: verifierFor(signingKey),
        gameConfig: gameConfig,
        speciesById: {'a': species},
        clock: () => _t,
        adminKey: '',
        supportNotifier: SupportNotifier(
          client: telegram,
          botToken: 'bot-token',
          chatId: '1025640548',
          webhookSecret: webhookSecret,
        ),
      );
    }

    Map<String, dynamic> update({
      int id = 1,
      String chat = '1025640548',
      String text = '확인해 보니 복구해 드렸어요',
      String? origin,
    }) => {
      'update_id': id,
      'message': {
        'message_id': 77,
        'chat': {'id': int.parse(chat)},
        'text': text,
        'reply_to_message': {
          'text':
              origin ??
              '🐛 문의\n\n부화했는데 곤충이 없어져요\n\n──────\n닉네임: 크론병\nuid: $uid',
        },
      },
    };

    Future<Response> hook(Handler h, Object body, {String? k = secret}) async =>
        h(
          Request(
            'POST',
            Uri.parse('http://localhost/telegram/webhook'),
            headers: {
              if (k != null) 'x-telegram-bot-api-secret-token': k,
              'content-type': 'application/json',
            },
            body: jsonEncode(body),
          ),
        );

    test('문의 알림에 답장하면 그 유저에게 글 우편이 간다', () async {
      final h = hookHandler();
      final res = await hook(h, update());
      expect(res.statusCode, 200);
      final row = fake.lastSaved!;
      expect(row['user_id'], uid);
      expect(row['title'], '[운영자 답변]');
      expect(row['body'], startsWith('확인해 보니 복구해 드렸어요'));
      expect(row['body'], contains('부화했는데 곤충이 없어져요'));
      expect(row['jelly'], 0);
      expect(row['gold'], 0);
      expect(sent.single['text'], contains('발송됨'));
      expect(sent.single['reply_to_message_id'], 77);
    });

    test('/mute · /unmute — 채팅 금지를 걸고 푼다', () async {
      Map<String, dynamic> cmd(int id, String text) {
        final u = update(id: id, text: text);
        (u['message'] as Map).remove('reply_to_message');
        return u;
      }

      final h = hookHandler();
      await hook(h, cmd(31, '/mute $uid 45'));
      expect(fake.lastSaved!['user_id'], uid);
      expect(
        fake.lastSaved!['muted_until'],
        _t.add(const Duration(minutes: 45)).toUtc().toIso8601String(),
      );
      expect(fake.lastSaved!.containsKey('strikes'), isFalse);
      expect(sent.last['text'], contains('45분'));
      await hook(h, cmd(32, '/unmute $uid'));
      expect(fake.lastSaved!['muted_until'], isNull);
      expect(fake.lastSaved!['strikes'], 0);
    });

    test('비밀 헤더가 틀리거나 없으면 거절 — 아무나 우편을 못 보낸다', () async {
      final h = hookHandler();
      expect((await hook(h, update(), k: 'wrong')).statusCode, 401);
      expect((await hook(h, update(), k: null)).statusCode, 401);
      expect(fake.lastSaved, isNull);
    });

    test('채팅 요약 번역(/ops/chat-ko) — 봇 토큰 해시가 맞아야 열린다', () async {
      final h = hookHandler();
      Future<Response> ask(String? key) async => h(
        Request(
          'POST',
          Uri.parse('http://localhost/ops/chat-ko'),
          headers: {'x-ops-key': ?key},
          body: jsonEncode({'rows': <Object>[]}),
        ),
      );
      expect((await ask(null)).statusCode, 401);
      expect((await ask('wrong')).statusCode, 401);
      // sha256('chat-ko:bot-token') — 요약 함수(ops-watchdog)와 같은 식.
      final ok = await ask(
        'a4b4f6f7e2d6e2e7f658fd1fa0f7ae9a0fc4a7dcf83caf53cc05c8d34fb44051',
      );
      expect(ok.statusCode, 200);
      expect(jsonDecode(await ok.readAsString()), {'t': <String, Object?>{}});
    });

    test('비밀값을 설정하지 않은 배포는 잠긴다', () async {
      final h = hookHandler(webhookSecret: '');
      expect((await hook(h, update(), k: '')).statusCode, 401);
      expect(fake.lastSaved, isNull);
    });

    test('다른 방·다른 알림에 단 답장·일반 메시지는 무시(200)', () async {
      final h = hookHandler();
      final otherChat = await hook(h, update(chat: '999'));
      expect(otherChat.statusCode, 200);
      await hook(h, update(id: 2, origin: '🐛 곤충키우기 (Bug Champ)\n리포트'));
      await hook(h, {
        'update_id': 3,
        'message': {
          'chat': {'id': 1025640548},
          'text': '그냥 메시지',
        },
      });
      expect(fake.lastSaved, isNull);
      expect(sent, isEmpty);
    });

    test('긴 답장은 1000자에서 자르고 방에 알린다 · 넘치면 문의 원문을 뺀다', () async {
      final h = hookHandler();
      await hook(h, update(text: '가' * 1200));
      expect(fake.lastSaved!['body'], hasLength(1000));
      expect(sent.single['text'], contains('잘림'));

      final fit = const SupportReply(userId: uid, text: '', quote: '문의');
      final nearMax = SupportReply(
        userId: uid,
        text: '나' * 990,
        quote: fit.quote,
      );
      expect(nearMax.mailBody().body, '나' * 990); // 원문을 붙이면 넘친다
      expect(nearMax.mailBody().truncated, isFalse);
    });

    group('운영 명령', () {
      Map<String, dynamic> command(
        int id,
        String text, {
        String chat = '1025640548',
      }) => {
        'update_id': id,
        'message': {
          'message_id': 500 + id,
          'chat': {'id': int.parse(chat)},
          'text': text,
        },
      };
      Map<String, dynamic> press(
        int id,
        String data, {
        String chat = '1025640548',
      }) => {
        'update_id': id,
        'callback_query': {
          'id': 'cb$id',
          'data': data,
          'message': {
            'message_id': 900,
            'chat': {'id': int.parse(chat)},
          },
        },
      };

      test('/help 는 명령 목록을 보낸다', () async {
        final h = hookHandler();
        await hook(h, command(1, '/help'));
        expect(sent.single['text'], contains('운영 명령'));
      });

      test('/mailall → 확인 버튼 → 실행하면 전체 우편이 들어간다', () async {
        final h = hookHandler();
        await hook(
          h,
          command(2, '/mailall 점검 보상 | 불편을 드려 죄송합니다 | 젤리 100 골드 5만'),
        );
        expect(fake.lastSaved, isNull, reason: '확인 전에는 아무것도 보내지 않는다');
        final ask = sent.single;
        expect(ask['text'], contains('전체 우편'));
        expect(ask['text'], contains('젤리 100'));
        final keys = fake.settings.keys.where(
          (k) => k.startsWith('tg_pending:'),
        );
        expect(keys.length, 1);
        final id = keys.single.substring('tg_pending:'.length);
        final buttons =
            ((ask['reply_markup'] as Map)['inline_keyboard'] as List).first
                as List;
        expect((buttons.first as Map)['callback_data'], 'ok:$id');

        await hook(h, press(3, 'ok:$id'));
        final row = fake.lastSaved!;
        expect(row['user_id'], isNull);
        expect(row['title'], '점검 보상');
        expect(row['jelly'], 100);
        expect(row['gold'], 50000);
        expect(fake.settings.containsKey('tg_pending:$id'), isFalse);
        expect(sent.last['text'], contains('우편 발송'));

        // 두 번 눌러도 한 번만.
        fake.lastSaved = null;
        await hook(h, press(4, 'ok:$id'));
        expect(fake.lastSaved, isNull);
        expect(sent.last['text'], contains('이미 처리'));
      });

      test('취소를 누르면 실행하지 않는다', () async {
        final h = hookHandler();
        await hook(h, command(5, '/notice 점검 안내 | 오늘 밤 점검'));
        final id = fake.settings.keys.single.substring('tg_pending:'.length);
        await hook(h, press(6, 'no:$id'));
        expect(fake.lastSaved, isNull);
        expect(sent.last['text'], contains('취소'));
      });

      test('보상 오타는 확인 창 전에 거절한다', () async {
        final h = hookHandler();
        await hook(h, command(7, '/mailall 보상 | 본문 | 젤리리 100'));
        expect(fake.settings, isEmpty);
        expect(sent.single['text'], contains('못 읽었습니다'));
      });

      test('다른 방의 명령·버튼은 무시한다', () async {
        final h = hookHandler();
        await hook(h, command(8, '/mailall 해킹 | 본문 | 젤리 9999', chat: '777'));
        await hook(h, press(9, 'ok:whatever', chat: '777'));
        expect(sent, isEmpty);
        expect(fake.settings, isEmpty);
      });

      test('/chatmin 은 채팅 요약 기준을 저장한다', () async {
        final h = hookHandler();
        await hook(h, command(10, '/chatmin 12'));
        expect(fake.settings['chat_summary_min'], '12');
      });
    });

    test('텔레그램이 같은 update 를 다시 보내도 우편은 한 통', () async {
      final h = hookHandler();
      await hook(h, update(id: 5));
      fake.lastSaved = null;
      await hook(h, update(id: 5));
      expect(fake.lastSaved, isNull);
      expect(sent.length, 1);
    });
  });
  group('길드 미션', () {
    test('혼자 바로 성공 → 보상 받기가 서버 세이브에 재료·화석을 넣는다', () async {
      final guilds = MemoryGuildStore(clock: () => _t);
      final g = await guilds.insertGuild(
        name: '장수풍뎅이단',
        lang: 'ko',
        leader: 'user-1',
        maxMembers: 20,
        joinMode: GuildJoinMode.open,
      );
      await guilds.insertMember(g!.id, 'user-1', GuildRole.leader);
      final missions = MemoryGuildMissionStore();
      final h = handler(guildStore: guilds, guildMissionStore: missions);
      final before = mySave.materialCount(MaterialKind.fossil);

      final st = await post(h, '/guild/mission/start', {
        'slot': 0,
        'wait': 60,
        'power': 1000,
      }, token: makeToken());
      expect(st.statusCode, 200);

      final res = await post(h, '/guild/mission/claim', {}, token: makeToken());
      expect(res.statusCode, 200);
      final body = jsonDecode(await res.readAsString()) as Map;
      expect(body['missions'], 1);
      final fossil = (body['granted'] as Map)['fossil'] as int;
      expect(fossil, greaterThan(0));
      final saved = SaveGame.fromJson(
        migrateToCurrent((fake.lastSaved!['data'] as Map).cast()),
      );
      expect(saved.materialCount(MaterialKind.fossil), before + fossil);

      final again = await post(
        h,
        '/guild/mission/claim',
        {},
        token: makeToken(),
      );
      expect(again.statusCode, 409, reason: '두 번은 못 받는다');
    });
  });

  group('길드 상점', () {
    test('사면 코인이 빠지고 서버 세이브에 화석이 들어간다', () async {
      final guilds = MemoryGuildStore(clock: () => _t);
      final g = await guilds.insertGuild(
        name: '상점길드',
        lang: 'ko',
        leader: 'user-1',
        maxMembers: 20,
        joinMode: GuildJoinMode.open,
      );
      await guilds.insertMember(g!.id, 'user-1', GuildRole.leader);
      await guilds.addCoins('user-1', 100);
      final h = handler(guildStore: guilds);
      final before = mySave.materialCount(MaterialKind.fossil);
      final res = await post(h, '/guild/shop/buy', {
        'itemId': 'fossil',
      }, token: makeToken());
      expect(res.statusCode, 200);
      final body = jsonDecode(await res.readAsString()) as Map;
      final n = (body['granted'] as Map)['fossil'] as int;
      final saved = SaveGame.fromJson(
        migrateToCurrent((fake.lastSaved!['data'] as Map).cast()),
      );
      expect(saved.materialCount(MaterialKind.fossil), before + n);
      expect(body['myCoins'], lessThan(100));
    });
  });

  group('길드 출석 표 · 길드원 정보', () {
    Future<MemoryGuildStore> inGuild() async {
      final guilds = MemoryGuildStore(clock: () => _t);
      final g = await guilds.insertGuild(
        name: '출석길드',
        lang: 'ko',
        leader: 'user-1',
        maxMembers: 20,
        joinMode: GuildJoinMode.open,
      );
      await guilds.insertMember(g!.id, 'user-1', GuildRole.leader);
      return guilds;
    }

    test('큰 보상 일차 — 화석·요정 가루가 서버 세이브에 들어가고 save 가 온다', () async {
      final guilds = await inGuild();
      final h = handler(guildStore: guilds);
      final before = mySave.materialCount(MaterialKind.fossil);
      final res = await post(h, '/guild/donate', {}, token: makeToken());
      expect(res.statusCode, 200);
      final body = jsonDecode(await res.readAsString()) as Map;
      expect((body['attend'] as Map)['day'], 1);
      expect((body['attend'] as Map)['coins'], 10 + 5);
      expect(body['attendCount'], 1);
      expect(body['save'], isA<Map>());
      final saved = SaveGame.fromJson(
        migrateToCurrent((fake.lastSaved!['data'] as Map).cast()),
      );
      expect(saved.materialCount(MaterialKind.fossil), before + 3);
      expect(saved.fairy.dust, mySave.fairy.dust + 4);
      expect(guilds.memberRows['user-1']!.coins, 15);
      final again = await post(h, '/guild/donate', {}, token: makeToken());
      expect(again.statusCode, 409, reason: '하루 한 번');
    });

    test('길드원 정보 — 같은 길드면 세이브 요약(통째 아님) · 다른 길드면 403', () async {
      final guilds = await inGuild();
      final other = await guilds.insertGuild(
        name: '남의길드',
        lang: 'ko',
        leader: 'user-2',
        maxMembers: 20,
        joinMode: GuildJoinMode.open,
      );
      await guilds.insertMember(other!.id, 'user-2', GuildRole.leader);
      final h = handler(guildStore: guilds);
      final res = await get(h, '/guild/member/user-1', token: makeToken());
      expect(res.statusCode, 200);
      final body = jsonDecode(await res.readAsString()) as Map;
      expect((body['member'] as Map)['role'], 'leader');
      final sum = body['summary'] as Map;
      expect(sum['level'], mySave.level);
      expect(sum['stage'], mySave.stageNumber);
      expect(sum.containsKey('pets'), isTrue);
      expect(sum.containsKey('equipment'), isTrue);
      // 세이브를 통째로 보내지 않는다(곤충 목록·재료·구매 기록 등).
      expect(sum.containsKey('bugs'), isFalse);
      expect(sum.containsKey('materials'), isFalse);
      final denied = await get(h, '/guild/member/user-2', token: makeToken());
      expect(denied.statusCode, 403);
    });
  });

  group('길드 개설(젤리 500)', () {
    SaveGame withJelly(int n) => mySave.copyWith(
      materials: {...mySave.materials, MaterialKind.jelly: n},
    );

    test('만들면 서버 세이브에서 젤리 500이 빠진다', () async {
      final guilds = MemoryGuildStore(clock: () => _t);
      final h = handler(save: withJelly(550), guildStore: guilds);
      final res = await post(h, '/guild/create', {
        'name': '장수풍뎅이단',
        'lang': 'ko',
        'joinMode': 'open',
      }, token: makeToken());
      expect(res.statusCode, 200);
      final body = jsonDecode(await res.readAsString()) as Map;
      expect((body['guild'] as Map)['name'], '장수풍뎅이단');
      // 앱은 응답의 세이브를 그대로 채택한다(젤리만 빼면 저장 횟수가 어긋난다).
      expect(
        SaveGame.fromJson(
          migrateToCurrent((body['save'] as Map).cast()),
        ).materialCount(MaterialKind.jelly),
        50,
      );
      final saved = SaveGame.fromJson(
        migrateToCurrent((fake.lastSaved!['data'] as Map).cast()),
      );
      expect(saved.materialCount(MaterialKind.jelly), 50);
    });

    test('문장 — 정수 1~10 만 받는다(아니면 400, 젤리 안 씀)', () async {
      final guilds = MemoryGuildStore(clock: () => _t);
      final h = handler(save: withJelly(550), guildStore: guilds);
      for (final bad in [11, '3', 2.5]) {
        final res = await post(h, '/guild/create', {
          'name': '장수풍뎅이단',
          'emblem': bad,
        }, token: makeToken());
        expect(res.statusCode, 400, reason: '$bad');
      }
      expect(guilds.guilds, isEmpty);
      expect(fake.lastSaved, isNull);
      final res = await post(h, '/guild/create', {
        'name': '장수풍뎅이단',
        'emblem': 4,
      }, token: makeToken());
      expect(res.statusCode, 200);
      final body = jsonDecode(await res.readAsString()) as Map;
      expect((body['guild'] as Map)['emblem'], 4);
    });

    test('젤리가 모자라면 길드도 안 생기고 세이브도 안 건드린다', () async {
      final guilds = MemoryGuildStore(clock: () => _t);
      final h = handler(save: withJelly(499), guildStore: guilds);
      final res = await post(h, '/guild/create', {
        'name': '장수풍뎅이단',
      }, token: makeToken());
      expect(res.statusCode, 409);
      expect(guilds.guilds, isEmpty);
      expect(fake.lastSaved, isNull);
    });

    test('이름이 겹쳐 실패하면 젤리를 쓰지 않는다', () async {
      final guilds = MemoryGuildStore(clock: () => _t);
      await guilds.insertGuild(
        name: '장수풍뎅이단',
        lang: 'ko',
        leader: 'someone',
        maxMembers: 20,
        joinMode: GuildJoinMode.open,
      );
      final h = handler(save: withJelly(800), guildStore: guilds);
      final res = await post(h, '/guild/create', {
        'name': '장수풍뎅이단',
      }, token: makeToken());
      expect(res.statusCode, 409);
      expect(fake.lastSaved, isNull);
    });
  });
}

/// 텔레그램 Bot API 가짜 — 보낸 본문만 모은다.
class _TelegramFake extends http.BaseClient {
  _TelegramFake(this.sent);
  final List<Map<String, dynamic>> sent;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final raw = await request.finalize().bytesToString();
    sent.add(jsonDecode(raw) as Map<String, dynamic>);
    return http.StreamedResponse(Stream.value(utf8.encode('{"ok":true}')), 200);
  }
}
