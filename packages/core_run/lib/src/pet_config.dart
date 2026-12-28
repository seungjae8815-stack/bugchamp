import 'breed_order_config.dart';
import 'bug_rarity_config.dart';
import 'passive_v2_config.dart';
import 'dart:math' as math;

import 'jelly_cost.dart';

import 'package:core_models/core_models.dart';

import 'individual_grade_config.dart';
import 'package:meta/meta.dart';

import 'character_stats.dart';
import 'enums.dart';
import 'research_apply.dart';
import 'research_config.dart';

/// 확장 비용 반올림 눈금의 기본값 — `[상한, 눈금]`, 상한 0 은 그 이상 전부.
const kDefaultExpandCostRound = <List<int>>[
  [100, 5],
  [200, 10],
  [500, 25],
  [1000, 50],
  [0, 100],
];

/// `[[100,5],...]` → 눈금 목록. 형식이 깨지면 기본값(조용히 죽지 않게).
List<List<int>> _round(Object? json) {
  if (json is! List || json.isEmpty) return kDefaultExpandCostRound;
  final out = <List<int>>[];
  for (final e in json) {
    if (e is! List || e.length < 2) return kDefaultExpandCostRound;
    out.add([(e[0] as num).toInt(), (e[1] as num).toInt()]);
  }
  return out;
}

/// 애완펫(장착 곤충) 보너스·진화·합성·수련 설정 (JSON, §6).
@immutable
class PetConfig {
  const PetConfig({
    required this.gradeAttackPct,
    required this.gradeHpPct,
    required this.stageMult,
    required this.stageDurationsSec,
    this.potentialScale = 0.06,
    this.individualGrade = const IndividualGradeConfig(),
    this.passiveV2 = const PassiveV2Config(),
    this.bugRarity = const BugRarityConfig(),
    this.breedOrder = const BreedOrderConfig(),
    this.enhanceScale = 0.005,
    this.maxEquip = 3,
    this.accelerateJelly = 2,
    this.synthFodder = 3,
    this.synthMaxPotential = 5,
    this.disassembleJellyBase = 0,
    this.disassembleJellyPerPotential = 1.0,
    this.disassembleJellyMinPotential = 0,
    this.releaseMaterialByGrade = const {},
    this.levelBonus = 0.06,
    this.trainBaseCost = 200,
    this.trainCostGrowth = 1.20,
    this.trainJellyCost = 3,
    this.trainJellyLevels = 5,
    this.tierCaps = const [10, 20, 35, 55, 80],
    this.breakthroughDurationsSec = const [600, 1800, 5400, 14400],
    this.breakthroughGold = const [20000, 60000, 200000, 600000],
    this.breakthroughMaterial = const [100, 250, 600, 1500],
    this.breakthroughJellyPerMinute = 0.5,
    this.incubatorSlotsInitial = 1,
    this.beginnerHatchCount = 0,
    this.beginnerHatchMaxSec = 0,
    this.incubatorSlotsMax = 3,
    this.incubatorExpandJelly = 30,
    this.incubateDurationsSec = const {},
    this.incubateAdSkipRatio = 0.2,
    this.incubateJellyPerMinute = 0.5,
    this.instantJellyExponent = 1.0,
    this.injuryDurationsSec = const {},
    this.injuryJellyPerMinute = 0.5,
    this.breedingDurationsSec = const {},
    this.breedingJellyPerMinute = 0.5,
    this.breedingSlotsInitial = 1,
    this.breedingSlotsMax = 3,
    this.breedingExpandJelly = 40,
    this.breedingSizeVariancePct = 0.08,
    this.breedingMutationChance = 0.05,
    this.breedingMutationBonusPct = 0.15,
    this.breedingPotUpChance = 0.10,
    this.breedingPotDownChance = 0.30,
    this.breedingElementInherit = 0,
    this.variantWildChance = 0,
    this.gachaJellyCost = 0,
    this.gachaVariantChance = 0,
    this.gachaPickupChance = 0,
    this.gachaEpicPity = 0,
    this.gachaPityGrade = Grade.legendary,
    this.gachaWeights = const {},
    this.gachaPotentialWeights = const {},
    this.variantBreedChance = 0,
    this.variantBreedParentChance = 0,
    this.breedingTemperamentInherit = 0,
    this.breedingTraitInherit = 0,
    this.breedingTraitNew = 0,
    this.breedingCooldownMult = 0,
    this.traitWeights = const {},
    this.traitAttackBonus = const {},
    this.traitHpBonus = const {},
    this.traitBattleScale = 0,
    this.variantAttackBonus = 0,
    this.variantHpBonus = 0,
    this.variantBattleScale = 0,
    this.storageSlotsMax = 100,
    this.expandCostGrowth = 1.12,
    this.expandCostRound = kDefaultExpandCostRound,
    this.storageExpandJelly = 50,
    this.storageExpandAmount = 10,
    this.attackSpdReference = 100,
    this.petReviveSeconds = 12,
    this.attackIntervalMin = 0.25,
    this.attackIntervalMax = 2.5,
  });

  /// 등급별 공격력 기여(0.05 = +5%).
  final Map<Grade, double> gradeAttackPct;

  /// 등급별 체력 기여.
  final Map<Grade, double> gradeHpPct;

  /// 생애주기 단계별 보너스 배율(알<유충<번데기<성충).
  final Map<LifeStage, double> stageMult;

  /// 단계별 다음 단계까지 걸리는 시간(초). 성충은 없음.
  final Map<LifeStage, int> stageDurationsSec;

  /// 포텐셜 1당 기여 증폭.
  final double potentialScale;

  /// 개체 등급 개편(2026-10-11, `pets.json → individualGrade`). 꺼져 있으면 옛 규칙.
  final IndividualGradeConfig individualGrade;

  /// 펫 패시브 v2(2026-10-14, `pets.json → passiveV2`). 꺼져 있으면 종 패시브 그대로(옛 규칙).
  final PassiveV2Config passiveV2;

  /// 곤충마다 희귀도(2026-10-16, `pets.json → bugRarity`). 꺼져 있으면 종 희귀도(옛 규칙).
  final BugRarityConfig bugRarity;

  /// 짝짓기 주문(2026-12-28, `pets.json → breedOrder`).
  final BreedOrderConfig breedOrder;

  /// [bug] 의 희귀도(곤충마다 — 꺼져 있으면 종 희귀도). 종 희귀도를 읽던 자리는 모두 이 함수로 바꾼다.
  Grade rarityOf(IndividualBug bug, Species species) =>
      bugRarity.rarityOf(bug, species);

  /// [bug] 의 결투·대회 희귀도 배율(꺼져 있으면 1) — `individualGrade.battleMods(rarityMult:)` 에 넘긴다.
  double duelRarityMultOf(IndividualBug bug, Species species) =>
      bugRarity.duelMultOf(rarityOf(bug, species));

  /// 강화 레벨 합 1당 기여 증폭.
  final double enhanceScale;

  /// 최대 장착 수.
  final int maxEquip;

  /// 진화 1단계 촉진에 드는 젤리.
  final int accelerateJelly;

