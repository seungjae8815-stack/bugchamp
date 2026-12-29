import 'dart:async';
import 'dart:convert';

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/widgets.dart'
    show AppLifecycleListener, AppLifecycleState, WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'chat_service.dart';
import 'combat_power.dart';
import 'game_server.dart';
import 'providers.dart';
import 'server_sync.dart';
import 'save_controller.dart';

/// 길드 한 줄(목록·내 길드 공용). 서버 `/guild/*` 응답 모양 그대로.
class GuildInfo {
  const GuildInfo({
    required this.id,
    required this.name,
    this.lang = 'ko',
    this.level = 1,
    this.maxMembers = 10,
    this.joinMode = GuildJoinMode.open,
    this.notice = '',
    this.memberCount = 0,
    this.avgPower = 0,
    this.exp = 0,
    this.expNeed = 0,
    this.skills = const {},
    this.pointsLeft = 0,
    this.tier = 'bronze',
    this.deputyCanAccept = true,
    this.emblem,
  });

  final String id;
  final String name;
  final String lang;
  final int level;
  final int maxMembers;
  final GuildJoinMode joinMode;
  final String notice;
  final int memberCount;
  final double avgPower;

  /// 이번 레벨에서 쌓은 경험치 · 다음 레벨까지(만렙이면 0).
  final int exp;
  final int expNeed;

  /// 길드 버프 스킬 레벨(스킬 id → 레벨).
  final Map<String, int> skills;
  final int pointsLeft;

  /// 길드전 티어(5단계).
  final String tier;

  /// 부길드장이 가입 신청을 수락·거절할 수 있는지(길드장 스위치, 기본 켜짐).
  final bool deputyCanAccept;

  /// 길드장이 고른 문장(1~10). null = 고른 적 없음(옛 길드 · 서버 SQL 적용 전).
  final int? emblem;

  /// 화면에 보일 문장 — 고른 값, 없으면 길드 id 해시로 정한 기본 문장(늘 같은 그림).
  int get emblemShown => guildEmblemOf(id, emblem);

  bool get full => memberCount >= maxMembers;

  factory GuildInfo.fromJson(Map<String, dynamic> j) => GuildInfo(
    id: '${j['id']}',
    name: j['name'] as String? ?? '',
    lang: j['lang'] as String? ?? 'ko',
    level: (j['level'] as num?)?.toInt() ?? 1,
    maxMembers: (j['maxMembers'] as num?)?.toInt() ?? 20,
    joinMode: GuildJoinMode.fromKey(j['joinMode'] as String?),
    notice: j['notice'] as String? ?? '',
    memberCount: (j['memberCount'] as num?)?.toInt() ?? 0,
    avgPower: (j['avgPower'] as num?)?.toDouble() ?? 0,
    exp: (j['exp'] as num?)?.toInt() ?? 0,
    expNeed: (j['expNeed'] as num?)?.toInt() ?? 0,
    skills: {
      for (final e in ((j['skills'] as Map?) ?? const {}).entries)
        '${e.key}': (e.value as num).toInt(),
    },
    pointsLeft: (j['pointsLeft'] as num?)?.toInt() ?? 0,
    tier: j['tier'] as String? ?? 'bronze',
    deputyCanAccept: j['deputyCanAccept'] as bool? ?? true,
    emblem: (j['emblem'] as num?)?.toInt(),
  );
}

/// 출석 한 번의 결과 — 이번 일차와 받은 것(큰 보상 날엔 화석·가루도).
class GuildAttendResult {
  const GuildAttendResult({
    required this.day,
    this.coins = 0,
    this.fossil = 0,
    this.fairyDust = 0,
  });
  final int day;
  final int coins;
  final int fossil;
  final int fairyDust;

  static GuildAttendResult? fromJson(Object? j) {
    if (j is! Map) return null;
    int n(String k) => (j[k] as num?)?.toInt() ?? 0;
    return GuildAttendResult(
      day: n('day'),
      coins: n('coins'),
      fossil: n('fossil'),
      fairyDust: n('fairyDust'),
    );
  }
}

/// 길드원 정보 시트 — 멤버 줄(직책·등급·기여도·전투력) + 그 사람 세이브의 **요약**(서버가 고른 것만).
/// 곤충·장비·요정은 각 모델의 JSON 그대로 와서 같은 모델로 읽는다(채집함·장비 화면과 같은 그림).
class GuildMemberDetail {
  const GuildMemberDetail({
    required this.member,
    required this.rankId,
    this.hasSummary = false,
    this.level = 1,
    this.tier = 0,
    this.stage = 1,
    this.inAbyss = false,
    this.abyssFloor = 0,
    this.pets = const [],
    this.team = const [],
    this.equipment = const [],
    this.fairy,
    this.skills = const [],
    this.skins = const [],
  });

  final GuildMemberInfo member;
  final String rankId;

  /// 서버 세이브가 있어 요약을 받았나(없으면 멤버 줄만 보인다).
  final bool hasSummary;
  final int level;
  final int tier;
  final int stage;
  final bool inAbyss;
  final int abyssFloor;
  final List<IndividualBug> pets;

  /// 결투 방어팀 — `/pvp/profile` 과 같은 모양(sp·element·power·bug).
  final List<Map<String, dynamic>> team;
  final List<EquipItem> equipment;
  final Fairy? fairy;
  final List<({String id, int level})> skills;

  /// 산 곤충 스킨 id(이름 옆 뱃지, 2026-10-08). 구서버면 빈 목록.
  final List<String> skins;

  factory GuildMemberDetail.fromJson(Map<String, dynamic> j) {
    final m = (j['member'] as Map?)?.cast<String, dynamic>() ?? const {};
    final s = (j['summary'] as Map?)?.cast<String, dynamic>();
    List<T> list<T>(String k, T? Function(Map<String, dynamic>) f) => [
      for (final x in (s?[k] as List? ?? const []))
        if (x is Map) ?_tryParse(() => f(x.cast<String, dynamic>())),
    ];
    final fairyJson = s?['fairy'];
    return GuildMemberDetail(
      member: GuildMemberInfo.fromJson(m),
      rankId: m['rank'] as String? ?? 'rookie',
      hasSummary: s != null,
      level: (s?['level'] as num?)?.toInt() ?? 1,
      tier: (s?['tier'] as num?)?.toInt() ?? 0,
      stage: (s?['stage'] as num?)?.toInt() ?? 1,
      inAbyss: s?['inAbyss'] == true,
      abyssFloor: (s?['abyssFloor'] as num?)?.toInt() ?? 0,
      pets: list('pets', IndividualBug.fromJson),
      team: list('team', (x) => x),
      equipment: list('equipment', EquipItem.tryFromJson),
      skins: [
        for (final x in (s?['skins'] as List? ?? const []))
          if (x != null) '$x',
      ],
      fairy: fairyJson is Map
          ? _tryParse(() => Fairy.fromJson(fairyJson.cast<String, dynamic>()))
          : null,
      skills: [
        for (final x in (s?['skills'] as List? ?? const []))
          if (x is Map)
            (id: '${x['id']}', level: (x['level'] as num?)?.toInt() ?? 0),
      ],
    );
  }
}

/// 모르는 모양(새 서버가 보낸 새 칸 등)은 그 항목만 건너뛴다 — 시트 전체가 깨지지 않게.
T? _tryParse<T>(T? Function() f) {
  try {
    return f();
  } catch (_) {
    return null;
  }
}

/// 상점 품목 + 이번 기간 구매 수.
class GuildShopEntry {
  const GuildShopEntry(this.item, this.bought);
  final GuildShopItem item;
  final int bought;
  bool get soldOut => bought >= item.limit;
}

