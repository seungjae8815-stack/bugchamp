import 'dart:math' as math;

import 'character_stats.dart';
import 'pet_config.dart' show defenseScaled;
import 'research_config.dart';
import 'run_config.dart';

/// 연구소 **사냥 분야**를 사냥 능력치에 얹는다(설계 §3.8 — 앱 `huntStatsUncapped`·시뮬이 같은 함수).
///
/// 전부 **곱**(1 + v)이다 — 종 패시브(`applySpeciesPassives`)와 같은 해석(§2.1 곱 원칙):
/// - 공격·골드·곤충/재료 찾기·보스 피해 = × (1 + v).
/// - 체력·방어(단단한 껍질) = 체력 × (1 + v) · 방어는 맷집 `(100 + 방어) × (1 + v)`([defenseScaled]) —
///   받는 피해가 정확히 ÷ (1 + v). 회복은 최대 체력 비율이라 체력 배율을 함께 탄다.
///
/// ⚠️ **적응형 몬스터 기준(`permanentStatsOf`) 밖**에서 부른다 — 기준에 넣으면 연구할수록 몬스터도
/// 같이 세져 연구한 의미가 사라진다(장비·종 패시브와 같은 층).
/// - 치명 피해·재생·경험치(설계 §10) = × (1 + v) — 종 패시브·요정 치명 피해와 같은 곱(§2.1).
///   재생은 체력 배율과 함께 곱한다(회복 = 최대 체력 비율).
/// - 회피(날쌘 발)만 **%p 가산** — 확률이라 치명확률·종 패시브 회피와 같다. 연구 몫은 [evadeBudget]
///   (`RunConfig.evadeBudgetResearch`)에서 자르고, 최종 상한(`evadeMax`)은 [evadeChance] 가 씌운다.
/// 방치 효율은 [researchOfflineEfficiency] · 스킬 쿨타임은 [skillCooldownMult](능력치가 아니라 시간 축).
CharacterStats applyResearchStats(
  CharacterStats s,
  ResearchEffects e, {

  /// 연구가 더할 수 있는 회피의 상한(예산, RunConfig.evadeBudgetResearch).
  double evadeBudget = kResearchEvadeMax,
}) {
  double v(ResearchEffect k) => e.of(k);
  final atk = v(ResearchEffect.huntAtk);
  final hpDef = v(ResearchEffect.huntHpDef);
  // 몰입 사냥 교리(2026-11-16) — 켜 둔 사냥 골드만(방치 정산 [applyResearchIdleStats] 에는 없다).
  final gold =
      (1 + v(ResearchEffect.gold)) * (1 + v(ResearchEffect.onlineGold)) - 1;
  final find = v(ResearchEffect.find);
  final boss = v(ResearchEffect.bossDmg);
  final critDmg = v(ResearchEffect.huntCritDmg);
  final regen = v(ResearchEffect.huntRegen);
  final xp = v(ResearchEffect.huntExp);
  final evade = math.min(v(ResearchEffect.huntEvade), evadeBudget);
  if (atk == 0 &&
      hpDef == 0 &&
      gold == 0 &&
      find == 0 &&
      boss == 0 &&
      critDmg == 0 &&
      regen == 0 &&
      xp == 0 &&
      evade <= 0) {
    return s;
  }
  return CharacterStats(
    attack: s.attack * (1 + atk),
    attackSpeed: s.attackSpeed,
    rewardMultiplier: s.rewardMultiplier * (1 + gold),
    critChance: s.critChance,
    critDamage: s.critDamage * (1 + critDmg),
    bossDamage: s.bossDamage * (1 + boss),
    maxHp: s.maxHp * (1 + hpDef),
    defense: defenseScaled(s.defense, hpDef),
    hpRegen: s.hpRegen * (1 + hpDef) * (1 + regen),
    xpMultiplier: s.xpMultiplier * (1 + xp),
    bugFind: s.bugFind * (1 + find),
    materialFind: s.materialFind * (1 + find),
    evade: s.evade + math.max(0.0, evade),
    boostBonus: s.boostBonus,
  );
}

/// 연구소 "스킬 숙련"의 쿨타임 감소 몫 — 0 ~ [budget](`RunConfig.skillCooldownBudgetResearch`).
double researchSkillCooldownCut(
  ResearchEffects e, {
  double budget = kResearchSkillCooldownMax,
}) => e.of(ResearchEffect.skillCooldown).clamp(0.0, budget).toDouble();

/// 스킬·탈피 쿨타임에 곱하는 값 = 1 − (장비 몫 + 연구 몫) — 앱 사냥 화면·스킬 화면·시뮬 공용.
///
/// [gearCut] 은 `equipmentSkillCooldownCut` 결과(장비 예산 전이어도 여기서 `skillCooldownBudgetGear` 로 다시 자른다).
/// 두 몫은 **따로** 자른다(장비 30% + 연구 20% = 최대 50%, 2026-10-22 사장님 확정) — 한 출처가 남의 자리를 먹지 않게.
double skillCooldownMult(
  RunConfig c, {
  required double gearCut,
  required ResearchEffects research,
}) =>
    1 -
    gearCut.clamp(0.0, c.skillCooldownBudgetGear) -
    researchSkillCooldownCut(research, budget: c.skillCooldownBudgetResearch);

