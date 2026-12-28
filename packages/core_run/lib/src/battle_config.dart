import 'dart:math' as math;

import 'enums.dart' show UpgradeKind;
import 'iap_config.dart' show IapGrant;
import 'world_boss_config.dart';
import 'team_aura_config.dart';
import 'training_config.dart';

import 'package:meta/meta.dart';

/// 스카우트 보드의 난이도 티어. 상대 파워 배율과 보상 배율을 함께 정의한다.
/// (하이리스크-하이리턴: 파워↑ 상대일수록 보상↑)
@immutable
class ScoutTier {
  const ScoutTier({
    required this.id,
    required this.powerMult,
    required this.rewardMult,
  });

  /// 티어 식별자(라벨/색 매핑용): easy / even / hard 등.
  final String id;

  /// 상대 팀 파워 배율(1.0 = 내 로스터 기준 대등).
  final double powerMult;

  /// 승리 보상(골드·트로피) 배율.
  final double rewardMult;

  factory ScoutTier.fromJson(Map<String, dynamic> json) => ScoutTier(
    id: json['id'] as String,
    powerMult: (json['powerMult'] as num).toDouble(),
    rewardMult: (json['rewardMult'] as num).toDouble(),
  );
}

/// 리그(트로피 등급). 이름은 앱 레이어에서 id로 현지화(scoutTier 와 동일 방식).
@immutable
class League {
  const League({
    required this.id,
    required this.minTrophy,
    this.rewardGold = 0,
    this.rewardJelly = 0,
  });

  /// bronze / silver / gold / platinum / diamond 등.
  final String id;

  /// 이 리그 진입 최소 트로피(오름차순 가정).
  final int minTrophy;

  /// 이 리그 최초 도달 시 1회 승급 보상.
  final int rewardGold;
  final int rewardJelly;

  bool get hasReward => rewardGold > 0 || rewardJelly > 0;

  factory League.fromJson(Map<String, dynamic> json) {
    final reward = json['reward'] as Map<String, dynamic>?;
    return League(
      id: json['id'] as String,
      minTrophy: (json['minTrophy'] as num).toInt(),
      rewardGold: (reward?['gold'] as num?)?.toInt() ?? 0,
      rewardJelly: (reward?['jelly'] as num?)?.toInt() ?? 0,
    );
  }
}

/// PvP(곤충 결투) 보상·스카우트·리그 설정 (JSON, §6). 순수 데이터 홀더 —
/// 승패 판정(BattleOutcome)은 core_battle 소관이라 여기서 참조하지 않는다.
@immutable
class BattleConfig {
  const BattleConfig({
    this.winGoldBase = 4000,
    this.winGoldPerTrophy = 30,
    this.trophyWin = 12,
    this.trophyDraw = 0,
    this.trophyLose = -8,
    this.scoutTiers = _defaultTiers,
    this.winKills = 0,
    this.leagues = _defaultLeagues,
    this.seasonResetWeekday = DateTime.monday,
    this.seasonResetHour = 9,
    this.seasonTzOffsetMinutes = 540,
    this.seasonResetFactor = 0.5,
    this.seasonRewardMult = 3.0,
    this.seasonRankRewards = const [],
    this.kotk = const KotkConfig(),
    this.leagueRankRewards = const {},
    this.leaguePromotePct = 0.2,
    this.leagueDemotePct = 0.2,
    this.rankRewardMinPeople = 0,
    this.rankRewardFullPeople = 0,
    this.rankRewardTopShare = 1,
    this.leaguePromoteMinPeople = 0,
    this.leagueMergeBelowPeople = 0,
    this.leagueBoardSize = 100,
    this.seasonSettleHours = 24,
    this.matchAbovePoints = const [3, 4, 5],
    this.matchBelowPoints = const [2, 1],
    this.matchWildPoints = 1,
    this.matchWildTier = 'even',
    this.matchIdleSteps = const [(1.15, 5), (1.05, 4), (1.0, 3), (0.85, 2)],
    this.training = const TrainingConfig(),
    this.duelJson = const {},
    this.locationAffinityBonus = 0.2,
    this.manualTurnSeconds = 10,
    this.duelChest = (fights: 0, fossil: 0, grant: const IapGrant()),
    this.worldBoss = const WorldBossConfig(),
    this.ticketMax = 10,
    this.ticketRegenSeconds = 1800,
    this.ticketAdGrant = 3,
    this.ticketAdDailyLimit = 30,
    this.ticketRefillJelly = 10,
    this.ticketRefillDailyLimit = 3,
    this.ticketRefillAmount = 0,
    this.scoutFreeRefreshDaily = 10,
    this.scoutRefreshJelly = 1,
    this.scoutRefreshDailyMax = 30,
  });

  /// 승리 기본 골드.
  final int winGoldBase;

  /// 트로피 1점당 추가 골드(현재 트로피 점수에 비례).
  final int winGoldPerTrophy;

  /// 승/무/패 트로피 증감.
  final int trophyWin;
  final int trophyDraw;
  final int trophyLose;

  /// 스카우트 난이도 티어(보통 3개).
  final List<ScoutTier> scoutTiers;

  /// 트로피 등급(오름차순, 최소 1개).
  final List<League> leagues;

  // ── 시즌 경계(2026-08 개편: 주간 · 요일 고정) ──
  //
  // 예전엔 "각 세이브의 시작 시각 + N일" 이었다. 그러면 **유저마다 시즌 끝이
  // 달라** 같은 시즌을 겨루는 게 아니게 된다. 이제 요일·시각으로 못 박아
  // 전 세계가 같은 순간에 리셋된다.

  /// 리셋 요일(1=월 … 7=일, `DateTime.monday` 기준).
  final int seasonResetWeekday;

  /// 리셋 시각(0~23). [seasonTzOffsetMinutes] 기준의 시.
  final int seasonResetHour;