class GuildMemberInfo {
  const GuildMemberInfo({
    required this.userId,
    required this.role,
    required this.nickname,
    required this.power,
    required this.lastSeen,
    this.badge = '',
    this.contribution = 0,
    this.givenRank = '',
  });

  final String userId;
  final GuildRole role;
  final String nickname;
  final double power;
  final DateTime lastSeen;
  final String badge;

  /// 이 길드에서 번 코인 누적 — 멤버 등급([guildMemberRank])의 근거.
  final int contribution;

  /// 길드장·부길드장이 부여한 등급 id(빈 값 = 없음).
  final String givenRank;

  /// 보여 줄 멤버 등급 — 자동과 부여 중 높은 쪽(서버와 같은 함수).
  String rankId(List<GuildMemberRankDef> ranks) =>
      guildMemberRank(ranks, contribution, given: givenRank).rank.id;

  factory GuildMemberInfo.fromJson(Map<String, dynamic> j) => GuildMemberInfo(
    userId: '${j['userId']}',
    role: GuildRole.fromKey(j['role'] as String?),
    nickname: j['nickname'] as String? ?? '',
    power: (j['power'] as num?)?.toDouble() ?? 0,
    lastSeen:
        DateTime.tryParse('${j['lastSeen']}')?.toUtc() ?? DateTime.utc(2000),
    badge: j['badge'] as String? ?? '',
    contribution: (j['contribution'] as num?)?.toInt() ?? 0,
    givenRank: j['givenRank'] as String? ?? '',
  );
}

class GuildRequestInfo {
  const GuildRequestInfo({
    required this.userId,
    required this.nickname,
    required this.power,
  });

  final String userId;
  final String nickname;
  final double power;

  factory GuildRequestInfo.fromJson(Map<String, dynamic> j) => GuildRequestInfo(
    userId: '${j['userId']}',
    nickname: j['nickname'] as String? ?? '',
    power: (j['power'] as num?)?.toDouble() ?? 0,
  );
}

/// 내 길드 상태. [guild] 가 null 이면 길드 없음.
class GuildView {
  const GuildView({
    this.available = true,
    this.guild,
    this.myRole = GuildRole.member,
    this.members = const [],
    this.requests = const [],
    this.cooldownUntil,
    this.requested = const [],
    this.myCoins = 0,
    this.donatedToday = false,
    this.attendCount = 0,
    this.shop = const [],
  });

  /// 서버 미연결·조회 실패 — 화면은 "잠시 후 다시" 로 보인다.
  const GuildView.unavailable() : this(available: false);

  final bool available;
  final GuildInfo? guild;
  final GuildRole myRole;
  final List<GuildMemberInfo> members;
  final List<GuildRequestInfo> requests;

  /// 스스로 나간 뒤 다른 길드에 들어갈 수 있는 시각(길드가 없을 때만).
  final DateTime? cooldownUntil;

  /// 가입 신청을 넣어 둔 길드 id(승인제).
  final List<String> requested;

  /// 내 길드 코인(서버 소유).
  final int myCoins;
  final bool donatedToday;

  /// 이 길드에서 출석한 날 수(출석 표 35칸 — 순환, 서버 소유). 길드를 옮기면 0 부터.
  final int attendCount;
  final List<GuildShopEntry> shop;

  /// 가입 신청을 수락·거절할 수 있나(길드장 · 스위치가 켜진 부길드장). 서버와 같은 함수.
  bool get canAnswerRequests =>
      myRole.canAnswerRequests(deputyCanAccept: guild?.deputyCanAccept ?? true);

  factory GuildView.fromJson(Map<String, dynamic> j) {
    final g = j['guild'];
    return GuildView(
      guild: g is Map<String, dynamic> ? GuildInfo.fromJson(g) : null,
      myRole: GuildRole.fromKey(j['myRole'] as String?),
      members: [
        for (final m in (j['members'] as List? ?? const []))
          GuildMemberInfo.fromJson(m as Map<String, dynamic>),
      ],
      requests: [
        for (final r in (j['requests'] as List? ?? const []))
          GuildRequestInfo.fromJson(r as Map<String, dynamic>),
      ],
      cooldownUntil: DateTime.tryParse('${j['cooldownUntil']}')?.toUtc(),
      requested: [
        for (final id in (j['requested'] as List? ?? const [])) '$id',
      ],
      myCoins: (j['myCoins'] as num?)?.toInt() ?? 0,
      donatedToday: j['donatedToday'] == true,
      attendCount: (j['attendCount'] as num?)?.toInt() ?? 0,
      shop: [
        for (final x in (j['shop'] as List? ?? const []))
          GuildShopEntry(
            GuildShopItem.fromJson(x as Map<String, dynamic>),
            ((x)['bought'] as num?)?.toInt() ?? 0,
          ),
      ],
    );
  }
}

/// 내 길드. **앱 시작 때 한 번**(이 provider 의 build — 하단 길드 아이콘의 가입 신청 빨간 점과
/// 길드 버프가 지켜본다. 서버가 마지막 접속을 적고, 오프라인 골드용 버프 캐시도 이때 채운다)과
/// 하단 길드 탭에 들어올 때·길드 탭에서 앱으로 돌아올 때 [refreshIfStale] 로만 조회한다.
/// 화면 밖 폴링은 하지 않는다(요금).
///
/// 액션은 실패하면 서버 오류 코드(`name_taken` 등)를 돌려주고, 성공하면 null.
class GuildController extends AsyncNotifier<GuildView> {
  GameServer get _server => ref.read(gameServerProvider);

  /// 마지막으로 서버에서 받은 시각(기기 시계 — 조회 간격만 잰다).
  DateTime? _fetchedAt;

  bool _guildSeen = false;
  String? _guildId;

  @override
  Future<GuildView> build() async {
    final server = ref.watch(gameServerProvider);
    if (!server.available) return const GuildView.unavailable();
    final r = await server.guildMe();
    if (!r.isOk) return const GuildView.unavailable();
    _fetchedAt = DateTime.now();
    return _remember(GuildView.fromJson(r.data!));
  }

  Future<void> refresh() async {
    final r = await _server.guildMe();
    if (r.isOk) {
      _fetchedAt = DateTime.now();
      state = AsyncData(_remember(GuildView.fromJson(r.data!)));
    }
  }

  /// 방금([minGap] 안에) 받았으면 건너뛴다 — 탭을 빠르게 오가거나 앱을 잠깐 내렸다 올려도
  /// 조회가 쌓이지 않게. 첫 조회(build)가 아직 진행 중이면 그 결과를 쓴다.
  Future<void> refreshIfStale({
    Duration minGap = const Duration(seconds: 15),
  }) async {
    final at = _fetchedAt;
    if (at == null && state.isLoading) return;
    if (at != null && DateTime.now().difference(at) < minGap) return;
    return refresh();
  }

  /// 길드 버프를 기기에 적어 둔다 — 다음 실행의 **오프라인 정산**(길드 조회보다 먼저 돈다)이 쓴다.
  GuildView _remember(GuildView v) {
    // 길드가 바뀌면(새로 만들기·탈퇴·추방 뒤 재가입) 이전 길드의 미션·보스·길드전·선물 화면을 버린다.
    final id = v.guild?.id;
    if (v.available) {
      if (_guildSeen && id != _guildId) {
        ref.invalidate(guildMissionProvider);
        ref.invalidate(guildBossProvider);
        ref.invalidate(guildWarProvider);
        ref.invalidate(guildGiftProvider);
      }
      _guildSeen = true;
      _guildId = id;
    }
    final defs = ref.read(gameDataProvider).value?.guildConfig.skills;
    if (v.available) GuildWarTally.inGuild = v.guild != null;
    if (v.available && defs != null) {
      GuildBuffCache.save(
        v.guild == null ? const {} : guildBonus(defs, v.guild!.skills),
      );
    }
    return v;
  }