  /// 합성으로 포텐셜 +1 하는 데 필요한 재료 곤충 수.
  final int synthFodder;

  /// 합성으로 올릴 수 있는 최대 포텐셜.
  final int synthMaxPotential;

  /// 분해(젤리 환원) 보상 기본값 + 포텐셜 1당 젤리(§6, JSON).
  /// 보상 = [disassembleJellyBase] + [disassembleJellyPerPotential] × 포텐셜.
  final int disassembleJellyBase;
  final double disassembleJellyPerPotential;

  /// **이 포텐셜 이상**일 때만 젤리를 돌려준다(0 = 제한 없음, 구버전 동작).
  ///
  /// 왜 문턱이 필요한가: 곤충은 무한히 나오는데 분해에 상한이 없어서,
  /// 분해가 **젤리 수입의 절반**을 차지했다(하루 97개 = 전체 193개 중 50%,
  /// `tool/jelly_sim.dart` 실측). 프리미엄 재화가 파밍으로 무한히 나오면
  /// IAP 가 의미를 잃는다(§2.6).
  ///
  /// 문턱을 두면 **드문 개체를 분해할 때만** 젤리가 나와서, 수입이 줄면서도
  /// "좋은 걸 분해하는 순간"의 가치는 오히려 올라간다. 일반 개체 분해는
  /// [releaseMaterial] 로 재료를 돌려받으므로 여전히 할 이유가 있다.
  final int disassembleJellyMinPotential;

  /// 곤충 분해 시 돌려받는 젤리(포텐셜 [potential] 기준). 0 미만은 0으로 클램프.
  /// [disassembleJellyMinPotential] 미만이면 0.
  int disassembleJelly(int potential) {
    if (potential < disassembleJellyMinPotential) return 0;
    return (disassembleJellyBase + disassembleJellyPerPotential * potential)
        .round()
        .clamp(0, 1 << 30);
  }

  /// 등급 필터에 걸려 **자동 방생**된 곤충이 주는 재료 수(§2.1).
  ///
  /// ⚠️ 손으로 하는 분해(`disassembleJelly`)와 **일부러 재화를 다르게** 뒀다.
  /// 자동 방생은 방치 중에도 계속 돌아가므로 젤리(프리미엄 재화)를 주면
  /// 켜두기만 해도 젤리가 쌓여 IAP 가 무의미해진다. 그래서 일반 재료만 준다.
  final Map<Grade, int> releaseMaterialByGrade;

  /// 등급 [g] 곤충을 자동 방생했을 때 주는 재료 수(설정 없으면 0 = 보상 없음).
  /// [research] = 연구소 "분해 기술"(`salvageMat`) — 분해·방생 재료 × (1 + v)(앱·서버·방치 정산 공용).
  /// 젤리(분해 `disassembleJelly`)에는 붙이지 않는다(§2.6 수도꼭지). 스킨 계열 보너스는 이 값에 곱한다.
  int releaseMaterial(
    Grade g, {
    ResearchEffects research = ResearchEffects.none,
  }) => researchScaledAmount(
    releaseMaterialByGrade[g] ?? 0,
    research,
    ResearchEffect.salvageMat,
  );

  /// 레벨 1당 그 펫 기여의 증폭(0.06 = 레벨당 +6%p).
  final double levelBonus;

  /// 수련(레벨업) 골드 비용 곡선.
  final double trainBaseCost;
  final double trainCostGrowth;

  /// 젤리 즉시 수련(레거시): [trainJellyCost] 젤리로 한 번에 [trainJellyLevels] 레벨.
  final int trainJellyCost;
  final int trainJellyLevels;

  /// 돌파 티어별 레벨 상한(누적 절대값). 예: [10,20,35,55,80].
  final List<int> tierCaps;

  /// 티어 i→i+1 돌파에 걸리는 시간(초).
  final List<int> breakthroughDurationsSec;

  /// 티어 i→i+1 돌파 골드 비용.
  final List<int> breakthroughGold;

  /// 티어 i→i+1 돌파 재료 비용(키틴/미네랄/수액 각각).
  final List<int> breakthroughMaterial;

  /// 즉시완료 젤리 = 남은분 × 이 값(비례, 최소 1).
  final double breakthroughJellyPerMinute;

  /// 부화기 초기/최대 슬롯 수, 슬롯 확장 젤리 비용.
  final int incubatorSlotsInitial;

  /// 신규 부화 단축(2026-11-12 사장님 확정, `pets.json → beginnerHatch`) — 계정의 처음 [beginnerHatchCount] 번 부화는
  /// 최대 [beginnerHatchMaxSec] 초. 부화기가 1칸뿐이라 첫 알이 희귀(90분)·영웅(5시간)이면 시작하자마자 멈췄다. 0 = 끔.
  final int beginnerHatchCount;
  final int beginnerHatchMaxSec;
  final int incubatorSlotsMax;
  final int incubatorExpandJelly;

  /// 등급별 알→유충 부화 시간(초).
  final Map<Grade, int> incubateDurationsSec;

  /// 보상형 광고 1회로 당기는 부화 시간의 **비율**(전체 부화시간 대비).
  ///
  /// 고정 분수로 하면 5분짜리 일반 알은 광고 한 번에 끝나고 80분짜리 전설만
  /// 의미가 남는다 — 비율이면 등급과 무관하게 체감이 같다. 횟수 제한은 없다.
  final double incubateAdSkipRatio;

  /// 부화 즉시완료 젤리 비용의 분당 계수(산란과 같은 방식 — 남은 시간 비례).
  final double incubateJellyPerMinute;

  /// 즉시완료 젤리 비용의 **시간 지수**. 1.0 = 분에 정비례(구버전 동작).
  ///
  /// 등급별 타이머를 가파르게 만들면(전설 산란 36시간) 정비례 비용은
  /// 수백~수천 젤리가 되어 아무도 안 쓴다 — 소비처가 아니라 장식이 된다.
  /// 1 미만이면 긴 대기일수록 **분당 단가가 싸져** 큰 건도 지를 만해진다.
  final double instantJellyExponent;

  /// 등급별 KO 후 부상 회복 시간(초). 높은 등급일수록 회복이 오래 걸린다.
  final Map<Grade, int> injuryDurationsSec;

  /// 부상 즉시회복 젤리 = 남은분 × 이 값(비례, 최소 1).
  final double injuryJellyPerMinute;

  /// 브리딩(§2.5) 설정.
  final Map<Grade, int> breedingDurationsSec; // 등급별 임신(산란) 시간
  final double breedingJellyPerMinute; // 즉시완료 젤리 비례계수
  final int breedingSlotsInitial;
  final int breedingSlotsMax;
  final int breedingExpandJelly;
  final double breedingSizeVariancePct; // 부모평균 대비 사이즈 변이
  final double breedingMutationChance; // 돌연변이 확률
  final double breedingMutationBonusPct; // 돌연변이 사이즈 보너스
  final double breedingPotUpChance; // 포텐셜 상승 확률
  final double breedingPotDownChance; // 포텐셜 하락 확률(나머지=유지)