  /// 리셋 기준 시간대의 UTC 오프셋(분). 기본 540 = KST(UTC+9).
  ///
  /// 고정 오프셋을 쓰는 이유: **모두에게 같은 순간**이어야 하고, 기기 시간대를
  /// 따르면 시간대를 바꿔 시즌을 늘리거나 보상을 두 번 받을 수 있다.
  final int seasonTzOffsetMinutes;

  /// 시즌 종료 시 트로피 유지 비율(0.5 = 절반으로 강등).
  final double seasonResetFactor;

  /// 시즌 보상 = 최고 리그 승급보상 × 이 배율.
  final double seasonRewardMult;

  /// 시즌 종료 **순위** 보상(2026-09-28 사장님 확정: 1위 100 · 2위 50 · 3위 30 ·
  /// 4~10위 10젤리). 위에서부터 먼저 맞는 구간 하나만 적용된다(`maxRank` 이하).
  ///
  /// 젤리는 여기서만 나간다 — 리그 등급 보상은 골드만이다. 등급 보상에 젤리를
  /// 두면 다이아에 오른 사람 전원이 매주 받아 넓게 퍼지지만, 순위는 10명뿐이다.
  final List<SeasonRankReward> seasonRankRewards;

  /// 왕중왕전 회차·보상(`battle.json → kotk`, 2026-11-12).
  final KotkConfig kotk;

  /// 결투(곤충 배틀 스타디움) 물리·규칙 수치 원본(`battle.json → duel`).
  ///
  /// core_run 은 core_battle 을 모르므로(형제) 모델(`DuelParams`)이 아니라 **원본 맵**으로 들고,
  /// 앱·서버가 `DuelParams.fromJson(cfg.duelJson)` 으로 만든다 — 같은 JSON 한 곳에서.
  final Map<String, dynamic> duelJson;

  /// 결투 팀 역할 오라(`duel.teamAura`, 1.0.21 D3) — 앱·서버가 같은 값을 읽는다.
  TeamAuraConfig get teamAura => TeamAuraConfig.fromJson(duelJson['teamAura']);

  /// **리그별** 시즌 순위 보상(2026-09-29 사장님 확정 — 리그마다 차등). 키 = 리그 id.
  /// 없는 리그는 [seasonRankRewards](옛 전체 순위 표)로 떨어진다.
  final Map<String, List<SeasonRankReward>> leagueRankRewards;

  /// 주간 결산에서 리그 안 **상위 몇 %가 승급**, **하위 몇 %가 강등**하나(2026-09-29 사장님 확정: 20%·20%).
  /// 등급 하나 = 리그 하나 — 같은 등급의 모든 유저가 이번 주 트로피로 경쟁한다.
  /// 예전 리그는 "트로피가 일정 수를 넘으면 그 등급"이었다 — 트로피가 매주 0 으로 리셋돼
  /// 등급이 매주 브론즈부터 다시 시작했다.
  final double leaguePromotePct;
  final double leagueDemotePct;

  /// 리그 순위 보상의 **경쟁 인원 보정**(2026-10-11 사장님 확정 — 사람이 적은 상위 리그 독식 방지).
  /// 출시 초기엔 상위 리그가 1~4명이라 먼저 올라간 사람이 매주 1위 젤리를 거저 받았다(골드 혼자 = 매주 60).
  /// 인원 = 그 주 그 리그에서 결투한 사람(결산의 `total`). [rankRewardMinPeople] 명 미만이면 순위 젤리 없음 ·
  /// 금액 × min(1, 인원 ÷ [rankRewardFullPeople]) · 보상 순위는 인원 × [rankRewardTopShare](내림)까지.
  /// 사람이 늘면 저절로 원래 표로 돌아간다. 0·0·1 = 보정 없음(옛 규칙).
  final int rankRewardMinPeople;
  final int rankRewardFullPeople;
  final double rankRewardTopShare;

  /// 승급 문턱·소수 리그 합류(2026-10-11 사장님 확정 — 혼자 빈 상위 리그로 올라가 독식하던 문제).
  /// 그 주 그 리그 결투 인원이 [leaguePromoteMinPeople] 명 미만이면 **아무도 승급하지 않는다**(10명 = 최소 2명이 함께 올라간다).
  /// [leagueMergeBelowPeople] 명 미만인 리그(맨 아래 제외)에서 뛴 사람은 결산 때 **아래 리그로 합류**한다 —
  /// 벌칙 강등이 아니라 리그 정리(남이 쉬어 혼자 남은 경우 포함). 0 = 끔(옛 규칙).
  final int leaguePromoteMinPeople;
  final int leagueMergeBelowPeople;

  /// 순위표에 보여 주는 인원(리그마다).
  final int leagueBoardSize;

  /// 시즌 끝(다음 시작) 전 **정산 기간** 시간(2026-09-29 사장님 확정: 24시간).
  /// 월 09시 시작 → 일 09시 집계 마감 → 월 09시까지 정산(결투 불가 · 보상 수령).
  final int seasonSettleHours;

  /// 상대 후보 승리 점수(2026-09-29 사장님 확정). 내 순위 **위**는 가까운 사람부터
  /// [matchAbovePoints](3·4·5), **아래**는 가까운 사람부터 [matchBelowPoints](2·1).
  /// 후보 수 = 두 목록 길이의 합(5). 지면 0점 — 트로피가 깎이지 않는다.
  /// 사람이 모자라 채운 야생 팀은 [matchWildPoints], 세기는 스카우트 티어 [matchWildTier].
  final List<int> matchAbovePoints;
  final List<int> matchBelowPoints;
  final int matchWildPoints;
  final String matchWildTier;

  /// 순위표에 사람이 모자랄 때 **이번 주 아직 안 싸운 같은 리그 사람**(방어팀 있음)으로 채운다
  /// (2026-10-01 사장님 확정 — 출시 직후·작은 리그에서 후보가 전부 야생 1점이던 문제).
  /// 순위가 없으니 점수는 **전투력 비율**(상대 방어팀 ÷ 내 방어팀)로 정한다: 비율 ≥ 첫 값이면 그 점수,
  /// 어느 것에도 못 미치면 1점. 센 상대를 고를지 판단하게 하는 순위표 규칙(위 3·4·5 · 아래 2·1)과 같은 뜻.
  final List<(double, int)> matchIdleSteps;