  /// 응답이 `/guild/me` 모양이면 그대로 갈아 끼우고, 아니면(승인제 신청 등) 다시 조회한다.
  /// 실패 코드가 "화면의 길드 상태가 낡았다"는 뜻이면(그 사이 추방·해산·다른 기기에서 가입) 다시 받는다.
  Future<String?> _apply(Future<ServerResult> call) async {
    final r = await call;
    if (!r.isOk) {
      final code = r.error ?? 'network';
      if (guildStateStale(code)) unawaited(refresh());
      return code;
    }
    if (r.data!.containsKey('guild')) {
      state = AsyncData(_remember(GuildView.fromJson(r.data!)));
    } else {
      await refresh();
    }
    return null;
  }

  Future<({List<GuildInfo> guilds, List<String> requested})?> search({
    required String lang,
    String query = '',
  }) async {
    final r = await _server.guildList(lang: lang, query: query);
    if (!r.isOk) return null;
    return (
      guilds: [
        for (final g in (r.data!['guilds'] as List? ?? const []))
          GuildInfo.fromJson(g as Map<String, dynamic>),
      ],
      requested: [
        for (final id in (r.data!['requested'] as List? ?? const [])) '$id',
      ],
    );
  }

  /// 개설(젤리). 서버가 서버 세이브에서 먼저 치르고, 성공하면 **같은 금액을 로컬에서 뺀다**
  /// — 젤리는 기기 권위 필드라 서버 잔액을 받지 않는다(결투 티켓 젤리 충전과 같은 방식).
  Future<String?> create({
    required String name,
    required String lang,
    required GuildJoinMode joinMode,
    int? emblem,
  }) async {
    // 서버는 **자기 저장본**의 젤리로 판정·차감한다 — 먼저 최신 세이브를 올린다(방금 모은 젤리로
    // 잘못 거절되거나, 이미 쓴 젤리로 통과하지 않게).
    // 올리기 → 개설 → 채택을 한 줄로 돈다([withServerSaveLock]).
    final ctrl = ref.read(saveControllerProvider.notifier);
    final r = await withServerSaveLock(() async {
      if (!await flushSaveBeforeServerAction(_server, () => ctrl.latestSave)) {
        return null;
      }
      final r = await _server.guildCreate(
        name: name,
        lang: lang,
        joinMode: joinMode.key,
        emblem: emblem,
      );
      if (!r.isOk) return r;
      // 서버가 젤리를 치른 세이브를 채택한다 — 안 하면 다음 업로드가 차감을 덮어 공짜 길드가 된다.
      if (r.save case final sv?) await ctrl.adoptServerSave(sv);
      return r;
    });
    if (r == null) return 'network';
    if (!r.isOk) {
      final code = r.error ?? 'network';
      if (guildStateStale(code)) unawaited(refresh());
      return code;
    }
    _fetchedAt = DateTime.now();
    state = AsyncData(_remember(GuildView.fromJson(r.data!)));
    return null;
  }

  /// 출석 — 먼저 최신 세이브를 올리고(큰 보상 날엔 서버가 자기 저장본에 화석·가루를 넣는다), 돌아온
  /// 세이브가 있으면 채택한다(상점과 같은 순서 — [withServerSaveLock] 안에서). 성공하면 이번 일차·받은 것.
  Future<({String? error, GuildAttendResult? attend})> donate() async {
    final ctrl = ref.read(saveControllerProvider.notifier);
    final r = await withServerSaveLock(() async {
      if (!await flushSaveBeforeServerAction(_server, () => ctrl.latestSave)) {
        return null;
      }
      final r = await _server.guildDonate();
      if (r.isOk && r.save != null) await ctrl.adoptServerSave(r.save!);
      return r;
    });
    if (r == null) return (error: 'network', attend: null);
    if (!r.isOk) {
      final code = r.error ?? 'network';
      if (guildStateStale(code)) unawaited(refresh());
      return (error: code, attend: null);
    }
    _fetchedAt = DateTime.now();
    state = AsyncData(_remember(GuildView.fromJson(r.data!)));
    return (error: null, attend: GuildAttendResult.fromJson(r.data!['attend']));
  }

  /// 길드원 정보(같은 길드만 — 서버가 403). 실패하면 오류 코드.
  Future<({String? error, GuildMemberDetail? detail})> member(
    String userId,
  ) async {
    final r = await _server.guildMember(userId);
    if (!r.isOk) {
      final code = r.error ?? 'network';
      if (guildStateStale(code)) unawaited(refresh());
      return (error: code, detail: null);
    }
    return (error: null, detail: GuildMemberDetail.fromJson(r.data!));
  }

  Future<String?> skillUp(String skillId) =>
      _apply(_server.guildSkillUp(skillId));
  Future<String?> skillReset() => _apply(_server.guildSkillReset());

  /// 상점 — 먼저 최신 세이브를 올리고(서버가 자기 저장본에 품목을 넣는다) 돌아온 세이브를 채택한다.
  Future<({String? error, Map<String, dynamic> granted})> buy(
    String itemId,
  ) async {
    // 올리기 → 서버 행동 → 채택을 한 줄로 돈다([withServerSaveLock]).
    final ctrl = ref.read(saveControllerProvider.notifier);
    final r = await withServerSaveLock(() async {
      if (!await flushSaveBeforeServerAction(_server, () => ctrl.latestSave)) {
        return null;
      }
      final r = await _server.guildShopBuy(itemId);
      if (r.isOk && r.save != null) await ctrl.adoptServerSave(r.save!);
      return r;
    });
    if (r == null) {
      return (error: 'network', granted: const <String, dynamic>{});
    }
    if (!r.isOk || r.save == null) {
      if (guildStateStale(r.error ?? '')) unawaited(refresh());
      return (error: r.error ?? 'network', granted: const <String, dynamic>{});
    }
    state = AsyncData(_remember(GuildView.fromJson(r.data!)));
    return (
      error: null,
      granted: (r.data!['granted'] as Map?)?.cast<String, dynamic>() ?? {},
    );
  }

  Future<String?> join(String guildId) => _apply(_server.guildJoin(guildId));
  Future<String?> cancelRequest(String guildId) =>
      _apply(_server.guildCancelRequest(guildId));
  Future<String?> leave() => _apply(_server.guildLeave());
  Future<String?> kick(String userId) => _apply(_server.guildKick(userId));

  /// 멤버 등급 부여(빈 값 = 부여 취소).
  Future<String?> giveRank(String userId, String rank) =>
      _apply(_server.guildGiveRank(userId, rank));
  Future<String?> setRole(String userId, GuildRole role) =>
      _apply(_server.guildSetRole(userId, role.key));
  Future<String?> answer(String userId, {required bool accept}) =>
      _apply(_server.guildAnswerRequest(userId, accept: accept));
  Future<String?> settings({
    String? notice,
    GuildJoinMode? joinMode,
    bool? deputyCanAccept,
    int? emblem,
  }) => _apply(
    _server.guildSettings(
      notice: notice,
      joinMode: joinMode?.key,
      deputyCanAccept: deputyCanAccept,
      emblem: emblem,
    ),
  );
}

final guildProvider = AsyncNotifierProvider<GuildController, GuildView>(
  GuildController.new,
);

/// 이 오류 코드가 오면 화면의 길드 상태가 낡았다 — 다시 조회한다.
bool guildStateStale(String code) =>
    code == 'not_in_guild' ||
    code == 'already_in_guild' ||
    code == 'guild_not_found';

