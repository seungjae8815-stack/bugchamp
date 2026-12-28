import 'dart:math' as math;

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/game_data.dart';
import '../features/character/skill_panel.dart' show skillIdleGradeUps;
import 'guild_service.dart' show guildBonusProvider;
import 'play_prefs.dart';
import 'providers.dart';
import 'research_view.dart';
import 'save_controller.dart';

/// 빨간 점 — **놓치면 손해인 것**만(2026-10-19 사장님 확정: 공략집 · 하루 무료 · 빈 부화기·짝짓기 칸 ·
/// 끝난 타이머 · 받을 보상). 늘 켜져 있을 수 있는 것(등급 올리기 가능 등)은 넣지 않는다 — 점이 늘 떠 있으면
/// 아무 점도 안 보게 된다.
///
/// 판정은 여기 한 곳. 화면은 이 값을 읽어 버튼·하단 탭에 점을 단다(탭 점 = 그 탭 안 점의 합).
/// 홈 화면 안의 점(우편·공지·미션·버프)은 홈이 매 프레임 다시 그리며 스스로 판정한다.
class RedDots {
  const RedDots({
    this.skillDraw = false,
    this.skillSweep = false,
    this.skillTraining = false,
    this.skillGradeUp = false,
    this.skillFreePick = false,
    this.forge = false,
    this.starUp = false,
    this.incubator = false,
    this.breeding = false,
    this.dex = false,
    this.breakthroughBugs = const {},
    this.ticketFree = false,
    this.ticketFull = false,
    this.league = false,
    this.training = false,
    this.researchIdle = false,
    this.researchDone = false,
    this.shopFree = false,
    this.duelChest = false,
    this.hatchReady = false,
    this.breedingDone = false,
    this.petHint = false,
    this.hasAdult = false,
    this.gearHint = false,
    this.fairyNest = false,
    this.fairyErrand = false,
    this.fairyHint = false,
  });

  /// 새로 부화한 곤충·끝난 알이 기다림 · 산란이 끝남 — 하단 탭 점은 이것만 센다(빈 칸은 화면 안의 점만).
  final bool hatchReady;
  final bool breedingDone;

  /// 사냥터 2 부터 펫·장비가 하나도 없음 — 첫 안내 창 대신 탭 점(2026-12-28 사장님 확정).
  final bool petHint;
  final bool gearHint;

  /// 요정 둥지의 알이 다 깸 · 심부름에서 돌아옴 · 요정이 있는데 동행이 없음(2026-12-28).
  final bool fairyNest;
  final bool fairyErrand;
  final bool fairyHint;

  /// 매일 결투 상자를 받을 수 있음(2026-12-27).
  final bool duelChest;

  /// 상점 오늘의 무료 선물을 아직 안 받음(2026-11-18).
  final bool shopFree;

  /// 오늘 무료 스킬 뽑기 · 무료 보스 소탕이 남음.
  final bool skillDraw;
  final bool skillSweep;

  /// 스킬 수련이 끝나 받을 수 있음.
  final bool skillTraining;

  /// 놀고 있는 조각으로 스킬 승급 가능(2026-10-08 — 원래 있던 점).
  final bool skillGradeUp;

  /// 첫 스킬 무료가 남음(2026-11-26).
  final bool skillFreePick;

  /// 공방 등급업·초월이 끝나 받을 수 있음.
  final bool forge;

  /// 낀 장비 별 강화가 끝나 받을 수 있음.
  final bool starUp;

  /// 부화기: 부화가 끝났거나, 칸이 비었고 넣을 알이 있음.
  final bool incubator;

  /// 짝짓기: 산란이 끝났거나, 칸이 비었고 짝지을 수 있는 암수가 있음.
  final bool breeding;

  /// 도감·보스 수집 마일스톤을 받을 수 있음.
  final bool dex;

  /// 돌파가 끝나 받을 수 있는 곤충(칸에 점).
  final Set<String> breakthroughBugs;

  /// 다 자란 곤충이 있나 — 없으면 결투 탭 첫 안내를 미룬다.
  final bool hasAdult;

  /// 결투 티켓: 오늘 무료 충전이 남았고 가득이 아님(충전 버튼) · 가득 차 자연 충전이 멈춤(전투 시작 버튼).
  final bool ticketFree;
  final bool ticketFull;