  /// 아직 안 싸운 상대의 승리 점수 — [ratio] = 상대 방어팀 전투력 ÷ 내 방어팀 전투력.
  int idleMatchPoints(double ratio) {
    if (!ratio.isFinite) return matchWildPoints;
    for (final (min, pts) in matchIdleSteps) {
      if (ratio >= min) return pts;
    }
    return 1;
  }

  /// 훈련소(결투 능력치) 설정.
  final TrainingConfig training;

  int get matchSize => matchAbovePoints.length + matchBelowPoints.length;

  /// [rank] 위가 받는 순위 보상 젤리([league] = 리그 id, 없으면 옛 전체 표). 순위권 밖이면 0.
  int seasonRankJelly(int rank, {String? league}) {
    if (rank < 1) return 0;
    final table = league == null
        ? seasonRankRewards
        : (leagueRankRewards[league] ?? seasonRankRewards);
    for (final r in table) {
      if (rank <= r.maxRank) return r.jelly;
    }
    return 0;
  }

  /// 리그 결산 젤리 — [seasonRankJelly] 에 경쟁 인원 보정([people] 명)을 얹는다.
  int leagueRankJelly(
    int rank, {
    required String league,
    required int people,
  }) => peopleScaledJelly(
    seasonRankJelly(rank, league: league),
    rank: rank,
    people: people,
  );

  /// 순위 젤리 [base] 의 경쟁 인원 보정 — 결투 리그·심연 주간 순위(2026-12-28) 공용.
  int peopleScaledJelly(int base, {required int rank, required int people}) {
    if (people < rankRewardMinPeople) return 0;
    if (rank > (people * rankRewardTopShare).floor()) return 0;
    if (rankRewardFullPeople <= 0 || people >= rankRewardFullPeople) {
      return base;
    }
    return (base * people / rankRewardFullPeople).round();
  }

  /// 리그 순번(0 = 첫 리그). 모르는 id 면 0.
  int leagueIndexOf(String id) {
    final i = leagues.indexWhere((l) => l.id == id);
    return i < 0 ? 0 : i;
  }

  League leagueAt(int index) => leagues[index.clamp(0, leagues.length - 1)];

  /// 리그 [total] 명 중 승급권·강등권 인원. 둘이 겹치지 않게 작은 리그에서는 줄인다
  /// (2명 리그면 1등만 승급, 4명 이하는 강등 없음 — 혼자 남은 리그에서 떨어지지 않게).
  ({int promote, int demote}) leagueZones(int total) {
    if (total <= 1) return (promote: 0, demote: 0);
    final up = total < leaguePromoteMinPeople
        ? 0
        : math.max(1, (total * leaguePromotePct).round());
    final down = total < 5 ? 0 : (total * leagueDemotePct).round();
    return (promote: up, demote: math.min(down, total - up));
  }

  /// 주간 결산 — 리그 [league](순번)에서 [total] 명 중 [rank] 위([trophies] 로)였을 때 다음 주 리그.
  /// 트로피 0 은 승급하지 않는다(한 판 지고 끝난 사람이 작은 리그에서 올라가지 않게).
  int leagueAfterSeason(
    int league, {
    required int rank,
    required int total,
    required int trophies,
  }) {
    // 인원이 모자란 리그는 아래 리그와 합친다(맨 아래는 그대로).
    if (league > 0 && total > 0 && total < leagueMergeBelowPeople) {
      return league - 1;
    }
    final z = leagueZones(total);
    if (trophies > 0 && rank >= 1 && rank <= z.promote) {
      return math.min(league + 1, leagues.length - 1);
    }
    if (z.demote > 0 && rank > total - z.demote) return math.max(league - 1, 0);
    return league;
  }

  /// 스카우트 새로고침 — 무료 횟수/일, 소진 후 젤리 비용, 젤리 포함 총량/일.
  /// 총량이 없으면 젤리로 무한 리롤해 제일 약한 상대만 골라 트로피를 캔다.
  final int scoutFreeRefreshDaily;
  final int scoutRefreshJelly;
  final int scoutRefreshDailyMax;

  /// 장소 상성: 전투 장소 오행과 같은 곤충의 데미지 강화 비율(0.2 = +20%).
  final double locationAffinityBonus;

  /// 수동 전투에서 한 수를 고를 제한시간(초). 0 이하면 무제한.
  /// 시간이 다하면 **공격**이 자동 선택된다(기력 없이도 항상 가능한 수).
  final int manualTurnSeconds;

  // ── 결투 티켓(2026-08) ──
  // 결투가 무제한이면 트로피 랭킹이 "많이 돌린 사람" 순이 된다(실측: 스테이지
  // 86 유저가 스테이지 413 유저의 3.5배 트로피). 티켓이 하루 판수를 묶어
  // 랭킹을 **전력 순위**로 되돌린다.

  /// 티켓 상한(자연 충전이 채우는 최대치). 광고·젤리 지급은 이 위로 넘칠 수 있다.
  final int ticketMax;

  /// 티켓 1개가 자연 충전되는 데 걸리는 시간(초).
  final int ticketRegenSeconds;

  /// 매일 결투 상자(2026-12-27) — 하루 [fights] 번 끝내면 화석 [fossil] + [grant]. fights 0 이면 없음.
  final ({int fights, int fossil, IapGrant grant}) duelChest;

  /// 월드 보스(2026-12-27) — 주 경계는 결투 시즌과 같다.
  final WorldBossConfig worldBoss;

  /// 보상형 광고 1회로 받는 티켓 수.
  final int ticketAdGrant;