/// 로그아웃·계정 전환·계정 삭제 — 이전 계정의 길드 상태·버프 캐시·활동 집계를 잊는다.
/// (버프 캐시를 남기면 새 계정의 오프라인 골드에 이전 계정의 길드 버프가 붙는다.)
void forgetGuildSession(WidgetRef ref) {
  GuildBuffCache.save(const {});
  GuildWarTally.reset();
  ref.invalidate(guildProvider);
  ref.invalidate(guildMissionProvider);
  ref.invalidate(guildBossProvider);
  ref.invalidate(guildWarProvider);
  ref.invalidate(guildGiftProvider);
}

/// 지금 걸린 길드 버프(stat → 값). 길드가 없거나 모르면 빈 맵.
final guildBonusProvider = Provider<Map<String, double>>((ref) {
  if (!kGuildOpen) return const {};
  final v = ref.watch(guildProvider).value;
  final defs = ref.watch(gameDataProvider).value?.guildConfig.skills;
  if (v == null || !v.available || v.guild == null || defs == null) {
    return GuildBuffCache.bonus;
  }
  return guildBonus(defs, v.guild!.skills);
});

/// 길드 버프 기기 캐시 — 앱 시작 때 [load] 한다. 오프라인 골드 정산이 길드 조회보다 먼저 돌아서
/// 서버 값을 기다릴 수 없다. 기기 권위 루프라 위조해도 얻는 건 골드 상한(서버 `/save`)까지다.
class GuildBuffCache {
  static const _key = 'guild_buff_v1';
  static Map<String, double> bonus = const {};

  static Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(_key);
      if (raw == null) return;
      bonus = {
        for (final e in (jsonDecode(raw) as Map).entries)
          '${e.key}': (e.value as num).toDouble(),
      };
    } catch (_) {
      bonus = const {};
    }
  }

  static void save(Map<String, double> b) {
    bonus = b;
    SharedPreferences.getInstance()
        .then((p) => p.setString(_key, jsonEncode(b)))
        .catchError((_) => false);
  }
}

/// 길드를 열었나(2026-10-02 사장님 — 1.0.15 는 **창만 만들고 "준비 중"**, SQL·서버 점검 뒤에 연다).
/// false 면 길드 서버 호출(`/guild/me`)·길드 버프·길드전 집계 전송을 전부 하지 않는다 —
/// DB 표가 없을 때 앱 시작마다 503 이 찍히던 것도 같이 사라진다.
/// 1.0.31 부터 열림(닫힌 빌드가 필요하면 `--dart-define=GUILD_OPEN=false`).
const bool kGuildOpen = bool.fromEnvironment('GUILD_OPEN', defaultValue: true);

/// 내가 도울 수 있는 요청(남의 미션 · 아직 안 도움 · 자리 있음 · 시간 남음).
List<GuildMissionInfo> openHelpRequests(GuildMissionsView v, DateTime now) {
  final t = now.toUtc().add(v.serverOffset);
  return [
    for (final m in v.active)
      if (!m.mine &&
          !m.helped &&
          m.helpers.length < m.helperMax &&
          m.endsAt.isAfter(t))
        m,
  ];
}

/// 도움 요청이 길드 채팅에 올라오면(`#help:` — 이미 열려 있는 채팅 실시간 연결) 미션 목록을 새로 받는다.
/// 주기 조회를 하지 않는다. 요청이 몰려도 [_helpRefreshGap] 에 한 번(요금은 조회 수에 선형).
const _helpRefreshGap = Duration(seconds: 30);

final guildHelpFeedProvider = Provider<void>((ref) {
  final gid = ref.watch(guildProvider.select((a) => a.value?.guild?.id));
  if (gid == null) return;
  Timer? timer;
  DateTime? last;
  var missed = false;
  void refresh() {
    timer = null;
    final st = WidgetsBinding.instance.lifecycleState;
    if (st != null && st != AppLifecycleState.resumed) {
      missed = true;
      return;
    }
    missed = false;
    last = DateTime.now();
    ref.read(guildMissionProvider.notifier).refreshIfStale();
  }

  final sub = ref.watch(chatServiceProvider).subscribe(guildId: gid).listen((
    m,
  ) {
    if (!m.body.startsWith('#help:') || timer != null) return;
    final gap = last == null
        ? Duration.zero
        : _helpRefreshGap - DateTime.now().difference(last!);
    // 1초는 서버가 요청을 다 적을 틈.
    const min = Duration(seconds: 1);
    timer = Timer(gap > min ? gap : min, refresh);
  });
  // 앱이 뒤에 있는 동안 온 요청은 돌아왔을 때 한 번에.
  final life = AppLifecycleListener(
    onResume: () {
      if (missed) refresh();
    },
  );
  ref.onDispose(() {
    timer?.cancel();
    life.dispose();
    unawaited(sub.cancel());
  });
});

/// 홈 "길드 도움 N건"과 길드 아이콘 빨간 점이 보는 값. [reward] = 오늘 도움 보상이 남았나
/// (다 받았으면 줄만 보이고 빨간 점은 켜지 않는다).
typedef GuildHelpStatus = ({int count, bool reward, bool claimable});

final guildHelpStatusProvider = Provider<GuildHelpStatus>((ref) {
  const none = (count: 0, reward: false, claimable: false);
  if (!kGuildOpen) return none;
  final inGuild = ref.watch(
    guildProvider.select((a) => a.value?.guild != null),
  );
  if (!inGuild) return none;
  ref.watch(guildHelpFeedProvider);
  final v = ref.watch(guildMissionProvider).value;
  if (v == null || !v.available) return none;
  final now = ref.read(clockProvider).now();
  final t = now.toUtc().add(v.serverOffset);
  // 가장 먼저 끝나는 미션 시각에 한 번 새로 받는다 — 끝난 요청이 사라지고, 내 미션이면 받을 보상이 보인다.
  final ends = [
    for (final m in v.active)
      if (m.endsAt.isAfter(t)) m.endsAt,
  ]..sort();
  if (ends.isNotEmpty) {
    final timer = Timer(
      ends.first.difference(t) + const Duration(seconds: 2),
      () {
        ref.read(guildMissionProvider.notifier).refreshIfStale();
        ref.invalidateSelf();
      },
    );
    ref.onDispose(timer.cancel);
  }
  return (
    count: openHelpRequests(v, now).length,
    reward: v.helpRewardsLeft > 0,
    claimable: v.claimable > 0,
  );
});

/// 하단 길드 아이콘의 빨간 점 — 오늘 출석 전 · 받을 수 있는 가입 신청 · 받을 미션 보상 · 도움 요청(보상이 남았을 때).
final guildDotProvider = Provider<bool>((ref) {
  if (!kGuildOpen) return false;
  final v = ref.watch(guildProvider).value;
  final help = ref.watch(guildHelpStatusProvider);
  return v?.guild != null &&
      (!v!.donatedToday ||
          (v.canAnswerRequests && v.requests.isNotEmpty) ||
          help.claimable ||
          (help.reward && help.count > 0));
});

// ── 길드 미션(2단계) ─────────────────────────────────────────────────

/// 진행 중·끝난 미션 한 건(내 길드).
class GuildMissionInfo {
  const GuildMissionInfo({
    required this.id,
    required this.ownerNick,
    required this.mine,
    required this.kind,
    required this.mult,
    required this.need,
    required this.total,
    required this.endsAt,
    required this.settled,
    required this.success,
    required this.ratio,
    required this.helpers,
    required this.helped,
    required this.helperMax,
    this.ownerPower = 0,
  });

  final String id;
  final String ownerNick;
  final bool mine;
  final String kind;
  final double mult;
  final double need;
  final double total;
  final DateTime endsAt;
  final bool settled;
  final bool success;
  final double ratio;

  /// 지금 돕고 있는 길드원(닉네임·보탠 전투력).
  final List<({String nickname, double power})> helpers;
  final bool helped;
  final int helperMax;

  /// 출발자가 낸 전투력(옛 서버면 0 — 화면은 숫자를 빼고 이름만).
  final double ownerPower;