  /// 받지 않은 리그 승급 보상.
  final bool league;

  /// 훈련 칸이 비었고 출정(방어) 곤충에게 찍을 포인트가 남음.
  final bool training;

  /// 연구 칸이 비었고 지금 시작할 수 있는 연구가 있음(재화·선행 충족).
  final bool researchIdle;

  /// 끝난 연구의 결과를 아직 안 봤거나(2026-12-28), 고를 수 있는 교리가 있음.
  final bool researchDone;

  /// 하단 탭 점 = **지금 받을 것**만(2026-12-28 사장님 확정 — 메뉴 6개 중 5개에 늘 점이 있었다).
  /// "할 수 있는 일"(빈 칸 · 가득 찬 티켓 · 승급·훈련·연구 가능)은 그 화면 안의 점으로만 남긴다.
  bool get equipTab => forge || starUp || gearHint;
  bool get skillsTab =>
      skillDraw || skillSweep || skillTraining || skillFreePick;
  bool get storageTab =>
      hatchReady ||
      breedingDone ||
      dex ||
      breakthroughBugs.isNotEmpty ||
      petHint;
  bool get battleTab => ticketFree || league || duelChest;
  bool get researchTab => researchDone;
  bool get fairyTab => fairyNest || fairyErrand || fairyHint;

  /// 빨간 점을 달 하단 탭 번호(길드 가입 신청은 길드 서비스가 따로 더한다).
  Set<int> get tabDots => {
    if (storageTab) kStorageTabIndex,
    if (battleTab) kBattleTabIndex,
    if (equipTab) kEquipTabIndex,
    if (skillsTab) kSkillTabIndex,
    if (researchTab) kResearchTabIndex,
    if (fairyTab) kFairyTabIndex,
    if (shopFree) kShopTabIndex,
  };
}

/// 지금 보이지 않는 쪽의 탭에 점이 있나 — ⇄ 전환 버튼의 점. 홈은 양쪽에 있어 세지 않는다.
bool otherNavPageHasDot(int page, Set<int> dots) {
  final other = kNavPages[1 - page];
  return dots.any((i) => i != 0 && other.contains(i));
}

/// 시간이 지나 바뀌는 점(타이머 끝·날짜 바뀜)을 홈 밖에서도 띄우려는 30초 박자.
/// 세이브가 바뀔 때도 다시 계산되지만, 사냥이 멈추면 커밋도 멈춘다.
final redDotTickProvider = StreamProvider<int>(
  (ref) => Stream<int>.periodic(const Duration(seconds: 30), (i) => i),
);

/// 공략집을 이번 판까지 열어 봤나. 공략집 내용을 크게 바꾸면 [kGuideRevision] 을 올린다 — 기기마다 점이 다시 뜬다.
const kGuideRevision = '2026-12-28';
const _kGuideSeenKey = 'guide.seen';

class GuideSeenNotifier extends Notifier<bool> {
  @override
  bool build() {
    // 읽기 전엔 "봤음"으로 둔다 — 켜자마자 점이 번쩍였다 사라지지 않게.
    SharedPreferences.getInstance()
        .then((p) {
          final seen = p.getString(_kGuideSeenKey) == kGuideRevision;
          if (!seen) state = false;
        })
        .catchError((_) {});
    return true;
  }

  void markSeen() {
    state = true;
    SharedPreferences.getInstance()
        .then((p) => p.setString(_kGuideSeenKey, kGuideRevision))
        .catchError((_) => false);
  }
}

final guideSeenProvider = NotifierProvider<GuideSeenNotifier, bool>(
  GuideSeenNotifier.new,
);

final redDotsProvider = Provider<RedDots>((ref) {
  ref.watch(redDotTickProvider);
  final save = ref.watch(saveControllerProvider).value;
  final data = ref.watch(gameDataProvider).value;
  if (save == null || data == null) return const RedDots();
  final clock = ref.read(clockProvider);
  return computeRedDots(
    save: save,
    data: data,
    nowUtc: clock.now().toUtc(),
    localNow: clock.now(),
    guildBonus: ref.watch(guildBonusProvider),
    researchUnseen: ref.watch(researchUnseenProvider),
  );
});