  /// 티켓 광고의 **하루 시청 상한**(UTC 날짜 기준 — 앱과 서버가 같은 날짜를
  /// 세야 하고, 로컬 기준이면 타임존을 바꿔 상한을 리셋할 수 있다).
  ///
  /// ⚠️ 광고제거·패스 구매자에게도 **똑같이** 적용된다. 광고제거는 광고를
  /// 스킵하고 즉시 지급하므로(시간 절약), 상한까지 없애면 결제로 판수를 사는
  /// 것이 되어 트로피 랭킹이 다시 무너진다.
  final int ticketAdDailyLimit;

  /// 티켓을 [ticketMax] 로 즉시 채우는 젤리 비용.
  final int ticketRefillJelly;

  /// 젤리 충전 하루 횟수(0 = 제한 없음, 기본값은 battle.json 과 같은 3). 패스 구매자도 같다 — 결제로 판수를 사지 못하게(§2.8).
  final int ticketRefillDailyLimit;

  /// 젤리 충전 한 번에 받는 장수(2026-09-29: 5장). 0 이면 예전처럼 상한까지 채운다.
  final int ticketRefillAmount;

  /// 자연 충전 1회 간격.
  Duration get ticketRegen => Duration(seconds: ticketRegenSeconds);

  static const _defaultTiers = [
    ScoutTier(id: 'easy', powerMult: 0.82, rewardMult: 0.7),
    ScoutTier(id: 'even', powerMult: 1.0, rewardMult: 1.0),
    ScoutTier(id: 'hard', powerMult: 1.22, rewardMult: 1.6),
  ];

  static const _defaultLeagues = [
    // 브론즈도 시즌 보상이 있어야 한다 — 0 이면 브론즈에 머무는 유저는
    // 매주 아무것도 못 받는다. 실제 수치는 battle.json 이 정한다(§6).
    League(id: 'bronze', minTrophy: 0, rewardGold: 1500, rewardJelly: 2),
    League(id: 'silver', minTrophy: 100, rewardGold: 5000, rewardJelly: 5),
    League(id: 'gold', minTrophy: 300, rewardGold: 15000, rewardJelly: 10),
    League(id: 'platinum', minTrophy: 700, rewardGold: 40000, rewardJelly: 20),
    League(id: 'diamond', minTrophy: 1500, rewardGold: 100000, rewardJelly: 40),
  ];

  /// 승리 골드 = 지금 사냥터 몬스터 이만큼 분(2026-12-28, 0 = 옛 정액 [winGold] 만). core_save `duelWinGold`.
  final int winKills;

  /// 승리 골드 = (기본 + 트로피×계수) × 보상배율.
  int winGold(int trophies, double rewardMult) =>
      ((winGoldBase + trophies * winGoldPerTrophy) * rewardMult).round();

  /// 승리 트로피 = 기본 × 보상배율(최소 1).
  int trophyOnWin(double rewardMult) {
    final v = (trophyWin * rewardMult).round();
    return v < 1 ? 1 : v;
  }

  /// [trophies] 로 도달한 현재 리그(오름차순 가정, 최소 첫 리그).
  League leagueFor(int trophies) {
    var cur = leagues.first;
    for (final lg in leagues) {
      if (trophies >= lg.minTrophy) cur = lg;
    }
    return cur;
  }

  /// [cur] 바로 위 리그(최고 등급이면 null).
  League? nextLeagueAfter(League cur) {
    final i = leagues.indexOf(cur);
    return (i >= 0 && i + 1 < leagues.length) ? leagues[i + 1] : null;
  }

  /// 현재 리그→다음 리그 진행도 0~1(최고 등급이면 1.0).
  double leagueProgress(int trophies) {
    final cur = leagueFor(trophies);
    final next = nextLeagueAfter(cur);
    if (next == null) return 1.0;
    final span = next.minTrophy - cur.minTrophy;
    if (span <= 0) return 1.0;
    return ((trophies - cur.minTrophy) / span).clamp(0.0, 1.0);
  }

  /// 도달했지만 아직 승급 보상을 안 받은 리그들.
  List<League> claimableLeagues(int trophies, Set<String> claimed) => [
    for (final lg in leagues)
      if (lg.hasReward && trophies >= lg.minTrophy && !claimed.contains(lg.id))
        lg,
  ];

  /// [leagueIndex] 리그까지 올라왔는데 아직 첫 승급 보상을 안 받은 리그들(리그 소속 기준, 2026-09-29).
  List<League> claimableUpTo(int leagueIndex, Set<String> claimed) => [
    for (var i = 0; i <= leagueIndex && i < leagues.length; i++)
      if (leagues[i].hasReward && !claimed.contains(leagues[i].id)) leagues[i],
  ];

  /// 시즌 종료 보상 — [leagueIndex] 리그의 승급 보상 × 시즌 배율(리그 소속 기준, 2026-09-29).
  ({int gold, int jelly}) seasonRewardAt(int leagueIndex) {
    final lg = leagueAt(leagueIndex);
    return (
      gold: (lg.rewardGold * seasonRewardMult).round(),
      jelly: (lg.rewardJelly * seasonRewardMult).round(),
    );
  }

  /// 시즌 종료 보상 = 최고 트로피 도달 리그의 승급보상 × 시즌 배율.
  ({int gold, int jelly}) seasonReward(int peakTrophies) {
    final lg = leagueFor(peakTrophies);
    return (
      gold: (lg.rewardGold * seasonRewardMult).round(),
      jelly: (lg.rewardJelly * seasonRewardMult).round(),
    );
  }

  /// 시즌 종료 후 남는 트로피(소프트 리셋).
  int seasonResetTrophies(int trophies) =>
      (trophies * seasonResetFactor).floor();