  // ── 짝짓기 상속(2026-08-15) ─────────────────────────────────────
  //
  // 예전엔 오행·기질이 **균등 재추첨**이라 짝짓기 자식이 야생 드롭과 구분되지
  // 않았다. 오행 상생 순서가 편성 전략의 핵심인데(§2.3) 원하는 속성을 노릴
  // 수단이 없어서, 짝짓기를 돌릴 이유 자체가 없었다.
  //
  // ⚠️ 0 으로 두면 **예전 동작(전부 랜덤)** 그대로다 — 구버전 JSON 호환.

  /// 부모에게서 오행을 물려받을 확률. 부모가 같은 오행이면 사실상 확정.
  final double breedingElementInherit;

  /// 이색(무지개·알비노) 확률 — 야생 드롭.
  final double variantWildChance;

  /// 곤충 알 뽑기(가챠, 2026-08-31) — 젤리 비용. 0 = 기능 꺼짐.
  ///
  /// §2.6 각주: 스탯을 직접 팔지 않는다는 원칙은 유지된다 — 뽑기는 게임이
  /// 이미 주는 것(드롭)을 **더 빨리** 얻는 시간 절약이고, PvP 는 서버 편성
  /// 검증·적응형 체력이 이미 완충한다.
  final int gachaJellyCost;

  /// 뽑기의 이색 확률 — 야생(1/300)보다 훨씬 높다(1/30). 뽑기의 값어치 축.
  final double gachaVariantChance;

  /// 이번 주 곤충(2026-12-27) — 뽑기에서 그 종이 나올 확률. 나머지 종은 남은 몫을 고르게 나눈다. 0 = 끔.
  /// 희귀도·개체 등급·이색·천장은 그대로다.
  final double gachaPickupChance;

  /// 이번 주([weekId] = 결투 시즌 시작 날짜 `yyyy-mm-dd`) 뽑기에서 잘 나오는 종. 꺼졌거나 날짜를 못 읽으면 null.
  /// 종 수와 서로소인 보폭으로 돌아 모든 종이 한 번씩 나온 뒤에야 되풀이된다(심연 주간 변이와 같은 방식).
  Species? gachaPickupOf(String? weekId, List<Species> pool) {
    final n = pool.length;
    final day = weekId == null
        ? null
        : DateTime.tryParse('${weekId}T00:00:00Z');
    if (gachaPickupChance <= 0 || n < 2 || day == null) return null;
    final week = day.millisecondsSinceEpoch ~/ (7 * 86400000);
    var step = 7;
    while (step.gcd(n) != 1) {
      step++;
    }
    return pool[(week * step) % n];
  }

  /// 뽑기에서 나올 종 하나 — [pickup] 이면 [gachaPickupChance], 나머지는 고르게.
  Species drawGachaSpecies(
    math.Random rng,
    List<Species> pool,
    Species? pickup,
  ) {
    if (pickup == null || pool.length < 2) {
      return pool[rng.nextInt(pool.length)];
    }
    if (rng.nextDouble() < gachaPickupChance) return pickup;
    final rest = [
      for (final s in pool)
        if (s.id != pickup.id) s,
    ];
    return rest[rng.nextInt(rest.length)];
  }

  /// N회 뽑을 때마다 [gachaPityGrade] 이상 보장(천장). 0 = 천장 없음.
  final int gachaEpicPity;

  /// 천장이 보장하는 **최소 등급**(2026-08-31: 영웅 → 전설).
  ///
  /// 영웅으로 두면 전설을 노리고 도는 유저의 카운터가 영웅에서 계속 초기화돼,
  /// "10회 안에 확정"이라는 약속이 정작 목표에는 닿지 않는다. 유저가 세는
  /// 것은 자기가 원하는 등급까지의 횟수다.
  final Grade gachaPityGrade;

  /// 등급 가중치(합이 1일 필요는 없다 — 비율로 쓴다).
  final Map<Grade, double> gachaWeights;

  /// 뽑기 **포텐셜** 가중치(성 → 비율). 여기가 뽑기의 존재 이유다.
  ///
  /// 야생 드롭 공식(`1 + floor(r*r*4)`)은 **5성이 수학적으로 불가능**하고
  /// 4성도 3.4% 뿐이다. 곤충 자체는 1분에 한 마리씩 나오므로 등급을 팔아 봐야
  /// 값이 안 나온다 — 야생에 없는 것(5성)을 파는 게 유일하게 성립하는 축이다.
  final Map<int, double> gachaPotentialWeights;

  /// 야생 알의 포텐셜(= 개체 등급). 난수 **두 개**를 받는다 — 옛 공식(`1 + floor(r1·r2·4)`)과 소비 횟수를 맞춰
  /// 켜고 끌 때 다른 롤 순서가 밀리지 않게. 개체 등급이 켜지면 `wildWeights`(일반 80 · … · 전설 0)를 r1 로 고른다.
  int wildPotential(double r1, double r2) => individualGrade.enabled
      ? IndividualGradeConfig.pickWith(individualGrade.wildWeights, r1)
      : (1 + (r1 * r2 * 4).floor()).clamp(1, 5);

  /// 뽑기 포텐셜 롤. 표가 비어 있으면 0(호출부가 야생 공식으로 폴백).
  /// 개체 등급이 켜지면 `gachaGradeWeights`(희귀 70 · 영웅 27 · 전설 3).
  int rollGachaPotential(double roll) {
    if (individualGrade.enabled) {
      return IndividualGradeConfig.pickWith(
        individualGrade.gachaGradeWeights,
        roll,
      );
    }
    if (gachaPotentialWeights.isEmpty) return 0;
    final total = gachaPotentialWeights.values.fold<double>(0, (a, b) => a + b);
    if (total <= 0) return 0;
    var pick = roll * total;
    for (final e in gachaPotentialWeights.entries) {
      pick -= e.value;
      if (pick <= 0) return e.key;
    }
    return gachaPotentialWeights.keys.last;
  }

  /// 이색 확률 — 짝짓기 자식(부모 중 이색 없음).
  /// 야생보다 높게 둔다 — 짝짓기가 "이색을 노리는 길"이어야 돌릴 이유가 생긴다.
  final double variantBreedChance;

  /// 이색 확률 — **부모 중 이색이 있을 때**. 이색을 얻으면 다음 목표가
  /// "이 계통을 잇는다"가 되도록 크게 높인다(Bugtopia 식 브리딩 복권).
  final double variantBreedParentChance;

  /// 부모에게서 기질을 물려받을 확률.
  final double breedingTemperamentInherit;

  /// 부모에게 혈통 특성이 있을 때 물려받을 확률.
  final double breedingTraitInherit;

  /// 부모가 **둘 다 특성이 없을 때** 새 특성이 열릴 확률(1세대 진입로).
  final double breedingTraitNew;

  /// 짝짓기 쿨다운 = 산란 시간 × 이 값. 0 이면 쿨다운 없음(구버전 동작).
  final double breedingCooldownMult;

  /// 새 특성 추첨 가중치(BugTrait.none 은 무시).
  final Map<BugTrait, double> traitWeights;

  /// 특성별 **펫 공격 기여** 가산(0.3 = +30%).
  final Map<BugTrait, double> traitAttackBonus;