/// 아직 결과를 안 본 연구가 있나([PlayPrefs.researchUnseen]).
final researchUnseenProvider = Provider<bool>((ref) {
  final n = PlayPrefs.instance.researchUnseen;
  n.addListener(ref.invalidateSelf);
  ref.onDispose(() => n.removeListener(ref.invalidateSelf));
  return n.value.isNotEmpty;
});

/// 상점에서 받을 것이 기다리나(2026-11-18) — 받을 성장 기금.
/// 출석은 넣지 않는다(2026-11-25 점검 — 홈 출석부 버튼에 점이 있어 같은 일에 점이 둘이었다).
bool _offerWaiting(SaveGame save, GameData data, DateTime nowUtc) {
  final iap = data.iapConfig;
  final run = data.runConfig;
  if (iap == null) return false;
  return run != null &&
      fundOwned(save, iap) &&
      fundClaimable(
            save,
            iap,
            collectedBosses(save, run, data.roadmapConfig).length,
          ).count >
          0;
}

/// [redDotsProvider] 의 계산 — 세이브·데이터·시각만 받는 순수 함수(테스트용).
RedDots computeRedDots({
  required SaveGame save,
  required GameData data,
  required DateTime nowUtc,
  required DateTime localNow,
  Map<String, double> guildBonus = const {},
  bool researchUnseen = false,
}) {
  final now = nowUtc;
  bool due(DateTime? t) => t != null && !now.isBefore(t);

  // ── 캐릭터: 스킬 · 공방 · 장비 ──
  final skill = data.skillConfig;
  final run = data.runConfig;
  var skillDraw = false, skillSweep = false, skillGradeUp = false;
  var skillFreePick = false;
  if (skill != null) {
    final used = skillDailyUsed(save, dailyDateKey(localNow));
    skillDraw = used.freeDraws < skill.gachaFreePerDay;
    skillSweep =
        run != null &&
        used.sweeps < skill.sweepFreePerDay &&
        bestSweepTier(save, run) >= 0;
    skillGradeUp = skillIdleGradeUps(skill, save).isNotEmpty;
    skillFreePick = freeSkillPickAvailable(save, skill);
  }
  final skillTraining = due(save.skillTrainingEndsAt);
  final forge = due(save.forgeUpAt) || due(save.forgeTranscendAt);
  final starUp = save.equippedItems.values.any((e) => due(e.starUntil));

  // ── 채집함: 부화기 · 짝짓기 · 도감 · 돌파 ──
  final pet = data.petConfig;
  LifeStage stageOf(IndividualBug b) =>
      pet == null ? b.stage : effectiveStage(b.stage, b.stageSince, now, pet);
  final battle = data.battleConfig ?? const BattleConfig();
  final order = data.petConfig == null
      ? null
      : breedOrderNow(data.petConfig!, battle, data.allSpecies, now);
  // 산란이 끝났거나 이번 주 짝짓기 주문 보상을 받을 수 있음.
  final breedDone =
      save.breeding.any((b) => due(b.endsAt)) ||
      (order != null &&
          !breedOrderClaimed(save, order) &&
          breedOrderMatch(save, order, data.petConfig!, now) != null);
  var breedIdle = false;
  // 채집함이 가득이면 산란한 알을 받을 수 없다 — 빈 칸을 재촉하지 않는다.
  if (save.breeding.length < save.breedingCapacity && !save.storageFull) {
    final females = <String>{};
    final males = <String>{};
    for (final b in save.bugs) {
      if (stageOf(b) != LifeStage.adult || save.breedOnCooldown(b.id, now)) {
        continue;
      }
      (b.sex == Sex.female ? females : males).add(b.speciesId);
    }
    breedIdle = females.any(males.contains);
  }
  final dexCfg = data.dexConfig;
  var dex = false;
  if (dexCfg != null) {
    final bosses = run == null
        ? 0
        : collectedBosses(save, run, data.roadmapConfig).length;
    dex = dexCfg
        .claimable(
          save.dexDiscovered,
          save.dexConqueredWith(dexCfg.conquerLevel),
          save.claimedDex,
          bosses: bosses,
          variants: save.dexVariants,
        )
        .isNotEmpty;
  }
  final breakthroughBugs = {
    for (final b in save.bugs)
      if (due(b.breakthroughEndsAt)) b.id,
  };

  // ── 결투: 티켓 · 리그 · 훈련소 ──
  var ticketFree = false, ticketFull = false;
  final hasAdult = save.bugs.any((b) => stageOf(b) == LifeStage.adult);
  // 성충이 없으면 결투를 못 한다 — 티켓을 받으라고 부르지 않는다.
  if (hasAdult && !seasonClosed(now, battle)) {
    final t = regenTickets(
      tickets: save.pvpTickets,
      at: save.ticketsAt,
      now: now,
      cfg: battle,
    ).tickets;
    final freeLeft =
        save.adUseCount(kAdFeaturePvpTicket, dailyDateKey(now)) <
        battle.ticketAdDailyLimit;
    ticketFull = t >= battle.ticketMax;
    ticketFree = !ticketFull && freeLeft;
  }
  final league = battle
      .claimableUpTo(pvpLeagueOf(save, battle), save.claimedLeagues)
      .isNotEmpty;
  var training = false;
  if (save.trainPointJob == null) {
    final cfg = battle.training;
    for (final id in save.pvpDefenseIds) {
      final b = save.bugs.where((x) => x.id == id).firstOrNull;
      final sp = b == null ? null : data.speciesById[b.speciesId];
      if (b == null || sp == null || stageOf(b) != LifeStage.adult) continue;
      final rec = bugTrainOf(save, b, sp, cfg, enhance: data.enhanceConfig);
      final budget = trainBudgetOf(
        save,
        b,
        sp,
        cfg,
        enhance: data.enhanceConfig,
      );
      if (math.max(0, budget - rec.allocated) > 0) {
        training = true;
        break;
      }
    }
  }

  // ── 연구소: 빈 칸 + 시작 가능 · 끝난 연구 ──
  final rc = data.researchConfig;
  final researchDone =
      researchUnseen ||
      dueResearch(save, now).isNotEmpty ||
      (rc != null && openDoctrines(save, rc).isNotEmpty);
  final researchIdle = anyResearchStartable(
    save,
    data,
    now,
    guildBonus: guildBonus,
  );

  final hatchReady =
      save.hatchNew.isNotEmpty ||
      (save.hatchManual && save.incubating.values.any(due));
  // 사냥터 2 이상(쉬움 스테이지 101~) 또는 더 높은 난이도를 가 본 계정.
  final pastFirstZone = save.maxTierReached > 0 || save.bestStage >= 101;

  return RedDots(
    skillDraw: skillDraw,
    skillSweep: skillSweep,
    skillTraining: skillTraining,
    skillGradeUp: skillGradeUp,
    skillFreePick: skillFreePick,
    forge: forge,
    starUp: starUp,
    // 자동 부화(2026-12-26) — 넣기·꺼내기는 스스로 한다. 점은 "새로 부화한 곤충을 아직 안 봤다"일 때만.
    // 자동 부화를 껐으면 예전처럼 "끝난 알 · 빈 칸에 넣을 알"로도 켠다.
    incubator:
        hatchReady ||
        (save.hatchManual &&
            save.incubating.length < save.incubatorCapacity &&
            save.bugs.any(
              (b) =>
                  !save.incubating.containsKey(b.id) &&
                  b.stage == LifeStage.egg,
            )),
    hatchReady: hatchReady,
    breedingDone: breedDone,
    hasAdult: hasAdult,
    petHint: pastFirstZone && save.equippedBugIds.isEmpty && hasAdult,
    gearHint: pastFirstZone && save.equippedItems.isEmpty,
    fairyNest: due(save.fairy.nest?.endsAt),
    fairyErrand: due(save.fairy.errand?.endsAt),
    fairyHint:
        save.fairy.companion == null &&
        save.fairy.fairies.any((x) => !save.fairy.isBusy(x.id)),
    breeding: breedDone || breedIdle,
    dex: dex,
    breakthroughBugs: breakthroughBugs,
    ticketFree: ticketFree,
    ticketFull: ticketFull,
    league: league,
    training: training,
    duelChest: duelChestReady(save, battle, now),
    researchIdle: researchIdle,
    researchDone: researchDone,
    shopFree:
        (!(data.iapConfig?.shopDailyFree.isEmpty ?? true) &&
            save.dailyClaims[kShopFreeDailyKey] != dailyDateKey(localNow)) ||
        _offerWaiting(save, data, now),
  );
}