  factory BattleConfig.fromJson(Map<String, dynamic> json) {
    final scout = json['scout'] as Map<String, dynamic>?;
    final tiers = scout?['tiers'] as List?;
    final season = json['season'] as Map<String, dynamic>?;
    final match = json['match'] as Map<String, dynamic>?;
    final tickets = json['tickets'] as Map<String, dynamic>?;
    final chest = json['duelChest'] as Map<String, dynamic>?;
    return BattleConfig(
      winGoldBase: (json['winGoldBase'] as num?)?.toInt() ?? 4000,
      winGoldPerTrophy: (json['winGoldPerTrophy'] as num?)?.toInt() ?? 30,
      winKills: (json['winKills'] as num?)?.toInt() ?? 0,
      trophyWin: (json['trophyWin'] as num?)?.toInt() ?? 12,
      trophyDraw: (json['trophyDraw'] as num?)?.toInt() ?? 0,
      trophyLose: (json['trophyLose'] as num?)?.toInt() ?? -8,
      scoutTiers: tiers == null
          ? _defaultTiers
          : [
              for (final t in tiers)
                ScoutTier.fromJson(t as Map<String, dynamic>),
            ],
      leagues: (json['leagues'] as List?) == null
          ? _defaultLeagues
          : [
              for (final lg in (json['leagues'] as List))
                League.fromJson(lg as Map<String, dynamic>),
            ],
      seasonResetWeekday:
          (season?['resetWeekday'] as num?)?.toInt() ?? DateTime.monday,
      seasonResetHour: (season?['resetHour'] as num?)?.toInt() ?? 9,
      seasonTzOffsetMinutes:
          (season?['tzOffsetMinutes'] as num?)?.toInt() ?? 540,
      seasonResetFactor: (season?['resetFactor'] as num?)?.toDouble() ?? 0.5,
      seasonRewardMult: (season?['rewardMult'] as num?)?.toDouble() ?? 3.0,
      duelJson: Map<String, dynamic>.from((json['duel'] as Map?) ?? const {}),
      seasonRankRewards: [
        for (final r in (season?['rankRewards'] as List? ?? const []))
          SeasonRankReward.fromJson(r as Map<String, dynamic>),
      ],
      leagueRankRewards: {
        for (final e
            in ((season?['leagueRankRewards'] as Map?) ?? const {}).entries)
          '${e.key}': [
            for (final r in (e.value as List))
              SeasonRankReward.fromJson(r as Map<String, dynamic>),
          ],
      },
      leaguePromotePct:
          (season?['leaguePromotePct'] as num?)?.toDouble() ?? 0.2,
      leagueDemotePct: (season?['leagueDemotePct'] as num?)?.toDouble() ?? 0.2,
      rankRewardMinPeople:
          (season?['rankRewardMinPeople'] as num?)?.toInt() ?? 0,
      rankRewardFullPeople:
          (season?['rankRewardFullPeople'] as num?)?.toInt() ?? 0,
      rankRewardTopShare:
          (season?['rankRewardTopShare'] as num?)?.toDouble() ?? 1,
      leaguePromoteMinPeople:
          (season?['leaguePromoteMinPeople'] as num?)?.toInt() ?? 0,
      leagueMergeBelowPeople:
          (season?['leagueMergeBelowPeople'] as num?)?.toInt() ?? 0,
      leagueBoardSize: (season?['leagueBoardSize'] as num?)?.toInt() ?? 100,
      seasonSettleHours: (season?['settleHours'] as num?)?.toInt() ?? 24,
      matchAbovePoints: _ints(match?['abovePoints']) ?? const [3, 4, 5],
      matchBelowPoints: _ints(match?['belowPoints']) ?? const [2, 1],
      matchWildPoints: (match?['wildPoints'] as num?)?.toInt() ?? 1,
      matchWildTier: match?['wildTier'] as String? ?? 'even',
      matchIdleSteps: match?['idleSteps'] is List
          ? [
              for (final x in match!['idleSteps'] as List)
                (((x as List)[0] as num).toDouble(), (x[1] as num).toInt()),
            ]
          : const [(1.15, 5), (1.05, 4), (1.0, 3), (0.85, 2)],
      training: TrainingConfig.fromJson(
        json['training'] as Map<String, dynamic>?,
      ),
      locationAffinityBonus:
          (json['locationAffinityBonus'] as num?)?.toDouble() ?? 0.2,
      manualTurnSeconds: (json['manualTurnSeconds'] as num?)?.toInt() ?? 10,
      worldBoss: WorldBossConfig.fromJson(
        json['worldBoss'] as Map<String, dynamic>?,
      ),
      duelChest: (
        fights: (chest?['fights'] as num?)?.toInt() ?? 0,
        fossil: (chest?['fossil'] as num?)?.toInt() ?? 0,
        grant: IapGrant.fromJson(
          chest?['grant'] as Map<String, dynamic>? ?? const {},
        ),
      ),
      ticketMax: (tickets?['max'] as num?)?.toInt() ?? 10,
      ticketRegenSeconds: (tickets?['regenSeconds'] as num?)?.toInt() ?? 1800,
      ticketAdGrant: (tickets?['adGrant'] as num?)?.toInt() ?? 3,
      ticketAdDailyLimit: (tickets?['adDailyLimit'] as num?)?.toInt() ?? 30,
      ticketRefillJelly: (tickets?['refillJelly'] as num?)?.toInt() ?? 10,
      ticketRefillDailyLimit:
          (tickets?['refillDailyLimit'] as num?)?.toInt() ?? 3,
      ticketRefillAmount: (tickets?['refillAmount'] as num?)?.toInt() ?? 0,
      scoutFreeRefreshDaily:
          ((json['scout'] as Map<String, dynamic>?)?['freeRefreshDaily']
                  as num?)
              ?.toInt() ??
          10,
      scoutRefreshJelly:
          ((json['scout'] as Map<String, dynamic>?)?['refreshJelly'] as num?)
              ?.toInt() ??
          1,
      scoutRefreshDailyMax:
          ((json['scout'] as Map<String, dynamic>?)?['refreshDailyMax'] as num?)
              ?.toInt() ??
          30,
      kotk: json['kotk'] is Map
          ? KotkConfig.fromJson(Map<String, dynamic>.from(json['kotk'] as Map))
          : const KotkConfig(),
    );
  }
}