  double get progress => need <= 0 ? 1 : (total / need).clamp(0.0, 1.0);

  factory GuildMissionInfo.fromJson(Map<String, dynamic> j) => GuildMissionInfo(
    id: '${j['id']}',
    ownerNick: j['ownerNick'] as String? ?? '',
    mine: j['mine'] == true,
    kind: j['kind'] as String? ?? '',
    mult: (j['mult'] as num?)?.toDouble() ?? 1,
    need: (j['need'] as num?)?.toDouble() ?? 0,
    total: (j['total'] as num?)?.toDouble() ?? 0,
    endsAt: DateTime.tryParse('${j['endsAt']}')?.toUtc() ?? DateTime.utc(2000),
    settled: j['settled'] == true,
    success: j['success'] == true,
    ratio: (j['ratio'] as num?)?.toDouble() ?? 0,
    helpers: [
      for (final h in (j['helpers'] as List? ?? const []))
        if (h is Map)
          (
            nickname: '${h['nickname'] ?? ''}',
            power: (h['power'] as num?)?.toDouble() ?? 0,
          ),
    ],
    helped: j['helped'] == true,
    helperMax: (j['helperMax'] as num?)?.toInt() ?? 10,
    ownerPower: (j['ownerPower'] as num?)?.toDouble() ?? 0,
  );
}

/// 미션 탭 전체.
class GuildMissionsView {
  const GuildMissionsView({
    this.available = true,
    this.board = const [],
    this.startsLeft = 0,
    this.startsMax,
    this.helpRewardsLeft = 0,
    this.active = const [],
    this.recent = const [],
    this.claimable = 0,
    this.claimReward = const GuildMissionReward(),
    this.nextDayAt,
    this.serverOffset = Duration.zero,
  });

  const GuildMissionsView.unavailable() : this(available: false);

  final bool available;
  final List<GuildMissionSlot> board;
  final int startsLeft;

  /// 하루 출발 수(길드 패스면 하나 더) — 옛 서버면 null.
  final int? startsMax;
  final int helpRewardsLeft;
  final List<GuildMissionInfo> active;
  final List<GuildMissionInfo> recent;

  /// 받을 수 있는 미션 수와 그 합.
  final int claimable;
  final GuildMissionReward claimReward;
  final DateTime? nextDayAt;

  /// 서버 시각 − 기기 시각. 남은 시간은 서버 시각으로 잰다(기기 시계가 틀려도 맞게).
  final Duration serverOffset;

  bool get hasRunning => active.any((m) => m.mine);

  factory GuildMissionsView.fromJson(
    Map<String, dynamic> j,
    DateTime deviceNow,
  ) {
    final c = (j['claimable'] as Map?)?.cast<String, dynamic>() ?? const {};
    int n(String k) => (c[k] as num?)?.toInt() ?? 0;
    final serverNow = DateTime.tryParse('${j['now']}')?.toUtc();
    return GuildMissionsView(
      board: [
        for (final b in (j['board'] as List? ?? const []))
          GuildMissionSlot(
            slot: ((b as Map)['slot'] as num).toInt(),
            kind: '${b['kind']}',
            mult: (b['mult'] as num).toDouble(),
            done: b['done'] == true,
          ),
      ],
      startsLeft: (j['startsLeft'] as num?)?.toInt() ?? 0,
      startsMax: (j['startsMax'] as num?)?.toInt(),
      helpRewardsLeft: (j['helpRewardsLeft'] as num?)?.toInt() ?? 0,
      active: [
        for (final m in (j['active'] as List? ?? const []))
          GuildMissionInfo.fromJson(m as Map<String, dynamic>),
      ],
      recent: [
        for (final m in (j['recent'] as List? ?? const []))
          GuildMissionInfo.fromJson(m as Map<String, dynamic>),
      ],
      claimable: n('missions'),
      claimReward: GuildMissionReward(
        chitin: n('chitin'),
        mineral: n('mineral'),
        sap: n('sap'),
        fossil: n('fossil'),
        coins: n('coins'),
      ),
      nextDayAt: DateTime.tryParse('${j['nextDayAt']}')?.toUtc(),
      serverOffset: serverNow == null
          ? Duration.zero
          : serverNow.difference(deviceNow.toUtc()),
    );
  }
}

/// 미션 탭. 탭을 **보고 있을 때만** 화면이 [refresh] 를 주기적으로 부른다.
class GuildMissionController extends AsyncNotifier<GuildMissionsView> {
  GameServer get _server => ref.read(gameServerProvider);

  DateTime get _now => ref.read(clockProvider).now().toUtc();

  /// 마지막으로 받은 시각(조회 간격만 잰다).
  DateTime? _fetchedAt;

  @override
  Future<GuildMissionsView> build() async {
    final server = ref.watch(gameServerProvider);
    if (!server.available) return const GuildMissionsView.unavailable();
    final r = await server.guildMissions();
    if (!r.isOk) return const GuildMissionsView.unavailable();
    _fetchedAt = DateTime.now();
    return GuildMissionsView.fromJson(r.data!, _now);
  }

  Future<void> refresh() async {
    final r = await _server.guildMissions();
    if (r.isOk) {
      _fetchedAt = DateTime.now();
      state = AsyncData(GuildMissionsView.fromJson(r.data!, _now));
    } else if (guildStateStale(r.error ?? '')) {
      unawaited(ref.read(guildProvider.notifier).refresh());
    }
  }

  /// 방금 받았으면(탭을 처음 열 때 build 가 막 받아 왔으면) 건너뛴다.
  Future<void> refreshIfStale({
    Duration minGap = const Duration(seconds: 3),
  }) async {
    final at = _fetchedAt;
    if (at == null && state.isLoading) return;
    if (at != null && DateTime.now().difference(at) < minGap) return;
    return refresh();
  }

  /// 내 전투력(홈 상단 값). 모르면 0 — 서버가 1 로 본다.
  double _power() {
    final save = ref.read(saveControllerProvider).value;
    final data = ref.read(gameDataProvider).value;
    if (save == null) return 0;
    return displayCombatPower(save, data, _now) ?? 0;
  }

  Future<String?> _apply(Future<ServerResult> call) async {
    final r = await call;
    if (!r.isOk) {
      final code = r.error ?? 'network';
      if (guildStateStale(code)) {
        unawaited(ref.read(guildProvider.notifier).refresh());
      }
      return code;
    }
    _fetchedAt = DateTime.now();
    state = AsyncData(GuildMissionsView.fromJson(r.data!, _now));
    return null;
  }

  Future<String?> start(int slot) =>
      _apply(_server.guildMissionStart(slot: slot, power: _power()));

  /// 지금 내 전투력 — 서버가 요구치를 이 값 × 배율로 정한다(화면에 같은 값을 보여 준다).
  double get myPower => _power();

  Future<String?> help(String missionId) =>
      _apply(_server.guildMissionHelp(missionId, power: _power()));

  /// 보상 받기 — **먼저 최신 세이브를 올리고**(서버는 자기 저장본에 보상을 얹어 돌려준다),
  /// 돌아온 세이브를 채택한다(우편 수령과 같은 순서). 성공하면 받은 양, 실패하면 오류 코드.
  Future<({String? error, GuildMissionReward reward, int eggs})> claim() async {
    const none = GuildMissionReward();
    // 올리기 → 서버 행동 → 채택을 한 줄로 돈다([withServerSaveLock]).
    final ctrl = ref.read(saveControllerProvider.notifier);
    final r = await withServerSaveLock(() async {
      if (!await flushSaveBeforeServerAction(_server, () => ctrl.latestSave)) {
        return null;
      }
      final r = await _server.guildMissionClaim();
      if (r.isOk && r.save != null) await ctrl.adoptServerSave(r.save!);
      return r;
    });
    if (r == null) {
      return (error: 'network', reward: none, eggs: 0);
    }
    if (!r.isOk || r.save == null) {
      return (error: r.error ?? 'network', reward: none, eggs: 0);
    }
    final g = (r.data!['granted'] as Map?)?.cast<String, dynamic>() ?? const {};
    int n(String k) => (g[k] as num?)?.toInt() ?? 0;
    await refresh();
    // 머리 줄의 코인을 다시 받는다.
    unawaited(ref.read(guildProvider.notifier).refresh());
    return (
      error: null,
      reward: GuildMissionReward(
        chitin: n('chitin'),
        mineral: n('mineral'),
        sap: n('sap'),
        fossil: n('fossil'),
        coins: n('coins'),
      ),
      eggs: n('eggs'),
    );
  }
}

