import 'dart:convert';
import 'dart:math';
import 'dart:io' show Platform, stderr;

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'package:core_battle/core_battle.dart';
import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';

import 'actions.dart';
import 'admin_page.dart';
import 'auth.dart';
import 'battle_session.dart';
import 'chat_translate.dart';
import 'duel_session.dart';
import 'game_config.dart';
import 'guild_actions.dart';
import 'guild_boss_actions.dart';
import 'guild_boss_store.dart';
import 'guild_gift_actions.dart';
import 'guild_gift_store.dart';
import 'guild_member_summary.dart';
import 'guild_mission_actions.dart';
import 'guild_mission_store.dart';
import 'guild_routes.dart';
import 'guild_store.dart';
import 'guild_war_actions.dart';
import 'guild_war_store.dart';
import 'state_store.dart';
import 'ops_monitor.dart';
import 'support.dart';
import 'telegram_admin.dart';
import 'verifier.dart';

/// 서버 설정. 전부 환경변수에서 온다 — 코드·저장소에 비밀을 두지 않는다.
class ServerConfig {
  ServerConfig({
    required this.supabaseUrl,
    required this.serviceRoleKey,
    required this.anonKey,
  });

  final String supabaseUrl;
  final String serviceRoleKey;

  /// Edge Function 호출용(공개값).
  final String anonKey;

  /// JWT 발급자 — 프로젝트 URL 로부터 유도한다.
  String get issuer => '$supabaseUrl/auth/v1';

  /// 환경변수에서 읽는다. 하나라도 없으면 예외(조용히 뜨는 것보다 낫다).
  factory ServerConfig.fromEnv(Map<String, String> env) {
    String need(String k) {
      final v = env[k];
      if (v == null || v.isEmpty) {
        throw StateError('환경변수 $k 가 없습니다');
      }
      return v;
    }

    // JWT 시크릿은 필요 없다 — 비대칭(ES256) 서명이라 공개키(JWKS)로 검증한다.
    return ServerConfig(
      supabaseUrl: need('SUPABASE_URL'),
      serviceRoleKey: need('SUPABASE_SERVICE_ROLE_KEY'),
      anonKey: need('SUPABASE_ANON_KEY'),
    );
  }
}

/// 요청 컨텍스트에 담긴 인증 사용자 키.
const _userKey = 'authedUser';

/// 인증 미들웨어 — 통과하지 못하면 401. 세부 사유는 응답에 담지 않는다
/// (공격자에게 어디까지 맞았는지 알려주지 않기 위해).
Middleware requireAuth(SupabaseJwtVerifier verifier) {
  return (Handler inner) {
    return (Request req) async {
      final result = await verifier.verifyHeader(req.headers['authorization']);
      if (!result.isOk) {
        return Response.unauthorized(
          jsonEncode({'error': 'unauthorized'}),
          headers: {'content-type': 'application/json'},
        );
      }
      return inner(req.change(context: {_userKey: result.user!}));
    };
  };
}

AuthedUser userOf(Request req) => req.context[_userKey]! as AuthedUser;

/// 원 요청의 Bearer 토큰(Edge Function 에 그대로 전달할 용도).
String _jwtOf(Request req) =>
    (req.headers['authorization'] ?? '').replaceFirst('Bearer ', '').trim();

/// 저장된 방어팀 스냅샷 → 전투 유닛.
BattleBug _defenderToBattleBug(
  Map<String, dynamic> d,
  int index,
  Map<String, Species> speciesById,
  String locale,
) {
  final sp = speciesById[d['sp']?.toString() ?? ''];
  return BattleBug(
    id: 'foe-$index',
    // ⚠️ 앱이 보낸 표시 언어로 굽는다. 'ko' 고정이면 영어·일본어 유저에게
    // 상대 이름만 한글로 나간다(2026-08-27 수정).
    name: sp?.name.resolve(locale) ?? '???',
    element: Element.fromKey(d['el']?.toString() ?? 'wood'),
    temperament: Temperament.fromKey(d['tm']?.toString() ?? 'steadfast'),
    preferredStance: sp == null
        ? Stance.attack
        : preferredStanceOf(sp.specialty),
    maxHp: (d['hp'] as num?)?.toDouble() ?? 100,
    atk: (d['atk'] as num?)?.toDouble() ?? 10,
    def: (d['def'] as num?)?.toDouble() ?? 10,
    spd: (d['spd'] as num?)?.toDouble() ?? 10,
  );
}

/// 상대 1마리 직렬화 — 앱이 **서버가 싸운 것과 똑같은 상대**를 그려야 한다.
/// 야생은 서버가 만들므로 앱이 따로 만들면 연출과 결과가 갈린다.
/// 상대 1마리의 표시 정보. [skin] 은 그 유저가 산 스킨 효과 키.
///
/// 스킨은 남이 봐야 사고 싶어진다(2026-08-19) — 그림에만 쓰는 값이라
/// 전투 계산에는 일절 들어가지 않는다.
Map<String, dynamic> _foeJson(BattleBug b, String speciesId, {String? skin}) =>
    {
      'id': b.id,
      'sp': speciesId,
      if (skin != null) 'skin': skin,
      'name': b.name,
      'el': b.element.key,
      'tm': b.temperament.key,
      'stance': b.preferredStance.name,
      'hp': b.maxHp,
      'atk': b.atk,
      'def': b.def,
      'spd': b.spd,
    };

/// 옛 방어팀 행(앱이 올린 스탯) → 결투 유닛. 사이즈 기록이 없으니 그 종의 중간 크기.
/// 방어 순서(`pvpDefenseIds`)가 없는 상대에게만 쓰는 폴백이다.
DuelBug _legacyDefenderToDuel(
  Map<String, dynamic> d,
  int index,
  Map<String, Species> speciesById,
  String locale,
) {
  final b = _defenderToBattleBug(d, index, speciesById, locale);
  final sp = speciesById[d['sp']?.toString() ?? ''];
  final mid = sp == null ? 50.0 : (sp.sizeMinMm + sp.sizeMaxMm) / 2;
  return DuelBug.fromBattleBug(
    b,
    speciesId: sp?.id ?? '',
    sizeMm: mid,
    specialty: sp?.specialty ?? Specialty.strike,
    // 옛 행은 실제 크기를 모른다 — 중간 크기 배율로 덜어낸다(결투에서 크기는 무게로만).
    sizeStatMult: sp == null
        ? 1
        : sizeToStatMultiplier(mid, sp.sizeMinMm, sp.sizeMaxMm),
  );
}

/// 결투 상대 1마리의 표시 정보 — 앱이 서버가 싸운 것과 같은 상대를 그린다.
/// [skin] 은 그림에만 쓴다(전투 계산에는 안 들어간다).
/// [variant] 는 이색 키(`rainbow`/`albino`) — 이색이면 앱이 스킨 대신 이색으로 그린다.
Map<String, dynamic> _duelFoeJson(DuelBug b, {String? skin, String? variant}) =>
    {
      ...b.toJson(),
      if (skin != null) 'skin': skin,
      if (variant != null) 'variant': variant,
    };

/// 곤충의 이색 키 — 이색이 아니면(또는 곤충을 모르면) null(응답에서 키를 뺀다).
String? _variantKeyOf(IndividualBug? b) =>
    b == null || b.variant == BugVariant.none ? null : b.variant.key;

/// 방어 순서([SaveGame.pvpDefenseIds]) 그대로 그 곤충들의 이색 키.
/// [defenderDuelTeam] 이 같은 순서로 팀을 만들므로 인덱스가 맞는다.
List<String?> _defenseVariants(SaveGame opp) {
  final byId = {for (final b in opp.bugs) b.id: b};
  return [for (final id in opp.pvpDefenseIds) _variantKeyOf(byId[id])];
}

/// 남에게 보이는 스킨(이름 옆 뱃지, 2026-10-08) — 그 사람이 산 **곤충 스킨**만,
/// iap.json `skins` 순서대로. 아레나 테마처럼 곤충이 아닌 스킨(`speciesPrefix` 없음)은 뺀다.
/// 근거는 서버 소유 필드 `ownedSkins` 라 위조할 수 없다.
List<String> publicSkinsOf(SaveGame s, IapConfig iap) => [
  for (final d in iap.skins)
    if (d.speciesPrefix != null && s.ownedSkins.contains(d.id)) d.id,
];

/// 곤충 한 마리 **실전 전투력**(앱과 같은 [DuelBug.powerIn], 2026-10-10) — 후보·프로필 비교·안 싸운 상대 점수 구간.
double _duelPower(DuelBug b, GameActions actions) =>
    b.powerIn(actions.duelParams);

/// 방어팀 행의 스킨 효과 키(`gold`/`albino`). 없으면 null.
///
/// 앱이 등록할 때 실어 보낸 값을 그대로 돌려준다 — **그림에만 쓴다.**
/// 클라가 주장하는 값이라 위조할 수 있지만 이득이 0 이라 위조할 이유가 없다.
String? _defenderSkin(Map<String, dynamic> d) => d['skin']?.toString();

/// 세션 id — 추측 불가능해야 한다(남의 세션을 찍어보지 못하게).
/// 유저마다 하나인 "다음 결투 경기장" 줄의 id(세션 표 재사용 — 32자 16진수, 유저 id 에서 첫 글자만 바꾼다).
String _duelArenaRowId(String userId) {
  final hex = userId.replaceAll('-', '').toLowerCase();
  if (hex.length != 32) return _newSessionId();
  return '${hex[0] == 'a' ? 'b' : 'a'}${hex.substring(1)}';
}

/// 유저마다 하나인 "마지막 연습 결투 시각" 줄의 id(2026-11-10) — 경기장 줄(a/b)과 겹치지 않게 첫 글자를 c/d 로.
String _practiceRowId(String userId) {
  final hex = userId.replaceAll('-', '').toLowerCase();
  if (hex.length != 32) return _newSessionId();
  return '${hex[0] == 'c' ? 'd' : 'c'}${hex.substring(1)}';
}

/// 유저마다 하나인 "방어 기록" 줄의 id(2026-12-27) — 위 두 줄과 겹치지 않게 첫 글자를 e/f 로.
String _defenseRowId(String userId) {
  final hex = userId.replaceAll('-', '').toLowerCase();
  if (hex.length != 32) return _newSessionId();
  return '${hex[0] == 'e' ? 'f' : 'e'}${hex.substring(1)}';
}

/// 방어 기록에 남기는 최근 경기 수.
const _kDefenseLogMax = 20;

/// 연습 결투 사이 최소 간격 — 서버 계산을 계속 돌리지 못하게.
const _kPracticeGap = Duration(seconds: 20);

/// 낡은 기기 업로드 거절(`stale_save` + 저장본)을 아는 앱의 세이브 기능 수준(1.0.28 = 30, 2026-11-12).
/// 그보다 낮은 앱에는 `session_taken` 으로 답한다 — 그 앱이 아는 유일한 "이 기기 세이브는 낡았다" 응답이다.
const _kStaleSaveFeat = 30;

String _newSessionId() {
  final r = Random.secure();
  return List<int>.generate(
    16,
    (_) => r.nextInt(256),
  ).map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}

/// 결투 seed — 추측 불가능해야 한다. 요청 시각(마이크로초)으로 만들면 첫 판 궤적에서
/// 몇 분 만에 역산돼 다음 판 게이지 결과를 미리 볼 수 있었다(2026-09-30 점검).
final Random _seedRng = Random.secure();
int _secureSeed() => _seedRng.nextInt(0x7fffffff);

/// 앱이 탭 반격(훈련 v2 §4)을 아는가 — 본문 `clutch: true` 또는 헤더 `x-bc-clutch: 1`.
/// 모르는 앱(1.0.17 이하)에게 위기에서 멈춘 판을 주면 재생이 끊기므로, 알리지 않으면 자동 점수로 끝까지 계산한다.
bool _clutchCapable(Request req, Map<String, dynamic> body) =>
    body['clutch'] == true || req.headers['x-bc-clutch'] == '1';

/// 탭 반격 시험 계정(환경변수 `CLUTCH_TEST_USERS` — 쉼표로 구분한 user id). 출시 전 실기 확인용.
final Set<String> _clutchTestUsers = {
  for (final x in (Platform.environment['CLUTCH_TEST_USERS'] ?? '').split(','))
    if (x.trim().isNotEmpty) x.trim(),
};

/// [userId] 가 시험 계정이면 [f] 동안만 탭 반격을 켠다([GameActions.clutchTestUser]). [f] 는 **동기** 호출이어야 한다.
T _asClutchTester<T>(GameActions actions, String userId, T Function() f) {
  actions.clutchTestUser = _clutchTestUsers.contains(userId);
  try {
    return f();
  } finally {
    actions.clutchTestUser = false;
  }
}

/// 명예의 전당 명단 상한. 참가자 전원을 싣되 끝없이 늘지 않게 막는다.
const _hallLimit = 500;

/// 명예의 전당 명단을 다시 읽기까지의 시간.
const _hallCacheTtl = Duration(minutes: 10);

(int, Map<String, dynamic>) _jsonTuple(
  Map<String, dynamic> body, {
  int status = 200,
}) => (status, body);

final _uuidRe = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
);

Response _json(Map<String, dynamic> body, {int status = 200}) => Response(
  status,
  body: jsonEncode(body),
  headers: {'content-type': 'application/json'},
);

/// 라우터 구성.
// ── 왕중왕전(2026-11-10) 공용 도우미 ─────────────────────────────────
// shortcut: 결과 캐시는 인스턴스 메모리(최근 12주) — 인스턴스가 늘거나 재시작하면 다시 계산한다(같은 seed·같은 참가 기록이라 같은 결과).
final _kotkCache =
    <String, ({KotkResult result, List<Map<String, dynamic>> rows})>{};

/// 캐시를 넣은 시각 — [_kKotkCacheTtl] 이 지나면 저장된 결과를 다시 읽는다(운영이 실격 처리하면 다른 인스턴스도 따라오게).
final _kotkCacheAt = <String, DateTime>{};
const _kKotkCacheTtl = Duration(minutes: 10);

/// 결과가 **확정**됐나 — 접수가 닫힌 뒤 24시간(다음 주 월 09시)이 지났으면(2026-11-12 사장님 확정: 조작한 곤충이
/// 정직한 곤충을 표본으로 만드는 일을 운영이 먼저 확인한다). 그동안 대진은 보이지만 표본·보상은 반영하지 않는다.
/// 개발자 서버의 `KOTK_FORCE_CLOSED=1` 은 바로 확정한다.
bool _kotkConfirmed(String week, DateTime t, BattleConfig battle) =>
    Platform.environment['KOTK_FORCE_CLOSED'] == '1' ||
    week != abyssWeekId(t, battle);