/// 왕중왕전 회차·성적 보상(2026-11-12 사장님 확정, `battle.json → kotk`).
///
/// 회차 = 결투 시즌 주(주 id = 시즌 시작 날짜). [firstWeek] 주가 제1회 — 그 전 주는 **준비 중**(참가를 받지 않는다).
/// 비어 있으면 회차 구분 없이 늘 열린다(옛 동작).
@immutable
class KotkConfig {
  const KotkConfig({
    this.firstWeek = '',
    this.rewards = const [],
    this.minEntrants = 0,
    this.specimenBonus = const {},
    this.specimenCap = 0,
  });

  /// 표본 하나마다 사냥 능력치에 곱하는 몫([specimenCap] 개까지, 2026-12-28) — 져도 쌓이는 것.
  final Map<UpgradeKind, double> specimenBonus;
  final int specimenCap;

  /// 표본 [count] 개의 사냥 보너스.
  Map<UpgradeKind, double> specimenBonusOf(int count) {
    final n = math.min(count, specimenCap);
    if (n <= 0) return const {};
    return {for (final e in specimenBonus.entries) e.key: e.value * n};
  }

  /// 그 주 참가자가 이 수 미만이면 젤리·뱃지·왕관 없이 재료만(2026-11-12 사장님 확정 — 혼자 참가하면 경기 없이 우승).
  final int minEntrants;

  /// 제1회 주 id(`2026-11-16` — 그 주 일요일 09시에 결과).
  final String firstWeek;

  /// 성적 보상 — 위에서부터 [KotkReward.maxPlace] 이하인 첫 구간 하나.
  final List<KotkReward> rewards;

  /// [week] 의 회차(1부터). 준비 중이면 null. [firstWeek] 가 없으면 늘 1.
  int? roundOf(String week) {
    if (firstWeek.isEmpty) return 1;
    if (week.compareTo(firstWeek) < 0) return null;
    final a = DateTime.tryParse(firstWeek), b = DateTime.tryParse(week);
    if (a == null || b == null) return null;
    return b.difference(a).inDays ~/ 7 + 1;
  }

  /// [placement](1 우승 · 2 준우승 · 4 · 8 · 16 · 32)의 보상. 없으면 null.
  KotkReward? rewardFor(int placement) {
    for (final r in rewards) {
      if (placement <= r.maxPlace) return r;
    }
    return null;
  }

  factory KotkConfig.fromJson(Map<String, dynamic> json) => KotkConfig(
    firstWeek: json['firstWeek'] as String? ?? '',
    minEntrants: (json['minEntrants'] as num?)?.toInt() ?? 0,
    specimenBonus: {
      for (final e in ((json['specimenBonus'] as Map?) ?? const {}).entries)
        if (UpgradeKind.fromKeyOrNull('${e.key}') case final k?)
          k: (e.value as num).toDouble(),
    },
    specimenCap: (json['specimenCap'] as num?)?.toInt() ?? 0,
    rewards: [
      for (final r in (json['rewards'] as List? ?? const []))
        if (r is Map) KotkReward.fromJson(Map<String, dynamic>.from(r)),
    ]..sort((a, b) => a.maxPlace.compareTo(b.maxPlace)),
  );
}

/// 왕중왕전 성적 보상 한 구간.
@immutable
class KotkReward {
  const KotkReward({
    required this.maxPlace,
    this.jelly = 0,
    this.potions = 0,
    this.fossil = 0,
    this.elementStones = 0,
    this.temperamentStones = 0,
  });

  final int maxPlace;
  final int jelly;
  final int potions;
  final int fossil;
  final int elementStones;
  final int temperamentStones;

  factory KotkReward.fromJson(Map<String, dynamic> j) => KotkReward(
    maxPlace: (j['maxPlace'] as num?)?.toInt() ?? 0,
    jelly: (j['jelly'] as num?)?.toInt() ?? 0,
    potions: (j['potions'] as num?)?.toInt() ?? 0,
    fossil: (j['fossil'] as num?)?.toInt() ?? 0,
    elementStones: (j['elementStones'] as num?)?.toInt() ?? 0,
    temperamentStones: (j['temperamentStones'] as num?)?.toInt() ?? 0,
  );
}

/// [now] 가 속한 시즌의 **시작 시각**(가장 최근 리셋 시점, UTC).
///
/// 요일·시각 앵커로 계산하므로 **모든 유저가 같은 경계**를 공유한다.
/// 기기 시간대와 무관하다(고정 오프셋 기준) — 시간대를 바꿔 시즌을 늘리거나
/// 보상을 두 번 받는 우회를 막는다.
DateTime seasonStartAt(DateTime now, BattleConfig cfg) {
  final off = Duration(minutes: cfg.seasonTzOffsetMinutes);
  // 기준 시간대의 벽시계(UTC 플래그를 단 채 오프셋만 더한 값).
  final local = now.toUtc().add(off);
  var back = (local.weekday - cfg.seasonResetWeekday) % 7;
  if (back < 0) back += 7;
  var start = DateTime.utc(
    local.year,
    local.month,
    local.day,
    cfg.seasonResetHour,
  ).subtract(Duration(days: back));
  // 오늘이 리셋 요일이어도 아직 리셋 시각 전이면 지난주가 이번 시즌이다.
  if (local.isBefore(start)) start = start.subtract(const Duration(days: 7));
  return start.subtract(off);
}

/// 시즌 식별자 — 시즌 시작의 **기준 시간대 날짜**(`2026-09-28`).
///
/// 순위 테이블(`pvp_season_scores`)의 키이자, 세이브에 "어느 시즌 점수를
/// 냈나 / 어느 시즌 보상을 받았나"를 적는 값이다. 사람이 읽을 수 있어야 운영에서
/// "지난주 1위가 누구였나"를 바로 조회한다.
String seasonIdOf(DateTime seasonStart, BattleConfig cfg) {
  final local = seasonStart.toUtc().add(
    Duration(minutes: cfg.seasonTzOffsetMinutes),
  );
  String two(int v) => v.toString().padLeft(2, '0');
  return '${local.year}-${two(local.month)}-${two(local.day)}';
}