/// 자동 폐기하지 않는다 — 길드 채팅의 "도와주기" 카드도 이걸 쓴다. 스스로 조회하지는 않으므로
/// 살려 둬도 요금이 들지 않는다(주기 조회는 하단 길드 탭 · 미션 탭 · 앱 전면일 때만 화면이 한다).
final guildMissionProvider =
    AsyncNotifierProvider<GuildMissionController, GuildMissionsView>(
      GuildMissionController.new,
    );

// ── 길드 보스(4단계) ────────────────────────────────────────────────

class GuildBossView {
  const GuildBossView({
    this.available = true,
    this.stage = 1,
    this.hpMax = 1,
    this.hpLeft = 1,
    this.attacksLeft = 0,
    this.myDamage = 0,
    this.rank,
    this.top = const [],
    this.hasTeam = true,
    this.lastRank,
    this.lastJelly = 0,
    this.lastClaimed = true,
    this.endsAt,
  });

  const GuildBossView.unavailable() : this(available: false);

  final bool available;
  final int stage;
  final double hpMax;
  final double hpLeft;
  final int attacksLeft;
  final double myDamage;
  final int? rank;

  /// 순위표 — [emblem] 은 보일 문장(서버 값이 없으면 길드 id 해시).
  final List<({int rank, String name, int stage, double progress, int emblem})>
  top;

  /// 결투 방어팀이 있나(없으면 공격 불가).
  final bool hasTeam;
  final int? lastRank;
  final int lastJelly;
  final bool lastClaimed;
  final DateTime? endsAt;

  double get progress => hpMax <= 0 ? 0 : (1 - hpLeft / hpMax).clamp(0.0, 1.0);
  bool get canClaimLast => lastJelly > 0 && !lastClaimed;

  factory GuildBossView.fromJson(Map<String, dynamic> j) {
    final last = (j['lastWeek'] as Map?)?.cast<String, dynamic>();
    return GuildBossView(
      stage: (j['stage'] as num?)?.toInt() ?? 1,
      hpMax: (j['hpMax'] as num?)?.toDouble() ?? 1,
      hpLeft: (j['hpLeft'] as num?)?.toDouble() ?? 1,
      attacksLeft: (j['attacksLeft'] as num?)?.toInt() ?? 0,
      myDamage: (j['myDamage'] as num?)?.toDouble() ?? 0,
      rank: (j['rank'] as num?)?.toInt(),
      top: [
        for (final r in (j['top'] as List? ?? const []))
          (
            rank: ((r as Map)['rank'] as num).toInt(),
            name: '${r['name'] ?? ''}',
            stage: (r['stage'] as num?)?.toInt() ?? 1,
            progress: (r['progress'] as num?)?.toDouble() ?? 0,
            emblem: guildEmblemOf(
              '${r['guild_id'] ?? r['name'] ?? ''}',
              (r['emblem'] as num?)?.toInt(),
            ),
          ),
      ],
      hasTeam: j['hasTeam'] != false,
      lastRank: (last?['rank'] as num?)?.toInt(),
      lastJelly: (last?['jelly'] as num?)?.toInt() ?? 0,
      lastClaimed: last == null || last['claimed'] == true,
      endsAt: DateTime.tryParse('${j['endsAt']}')?.toUtc(),
    );
  }
}

/// 서버가 "길드 없음"이라고 하면(그 사이 추방·해산) 길드 상태를 다시 받는다 — 옛 화면이 남지 않게.
void _refreshIfOutOfGuild(Ref ref, ServerResult r) {
  if (!r.isOk && guildStateStale(r.error ?? '')) {
    unawaited(ref.read(guildProvider.notifier).refresh());
  }
}

/// 길드 보스 탭. 스스로 주기 조회하지 않는다(탭을 열 때·공격 뒤에만).
class GuildBossController extends AsyncNotifier<GuildBossView> {
  GameServer get _server => ref.read(gameServerProvider);

  @override
  Future<GuildBossView> build() async {
    final server = ref.watch(gameServerProvider);
    if (!server.available) return const GuildBossView.unavailable();
    final r = await server.guildBoss();
    return r.isOk
        ? GuildBossView.fromJson(r.data!)
        : const GuildBossView.unavailable();
  }

  Future<void> refresh() async {
    final r = await _server.guildBoss();
    if (r.isOk) state = AsyncData(GuildBossView.fromJson(r.data!));
    _refreshIfOutOfGuild(ref, r);
  }

  /// 공격 — 성공하면 (피해, 받은 코인, 처치 여부), 실패하면 오류 코드.
  Future<({String? error, double damage, int coins, bool killed})>
  attack() async {
    final r = await _server.guildBossAttack();
    if (!r.isOk) {
      _refreshIfOutOfGuild(ref, r);
      return (
        error: r.error ?? 'network',
        damage: 0.0,
        coins: 0,
        killed: false,
      );
    }
    state = AsyncData(GuildBossView.fromJson(r.data!));
    final h = (r.data!['hit'] as Map?)?.cast<String, dynamic>() ?? const {};
    // 공격이 길드 코인·경험치를 바꿨다 — 머리 줄을 다시 받는다.
    ref.read(guildProvider.notifier).refresh();
    return (
      error: null,
      damage: (h['damage'] as num?)?.toDouble() ?? 0,
      coins: (h['coins'] as num?)?.toInt() ?? 0,
      killed: ((h['killed'] as num?)?.toInt() ?? 0) > 0,
    );
  }

  /// 지난주 순위 젤리 — 먼저 최신 세이브를 올리고 돌아온 세이브를 채택한다.
  Future<({String? error, int jelly})> claim() async {
    // 올리기 → 서버 행동 → 채택을 한 줄로 돈다([withServerSaveLock]).
    final ctrl = ref.read(saveControllerProvider.notifier);
    final r = await withServerSaveLock(() async {
      if (!await flushSaveBeforeServerAction(_server, () => ctrl.latestSave)) {
        return null;
      }
      final r = await _server.guildBossClaim();
      if (r.isOk && r.save != null) await ctrl.adoptServerSave(r.save!);
      return r;
    });
    if (r == null) {
      return (error: 'network', jelly: 0);
    }
    if (!r.isOk || r.save == null) {
      _refreshIfOutOfGuild(ref, r);
      return (error: r.error ?? 'network', jelly: 0);
    }
    await refresh();
    return (error: null, jelly: (r.data!['jelly'] as num?)?.toInt() ?? 0);
  }
}

final guildBossProvider =
    AsyncNotifierProvider<GuildBossController, GuildBossView>(
      GuildBossController.new,
    );

// ── 길드전 활동 집계(5단계) ──────────────────────────────────────────