/// 방치(오프라인) 정산용 — **골드·찾기·경험치** 곱한다(앱 `_applyOffline` · 서버 `sync` 공용).
/// 경험치(성장 본능)는 2026-11-12 점검에서 넣었다 — 설명은 "경험치 +30%"인데 온라인에만 붙었다(처치 속도는 안 바꾼다).
///
/// 방치 정산은 강화만 아는 맨몸 능력치(`deriveStats`)로 잰다 — 펫·장비·스킬도 안 들어간다.
/// 공격·체력을 여기 넣으면 연구만 방치 처치 속도를 올리는 셈이라 넣지 않고,
/// "벌이"인 골드·곤충/재료 찾기만 온라인과 같은 배율로 붙인다.
CharacterStats applyResearchIdleStats(CharacterStats s, ResearchEffects e) {
  final gold = e.of(ResearchEffect.gold);
  final find = e.of(ResearchEffect.find);
  final xp = e.of(ResearchEffect.huntExp);
  // 휴식 효율 + 교환 상술 공명(2026-11-16) — 방치 중 재료만.
  final idleMat = e.of(ResearchEffect.idleMaterial);
  if (gold == 0 && find == 0 && xp == 0 && idleMat == 0) return s;
  return CharacterStats(
    attack: s.attack,
    attackSpeed: s.attackSpeed,
    rewardMultiplier: s.rewardMultiplier * (1 + gold),
    critChance: s.critChance,
    critDamage: s.critDamage,
    bossDamage: s.bossDamage,
    maxHp: s.maxHp,
    defense: s.defense,
    hpRegen: s.hpRegen,
    xpMultiplier: s.xpMultiplier * (1 + xp),
    bugFind: s.bugFind * (1 + find),
    materialFind: s.materialFind * (1 + find) * (1 + idleMat),
    evade: s.evade,
    boostBonus: s.boostBonus,
  );
}

/// 처치 회복 배율(연구 "처치 회복", 2026-11-12) — 처치 회복량 × (1 + v). 앱 사냥·시뮬 공용.
double researchKillHealMult(ResearchEffects e) =>
    1 + e.of(ResearchEffect.killHeal);

/// 펫 기여 배율(연구 "펫 교감", 2026-11-12) — 장착 펫이 더하는 공격·체력 몫 × (1 + v)([computePetBonus] 의 `share`).
double researchPetShareMult(ResearchEffects e) =>
    1 + e.of(ResearchEffect.petShare);

/// 방치 효율 = [base](run_config `offlineEfficiency`) × (1 + 방치 효율 연구) — 곤충학자 패스 골드 배율과도 곱(설계 §8).
double researchOfflineEfficiency(double base, ResearchEffects e) =>
    base * (1 + e.of(ResearchEffect.offline));

/// 연구소 **시간 단축**(설계 §3.7) — `seconds × (1 − v)` 올림, 최소 1초. v=0 이면 그대로(앱·서버 공용).
/// 스킨 단축 결과에 **곱**한다(스킨 먼저, 연구 나중).
int researchScaledSeconds(int seconds, ResearchEffects e, ResearchEffect kind) {
  final v = e.of(kind);
  if (v <= 0 || seconds <= 0) return seconds;
  final scaled = (seconds * (1 - v)).ceil();
  return scaled < 1 ? 1 : scaled;
}

/// 연구소 **수량 보너스**(설계 §10 — 분해 기술·교환 협상·선물 감각) — `base × (1 + v)` 반올림.
/// v=0 이면 그대로(앱·서버·시뮬 공용). ⚠️ **젤리에는 쓰지 않는다**(§2.6 젤리 수도꼭지 — 무한 통로에 젤리를 붙이지 않는다).
int researchScaledAmount(int base, ResearchEffects e, ResearchEffect kind) {
  final v = e.of(kind);
  if (v <= 0 || base <= 0) return base;
  return (base * (1 + v)).round();
}

/// 연구소 **확률 보너스**(혈통 연구·약초학) — `p × (1 + v)`, 1 로 자른다. v=0 이면 그대로.
/// 확률만 바꾼다 — 난수를 몇 번 쓰는지는 그대로라 같은 seed 의 다른 롤 순서가 안 바뀐다(§2.5).
double researchScaledChance(double p, ResearchEffects e, ResearchEffect kind) {
  final v = e.of(kind);
  if (v <= 0 || p <= 0) return p;
  return math.min(1.0, p * (1 + v));
}

/// 연구소 "선물 감각"(`giftGold`) — 깜짝선물·일일보상 **골드·재료 한 칸** × (1 + v)(설계 §10).
/// 앱 지급(선물 생성·일일보상)과 서버 상한(`_capGift`·`claimDaily`·업로드 허용치)이 모두 이 함수를 쓴다.
/// ⚠️ 젤리에는 쓰지 않는다(§2.6 젤리 수도꼭지). 미션 분치에도 쓰지 않는다(선물·일일보상만).
int giftAmountScaled(int amount, ResearchEffects fx) =>
    researchScaledAmount(amount, fx, ResearchEffect.giftGold);

/// [giftAmountScaled] 를 (골드, 재료 종류당) 한 쌍에 — 사냥 분치 보상(`huntMinutesReward`) 결과에 그대로 씌운다.
({int gold, int materialsEach}) giftRewardScaled(
  ({int gold, int materialsEach}) r,
  ResearchEffects fx,
) => (
  gold: giftAmountScaled(r.gold, fx),
  materialsEach: giftAmountScaled(r.materialsEach, fx),
);