/// 시즌 순위 보상 한 구간 — [maxRank] 위 이하가 [jelly] 를 받는다.
@immutable
class SeasonRankReward {
  const SeasonRankReward({required this.maxRank, this.jelly = 0});

  final int maxRank;
  final int jelly;

  factory SeasonRankReward.fromJson(Map<String, dynamic> json) =>
      SeasonRankReward(
        maxRank: (json['maxRank'] as num?)?.toInt() ?? 0,
        jelly: (json['jelly'] as num?)?.toInt() ?? 0,
      );
}

/// [now] 가 속한 시즌의 **종료(=다음 리셋) 시각**, UTC.
DateTime seasonEndAt(DateTime now, BattleConfig cfg) =>
    seasonStartAt(now, cfg).add(const Duration(days: 7));

/// [now] 가 속한 시즌의 **집계 마감** 시각 — 끝나기 [BattleConfig.seasonSettleHours] 전(일 09시).
DateTime seasonCloseAt(DateTime now, BattleConfig cfg) =>
    seasonEndAt(now, cfg).subtract(Duration(hours: cfg.seasonSettleHours));

/// 지금이 **정산 기간**(집계 마감 ~ 새 시즌)인가. 이 동안은 결투·점수 기록을 받지 않는다.
bool seasonClosed(DateTime now, BattleConfig cfg) =>
    !now.toUtc().isBefore(seasonCloseAt(now, cfg));

/// 지금 **결산할 수 있는** 가장 최근 시즌 id — 정산 기간이면 이번 시즌, 아니면 지난 시즌.
///
/// 결산(순위 보상·승강)은 집계가 닫힌 시즌에만 한다. 정산 기간에 받은 사람은 월 09시에
/// 다시 받지 않는다(같은 id — `pvpRankRewardSeason` 이 막는다).
String settleSeasonIdAt(DateTime now, BattleConfig cfg) {
  final start = seasonStartAt(now, cfg);
  return seasonIdOf(
    seasonClosed(now, cfg) ? start : start.subtract(const Duration(days: 7)),
    cfg,
  );
}

/// 결투 상대 후보 하나 — 순위표의 사람([userId]) 또는 야생([userId] == null).
typedef MatchSlot = ({String? userId, int? rank, int points});

/// 리그 순위표에서 상대 후보를 고른다(2026-09-29 사장님 확정).
///
/// [ranked] 는 리그 순위 1위부터(나 포함 가능), [myRank] 는 내 순위(없으면 null = 아직 점수 없음 —
/// 맨 아래 바로 밑으로 친다). 내 위 [BattleConfig.matchAbovePoints] 명·아래
/// [BattleConfig.matchBelowPoints] 명을 가까운 순서로 고르고, 한쪽이 모자라면 **다른 쪽에서 더** 가져온다
/// (1위면 아래만 5명). 더 가져온 사람의 점수는 그쪽 목록의 마지막 값을 이어 쓴다. 그래도 모자라면 야생.
/// 결과는 **순위 높은 사람부터**(야생은 맨 끝).
List<MatchSlot> pickMatchSlots({
  required List<({String userId, int rank})> ranked,
  required int? myRank,
  required String myUserId,
  required BattleConfig cfg,
}) {
  final others = [
    for (final r in ranked)
      if (r.userId != myUserId) r,
  ]..sort((a, b) => a.rank.compareTo(b.rank));
  final me = myRank ?? (1 << 30);
  final above = [
    for (final r in others.reversed)
      if (r.rank < me) r,
  ]; // 가까운 순
  final below = [
    for (final r in others)
      if (r.rank > me) r,
  ]; // 가까운 순
  final up = cfg.matchAbovePoints, down = cfg.matchBelowPoints;
  var nUp = math.min(up.length, above.length);
  var nDown = math.min(down.length, below.length);
  // 한쪽이 모자라면 다른 쪽에서 채운다.
  final want = cfg.matchSize;
  nUp = math.min(above.length, nUp + (want - nUp - nDown));
  nDown = math.min(below.length, want - nUp);
  int pointAt(List<int> pts, int i) =>
      pts.isEmpty ? cfg.matchWildPoints : pts[math.min(i, pts.length - 1)];
  final out = <MatchSlot>[
    for (var i = nUp - 1; i >= 0; i--)
      (userId: above[i].userId, rank: above[i].rank, points: pointAt(up, i)),
    for (var i = 0; i < nDown; i++)
      (userId: below[i].userId, rank: below[i].rank, points: pointAt(down, i)),
  ];
  while (out.length < want) {
    out.add((userId: null, rank: null, points: cfg.matchWildPoints));
  }
  return out;
}

/// 티켓 잔량과 **다음 충전 기준시각**. 세이브에 이 둘만 저장하고, 화면에
/// 보이는 수는 언제나 [regenTickets] 로 파생한다 — 앱과 서버가 같은 함수로
/// 같은 값을 얻으므로 "화면엔 있는데 서버가 없다고 한다"가 생기지 않는다.
typedef TicketState = ({int tickets, DateTime at});