/// 길드전 1~6일차 **앱이 세는** 행동(짝짓기 완료·부화·등급 올리기·제련·정예·사냥터 클리어·훈련·스킬 수련·돌파).
///
/// 그날(KST 09시 경계) 누적 수를 기기에 적어 두고, 바뀌었으면 **60초 세이브 업로드 본문 옆칸**으로 보낸다
/// (`/save` 의 `guildTally` — 새 요청을 만들지 않는다, 요금). 서버가 그날 주제에 맞는 것만 세고, 저장본과
/// 견줘 인정할 수 있는 만큼만 받는다(core_run `GuildWarGuard`). 결투·보스·길드 미션은 서버가 확정 결과로 센다.
/// 젤리로 당긴 완료도 센다(2026-12-29 사장님 확정, §9).
class GuildWarTally {
  static const _key = 'guild_war_tally_v1';
  static String _day = '';
  static Map<String, int> _counts = {};
  static bool _dirty = false;

  /// 길드에 들어가 있나 — `/guild/me` 를 받을 때마다 [GuildController] 가 적는다.
  /// 모르거나(시작 직후) 길드가 없으면 업로드에 집계를 싣지 않는다(서버가 길드를 조회하지 않게).
  /// 안 실은 집계는 dirty 로 남아 다음 업로드에 간다.
  static bool inGuild = false;

  static Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(_key);
      if (raw == null) return;
      final j = jsonDecode(raw) as Map<String, dynamic>;
      _day = '${j['day']}';
      _counts = {
        for (final e in ((j['counts'] as Map?) ?? const {}).entries)
          '${e.key}': (e.value as num).toInt(),
      };
    } catch (_) {}
  }

  static void _roll(DateTime now) {
    final d = guildDayKey(now);
    if (d != _day) {
      _day = d;
      _counts = {};
    }
  }

  /// 시간이 드는 행동 — 점수 = 처음부터 즉시 끝내는 젤리 값([jelly]).
  static void addValue(String action, int jelly, DateTime now) =>
      add('$action:$jelly', now, jelly > 0 ? 1 : 0);

  /// 행동 [n] 번. [now] 는 주입 시계(UTC).
  static void add(String action, DateTime now, [int n = 1]) {
    if (n <= 0) return;
    _roll(now);
    _counts[action] = (_counts[action] ?? 0) + n;
    _dirty = true;
    final body = jsonEncode({'day': _day, 'counts': _counts});
    SharedPreferences.getInstance()
        .then((p) => p.setString(_key, body))
        .catchError((_) => false);
  }

  /// 업로드에 실을 값(바뀐 게 없으면 null — 서버가 길드를 조회하지 않게).
  static Map<String, dynamic>? payload(DateTime now) {
    _roll(now);
    if (!_dirty || _counts.isEmpty) return null;
    return {'day': _day, 'counts': Map<String, int>.from(_counts)};
  }

  /// 업로드가 성공했으면 부른다.
  static void sent() => _dirty = false;

  /// 계정 전환([forgetGuildSession])·테스트용.
  static void reset() {
    _day = '';
    _counts = {};
    _dirty = false;
    inGuild = false;
  }
}

// ── 길드전 화면(5단계) ───────────────────────────────────────────────

class GuildWarReward {
  const GuildWarReward({
    required this.won,
    required this.eligible,
    required this.coins,
    required this.jelly,
    required this.claimed,
    this.fossil = 0,
  });
  final bool won;
  final bool eligible;
  final int coins;
  final int jelly;
  final int fossil;
  final bool claimed;
  bool get claimable => eligible && !claimed;

  static GuildWarReward? fromJson(Object? j) {
    if (j is! Map) return null;
    return GuildWarReward(
      won: j['won'] == true,
      eligible: j['eligible'] == true,
      coins: (j['coins'] as num?)?.toInt() ?? 0,
      jelly: (j['jelly'] as num?)?.toInt() ?? 0,
      claimed: j['claimed'] == true,
      fossil: (j['fossil'] as num?)?.toInt() ?? 0,
    );
  }
}

class GuildWarView {
  const GuildWarView({
    this.available = true,
    this.open = false,
    this.startWeek = '',
    this.tier = 'bronze',
    this.gr = 0,
    this.day = 0,
    this.theme,
    this.myToday = 0,
    this.hasMatch = false,
    this.minMembers = 3,
    this.opponent,
    this.opponentEmblem,
    this.virtual = false,
    this.wild,
    this.myDays = 0,
    this.needDays = 0,
    this.mineMembers = const [],
    this.theirMembers = const [],
    this.mineCards = const [],
    this.theirCards = const [],
    this.lineup = const [],
    this.note,
    this.canPlan = false,
    this.flag = false,
    this.opponentFlag = false,
    this.mine = const [],
    this.theirs = const [],
    this.result,
    this.reward,
    this.lastWeek,
    this.endsAt,
  });

  const GuildWarView.unavailable() : this(available: false);

  final bool available;
  final bool open;
  final String startWeek;
  final String tier;
  final int gr;
  final int day;
  final String? theme;
  final int myToday;
  final bool hasMatch;
  final int minMembers;
  final String? opponent;

  /// 상대 길드 문장(보일 값). 옛 서버(상대 id 없음)면 null.
  final int? opponentEmblem;
  final bool virtual;

  /// 야생 길드 id(`guild.json → war.wild.guilds`) — 상대 유저 길드가 있으면 null.
  final String? wild;

  /// 이번 주 점수를 낸 날 / 보상에 필요한 날.
  final int myDays;
  final int needDays;

  /// 일차별 참여 인원 — 인원 보너스 표시.
  final List<int> mineMembers;
  final List<int> theirMembers;

  /// 1~6일차 작전 카드(없으면 null). 상대 카드는 시작된 날만 온다.
  final List<String?> mineCards;
  final List<String?> theirCards;

  /// 7일차 출전 순서(유저 id) — 비면 전투력 순.
  final List<String> lineup;

  /// 오늘의 작전 글(쓴 사람 id · 쓴 날). 없으면 null.
  final ({String body, String by, int day})? note;

  /// 길드장·부길드장이라 작전을 정할 수 있나.
  final bool canPlan;

  /// 지난주에 이겼나(승리 깃발).
  final bool flag;
  final bool opponentFlag;

  String? _cardOn(List<String?> cards, int day) =>
      day >= 1 && day <= cards.length ? cards[day - 1] : null;
  String? mineCardOn(int day) => _cardOn(mineCards, day);
  String? theirCardOn(int day) => _cardOn(theirCards, day);
  final List<int> mine;
  final List<int> theirs;
  final Map<String, dynamic>? result;
  final GuildWarReward? reward;
  final GuildWarReward? lastWeek;
  final DateTime? endsAt;

  /// 지금 받을 수 있는 보상(이번 주 → 지난주 순).
  GuildWarReward? get claimable => (reward?.claimable ?? false)
      ? reward
      : ((lastWeek?.claimable ?? false) ? lastWeek : null);