  /// 특성별 **펫 체력 기여** 가산.
  final Map<BugTrait, double> traitHpBonus;

  /// 특성 보너스가 **PvP 전투 스탯**에 실리는 비율(0 = 전투에는 영향 없음).
  ///
  /// 방치 펫 기여와 전투를 **한 손잡이로 묶지 않는다** — 둘은 상한이 다르다.
  /// 전투 쪽은 부위 강화가 이미 최대 +200%(5성 만렙)라 같은 %가 다르게 느껴지고,
  /// 무엇보다 문제가 생겼을 때 **전투만 0으로 끌 수 있어야** 한다.
  ///
  /// ⚠️ 이 값을 0보다 크게 두면 특성이 트로피 랭킹에 영향을 준다. 곤충 롤이
  /// 아직 기기 권위라(§2.1) 세이브를 편집해 특성을 찍는 우회가 가능하다 —
  /// 다만 위조 가능한 다른 값(포텐셜 5 → 강화 상한 50레벨 = +200%)보다 작아
  /// **기존 구멍을 조금 넓히는 수준**이다. 서버 발급으로 전환할 때 함께 막는다.
  final double traitBattleScale;

  /// 이색(§2.1) 개체의 **펫 기여** 보정(0.6 = +60%).
  ///
  /// 2026-08-31 사장님 확정: 이색을 외형만 두면 계속 도전할 이유가 약하다.
  /// 확률이 1/300 이라 흔해질 위험은 없고, 목표가 눈에 보이는 편이 낫다.
  ///
  /// ⚠️ 대가: 곤충 롤은 기기 권위라 **이색은 위조를 막을 수 없다**(§2.5 특성과
  /// 같은 구멍). 그래서 전투 쪽은 [variantBattleScale] 로 **따로** 조절한다 —
  /// PvP 에서 문제가 생기면 전투만 0 으로 끌 수 있어야 한다.
  final double variantAttackBonus;
  final double variantHpBonus;

  /// 이색의 **전투(PvP)** 반영 배율. 0 이면 전투에는 전혀 안 실린다.
  final double variantBattleScale;

  /// 전투용 이색 공격 보정(= 펫 계수 × [variantBattleScale]).
  double variantBattleAtk(BugVariant v) =>
      v == BugVariant.none ? 0 : variantAttackBonus * variantBattleScale;

  /// 전투용 이색 체력 보정.
  double variantBattleHp(BugVariant v) =>
      v == BugVariant.none ? 0 : variantHpBonus * variantBattleScale;

  /// 전투용 특성 공격 보정(= 펫 계수 × [traitBattleScale]).
  double traitBattleAtk(BugTrait t) =>
      (traitAttackBonus[t] ?? 0) * traitBattleScale;

  /// 전투용 특성 체력 보정.
  double traitBattleHp(BugTrait t) => (traitHpBonus[t] ?? 0) * traitBattleScale;

  /// 채집함 확장(젤리) — 1회 확장으로 [storageExpandAmount] 칸을
  /// [storageExpandJelly] 젤리에 늘리고, [storageSlotsMax] 에서 멈춘다.
  ///
  /// 초기 칸 수는 세이브 기본값(`kDefaultStorageCapacity`)이다.
  /// **상한은 세이브 크기의 방어선이기도 하다** — 상한 100마리 ≈ 세이브 60KB.
  /// 이 값을 크게 올리면 업로드 트래픽이 그대로 따라 오른다.
  final int storageSlotsMax;

  /// 확장 1회마다 비용이 곱해지는 비율(1.0 = 정액).
  ///
  /// 정액이면 영구 소비처가 **총 390젤리에서 끝난다** — 다 사고 나면 젤리를
  /// 쓸 데가 없어서 팩이 안 팔린다(2026-08-18 분석). 계단식이면 끝이 없다.
  final double expandCostGrowth;

  /// 자릿수별 반올림 눈금 `[상한, 눈금]` 목록. 상한 0 = 그 이상 전부.
  ///
  /// 곡선(=[expandCostGrowth])은 그대로 두고 **표시되는 숫자만** 떨어지게
  /// 만든다. 50/56/63/70 은 읽는 순간 "얼마를 더 모아야 하지"가 계산되지
  /// 않는다 — 50/60/65/75 면 바로 읽힌다.
  final List<List<int>> expandCostRound;

  /// [done] 번 늘린 뒤의 다음 확장 비용. 눈금에 맞춰 **올린다**.
  ///
  /// ⚠️ 반올림이 아니라 올림이다. 반올림하면 37.6과 42.1이 둘 다 40이 되어
  /// **연달아 같은 가격**이 나온다(부화기 3→4칸과 4→5칸에서 실제로 그랬다).
  /// 올림은 곡선이 단조증가인 한 결과도 단조증가다.
  int _stepCost(int base, int done) {
    final raw = base * math.pow(expandCostGrowth, done);
    var step = 1;
    for (final tier in expandCostRound) {
      step = tier[1];
      if (tier[0] == 0 || raw < tier[0]) break;
    }
    return (raw / step).ceil() * step;
  }

  /// 부화기: 현재 [capacity] 에서 다음 칸을 늘리는 비용.
  int incubatorExpandCost(int capacity) =>
      _stepCost(incubatorExpandJelly, (capacity - 1).clamp(0, 999));

  /// 짝짓기: 현재 [capacity] 에서 다음 칸을 늘리는 비용.
  int breedingExpandCost(int capacity) =>
      _stepCost(breedingExpandJelly, (capacity - 1).clamp(0, 999));

  /// 채집함: 현재 [capacity] 에서 다음 [storageExpandAmount] 칸의 비용.
  ///
  /// 기준은 **기본 50칸**이다 — 거기서 몇 번 늘렸는지로 센다.
  int storageExpandCost(int capacity) => _stepCost(
    storageExpandJelly,
    ((capacity - 50) ~/ storageExpandAmount).clamp(0, 999),
  );
  final int storageExpandJelly;
  final int storageExpandAmount;

  /// 곤충 타격 간격의 기준 SPD. 종 SPD 가 이 값이면 플레이어와 같은 간격이다.
  final double attackSpdReference;

  /// 쓰러진 곤충이 다시 일어나는 데 걸리는 시간(초).
  ///
  /// 짧으면 긴장이 안 생기고, 길면 방치해 둔 사이 삼인방이 통째로 누워
  /// **자기 전에 껐다가 아침에 보니 안 나가 있는** 상황이 된다.
  /// 순항에서는 거의 안 쓰러지고 벽에서만 쓰러지는 값이어야 한다.
  final double petReviveSeconds;

  /// 곤충 타격 간격 상하한(초). 프레임마다 때리거나 영영 안 때리는 걸 막는다.
  final double attackIntervalMin;
  final double attackIntervalMax;

  /// 돌파 최대 티어(마지막 인덱스).
  int get maxTier => tierCaps.length - 1;

  /// 티어의 레벨 상한.
  int levelCap(int tier) => tierCaps[tier.clamp(0, maxTier)];

  int _atOrLast(List<int> xs, int i) =>
      xs.isEmpty ? 0 : xs[i.clamp(0, xs.length - 1)];