int _kotkSeed(String week) {
  var h = 17;
  for (final c in week.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return h;
}

/// 그 주 접수가 닫혔나 — 지난주이거나, 이번 주 결투 시즌 정산 기간(일 09시~)이면.
bool _kotkClosed(String week, DateTime t, BattleConfig battle) =>
    week != abyssWeekId(t, battle) || _kotkEntryClosed(t, battle);

/// 이번 주 접수가 닫혔나 — 결투 시즌 정산 기간(일 09시~)이면.
/// 개발자 서버만 `KOTK_FORCE_CLOSED=1` 로 지금 닫을 수 있다(일요일을 기다리지 않고 결과·표본을 확인하려고).
/// ⚠️ 운영 서버에는 넣지 않는다 — 넣으면 그 주 접수가 바로 닫히고 결과가 확정된다.
bool _kotkEntryClosed(DateTime t, BattleConfig battle) =>
    Platform.environment['KOTK_FORCE_CLOSED'] == '1' || seasonClosed(t, battle);

/// 그 주가 아직 **준비 중**인가(제1회 전, battle.json → kotk.firstWeek, 2026-11-12 사장님 확정).
/// 개발자 서버만 `KOTK_IGNORE_START=1` 로 지금 열 수 있다(첫 회차 전에 확인하려고). ⚠️ 운영 서버에는 넣지 않는다.
bool _kotkPreparing(String week, BattleConfig battle) =>
    Platform.environment['KOTK_IGNORE_START'] != '1' &&
    battle.kotk.roundOf(week) == null;

/// 접수가 닫힌 주의 대진·결과(참가 기록 스냅샷으로 다시 계산). 아직 접수 중이면 null.
Future<({KotkResult result, List<Map<String, dynamic>> rows})?> _kotkResultOf(
  StateStore store,
  GameActions actions,
  String week,
  DateTime t,
) async {
  if (!_kotkClosed(week, t, actions.config.battle)) return null;
  final hit = _kotkCache[week];
  final hitAt = _kotkCacheAt[week];
  if (hit != null && hitAt != null && t.difference(hitAt) < _kKotkCacheTtl) {
    return hit;
  }
  final rows = await store.kotkEntries(week);
  final entrants = [
    for (final r in rows)
      KotkEntrant(
        userId: '${r['user_id']}',
        bug: DuelBug.fromJson(Map<String, dynamic>.from(r['bug'] as Map)),
        power: (r['power'] as num?)?.toDouble() ?? 0,
      ),
  ];
  // 확정 결과를 먼저 읽는다(2026-11-12 점검) — 다시 계산만 하던 시절엔 결과가 나온 뒤 결투 수치·엔진을 고쳐
  // 배포하면 새 인스턴스가 다른 대진을 내 우승자가 둘이 되거나 이미 표본이 된 사람과 어긋났다.
  // 표가 없으면(SQL 전) 예전처럼 계산만 한다.
  KotkResult? res;
  var canStore = true;
  try {
    res = _kotkFromJson(await store.kotkResult(week), entrants);
  } on StateStoreException catch (e) {
    canStore = false;
    stderr.writeln('[kotk] 확정 결과 읽기 실패(다시 계산): $e');
  }
  if (res == null) {
    res = runKotk(
      seed: _kotkSeed(week),
      entrants: entrants,
      params: actions.duelParams,
    );
    if (canStore && entrants.isNotEmpty) {
      try {
        await store.saveKotkResult(week, _kotkToJson(res));
        // 다른 인스턴스가 먼저 적었으면 그쪽이 진짜다.
        res = _kotkFromJson(await store.kotkResult(week), entrants) ?? res;
      } on StateStoreException catch (e) {
        stderr.writeln('[kotk] 확정 결과 저장 실패: $e');
      }
    }
  }
  if (_kotkCache.length >= 12) {
    _kotkCacheAt.remove(_kotkCache.keys.first);
    _kotkCache.remove(_kotkCache.keys.first);
  }
  _kotkCacheAt[week] = t;
  return _kotkCache[week] = (result: res!, rows: rows);
}

/// 저장할 결과 — 참가자는 user id 순서만(곤충 스냅샷은 `kotk_entries` 에 있다).
Map<String, dynamic> _kotkToJson(KotkResult r) => {
  'order': [for (final e in r.entrants) e.userId],
  'rounds': [
    for (final rd in r.rounds) [for (final m in rd) m.toJson()],
  ],
  'placement': r.placement,
};

/// 저장해 둔 결과를 참가 기록과 맞춰 되살린다. 없거나 참가 기록과 안 맞으면 null(다시 계산).
KotkResult? _kotkFromJson(Map<String, dynamic>? j, List<KotkEntrant> entrants) {
  if (j == null) return null;
  final byUser = {for (final e in entrants) e.userId: e};
  final order = [for (final x in (j['order'] as List? ?? const [])) '$x'];
  if (order.any((u) => !byUser.containsKey(u))) return null;
  return KotkResult(
    entrants: [for (final u in order) byUser[u]!],
    rounds: [
      for (final rd in (j['rounds'] as List? ?? const []))
        [
          for (final m in rd as List)
            KotkMatch.fromJson(Map<String, dynamic>.from(m as Map)),
        ],
    ],
    placement: {
      for (final e in (j['placement'] as Map? ?? const {}).entries)
        '${e.key}': (e.value as num).toInt(),
    },
  );
}

/// 참가한 주의 결과가 나왔으면 세이브에 반영한다(진 곤충은 표본). 반영할 것이 없으면 null.
Future<({SaveGame save, int? placement, int entrants})?> _kotkSettle(
  StateStore store,
  GameActions actions,
  SaveGame save,
  String userId,
) async {
  final week = save.kotkEntryWeek;
  final t = actions.now().toUtc();
  if (week == null || !_kotkConfirmed(week, t, actions.config.battle)) {
    return null;
  }
  // 준비 중인 주(제1회 전)의 참가는 정산하지 않고 풀어 준다(2026-11-12 보안 점검) — 개발자 서버 스위치
  // `KOTK_IGNORE_START` 로 같은 DB 에 들어간 참가를 운영 서버가 제1회로 정산해 뱃지·젤리를 주던 길.
  if (_kotkPreparing(week, actions.config.battle)) {
    final out = actions.kotkApply(save, week, null);
    return out == null ? null : (save: out, placement: null, entrants: 0);
  }
  final res = await _kotkResultOf(store, actions, week, t);
  if (res == null) return null;
  final place = res.result.placement[userId];
  // 참가가 적은 주는 젤리·뱃지 없음(2026-11-12 사장님 확정 — 혼자·부계정으로 매주 우승 젤리를 받던 길).
  final prize = res.rows.length >= actions.config.battle.kotk.minEntrants;
  final out = actions.kotkApply(save, week, place, prize: prize);
  if (out == null) return null;
  // 우승 — 대표 뱃지를 profiles 에(순위표·채팅). 실패해도 보상은 그대로.
  if (place == 1 && prize) {
    await _writeBadge(store, userId, bestEventBadge(out.eventBadges));
  }
  return (save: out, placement: place, entrants: res.rows.length);
}

/// 대진표 응답 — 참가자(시드 순)와 라운드별 경기. 유저 id 는 싣지 않고 내 줄에만 `me`.
Map<String, dynamic> _kotkJson(
  ({KotkResult result, List<Map<String, dynamic>> rows}) r,
  String me,
) {
  final byUser = {for (final x in r.rows) '${x['user_id']}': x};
  return {
    'entrants': [
      for (final e in r.result.entrants)
        {
          'nickname': byUser[e.userId]?['nickname'] ?? '',
          'avatar': ?byUser[e.userId]?['avatar'],
          'species': byUser[e.userId]?['species_id'],
          'name': e.bug.name,
          'power': e.power,
          'place': ?r.result.placement[e.userId],
          if (e.userId == me) 'me': true,
        },
    ],
    'rounds': [
      for (final rd in r.result.rounds) [for (final m in rd) m.toJson()],
    ],
  };
}

Handler buildHandler({
  required ServerConfig config,
  required StateStore store,

  /// 테스트에서 가짜 키셋을 주입하기 위한 훅. 운영에서는 null.
  SupabaseJwtVerifier? jwtVerifier,

  /// 게임 데이터·액션. 없으면 쓰기 엔드포인트가 노출되지 않는다(읽기 전용).
  GameConfig? gameConfig,
  Map<String, Species>? speciesById,
  ReceiptVerifier? receiptVerifier,
  DateTime Function()? clock,

  /// 운영 패널 키. 생략하면 환경변수 `ADMIN_KEY`(운영), 비어 있으면 패널 잠김.
  String? adminKey,

  /// 운영자 채팅을 보낼 계정 uuid. 생략하면 환경변수 `ADMIN_CHAT_USER_ID`.
  String? adminChatUserId,

  /// 문의를 텔레그램으로 밀어 주는 알림기. 생략하면 환경변수에서 만든다
  /// (`TELEGRAM_BOT_TOKEN`·`TELEGRAM_CHAT_ID`). 토큰이 없으면 조용히 꺼진다.
  SupportNotifier? supportNotifier,

  /// 운영 감시(오류 급증·상한에 잘린 업로드·위조·큰 세이브). 생략하면 문의 봇으로 보낸다
  /// (봇 토큰이 없으면 세기만 하고 보내지 않는다).
  OpsMonitor? opsMonitor,

  /// 길드 테이블. 생략하면 Supabase(테스트는 메모리 구현을 넣는다).
  GuildStore? guildStore,
  GuildMissionStore? guildMissionStore,
  GuildBossStore? guildBossStore,
  GuildWarStore? guildWarStore,
  GuildGiftStore? guildGiftStore,

  /// 채팅 번역 호출. 생략하면 구글 번역(테스트는 가짜를 넣는다).
  TranslateTexts? translateTexts,

  /// 이 미만의 세이브 기능 레벨(`feat`) 업로드를 받지 않는다. 생략하면 환경변수 `MIN_SAVE_FEAT`(0 = 끔).
  int? minSaveFeat,
}) {
  final support = supportNotifier ?? SupportNotifier();
  final saveFeatFloor =
      minSaveFeat ??
      int.tryParse(Platform.environment['MIN_SAVE_FEAT'] ?? '') ??
      0;
  final ops = opsMonitor ?? OpsMonitor(send: (t) => support.notify(t));
  final verifier =
      jwtVerifier ?? SupabaseJwtVerifier.forProject(config.supabaseUrl);

  final public = Router()
    // 헬스체크 — 인증 없이 접근 가능해야 한다.
    //
    // ⚠️ `/healthz` 를 쓰면 안 된다. Google Cloud 인프라가 그 경로를
    //    가로채서 컨테이너까지 요청이 오지 않는다(실제로 404 를 받았다).
    ..get('/health', (Request _) => Response.ok('ok'))
    // 운영 관리 패널(HTML). 여기서는 **키를 요구하지 않는다** — 로그인 폼일
    // 뿐이고, 데이터에 닿는 /admin/* 요청이 키를 검사한다.
    ..get(
      '/admin',
      (Request _) => Response.ok(
        adminHtml,
        headers: {'content-type': 'text/html; charset=utf-8'},
      ),
    )
    // 앱 버전 안내 — **인증 없이**(앱이 시작 즉시, 로그인 전에도 확인).
    //   min    = 이 미만이면 강제 업데이트(막힘). 서버 규약이 깨질 때 올린다.
    //   latest = 이 미만이면 권장 업데이트(닫기 가능).
    // 값은 Cloud Run 환경변수로 관리 → 재배포 없이 gcloud run update 로 바꾼다.
    ..get('/version', (Request req) {
      int env(String k) => int.tryParse(Platform.environment[k] ?? '') ?? 0;
      // 스토어 심사 통과 시점이 플랫폼마다 다르다. 한쪽만 출시됐는데 양쪽에
      // 업데이트를 권하면 아직 못 받는 쪽은 **없는 업데이트**를 안내받는다.
      // 앱이 `?platform=ios|android` 를 보내면 그쪽 값을 쓰고, 없거나 값이
      // 설정되지 않았으면 공용 값으로 떨어진다(구버전 앱 호환).
      final p = req.url.queryParameters['platform']?.toUpperCase();
      int forPlatform(String base) {
        if (p == 'IOS' || p == 'ANDROID') {
          final v = env('${base}_$p');
          if (v > 0) return v;
        }
        return env(base);
      }

      return _json({
        'min': forPlatform('MIN_SUPPORTED_VERSION'),
        'latest': forPlatform('LATEST_VERSION'),
        // 점검 모드 — 앱이 "점검 중" 화면을 띄우고 입장을 막는다. 재배포 없이
        // `gcloud run services update --update-env-vars MAINTENANCE=1` 로 켜고
        // `MAINTENANCE=0`(또는 제거)으로 끈다.
        'maintenance': Platform.environment['MAINTENANCE'] == '1',
      });
    });

  final authed = Router()
    ..get('/state', (Request req) async {
      final user = userOf(req);
      try {
        final data = await store.load(user.id);
        return _json({
          'userId': user.id,
          'isAnonymous': user.isAnonymous,
          // 신규 유저면 null — 클라이언트가 최초 1회 업로드하거나,
          // 쓰기 액션이 들어올 때 서버가 만든다(loadOrCreate).
          'save': data,
          'serverTime': DateTime.now().toUtc().toIso8601String(),
        });
      } on StateStoreException catch (e) {
        // 세부 내용은 서버 로그에만. 클라이언트에는 일반화된 메시지.
        stderr.writeln('[state] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

  // 쓰기 액션 — 게임 설정이 주입된 경우에만 노출한다.
  if (gameConfig != null && speciesById != null) {
    // 클로저 안에서 널 승격이 유지되도록 지역 변수로 고정한다.
    final cfg = gameConfig;
    final species = speciesById;
    final actions = GameActions(
      config: cfg,
      now: clock ?? () => DateTime.now().toUtc(),
    );
    final verifier =
        receiptVerifier ?? const FixedVerifier(VerifyVerdict.unknown);

    /// 서버 세이브를 읽는다. 없으면 null.
    ///
    /// ⚠️ **없다고 해서 빈 세이브를 만들면 안 된다.** 로컬에 진행도가 있는
    /// 유저가 그 빈 세이브를 채택하면 게임이 통째로 날아간다.
    /// 서버 세이브 생성은 오직 `POST /state`(부트스트랩) 한 곳에서만 한다.
    Future<SaveGame?> loadSave(String uid) async {
      final raw = await store.load(uid);
      if (raw == null) return null;
      // ⚠️ 사냥터 세대 리셋(applyZoneEpoch)은 **서버에서 하지 않는다.**
      // 2026-09-14 여기서 돌렸다가 구버전 앱을 쓰는 실유저의 진행도가
      // 동기화 한 번에 1 로 떨어졌다(준범 st 978 → 1). 리셋은 새 앱이 자기
      // 로드에서만 하고, 서버는 그 결과를 받는다.
      // 암컷 크기는 읽는 순간 한 번 새 범위로(멱등, 2026-10-24 §12 암수) — 곤충을 넣는 경로의 이중 이전 방지.
      return migrateFemaleSizes(
        SaveGame.fromJson(migrateToCurrent(raw)),
        (id) => species[id],
      );
    }

    // 길드(1.0.15) — 상태는 서버 테이블이 소유한다(세이브에 없음).
    // 길드전 첫 주는 환경변수가 guild.json 을 덮는다(운영이 재빌드 없이 연다).
    final guildCfg = guildConfigWithStartWeekEnv(
      cfg.guild,
      Platform.environment['GUILD_WAR_START_WEEK'],
    );
    final gStore =
        guildStore ??
        SupabaseGuildStore(
          supabaseUrl: config.supabaseUrl,
          serviceRoleKey: config.serviceRoleKey,
        );
    final guildActions = GuildActions(
      store: gStore,
      config: guildCfg,
      rules: cfg.chatRules,
      now: actions.now,
    );
    // 결투 방어팀(서버 편성 검증을 거친 것) — 길드 보스 피해·길드전 7일차 공용.
    Future<List<DuelBug>?> defenseTeamOf(String uid) async {
      final raw = await store.load(uid);
      if (raw == null) return null;
      return actions.defenderDuelTeam(
        SaveGame.fromJson(migrateToCurrent(raw)),
        fill: true,
        speciesById: species,
        petConfig: cfg.pet,
        enhance: cfg.enhance,
      );
    }

    final guildWar = GuildWarActions(
      guilds: gStore,
      store:
          guildWarStore ??
          SupabaseGuildWarStore(
            supabaseUrl: config.supabaseUrl,
            serviceRoleKey: config.serviceRoleKey,
          ),
      config: guildCfg,
      now: actions.now,
      teamOf: defenseTeamOf,
      rules: cfg.chatRules,
      duelParams: actions.duelParams,
      addExp: guildActions.addExp,
    );
    final guildGifts = GuildGiftActions(
      guilds: gStore,
      store:
          guildGiftStore ??
          SupabaseGuildGiftStore(
            supabaseUrl: config.supabaseUrl,
            serviceRoleKey: config.serviceRoleKey,
          ),
      config: guildCfg,
      now: actions.now,
    );
    mountGuildRoutes(
      authed,
      gifts: guildGifts,
      war: guildWar,
      missions: GuildMissionActions(
        guilds: gStore,
        store:
            guildMissionStore ??
            SupabaseGuildMissionStore(
              supabaseUrl: config.supabaseUrl,
              serviceRoleKey: config.serviceRoleKey,
            ),
        config: guildCfg,
        run: cfg.run,
        now: actions.now,
        addExp: guildActions.addExp,
        // 길드전 — 미션 성공·도움은 1~6일차 매일 점수.
        onWarAction: guildWar.recordServerAction,
        extraStarts: guildGifts.extraStarts,
      ),
      boss: GuildBossActions(
        guilds: gStore,
        store:
            guildBossStore ??
            SupabaseGuildBossStore(
              supabaseUrl: config.supabaseUrl,
              serviceRoleKey: config.serviceRoleKey,
            ),
        config: guildCfg,
        now: actions.now,
        addExp: guildActions.addExp,
        // 피해 = 결투 방어팀 전투력(서버 편성 검증을 거친 값 — 설계 A안).
        teamPowerOf: (uid) async {
          final team = await defenseTeamOf(uid);
          if (team == null || team.isEmpty) return null;
          return team.fold<double>(0, (a, x) => a + _duelPower(x, actions));
        },
        // 길드전 6일차(보스) 점수 — 서버가 확정한 공격만 센다.
        onDamage: (uid, gid, dmg) =>
            guildWar.recordServerAction(uid, 'bossAttack'),
      ),
      fairy: cfg.fairy,
      run: cfg.run,
      guild: guildActions,
      userIdOf: (req) => userOf(req).id,
      loadSave: (uid) => loadSave(uid),
      spendJelly: (save, n) {
        final r = actions.spendJelly(save, n, reason: 'guild_create');
        return r.isOk ? r.save : null;
      },
      storeSave: (uid, save) => store.save(uid, save.toJson()),
      // 길드원 정보 시트 — 그 사람 세이브의 요약 + 서버가 검증한 결투 방어팀(`/pvp/profile` 과 같은 모양).
      memberSummary: (uid) async {
        final save = await loadSave(uid);
        if (save == null) return null;
        final built = actions.defenderDuelTeam(
          save,
          speciesById: species,
          petConfig: cfg.pet,
          enhance: cfg.enhance,
        );
        final team = built ?? const <DuelBug>[];
        final variants = built == null
            ? const <String?>[]
            : _defenseVariants(save);
        return guildMemberSummary(
          save,
          skins: publicSkinsOf(save, cfg.iap),
          team: [
            for (var i = 0; i < team.length; i++)
              {
                'sp': team[i].speciesId,
                'element': team[i].element.name,
                'specialty': team[i].specialty.name,
                'sizeMm': team[i].sizeMm,
                'power': _duelPower(team[i], actions),
                'variant': ?(i < variants.length ? variants[i] : null),
                'bug': team[i].toJson(),
              },
          ],
        );
      },
    );

    // 명예의 전당 명단 캐시(회차 id → 조회 시각·행). 끝난 회차라 순위가 더
    // 바뀌지 않으므로, 대기 기간 내내 화면을 열 때마다 RPC 를 부를 이유가
    // 없다. 운영이 부정 기록을 지우면 반영되도록 짧게만 둔다.
    final hallCache =
        <String, ({DateTime at, List<Map<String, dynamic>> rows})>{};
    Future<List<Map<String, dynamic>>> hallRows(String roundId) async {
      final t = actions.now();
      final hit = hallCache[roundId];
      if (hit != null && t.difference(hit.at) < _hallCacheTtl) return hit.rows;
      final rows = await store.eventTop(roundId, _hallLimit);
      hallCache[roundId] = (at: t, rows: rows);
      return rows;
    }

    /// 최초 1회 세이브 업로드(로컬 → 서버 이관).
    ///
    /// **이미 서버 세이브가 있으면 거부한다(409).** 허용하면 클라이언트가
    /// 아무 상태나 밀어넣을 수 있어 서버 권위가 무너진다. 그때는 서버 것을
    /// 돌려주고 앱이 그걸 채택하게 한다.
    authed.post('/state', (Request req) async {
      final user = userOf(req);
      try {
        final existing = await store.load(user.id);
        if (existing != null) {
          return _json({'save': existing, 'alreadyExists': true}, status: 409);
        }
        final body = jsonDecode(await req.readAsString());
        if (body is! Map<String, dynamic>) {
          return _json({'error': 'bad_request'}, status: 400);
        }
        final incoming = body['save'];
        if (incoming is! Map<String, dynamic>) {
          return _json({'error': 'bad_request'}, status: 400);
        }
        // 보호 필드(트로피·IAP)를 초기값으로 리셋 후 파싱 — 부트스트랩으로
        // 랭킹·결제 상태를 위조하지 못하게(솔로 진행은 그대로).
        final sanitized = actions.sanitizeBootstrap(migrateToCurrent(incoming));
        // 부트스트랩은 mergeSave 를 거치지 않으므로 채집함 상한을 여기서도
        // 강제한다 — 안 그러면 비대한 세이브를 새 계정으로 올려 되살릴 수 있다.
        // 첫 이관한 기기가 곧 접속 중인 기기다(한 기기만 접속, 1.0.16).
        final save = GameActions.adoptSession(
          actions.enforceStorage(SaveGame.fromJson(sanitized)),
          body['session'],
        );
        await store.save(user.id, save.toJson());
        return _json({'save': save.toJson(), 'bootstrapped': true});
      } on StateStoreException catch (e) {
        stderr.writeln('[bootstrap] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      } catch (e) {
        stderr.writeln('[bootstrap] ${user.id} 파싱 실패: $e');
        return _json({'error': 'bad_save'}, status: 400);
      }
    });

    /// 이 기기가 계정을 쥔다(한 기기만 접속, 2026-10-03 · 1.0.16).
    ///
    /// 앱이 켤 때 부른다 — **나중에 켠 기기가 이긴다.** 먼저 켜져 있던 기기의 다음 업로드는
    /// `/save` 가 409 `session_taken` 으로 거절하고, 그 기기는 "이 기기에서 계속하기"를 누르면
    /// 다시 이걸 불러 서버 저장본을 받아 이어 간다.
    authed.post('/session/claim', (Request req) async {
      final user = userOf(req);
      Object? session;
      try {
        final body = jsonDecode(await req.readAsString());
        if (body is Map) session = body['session'];
      } catch (_) {}
      if (!GameActions.validSession(session)) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      try {
        final stored = await loadSave(user.id);
        // 새 계정 — 첫 이관(`POST /state`)이 표식을 채운다.
        if (stored == null) return _json({'claimed': false});
        if (stored.activeSession != session) {
          await store.save(
            user.id,
            stored.copyWith(activeSession: session as String).toJson(),
          );
        }
        return _json({'claimed': true});
      } on StateStoreException catch (e) {
        stderr.writeln('[session/claim] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 기기 권위 세이브 업로드(주기 저장).
    ///
    /// 솔로 루프(업그레이드·재화·육성·방치·수령)는 기기가 확정하고 몇 초마다
    /// 여기로 올린다. 서버는 **트로피·IAP 지급물을 자기 값으로 덮고**(위조 차단),
    /// 골드 급증을 상식 상한으로 자른 뒤 저장한다. PvP·결제는 별도 액션이 확정.
    ///
    /// 저장본이 없으면 409 — 최초 이관은 `POST /state`(부트스트랩)가 먼저다.
    authed.post('/save', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        final raw = await req.readAsString();
        ops.recordSaveSize(user.id, req.contentLength ?? raw.length);
        body = jsonDecode(raw) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final incoming = body['save'];
      if (incoming is! Map<String, dynamic>) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      try {
        final stored = await loadSave(user.id);
        if (stored == null) return _json({'error': 'no_save'}, status: 409);
        // 한 기기만 접속(2026-10-03, 1.0.16) — 다른 기기가 나중에 켜졌으면 이 기기의 세이브는
        // 낡았다. 받아 주면 그 기기의 진행을 통째로 덮는다. 앱은 "다른 기기에서 접속 중"을 띄운다.
        final session = body['session'];
        if (GameActions.sessionTaken(stored, session)) {
          return _json({'error': 'session_taken'}, status: 409);
        }
        // 강제 업데이트 뒤에도 켜 둔 채 노는 구버전 앱(2026-10-18 — 1.0.21 앱이 7시간 동안 1.0.22 서버에
        // 올려 정수가 잘렸다). 버전 확인은 켤 때·다시 앞으로 올 때뿐이라 서버가 끊는다. 구버전 앱이 화면을
        // 덮는 응답은 "다른 기기에서 접속 중"뿐이다 — 껐다 켜면 강제 업데이트 화면이 뜬다. 저장하지 않는다.
        // 강제 업데이트(`MIN_SUPPORTED_VERSION`)를 올릴 때 그 버전의 `kSaveFeatureLevel` 로 함께 올린다.
        if (saveFeatFloor > 0) {
          final feat = incoming['feat'];
          if ((feat is num ? feat.toInt() : 0) < saveFeatFloor) {
            return _json({'error': 'session_taken'}, status: 409);
          }
        }
        // 낡은 기기의 세이브(2026-11-12) — 저장 횟수가 저장본보다 낮으면 그 뒤에 다른 기기가 더 저장한 것을 모른다.
        // 받지 않고 저장본을 돌려준다. 아는 앱(feat ≥ [_kStaleSaveFeat])은 그걸 채택하고, 구버전은 "다른 기기에서
        // 접속 중"을 띄운다(껐다 켜면 최신 세이브를 받는다 — 받아 주던 시절엔 낡은 세이브가 서버를 덮었다).
        final staleRev = GameActions.staleUploadRev(stored, incoming);
        if (staleRev != null) {
          final feat = incoming['feat'];
          final featN = feat is num ? feat.toInt() : 0;
          final note =
              '낡은 기기 업로드 거절 · rev $staleRev < 저장본 ${stored.saveRev} · feat $featN';
          stderr.writeln('[save/stale] ${user.id} $note');
          ops.recordClamp(user.id, const ['stale'], {'stale': note});
          return featN >= _kStaleSaveFeat
              ? _json({
                  'error': 'stale_save',
                  'save': stored.toJson(),
                }, status: 409)
              : _json({'error': 'session_taken'}, status: 409);
        }
        var r = actions.mergeSave(stored, migrateToCurrent(incoming));
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        // 기록 보강(2026-11-12) — 받아 준 업로드가 저장본보다 크게 뒤로 갔으면 남긴다(누가 덮었는지 찾을 수 있게).
        final regress = GameActions.regressionNote(stored, r.save!);
        if (regress != null) {
          stderr.writeln('[save/regress] ${user.id} $regress');
          ops.recordClamp(user.id, const ['regress'], {'regress': regress});
        }
        r = ActionResult.ok(
          GameActions.adoptSession(r.save!, session),
          extra: r.extra,
        );
        // 길드전 활동 점수(1.0.15) — 행동 수는 **본문 옆칸**으로 온다. 저장본과 견줘 인정할 만큼만 정하고
        // (`ofr` 에 기록) 점수는 저장이 끝난 뒤에 넣는다. 실패해도 저장은 막지 않는다.
        // 집계를 보낸 적 없는 사람(길드 없음)은 아무것도 조회하지 않는다 — 업로드는 60초마다다.
        final tally = body['guildTally'];
        final tallyCounts = <String, int>{
          if (tally is Map)
            for (final e in ((tally['counts'] as Map?) ?? const {}).entries)
              if (e.value is num && (e.value as num) > 0)
                '${e.key}': (e.value as num).toInt(),
        };
        GuildWarCredit? warCredit;
        try {
          warCredit = await guildWar.creditTally(
            user.id,
            before: stored,
            after: r.save!,
            pet: cfg.pet,
            dayKey: tally is Map ? '${tally['day']}' : null,
            counts: tallyCounts,
          );
          if (warCredit != null) {
            r = ActionResult.ok(warCredit.save, extra: r.extra);
          }
        } catch (e) {
          stderr.writeln('[save/guildTally] ${user.id}: $e');
        }
        final reasons = r.extra['clampReasons'];
        if (reasons is List) {
          final rawDetail = r.extra['clampDetail'];
          final detail = <String, String>{
            if (rawDetail is Map)
              for (final e in rawDetail.entries) '${e.key}': '${e.value}',
          };
          ops.recordClamp(user.id, [for (final x in reasons) '$x'], detail);
          // 요약은 1시간치만 들고 있다 — 지난 기록은 Cloud Run 로그에서 찾는다.
          for (final e in detail.entries) {
            stderr.writeln('[save/clamp] ${user.id} ${e.key} ${e.value}');
          }
        }

        // 끝난 회차의 대회 보상을 여기서 지급한다. **`/event` 가 아니다** —
        // 그쪽은 대회가 닫히면 404 라 끝난 뒤엔 호출되지 않는다.
        // 순위 조회(RPC)는 **받을 게 있는 사람만** 타므로 회차당 1인 1회다.
        final dueRound = actions.eventRewardDueRound(r.save!);
        if (dueRound != null) {
          final placed = await store.eventRankOf(dueRound, user.id);
          final granted = actions.grantEventReward(
            r.save!,
            dueRound,
            placed?.rank,
          );
          if (granted.isOk) {
            r = ActionResult.ok(
              granted.save,
              extra: {...r.extra, ...granted.extra},
            );
            // **대표** 뱃지를 순위표(profiles)에 싣는다 — 방금 받은 뱃지가
            // 아니다(챔피언이 다음 회차 참가 뱃지로 덮이면 안 된다).
            await _writeBadge(
              store,
              user.id,
              (granted.extra['eventReward'] as Map?)?['displayBadge'],
            );
          }
        } else {
          // 참가 뱃지가 생기기 전에 보상을 받아 간 참가자에게 한 번 채운다.
          final filled = actions.backfillEventBadge(r.save!);
          if (filled != null) {
            r = ActionResult.ok(
              filled.save,
              extra: {...r.extra, ...filled.extra},
            );
            await _writeBadge(store, user.id, filled.extra['displayBadge']);
          }
        }

        // 끝난 결투 시즌의 순위 보상(2026-09-28). 대회와 같은 이유로 여기서 판정한다 —
        // 시즌이 끝나면 그 시즌 점수는 더 이상 안 바뀌어, 끝난 뒤 조회가 곧 확정값이다.
        // 조회는 **그 시즌에 점수를 낸 사람만** 시즌당 1회 탄다.
        final due = actions.pvpLeagueDue(r.save!);
        if (due != null) {
          try {
            final league = cfg.battle
                .leagueAt(pvpLeagueOf(r.save!, cfg.battle))
                .id;
            final placed = due.played == null
                ? null
                : await store.pvpLeagueRankOf(due.played!, league, user.id);
            final settled = actions.settlePvpLeague(
              r.save!,
              played: due.played,
              lastEnded: due.lastEnded,
              rank: placed?.rank,
              total: placed?.total ?? 0,
              trophies: placed?.trophies ?? 0,
            );
            if (settled.isOk) {
              r = ActionResult.ok(
                settled.save,
                extra: {...r.extra, ...settled.extra},
              );
            }
          } on StateStoreException catch (e) {
            // 조회가 실패하면 결산 기록을 찍지 않는다 — 다음 업로드에서 다시 본다.
            stderr.writeln('[save] 리그 결산 조회 실패 ${user.id}: $e');
          }
        }

        // 심연 주간 순위(2026-09-28) — 끝난 주의 보상 판정 → 이번 주 점수 기록.
        final dueWeek = actions.abyssRewardDueWeek(r.save!);
        if (dueWeek != null) {
          try {
            final placed = await store.abyssRankOf(dueWeek, user.id);
            final granted = actions.grantAbyssRankReward(
              r.save!,
              dueWeek,
              rank: placed?.rank,
              floor: placed?.floor ?? 0,
              total: placed?.total ?? 0,
            );
            if (granted.isOk) {
              r = ActionResult.ok(
                granted.save,
                extra: {...r.extra, ...granted.extra},
              );
            }
          } on StateStoreException catch (e) {
            stderr.writeln('[save] 심연 순위 조회 실패 ${user.id}: $e');
          }
        }
        final abyssScore = actions.abyssScoreFor(stored, r.save!);
        if (abyssScore != null) {
          try {
            await store.submitAbyssScore(
              week: abyssScore.week,
              userId: user.id,
              nickname: abyssScore.save.nickname,
              floor: abyssScore.floor,
              boss: abyssScore.boss,
            );
            r = ActionResult.ok(abyssScore.save, extra: r.extra);
          } catch (e) {
            // 기록에 실패하면 점수 주를 찍지 않는다 — 다음 업로드에서 다시 쓴다.
            stderr.writeln('[save] 심연 기록 실패 ${user.id}: $e');
          }
        }

        // 진행도 랭킹 — 심연 **이번 주 지금 층**이 바뀌었으면 프로필에 적는다(서버가 자른 값).
        // 내려가도 적는다(2026-10-05 — 약해지면 랭킹도 내려간다). 예전엔 역대 최고가 오를 때만 적었다.
        // 마지막으로 적은 값(서버 소유 `abyRk`)과 다를 때만 쓴다 — 주가 바뀌어 0 이 된 것도 여기서 잡힌다.
        final rankUp = actions.abyssRankUpdate(r.save!);
        if (rankUp != null) {
          try {
            await store.setAbyssBest(user.id, rankUp.floor);
            r = ActionResult.ok(rankUp.save, extra: r.extra);
          } catch (e) {
            stderr.writeln('[save] 심연 최고 층 기록 실패 ${user.id}: $e');
          }
        }

        // 왕중왕전 결과(2026-11-10) — 참가한 주의 결과가 나왔으면 반영(진 곤충은 표본). 실패하면 다음 업로드에서 다시.
        try {
          final settled = await _kotkSettle(store, actions, r.save!, user.id);
          if (settled != null) {
            r = ActionResult.ok(
              settled.save,
              extra: {
                ...r.extra,
                'kotk': settled.placement ?? 0,
                'kotkN': settled.entrants,
              },
            );
          }
        } on StateStoreException catch (e) {
          stderr.writeln('[save] 왕중왕전 결과 반영 실패 ${user.id}: $e');
        }

        // 종별 최대 크기 순위(2026-11-10) — 도감 최고 크기가 오른 종만(서버가 종 범위로 자른 값).
        // shortcut: 기록이 실패하면 다음 업로드에서 다시 쓰지 않는다(저장본이 이미 새 크기) — 더 큰 개체를 잡으면 다시 적힌다.
        final sizes = actions.speciesSizeGains(stored, r.save!);
        if (sizes.isNotEmpty) {
          try {
            await store.submitSpeciesSizes(
              userId: user.id,
              nickname: r.save!.nickname,
              sizes: sizes,
            );
          } catch (e) {
            stderr.writeln('[save] 크기 기록 실패 ${user.id}: $e');
          }
        }

        await store.save(user.id, r.save!.toJson());
        if (warCredit != null) {
          try {
            await guildWar.addTally(user.id, warCredit);
          } catch (e) {
            stderr.writeln('[save/guildTally] ${user.id}: $e');
          }
        }
        // ⚠️ 세이브 전체를 되돌려주지 않는다. 이 엔드포인트는 주기 업로드라
        // 호출이 잦은데, 응답까지 세이브 통째면 왕복마다 세이브 크기 × 2 의
        // 이그레스가 나간다(과거 14MB 응답 × 수천 회 = 요금 대부분).
        // 클라이언트는 `clamped`·`season` 일 때만 서버 값을 채택하므로
        // 그때만 실어준다. 시즌 정산은 **주 1회**라 이그레스에 영향이 없다.
        // 대회 보상도 세이브를 바꾸므로 함께 채택시킨다(회차당 1회라
        // 이그레스에 영향이 없다 — 시즌 정산과 같은 이유). 참가 뱃지 채우기도
        // 계정당 한 번이다.
        final adopt =
            r.extra['clamped'] == true ||
            r.extra['season'] == true ||
            r.extra['eventReward'] != null ||
            r.extra['eventBadges'] == true ||
            r.extra['pvpRankReward'] != null ||
            r.extra['pvpLeagueResult'] != null ||
            r.extra['abyssRankReward'] != null ||
            r.extra['kotk'] != null;
        return _json({
          'ok': true,
          ...r.extra,
          // 1.0.13 이하 앱은 `pvpRankReward` 를 몰라 채택하지 않는다 — 그러면 서버가
          // 준 젤리를 다음 업로드가 덮는다(기기 권위). 그 앱들이 채택하는 사유
          // `season` 을 함께 실어 보낸다(시즌 보고서가 없으면 팝업은 안 뜬다).
          if (r.extra['pvpRankReward'] != null ||
              r.extra['pvpLeagueResult'] != null)
            'season': true,
          if (adopt) 'save': r.save!.toJson(),
        });
      } on StateStoreException catch (e) {
        stderr.writeln('[save] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 방치 수입 정산. 클라이언트는 "정산해줘"만 보내고 금액은 서버가 정한다.
    authed.post('/sync', (Request req) async {
      final user = userOf(req);
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final r = actions.sync(save);
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        await store.save(user.id, r.save!.toJson());
        return _json({'save': r.save!.toJson(), ...r.extra});
      } on StateStoreException catch (e) {
        stderr.writeln('[sync] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 업그레이드 1단계. 비용·잔액 판정은 서버가 한다.
    authed.post('/upgrade', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final kindKey = body['kind']?.toString() ?? '';
      final kind = UpgradeKind.values
          .where((k) => k.key == kindKey)
          .firstOrNull;
      if (kind == null) return _json({'error': 'unknown_upgrade'}, status: 400);

      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final count = (body['count'] as num?)?.toInt() ?? 1;
        final r = actions.upgrade(save, kind, count: count);
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        await store.save(user.id, r.save!.toJson());
        return _json({'save': r.save!.toJson(), ...r.extra});
      } on StateStoreException catch (e) {
        stderr.writeln('[upgrade] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 부위 강화 — 재료 비용·상한을 서버가 판정.
    authed.post('/enhance', (Request req) async {
      final user = userOf(req);
      final enh = cfg.enhance;
      if (enh == null) return _json({'error': 'not_configured'}, status: 503);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final bugId = body['bugId']?.toString() ?? '';
      final part = BugPart.values
          .where((p) => p.key == (body['part']?.toString() ?? ''))
          .firstOrNull;
      if (bugId.isEmpty || part == null) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final r = actions.enhancePart(save, bugId, part, enhance: enh);
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        await store.save(user.id, r.save!.toJson());
        return _json({'save': r.save!.toJson(), ...r.extra});
      } on StateStoreException catch (e) {
        stderr.writeln('[enhance] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 수련(성충 레벨업) — 골드 비용·상한을 서버가 판정.
    authed.post('/train', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final bugId = body['bugId']?.toString() ?? '';
      if (bugId.isEmpty) return _json({'error': 'bad_request'}, status: 400);
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final r = actions.trainBug(save, bugId, petConfig: cfg.pet);
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        await store.save(user.id, r.save!.toJson());
        return _json({'save': r.save!.toJson(), ...r.extra});
      } on StateStoreException catch (e) {
        stderr.writeln('[train] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 돌파 시작 — 레벨 상한을 올린다(재화 소비 + 타이머). 스탯에 직결돼 PvP 영향.
    /// 요정 재굴림(2026-10-04, 조정안 C) — 서버가 굴려 대기 결과로 적는다. 앱은 직전에 세이브를 올린다
    /// (`flushSaveBeforeServerAction`) — 안 그러면 최근 진행이 서버 저장본으로 덮인다.
    authed.post('/fairy/reroll', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final id = body['fairyId']?.toString() ?? '';
      if (id.isEmpty) return _json({'error': 'bad_request'}, status: 400);
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        // 속성석(선택, 2026-10-14) — 앱이 고른 부가 키. 없으면 예전과 같다(구버전 앱).
        final stone = body['stoneSub']?.toString();
        final r = actions.fairyReroll(
          save,
          id,
          stoneSub: stone == null || stone.isEmpty ? null : stone,
        );
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        await store.save(user.id, r.save!.toJson());
        return _json({'save': r.save!.toJson(), ...r.extra});
      } on StateStoreException catch (e) {
        stderr.writeln('[fairy/reroll] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 재굴림 결과 고르기 — `accept: true` 면 새 값, 아니면 원래 값.
    authed.post('/fairy/reroll/choose', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final r = actions.fairyRerollChoose(
          save,
          accept: body['accept'] == true,
        );
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        await store.save(user.id, r.save!.toJson());
        return _json({'save': r.save!.toJson()});
      } on StateStoreException catch (e) {
        stderr.writeln('[fairy/reroll/choose] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    authed.post('/breakthrough', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final bugId = body['bugId']?.toString() ?? '';
      if (bugId.isEmpty) return _json({'error': 'bad_request'}, status: 400);
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final r = actions.startBreakthrough(save, bugId, petConfig: cfg.pet);
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        await store.save(user.id, r.save!.toJson());
        return _json({'save': r.save!.toJson(), ...r.extra});
      } on StateStoreException catch (e) {
        stderr.writeln('[breakthrough] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 돌파 완료 수령 — 타이머 종료 후, 또는 젤리 즉시완료. 건너뛰기를 서버가 막는다.
    authed.post('/breakthrough/complete', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final bugId = body['bugId']?.toString() ?? '';
      if (bugId.isEmpty) return _json({'error': 'bad_request'}, status: 400);
      final viaJelly = body['viaJelly'] == true;
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final r = actions.completeBreakthrough(
          save,
          bugId,
          petConfig: cfg.pet,
          viaJelly: viaJelly,
        );
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        await store.save(user.id, r.save!.toJson());
        return _json({'save': r.save!.toJson(), ...r.extra});
      } on StateStoreException catch (e) {
        stderr.writeln('[breakthrough/complete] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 미션 보상 수령 — 진행도를 서버가 소유하므로 목표 달성 여부도 서버가 본다.
    authed.post('/mission/claim', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final id = body['missionId']?.toString() ?? '';
      if (id.isEmpty) return _json({'error': 'bad_request'}, status: 400);
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final r = actions.claimMission(save, id);
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        await store.save(user.id, r.save!.toJson());
        return _json({'save': r.save!.toJson(), ...r.extra});
      } on StateStoreException catch (e) {
        stderr.writeln('[mission/claim] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 깜짝선물 수령 — 선물 존재·만료를 서버가 확인한다.
    authed.post('/gift/claim', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final id = body['giftId']?.toString() ?? '';
      if (id.isEmpty) return _json({'error': 'bad_request'}, status: 400);
      final doubled = body['doubled'] == true;
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final r = actions.claimGift(save, id, doubled: doubled);
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        await store.save(user.id, r.save!.toJson());
        return _json({'save': r.save!.toJson(), ...r.extra});
      } on StateStoreException catch (e) {
        stderr.writeln('[gift/claim] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 일일보상 수령 — UTC 날짜당 슬롯 1회(시간 게이트는 UI).
    authed.post('/daily/claim', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final id = body['rewardId']?.toString() ?? '';
      if (id.isEmpty) return _json({'error': 'bad_request'}, status: 400);
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final r = actions.claimDaily(
          save,
          id,
          clientGold: (body['gold'] as num?)?.toInt() ?? 0,
          clientMaterialsEach: (body['materialsEach'] as num?)?.toInt() ?? 0,
          bonus: body['bonus'] == true,
        );
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        await store.save(user.id, r.save!.toJson());
        return _json({'save': r.save!.toJson(), ...r.extra});
      } on StateStoreException catch (e) {
        stderr.writeln('[daily/claim] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 로드맵 챕터 클리어 보상 — 스테이지가 서버 소유라 클리어도 서버가 확정.
    authed.post('/roadmap/claim', (Request req) async {
      final user = userOf(req);
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final r = actions.grantChapterClears(save);
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        await store.save(user.id, r.save!.toJson());
        return _json({'save': r.save!.toJson(), ...r.extra});
      } on StateStoreException catch (e) {
        stderr.writeln('[roadmap/claim] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 짝짓기 시작 — 조건 검사와 **자식 롤 시드 생성**을 서버가 한다.
    // ── 실물 경품 랭킹 이벤트 ────────────────────────────────────
    //
    // docs/event_ranking_prize.md. 순위가 그대로 실물 상품이 되므로 **앱이
    // 점수를 올리는 경로는 없다.** 서버가 참가권을 깎고 웨이브를 돌려 확정한다.

    /// 이벤트 현황 — 회차·참가권·내 최고 기록.
    /// 결투 리그 순위표(2026-09-29) — 내 리그의 이번 시즌 상위 N 명 + 내 순위 · 승강 구간 · 결산 시각.
    ///
    /// 순위는 서버 전용 `pvp_season_scores` 로 매긴다(`profiles.trophies` 는 앱이 직접 쓰는 칸이라 쓰지 않는다).
    authed.get('/pvp/league', (Request req) async {
      final user = userOf(req);
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final b = cfg.battle;
        final t = actions.now().toUtc();
        final season = seasonIdOf(seasonStartAt(t, b), b);
        final closed = seasonClosed(t, b);
        // 정산 기간에는 결산으로 리그가 이미 바뀌었을 수 있다 — **뛴 리그**의 순위표를 보여 준다.
        final played = closed
            ? await store.pvpSeasonLeague(season, user.id)
            : null;
        final league = played ?? b.leagueAt(pvpLeagueOf(save, b)).id;
        final top = await store.pvpLeagueTop(season, league, b.leagueBoardSize);
        final me = await store.pvpLeagueRankOf(season, league, user.id);
        final total = me?.total ?? top.length;
        final zones = b.leagueZones(total);
        return _json({
          'season': season,
          'league': league,
          // 집계 중이면 마감 시각, 정산 기간이면 새 시즌 시작 시각(2026-09-29 시간표).
          'closed': closed,
          'endsAt': (closed ? seasonEndAt(t, b) : seasonCloseAt(t, b))
              .toIso8601String(),
          'newSeasonAt': seasonEndAt(t, b).toIso8601String(),
          // 서버 시각 — 앱이 기기 시계 대신 이걸로 남은 시간을 잰다(기기 시계가 틀려도 맞게).
          'now': t.toIso8601String(),
          'total': total,
          'promote': zones.promote,
          'demote': zones.demote,
          'me': ?(me == null
              ? null
              : {'rank': me.rank, 'trophies': me.trophies}),
          'top': top,
        });
      } on StateStoreException catch (e) {
        stderr.writeln('[pvp/league] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 심연 주간 순위표 — 이번 주 전체 상위 N 명 + 내 순위(리그 없음, 1~10위 보상).
    authed.get('/abyss/top', (Request req) async {
      final user = userOf(req);
      try {
        final b = cfg.battle;
        final t = actions.now().toUtc();
        final week = abyssWeekId(t, b);
        final top = await store.abyssTop(week, b.leagueBoardSize);
        final me = await store.abyssRankOf(week, user.id);
        final closed = seasonClosed(t, b);
        return _json({
          'week': week,
          'closed': closed,
          'endsAt': (closed ? seasonEndAt(t, b) : seasonCloseAt(t, b))
              .toIso8601String(),
          'newSeasonAt': seasonEndAt(t, b).toIso8601String(),
          // 서버 시각 — 앱이 기기 시계 대신 이걸로 남은 시간을 잰다(기기 시계가 틀려도 맞게).
          'now': t.toIso8601String(),
          'total': me?.total ?? top.length,
          'me': ?(me == null ? null : {'rank': me.rank, 'floor': me.floor}),
          'top': top,
        });
      } on StateStoreException catch (e) {
        stderr.writeln('[abyss/top] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    authed.get('/event', (Request req) async {
      final user = userOf(req);
      final ev = cfg.event;
      // 기간 밖이면 닫힌 것으로 본다 — 앱은 이 응답을 보고 배너·화면을 감춘다.
      if (ev == null || !actions.eventOpen) {
        return _json({'error': 'event_closed'}, status: 404);
      }
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final roundId = actions.eventRoundId();
        final t = actions.eventTicketsNow(save);
        return _json({
          'roundId': roundId,
          'tickets': t.tickets,
          'ticketMax': ev.ticketMax,
          'fatigueHours': ev.fatigueHours,
          'bestWave': save.eventRoundId == roundId ? save.eventBestWave : 0,
          'bestScore': save.eventBestScoreIn(roundId),
          // 익명 계정은 도전은 되지만 **순위에 오르지 않는다**(다계정이 무료·무제한).
          'rankEligible': !user.isAnonymous,
          if (ev.startsAt != null) 'startsAt': ev.startsAt!.toIso8601String(),
          if (ev.endsAt != null) 'endsAt': ev.endsAt!.toIso8601String(),
        });
      } on StateStoreException catch (e) {
        stderr.writeln('[event] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 이벤트 순위 — 상위 N + 내 순위(목록 안에 있으면 `isMe`).
    authed.get('/event/leaderboard', (Request req) async {
      final user = userOf(req);
      if (cfg.event == null)
        return _json({'error': 'event_closed'}, status: 404);
      final roundId = actions.eventRoundId();
      try {
        final rows = await store.eventTop(roundId, 100);
        return _json({
          'roundId': roundId,
          'entries': [
            for (final r in rows)
              {
                'rank': r['rank'],
                'nickname': r['nickname'],
                'score': r['score'],
                'wave': r['wave'],
                'badge': r['badge'] ?? '',
                // 프로필 그림(2026-10-10) — 순위 함수(`event_top`)가 `profiles.avatar` 를 돌려줄 때부터(SQL 적용 뒤).
                'avatar': ?r['avatar'],
                'isMe': r['user_id'] == user.id,
              },
          ],
        });
      } on StateStoreException catch (e) {
        stderr.writeln('[event/leaderboard] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 명예의 전당 — **가장 최근에 끝난 회차**의 순위 전체 + 다음 회차 일정.
    ///
    /// 대회가 닫혀 있어도 답한다(그때 보라고 만든 화면이다). 뱃지는 지금
    /// `profiles.badge` 가 아니라 **그 회차의 순위로 계산한다** — 대표 뱃지는
    /// 다음 회차에 바뀌므로, 그걸 쓰면 1회차 명단에 2회차 뱃지가 붙는다.
    authed.get('/event/hall', (Request req) async {
      final user = userOf(req);
      final ev = cfg.event;
      if (ev == null) return _json({'error': 'event_closed'}, status: 404);
      final last = actions.eventLastEndedRound();
      final next = actions.eventUpcomingRound();
      try {
        final rows = last == null
            ? const <Map<String, dynamic>>[]
            : await hallRows(last.roundId);
        return _json({
          if (last != null) 'round': last.toJson(),
          if (next != null) 'next': next.toJson(),
          'entries': [
            for (final r in rows)
              {
                'rank': r['rank'],
                'nickname': r['nickname'],
                'score': r['score'],
                'wave': r['wave'],
                'avatar': ?r['avatar'],
                'badge':
                    ev.badgeFor(
                      (r['rank'] as num?)?.toInt(),
                      roundNo: last!.no,
                    ) ??
                    '',
                'isMe': r['user_id'] == user.id,
              },
          ],
          // 상한에 닿았으면 명단이 잘렸다 — 앱이 "외 다수"를 붙인다.
          'truncated': rows.length >= _hallLimit,
        });
      } on StateStoreException catch (e) {
        stderr.writeln('[event/hall] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// **이벤트 도전 시작** — 참가권을 깎고 1웨이브를 치른다.
    ///
    /// 판을 통째로 돌리지 않고 세션으로 쪼개는 이유는 웨이브마다 **카드를
    /// 고르게** 하기 위해서다(로그라이크). 진행 상태는 서버가 들고 있고,
    /// 앱에는 세션 id 만 준다 — 앱이 상태를 들고 있으면 고쳐 보낼 수 있다.
    authed.post('/event/start', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final ids = (body['teamIds'] as List?)?.map((e) => '$e').toList();
      if (ids == null || ids.length != 3) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final r = actions.eventStart(save, teamIds: ids, speciesById: species);
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        await store.save(user.id, r.save!.toJson());

        final sessionId = _newSessionId();
        await store.saveSession(sessionId, user.id, {
          'kind': 'event',
          ...(r.extra['session'] as Map<String, dynamic>),
        });

        final out = Map<String, dynamic>.from(r.extra)..remove('session');
        // 판이 1웨이브에서 끝났으면 점수를 바로 기록한다.
        var recorded = false;
        if (r.extra['done'] == true &&
            !user.isAnonymous &&
            r.extra['isBest'] == true) {
          recorded = await _submitEventScore(
            store,
            user.id,
            r.save!,
            r.extra,
            ids,
          );
        }
        return _json({
          'save': r.save!.toJson(),
          ...out,
          'sessionId': sessionId,
          'rankEligible': !user.isAnonymous,
          'recorded': recorded,
        });
      } on StateStoreException catch (e) {
        stderr.writeln('[event/start] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// `/event/duel/throw`·`/event/duel/clutch` 공통 마무리 — 세션 저장, 끝났으면 세이브·점수 기록.
    /// 위기에서 멈춘 판(`clutch`)은 끝나지 않은 판이라 세이브를 싣지 않는다.
    Future<Response> finishEventDuelStep(
      AuthedUser user,
      String sessionId,
      Map<String, dynamic> data,
      SaveGame save,
      ActionResult r,
    ) async {
      if (!r.isOk) {
        _noteForged(ops, user.id, r.error);
        return _json({'error': r.error}, status: r.status);
      }
      await store.saveSession(sessionId, user.id, {
        'kind': 'eventDuel',
        ...(r.extra['session'] as Map<String, dynamic>),
      });
      final done = r.extra['done'] == true;
      if (done && r.save != save) await store.save(user.id, r.save!.toJson());
      var recorded = false;
      // ⚠️ 회차가 끝났으면 기록하지 않는다(끝난 뒤 점수가 바뀌면 챔피언이 둘이 될 수 있다).
      if (done &&
          !user.isAnonymous &&
          r.extra['isBest'] == true &&
          actions.eventOpen &&
          r.save!.eventRoundId == actions.eventRoundId()) {
        recorded = await _submitEventScore(store, user.id, r.save!, r.extra, [
          '${data['bugId']}',
        ]);
      }
      final out = Map<String, dynamic>.from(r.extra)..remove('session');
      return _json({
        ...out,
        // 판 사이엔 세이브를 싣지 않는다(이그레스) — 끝났을 때만.
        if (done) 'save': r.save!.toJson(),
        'rankEligible': !user.isAnonymous,
        'recorded': recorded,
      });
    }

    /// 왕충 선발대회(2회차부터) — **곤충 1마리 · 결투 엔진 웨이브전** 시작.
    /// 참가권 −1 · 그 곤충 부상(등급별)을 여기서 확정하고 세션을 만든다.
    authed.post('/event/duel/start', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final bugId = body['bugId']?.toString() ?? '';
      if (bugId.isEmpty) return _json({'error': 'bad_request'}, status: 400);
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final r = _asClutchTester(
          actions,
          user.id,
          () => actions.eventDuelStart(
            save,
            bugId: bugId,
            speciesById: species,
            petConfig: cfg.pet,
            enhance: cfg.enhance,
          ),
        );
        if (!r.isOk) {
          _noteForged(ops, user.id, r.error);
          return _json({'error': r.error}, status: r.status);
        }
        await store.save(user.id, r.save!.toJson());
        final sessionId = _newSessionId();
        await store.saveSession(sessionId, user.id, {
          'kind': 'eventDuel',
          ...(r.extra['session'] as Map<String, dynamic>),
        });
        final out = Map<String, dynamic>.from(r.extra)..remove('session');
        return _json({
          'save': r.save!.toJson(),
          ...out,
          'sessionId': sessionId,
          'rankEligible': !user.isAnonymous,
        });
      } on StateStoreException catch (e) {
        stderr.writeln('[event/duel/start] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 대회 한 판 — (카드 선택 +) 지금 웨이브를 던지기 게이지로 싸운다. 끝나면 점수를 확정·기록한다.
    authed.post('/event/duel/throw', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final sessionId = body['sessionId']?.toString() ?? '';
      final launch = (body['launch'] as num?)?.toDouble();
      if (sessionId.isEmpty || launch == null) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      try {
        final row = await store.loadSession(sessionId);
        if (row == null) return _json({'error': 'no_session'}, status: 404);
        if (row['user_id']?.toString() != user.id) {
          return _json({'error': 'forbidden'}, status: 403);
        }
        final data = Map<String, dynamic>.from(row['data'] as Map);
        if (data['kind'] != 'eventDuel') {
          return _json({'error': 'no_session'}, status: 404);
        }
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final r = _asClutchTester(
          actions,
          user.id,
          () => actions.eventDuelThrow(
            save,
            session: data,
            launch: launch,
            cardId: body['cardId']?.toString(),
            speciesById: species,
            petConfig: cfg.pet,
            enhance: cfg.enhance,
            // 탭 반격을 모르는 앱(1.0.17)은 자동 점수로 끝까지.
            clutch: _clutchCapable(req, body),
          ),
        );
        return await finishEventDuelStep(user, sessionId, data, save, r);
      } on StateStoreException catch (e) {
        stderr.writeln('[event/duel/throw] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 대회 탭 반격 점수 — 멈춘 위기(`index`)에 점수(0~1)를 넣고 같은 seed 로 그 웨이브를 다시 싸운다.
    /// 응답은 `/event/duel/throw` 와 같은 모양.
    authed.post('/event/duel/clutch', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final sessionId = body['sessionId']?.toString() ?? '';
      final index = (body['index'] as num?)?.toInt();
      final score = (body['score'] as num?)?.toDouble();
      if (sessionId.isEmpty || index == null || score == null) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      try {
        final row = await store.loadSession(sessionId);
        if (row == null) return _json({'error': 'no_session'}, status: 404);
        if (row['user_id']?.toString() != user.id) {
          return _json({'error': 'forbidden'}, status: 403);
        }
        final data = Map<String, dynamic>.from(row['data'] as Map);
        if (data['kind'] != 'eventDuel') {
          return _json({'error': 'no_session'}, status: 404);
        }
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final r = _asClutchTester(
          actions,
          user.id,
          () => actions.eventDuelClutch(
            save,
            session: data,
            index: index,
            score: score,
            speciesById: species,
            petConfig: cfg.pet,
            enhance: cfg.enhance,
          ),
        );
        return await finishEventDuelStep(user, sessionId, data, save, r);
      } on StateStoreException catch (e) {
        stderr.writeln('[event/duel/clutch] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 대회 **그만하기** — 지금까지의 기록으로 확정·기록한다(부상은 남은 체력만큼 줄어든다).
    authed.post('/event/duel/quit', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final sessionId = body['sessionId']?.toString() ?? '';
      if (sessionId.isEmpty)
        return _json({'error': 'bad_request'}, status: 400);
      try {
        final row = await store.loadSession(sessionId);
        if (row == null) return _json({'error': 'no_session'}, status: 404);
        if (row['user_id']?.toString() != user.id) {
          return _json({'error': 'forbidden'}, status: 403);
        }
        final data = Map<String, dynamic>.from(row['data'] as Map);
        if (data['kind'] != 'eventDuel') {
          return _json({'error': 'no_session'}, status: 404);
        }
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final r = actions.eventDuelQuit(
          save,
          session: data,
          speciesById: species,
          petConfig: cfg.pet,
        );
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        await store.saveSession(sessionId, user.id, {
          'kind': 'eventDuel',
          ...(r.extra['session'] as Map<String, dynamic>),
        });
        await store.save(user.id, r.save!.toJson());
        var recorded = false;
        if (!user.isAnonymous &&
            r.extra['isBest'] == true &&
            actions.eventOpen &&
            r.save!.eventRoundId == actions.eventRoundId()) {
          recorded = await _submitEventScore(store, user.id, r.save!, r.extra, [
            '${data['bugId']}',
          ]);
        }
        final out = Map<String, dynamic>.from(r.extra)..remove('session');
        return _json({
          ...out,
          'save': r.save!.toJson(),
          'rankEligible': !user.isAnonymous,
          'recorded': recorded,
        });
      } on StateStoreException catch (e) {
        stderr.writeln('[event/duel/quit] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// **카드 선택 → 다음 웨이브.** 판이 끝나면 점수를 확정·기록한다.
    authed.post('/event/pick', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final sessionId = body['sessionId']?.toString() ?? '';
      final cardId = body['cardId']?.toString() ?? '';
      if (sessionId.isEmpty || cardId.isEmpty) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      try {
        final row = await store.loadSession(sessionId);
        if (row == null) return _json({'error': 'no_session'}, status: 404);
        // 남의 세션을 진행시키지 못하게 한다.
        if (row['user_id'] != user.id) {
          return _json({'error': 'forbidden'}, status: 403);
        }
        final data = (row['data'] as Map).cast<String, dynamic>();
        if (data['kind'] != 'event') {
          return _json({'error': 'no_session'}, status: 404);
        }
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);

        final r = actions.eventPick(
          save,
          session: data,
          cardId: cardId,
          speciesById: species,
          leadBugId: body['leadBugId']?.toString(),
        );
        if (!r.isOk) return _json({'error': r.error}, status: r.status);

        final next = (r.extra['session'] as Map<String, dynamic>);
        await store.saveSession(sessionId, user.id, {'kind': 'event', ...next});
        if (r.save != save) await store.save(user.id, r.save!.toJson());

        var recorded = false;
        // ⚠️ 판은 끝까지 치르게 두되, **회차가 끝났으면 기록하지 않는다.**
        // 보상은 각자 접속할 때 순위를 확인해 주므로, 끝난 뒤에 점수가 바뀌면
        // 먼저 받은 사람과 나중에 받은 사람의 순위가 어긋난다(챔피언이 둘).
        if (r.extra['done'] == true &&
            !user.isAnonymous &&
            r.extra['isBest'] == true &&
            actions.eventOpen &&
            r.save!.eventRoundId == actions.eventRoundId()) {
          recorded = await _submitEventScore(
            store,
            user.id,
            r.save!,
            r.extra,
            (data['teamIds'] as List).map((e) => '$e').toList(),
          );
        }

        final out = Map<String, dynamic>.from(r.extra)..remove('session');
        // 선봉 교체로 **순서가 바뀌었을 수 있다.** 앱이 모르면 재생이 옛 순서로
        // 그려져 "바꿨는데 안 나온다"가 된다(세션 전체는 주지 않는다 — 앱이
        // 들고 있으면 고쳐 보낼 수 있다).
        out['teamIds'] = next['teamIds'];
        return _json({
          'save': r.save!.toJson(),
          ...out,
          'sessionId': sessionId,
          'rankEligible': !user.isAnonymous,
          'recorded': recorded,
        });
      } on StateStoreException catch (e) {
        stderr.writeln('[event/pick] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 이벤트 도전 1회.
    authed.post('/event/challenge', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final ids = (body['teamIds'] as List?)?.map((e) => '$e').toList();
      if (ids == null || ids.length != 3) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final r = actions.eventChallenge(
          save,
          teamIds: ids,
          speciesById: species,
        );
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        await store.save(user.id, r.save!.toJson());

        // 순위 기록은 **로그인 계정만**. 익명은 다계정을 막을 수 없어서
        // 실물 경품 대상이 될 수 없다(기획 §4).
        var recorded = false;
        if (!user.isAnonymous && r.extra['isBest'] == true) {
          try {
            await store.submitEventScore(
              roundId: '${r.extra['roundId']}',
              userId: user.id,
              nickname: r.save!.nickname,
              score: r.extra['score'] as int,
              wave: r.extra['wave'] as int,
              team: {'ids': ids},
            );
            recorded = true;
          } catch (e) {
            // 기록 실패로 판을 무르지 않는다 — 참가권은 이미 나갔다.
            // 다음 도전에서 최고 기록이면 다시 올라간다.
            stderr.writeln('[event/submit] ${user.id}: $e');
          }
        }
        return _json({
          'save': r.save!.toJson(),
          ...r.extra,
          'rankEligible': !user.isAnonymous,
          'recorded': recorded,
        });
      } on StateStoreException catch (e) {
        stderr.writeln('[event/challenge] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 광고 시청 → 참가권 1장(하루 상한은 event.json).
    /// 대회 부상 젤리 즉시 회복 — 대회 부상은 서버 소유라 앱이 지울 수 없다.
    authed.post('/event/duel/heal', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final bugId = body['bugId']?.toString() ?? '';
      if (bugId.isEmpty) return _json({'error': 'bad_request'}, status: 400);
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final r = actions.eventHealJelly(
          save,
          bugId: bugId,
          petConfig: cfg.pet,
        );
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        await store.save(user.id, r.save!.toJson());
        return _json({'save': r.save!.toJson(), ...r.extra});
      } on StateStoreException catch (e) {
        stderr.writeln('[event/duel/heal] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 갈림길 교리(2026-11-16) — `{pair, doctrine, instant}`. 교리는 서버 소유라 이 경로로만 바뀐다(앱은 먼저 세이브를 올린다).
    authed.post('/research/doctrine', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final r = actions.researchDoctrine(
          save,
          pair: '${body['pair']}',
          doctrine: '${body['doctrine']}',
          instant: body['instant'] == true,
        );
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        await store.save(user.id, r.save!.toJson());
        return _json({'save': r.save!.toJson(), ...r.extra});
      } on StateStoreException catch (e) {
        stderr.writeln('[research/doctrine] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 성장 기금 받기 · 출석 패스 출석(2026-11-18) — `{kind: fund|season}`. 기록이 서버 소유라 이 경로로만 바뀐다.
    authed.post('/offer/claim', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final r = actions.offerClaim(save, kind: '${body['kind']}');
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        await store.save(user.id, r.save!.toJson());
        return _json({'save': r.save!.toJson(), ...r.extra});
      } on StateStoreException catch (e) {
        stderr.writeln('[offer/claim] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 심연 연구 젤리 즉시 완료(2026-11-14) — 심연 연구 칸은 서버가 시간을 잰다(업로드로 끝내면 되돌린다).
    authed.post('/abyss/lab/finish', (Request req) async {
      final user = userOf(req);
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final r = actions.abyssLabFinish(save);
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        await store.save(user.id, r.save!.toJson());
        return _json({'save': r.save!.toJson(), ...r.extra});
      } on StateStoreException catch (e) {
        stderr.writeln('[abyss/lab/finish] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    authed.post('/event/ad-ticket', (Request req) async {
      final user = userOf(req);
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final r = actions.grantEventAdTicket(save);
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        await store.save(user.id, r.save!.toJson());
        return _json({'save': r.save!.toJson(), ...r.extra});
      } on StateStoreException catch (e) {
        stderr.writeln('[event/ad-ticket] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    authed.post('/breed', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final motherId = body['motherId']?.toString() ?? '';
      final fatherId = body['fatherId']?.toString() ?? '';
      if (motherId.isEmpty || fatherId.isEmpty) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final r = actions.startBreeding(
          save,
          motherId: motherId,
          fatherId: fatherId,
          speciesById: species,
          petConfig: cfg.pet,
        );
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        await store.save(user.id, r.save!.toJson());
        return _json({'save': r.save!.toJson(), ...r.extra});
      } on StateStoreException catch (e) {
        stderr.writeln('[breed] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 산란 완료 수령 — 자식 롤은 슬롯에 박힌 서버 시드로 굴린다.
    authed.post('/breed/collect', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final slotId = body['slotId']?.toString() ?? '';
      if (slotId.isEmpty) return _json({'error': 'bad_request'}, status: 400);
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final r = actions.collectBreeding(
          save,
          slotId,
          speciesById: species,
          petConfig: cfg.pet,
          viaJelly: body['viaJelly'] == true,
        );
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        await store.save(user.id, r.save!.toJson());
        return _json({'save': r.save!.toJson(), ...r.extra});
      } on StateStoreException catch (e) {
        stderr.writeln('[breed/collect] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 수동 전투 시작 — 세션을 만들고 **시드는 서버에만 둔다**.
    ///
    /// 시드를 클라이언트가 알면 상대의 매 라운드 수를 미리 계산해
    /// 최적해를 고를 수 있다(심리전이 무의미해진다). 그래서 응답에 넣지 않는다.
    authed.post('/battle/manual/start', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final teamIds = [
        for (final id in (body['teamBugIds'] as List? ?? const []))
          id.toString(),
      ];
      final opponentId = body['opponentUserId']?.toString() ?? '';
      // 전투 로그의 곤충 이름을 어느 언어로 구울지. 구버전 앱은 안 보내므로
      // 'ko' 로 떨어뜨린다(예전 동작 유지).
      final locale = body['locale']?.toString() ?? 'ko';
      final tierId = body['tierId']?.toString() ?? '';
      if (teamIds.isEmpty || (opponentId.isEmpty && tierId.isEmpty)) {
        return _json({'error': 'bad_request'}, status: 400);
      }

      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);

        final built = actions.validateTeam(
          save,
          teamIds,
          speciesById: species,
          petConfig: cfg.pet,
          enhance: cfg.enhance,
        );
        if (built.error != null) {
          _noteForged(ops, user.id, built.error);
          return _json({'error': built.error}, status: 400);
        }

        // 수동 전투도 티켓 1장 — **시작할 때** 깎는다(중간 이탈로 무한 판수를
        // 돌리지 못하게). 자동 전투는 actions.runBattle 안에서 함께 처리된다.
        // 실제 저장은 세션 생성에 성공한 뒤에(아래) — 세션도 못 열었는데
        // 티켓만 사라지는 일이 없게.
        final ticketed = actions.consumePvpTicket(save);
        if (!ticketed.isOk) {
          return _json(
            _ticketError(actions, save, ticketed.error),
            status: ticketed.status,
          );
        }

        final List<BattleBug> foe;
        final List<String> foeSpecies;
        // 상대가 산 스킨(그림용). 야생은 전부 null.
        final List<String?> foeSkins;
        final double rewardMult;
        // ⚠️ 자기 자신과는 싸울 수 없다. 앱이 걸러 주지만 서버도 막는다 —
        // 내 방어팀은 내 전력과 똑같아 승률 조작에 쓰기 딱 좋다.
        if (opponentId == user.id) {
          return _json({'error': 'self_opponent'}, status: 400);
        }
        if (opponentId.isNotEmpty) {
          final rows = await store.loadDefenderTeam(opponentId);
          if (rows == null || rows.isEmpty) {
            return _json({'error': 'opponent_not_found'}, status: 404);
          }
          foe = [
            for (var i = 0; i < rows.length; i++)
              _defenderToBattleBug(rows[i], i, species, locale),
          ];
          foeSpecies = [for (final d in rows) d['sp']?.toString() ?? ''];
          foeSkins = [for (final d in rows) _defenderSkin(d)];
          rewardMult = 1.0;
        } else {
          final wild = actions.buildWildTeam(
            save,
            locale: locale,
            tierId: tierId,
            speciesById: species,
            petConfig: cfg.pet,
          );
          if (wild == null) {
            return _json({'error': 'cannot_build_wild'}, status: 400);
          }
          foe = wild.team;
          foeSpecies = wild.speciesIds;
          foeSkins = List<String?>.filled(wild.team.length, null);
          rewardMult = wild.tier.rewardMult;
        }

        // 예전엔 트로피 패배분을 먼저 깎았다(강제 종료로 패배를 피하는 치트 방지, 2026-08-19).
        // 새 점수 체계는 지면 0점이라 깎을 것이 없다 — 부상만 먼저 건다.
        final startSave = ticketed.save!;
        // ⚠️ **부상도 선차감한다.** 트로피만 미리 깎으면 곤충은 멀쩡히
        // 빠져나간다 — 지고 있을 때 이탈하면 KO 대가(회복 타이머)를 통째로
        // 피할 수 있었다(감사 후 보완 2026-08-20). 결착에서 살아남은 곤충은
        // 되돌려준다. 시작 검증이 진짜 부상을 거부하므로 여기서 걸리는 건
        // 전부 이 선차감분이다.
        final tNow = DateTime.now().toUtc();
        final preInjured = Map<String, DateTime>.from(startSave.injured);
        for (final b in built.team) {
          final bug = startSave.bugs.where((x) => x.id == b.id).firstOrNull;
          final sp = bug == null ? null : species[bug.speciesId];
          if (sp == null) continue;
          preInjured[b.id] = tNow.add(
            Duration(
              seconds: researchScaledSeconds(
                cfg.pet.injuryDuration(cfg.pet.rarityOf(bug!, sp)),
                cfg.research == null
                    ? ResearchEffects.none
                    : researchEffects(
                        cfg.research!,
                        startSave.researchLevels,
                        doctrines: startSave.researchDoctrines,
                      ),
                ResearchEffect.injuryTime,
              ),
            ),
          );
        }

        // 트로피 선차감은 하지 않는다(2026-09-30) — 새 점수 체계는 **지면 0점**이다
        // ([GameActions.legacyDuelScore]). 부상 선차감은 그대로 둔다.
        final prepaidSave = startSave.copyWith(injured: preInjured);
        // ⚠️ 세션에는 **실제로 깎인 만큼**을 적는다. 트로피가 12 미만이면
        // 차감이 0 에서 잘리는데, 결착에서 원래 액수(-12)를 되돌려주면
        // 그 차이만큼 공짜 트로피가 된다(0 근처 유저가 이길수록 이득 — 감사에서
        // 발견 2026-08-20).
        final effPrepaid = prepaidSave.pvpTrophies - startSave.pvpTrophies;

        final sessionId = _newSessionId();
        final session = BattleSession(
          id: sessionId,
          userId: user.id,
          seed: _secureSeed(),
          myTeamBugIds: teamIds,
          foe: foe,
          location: foe.first.element,
          rewardMult: rewardMult,
          stances: const [],
          finished: false,
          trophiesAtStart: startSave.pvpTrophies,
          trophyPrepaid: effPrepaid,
        );
        await store.saveSession(sessionId, user.id, session.toJson());
        // 패배분 선차감도 트로피 변화다 — 시즌 점수에 같이 반영한다.
        final scoredStart = await _recordPvpScore(
          store,
          actions,
          user.id,
          prepaidSave,
        );
        await store.save(user.id, scoredStart.toJson());

        // 상대 스탯은 화면 표시에 필요하므로 준다. 시드는 주지 않는다.
        // 세이브는 싣지 않는다(이그레스 비용) — 바뀐 티켓 값만 돌려준다.
        return _json({
          'sessionId': sessionId,
          'location': session.location.key,
          'energyA': 1, // 엔진 시작 기력
          ...ticketed.extra,
          'foe': [
            for (var i = 0; i < foe.length; i++)
              _foeJson(
                foe[i],
                i < foeSpecies.length ? foeSpecies[i] : '',
                skin: i < foeSkins.length ? foeSkins[i] : null,
              ),
          ],
        });
      } on StateStoreException catch (e) {
        stderr.writeln('[manual/start] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 수동 전투 한 수 진행. 서버가 처음부터 재생해 **이번 라운드 결과만** 준다.
    authed.post('/battle/manual/step', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final sessionId = body['sessionId']?.toString() ?? '';
      final stance = Stance.values
          .where((s) => s.name == (body['stance']?.toString() ?? ''))
          .firstOrNull;
      if (sessionId.isEmpty || stance == null) {
        return _json({'error': 'bad_request'}, status: 400);
      }

      try {
        final row = await store.loadSession(sessionId);
        if (row == null) return _json({'error': 'no_session'}, status: 404);
        // 남의 세션을 진행시킬 수 없다.
        if (row['user_id']?.toString() != user.id) {
          return _json({'error': 'forbidden'}, status: 403);
        }
        // 옛 수동 전투 세션만(`kind` 없음) — 결투 제안·경기장 줄(`duelOffer`·`duelArena`)·결투·대회 세션 id 를
        // 넣으면 옛 전투로 읽혀 깨졌다(2026-10-16 출시 전 검토). 다른 kind 는 없는 세션으로 본다.
        final data = row['data'];
        if (data is! Map<String, dynamic> || data['kind'] != null) {
          return _json({'error': 'no_session'}, status: 404);
        }
        var session = BattleSession.fromJson(sessionId, user.id, data);
        // 끝난 세션을 다시 돌려 보상을 두 번 받지 못하게.
        if (session.finished) {
          return _json({'error': 'already_finished'}, status: 409);
        }

        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final built = actions.validateTeam(
          save,
          session.myTeamBugIds,
          speciesById: species,
          petConfig: cfg.pet,
          enhance: cfg.enhance,
          // 시작 때 선차감한 부상에 자기가 걸리면 안 된다(위 선차감 주석).
          allowInjured: true,
        );
        if (built.error != null) {
          _noteForged(ops, user.id, built.error);
          return _json({'error': built.error}, status: 400);
        }

        session = session.copyWith(stances: [...session.stances, stance]);
        final st = replay(
          session,
          built.team,
          locationBonus: cfg.battle.locationAffinityBonus,
        );

        final out = <String, dynamic>{
          'round': st.round,
          'done': st.done,
          'hpA': st.hpA,
          'hpB': st.hpB,
          // 다음 수의 버튼 활성 판정용(기력 0 이면 공격만 가능).
          'energyA': st.a < st.enA.length ? st.enA[st.a] : 0,
        };
        if (st.events.isNotEmpty) {
          final ev = st.events.last;
          // 앱 연출이 로컬 엔진과 같으려면 이벤트를 통째로 줘야 한다.
          out['event'] = {
            'round': ev.round,
            'aName': ev.aName,
            'bName': ev.bName,
            'aStance': ev.aStance.name,
            'bStance': ev.bStance.name,
            'rps': ev.rps,
            'dmgToA': ev.dmgToA,
            'dmgToB': ev.dmgToB,
            'healToA': ev.healToA,
            'healToB': ev.healToB,
            'aHp': ev.aHp,
            'bHp': ev.bHp,
            'aDown': ev.aDown,
            'bDown': ev.bDown,
          };
        }

        if (!st.done) {
          await store.saveSession(sessionId, user.id, session.toJson());
          return _json(out);
        }

        // 결착 — 보상을 서버가 확정하고 세션을 닫는다.
        final applied = actions.applyBattleOutcome(
          save,
          result: st.toResult(),
          myTeam: built.team,
          rewardMult: session.rewardMult,
          speciesById: species,
          petConfig: cfg.pet,
          // 시작할 때 패배분을 미리 깎았다 — 차액만 반영한다.
          trophiesAtStart: session.trophiesAtStart == 0
              ? null
              : session.trophiesAtStart,
          trophyPrepaid: session.trophyPrepaid,
          healSurvivors: true,
        );
        await store.saveSession(
          sessionId,
          user.id,
          session.copyWith(finished: true).toJson(),
        );
        final r = st.toResult();
        out['teamAHpPct'] = r.teamAHpPct;
        out['teamBHpPct'] = r.teamBHpPct;
        out['rounds'] = r.rounds;
        if (!applied.isOk) return _json(out);
        final scored = await _recordPvpScore(
          store,
          actions,
          user.id,
          GameActions.legacyDuelScore(save, applied.save!),
        );
        await store.save(user.id, scored.toJson());
        return _json({...out, ...applied.extra, 'save': scored.toJson()});
      } on StateStoreException catch (e) {
        stderr.writeln('[manual/step] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    // ── 결투(곤충 배틀 스타디움, 2026-09-28) ───────────────────────────
    //
    // 옛 `/battle`·`/battle/manual/*` 는 1.0.13 이하 앱이 강제 업데이트될 때까지 그대로 둔다.

    /// 결투 상대 — 실유저면 **그 유저의 세이브**에서 방어팀을 만든다(방어 순서 `pvpDefenseIds`).
    /// 방어 순서가 없거나 무효하면 옛 `defenders` 행(앱이 올린 스탯)으로 떨어진다 — 1.0.14 로
    /// 다 올라온 뒤 방어 순서를 한 번이라도 저장하면 이 폴백은 쓰이지 않는다.
    Future<
      ({
        List<DuelBug> foe,
        List<String> foeSpecies,
        List<String?> foeSkins,
        List<String?> foeVariants,
        double rewardMult,
        // 상대가 산 곤충 스킨(이름 옆 뱃지) — 세이브로 만든 상대만, 옛 행·야생은 빈 목록.
        List<String> ownedSkins,
        // 상대의 프로필 그림(2026-10-10) — 세이브로 만든 상대만(고르지 않았으면 null = 기본).
        String? avatar,
        // 상대 칭호(2026-11-10, 업적 id) — 세이브로 만든 상대만.
        String? title,
      })?
    >
    duelFoe(
      SaveGame save,
      String opponentId,
      String tierId,
      String locale,
    ) async {
      if (opponentId.isNotEmpty) {
        final rows = await store.loadDefenderTeam(opponentId);
        final oppRaw = await store.load(opponentId);
        final opp = oppRaw == null
            ? null
            : SaveGame.fromJson(migrateToCurrent(oppRaw));
        final fromSave = opp == null
            ? null
            : actions.defenderDuelTeam(
                opp,
                speciesById: species,
                petConfig: cfg.pet,
                enhance: cfg.enhance,
              );
        if (fromSave != null) {
          final variants = _defenseVariants(opp!);
          final skins = <String, String?>{
            for (final d in rows ?? const <Map<String, dynamic>>[])
              '${d['sp']}': _defenderSkin(d),
          };
          return (
            foe: fromSave,
            foeSpecies: [for (final b in fromSave) b.speciesId],
            // 이색이면 스킨 대신 이색을 보인다. (예전엔 `variant != null` 이라 — variant 는
            // none 기본의 non-null enum — 세이브로 만든 상대의 스킨이 늘 지워졌다.)
            foeSkins: [
              for (var i = 0; i < fromSave.length; i++)
                variants[i] != null ? null : skins[fromSave[i].speciesId],
            ],
            foeVariants: variants,
            rewardMult: 1.0,
            ownedSkins: publicSkinsOf(opp, cfg.iap),
            avatar: opp.avatar,
            title: opp.title,
          );
        }
        if (rows == null || rows.length < actions.duelParams.bestOf) {
          return null;
        }
        final legacy = [
          for (var i = 0; i < actions.duelParams.bestOf; i++)
            _legacyDefenderToDuel(rows[i], i, species, locale),
        ];
        return (
          foe: legacy,
          foeSpecies: [for (final b in legacy) b.speciesId],
          foeSkins: [
            for (var i = 0; i < legacy.length; i++) _defenderSkin(rows[i]),
          ],
          // 옛 defenders 행에는 이색 정보가 없다.
          foeVariants: List<String?>.filled(legacy.length, null),
          rewardMult: 1.0,
          ownedSkins: const <String>[],
          avatar: null,
          title: null,
        );
      }
      final wild = actions.buildWildDuelTeam(
        save,
        tierId: tierId,
        speciesById: species,
        petConfig: cfg.pet,
        enhance: cfg.enhance,
        locale: locale,
      );
      if (wild == null) return null;
      return (
        foe: wild.team,
        foeSpecies: wild.speciesIds,
        foeSkins: List<String?>.filled(wild.team.length, null),
        foeVariants: List<String?>.filled(wild.team.length, null),
        rewardMult: wild.tier.rewardMult,
        ownedSkins: const <String>[],
        avatar: null,
        title: null,
      );
    }

    /// 상대 후보 5명(2026-09-29 사장님 확정) — 같은 리그 순위에서 내 위 3명·아래 2명,
    /// 모자라면 야생. **점수는 여기서 정해 제안(세션)에 적는다** — 앱이 보내게 두면 누구나 5점이다.
    /// 시작은 이 제안의 한 칸으로만 할 수 있다(`/duel/start` 의 offerId·pick).
    // ── 월드 보스(2026-12-27 사장님 확정) ───────────────────────────────
    // 전체 피해·하루 횟수는 DB 함수가 한 번에 센다. 화석·상자는 서버 세이브에 바로 넣는다(기록 = 서버 소유 `ofr`).
    final wb = cfg.battle.worldBoss;
    Future<Map<String, dynamic>> wbView(String uid, String week, DateTime t) =>
        store.worldBossRpc('world_boss_view', {
          'p_week': week,
          'p_user': uid,
          'p_day': seasonDayKey(cfg.battle, t),
          'p_first': wb.firstGoal,
          'p_min': wb.minGoal,
        });
    double wbNum(Map<String, dynamic> v, String k) =>
        (v[k] as num?)?.toDouble() ?? 0;
    // 내가 공격한 주에 열린 상자 수(공격한 적 없으면 0).
    int wbOpen(Map<String, dynamic> v) => wbNum(v, 'myHits') <= 0
        ? 0
        : wb.boxesOpen(wbNum(v, 'damage'), wbNum(v, 'goal'));
    Future<Map<String, dynamic>> wbStatus(String uid, DateTime t) async {
      final week = abyssWeekId(t, cfg.battle);
      final prev = abyssWeekId(t.subtract(const Duration(days: 7)), cfg.battle);
      final v = await Future.wait([wbView(uid, week, t), wbView(uid, prev, t)]);
      return {
        ...v[0],
        'week': week,
        'closed': seasonClosed(t, cfg.battle),
        'closesAt': seasonCloseAt(t, cfg.battle).toUtc().toIso8601String(),
        'open': wbOpen(v[0]),
        'prevWeek': prev,
        'prevOpen': wbOpen(v[1]),
      };
    }

    authed.get('/worldboss', (Request req) async {
      final user = userOf(req);
      if (!wb.enabled) return _json({'error': 'unavailable'}, status: 503);
      try {
        return _json(await wbStatus(user.id, actions.now().toUtc()));
      } on StateStoreException catch (e) {
        stderr.writeln('[worldboss] ${user.id}: $e');
        return _json({'error': 'unavailable'}, status: 503);
      }
    });

    authed.post('/worldboss/attack', (Request req) async {
      final user = userOf(req);
      final List<String> bugIds;
      try {
        final body = jsonDecode(await req.readAsString()) as Map;
        bugIds = [for (final x in body['bugIds'] as List) '$x'];
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      if (!wb.enabled) return _json({'error': 'unavailable'}, status: 503);
      if (bugIds.isEmpty || bugIds.length > wb.teamMax) {
        return _json({'error': 'team_size'}, status: 400);
      }
      final t = actions.now().toUtc();
      if (seasonClosed(t, cfg.battle)) {
        return _json({'error': 'boss_closed'}, status: 409);
      }
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        // 다치지도 지치지도 않는다 — 회복 중·훈련 중인 곤충도 나간다. 표본·위조는 막는다.
        final built = actions.validateDuelTeam(
          save,
          bugIds,
          speciesById: species,
          petConfig: cfg.pet,
          enhance: cfg.enhance,
          allowInjured: true,
          teamSize: bugIds.length,
        );
        if (built.error != null) {
          _noteForged(ops, user.id, built.error);
          return _json({'error': built.error}, status: 400);
        }
        final week = abyssWeekId(t, cfg.battle);
        final hit = await store.worldBossRpc('world_boss_hit', {
          'p_week': week,
          'p_user': user.id,
          'p_nick': save.nickname,
          'p_avatar': save.avatar,
          'p_day': seasonDayKey(cfg.battle, t),
          'p_damage': wb.damage(
            [
              for (final b in built.team)
                (power: _duelPower(b, actions).toDouble(), element: b.element),
            ],
            wb.weakOf(week),
            Random.secure().nextDouble(),
          ),
          'p_max_daily': wb.attacksPerDay,
          'p_cap_share': wb.maxHitShare,
          'p_first': wb.firstGoal,
          'p_min': wb.minGoal,
        });
        if (hit['ok'] != true)
          return _json({'error': 'no_attacks'}, status: 409);
        final next = noteWorldBossHit(
          save,
          cfg.battle,
          t,
          hits: wbNum(hit, 'dayHits').toInt(),
        ).copyWith(saveRev: save.saveRev + GameActions.serverRevJump);
        await store.save(user.id, next.toJson());
        return _json({'save': next.toJson(), 'dealt': wbNum(hit, 'damage')});
      } on StateStoreException catch (e) {
        stderr.writeln('[worldboss/attack] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    // 이번 주·지난주에 열린 상자를 모두 받는다.
    authed.post('/worldboss/claim', (Request req) async {
      final user = userOf(req);
      if (!wb.enabled) return _json({'error': 'unavailable'}, status: 503);
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final v = await wbStatus(user.id, actions.now().toUtc());
        var next = save;
        for (final (w, o) in [('prevWeek', 'prevOpen'), ('week', 'open')]) {
          next =
              claimWorldBossBoxes(
                next,
                wb,
                v[w] as String,
                v[o] as int,
                fairy: cfg.fairy,
              ) ??
              next;
        }
        if (identical(next, save)) {
          return _json({'error': 'nothing_to_claim'}, status: 409);
        }
        next = next.copyWith(saveRev: save.saveRev + GameActions.serverRevJump);
        await store.save(user.id, next.toJson());
        return _json({'save': next.toJson()});
      } on StateStoreException catch (e) {
        stderr.writeln('[worldboss/claim] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    // ── 왕중왕전(2026-11-10 사장님 확정) ───────────────────────────────
    // 주마다 곤충 1마리로 참가 → 일요일 09시(결투 시즌 마감)에 접수가 닫히면 대진·결과는 참가 기록의 스냅샷으로
    // 서버가 **늘 같은 결과로** 다시 계산한다(core_battle `runKotk` — cron 없음, 결과 표 없음).
    // 진 곤충은 표본(`rtB`, 서버 소유)이 되어 결투·대회에 다시 못 나간다. 명예의 전당 = 16강 이상.
    authed.get('/kotk', (Request req) async {
      final user = userOf(req);
      final t = actions.now().toUtc();
      final week = abyssWeekId(t, cfg.battle);
      final preparing = _kotkPreparing(week, cfg.battle);
      final open = !preparing && !_kotkEntryClosed(t, cfg.battle);
      try {
        final rows = await store.kotkEntries(week);
        final mine = rows
            .where((r) => '${r['user_id']}' == user.id)
            .firstOrNull;
        final current = open
            ? null
            : await _kotkResultOf(store, actions, week, t);
        final prev = await _kotkResultOf(
          store,
          actions,
          abyssWeekId(t.subtract(const Duration(days: 7)), cfg.battle),
          t,
        );
        // 명예의 전당 — 최근 8주(접수가 닫힌 주만)의 16강 이상(우승 포함).
        final hall = <Map<String, dynamic>>[];
        for (var k = open ? 1 : 0; k <= 8; k++) {
          final w = abyssWeekId(t.subtract(Duration(days: 7 * k)), cfg.battle);
          final r = await _kotkResultOf(store, actions, w, t);
          if (r == null || r.result.rounds.isEmpty) continue;
          final byUser = {for (final x in r.rows) '${x['user_id']}': x};
          for (final e in r.result.entrants) {
            final place = r.result.placement[e.userId];
            if (place == null || place > 16) continue;
            hall.add({
              'week': w,
              'round': ?cfg.battle.kotk.roundOf(w),
              'place': place,
              'nickname': byUser[e.userId]?['nickname'] ?? '',
              'avatar': ?byUser[e.userId]?['avatar'],
              'species': byUser[e.userId]?['species_id'],
              'name': e.bug.name,
              'power': e.power,
              if (e.userId == user.id) 'me': true,
            });
          }
        }
        return _json({
          'week': week,
          'open': open,
          if (preparing) 'preparing': true,
          // 접수는 닫혔지만 아직 확정 전(24시간 운영 확인) — 대진은 보이고 표본·보상은 월 09시에.
          if (!open && !preparing && !_kotkConfirmed(week, t, cfg.battle))
            'pending': true,
          'minEntrants': cfg.battle.kotk.minEntrants,
          'round': ?cfg.battle.kotk.roundOf(week),
          'firstWeek': cfg.battle.kotk.firstWeek,
          'count': rows.length,
          'maxSize': 32,
          if (mine != null)
            'mine': {'bugId': mine['bug_id'], 'species': mine['species_id']},
          'current': ?(current == null ? null : _kotkJson(current, user.id)),
          'previous': ?(prev == null ? null : _kotkJson(prev, user.id)),
          'hall': hall,
        });
      } on StateStoreException catch (e) {
        stderr.writeln('[kotk] $e');
        return _json({'error': 'unavailable'}, status: 503);
      }
    });

    // 왕중왕전 참가(같은 주에 다시 내면 곤충을 바꾼다). 접수는 결투 시즌 마감(일 09시)까지.
    authed.post('/kotk/enter', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final bugId = body['bugId']?.toString() ?? '';
      final t = actions.now().toUtc();
      if (bugId.isEmpty) return _json({'error': 'bad_request'}, status: 400);
      if (_kotkPreparing(abyssWeekId(t, cfg.battle), cfg.battle)) {
        return _json({'error': 'kotk_preparing'}, status: 409);
      }
      if (_kotkEntryClosed(t, cfg.battle)) {
        return _json({'error': 'kotk_closed'}, status: 409);
      }
      try {
        var save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        // 지난주 결과가 아직 안 들어갔으면 먼저 넣는다(참가 기록을 덮기 전에).
        final settled = await _kotkSettle(store, actions, save, user.id);
        if (settled != null) save = settled.save;
        final built = actions.validateDuelTeam(
          save,
          [bugId],
          speciesById: species,
          petConfig: cfg.pet,
          enhance: cfg.enhance,
          allowInjured: true,
          teamSize: 1,
        );
        if (built.error != null) {
          _noteForged(ops, user.id, built.error);
          return _json({'error': built.error}, status: 400);
        }
        final b = built.team.first;
        final week = abyssWeekId(t, cfg.battle);
        await store.upsertKotkEntry({
          'week_id': week,
          'user_id': user.id,
          'nickname': save.nickname,
          'avatar': save.avatar,
          'bug_id': bugId,
          'species_id': b.speciesId,
          'bug': b.toJson(),
          'power': _duelPower(b, actions),
        });
        final next = save.copyWith(kotkEntryWeek: week, kotkEntryBug: bugId);
        await store.save(user.id, next.toJson());
        return _json({'ok': true, 'ktP': week, 'ktE': bugId});
      } on StateStoreException catch (e) {
        stderr.writeln('[kotk/enter] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    // 왕중왕전 참가 취소 — 접수 중에만.
    authed.post('/kotk/withdraw', (Request req) async {
      final user = userOf(req);
      final t = actions.now().toUtc();
      if (_kotkEntryClosed(t, cfg.battle)) {
        return _json({'error': 'kotk_closed'}, status: 409);
      }
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final week = abyssWeekId(t, cfg.battle);
        if (save.kotkEntryWeek != week) {
          return _json({'error': 'not_entered'}, status: 409);
        }
        await store.deleteKotkEntry(week, user.id);
        await store.save(user.id, save.copyWith(clearKotkEntry: true).toJson());
        return _json({'ok': true});
      } on StateStoreException catch (e) {
        stderr.writeln('[kotk/withdraw] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    // 채팅 번역(2026-12-29) — 길드 글(guildIds)은 부른 사람이 지금 속한 길드 것만.
    // 글 번호만 받는다(글을 받으면 아무 글이나 공짜로 번역하는 창구가 된다).
    final translator = ChatTranslator(
      store: store,
      rules: cfg.chatRules,
      names: [for (final s in cfg.speciesById.values) s.name],
      now: clock ?? () => DateTime.now().toUtc(),
      translate: translateTexts,
    );
    authed.post('/chat/translate', (Request req) async {
      final List<int> ids, guildIds;
      final String lang;
      try {
        final body = jsonDecode(await req.readAsString()) as Map;
        ids = [for (final i in body['ids'] as List) (i as num).toInt()];
        guildIds = [
          for (final i in body['guildIds'] as List? ?? const [])
            (i as num).toInt(),
        ];
        lang = body['lang'] as String;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      var out = await translator.translate(ids, lang);
      if (guildIds.isNotEmpty) {
        String? gid;
        try {
          gid = (await gStore.membershipOf(userOf(req).id))?.guildId;
        } catch (e) {
          stderr.writeln('[chat-translate] 길드 확인 실패: $e');
        }
        if (gid != null) {
          out = {
            ...out,
            ...await translator.translate(guildIds, lang, guildId: gid),
          };
        }
      }
      return _json({
        't': {for (final e in out.entries) '${e.key}': e.value},
      });
    });

    // 종별 최대 크기 순위(2026-11-10) — 상위 30 + 내 순위. 앱에 RPC 권한을 열지 않고 서버가 대신 읽는다.
    authed.post('/dex/size-rank', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final species = body['species']?.toString() ?? '';
      if (!cfg.speciesById.containsKey(species)) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      try {
        final top = await store.speciesSizeTop(species, 30);
        final me = await store.speciesSizeRankOf(species, user.id);
        return _json({
          'top': [
            for (final r in top)
              {
                'rank': r['rank'],
                'nickname': r['nickname'],
                'size': r['size_mm'],
                'avatar': ?r['avatar'],
                'me': '${r['user_id']}' == user.id,
              },
          ],
          if (me != null)
            'me': {'rank': me.rank, 'size': me.size, 'total': me.total},
        });
      } on StateStoreException catch (e) {
        stderr.writeln('[size-rank] $e');
        return _json({'error': 'unavailable'}, status: 503);
      }
    });

    authed.post('/duel/offer', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final locale = body['locale']?.toString() ?? 'ko';
      final b = cfg.battle;
      final t = actions.now().toUtc();
      if (seasonClosed(t, b)) {
        return _json({'error': 'season_closed'}, status: 409);
      }
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final season = seasonIdOf(seasonStartAt(t, b), b);
        final league = b.leagueAt(pvpLeagueOf(save, b)).id;
        final me = await store.pvpLeagueRankOf(season, league, user.id);
        final span = b.matchSize + 1;
        final int from, to;
        if (me != null) {
          from = max(1, me.rank - span);
          to = me.rank + span;
        } else {
          final total = await store.pvpLeagueCount(season, league);
          from = max(1, total - span);
          to = total;
        }
        final rows = to < 1
            ? const <Map<String, dynamic>>[]
            : await store.pvpLeagueRange(season, league, from, to);
        final byUser = {for (final r in rows) '${r['user_id']}': r};
        final slots = pickMatchSlots(
          ranked: [
            for (final r in rows)
              (userId: '${r['user_id']}', rank: (r['rank'] as num).toInt()),
          ],
          myRank: me?.rank,
          myUserId: user.id,
          cfg: b,
        );
        final offerSlots = <Map<String, dynamic>>[];
        final shown = <Map<String, dynamic>>[];
        // 빈 칸은 야생 전에 **이번 주 아직 안 싸운 같은 리그 사람**으로(2026-10-01 사장님 확정).
        // 점수는 순위 대신 전투력 비율(상대 방어팀 ÷ 내 방어팀)로 — 센 상대일수록 높다.
        List<Map<String, dynamic>>? idle;
        final myTeam = actions.defenderDuelTeam(
          save,
          speciesById: species,
          petConfig: cfg.pet,
          enhance: cfg.enhance,
        );
        final myPower = (myTeam ?? const <DuelBug>[]).fold<double>(
          0,
          (a, x) => a + _duelPower(x, actions),
        );
        final usedIds = {
          for (final sl in slots)
            if (sl.userId != null) sl.userId!,
        };
        for (var i = 0; i < slots.length; i++) {
          final sl = slots[i];
          var row = sl.userId == null ? null : byUser[sl.userId];
          var foe = sl.userId == null
              ? null
              : await duelFoe(save, sl.userId!, '', locale);
          var real = foe != null && row != null;
          var points = sl.points;
          var idleId = '';
          if (!real) {
            idle ??= await store.pvpLeagueIdle(
              season,
              pvpLeagueOf(save, b),
              user.id,
              b.matchSize * 2,
            );
            while (idle.isNotEmpty) {
              final cand = idle.removeAt(0);
              final id = '${cand['user_id']}';
              if (usedIds.contains(id)) continue;
              final f = await duelFoe(save, id, '', locale);
              if (f == null) continue;
              usedIds.add(id);
              final p = f.foe.fold<double>(
                0,
                (a, x) => a + _duelPower(x, actions),
              );
              foe = f;
              row = cand;
              real = true;
              idleId = id;
              points = myPower > 0
                  ? b.idleMatchPoints(p / myPower)
                  : b.matchWildPoints;
              break;
            }
          }
          if (!real) {
            // 방어팀이 없는 사람은 야생으로 바꾼다(점수도 야생 점수).
            foe = await duelFoe(save, '', b.matchWildTier, locale);
            points = b.matchWildPoints;
            real = false;
          }
          if (foe == null) continue;
          final teamPower = foe.foe.fold<double>(
            0,
            (a, x) => a + _duelPower(x, actions),
          );
          final entry = <String, dynamic>{
            'i': i,
            'userId': ?(real ? (idleId.isEmpty ? sl.userId : idleId) : null),
            'nickname': real ? '${row!['nickname'] ?? ''}' : '',
            'rank': ?(real && idleId.isEmpty ? sl.rank : null),
            'trophies': real ? (row!['trophies'] as num?)?.toInt() ?? 0 : 0,
            'points': points,
            // 상대가 산 곤충 스킨(이름 옆 뱃지) — 비면 생략. 제안(세션)에도 같이 남아 `/duel/start` 가 돌려준다.
            if (real && foe.ownedSkins.isNotEmpty) 'skins': foe.ownedSkins,
            // 상대 프로필 그림(2026-10-10) — 상대 세이브에서(SQL 의 profiles.avatar 를 기다리지 않는다). 기본이면 생략.
            'avatar': ?(real ? foe.avatar : null),
            // 칭호(2026-11-10) — 업적 id. 앱이 이름으로 바꿔 그린다.
            'title': ?(real ? foe.title : null),
            // 결투 화면에는 **결투 팀 전투력**만(2026-10-01 — 순위표 값이 홈 전투력으로 떨어져 1.84M 로 보였다).
            // 방금 서버가 만든 상대 팀으로 잰 값이라 늘 정확하다.
            'power': teamPower,
            'teamPower': teamPower,
            'team': [
              for (var k = 0; k < foe.foe.length; k++)
                {
                  'sp': foe.foeSpecies[k],
                  'element': foe.foe[k].element.name,
                  'power': _duelPower(foe.foe[k], actions),
                  'skin': ?foe.foeSkins[k],
                  'variant': ?foe.foeVariants[k],
                  // 곤충별 능력치·주특기·기질 — 상대를 보고 전략을 짜게(2026-09-29).
                  'bug': foe.foe[k].toJson(),
                },
            ],
          };
          shown.add(entry);
          offerSlots.add({
            ...entry,
            'foe': [for (final x in foe.foe) x.toJson()],
            'foeSp': foe.foeSpecies,
            'foeSkins': foe.foeSkins,
            'foeVariants': foe.foeVariants,
            'rewardMult': foe.rewardMult,
          });
        }
        final offerId = _newSessionId();
        // 경기장 오행(2026-10-16) — 후보를 고르기 전에 보여 준다(출정 곤충을 바꿀 수 있게). 서버 난수 — 앱이 고를 수 없다.
        // **경기를 시작할 때까지 같은 경기장**(유저마다 한 줄) — 후보 창을 닫았다 다시 열어 원하는 경기장이 나올 때까지
        // 공짜로 다시 굴리지 못하게. `/duel/start` 가 쓴 것으로 표시하면 다음 제안에서 새로 정한다.
        Element? arena;
        if (actions.duelParams.arenaOn) {
          final row = await store.loadSession(_duelArenaRowId(user.id));
          final d = row == null
              ? null
              : Map<String, dynamic>.from(row['data'] as Map);
          final keep =
              d != null &&
                  row!['user_id']?.toString() == user.id &&
                  d['kind'] == 'duelArena' &&
                  d['used'] != true
              ? Element.fromKeyOrNull('${d['arena']}')
              : null;
          arena =
              keep ?? Element.values[_seedRng.nextInt(Element.values.length)];
          if (keep == null) {
            await store.saveSession(_duelArenaRowId(user.id), user.id, {
              'kind': 'duelArena',
              'arena': arena.key,
              'used': false,
            });
          }
        }
        await store.saveSession(offerId, user.id, {
          'kind': 'duelOffer',
          'season': season,
          'at': t.toIso8601String(),
          'used': false,
          'slots': offerSlots,
          'arena': ?arena?.key,
        });
        return _json({
          'offerId': offerId,
          'arena': ?arena?.key,
          'league': league,
          'me': ?(me == null
              ? null
              : {'rank': me.rank, 'trophies': me.trophies}),
          'slots': shown,
        });
      } on StateStoreException catch (e) {
        stderr.writeln('[duel/offer] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 순위표에서 누른 사람의 방어팀(곤충 3마리 · 전투력) — 그 사람의 **세이브**로 서버가 계산한다.
    authed.get('/pvp/profile', (Request req) async {
      final user = userOf(req);
      final target = req.url.queryParameters['user'] ?? '';
      if (target.isEmpty) return _json({'error': 'bad_request'}, status: 400);
      try {
        final raw = await store.load(target);
        final opp = raw == null
            ? null
            : SaveGame.fromJson(migrateToCurrent(raw));
        final team = opp == null
            ? null
            : actions.defenderDuelTeam(
                opp,
                speciesById: species,
                petConfig: cfg.pet,
                enhance: cfg.enhance,
              );
        final list = team ?? const <DuelBug>[];
        final variants = opp == null || team == null
            ? const <String?>[]
            : _defenseVariants(opp);
        final skins = opp == null
            ? const <String>[]
            : publicSkinsOf(opp, cfg.iap);
        return _json({
          'userId': target,
          if (skins.isNotEmpty) 'skins': skins,
          // 프로필 그림(2026-10-10) — 상대 세이브에서. 고르지 않았으면 생략(앱이 기본으로 그린다).
          'avatar': ?opp?.avatar,
          // 칭호(2026-11-10) — 업적 id(달성한 것만 — 업로드 때 서버가 지운다).
          'title': ?opp?.title,
          'league': ?(opp == null
              ? null
              : cfg.battle.leagueAt(pvpLeagueOf(opp, cfg.battle)).id),
          'team': [
            for (var i = 0; i < list.length; i++)
              {
                'sp': list[i].speciesId,
                'element': list[i].element.name,
                'specialty': list[i].specialty.name,
                'sizeMm': list[i].sizeMm,
                'power': _duelPower(list[i], actions),
                'variant': ?(i < variants.length ? variants[i] : null),
                // 곤충을 눌러 능력치를 보게(길드 시트와 같은 방식, 3마리뿐이라 작다).
                'bug': list[i].toJson(),
              },
          ],
          'teamPower': list.fold<double>(
            0,
            (a, x) => a + _duelPower(x, actions),
          ),
        });
      } on StateStoreException catch (e) {
        stderr.writeln('[pvp/profile] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// `/duel/throw`·`/duel/clutch` 공통 마무리 — 세션 저장, 판 사이면 그대로, 경기가 끝났으면
    /// 시즌 점수·세이브·길드전 기록. 위기에서 멈춘 판(`clutch`)도 "판 사이"와 같다(세이브 안 바뀜).
    Future<Response> finishDuelStep(
      String uid,
      String sessionId,
      ({ActionResult result, DuelSession? session}) r,
    ) async {
      if (!r.result.isOk || r.session == null) {
        _noteForged(ops, uid, r.result.error);
        return _json({'error': r.result.error}, status: r.result.status);
      }
      if (!await store.advanceSession(sessionId, r.session!.toJson())) {
        return _json({'error': 'already_finished'}, status: 409);
      }
      // 정산 기간(일 09시~월 09시)엔 리그 결투가 닫혀 매일 결투 상자·축제 결투 몫을 채울 수 없다 —
      // 그동안은 연습 결투를 센다(2026-12-28 사장님 확정). 점수·승수·부상·보상은 여전히 없다.
      final now = actions.now().toUtc();
      if (r.result.extra['done'] == true &&
          r.session!.practice &&
          seasonClosed(now, cfg.battle)) {
        final noted = noteDuelDone(r.result.save!, cfg.battle, now);
        await store.save(uid, noted.toJson());
        return _json({...r.result.extra, 'offers': noted.offers});
      }
      // 연습 결투는 끝나도 세이브·점수·길드전이 없다.
      if (r.result.extra['done'] != true || r.session!.practice) {
        // 판 사이엔 세이브가 안 바뀐다 — 싣지 않는다(이그레스).
        return _json(r.result.extra);
      }
      // 매일 결투 상자 · 도감 세트의 종별 승수(2026-12-27) — 여기서만 센다.
      final scored = await _recordPvpScore(
        store,
        actions,
        uid,
        noteSpeciesWins(
          noteDuelDone(r.result.save!, cfg.battle, actions.now().toUtc()),
          r.session!.myTeamBugIds,
          r.session!.winners,
        ),
      );
      await store.save(uid, scored.toJson());
      // 상대의 방어 기록 한 줄. shortcut: 같은 사람이 동시에 두 번 공격받으면 한 줄이 빠질 수 있다 — 보상이 걸리면 표로 옮긴다.
      final foeId = r.session!.foeUserId;
      if (foeId != null && foeId != uid) {
        try {
          final id = _defenseRowId(foeId);
          final old = await store.loadSession(id);
          final log = (old?['data'] as Map?)?['log'] as List? ?? const [];
          await store.saveSession(id, foeId, {
            'kind': 'defenseLog',
            'log': [
              {
                'at': actions.now().toUtc().toIso8601String(),
                'by': uid,
                'name': scored.nickname,
                // 방어한 쪽에서 본 판 수.
                'w': r.session!.winsB,
                'l': r.session!.winsA,
              },
              ...log.take(_kDefenseLogMax - 1),
            ],
          });
        } catch (e) {
          stderr.writeln('[duel/defenseLog] $foeId: $e');
        }
      }
      // 길드전 4일차(결투) — 서버가 확정한 승리만 센다.
      final ex = r.result.extra;
      if ((ex['winsA'] as num? ?? 0) > (ex['winsB'] as num? ?? 0)) {
        try {
          await guildWar.recordServerAction(uid, 'duelWin');
        } catch (e) {
          stderr.writeln('[duel/guildWar] $uid: $e');
        }
      }
      return _json({...r.result.extra, 'save': scored.toJson()});
    }

    /// 내 방어 기록(2026-12-27) — 누가 내 방어팀에 도전했고 어떻게 됐나(최근 것부터).
    authed.get('/duel/defense', (Request req) async {
      final user = userOf(req);
      try {
        final row = await store.loadSession(_defenseRowId(user.id));
        final data = row?['data'] as Map?;
        return _json({
          'log': data?['kind'] == 'defenseLog' ? data!['log'] : const [],
        });
      } on StateStoreException catch (e) {
        stderr.writeln('[duel/defense] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 연습 결투 시작(2026-11-10, 친구 결투) — 순위표·프로필에서 고른 [opponentId] 의 방어팀과 붙는다.
    /// 티켓·점수·부상·보상이 없고(세션 `practice`), 판 진행은 `/duel/throw`·`/duel/clutch` 그대로.
    /// 계속 돌려 서버 계산을 쓰지 못하게 사람마다 [_kPracticeGap] 간격을 둔다.
    authed.post('/duel/practice', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final team = [
        for (final id in (body['teamBugIds'] as List? ?? const [])) '$id',
      ];
      final opponentId = body['opponentId']?.toString() ?? '';
      if (team.isEmpty || opponentId.isEmpty || opponentId == user.id) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final t0 = actions.now().toUtc();
      try {
        final gapRow = await store.loadSession(_practiceRowId(user.id));
        final last = DateTime.tryParse('${gapRow?['data']?['at']}')?.toUtc();
        if (last != null && t0.difference(last) < _kPracticeGap) {
          return _json({'error': 'practice_cooldown'}, status: 429);
        }
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final built = actions.validateDuelTeam(
          save,
          team,
          speciesById: species,
          petConfig: cfg.pet,
          enhance: cfg.enhance,
          allowInjured: true,
        );
        if (built.error != null) {
          _noteForged(ops, user.id, built.error);
          return _json({'error': built.error}, status: 400);
        }
        final locale = body['locale']?.toString() ?? 'ko';
        final foe = await duelFoe(save, opponentId, '', locale);
        if (foe == null) return _json({'error': 'no_foe'}, status: 404);
        final sessionId = _newSessionId();
        final session = DuelSession(
          id: sessionId,
          userId: user.id,
          seed: _secureSeed(),
          myTeamBugIds: team,
          foe: foe.foe,
          foeSpecies: foe.foeSpecies,
          foeSkins: foe.foeSkins,
          rewardMult: 0,
          winners: const [],
          launches: const [],
          finished: false,
          trophiesAtStart: save.pvpTrophies,
          trophyPrepaid: 0,
          winPoints: 0,
          researchLevels: actions.duelResearchLevels(save),
          arenaPerBout: body['arenaPerBout'] == true,
          practice: true,
        );
        await store.saveSession(sessionId, user.id, session.toJson());
        await store.saveSession(_practiceRowId(user.id), user.id, {
          'kind': 'duelPractice',
          'at': t0.toIso8601String(),
        });
        return _json({
          'sessionId': sessionId,
          'bestOf': actions.duelParams.bestOf,
          'practice': true,
          if (foe.ownedSkins.isNotEmpty) 'skins': foe.ownedSkins,
          'foe': [
            for (var i = 0; i < foe.foe.length; i++)
              _duelFoeJson(
                foe.foe[i],
                skin: foe.foeSkins[i],
                variant: i < foe.foeVariants.length ? foe.foeVariants[i] : null,
              ),
          ],
        });
      } on StateStoreException catch (e) {
        stderr.writeln('[duel/practice] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 결투 시작 — 편성 검증 · 티켓 · 트로피/부상 선차감 · 세션(시드는 주지 않는다).
    authed.post('/duel/start', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final team = [
        for (final id in (body['teamBugIds'] as List? ?? const [])) '$id',
      ];
      final offerId = body['offerId']?.toString() ?? '';
      final pick = (body['pick'] as num?)?.toInt() ?? -1;
      if (team.isEmpty || offerId.isEmpty || pick < 0) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final t0 = actions.now().toUtc();
      if (seasonClosed(t0, cfg.battle)) {
        return _json({'error': 'season_closed'}, status: 409);
      }
      try {
        // 제안 확인 — 내 것 · 안 쓴 것 · 30분 안 · 이번 시즌.
        final offerRow = await store.loadSession(offerId);
        if (offerRow == null || offerRow['user_id']?.toString() != user.id) {
          return _json({'error': 'no_offer'}, status: 404);
        }
        final offer = Map<String, dynamic>.from(offerRow['data'] as Map);
        final at = DateTime.tryParse('${offer['at']}')?.toUtc();
        final curSeason = seasonIdOf(seasonStartAt(t0, cfg.battle), cfg.battle);
        if (offer['kind'] != 'duelOffer' ||
            offer['used'] == true ||
            at == null ||
            t0.difference(at) > const Duration(minutes: 30) ||
            offer['season'] != curSeason) {
          return _json({'error': 'offer_expired'}, status: 409);
        }
        Map<String, dynamic>? slot;
        for (final x in (offer['slots'] as List? ?? const [])) {
          final m = Map<String, dynamic>.from(x as Map);
          if (m['i'] == pick) slot = m;
        }
        if (slot == null) return _json({'error': 'no_offer'}, status: 404);
        final foe = (
          foe: [
            for (final x in (slot['foe'] as List))
              DuelBug.fromJson(Map<String, dynamic>.from(x as Map)),
          ],
          foeSpecies: [for (final x in (slot['foeSp'] as List)) '$x'],
          foeSkins: [for (final x in (slot['foeSkins'] as List)) x?.toString()],
          // 배포 전에 만든 제안에는 없다(null → 이색 없이 그린다).
          foeVariants: [
            for (final x in (slot['foeVariants'] as List? ?? const []))
              x?.toString(),
          ],
          rewardMult: (slot['rewardMult'] as num?)?.toDouble() ?? 1.0,
        );
        // 상대 스킨 뱃지 — 배포 전에 만든 제안에는 없다(뱃지 없이 그린다).
        final foeOwnedSkins = [
          for (final x in (slot['skins'] as List? ?? const [])) '$x',
        ];
        final winPoints = (slot['points'] as num).toInt();
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final built = actions.validateDuelTeam(
          save,
          team,
          speciesById: species,
          petConfig: cfg.pet,
          enhance: cfg.enhance,
        );
        if (built.error != null) {
          _noteForged(ops, user.id, built.error);
          return _json({'error': built.error}, status: 400);
        }
        final started = actions.startDuel(
          save,
          myTeamBugIds: team,
          rewardMult: foe.rewardMult,
          speciesById: species,
          petConfig: cfg.pet,
          winPoints: winPoints,
        );
        if (!started.isOk) {
          return _json(
            _ticketError(actions, save, started.error),
            status: started.status,
          );
        }
        // 제안은 한 번만 쓴다 — 동시에 여러 번 보내면 티켓 한 장으로 여러 경기가 열렸다(2026-12-29 점검).
        if (!await store.advanceSession(offerId, {
          ...offer,
          'used': true,
        }, flag: 'used')) {
          return _json({'error': 'offer_expired'}, status: 409);
        }
        final sessionId = _newSessionId();
        final session = DuelSession(
          id: sessionId,
          userId: user.id,
          seed: _secureSeed(),
          myTeamBugIds: team,
          foe: foe.foe,
          foeSpecies: foe.foeSpecies,
          foeSkins: foe.foeSkins,
          rewardMult: foe.rewardMult,
          winners: const [],
          launches: const [],
          finished: false,
          trophiesAtStart: started.extra['trophiesAtStart'] as int,
          trophyPrepaid: started.extra['trophyPrepaid'] as int,
          winPoints: winPoints,
          foeUserId: slot['userId'] as String?,
          // 연구 레벨 스냅샷 — 시작과 탭 반격 사이에 연구가 끝나도 같은 판이 되게.
          researchLevels: actions.duelResearchLevels(save),
          arena: offer['arena'] is String
              ? Element.fromKeyOrNull(offer['arena'] as String)
              : null,
          // 판마다 경기장(2026-10-26) — 안다고 알린 앱만. 옛 앱은 첫 경기장만 그려서 판정과 그림이 갈린다.
          arenaPerBout: body['arenaPerBout'] == true,
        );
        await store.saveSession(sessionId, user.id, session.toJson());
        // 경기장을 썼다 — 다음 제안에서 새 경기장(2026-10-16).
        if (session.arena != null) {
          await store.saveSession(_duelArenaRowId(user.id), user.id, {
            'kind': 'duelArena',
            'arena': session.arena!.key,
            'used': true,
          });
        }
        // 패배분 선차감도 트로피 변화다 — 시즌 점수에 같이 반영한다.
        final scored = await _recordPvpScore(
          store,
          actions,
          user.id,
          started.save!,
        );
        await store.save(user.id, scored.toJson());
        return _json({
          'sessionId': sessionId,
          'arena': ?session.arena?.key,
          'bestOf': actions.duelParams.bestOf,
          'winPoints': winPoints,
          if (started.extra['tickets'] != null)
            'tickets': started.extra['tickets'],
          if (started.extra['ticketsAt'] != null)
            'ticketsAt': started.extra['ticketsAt'],
          if (foeOwnedSkins.isNotEmpty) 'skins': foeOwnedSkins,
          'foe': [
            for (var i = 0; i < foe.foe.length; i++)
              _duelFoeJson(
                foe.foe[i],
                skin: foe.foeSkins[i],
                variant: i < foe.foeVariants.length ? foe.foeVariants[i] : null,
              ),
          ],
        });
      } on StateStoreException catch (e) {
        stderr.writeln('[duel/start] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 한 판 던지기 — 게이지 값(0~1)을 받아 서버가 그 판을 확정하고 궤적을 돌려준다.
    authed.post('/duel/throw', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final sessionId = body['sessionId']?.toString() ?? '';
      final launch = (body['launch'] as num?)?.toDouble();
      if (sessionId.isEmpty || launch == null) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      try {
        final row = await store.loadSession(sessionId);
        if (row == null) return _json({'error': 'no_session'}, status: 404);
        // 남의 세션을 진행시킬 수 없다.
        if (row['user_id']?.toString() != user.id) {
          return _json({'error': 'forbidden'}, status: 403);
        }
        final data = Map<String, dynamic>.from(row['data'] as Map);
        if (!DuelSession.isDuel(data)) {
          return _json({'error': 'not_duel'}, status: 400);
        }
        final session = DuelSession.fromJson(data);
        // 끝난 세션을 다시 돌려 보상을 두 번 받지 못하게.
        if (session.finished) {
          return _json({'error': 'already_finished'}, status: 409);
        }
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final r = _asClutchTester(
          actions,
          user.id,
          () => actions.duelThrow(
            save,
            session,
            launch: launch,
            speciesById: species,
            petConfig: cfg.pet,
            enhance: cfg.enhance,
            // 1.0.18+ 앱만 탭 반격을 받는다 — 모르는 앱(1.0.17)은 자동 점수로 끝까지(멈춘 판을 받지 않게).
            clutch: _clutchCapable(req, body),
          ),
        );
        return await finishDuelStep(user.id, sessionId, r);
      } on StateStoreException catch (e) {
        stderr.writeln('[duel/throw] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 탭 반격 점수(훈련 v2 §4) — 멈춘 위기(`index`)에 점수(0~1)를 넣고 같은 seed 로 다시 계산해
    /// 다음 위기 또는 판 끝까지 돌려준다. 응답은 `/duel/throw` 와 같은 모양(`bout` 은 판 처음부터).
    authed.post('/duel/clutch', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final sessionId = body['sessionId']?.toString() ?? '';
      final index = (body['index'] as num?)?.toInt();
      final score = (body['score'] as num?)?.toDouble();
      if (sessionId.isEmpty || index == null || score == null) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      try {
        final row = await store.loadSession(sessionId);
        if (row == null) return _json({'error': 'no_session'}, status: 404);
        if (row['user_id']?.toString() != user.id) {
          return _json({'error': 'forbidden'}, status: 403);
        }
        final data = Map<String, dynamic>.from(row['data'] as Map);
        if (!DuelSession.isDuel(data)) {
          return _json({'error': 'not_duel'}, status: 400);
        }
        final session = DuelSession.fromJson(data);
        if (session.finished) {
          return _json({'error': 'already_finished'}, status: 409);
        }
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final r = _asClutchTester(
          actions,
          user.id,
          () => actions.duelClutch(
            save,
            session,
            index: index,
            score: score,
            speciesById: species,
            petConfig: cfg.pet,
            enhance: cfg.enhance,
          ),
        );
        return await finishDuelStep(user.id, sessionId, r);
      } on StateStoreException catch (e) {
        stderr.writeln('[duel/clutch] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 부화 수령(알 → 유충) — 타이머 완료를 서버가 확인한다.
    authed.post('/incubate/collect', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final bugId = body['bugId']?.toString() ?? '';
      if (bugId.isEmpty) return _json({'error': 'bad_request'}, status: 400);
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final r = actions.collectIncubated(save, bugId);
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        await store.save(user.id, r.save!.toJson());
        return _json({'save': r.save!.toJson(), ...r.extra});
      } on StateStoreException catch (e) {
        stderr.writeln('[incubate/collect] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 곤충 분해 → 젤리. 지급량은 서버가 pets.json 에서 정한다.
    authed.post('/disassemble', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final bugId = body['bugId']?.toString() ?? '';
      if (bugId.isEmpty) return _json({'error': 'bad_request'}, status: 400);
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final r = actions.disassembleBug(save, bugId, petConfig: cfg.pet);
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        await store.save(user.id, r.save!.toJson());
        return _json({'save': r.save!.toJson(), ...r.extra});
      } on StateStoreException catch (e) {
        stderr.writeln('[disassemble] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    authed.post('/purchase', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final productId = body['productId']?.toString() ?? '';
      final token = body['purchaseToken']?.toString() ?? '';
      if (productId.isEmpty || token.isEmpty) {
        return _json({'error': 'bad_request'}, status: 400);
      }

      // 1) 영수증부터 검증 — 통과 못 하면 세이브를 건드리지 않는다.
      final outcome = await verifier.verify(
        productId: productId,
        purchaseToken: token,
        userJwt: _jwtOf(req),
        transactionId: body['transactionId']?.toString(),
      );
      final verdict = outcome.verdict;
      if (verdict == VerifyVerdict.invalid) {
        return _json({'error': 'invalid_receipt'}, status: 402);
      }
      if (verdict == VerifyVerdict.unknown) {
        // 판정 불가 — 지급하지 않고 클라이언트가 재시도하게 둔다.
        return _json({'error': 'verification_unavailable'}, status: 503);
      }

      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        // 지급 식별자 = 거래 고유 키(iOS `ios:<transaction_id>`, 2026-11-09) · 없으면 영수증 토큰
        // (안드로이드는 토큰이 곧 거래 고유값). 같은 거래를 다시 내도 멱등.
        final r = actions.grantPurchase(
          save,
          productId: productId,
          purchaseId: outcome.purchaseKey ?? token,
        );
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        // 새로 지급했으면 저장 횟수를 올린다(2026-11-25 출시 전 점검 — `/offer/claim`·교리와 같은 이유).
        // 응답이 끊기면 기기의 다음 업로드가 지급한 젤리를 덮고 "받았다"는 표식만 남았다(돈을 내고 못 받음).
        // 올려 두면 그 업로드가 `stale_save` 로 거절되고 앱이 저장본(지급분 포함)을 채택한다.
        // 이미 지급된 거래(멱등)·운영 지급(`/admin/grant` — 접속 중인 유저의 최근 진행을 잃게 하지 않는다)은 올리지 않는다.
        final granted = r.extra['alreadyGranted'] == true
            ? r.save!
            : r.save!.copyWith(
                saveRev: save.saveRev + GameActions.serverRevJump,
              );
        await store.save(user.id, granted.toJson());
        // 길드 선물(새로 지급한 결제만) — 느리거나 실패해도 결제 응답은 막지 않는다.
        if (r.extra['alreadyGranted'] != true) {
          await guildGifts
              .onPurchase(
                userId: user.id,
                nickname: granted.nickname,
                priceKrw: cfg.iap.byId(productId)?.priceKrw ?? 0,
                purchaseKey: outcome.purchaseKey ?? token,
                passUntil: guildPassUntil(granted),
              )
              .timeout(const Duration(seconds: 5), onTimeout: () {});
        }
        return _json({'save': granted.toJson(), ...r.extra});
      } on StateStoreException catch (e) {
        stderr.writeln('[purchase] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    authed.post('/battle', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final teamIds = [
        for (final id in (body['teamBugIds'] as List? ?? const []))
          id.toString(),
      ];
      final opponentId = body['opponentUserId']?.toString() ?? '';
      // 전투 로그의 곤충 이름을 어느 언어로 구울지. 구버전 앱은 안 보내므로
      // 'ko' 로 떨어뜨린다(예전 동작 유지).
      final locale = body['locale']?.toString() ?? 'ko';
      // 야생(합성) 상대는 티어 id 만 받는다 — 배율은 서버가 config 에서 고른다.
      final tierId = body['tierId']?.toString() ?? '';
      if (teamIds.isEmpty || (opponentId.isEmpty && tierId.isEmpty)) {
        return _json({'error': 'bad_request'}, status: 400);
      }

      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);

        final List<BattleBug> foe;
        final List<String> foeSpecies;
        // 상대가 산 스킨(그림용). 야생은 전부 null.
        final List<String?> foeSkins;
        final double rewardMult;
        // ⚠️ 자기 자신과는 싸울 수 없다(수동 전투와 같은 규칙).
        if (opponentId == user.id) {
          return _json({'error': 'self_opponent'}, status: 400);
        }
        if (opponentId.isNotEmpty) {
          // 실 유저 상대 — 방어팀을 서버가 DB 에서 직접 읽는다.
          final rows = await store.loadDefenderTeam(opponentId);
          if (rows == null || rows.isEmpty) {
            return _json({'error': 'opponent_not_found'}, status: 404);
          }
          foe = [
            for (var i = 0; i < rows.length; i++)
              _defenderToBattleBug(rows[i], i, species, locale),
          ];
          foeSpecies = [for (final d in rows) d['sp']?.toString() ?? ''];
          foeSkins = [for (final d in rows) _defenderSkin(d)];
          rewardMult = 1.0;
        } else {
          // 야생 상대 — 서버가 내 로스터 기준으로 만든다.
          final wild = actions.buildWildTeam(
            save,
            locale: locale,
            tierId: tierId,
            speciesById: species,
            petConfig: cfg.pet,
          );
          if (wild == null) {
            return _json({'error': 'cannot_build_wild'}, status: 400);
          }
          foe = wild.team;
          foeSpecies = wild.speciesIds;
          foeSkins = List<String?>.filled(wild.team.length, null);
          rewardMult = wild.tier.rewardMult;
        }

        // 시드는 **서버가 정한다** — 클라가 유리한 시드를 고르지 못하게.
        final seed = _secureSeed();
        final r = actions.runBattle(
          save,
          myTeamBugIds: teamIds,
          foeTeam: foe,
          location: foe.first.element,
          seed: seed,
          rewardMult: rewardMult,
          speciesById: species,
          petConfig: cfg.pet,
        );
        if (!r.isOk) {
          _noteForged(ops, user.id, r.error);
          return _json(_ticketError(actions, save, r.error), status: r.status);
        }
        final scored = await _recordPvpScore(
          store,
          actions,
          user.id,
          GameActions.legacyDuelScore(save, r.save!),
        );
        await store.save(user.id, scored.toJson());
        return _json({
          'save': scored.toJson(),
          ...r.extra,
          // 야생은 서버가 만든 상대다 — 앱이 이걸로 그리고 재생해야
          // 연출이 서버 결과와 일치한다.
          'foe': [
            for (var i = 0; i < foe.length; i++)
              _foeJson(
                foe[i],
                i < foeSpecies.length ? foeSpecies[i] : '',
                skin: i < foeSkins.length ? foeSkins[i] : null,
              ),
          ],
        });
      } on StateStoreException catch (e) {
        stderr.writeln('[battle] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 결투 티켓 충전 — 광고(`/pvp/ticket/ad`) · 젤리(`/pvp/ticket/refill`).
    ///
    /// 티켓은 서버 소유라 앱이 로컬로 늘려봐야 업로드 때 덮인다. 그래서 충전은
    /// 반드시 여기를 거친다. 응답에 **세이브를 싣지 않는다** — 바뀌는 건 티켓
    /// 몇 바이트인데 세이브를 왕복시키면 이그레스 요금만 는다(2026-07 사고).
    Future<Response> ticketAction(
      Request req,
      String tag,
      ActionResult Function(SaveGame) run,
    ) async {
      final user = userOf(req);
      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final r = run(save);
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        await store.save(user.id, r.save!.toJson());
        return _json(r.extra);
      } on StateStoreException catch (e) {
        stderr.writeln('[$tag] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    }

    // ── 공지 · 운영 우편 · 선물코드 ──
    //
    // 셋 다 "서버가 유저에게 보낸다"는 하나의 일이다. 지급은 반드시 서버가
    // 하고 앱은 결과 세이브를 채택한다(구매와 같은 방식) — 앱이 스스로 더하면
    // 다음 업로드에서 골드 급증 상한에 걸려 정당한 보상이 잘린다.

    /// 진행 중인 공지 목록. 보상이 아니라 읽을거리라 세이브를 건드리지 않는다.
    /// 운영자에게 문의 — 텔레그램으로 밀어 준다.
    ///
    /// 게임 내 채팅으로 버그를 알리는 유저가 많은데(2026-08-30 제보 다수),
    /// 채팅은 흘러가서 운영자가 놓친다. 문의는 놓치면 안 되는 신호다.
    authed.post('/support', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final msg = (body['message'] as String?)?.trim() ?? '';
      if (msg.isEmpty) return _json({'error': 'empty'}, status: 400);
      if (!support.available) {
        return _json({'error': 'unavailable'}, status: 503);
      }
      final t = actions.now().toUtc();
      final left = support.remainingCooldown(user.id, t);
      if (left > Duration.zero) {
        // 도배 방지 — 남은 시간을 알려 준다(앱이 안내에 쓴다).
        return _json({
          'error': 'too_fast',
          'retryAfterSec': left.inSeconds,
        }, status: 429);
      }
      // 상황 파악에 필요한 값은 **서버가 세이브에서 읽는다** — 앱이 보내면
      // 조작할 수 있고, 무엇보다 앱이 빠뜨리면 아무것도 못 본다.
      SaveGame? save;
      try {
        save = await loadSave(user.id);
      } on StateStoreException {
        save = null; // 세이브를 못 읽어도 문의는 전달한다
      }
      final ok = await support.send(
        userId: user.id,
        message: msg.length > SupportNotifier.maxLength
            ? msg.substring(0, SupportNotifier.maxLength)
            : msg,
        context: {
          '닉네임': save?.nickname,
          '스테이지': save?.stageNumber,
          '회차': save?.difficultyTier,
          '레벨': save?.level,
          '골드': save?.gold,
          '곤충': save?.bugs.length,
          '앱버전': body['appVersion'],
          '기기': body['device'],
        },
        now: t,
      );
      return ok
          ? _json({'ok': true})
          : _json({'error': 'send_failed'}, status: 502);
    });

    authed.get('/notices', (Request req) async {
      try {
        final rows = await store.loadNotices(now: actions.now().toUtc());
        return _json({'notices': rows});
      } on StateStoreException catch (e) {
        stderr.writeln('[notices] $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 내가 아직 안 받은 우편(개인 + 전체 발송).
    authed.get('/mail', (Request req) async {
      final user = userOf(req);
      try {
        final rows = await store.loadMail(
          userId: user.id,
          now: actions.now().toUtc(),
        );
        return _json({'mail': rows});
      } on StateStoreException catch (e) {
        stderr.writeln('[mail] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 우편 수령 → 재화 지급. 중복 수령은 `mail_claims` 기본키가 막는다.
    authed.post('/mail/claim', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final mailId = body['id']?.toString() ?? '';
      if (mailId.isEmpty) return _json({'error': 'bad_request'}, status: 400);

      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final now = actions.now().toUtc();
        final rows = await store.loadMail(userId: user.id, now: now);
        final row = rows.cast<Map<String, dynamic>?>().firstWhere(
          (r) => '${r!['id']}' == mailId,
          orElse: () => null,
        );
        // 목록에 없다 = 남의 우편이거나, 기간이 지났거나, 이미 받았다.
        if (row == null) return _json({'error': 'mail_not_found'}, status: 404);

        // **먼저 수령을 확정**하고 지급한다. 순서가 반대면 지급 후 기록에
        // 실패했을 때 같은 우편을 계속 받을 수 있다.
        if (!await store.claimMail(mailId, user.id)) {
          return _json({'error': 'already_claimed'}, status: 409);
        }
        final r = actions.grantRewardRow(save, row);
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        await store.save(user.id, r.save!.toJson());
        return _json({'save': r.save!.toJson(), ...r.extra});
      } on StateStoreException catch (e) {
        stderr.writeln('[mail/claim] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 선물코드 사용 → 재화 지급(계정당 1회).
    authed.post('/code/redeem', (Request req) async {
      final user = userOf(req);
      final Map<String, dynamic> body;
      try {
        body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final code = (body['code']?.toString() ?? '').trim().toUpperCase();
      if (code.isEmpty || code.length > 32) {
        return _json({'error': 'bad_code'}, status: 400);
      }

      try {
        final save = await loadSave(user.id);
        if (save == null) return _json({'error': 'no_save'}, status: 409);
        final row = await store.loadGiftCode(code);
        if (row == null) return _json({'error': 'bad_code'}, status: 404);

        final ends = row['ends_at'];
        if (ends is String) {
          final e = DateTime.tryParse(ends)?.toUtc();
          if (e != null && !actions.now().toUtc().isBefore(e)) {
            return _json({'error': 'code_expired'}, status: 410);
          }
        }
        final maxUses = (row['max_uses'] as num?)?.toInt();
        final used = (row['used_count'] as num?)?.toInt() ?? 0;
        if (maxUses != null && used >= maxUses) {
          return _json({'error': 'code_exhausted'}, status: 409);
        }

        // 계정당 1회 — DB 기본키 충돌로 막는다(연타·재시도 안전).
        if (!await store.redeemGiftCode(code, user.id)) {
          return _json({'error': 'code_already_used'}, status: 409);
        }
        final r = actions.grantRewardRow(save, row);
        if (!r.isOk) return _json({'error': r.error}, status: r.status);
        await store.save(user.id, r.save!.toJson());
        await store.bumpGiftCodeUse(code);
        return _json({'save': r.save!.toJson(), ...r.extra});
      } on StateStoreException catch (e) {
        stderr.writeln('[code/redeem] ${user.id}: $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    // ── 운영 관리 패널 API (/admin/*) ──
    //
    // 인증은 **Supabase JWT 가 아니라 관리자 키**다(운영자는 게임 계정이
    // 아닐 수 있다). 그래서 authed 라우터가 아닌 public 에 달고 키를 직접 본다.
    //
    // ⚠️ `ADMIN_KEY` 가 없으면 **엔드포인트를 아예 열지 않는다.** 기본값을 두면
    // 환경변수를 깜빡한 배포가 전 유저에게 재화를 뿌릴 수 있는 문을 연 채로 뜬다.
    // ⚠️ **양끝 공백·BOM 을 반드시 걷어낸다.** PowerShell 로 시크릿을 만들면
    // (`$key | gcloud secrets create ... --data-file=-`) 값 끝에 CRLF 가, 앞에
    // BOM 이 붙는다. 실제로 40자 키가 46바이트로 저장돼 로그인이 계속 실패했다.
    // Dart 의 trim() 은 U+FEFF(BOM)까지 제거한다.
    final key = (adminKey ?? Platform.environment['ADMIN_KEY'] ?? '').trim();

    /// 관리자 키 검사. 길이·내용이 모두 같을 때만 통과(시간차를 줄여 비교).
    bool adminOk(Request req) {
      if (key.isEmpty) return false;
      // 붙여넣기에 딸려온 공백도 걷어낸다(사람이 손으로 옮기는 값이다).
      final given = (req.headers['x-admin-key'] ?? '').trim();
      if (given.length != key.length) return false;
      var diff = 0;
      for (var i = 0; i < key.length; i++) {
        diff |= given.codeUnitAt(i) ^ key.codeUnitAt(i);
      }
      return diff == 0;
    }

    /// 운영 지급의 **1건당 상한**. 오타 한 번으로 전 유저에게 젤리 100만이
    /// 나가는 사고를 코드로 막는다(UI 검증만으로는 못 막는다).
    const adminMaxGold =
        1000000000000000; // 1,000조 — 난이도별 골드가 수조까지 커서 1,000만은 못 보냈다(2026-10-05). JS 안전 정수(9e15) 안.
    const adminMaxJelly = 10000;
    // ⚠️ 10만이었는데 **정상화 되돌리기가 불가능했다**(2026-09-01):
    // 재료를 2,000만으로 맞추려면 우편을 200번 보내야 했다.
    // 이건 밸런스 규칙이 아니라 **오타 방어선**이다 — 자릿수 하나 더 친 것을
    // 잡으면 되고, 운영자가 실제로 해야 하는 값은 통과시켜야 한다.
    // 2026-10-05 5,000만 → 1,000조: 재료 수량도 난이도·스테이지로 수조까지 커서 걸렸다(골드와 같은 이유).
    const adminMaxMaterial = 1000000000000000;
    // 요정 재료(2026-10-05 우편 지급 추가) — 가루는 레벨업에 수십만씩 들어 넉넉히, 속성석·가속기는 개수라 작게.
    const adminMaxFairyDust = 1000000000000;
    const adminMaxFairyItem = 1000000;

    /// 지급 필드 정규화 + 상한 검사.
    ///
    /// 상한을 넘으면 **잘라서 보내지 않고 거절**한다. 조용히 잘라 보내면
    /// 운영자는 100만을 보냈다고 믿는데 실제로는 1만이 나가 있다.
    /// 음수는 0으로 만든다(운영 실수로 재화를 뺏는 일은 없어야 한다).
    (Map<String, int>, String?) rewardFields(Map<String, dynamic> b) {
      int n(String k) {
        final v = b[k];
        final i = (v is num) ? v.toInt() : 0;
        return i < 0 ? 0 : i;
      }

      final out = {
        'gold': n('gold'),
        'jelly': n('jelly'),
        'chitin': n('chitin'),
        'mineral': n('mineral'),
        'sap': n('sap'),
      };
      if (out['gold']! > adminMaxGold) return (out, 'gold_too_large');
      if (out['jelly']! > adminMaxJelly) return (out, 'jelly_too_large');
      for (final k in ['chitin', 'mineral', 'sap']) {
        if (out[k]! > adminMaxMaterial) return (out, 'material_too_large');
      }
      return (out, null);
    }

    /// 요정 재료 정규화 + 상한 검사 — `{dust, stones:{부가키:n}, accelerators:{id:n}}`.
    /// 0 은 빼고, 아무것도 없으면 null(칸을 비운다). 모르는 키는 거절한다 — 오타로 쓸모없는
    /// 속성석이 나가면 유저 화면엔 안 보이고 세이브에만 쌓인다.
    (Map<String, dynamic>?, String?) fairyFields(Map<String, dynamic> b) {
      final f = b['fairy'];
      if (f is! Map) return (null, null);
      int n(Object? v) {
        final i = (v is num) ? v.toInt() : 0;
        return i < 0 ? 0 : i;
      }

      final cfg = actions.config.fairy;
      final stoneKeys = cfg?.subWeight.keys.toSet() ?? const <String>{};
      final accIds = <String>{
        for (final a in cfg?.accelerators ?? const []) a.id,
      };
      Map<String, int>? group(Object? raw, Set<String> allowed, String err) {
        if (raw is! Map) return const {};
        final out = <String, int>{};
        for (final e in raw.entries) {
          final v = n(e.value);
          if (v == 0) continue;
          if (!allowed.contains('${e.key}') || v > adminMaxFairyItem)
            return null;
          out['${e.key}'] = v;
        }
        return out;
      }

      final dust = n(f['dust']);
      if (dust > adminMaxFairyDust) return (null, 'fairy_dust_too_large');
      final stones = group(f['stones'], stoneKeys, 'stone');
      if (stones == null) return (null, 'fairy_stone_invalid');
      final accs = group(f['accelerators'], accIds, 'acc');
      if (accs == null) return (null, 'fairy_accelerator_invalid');
      if (dust == 0 && stones.isEmpty && accs.isEmpty) return (null, null);
      return (
        {
          if (dust > 0) 'dust': dust,
          if (stones.isNotEmpty) 'stones': stones,
          if (accs.isNotEmpty) 'accelerators': accs,
        },
        null,
      );
    }

    /// 본문 파싱 + 키 검사를 한 번에. 통과하면 본문을, 아니면 응답을 돌려준다.
    Future<(Map<String, dynamic>?, Response?)> adminBody(Request req) async {
      if (!adminOk(req)) {
        return (null, _json({'error': 'unauthorized'}, status: 401));
      }
      try {
        final raw = await req.readAsString();
        final b = raw.isEmpty
            ? <String, dynamic>{}
            : jsonDecode(raw) as Map<String, dynamic>;
        return (b, null);
      } catch (_) {
        return (null, _json({'error': 'bad_request'}, status: 400));
      }
    }

    String? clean(Object? v, int max) {
      final s = v?.toString().trim() ?? '';
      if (s.isEmpty) return null;
      return s.length > max ? s.substring(0, max) : s;
    }

    public.get('/admin/data', (Request req) async {
      if (!adminOk(req)) return _json({'error': 'unauthorized'}, status: 401);
      try {
        return _json(await store.adminData());
      } on StateStoreException catch (e) {
        stderr.writeln('[admin/data] $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    // 왕중왕전 확인(2026-11-12 사장님 확정) — 접수가 닫힌 뒤 24시간(월 09시 확정 전)에 상위 참가 곤충을 보고,
    // 조작으로 보이는 참가는 실격시킨다(참가 기록·확정 결과를 지우면 대진을 다시 계산한다).
    public.get('/admin/kotk', (Request req) async {
      if (!adminOk(req)) return _json({'error': 'unauthorized'}, status: 401);
      final t = actions.now().toUtc();
      final weeks = [
        abyssWeekId(t, cfg.battle),
        abyssWeekId(t.subtract(const Duration(days: 7)), cfg.battle),
      ];
      try {
        final out = <Map<String, dynamic>>[];
        for (final w in weeks) {
          final rows = await store.kotkEntries(w);
          final res = await _kotkResultOf(store, actions, w, t);
          final place = res?.result.placement ?? const <String, int>{};
          final sorted = [...rows]
            ..sort(
              (a, b) => ((b['power'] as num?) ?? 0).compareTo(
                (a['power'] as num?) ?? 0,
              ),
            );
          out.add({
            'week': w,
            'round': ?cfg.battle.kotk.roundOf(w),
            'count': rows.length,
            'closed': res != null,
            'confirmed': _kotkConfirmed(w, t, cfg.battle),
            'entries': [
              for (final r in sorted.take(32))
                {
                  'userId': r['user_id'],
                  'nickname': r['nickname'],
                  'species': r['species_id'],
                  'power': r['power'],
                  'place': ?place['${r['user_id']}'],
                  'bug': r['bug'],
                },
            ],
          });
        }
        return _json({'weeks': out});
      } on StateStoreException catch (e) {
        stderr.writeln('[admin/kotk] $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    public.post('/admin/kotk/disqualify', (Request req) async {
      final (b, err) = await adminBody(req);
      if (err != null) return err;
      final week = clean(b!['week'], 20);
      final uid = clean(b['userId'], 64);
      if (week == null || uid == null) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      // 확정된 주는 바꾸지 않는다 — 이미 표본·보상이 반영된 사람과 어긋난다.
      if (_kotkConfirmed(week, actions.now().toUtc(), cfg.battle)) {
        return _json({'error': 'already_confirmed'}, status: 409);
      }
      try {
        await store.deleteKotkEntry(week, uid);
        await store.deleteKotkResult(week);
        _kotkCache.remove(week);
        _kotkCacheAt.remove(week);
        stderr.writeln('[admin/kotk] 실격 $week $uid');
        return _json({'ok': true});
      } on StateStoreException catch (e) {
        stderr.writeln('[admin/kotk/disqualify] $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    public.post('/admin/notice', (Request req) async {
      final (b, err) = await adminBody(req);
      if (err != null) return err;
      final title = clean(b!['title'], 100);
      if (title == null) return _json({'error': 'title_required'}, status: 400);
      try {
        // 영어·일본어는 **적었을 때만** 넣는다 — 비워 두면 키를 빼서, 언어 칸 SQL 이
        // 아직 안 돌았어도 한국어 공지는 그대로 올라간다(2026-10-03).
        final titleEn = clean(b['titleEn'], 100);
        final bodyEn = clean(b['bodyEn'], 1000);
        final titleJa = clean(b['titleJa'], 100);
        final bodyJa = clean(b['bodyJa'], 1000);
        await store.insertRow('notices', {
          'title': title,
          'body': clean(b['body'], 1000) ?? '',
          'pinned': b['pinned'] == true,
          if (b['endsAt'] != null) 'ends_at': b['endsAt'],
          if (titleEn != null) 'title_en': titleEn,
          if (bodyEn != null) 'body_en': bodyEn,
          if (titleJa != null) 'title_ja': titleJa,
          if (bodyJa != null) 'body_ja': bodyJa,
        });
        return _json({'ok': true});
      } on StateStoreException catch (e) {
        stderr.writeln('[admin/notice] $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    public.post('/admin/mail', (Request req) async {
      final (b, err) = await adminBody(req);
      if (err != null) return err;
      final title = clean(b!['title'], 100);
      if (title == null) return _json({'error': 'title_required'}, status: 400);
      final (reward, tooBig) = rewardFields(b);
      if (tooBig != null) return _json({'error': tooBig}, status: 400);
      final (fairy, fairyErr) = fairyFields(b);
      if (fairyErr != null) return _json({'error': fairyErr}, status: 400);
      try {
        await store.insertRow('user_mail', {
          // null = 전체 유저 대상(점검 보상 등).
          'user_id': clean(b['userId'], 64),
          'title': title,
          'body': clean(b['body'], 1000) ?? '',
          ...reward,
          // ⚠️ 칸이 없을 때(SQL 전) 넣으면 실패하므로 있을 때만 싣는다.
          if (fairy != null) 'fairy': fairy,
          if (b['endsAt'] != null) 'ends_at': b['endsAt'],
        });
        return _json({'ok': true});
      } on StateStoreException catch (e) {
        stderr.writeln('[admin/mail] $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 이벤트 참가권 지급(테스트·운영용).
    ///
    /// ⚠️ 참가권은 **서버 소유 필드**라 앱이 세이브를 고쳐 늘릴 수 없다 —
    /// 그래서 개발자 모드도 이 경로로 받아야 한다. 아무나 부르면 순위가 무너지므로
    /// **운영 키(`x-admin-key`)** 로만 연다. 상한도 둔다(오타 한 번으로 참가권
    /// 수천 장이 나가면 그 회차 순위는 그대로 무효다).
    public.post('/admin/event-ticket', (Request req) async {
      final (b, err) = await adminBody(req);
      if (err != null) return err;
      final userId = clean(b!['userId'], 64);
      if (userId == null) return _json({'error': 'user_required'}, status: 400);
      final want = (b['amount'] is num) ? (b['amount'] as num).toInt() : 1;
      if (want < 1 || want > 20) {
        return _json({'error': 'amount_out_of_range'}, status: 400);
      }
      final ev = cfg.event;
      if (ev == null) return _json({'error': 'event_closed'}, status: 404);
      try {
        final raw = await store.load(userId);
        if (raw == null) return _json({'error': 'no_save'}, status: 404);
        final save = SaveGame.fromJson(migrateToCurrent(raw));
        // 하루 충전 카운터 초기화(개발자 모드 확인용). 카운터는 서버 소유라
        // 앱이 세이브를 고쳐도 다음 병합에서 되돌아온다 — 이 경로뿐이다.
        if (b['resetDaily'] == true) {
          final counts = Map<String, int>.from(save.adUseCounts)
            ..remove(kAdFeatureEventTicket);
          final out = save.copyWith(adUseCounts: counts);
          await store.save(userId, out.toJson());
          return _json({'ok': true, 'resetDaily': true});
        }
        final now = actions.eventTicketsNow(save);
        // 상한을 넘겨서 주지 않는다 — 상한이 곧 하루 판수 제한이다.
        final next = (now.tickets + want).clamp(0, ev.ticketMax);
        final out = save.copyWith(eventTickets: next, eventTicketsAt: now.at);
        await store.save(userId, out.toJson());
        return _json({'ok': true, 'tickets': next, 'max': ev.ticketMax});
      } on StateStoreException catch (e) {
        stderr.writeln('[admin/event-ticket] $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 지급 우편의 제목·본문 — **상품 이름을 제목에 넣는다**.
    ///
    /// 고정 문자열("운영자 지급")만 쓰면 무엇을 받는지가 안 보인다. 유저는
    /// 자기가 무엇을 받는지로 우편을 판단한다(2026-09-01 지적).
    ///
    /// ⚠️ 이 우편은 **오직 운영 지급**(`/admin/grant`)에서만 나온다 —
    /// 실제 상점 결제는 우편을 거치지 않고 앱이 즉시 지급한다
    /// (`SaveController.applyPurchase`). 그래서 본문에 "상점 구입분"이라고
    /// 쓰면 거짓말이고, 반대로 **누가 줬는지를 밝혀야** 유저가 "운영자가
    /// 보냈구나"로 읽는다(2026-09-01 지시).
    String grantMailTitle(String productName) => '[운영자 지급] $productName';
    const grantMailBody = '운영자가 보낸 보상입니다. 받기를 눌러 수령하세요.';

    /// 특정 계정에 **IAP 상품을 그냥 지급**한다(보상·보상금·테스트).
    ///
    /// 결제 경로(`grantPurchase`)를 **그대로 재사용한다** — 지급 로직을 따로
    /// 쓰면 "산 사람과 받은 사람의 상태가 다른" 버그가 조용히 생긴다.
    /// 패스 연장·스타터 1회 제한·스킨 소유까지 결제와 똑같이 처리된다.
    ///
    /// `purchaseId` 는 `admin:<상품>:<사유>` 형태로 남긴다. 중복 지급 방지
    /// (멱등)에 쓰이면서, 나중에 세이브만 보고도 **결제가 아니라 지급**임을
    /// 구분할 수 있다. 같은 사유로 두 번 부르면 두 번째는 조용히 무시된다 —
    /// 연장해서 더 주려면 사유를 바꾼다(`admin:pass:2026-09-보상2`).
    /// 특정 계정에 **닉네임 변경을 요구**한다(부적절한 이름 조치).
    ///
    /// 등록 검사를 넣기 전에 만들어진 이름은 되돌릴 수 없고, 화면에서 가려도
    /// (`maskNickname` → "이용자") 그 유저 자신은 계속 쓴다. 이 요구가 서면
    /// 앱이 **닫을 수 없는 변경 창**을 띄우고, 변경은 무료다.
    ///
    /// 새 이름이 올라오면 서버가 플래그를 내린다(`mergeSave`).
    /// `clear: true` 로 요구를 취소할 수도 있다(잘못 걸었을 때).
    public.post('/admin/rename', (Request req) async {
      final (b, err) = await adminBody(req);
      if (err != null) return err;
      final userId = clean(b!['userId'], 64);
      if (userId == null) return _json({'error': 'user_required'}, status: 400);
      final clear = b['clear'] == true;
      try {
        final raw = await store.load(userId);
        if (raw == null) return _json({'error': 'no_save'}, status: 404);
        final save = SaveGame.fromJson(migrateToCurrent(raw));
        final next = save.copyWith(renameRequired: !clear);
        await store.save(userId, next.toJson());
        stderr.writeln(
          '[admin/rename] $userId nickname="${save.nickname}" required=${!clear}',
        );
        return _json({
          'ok': true,
          'nickname': save.nickname,
          'renameRequired': !clear,
        });
      } on StateStoreException catch (e) {
        stderr.writeln('[admin/rename] $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 특정 계정의 재화를 **정해진 값으로 맞춘다**(정상화).
    ///
    /// 언제 쓰나: 지난 규칙에서 쌓인 값이 현재 규칙으로는 도달 불가능할 때.
    /// 실제 사례(2026-09-01) — 8/15 이전 젤리 수도꼭지(하루 193개)로 모은
    /// 젤리 5,983, 스테이지 상한이 없던 시절 교환소로 만든 재료 450억.
    /// 둘 다 **조작이 아니라 당시 규칙대로 얻은 것**이다.
    ///
    /// ⚠️ **올리지 못한다.** 지정한 값이 지금 값보다 크면 그 항목은 건너뛴다 —
    /// 이 라우트는 정상화 도구지 지급 도구가 아니다(지급은 `/admin/grant`).
    /// 실수로 재화를 뿌려 경제가 무너지는 경로를 아예 만들지 않는다.
    ///
    /// ⚠️ **받는 값을 그대로 저장한다.** 한때 업로드 1회 상한만큼 빼서
    /// 저장했는데(앱이 되올릴 것을 예상해서) **틀렸다** — 유저가 접속 중이
    /// 아니면 다음 실행의 `syncSaveWith` 가 서버 값을 **그대로 채택**하므로,
    /// 뺀 만큼이 그냥 사라진다(2026-09-01: 젤리 1,500 을 넣었는데 500 이 됐다).
    ///
    /// 대신 유저가 **접속 중일 때**는 앱에 남은 옛 값이 올라와 상한만큼
    /// 되올라간 뒤 멈춘다 — 그때는 최종값이 `입력 + 상한`까지 커질 수 있다.
    /// 후하게 틀리는 쪽이라 받아들인다(깎는 도구가 예상보다 더 깎는 것보다
    /// 덜 깎는 게 낫다). 응답의 `mayRiseTo` 가 그 상한을 알려 준다.
    ///
    /// ⚠️ **결제한 젤리는 깎으면 안 된다.** 응답에 `purchases` 를 실어 주니
    /// 호출 전에 반드시 확인할 것(운영 패널은 화면에 띄운다).
    public.post('/admin/currency', (Request req) async {
      final (b, err) = await adminBody(req);
      if (err != null) return err;
      final userId = clean(b!['userId'], 64);
      if (userId == null) return _json({'error': 'user_required'}, status: 400);
      final reason = clean(b['reason'], 64);
      if (reason == null)
        return _json({'error': 'reason_required'}, status: 400);
      try {
        final raw = await store.load(userId);
        if (raw == null) return _json({'error': 'no_save'}, status: 404);
        var save = SaveGame.fromJson(migrateToCurrent(raw));
        final before = {
          'gold': save.gold,
          for (final k in MaterialKind.values) k.key: save.materialCount(k),
        };

        final changes = <String, dynamic>{};

        /// 원하는 최종 값. **그대로** 저장한다(위 설명).
        int? want(String key) {
          final v = b[key];
          if (v is! num) return null;
          final target = v.toInt();
          return target < 0 ? null : target;
        }

        final wantGold = want('gold');
        if (wantGold != null && wantGold < save.gold) {
          changes['gold'] = {
            'from': save.gold,
            'to': wantGold,
            'mayRiseTo': wantGold + GameActions.goldUploadCap,
          };
          save = save.copyWith(gold: wantGold);
        }
        final mats = Map<MaterialKind, int>.from(save.materials);
        for (final k in MaterialKind.values) {
          final v = want(k.key);
          if (v == null) continue;
          final have = save.materialCount(k);
          if (v >= have) continue; // 올리지 않는다
          changes[k.key] = {
            'from': have,
            'to': v,
            'mayRiseTo': v + GameActions.uploadCapFor(k),
          };
          mats[k] = v;
        }
        if (changes.isEmpty) {
          return _json({'ok': true, 'changed': false, 'before': before});
        }
        save = save.copyWith(materials: mats);
        await store.save(userId, save.toJson());
        // 무엇을 왜 깎았는지 남긴다 — 나중에 문의가 오면 이 로그가 근거다.
        stderr.writeln('[admin/currency] $userId reason=$reason $changes');
        return _json({
          'ok': true,
          'changed': true,
          'reason': reason,
          'changes': changes,
          'purchases': save.redeemedPurchases.length,
        });
      } on StateStoreException catch (e) {
        stderr.writeln('[admin/currency] $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 유저 현재 상태 조회 — 문의를 받았을 때 **먼저 보는 화면**.
    ///
    /// 닉네임으로도 찾을 수 있게 한다. 유저는 uuid 를 모르고 닉네임으로
    /// 말하는데, 매번 SQL 편집기를 열어 uuid 를 찾아 오는 건 운영 도구가
    /// 아니다. 닉네임은 중복될 수 있으므로 **여러 명이면 목록을 돌려준다**.
    ///
    /// ⚠️ 세이브 전체를 그대로 뱉지 않는다. 곤충 수천 마리가 실린 세이브는
    /// 수 MB 라 브라우저가 멈추고, 화면에서 읽을 수도 없다. 문의 대응에 실제로
    /// 쓰는 값만 추린다.
    /// 계정 조회 — 운영 패널(`/admin/user`)과 텔레그램 `/user` 가 같이 쓴다.
    /// (상태 코드, 응답 JSON). 닉네임이 여러 명이면 후보를 돌려준다(임의로 하나를 집지 않는다).
    Future<(int, Map<String, dynamic>)> lookupUser({
      String? userId,
      String? nickname,
    }) async {
      if (userId == null && nickname == null) {
        return (400, <String, dynamic>{'error': 'user_or_nickname_required'});
      }
      // 운영 패널의 "계정 id" 칸에 닉네임을 넣으면 DB 가 uuid 가 아니라고 거절해 503 이 났다
      // (2026-10-12 "헤라헤라"). uuid 꼴이 아니면 닉네임으로 찾는다.
      if (userId != null && !_uuidRe.hasMatch(userId)) {
        nickname ??= userId;
        userId = null;
      }
      try {
        if (userId == null) {
          final rows = await store.findProfilesByNickname(nickname!);
          if (rows.isEmpty)
            return (404, <String, dynamic>{'error': 'not_found'});
          if (rows.length > 1) {
            return (
              200,
              <String, dynamic>{'ambiguous': true, 'candidates': rows},
            );
          }
          userId = rows.first['id'] as String;
        }
        final raw = await store.load(userId);
        if (raw == null) return (404, <String, dynamic>{'error': 'no_save'});
        final save = SaveGame.fromJson(migrateToCurrent(raw));
        final t = actions.now().toUtc();
        final tk = actions.ticketsNow(save);
        final ev = cfg.event == null ? null : actions.eventTicketsNow(save);
        return (
          200,
          <String, dynamic>{
            'ok': true,
            'id': userId,
            'nickname': save.nickname,
            'level': save.level,
            'stage': save.stageNumber,
            'tier': save.difficultyTier,
            'gold': save.gold,
            'jelly': save.materialCount(MaterialKind.jelly),
            'chitin': save.materialCount(MaterialKind.chitin),
            'mineral': save.materialCount(MaterialKind.mineral),
            'sap': save.materialCount(MaterialKind.sap),
            'bugs': save.bugs.length,
            'storage': save.storageCapacity,
            'trophies': save.pvpTrophies,
            'tickets': tk.tickets,
            'eventTickets': ev?.tickets,
            // 결제 상태 — "샀는데 안 들어왔다" 문의의 답이 여기 있다.
            'starterBought': save.starterBought,
            'adsRemoved': save.adsRemoved,
            'passExpiresAt': save.passExpiresAt?.toIso8601String(),
            'buffPassExpiresAt': save.buffPassExpiresAt?.toIso8601String(),
            'growthPassExpiresAt': save.growthPassExpiresAt?.toIso8601String(),
            'boughtOnce': save.boughtOnce.toList(),
            'weeklyBought': save.weeklyBought,
            'passActive': save.passActive(t),
            'buffPassActive': save.buffPassActive(t),
            'purchases': save.redeemedPurchases.length,
            'lastSeen': save.lastSeen.toIso8601String(),
          },
        );
      } on StateStoreException catch (e) {
        stderr.writeln('[admin/user] $e');
        return (503, <String, dynamic>{'error': 'store_unavailable'});
      }
    }

    public.post('/admin/user', (Request req) async {
      final (b, err) = await adminBody(req);
      if (err != null) return err;
      final (status, body) = await lookupUser(
        userId: clean(b!['userId'], 64),
        nickname: clean(b['nickname'], 32),
      );
      return _json(body, status: status);
    });

    /// 운영 패널의 "지급" 탭이 상품 목록을 채울 때 부른다.
    ///
    /// 목록을 HTML 에 박아 두지 않는 이유: `iap.json` 이 바뀌면 화면이 조용히
    /// 낡는다. id 를 손으로 치게 두는 것도 안 된다 — 오타는 404 로만 보인다.
    public.get('/admin/products', (Request req) {
      if (!adminOk(req)) return _json({'error': 'unauthorized'}, status: 401);
      return _json({
        'products': [
          for (final p in cfg.iap.products)
            {
              'id': p.id,
              'type': p.type.key,
              'name': p.name?.resolve('ko') ?? p.id,
              'hidden': p.hidden,
            },
        ],
      });
    });

    /// 상품 지급 — 운영 패널(`/admin/grant`)과 텔레그램 `/grant` 가 같이 쓴다.
    Future<(int, Map<String, dynamic>)> grantProduct(
      String userId,
      String productId,
      String reason,
    ) async {
      if (cfg.iap.byId(productId) == null) {
        // 어떤 id 가 있는지 함께 알려준다 — 오타를 눈으로 못 잡는 값이다.
        return _jsonTuple({
          'error': 'unknown_product',
          'known': [for (final p in cfg.iap.products) p.id],
        }, status: 404);
      }
      // 성장 기금 · 젤리 저금통 · 출석 패스는 운영 지급으로 주지 않는다(2026-11-18 보안 점검) — 젤리가 `grant` 밖에서
      // 나와 우편으로 가지 않고, 저장본에 쓴 젤리는 앱의 다음 업로드에 덮인다(표식만 남아 그 유저는 다시 사지도 못한다).
      // 보상은 젤리 팩 지급(우편)으로 한다.
      if (const {
        IapType.fund,
        IapType.piggy,
        IapType.seasonPass,
      }.contains(cfg.iap.byId(productId)!.type)) {
        return _jsonTuple({'error': 'not_grantable'}, status: 400);
      }
      try {
        final raw = await store.load(userId);
        if (raw == null) return _jsonTuple({'error': 'no_save'}, status: 404);
        final save = migrateFemaleSizes(
          SaveGame.fromJson(migrateToCurrent(raw)),
          (id) => species[id],
        );
        final res = actions.grantPurchase(
          save,
          productId: productId,
          purchaseId: 'admin:$productId:$reason',
        );
        if (!res.isOk) {
          return _jsonTuple({'error': res.error}, status: res.status);
        }
        await store.save(userId, res.save!.toJson());

        // ⚠️ **소모품은 세이브에 써도 사라진다.** 골드·젤리·재료·부화기 슬롯은
        // 서버 소유 필드가 아니라서(유저가 스스로 버는 값이라 소유할 수 없다),
        // 앱이 다음에 올리는 세이브의 값으로 덮인다 — 2026-09-01 실기에서
        // "젤리 팩을 줬는데 안 들어왔다"가 이것이었다.
        // 그래서 소모품 부분은 **우편으로** 보낸다. 우편은 앱이 수령해
        // 로컬에 더하므로 덮이지 않는다.
        final g = cfg.iap.byId(productId)!.grant;
        final consumable =
            g.gold > 0 ||
            g.jelly > 0 ||
            g.chitin > 0 ||
            g.mineral > 0 ||
            g.sap > 0;
        var mailed = false;
        if (consumable && res.extra['alreadyGranted'] != true) {
          try {
            await store.insertRow('user_mail', {
              'user_id': userId,
              'title': grantMailTitle(
                cfg.iap.byId(productId)!.name?.resolve('ko') ?? productId,
              ),
              'body': grantMailBody,
              'gold': g.gold,
              'jelly': g.jelly,
              'chitin': g.chitin,
              'mineral': g.mineral,
              'sap': g.sap,
            });
            mailed = true;
          } on StateStoreException catch (e) {
            // 우편이 실패해도 패스·스킨 지급은 이미 됐다 — 사실대로 알린다.
            stderr.writeln('[admin/grant] 우편 실패: $e');
          }
        }
        return _jsonTuple({
          'ok': true,
          'productId': productId,
          'alreadyGranted': res.extra['alreadyGranted'] == true,
          // 소모품이 우편으로 갔는지. false 인데 consumable 이면 실패한 것.
          'mailed': mailed,
          'consumable': consumable,
          // 부화기 슬롯도 서버 소유가 아니다(젤리로도 사는 값이라 소유할 수
          // 없다 — §2.1). 세이브에 써도 덮이므로 **손으로 확인**해야 한다.
          'incubatorSlotsNeedsCheck': g.incubatorSlots > 0,
          // 요정(가루·속성석·가속기·알)·스킬 만능 조각도 기기 권위 필드라 세이브에 써도 앱의 다음
          // 업로드에 덮일 수 있다(2026-10 요정·스킬 상품). 덮였으면 /admin/mail 의 요정 칸으로 다시 보낸다.
          'deviceGoodsNeedsCheck':
              g.hasFairy || g.skillGradeShards.values.any((v) => v > 0),
          'passExpiresAt': res.save!.passExpiresAt?.toIso8601String(),
          'buffPassExpiresAt': res.save!.buffPassExpiresAt?.toIso8601String(),
          'growthPassExpiresAt': res.save!.growthPassExpiresAt
              ?.toIso8601String(),
          'starterBought': res.save!.starterBought,
          'boughtOnce': res.save!.boughtOnce.toList(),
        });
      } on StateStoreException catch (e) {
        stderr.writeln('[admin/grant] $e');
        return _jsonTuple({'error': 'store_unavailable'}, status: 503);
      }
    }

    public.post('/admin/grant', (Request req) async {
      final (b, err) = await adminBody(req);
      if (err != null) return err;
      final userId = clean(b!['userId'], 64);
      if (userId == null) return _json({'error': 'user_required'}, status: 400);
      final productId = clean(b['productId'], 64);
      if (productId == null) {
        return _json({'error': 'product_required'}, status: 400);
      }
      final (status, body) = await grantProduct(
        userId,
        productId,
        clean(b['reason'], 48) ?? 'grant',
      );
      return _json(body, status: status);
    });

    public.post('/admin/code', (Request req) async {
      final (b, err) = await adminBody(req);
      if (err != null) return err;
      final code = clean(b!['code'], 32)?.toUpperCase();
      // 코드는 손으로 입력한다 — 헷갈릴 여지가 없게 영문 대문자·숫자만 받는다.
      if (code == null || !RegExp(r'^[A-Z0-9]{4,32}$').hasMatch(code)) {
        return _json({'error': 'bad_code_format'}, status: 400);
      }
      final (reward, tooBig) = rewardFields(b);
      if (tooBig != null) return _json({'error': tooBig}, status: 400);
      final maxUses = (b['maxUses'] as num?)?.toInt();
      try {
        await store.insertRow('gift_codes', {
          'code': code,
          ...reward,
          if (maxUses != null && maxUses > 0) 'max_uses': maxUses,
          if (b['endsAt'] != null) 'ends_at': b['endsAt'],
        });
        return _json({'ok': true});
      } on StateStoreException catch (e) {
        stderr.writeln('[admin/code] $e');
        // 같은 코드가 이미 있으면 여기로 온다(기본키 충돌).
        return _json({'error': 'insert_failed'}, status: 409);
      }
    });

    /// 운영자 이름으로 전체 채팅에 글쓰기.
    ///
    /// 보내는 계정은 `ADMIN_CHAT_USER_ID`(실재하는 uuid). 앱의 채팅 목록은
    /// 파싱에 한 줄만 실패해도 **전체가 빈 목록**이 되므로, 존재하지 않는
    /// id 로 쓰면 모든 유저의 채팅창이 비어버린다 — 그래서 설정을 강제한다.
    final chatUserId =
        (adminChatUserId ?? Platform.environment['ADMIN_CHAT_USER_ID'] ?? '')
            .trim();

    public.post('/admin/chat', (Request req) async {
      final (b, err) = await adminBody(req);
      if (err != null) return err;
      // 요청이 잘못된 것과 서버 설정이 빠진 것은 구분해서 알린다.
      final body = clean(b!['body'], 100); // 테이블 제약과 같은 100자
      if (body == null) return _json({'error': 'body_required'}, status: 400);
      if (chatUserId.isEmpty) {
        return _json({'error': 'admin_chat_user_id_missing'}, status: 503);
      }
      final nickname = clean(b['nickname'], 20) ?? '운영자';
      try {
        await store.insertAdminChat(
          userId: chatUserId,
          nickname: nickname,
          body: body,
        );
        return _json({'ok': true});
      } on StateStoreException catch (e) {
        stderr.writeln('[admin/chat] $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    /// 공지 고정 켜기/끄기 — `{id, pinned}`.
    public.post('/admin/notice/pin', (Request req) async {
      final (b, err) = await adminBody(req);
      if (err != null) return err;
      final id = clean(b!['id'], 64);
      final pinned = b['pinned'];
      if (id == null || pinned is! bool) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      try {
        await store.setNoticePinned(id, pinned);
        return _json({'ok': true});
      } on StateStoreException catch (e) {
        stderr.writeln('[admin/notice/pin] $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    public.post('/admin/delete', (Request req) async {
      final (b, err) = await adminBody(req);
      if (err != null) return err;
      final id = clean(b!['id'], 64);
      final target = switch (b['kind']?.toString()) {
        'notice' => ('notices', 'id'),
        'mail' => ('user_mail', 'id'),
        'code' => ('gift_codes', 'code'),
        // 채팅 모더레이션 — 유저는 본인 글만 지울 수 있어(RLS), 부적절한 글을
        // 내리려면 서버가 대신 지워야 한다(UGC 정책 요구사항).
        'chat' => ('chat_messages', 'id'),
        _ => null,
      };
      if (target == null || id == null) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      try {
        await store.deleteRow(target.$1, target.$2, id);
        return _json({'ok': true});
      } on StateStoreException catch (e) {
        stderr.writeln('[admin/delete] $e');
        return _json({'error': 'store_unavailable'}, status: 503);
      }
    });

    // ───────────────────────── 텔레그램 운영 명령(2026-09-15) ─────────────────────────
    //
    // 전용 봇(@bugchamp_bot) 대화방에서 운영 패널 기능을 쓴다. 실행은 위 운영 패널 코드와
    // **같은 함수**(lookupUser·grantProduct·rewardFields·clean)를 쓴다 — 두 벌이면 한쪽만 고쳐진다.
    //
    // ⚠️ 재화가 나가거나 전체에 가는 명령은 **버튼으로 한 번 더 확인**한다. 확인 대기는 DB
    // (`ops_settings`)에 둔다 — Cloud Run 인스턴스가 여럿이면 버튼이 다른 인스턴스로 갈 수 있다.
    // 받는 곳은 우리 방뿐이다(SupportNotifier 가 chat id 로 거른다).

    const tgPendingTtl = Duration(minutes: 30);

    Future<void> tgSay(String text, {int? replyTo}) =>
        support.sendLong(text, replyTo: replyTo);

    String fmtNum(Object? v) {
      final n = (v as num?)?.toInt() ?? 0;
      final s = n.abs().toString();
      final b = StringBuffer();
      for (var i = 0; i < s.length; i++) {
        if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
        b.write(s[i]);
      }
      return n < 0 ? '-$b' : b.toString();
    }

    /// 닉네임 또는 uid → uid. 못 찾으면 방에 이유를 알리고 null.
    Future<String?> tgResolveUser(String who, int? replyTo) async {
      final w = who.trim();
      if (RegExp(r'^[0-9a-fA-F-]{36}$').hasMatch(w)) return w.toLowerCase();
      if (w.isEmpty) {
        await tgSay('❌ 대상(닉네임 또는 uid)이 비었습니다', replyTo: replyTo);
        return null;
      }
      final (status, body) = await lookupUser(nickname: w);
      if (body['ambiguous'] == true) {
        final c = (body['candidates'] as List).cast<Map<String, dynamic>>();
        await tgSay(
          '⚠️ "$w" 닉네임이 ${c.length}명입니다 — uid 로 다시 입력하세요\n'
          '${c.map((r) => '${r['id']} · Lv${r['level']} · 난이도${r['tier']}').join('\n')}',
          replyTo: replyTo,
        );
        return null;
      }
      if (status != 200) {
        await tgSay('❌ "$w" 계정을 찾지 못했습니다(${body['error']})', replyTo: replyTo);
        return null;
      }
      return body['id'] as String;
    }

    /// 보상 문구 → 검사된 보상 맵. 문제가 있으면 방에 알리고 null.
    Future<Map<String, int>?> tgReward(String text, int? replyTo) async {
      if (text.trim().isEmpty) return const {};
      final parsed = parseReward(text);
      if (parsed.unknown.isNotEmpty) {
        await tgSay(
          '❌ 보상을 못 읽었습니다: ${parsed.unknown.join(', ')}\n예) 젤리 100 골드 5만 키틴 1천',
          replyTo: replyTo,
        );
        return null;
      }
      final (out, tooBig) = rewardFields(parsed.reward);
      if (tooBig != null) {
        await tgSay('❌ 1건당 지급 상한을 넘었습니다($tooBig)', replyTo: replyTo);
        return null;
      }
      return out;
    }

    /// 확인 버튼을 띄우고 실행할 내용을 DB 에 맡긴다.
    Future<void> tgConfirm(String summary, Map<String, dynamic> action) async {
      final id =
          '${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}'
          '${Random.secure().nextInt(1 << 30).toRadixString(36)}';
      await store.putSetting(
        'tg_pending:$id',
        jsonEncode({...action, 'at': actions.now().toUtc().toIso8601String()}),
      );
      await support.sendButtons('$summary\n\n실행할까요? (30분 안에)', [
        ('✅ 실행', 'ok:$id'),
        ('취소', 'no:$id'),
      ]);
    }

    /// 확인된 작업 실행 → 결과 문구.
    Future<String> tgExecute(Map<String, dynamic> a) async {
      final reward = Map<String, dynamic>.from(
        (a['reward'] as Map?) ?? const {},
      );
      switch (a['kind']) {
        case 'notice':
          await store.insertRow('notices', {
            'title': a['title'],
            'body': a['body'] ?? '',
            'pinned': false,
          });
          return '✅ 공지 등록 · ${a['title']}';
        case 'mail':
          final (out, tooBig) = rewardFields(reward);
          if (tooBig != null) return '❌ 상한 초과($tooBig)';
          await store.insertRow('user_mail', {
            'user_id': a['userId'], // null = 전체
            'title': a['title'],
            'body': a['body'] ?? '',
            ...out,
          });
          return '✅ 우편 발송 · ${a['userId'] == null ? '전체 유저' : a['label']} · '
              '${a['title']} · ${rewardLabel(out)}';
        case 'code':
          final (out, tooBig) = rewardFields(reward);
          if (tooBig != null) return '❌ 상한 초과($tooBig)';
          await store.insertRow('gift_codes', {
            'code': a['code'],
            ...out,
            if (a['maxUses'] != null) 'max_uses': a['maxUses'],
          });
          return '✅ 선물코드 생성 · ${a['code']} · ${rewardLabel(out)}'
              '${a['maxUses'] != null ? ' · ${a['maxUses']}회' : ''}';
        case 'grant':
          final (status, body) = await grantProduct(
            a['userId'] as String,
            a['productId'] as String,
            'telegram',
          );
          if (status != 200) return '❌ 지급 실패(${body['error']})';
          return '✅ 지급 · ${a['label']} · ${a['productId']}'
              '${body['alreadyGranted'] == true ? ' (이미 받은 상품이라 중복 지급 안 함)' : ''}'
              '${body['mailed'] == true ? ' · 소모품은 우편으로' : ''}';
      }
      return '❌ 알 수 없는 작업';
    }

    /// 길드 도움 요청 카드(`#help:…`)는 글이 아니라 목록에서 뺀다.
    bool notHelpCard(Map<String, dynamic> r) =>
        !'${r['body']}'.startsWith('#help:');

    Future<void> tgCommand(String text, int? messageId) async {
      final (:name, :rest) = splitCommand(text);
      final args = splitPipe(rest);
      switch (name) {
        case 'start' || 'help':
          await tgSay(telegramHelp);

        case 'stats':
          final s = await store.dailyStats();
          await tgSay(
            '📊 지금 통계\n'
            '실사용(24h) ${fmtNum(s['dau'])} · 주간 ${fmtNum(s['wau'])} · 월간 ${fmtNum(s['mau'])}\n'
            '정착 ${fmtNum(s['retained'])} · 오늘 신규 ${fmtNum(s['new_today'])}\n'
            '로그인 ${fmtNum(s['linked'])} · 세이브 ${fmtNum(s['saves_total'])} · 누적 계정 ${fmtNum(s['installs'])}\n'
            '실결제 ${fmtNum(s['purchases'])}건 (테스트 ${fmtNum(s['purchases_test'])}건)',
            replyTo: messageId,
          );

        case 'user':
          if (rest.isEmpty) {
            await tgSay('사용법: /user 닉네임 또는 uid', replyTo: messageId);
            return;
          }
          final uid = await tgResolveUser(rest, messageId);
          if (uid == null) return;
          final (status, u) = await lookupUser(userId: uid);
          if (status != 200) {
            await tgSay('❌ 조회 실패(${u['error']})', replyTo: messageId);
            return;
          }
          await tgSay(
            '👤 ${u['nickname']} · uid ${u['id']}\n'
            '난이도 ${u['tier']} · 스테이지 ${u['stage']} · Lv${u['level']}\n'
            '골드 ${fmtNum(u['gold'])} · 젤리 ${fmtNum(u['jelly'])}\n'
            '곤충 ${u['bugs']}/${u['storage']} · 트로피 ${u['trophies']} · 결투 티켓 ${u['tickets']}\n'
            '결제 ${u['purchases']}건 · 스타터 ${u['starterBought'] == true ? 'O' : 'X'} · '
            '패스 ${u['passActive'] == true ? '사용 중' : '없음'} · 버프패스 ${u['buffPassActive'] == true ? '사용 중' : '없음'}\n'
            '마지막 접속 ${u['lastSeen']}',
            replyTo: messageId,
          );

        case 'chat':
          final n = int.tryParse(rest);
          if (rest.isEmpty || n != null) {
            final rows = (await store.listChat(
              limit: (n ?? 20).clamp(1, 100),
            )).where(notHelpCard).toList();
            await tgSay(formatChat(rows, ko: await translator.koreanFor(rows)));
          } else {
            final rows = (await store.listChat(limit: 300))
                .where((r) => '${r['nickname']}' == rest && notHelpCard(r))
                .take(30)
                .toList();
            await tgSay(
              formatChat(
                rows,
                title: '💬 "$rest" 최근 채팅 ${rows.length}건',
                ko: await translator.koreanFor(rows),
              ),
            );
          }

        case 'del':
          final id = rest.replaceFirst('#', '').trim();
          if (int.tryParse(id) == null) {
            await tgSay('사용법: /del 채팅번호 (목록의 #번호)', replyTo: messageId);
            return;
          }
          await store.deleteRow('chat_messages', 'id', id);
          await tgSay('🗑 채팅 #$id 삭제', replyTo: messageId);

        case 'mute':
          final m = parseMute(rest);
          if (m == null) {
            await tgSay(
              '사용법: /mute 닉네임또는uid 30 (분, 1~43200)',
              replyTo: messageId,
            );
            return;
          }
          final uid = await tgResolveUser(m.who, messageId);
          if (uid == null) return;
          await store.setChatMute(
            uid,
            until: actions.now().add(Duration(minutes: m.minutes)),
          );
          await tgSay(
            '🔇 ${m.who} · ${m.minutes}분 동안 채팅 금지\n풀기: /unmute ${m.who}',
            replyTo: messageId,
          );

        case 'unmute':
          if (rest.isEmpty) {
            await tgSay('사용법: /unmute 닉네임또는uid', replyTo: messageId);
            return;
          }
          final uid = await tgResolveUser(rest, messageId);
          if (uid == null) return;
          await store.setChatMute(uid, until: null);
          await tgSay('🔈 $rest · 채팅 금지를 풀었습니다', replyTo: messageId);

        case 'say':
          final body = clean(rest, 100);
          if (body == null) {
            await tgSay('사용법: /say 내용(100자까지)', replyTo: messageId);
            return;
          }
          if (chatUserId.isEmpty) {
            await tgSay('❌ 서버에 ADMIN_CHAT_USER_ID 가 없습니다', replyTo: messageId);
            return;
          }
          await store.insertAdminChat(
            userId: chatUserId,
            nickname: '운영자',
            body: body,
          );
          await tgSay('📢 게임 채팅에 올렸습니다', replyTo: messageId);

        case 'chatmin':
          final n = int.tryParse(rest);
          if (n == null || n < 1 || n > 500) {
            final now = await store.getSetting('chat_summary_min');
            await tgSay(
              '지금 기준: ${now ?? '5'}건\n사용법: /chatmin 10 (1~500)',
              replyTo: messageId,
            );
            return;
          }
          await store.putSetting('chat_summary_min', '$n');
          await tgSay('✅ 채팅이 $n건 쌓일 때마다 요약을 보냅니다', replyTo: messageId);

        case 'notice':
          final title = args.isEmpty ? null : clean(args[0], 100);
          if (title == null) {
            await tgSay('사용법: /notice 제목 | 본문', replyTo: messageId);
            return;
          }
          final body = args.length > 1 ? clean(args[1], 1000) ?? '' : '';
          await tgConfirm('📢 공지 등록\n제목: $title\n본문: $body', {
            'kind': 'notice',
            'title': title,
            'body': body,
          });

        case 'mail':
          if (args.length < 2) {
            await tgSay(
              '사용법: /mail 닉네임또는uid | 제목 | 본문 | 젤리 100 골드 5만',
              replyTo: messageId,
            );
            return;
          }
          final uid = await tgResolveUser(args[0], messageId);
          if (uid == null) return;
          final title = clean(args[1], 100);
          if (title == null) {
            await tgSay('❌ 제목이 비었습니다', replyTo: messageId);
            return;
          }
          final reward = await tgReward(
            args.length > 3 ? args[3] : '',
            messageId,
          );
          if (reward == null) return;
          final body = args.length > 2 ? clean(args[2], 1000) ?? '' : '';
          await tgConfirm(
            '✉️ 우편 · ${args[0]}\n제목: $title\n본문: $body\n보상: ${rewardLabel(reward)}',
            {
              'kind': 'mail',
              'userId': uid,
              'label': args[0],
              'title': title,
              'body': body,
              'reward': reward,
            },
          );

        case 'mailall':
          final title = args.isEmpty ? null : clean(args[0], 100);
          if (title == null) {
            await tgSay('사용법: /mailall 제목 | 본문 | 젤리 100', replyTo: messageId);
            return;
          }
          final reward = await tgReward(
            args.length > 2 ? args[2] : '',
            messageId,
          );
          if (reward == null) return;
          final body = args.length > 1 ? clean(args[1], 1000) ?? '' : '';
          await tgConfirm(
            '📮 전체 우편(모든 유저)\n제목: $title\n본문: $body\n보상: ${rewardLabel(reward)}',
            {
              'kind': 'mail',
              'userId': null,
              'title': title,
              'body': body,
              'reward': reward,
            },
          );

        case 'code':
          final code = args.isEmpty ? null : clean(args[0], 32)?.toUpperCase();
          if (code == null || !RegExp(r'^[A-Z0-9]{4,32}$').hasMatch(code)) {
            await tgSay(
              '사용법: /code 코드명(영문대문자·숫자 4~32자) | 젤리 50 | 사용횟수(선택)',
              replyTo: messageId,
            );
            return;
          }
          final reward = await tgReward(
            args.length > 1 ? args[1] : '',
            messageId,
          );
          if (reward == null) return;
          final maxUses = args.length > 2 ? int.tryParse(args[2]) : null;
          await tgConfirm(
            '🎁 선물코드 $code\n보상: ${rewardLabel(reward)}'
            '${maxUses != null ? '\n사용 가능 $maxUses회' : '\n사용 횟수 제한 없음'}',
            {
              'kind': 'code',
              'code': code,
              'reward': reward,
              if (maxUses != null && maxUses > 0) 'maxUses': maxUses,
            },
          );

        case 'grant':
          if (args.length < 2) {
            await tgSay('사용법: /grant 닉네임또는uid | 상품id', replyTo: messageId);
            return;
          }
          final productId = args[1];
          final product = cfg.iap.byId(productId);
          if (product == null) {
            await tgSay(
              '❌ 없는 상품입니다: $productId\n'
              '상품: ${cfg.iap.products.map((p) => p.id).join(', ')}',
              replyTo: messageId,
            );
            return;
          }
          final uid = await tgResolveUser(args[0], messageId);
          if (uid == null) return;
          await tgConfirm(
            '💝 상품 지급 · ${args[0]}\n상품: ${product.name?.resolve('ko') ?? productId} ($productId)',
            {
              'kind': 'grant',
              'userId': uid,
              'label': args[0],
              'productId': productId,
            },
          );

        default:
          await tgSay('모르는 명령입니다. /help 로 목록을 볼 수 있어요', replyTo: messageId);
      }
    }

    Future<void> tgCallback(
      String data,
      String callbackId,
      int? messageId,
    ) async {
      final sep = data.indexOf(':');
      if (sep < 0) return;
      final verb = data.substring(0, sep);
      final key = 'tg_pending:${data.substring(sep + 1)}';
      final raw = await store.getSetting(key);
      if (raw == null) {
        await support.resolveButtons(
          callbackId,
          messageId,
          '⌛ 이미 처리됐거나 만료된 요청입니다',
        );
        return;
      }
      // **먼저 지운다** — 버튼을 두 번 누르거나 텔레그램이 재전송해도 한 번만 실행되게.
      await store.deleteSetting(key);
      final action = jsonDecode(raw) as Map<String, dynamic>;
      if (verb != 'ok') {
        await support.resolveButtons(callbackId, messageId, '취소했습니다');
        return;
      }
      final at = DateTime.tryParse('${action['at']}');
      if (at == null || actions.now().toUtc().difference(at) > tgPendingTtl) {
        await support.resolveButtons(
          callbackId,
          messageId,
          '⌛ 30분이 지나 취소됐습니다. 다시 입력해 주세요',
        );
        return;
      }
      final result = await tgExecute(action);
      await support.resolveButtons(callbackId, messageId, result);
    }

    /// 텔레그램 웹훅 — ① 문의 알림에 단 **답장** → 그 유저에게 우편 ② `/명령` ③ 확인 버튼.
    ///
    /// 인증은 JWT 가 아니라 `setWebhook` 때 정한 비밀 헤더다. 비밀값이 없으면 잠긴다.
    /// 처리할 게 아닌 update 도 **200** 으로 받는다 — 실패 코드를 주면 텔레그램이 계속 재전송한다.
    /// ⚠️ 웹훅 등록 시 allowed_updates 에 `callback_query` 가 있어야 버튼이 온다.
    public.post('/telegram/webhook', (Request req) async {
      if (!support.webhookAuthorized(
        req.headers['x-telegram-bot-api-secret-token'],
      )) {
        return _json({'error': 'unauthorized'}, status: 401);
      }
      final Map<String, dynamic> update;
      try {
        update = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        return _json({'ok': true});
      }

      try {
        final cb = support.parseCallback(update);
        if (cb != null) {
          await tgCallback(cb.data, cb.callbackId, cb.messageId);
          return _json({'ok': true});
        }

        final reply = support.parseReply(update);
        if (reply != null) {
          final (:body, :truncated) = reply.mailBody();
          try {
            await store.insertRow('user_mail', {
              'user_id': reply.userId,
              'title': '[운영자 답변]',
              'body': body,
              'gold': 0,
              'jelly': 0,
              'chitin': 0,
              'mineral': 0,
              'sap': 0,
            });
          } on StateStoreException catch (e) {
            stderr.writeln('[telegram/webhook] ${reply.userId}: $e');
            await support.notify(
              '❌ 우편 발송 실패 — 운영 패널에서 다시 보내 주세요',
              replyTo: reply.messageId,
            );
            return _json({'ok': true});
          }
          await support.notify(
            truncated
                ? '✅ 우편 발송됨 (${SupportNotifier.replyMaxLength}자에서 잘림)'
                : '✅ 우편 발송됨',
            replyTo: reply.messageId,
          );
          return _json({'ok': true});
        }

        final cmd = support.parseCommand(update);
        if (cmd != null) await tgCommand(cmd.text, cmd.messageId);
      } on StateStoreException catch (e) {
        stderr.writeln('[telegram/webhook] $e');
        await support.notify('❌ DB 오류로 처리하지 못했습니다 — 잠시 뒤 다시 시도해 주세요');
      } catch (e, st) {
        stderr.writeln('[telegram/webhook] $e\n$st');
        await support.notify('❌ 처리 중 오류: $e');
      }
      return _json({'ok': true});
    });

    /// 채팅 요약(Supabase `ops-watchdog`)이 부르는 한국어 번역 — 본문 `{rows: [{id, guild_id}]}`.
    public.post('/ops/chat-ko', (Request req) async {
      if (!support.watchdogAuthorized(req.headers['x-ops-key'])) {
        return _json({'error': 'unauthorized'}, status: 401);
      }
      final List<Map> rows;
      try {
        final body = jsonDecode(await req.readAsString()) as Map;
        rows = [
          for (final r in body['rows'] as List)
            {
              'id': ((r as Map)['id'] as num).toInt(),
              'guild_id': r['guild_id'] as String?,
            },
        ];
      } catch (_) {
        return _json({'error': 'bad_request'}, status: 400);
      }
      final out = await translator.koreanFor(rows);
      return _json({
        't': {for (final e in out.entries) '${e.key}': e.value},
      });
    });

    authed.post(
      '/pvp/ticket/ad',
      (Request req) => ticketAction(req, 'ticket/ad', actions.grantAdTicket),
    );

    authed.post(
      '/pvp/ticket/refill',
      (Request req) =>
          ticketAction(req, 'ticket/refill', actions.refillPvpTickets),
    );
  }

  final cascade = Cascade()
      .add(public.call)
      .add(
        const Pipeline()
            .addMiddleware(requireAuth(verifier))
            .addHandler(authed.call),
      );

  return const Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(opsMiddleware(ops))
      .addMiddleware(limitBodySize())
      .addHandler(cascade.handler);
}

/// 위조 곤충 편성 거부(`bug_forged:*`)면 운영 요약에 남긴다.
void _noteForged(OpsMonitor ops, String uid, String? error) {
  if (error != null && error.startsWith('bug_forged')) {
    ops.recordForged(
      uid,
      error.substring('bug_forged'.length).replaceFirst(':', ''),
    );
  }
}

/// 액션 실패 응답 본문. 티켓 부족이면 **서버가 아는 잔량·충전시각을 함께** 준다.
///
/// 앱이 로컬로만 세던 잔량이 서버와 어긋났을 때(재설치·구버전 세이브),
/// 그냥 "실패"라고만 하면 사용자는 화면에 티켓이 남아 보이는데 못 싸운다.
/// 정확한 값을 함께 주면 앱이 즉시 맞춰 그린다.
Map<String, dynamic> _ticketError(
  GameActions actions,
  SaveGame save,
  String? error,
) {
  if (error != 'no_tickets') return {'error': error};
  final t = actions.ticketsNow(save);
  return {
    'error': error,
    'tickets': t.tickets,
    'ticketsAt': t.at.toIso8601String(),
  };
}

/// 정상 세이브의 몇 배까지 허용할지 — 이 위는 사고로 본다.
///
/// 채집함 100마리 세이브가 60KB 수준이라 1MB 는 20배 가까운 여유다.
/// 그런데도 넘는 요청은 읽어서 파싱할 가치가 없다. 2026-07 에 13.6MB 짜리
/// 세이브가 10초마다 올라와 인스턴스 시간·DB 를 모두 태웠다 — 그때
/// 이 가드가 있었다면 첫 요청에서 413 으로 끝났다.
const int kMaxRequestBytes = 1 * 1024 * 1024;

/// 과대 요청을 **읽기 전에** 413 으로 끊는 미들웨어.
///
/// `Content-Length` 가 있으면 그걸로 즉시 거절한다. 없으면(청크 전송)
/// 본문을 그대로 흘리되 누적 바이트가 상한을 넘는 순간 스트림을 끊는다.
Middleware limitBodySize({int maxBytes = kMaxRequestBytes}) {
  return (Handler inner) {
    return (Request req) async {
      final declared = req.contentLength;
      if (declared != null && declared > maxBytes) {
        stderr.writeln('[limit] ${req.requestedUri.path}: $declared bytes 거절');
        return _json({'error': 'payload_too_large'}, status: 413);
      }
      if (declared != null) return inner(req);

      var seen = 0;
      final guarded = req.read().map((chunk) {
        seen += chunk.length;
        if (seen > maxBytes) {
          throw StateError('요청 본문이 상한($maxBytes bytes)을 넘었습니다');
        }
        return chunk;
      });
      try {
        return await inner(req.change(body: guarded));
      } on StateError catch (e) {
        stderr.writeln('[limit] ${req.requestedUri.path}: $e');
        return _json({'error': 'payload_too_large'}, status: 413);
      }
    };
  };
}

/// 대표 뱃지를 `profiles` 에 쓴다. 비었거나 실패해도 보상은 되돌리지 않는다 —
/// 뱃지는 표시용이고 재화가 더 중요하다.
Future<void> _writeBadge(StateStore store, String userId, Object? badge) async {
  if (badge is! String || badge.isEmpty) return;
  try {
    await store.setBadge(userId, badge);
  } on StateStoreException catch (e) {
    stderr.writeln('[save] badge 저장 실패 $userId: $e');
  }
}

/// 결투를 확정한 세이브에 **이번 시즌 점수**를 찍고 `pvp_season_scores` 에 쓴다.
///
/// 순위 보상(2026-09-28)의 유일한 근거라 **서버가 결투를 확정하는 자리에서만**
/// 부른다. 기록에 실패해도 판은 무르지 않는다 — 다음 결투에서 다시 쓴다.
Future<SaveGame> _recordPvpScore(
  StateStore store,
  GameActions actions,
  String userId,
  SaveGame save,
) async {
  final p = actions.pvpScoreFor(save);
  if (p == null) return save;
  // 순위표 전투력 = **결투 방어팀 3마리**(계정 전투력이 아니다 — 결투엔 캐릭터·장비가 안 들어간다).
  // 회복 중이어도 넣는다(방어는 선다). 순위는 점수로만 정해지므로 표시용이다.
  final c = actions.config;
  final team = c is GameConfig
      ? actions.defenderDuelTeam(
          p.save,
          speciesById: c.speciesById,
          petConfig: c.pet,
          enhance: c.enhance,
        )
      : null;
  final power = (team ?? const <DuelBug>[]).fold<double>(
    0,
    (a, x) => a + _duelPower(x, actions),
  );
  try {
    await store.submitPvpSeasonScore(
      seasonId: p.seasonId,
      userId: userId,
      nickname: save.nickname,
      trophies: p.save.pvpTrophies,
      // 리그 = 등급 하나 — 순위는 같은 리그 안에서만 매긴다.
      league: actions.config.battle
          .leagueAt(pvpLeagueOf(p.save, actions.config.battle))
          .id,
      power: power,
      sp: team == null || team.isEmpty ? '' : team.first.speciesId,
    );
  } catch (e) {
    stderr.writeln('[pvp/season] $userId: $e');
  }
  return p.save;
}

/// 이벤트 점수 기록. 실패해도 판을 무르지 않는다 — 참가권은 이미 나갔고,
/// 다음 도전에서 최고 기록이면 다시 올라간다.
Future<bool> _submitEventScore(
  StateStore store,
  String userId,
  SaveGame save,
  Map<String, dynamic> extra,
  List<String> teamIds,
) async {
  try {
    await store.submitEventScore(
      roundId: '${save.eventRoundId}',
      userId: userId,
      nickname: save.nickname,
      score: (extra['score'] as num).toInt(),
      wave: (extra['cleared'] as num).toInt(),
      team: {'ids': teamIds},
    );
    return true;
  } catch (e) {
    stderr.writeln('[event/submit] $userId: $e');
    return false;
  }
}