  factory GuildWarView.fromJson(Map<String, dynamic> j) {
    final m = (j['match'] as Map?)?.cast<String, dynamic>();
    List<int> ints(Object? x) => [
      for (final v in (x as List? ?? const [])) (v as num).toInt(),
    ];
    List<String?> strs(Object? x) => [
      for (final v in (x as List? ?? const [])) v as String?,
    ];
    return GuildWarView(
      open: j['open'] == true,
      startWeek: j['startWeek'] as String? ?? '',
      tier: j['tier'] as String? ?? 'bronze',
      gr: (j['gr'] as num?)?.toInt() ?? 0,
      day: (j['day'] as num?)?.toInt() ?? 0,
      theme: j['theme'] as String?,
      myToday: (j['myToday'] as num?)?.toInt() ?? 0,
      hasMatch: m != null,
      minMembers: (j['minMembers'] as num?)?.toInt() ?? 5,
      opponent: m?['opponent'] as String?,
      opponentEmblem: m?['opponentId'] == null
          ? (m?['opponentEmblem'] as num?)?.toInt()
          : guildEmblemOf(
              '${m!['opponentId']}',
              (m['opponentEmblem'] as num?)?.toInt(),
            ),
      virtual: m?['virtual'] == true,
      wild: m?['wild'] as String?,
      myDays: (j['myDays'] as num?)?.toInt() ?? 0,
      needDays: (j['needDays'] as num?)?.toInt() ?? 0,
      mineMembers: ints(m?['mineMembers']),
      theirMembers: ints(m?['theirMembers']),
      mineCards: strs(m?['mineCards']),
      theirCards: strs(m?['theirCards']),
      lineup: [for (final u in strs(m?['lineup'])) ?u],
      note: switch (m?['note']) {
        final Map<String, dynamic> n => (
          body: '${n['body']}',
          by: '${n['by']}',
          day: (n['day'] as num?)?.toInt() ?? 1,
        ),
        _ => null,
      },
      canPlan: m?['canPlan'] == true,
      flag: m?['flag'] == true,
      opponentFlag: m?['opponentFlag'] == true,
      mine: ints(m?['mine']),
      theirs: ints(m?['theirs']),
      result: (j['result'] as Map?)?.cast<String, dynamic>(),
      reward: GuildWarReward.fromJson(j['reward']),
      lastWeek: GuildWarReward.fromJson(j['lastWeek']),
      endsAt: DateTime.tryParse('${j['endsAt']}')?.toUtc(),
    );
  }
}

class GuildWarController extends AsyncNotifier<GuildWarView> {
  GameServer get _server => ref.read(gameServerProvider);

  @override
  Future<GuildWarView> build() async {
    final server = ref.watch(gameServerProvider);
    if (!server.available) return const GuildWarView.unavailable();
    final r = await server.guildWar();
    return r.isOk
        ? GuildWarView.fromJson(r.data!)
        : const GuildWarView.unavailable();
  }

  Future<void> refresh() async {
    final r = await _server.guildWar();
    if (r.isOk) state = AsyncData(GuildWarView.fromJson(r.data!));
    _refreshIfOutOfGuild(ref, r);
  }

  /// 작전 바꾸기 — 오류 코드(성공이면 null).
  Future<String?> setCard(int day, String? card) async =>
      _plan(await _server.guildWarCard(day, card));
  Future<String?> setLineup(List<String> order) async =>
      _plan(await _server.guildWarLineup(order));
  Future<String?> setNote(String text) async =>
      _plan(await _server.guildWarNote(text));

  String? _plan(ServerResult r) {
    _refreshIfOutOfGuild(ref, r);
    if (!r.isOk) return r.error ?? 'network';
    state = AsyncData(GuildWarView.fromJson(r.data!));
    return null;
  }

  /// 보상 받기 — 먼저 최신 세이브를 올리고 돌아온 세이브를 채택한다.
  Future<({String? error, int jelly, int coins, int fossil})> claim() async {
    // 올리기 → 서버 행동 → 채택을 한 줄로 돈다([withServerSaveLock]).
    final ctrl = ref.read(saveControllerProvider.notifier);
    final r = await withServerSaveLock(() async {
      if (!await flushSaveBeforeServerAction(_server, () => ctrl.latestSave)) {
        return null;
      }
      final r = await _server.guildWarClaim();
      if (r.isOk && r.save != null) await ctrl.adoptServerSave(r.save!);
      return r;
    });
    if (r == null) {
      return (error: 'network', jelly: 0, coins: 0, fossil: 0);
    }
    if (!r.isOk || r.save == null) {
      _refreshIfOutOfGuild(ref, r);
      return (error: r.error ?? 'network', jelly: 0, coins: 0, fossil: 0);
    }
    await refresh();
    ref.read(guildProvider.notifier).refresh();
    return (
      error: null,
      jelly: (r.data!['jelly'] as num?)?.toInt() ?? 0,
      coins: (r.data!['coins'] as num?)?.toInt() ?? 0,
      fossil: (r.data!['fossil'] as num?)?.toInt() ?? 0,
    );
  }
}

final guildWarProvider =
    AsyncNotifierProvider<GuildWarController, GuildWarView>(
      GuildWarController.new,
    );

// ── 길드 선물 · 길드 패스 ─────────────────────────────────────────────

/// 선물 한 개. [name] 은 산 사람이 알리기로 한 것만 온다.
typedef GuildGiftInfo = ({
  int id,
  String size,
  bool mine,
  String? name,
  bool claimed,
});

class GuildGiftView {
  const GuildGiftView({
    this.available = true,
    this.gifts = const [],
    this.ready = 0,
    this.passes = 0,
    this.passCoins = 0,
    this.passFossil = 0,
  });

  final bool available;
  final List<GuildGiftInfo> gifts;

  /// 지금 받을 수 있는 상자 수(하루 상한 안).
  final int ready;

  /// 켜진 길드 패스 장수(합산 상한까지)와 아직 안 받은 패스 몫.
  final int passes;
  final int passCoins;
  final int passFossil;

  bool get canClaim => ready > 0 || passCoins > 0 || passFossil > 0;

  factory GuildGiftView.fromJson(Map<String, dynamic> j) {
    int i(String k) => (j[k] as num?)?.toInt() ?? 0;
    return GuildGiftView(
      gifts: [
        for (final g in (j['gifts'] as List? ?? const []))
          if (g is Map)
            (
              id: (g['id'] as num).toInt(),
              size: '${g['size']}',
              mine: g['mine'] == true,
              name: g['name'] as String?,
              claimed: g['claimed'] == true,
            ),
      ],
      ready: i('ready'),
      passes: i('passes'),
      passCoins: i('passCoins'),
      passFossil: i('passFossil'),
    );
  }
}

class GuildGiftController extends AsyncNotifier<GuildGiftView> {
  GameServer get _server => ref.read(gameServerProvider);

  Future<GuildGiftView> _load(GameServer s) async {
    if (!s.available) return const GuildGiftView(available: false);
    final r = await s.guildGifts();
    return r.isOk
        ? GuildGiftView.fromJson(r.data!)
        : const GuildGiftView(available: false);
  }

  @override
  Future<GuildGiftView> build() => _load(ref.watch(gameServerProvider));

  Future<void> refresh() async => state = AsyncData(await _load(_server));

  /// 모두 받기 — 먼저 최신 세이브를 올리고 돌아온 세이브를 채택한다.
  Future<({String? error, int coins, int fossil, int rareShards})>
  claim() async {
    final ctrl = ref.read(saveControllerProvider.notifier);
    final r = await withServerSaveLock(() async {
      if (!await flushSaveBeforeServerAction(_server, () => ctrl.latestSave)) {
        return null;
      }
      final r = await _server.guildGiftClaim();
      if (r.isOk && r.save != null) await ctrl.adoptServerSave(r.save!);
      return r;
    });
    await refresh();
    if (r == null || !r.isOk || r.save == null) {
      if (r != null) _refreshIfOutOfGuild(ref, r);
      return (error: r?.error ?? 'network', coins: 0, fossil: 0, rareShards: 0);
    }
    // 머리 줄의 코인을 다시 받는다.
    ref.read(guildProvider.notifier).refresh();
    int i(String k) => (r.data![k] as num?)?.toInt() ?? 0;
    return (
      error: null,
      coins: i('coins'),
      fossil: i('fossil'),
      rareShards: i('rareShards'),
    );
  }

  /// 실패면 오류 코드.
  Future<String?> showName(int giftId, {required bool show}) async {
    final r = await _server.guildGiftName(giftId, show);
    _refreshIfOutOfGuild(ref, r);
    await refresh();
    return r.isOk ? null : (r.error ?? 'network');
  }
}

final guildGiftProvider =
    AsyncNotifierProvider<GuildGiftController, GuildGiftView>(
      GuildGiftController.new,
    );