  int breakthroughDuration(int tier) =>
      _atOrLast(breakthroughDurationsSec, tier);
  int breakthroughGoldCost(int tier) => _atOrLast(breakthroughGold, tier);
  int breakthroughMatCost(int tier) => _atOrLast(breakthroughMaterial, tier);

  /// 남은 시간 비례 즉시완료 젤리 비용.
  /// 돌파도 산란·부화와 **같은 곡선**을 쓴다(계수 × 남은분^지수).
  /// 정비례로 두면 돌파 시간을 올린 만큼 비용이 수백 젤리로 튄다.
  int breakthroughJelly(Duration remaining) =>
      _instantJelly(remaining, breakthroughJellyPerMinute);

  int incubateDuration(Grade g) => incubateDurationsSec[g] ?? 300;

  /// 등급별 부상 회복 시간(초). 미설정이면 10분.
  int injuryDuration(Grade g) => injuryDurationsSec[g] ?? 600;

  /// 남은 시간 비례 부상 즉시회복 젤리 비용(최소 1).
  int injuryJelly(Duration remaining) =>
      roundJellyCost(remaining.inSeconds / 60 * injuryJellyPerMinute);

  /// 등급별 산란(임신) 시간(초). 미설정이면 20분.
  int breedingDuration(Grade g) => breedingDurationsSec[g] ?? 1200;

  /// 짝짓기에 쓴 **부모가 다시 짝짓기할 수 있게 되기까지**(초).
  ///
  /// 산란 시간의 배수로 잡는다 — 등급 스케일(일반 10분 ~ 전설 160분)이
  /// 그대로 따라와, 값 하나로 전 등급을 조절할 수 있다.
  ///
  /// 왜 필요한가: 부모는 짝짓기 중에도 잠기지 않는다(스냅샷 저장). 그래서
  /// **잘 뽑힌 한 쌍만 만들어 두면 같은 급 자식을 슬롯이 도는 속도만큼 계속
  /// 찍어낼 수 있었다.** 스탯이 무한히 오르는 건 아니지만(사이즈는 종 상한에서
  /// clamp, 포텐셜은 5성이 천장) **희소성이 사라진다** — 천장 개체가 소모품이 된다.
  /// 0 이면 제한 없음(구버전 동작).
  int breedingCooldown(Grade g) =>
      (breedingDuration(g) * breedingCooldownMult).round();

  /// 남은 시간 비례 브리딩 즉시완료 젤리 비용(최소 1).
  int breedingJelly(Duration remaining) =>
      _instantJelly(remaining, breedingJellyPerMinute);

  /// 남은 시간 비례 부화 즉시완료 젤리 비용(최소 1).
  int incubateJelly(Duration remaining) =>
      _instantJelly(remaining, incubateJellyPerMinute);

  /// `계수 x 남은분^지수`. 지수 1.0 이면 예전과 완전히 같다.
  int _instantJelly(Duration remaining, double coef) {
    if (remaining <= Duration.zero) return 0;
    final minutes = remaining.inSeconds / 60;
    return roundJellyCost(coef * math.pow(minutes, instantJellyExponent));
  }

  /// [level] → [level]+1 수련 비용(골드).
  int trainCost(int level) =>
      (trainBaseCost * math.pow(trainCostGrowth, level - 1)).round();