/// [at] 이후 흐른 시간만큼 티켓을 채워 넣는다(순수 함수).
///
/// - 상한([BattleConfig.ticketMax])까지만 채운다. 이미 상한 이상이면 그대로 두고
///   기준시각만 [now] 로 당긴다 — 가득 찬 동안 충전분이 쌓이지 않게.
/// - 남은 자투리 시간은 [at] 에 보존한다(`at + 채운개수 × 간격`). 그래야 결투를
///   한 판 할 때마다 충전 진행도가 0으로 되돌아가지 않는다.
/// - 기기 시계가 과거로 간 경우([now] < [at])엔 충전 없이 기준시각만 [now] 로
///   맞춘다. 그대로 두면 시계를 되돌린 기기가 영원히 충전되지 않는다.
TicketState regenTickets({
  required int tickets,
  required DateTime? at,
  required DateTime now,
  required BattleConfig cfg,
}) {
  final t = now.toUtc();
  if (tickets >= cfg.ticketMax || at == null || cfg.ticketRegenSeconds <= 0) {
    return (tickets: tickets, at: t);
  }
  final elapsed = t.difference(at.toUtc());
  if (elapsed.isNegative) return (tickets: tickets, at: t);

  final interval = cfg.ticketRegen;
  final gained = elapsed.inSeconds ~/ interval.inSeconds;
  if (gained <= 0) return (tickets: tickets, at: at.toUtc());
  final next = tickets + gained;
  if (next >= cfg.ticketMax) return (tickets: cfg.ticketMax, at: t);
  return (tickets: next, at: at.toUtc().add(interval * gained));
}

/// 충전을 반영한 뒤 티켓 1장을 소모한다. 남은 티켓이 없으면 null.
///
/// 앱(낙관 반영)과 서버(확정)가 **같은 함수**를 쓴다 — 한쪽만 다르면
/// "화면에선 깎였는데 서버는 안 깎였다"가 된다.
TicketState? consumeTicket({
  required int tickets,
  required DateTime? at,
  required DateTime now,
  required BattleConfig cfg,
}) {
  final cur = regenTickets(tickets: tickets, at: at, now: now, cfg: cfg);
  if (cur.tickets <= 0) return null;
  // 상한에서 한 장을 쓰는 순간부터 충전이 시작된다 → 기준시각을 now 로.
  final wasFull = cur.tickets >= cfg.ticketMax;
  return (tickets: cur.tickets - 1, at: wasFull ? now.toUtc() : cur.at);
}

/// 충전을 반영한 뒤 티켓 [amount] 장을 지급한다(광고 보상).
/// 상한을 넘겨 쌓일 수 있다 — 9장에서 광고를 봤다고 +1만 주면 광고가 낭비된다.
TicketState grantTickets({
  required int tickets,
  required DateTime? at,
  required DateTime now,
  required BattleConfig cfg,
  required int amount,
}) {
  final cur = regenTickets(tickets: tickets, at: at, now: now, cfg: cfg);
  final next = cur.tickets + (amount < 0 ? 0 : amount);
  return (tickets: next, at: next >= cfg.ticketMax ? now.toUtc() : cur.at);
}

/// 무료 충전 — [BattleConfig.ticketAdGrant] 장을 **상한까지만** 준다. 이미 가득이면 null(받지 않는다 — 하루 횟수도 안 쓴다).
/// 2026-10-16 사장님 지적: 상한을 넘겨 쌓여서, 매일 무료 3장을 모아 두면 판수가 계속 늘었다(하루 판수 제한이 무너짐).
/// 앱(서버 없을 때)·서버 `grantAdTicket` 이 같은 함수를 쓴다.
TicketState? freeTickets({
  required int tickets,
  required DateTime? at,
  required DateTime now,
  required BattleConfig cfg,
}) {
  final cur = regenTickets(tickets: tickets, at: at, now: now, cfg: cfg);
  if (cur.tickets >= cfg.ticketMax) return null;
  final add = cfg.ticketAdGrant.clamp(0, cfg.ticketMax - cur.tickets);
  return grantTickets(
    tickets: tickets,
    at: at,
    now: now,
    cfg: cfg,
    amount: add,
  );
}

/// 젤리 충전 — [BattleConfig.ticketRefillAmount] 장을 준다(상한을 넘겨 쌓일 수 있다).
/// 0 이면 상한까지 채운다(옛 규칙). 이미 상한 이상이면 그대로(쌓아 두기 방지).
TicketState refillTickets({
  required int tickets,
  required DateTime? at,
  required DateTime now,
  required BattleConfig cfg,
}) {
  final cur = regenTickets(tickets: tickets, at: at, now: now, cfg: cfg);
  if (cur.tickets >= cfg.ticketMax) return cur;
  if (cfg.ticketRefillAmount > 0) {
    return grantTickets(
      tickets: tickets,
      at: at,
      now: now,
      cfg: cfg,
      amount: cfg.ticketRefillAmount,
    );
  }
  return (tickets: cfg.ticketMax, at: now.toUtc());
}

/// 다음 티켓 1개까지 남은 시간. 상한 이상이면 null(더 채울 것이 없다).
Duration? ticketRegenRemaining({
  required int tickets,
  required DateTime? at,
  required DateTime now,
  required BattleConfig cfg,
}) {
  if (tickets >= cfg.ticketMax || at == null || cfg.ticketRegenSeconds <= 0) {
    return null;
  }
  final left = at.toUtc().add(cfg.ticketRegen).difference(now.toUtc());
  return left.isNegative ? Duration.zero : left;
}

/// PvP 승패 → 보상(골드·트로피). 수치는 `battle.json`(§6).
///
/// **앱과 서버가 같은 함수를 쓴다** — 보상이 어긋나면 클라 화면과 서버 세이브가
/// 달라진다. `core_run` 은 `core_battle` 을 모르므로(형제 관계) 승패를
/// enum 이 아니라 bool 로 받는다. 호출부가 `BattleOutcome` 을 변환한다.
///
/// [rewardMult] 는 스카우트 난이도 티어 배율(승리 보상에만 적용).
({int gold, int trophyDelta}) pvpReward({
  required bool won,
  required bool draw,
  required int trophies,
  required BattleConfig cfg,
  double rewardMult = 1.0,
}) => (
  gold: won ? cfg.winGold(trophies, rewardMult) : 0,
  trophyDelta: won
      ? cfg.trophyOnWin(rewardMult)
      : (draw ? cfg.trophyDraw : cfg.trophyLose),
);

List<int>? _ints(Object? v) =>
    v is List ? [for (final e in v) (e as num).toInt()] : null;