  factory PetConfig.fromJson(Map<String, dynamic> json) {
    Map<Grade, double> grades(String key) => {
      for (final e in (json[key] as Map<String, dynamic>).entries)
        Grade.fromKey(e.key): (e.value as num).toDouble(),
    };
    return PetConfig(
      gradeAttackPct: grades('gradeAttackPct'),
      gradeHpPct: grades('gradeHpPct'),
      stageMult: {
        for (final e in (json['stageMult'] as Map<String, dynamic>).entries)
          LifeStage.fromKey(e.key): (e.value as num).toDouble(),
      },
      stageDurationsSec: {
        for (final e
            in (json['stageDurationsSec'] as Map<String, dynamic>).entries)
          LifeStage.fromKey(e.key): (e.value as num).toInt(),
      },
      potentialScale: (json['potentialScale'] as num?)?.toDouble() ?? 0.06,
      individualGrade: IndividualGradeConfig.fromJson(
        json['individualGrade'] as Map<String, dynamic>?,
      ),
      passiveV2: PassiveV2Config.fromJson(
        json['passiveV2'] as Map<String, dynamic>?,
      ),
      breedOrder: BreedOrderConfig.fromJson(
        json['breedOrder'] as Map<String, dynamic>?,
      ),
      bugRarity: BugRarityConfig.fromJson(
        json['bugRarity'] as Map<String, dynamic>?,
      ),
      enhanceScale: (json['enhanceScale'] as num?)?.toDouble() ?? 0.005,
      maxEquip: (json['maxEquip'] as num?)?.toInt() ?? 3,
      accelerateJelly: (json['accelerateJelly'] as num?)?.toInt() ?? 2,
      synthFodder: (json['synthFodder'] as num?)?.toInt() ?? 3,
      synthMaxPotential: (json['synthMaxPotential'] as num?)?.toInt() ?? 5,
      disassembleJellyBase:
          (json['disassembleJellyBase'] as num?)?.toInt() ?? 0,
      disassembleJellyPerPotential:
          (json['disassembleJellyPerPotential'] as num?)?.toDouble() ?? 1.0,
      levelBonus: (json['levelBonus'] as num?)?.toDouble() ?? 0.06,
      trainBaseCost: (json['trainBaseCost'] as num?)?.toDouble() ?? 200,
      trainCostGrowth: (json['trainCostGrowth'] as num?)?.toDouble() ?? 1.20,
      trainJellyCost: (json['trainJellyCost'] as num?)?.toInt() ?? 3,
      trainJellyLevels: (json['trainJellyLevels'] as num?)?.toInt() ?? 5,
      tierCaps:
          (json['tierCaps'] as List?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [10, 20, 35, 55, 80],
      breakthroughDurationsSec:
          (json['breakthroughDurationsSec'] as List?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [600, 1800, 5400, 14400],
      breakthroughGold:
          (json['breakthroughGold'] as List?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [20000, 60000, 200000, 600000],
      breakthroughMaterial:
          (json['breakthroughMaterial'] as List?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [100, 250, 600, 1500],
      breakthroughJellyPerMinute:
          (json['breakthroughJellyPerMinute'] as num?)?.toDouble() ?? 0.5,
      incubatorSlotsInitial:
          (json['incubatorSlotsInitial'] as num?)?.toInt() ?? 1,
      beginnerHatchCount:
          ((json['beginnerHatch'] as Map?)?['count'] as num?)?.toInt() ?? 0,
      beginnerHatchMaxSec:
          ((json['beginnerHatch'] as Map?)?['maxSec'] as num?)?.toInt() ?? 0,
      incubatorSlotsMax: (json['incubatorSlotsMax'] as num?)?.toInt() ?? 3,
      incubatorExpandJelly:
          (json['incubatorExpandJelly'] as num?)?.toInt() ?? 30,
      incubateAdSkipRatio:
          (json['incubateAdSkipRatio'] as num?)?.toDouble() ?? 0.2,
      incubateJellyPerMinute:
          (json['incubateJellyPerMinute'] as num?)?.toDouble() ?? 0.5,
      instantJellyExponent:
          (json['instantJellyExponent'] as num?)?.toDouble() ?? 1.0,
      incubateDurationsSec: {
        for (final e
            in ((json['incubateDurationsSec'] as Map<String, dynamic>?) ??
                    const {})
                .entries)
          Grade.fromKey(e.key): (e.value as num).toInt(),
      },
      injuryDurationsSec: {
        for (final e
            in ((json['injuryDurationsSec'] as Map<String, dynamic>?) ??
                    const {})
                .entries)
          Grade.fromKey(e.key): (e.value as num).toInt(),
      },
      injuryJellyPerMinute:
          (json['injuryJellyPerMinute'] as num?)?.toDouble() ?? 0.5,
      breedingDurationsSec: {
        for (final e
            in ((json['breedingDurationsSec'] as Map<String, dynamic>?) ??
                    const {})
                .entries)
          Grade.fromKey(e.key): (e.value as num).toInt(),
      },
      breedingJellyPerMinute:
          (json['breedingJellyPerMinute'] as num?)?.toDouble() ?? 0.5,
      breedingSlotsInitial:
          (json['breedingSlotsInitial'] as num?)?.toInt() ?? 1,
      breedingSlotsMax: (json['breedingSlotsMax'] as num?)?.toInt() ?? 3,
      breedingExpandJelly: (json['breedingExpandJelly'] as num?)?.toInt() ?? 40,
      breedingSizeVariancePct:
          (json['breedingSizeVariancePct'] as num?)?.toDouble() ?? 0.08,
      breedingMutationChance:
          (json['breedingMutationChance'] as num?)?.toDouble() ?? 0.05,
      breedingMutationBonusPct:
          (json['breedingMutationBonusPct'] as num?)?.toDouble() ?? 0.15,
      breedingPotUpChance:
          (json['breedingPotUpChance'] as num?)?.toDouble() ?? 0.10,
      breedingPotDownChance:
          (json['breedingPotDownChance'] as num?)?.toDouble() ?? 0.30,
      breedingElementInherit:
          (json['breedingElementInherit'] as num?)?.toDouble() ?? 0,
      variantWildChance: (json['variantWildChance'] as num?)?.toDouble() ?? 0,
      gachaJellyCost: (json['gachaJellyCost'] as num?)?.toInt() ?? 0,
      gachaVariantChance: (json['gachaVariantChance'] as num?)?.toDouble() ?? 0,
      gachaPickupChance: (json['gachaPickupChance'] as num?)?.toDouble() ?? 0,
      gachaEpicPity: (json['gachaEpicPity'] as num?)?.toInt() ?? 0,
      gachaPityGrade:
          Grade.fromKeyOrNull(json['gachaPityGrade'] as String? ?? '') ??
          Grade.legendary,
      gachaPotentialWeights: {
        if (json['gachaPotentialWeights'] is Map)
          for (final e in (json['gachaPotentialWeights'] as Map).entries)
            if (int.tryParse(e.key as String) != null)
              int.parse(e.key as String): (e.value as num).toDouble(),
      },
      gachaWeights: {
        if (json['gachaWeights'] is Map)
          for (final e in (json['gachaWeights'] as Map).entries)
            // 모르는 등급 키는 조용히 버리지 않고 로딩에서 걸리게 두고 싶지만,
            // 구버전 호환이 우선이다 — data_test 가 키 유효성을 잡는다.
            if (Grade.fromKeyOrNull(e.key as String) != null)
              Grade.fromKeyOrNull(e.key as String)!: (e.value as num)
                  .toDouble(),
      },
      variantBreedChance: (json['variantBreedChance'] as num?)?.toDouble() ?? 0,
      variantBreedParentChance:
          (json['variantBreedParentChance'] as num?)?.toDouble() ?? 0,
      breedingTemperamentInherit:
          (json['breedingTemperamentInherit'] as num?)?.toDouble() ?? 0,
      breedingTraitInherit:
          (json['breedingTraitInherit'] as num?)?.toDouble() ?? 0,
      breedingTraitNew: (json['breedingTraitNew'] as num?)?.toDouble() ?? 0,
      breedingCooldownMult:
          (json['breedingCooldownMult'] as num?)?.toDouble() ?? 0,
      traitWeights: _traitMap(json['traitWeights']),
      traitAttackBonus: _traitMap(json['traitAttackBonus']),
      traitHpBonus: _traitMap(json['traitHpBonus']),
      traitBattleScale: (json['traitBattleScale'] as num?)?.toDouble() ?? 0,
      variantAttackBonus: (json['variantAttackBonus'] as num?)?.toDouble() ?? 0,
      variantHpBonus: (json['variantHpBonus'] as num?)?.toDouble() ?? 0,
      variantBattleScale: (json['variantBattleScale'] as num?)?.toDouble() ?? 0,
      disassembleJellyMinPotential:
          (json['disassembleJellyMinPotential'] as num?)?.toInt() ?? 0,
      releaseMaterialByGrade: _gradeIntMap(json['releaseMaterialByGrade']),
      storageSlotsMax: (json['storageSlotsMax'] as num?)?.toInt() ?? 100,
      expandCostGrowth: (json['expandCostGrowth'] as num?)?.toDouble() ?? 1.12,
      expandCostRound: _round(json['expandCostRound']),
      storageExpandJelly: (json['storageExpandJelly'] as num?)?.toInt() ?? 50,
      storageExpandAmount: (json['storageExpandAmount'] as num?)?.toInt() ?? 10,
      attackSpdReference:
          (json['attackSpdReference'] as num?)?.toDouble() ?? 100,
      petReviveSeconds: (json['petReviveSeconds'] as num?)?.toDouble() ?? 12,
      attackIntervalMin:
          (json['attackIntervalMin'] as num?)?.toDouble() ?? 0.25,
      attackIntervalMax: (json['attackIntervalMax'] as num?)?.toDouble() ?? 2.5,
    );
  }

  /// `{"common": 3, ...}` → `{Grade.common: 3}`. 모르는 키는 버린다.
  static Map<Grade, int> _gradeIntMap(Object? raw) {
    if (raw is! Map) return const {};
    final out = <Grade, int>{};
    for (final e in raw.entries) {
      for (final g in Grade.values) {
        if (g.key != e.key) continue;
        final v = e.value;
        if (v is num) out[g] = v.toInt();
      }
    }
    return out;
  }

  /// `{"fierce": 0.3, ...}` → `{BugTrait.fierce: 0.3}`.
  /// 모르는 키는 [BugTrait.none] 으로 떨어지므로 조용히 버린다 — JSON 에
  /// 오타가 있어도 로딩이 통째로 실패하지 않아야 한다.
  static Map<BugTrait, double> _traitMap(Object? raw) {
    if (raw is! Map) return const {};
    final out = <BugTrait, double>{};
    for (final e in raw.entries) {
      final t = BugTrait.fromKey(e.key as String);
      if (t.isNone) continue;
      final v = e.value;
      if (v is num) out[t] = v.toDouble();
    }
    return out;
  }
}

/// 장착 펫이 캐릭터에 주는 최종 배율.
@immutable
class PetBonus {
  const PetBonus({
    required this.attackMult,
    required this.hpMult,
    this.passives = const {},
  });

  /// 등급·포텐셜·사이즈·강화·단계·레벨·특성에서 오는 배율(§2.7).
  final double attackMult;
  final double hpMult;

  /// **종 고유 패시브** 합산(§2.1). 능력치별 가산치.
  ///
  /// ⚠️ [attackMult]/[hpMult] 와 **적용 위치가 다르다.** 배율 둘은 적응형
  /// 몬스터 체력의 기준(§7)에 들어가는 '영구 전력'이고, 패시브는 기준 **밖**
  /// (순수 이득)이다 — 기준에 넣으면 어떤 종을 껴도 결과가 같아져서
  /// 종을 고르는 의미가 통째로 사라진다.
  final Map<UpgradeKind, double> passives;

  static const none = PetBonus(attackMult: 1, hpMult: 1);
}

/// 펫 1마리의 보너스 계산 입력(앱에서 종·개체를 해석해 넘긴다).
typedef PetStat = ({
  Grade grade,
  double sizeMult,
  int potential,
  int enhanceTotal,
  LifeStage stage,
  int level,

  /// 혈통 특성(§2.5). 야생 개체는 [BugTrait.none].
  BugTrait trait,

  /// 이색(§2.1). 보통 개체는 [BugVariant.none].
  BugVariant variant,

  /// 종 고유 패시브(§2.1). 없으면 null.
  SpeciesPassive? passive,

  /// 훈련 배율 — 1 + 찍은 훈련 포인트 × `training.petPerPoint`(훈련 v2, 2026-10-08; 옛 부위 강화·훈련
  /// 단계가 있는 곤충은 옛 식과 max). 호출자가 세이브에서 계산한다(core_save `trainPetMult`).
  double trainMult,

  /// 곤충 희귀도 사냥 배율(`bugRarity.huntMult`, 2026-10-16 — 평균 ≈ 1). 꺼져 있으면 1.
  double rarityMult,
});

/// 야생 알 포텐셜 — 설정이 없으면(로딩 전) 옛 공식. 난수 두 개를 늘 쓴다([PetConfig.wildPotential]).
int wildPotentialOf(PetConfig? cfg, double r1, double r2) =>
    cfg?.wildPotential(r1, r2) ?? (1 + (r1 * r2 * 4).floor()).clamp(1, 5);

/// 개체 + 종 → [PetStat]. **조립을 한 곳에 모은다.**
///
/// 예전엔 화면 6곳이 각자 이 레코드를 손으로 채웠다. 필드를 하나 늘릴 때마다
/// 어느 한 곳을 빠뜨리기 쉽고, 빠뜨리면 "보관함에서 본 보너스와 실제 전투력이
/// 다르다"로 나타난다(수치가 아니라 조립이 틀린 거라 추적이 어렵다).
PetStat petStatOf(
  IndividualBug bug,
  Species species,
  PetConfig cfg,
  DateTime now, {
  double trainMult = 1,
}) => (
  // 개체 등급(2026-10-11): 펫 기여 비율은 **개체 등급**으로 — 꺼져 있으면 종 등급(옛 규칙).
  grade: cfg.individualGrade.enabled ? bug.individualGrade : species.grade,
  sizeMult: bug.statMultiplier(species),
  potential: bug.potential,
  // 훈련 v2(2026-10-08): 부위 강화는 훈련 포인트로 이전됐다 — 펫 기여는 [trainMult]
  // (core_save `trainPetMult` = 1 + 찍은 포인트 × petPerPoint, 옛 투자는 max 로 보존)가 맡는다.
  enhanceTotal: 0,
  stage: effectiveStage(bug.stage, bug.stageSince, now, cfg),
  level: bug.level,
  trait: bug.trait,
  variant: bug.variant,
  passive: passiveOf(bug, species, cfg),
  trainMult: trainMult,
  rarityMult: cfg.bugRarity.huntMultOf(cfg.rarityOf(bug, species)),
);

/// [bug] 의 펫 패시브(종류·크기). 패시브 v2 가 꺼져 있으면 종 패시브 그대로(옛 규칙).
/// 화면·합산이 모두 이 함수를 거친다 — 갈리면 "화면에 본 패시브와 실제 효과가 다르다"가 된다.
SpeciesPassive? passiveOf(IndividualBug bug, Species species, PetConfig cfg) {
  final v2 = cfg.passiveV2;
  if (!v2.enabled) return species.passive;
  final kind = v2.kindOf(bug, species.passive?.statKey);
  if (kind == null) return null;
  // 옛 곤충의 종 패시브 종류가 표에 없으면(데이터 실수) 옛 값 그대로 — 조용히 사라지지 않게.
  if (!v2.kinds.containsKey(kind)) return species.passive;
  return SpeciesPassive(
    statKey: kind,
    value: v2.valueAt(
      kind,
      bug.individualGrade,
      cfg.rarityOf(bug, species),
      bug.passiveRollValue,
    ),
  );
}

/// 펫 1마리가 기여하는 공격/체력 배율(장착 효과 표시·합산 공용).
({double attack, double hp}) petContribution(PetStat p, PetConfig cfg) {
  final scale =
      (1 + p.potential * cfg.potentialScale) *
      p.sizeMult *
      (1 + p.enhanceTotal * cfg.enhanceScale) *
      (cfg.stageMult[p.stage] ?? 1.0) *
      (1 + (p.level - 1) * cfg.levelBonus) *
      p.trainMult *
      p.rarityMult;
  // 혈통 특성은 **곱이 아니라 축별 가산**이다 — 맹렬은 공격만, 강인은 체력만
  // 올려야 "무엇을 노리고 교배했는지"가 수치로 보인다. scale 에 곱해버리면
  // 두 축이 같이 올라 특성끼리 구분이 사라진다.
  final tAtk = 1 + (cfg.traitAttackBonus[p.trait] ?? 0);
  final tHp = 1 + (cfg.traitHpBonus[p.trait] ?? 0);
  // 이색도 특성과 같은 자리에 **가산**으로 붙는다(scale 에 곱하면 두 축이 같이
  // 올라 무엇 때문에 세졌는지 화면에서 구분이 안 된다).
  final vAtk = p.variant == BugVariant.none ? 1.0 : 1 + cfg.variantAttackBonus;
  final vHp = p.variant == BugVariant.none ? 1.0 : 1 + cfg.variantHpBonus;
  return (
    attack: (cfg.gradeAttackPct[p.grade] ?? 0) * scale * tAtk * vAtk,
    hp: (cfg.gradeHpPct[p.grade] ?? 0) * scale * tHp * vHp,
  );
}

/// 장착 펫들의 총 보너스 배율(공격/체력).
/// [share] — 펫 기여 몫에 곱하는 배율(연구 "펫 교감" [researchPetShareMult], 2026-11-12). 종 패시브에는 안 곱한다.
PetBonus computePetBonus(
  Iterable<PetStat> pets,
  PetConfig cfg, {
  double share = 1,
}) {
  var atk = 0.0;
  var hp = 0.0;
  // 종 패시브는 **합산**한다. 같은 종을 둘 끼면 두 배 — 특화 편성이 성립해야
  // "이 종을 모은다"가 전략이 된다.
  final passives = <UpgradeKind, double>{};
  for (final p in pets) {
    final c = petContribution(p, cfg);
    atk += c.attack;
    hp += c.hp;
    final sp = p.passive;
    if (sp == null) continue;
    final kind = UpgradeKind.fromKeyOrNull(sp.statKey);
    // 모르는 키는 조용히 버린다 — JSON 오타로 게임이 죽으면 안 된다.
    // (오타 자체는 `data_test` 의 패시브 키 유효성 검사가 잡는다.)
    if (kind == null) continue;
    passives[kind] = (passives[kind] ?? 0) + sp.value;
  }
  return PetBonus(
    attackMult: 1 + atk * share,
    hpMult: 1 + hp * share,
    passives: passives,
  );
}

/// 종 패시브 가산치를 능력치에 실제로 얹는다.
///
/// **적응형 몬스터 체력(§7)의 기준 밖에서 호출해야 한다** — 장비·버프와 같은
/// 층이다. 기준 안에 넣으면 어떤 종을 껴도 몬스터가 같이 세져서 종을 고르는
/// 의미가 사라진다(= 종 패시브를 넣은 이유 자체가 무너진다).
///
/// **확률(치명확률·회피)만 %p 가산**(+예산)이고, 나머지 배율·계수는 전부 **곱**이다.
/// ⚠️ 보스 피해를 곱으로 바꾼 것(2026-09-22)과 같은 이유로 2026-10-14(사장님 확정) 나머지도 곱으로 바꿨다 —
/// 골드·경험치·곤충 조우·재료·치명 피해는 강화로 기본값 1~2 에서 수 배~수십 배까지 자라서, 가산이면
/// "+35%" 가 후반에 +0.5% 로 묽어졌다(물장군 "보스 피해 +25%" 가 극한에서 +2~3% 이던 것과 같은 꼴).
/// 화면 문구("골드 +35%")도 곱으로 읽힌다.
/// - 방어는 방어 점수를 더하지 않고 **맷집(100 + 방어)을 곱한다**([defenseScaled]) — 받는 피해 ÷ (1 + v).
/// - 체력을 곱하면 **회복도 같이 곱한다** — 회복은 최대 체력의 비율이라, 안 곱하면 체력이 커진 만큼 묽어진다
///   (장비 체력 옵션과 같은 규칙, `applyEquipment`).
CharacterStats applySpeciesPassives(
  CharacterStats s,
  Map<UpgradeKind, double> passives, {

  /// 펫 패시브가 더할 수 있는 치명확률의 상한(예산, RunConfig.critBudgetOther).
  double critBudget = 1.0,

  /// 펫 패시브가 더할 수 있는 회피 확률의 상한(예산, RunConfig.evadeBudgetOther).
  double evadeBudget = 1.0,
}) {
  if (passives.isEmpty) return s;
  double v(UpgradeKind k) => passives[k] ?? 0;
  return CharacterStats(
    // 공격·체력은 **비율**로 얹는다(절대값을 더하면 초반엔 과하고 후반엔 무의미).
    attack: s.attack * (1 + v(UpgradeKind.attack)),
    maxHp: s.maxHp * (1 + v(UpgradeKind.maxHp)),
    attackSpeed: s.attackSpeed * (1 + v(UpgradeKind.attackSpeed)),
    // 회피는 확률이라 치명확률처럼 %p 로 더한다(방아깨비 — 옛 이동속도 패시브 키 그대로).
    evade: s.evade + math.min(v(UpgradeKind.evade), evadeBudget),
    // 배율·계수는 곱(위 주석 — 가산이면 강화로 자란 기본값에 묽어진다). 확률(치명확률)만 %p 가산.
    rewardMultiplier: s.rewardMultiplier * (1 + v(UpgradeKind.reward)),
    critChance: (s.critChance + math.min(v(UpgradeKind.crit), critBudget))
        .clamp(0.0, 1.0),
    critDamage: s.critDamage * (1 + v(UpgradeKind.critDamage)),
    bossDamage: s.bossDamage * (1 + v(UpgradeKind.bossDamage)),
    defense: defenseScaled(s.defense, v(UpgradeKind.defense)),
    // 회복 = 최대 체력 비율 — 체력 배율도 같이 탄다.
    hpRegen:
        s.hpRegen * (1 + v(UpgradeKind.regen)) * (1 + v(UpgradeKind.maxHp)),
    xpMultiplier: s.xpMultiplier * (1 + v(UpgradeKind.xp)),
    bugFind: s.bugFind * (1 + v(UpgradeKind.bugFind)),
    materialFind: s.materialFind * (1 + v(UpgradeKind.materialFind)),
    boostBonus: s.boostBonus + v(UpgradeKind.boost),
  );
}

/// 맷집(`100 + 방어`)을 `1 + up` 배로 늘린 방어력 — 받는 피해가 정확히 `÷ (1 + up)` 이 된다.
///
/// 피격 공식이 `위협 × 100 / (100 + 방어)` 라 어느 단계에서도 같은 뜻이다. 방어 점수를 더하면
/// (예전 `+ up × 100`) 강화로 방어가 수백이 된 후반엔 "+35%" 가 몇 % 로 묽어졌다.
/// 방어 0 에서는 예전 가산과 값이 같다(`100 × (1 + up) − 100 = up × 100`).
double defenseScaled(double defense, double up) {
  if (up <= 0) return defense;
  return (100 + defense) * (1 + up) - 100;
}

/// 저장된 단계·시각으로부터 [now] 기준 **실제 도달 단계**를 계산(경과분 자동 진화).
LifeStage effectiveStage(
  LifeStage stored,
  DateTime? since,
  DateTime now,
  PetConfig cfg,
) {
  // 알은 자동 진화하지 않는다(부화기로만 유충이 됨).
  if (stored == LifeStage.egg) return LifeStage.egg;
  var st = stored;
  var t = since ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
  var guard = 0;
  while (!st.isFinal && guard < 8) {
    final dur = cfg.stageDurationsSec[st] ?? 0;
    final adv = t.add(Duration(seconds: dur));
    if (now.isBefore(adv)) break;
    st = st.next;
    t = adv;
    guard++;
  }
  return st;
}

/// 현재 **실제 단계**에서 다음 단계까지 남은 시간(성충이면 null, 이미 도달했으면 0).
Duration? stageRemaining(
  LifeStage stored,
  DateTime? since,
  DateTime now,
  PetConfig cfg,
) {
  if (stored == LifeStage.egg) return null; // 알은 부화기 수동
  var st = stored;
  var t = since ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
  var guard = 0;
  while (!st.isFinal && guard < 8) {
    final adv = t.add(Duration(seconds: cfg.stageDurationsSec[st] ?? 0));
    if (now.isBefore(adv)) return adv.difference(now);
    st = st.next;
    t = adv;
    guard++;
  }
  return st.isFinal ? null : Duration.zero;
}
