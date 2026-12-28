import 'dart:math';

import 'package:meta/meta.dart';

import 'enums.dart';
import 'game_rules.dart';
import 'part_levels.dart';
import 'size_roll.dart';
import 'species.dart';
import 'stats.dart';

/// 채집·브리딩으로 얻은 **개체**. 종(Species) × 개체 변수 (§2.1).
///
/// 종 정보는 [speciesId] 로만 참조한다(모델은 종 테이블을 들고 있지 않음).
/// 유효 스탯 계산 등 종이 필요한 연산은 [Species] 를 인자로 받는다.
@immutable
class IndividualBug {
  const IndividualBug({
    required this.id,
    required this.speciesId,
    required this.sizeMm,
    required this.potential,
    required this.temperament,
    required this.sex,
    this.enhancement = PartLevels.zero,
    this.stage = LifeStage.adult,
    this.stageSince,
    this.level = 1,
    this.breakthroughTier = 0,
    this.breakthroughEndsAt,
    this.trait = BugTrait.none,
    this.variant = BugVariant.none,
    this.synthUps = 0,
    this.rolls,
    this.fromGacha = false,
    this.newGen = false,
    this.legacySynthUps,
    this.passiveV2 = false,
    this.passiveRoll,
    this.passiveFreeUsed = 0,
    this.rarity,
    this.rarityWorth = 0,
    this.gradeWorth = 0,
    this.legacyRollUps = 0,
    this.bred = false,
    Element? element,
  }) : _element = element;

  /// id 기반 안정 배정(기존 개체·미지정 시). 롤 시엔 랜덤 주입.
  static Element _elementFor(String id) =>
      Element.values[id.hashCode.abs() % Element.values.length];

  /// 개체 고유 id (앱 레이어에서 생성해 주입).
  final String id;

  /// 소속 종 id.
  final String speciesId;

  /// 롤된 사이즈(mm).
  final double sizeMm;

  /// 포텐셜 성 (1~5). 강화 상한 = potential × 10.
  final int potential;

  /// 기질 (전투 AI 성향).
  final Temperament temperament;

  /// 성별.
  final Sex sex;

  /// 부위 강화 레벨.
  final PartLevels enhancement;

  /// 생애주기 단계 (§2.5). 새로 잡으면 알로 시작.
  final LifeStage stage;

  /// 현재 단계 진입 UTC 시각 (진화 타이머 기준). null=아주 오래전(즉시 진화 가능).
  final DateTime? stageSince;

  /// 성충 수련 레벨(1~). 펫 보너스에 곱해진다.
  final int level;

  /// 돌파 티어(0~). 티어가 높을수록 레벨 상한이 커진다.
  final int breakthroughTier;

  /// 돌파 진행 종료 UTC 시각(진행 중이면 non-null). 도달 후 수령하면 티어 상승.
  final DateTime? breakthroughEndsAt;

  /// 혈통 특성 (§2.5) — 짝짓기 자식만 가진다. 야생 롤은 항상 [BugTrait.none].
  final BugTrait trait;

  /// 이색(무지개·알비노) — 순수 외형. 스탯을 붙이지 않는 이유는 [BugVariant].
  final BugVariant variant;

  /// **합성으로 오른 포텐셜 단계 수**(2026-09-30). 분해 젤리는 획득 시점 포텐셜
  /// ([bornPotential])로 판정한다 — 합성으로 5성을 무한히 만들어 분해하면 젤리가 무한히 나왔다.
  /// 이 필드가 생기기 전 개체는 0(= 기존 5성은 젤리 유지, 사장님 확정).
  final int synthUps;

  /// 능력치 롤([StatRoll] 순서, 0~100 · 50 = 가운데). null = **id 로 정해지는 처음 롤**([initialRollsOf]).
  ///
  /// 공용 rng 를 쓰지 않고 id 로 정한다 — 롤 소비 순서(짝짓기 슬롯·방치 드롭)를 건드리지 않고,
  /// 기존 개체도 같은 함수로 롤을 받고, 서버가 처음 롤을 다시 계산할 수 있다.
  /// 등급 올리기로 롤이 좋아진 개체만 값을 싣는다(세이브 크기).
  final List<int>? rolls;

  /// 알 뽑기에서 나온 개체 — 정수로 바꿀 때 종 희귀도 가치를 받지 않는다(설계 확정 2026-10-11).
  final bool fromGacha;

  /// 개체 등급이 **켜진 뒤 생긴** 곤충(2026-10-12 사장님 확정, JSON `ng`) — 정수 가치가 새 등급 누적으로 매겨진다.
  /// 없으면 업데이트 전 곤충(들인 마릿수만큼, `IndividualGradeConfig.essenceOf`). 서버는 저장본에 없던 **새 id** 에만 허용한다.
  final bool newGen;

  /// 업데이트 전 곤충이 **처음 새 규칙으로 등급을 올릴 때** 그때까지의 옛 합성 단계(JSON `ls`). null = 아직 안 올림.
  /// 옛 합성 단계와 새 등급 올리기 단계를 가른다 — 정수 가치가 서로 달라서다(무한 증식 방지 불변식).
  final int? legacySynthUps;

  /// 패시브 v2(2026-10-14 사장님 확정, JSON `p2`) — 1.0.21 뒤에 생긴 곤충은 펫 패시브 **종류가 개체마다**
  /// (id 로 정해지는 [passivePickOf]) 다르다. 없으면 업데이트 전 곤충 — 종류는 그 종의 패시브 그대로.
  /// 서버는 저장본에 없던 **새 id** 에만 허용한다([newGen] 과 같은 이유 — 옛 곤충을 바꿔 종류를 고르지 못하게).
  final bool passiveV2;

  /// 패시브 크기 롤(0~100, JSON `pr`) — 재굴림한 개체만 싣는다. 없으면 id 로 정해지는 [initialPassiveRollOf].
  final int? passiveRoll;

  /// 업데이트 전 곤충의 **무료 패시브 재굴림**을 몇 번 썼나(JSON `pfu`, 2026-10-14 사장님 확정 — 1.0.21 에서
  /// 옛 곤충 패시브가 대부분 낮아져 곤충마다 무료 재굴림 `passiveV2.legacyFreeRerolls`(5)번). 0 이면 싣지 않는다.
  final int passiveFreeUsed;

  /// 곤충 희귀도(2026-10-16 사장님 확정, 1.0.22, JSON `ry`, `docs/design_bug_rarity.md`) — 종이 아니라 **곤충마다**.
  /// null = id 로 정해지는 롤([rarityRollOf] → 설정의 확률 표, core_run `BugRarityConfig.rarityOf`).
  /// 업데이트 전 곤충도 같은 함수로 새로 굴려진다(사장님 확정 C안). 값은 천장·뽑기처럼 **정해서 줄 때만** 싣는다.
  /// 서버는 저장본에 없던 **새 id** 에만 허용한다([newGen] 과 같은 이유).
  final Grade? rarity;

  /// 곤충 양분 게이지(2026-11-09 사장님 확정, JSON `rw`) — 지금 희귀도 위로 **다음 희귀도까지 모은 양분**.
  /// 같은 종 곤충을 먹이면 그 곤충의 가치(core_run `BugRarityConfig.worth`, 낮은 희귀도일수록 적다)만큼 찬다.
  /// 곤충의 총 가치 = 희귀도 가치 + 이 값. 0 이면 싣지 않는다. 새 id 에는 서버가 허용하지 않는다.
  final int rarityWorth;

  /// 등급 양분(2026-11-09 사장님 확정 — 정수를 먹이기에 흡수, JSON `gw`). 같은 종 곤충을 먹이면 그 곤충의 정수 가치만큼
  /// 이 곤충에 쌓이고, 등급 올리기·패시브 재굴림이 옛 정수(종 통) 다음으로 여기서 꺼내 쓴다. 0 이면 싣지 않는다.
  final int gradeWorth;

  /// 업데이트 전 곤충의 **놓친 능력치 굴리기**를 몇 번 썼나(JSON `lru`, 2026-10-16 사장님 확정 — 1.0.22).
  /// 옛 규칙으로 등급이 오른 곤충은 등급 올리기의 롤 굴리기를 한 번도 못 받아 평균 50점에 머물렀다(문의).
  /// 놓친 횟수(core_save `legacyMissedRolls`)만큼 무료로 굴린다. 서버는 줄지 않게 지킨다. 0 이면 싣지 않는다.
  final int legacyRollUps;

  /// 짝짓기로 낳은 곤충(2026-12-28, JSON `bd`) — 짝짓기 주문은 이런 곤충만 받는다. 그 전에 낳은 곤충은 혈통 특성으로만 알 수 있다.
  final bool bred;

  /// id 로 정해지는 희귀도 롤(0 이상 1 미만) — 다른 롤과 겹치지 않는 씨앗.
  static double rarityRollOf(String id) =>
      Random(_fnv(id) ^ 0x2545f491).nextDouble();

  /// 지금 패시브 크기 롤(저장값 또는 처음 롤).
  int get passiveRollValue => passiveRoll ?? initialPassiveRollOf(id);

  static int _fnv(String id) {
    var h = 0x811c9dc5;
    for (final c in id.codeUnits) {
      h ^= c;
      h = (h * 0x01000193) & 0xffffffff;
    }
    return h;
  }

  /// id 로 정해지는 처음 패시브 크기 롤(0~100) — 능력치 롤과 다른 씨앗.
  static int initialPassiveRollOf(String id) =>
      Random(_fnv(id) ^ 0x5bd1e995).nextInt(101);

  /// id 로 정해지는 패시브 종류 자리(0 ~ [n]−1) — 목록은 데이터(`pets.json → passiveV2.kinds`)가 정한다.
  static int passivePickOf(String id, int n) =>
      n <= 0 ? 0 : Random(_fnv(id) ^ 0x27d4eb2d).nextInt(n);

  /// 지금 능력치 롤(저장값 또는 처음 롤).
  List<int> get statRolls => rolls ?? initialRollsOf(id);

  /// 개체 등급(= 포텐셜 1~5 → 일반~전설).
  Grade get individualGrade =>
      Grade.values[(potential - 1).clamp(0, Grade.values.length - 1)];

  /// id 로 정해지는 처음 롤 — 플랫폼·버전이 바뀌어도 같아야 해서 [String.hashCode] 대신 FNV-1a.
  static List<int> initialRollsOf(String id) {
    final rng = Random(_fnv(id));
    return [for (var i = 0; i < StatRoll.values.length; i++) rng.nextInt(101)];
  }

  /// 획득 시점 포텐셜(합성으로 오른 몫을 뺀 값).
  int get bornPotential => potential - synthUps;

  final Element? _element;

  /// 오행 속성(전투 상성). 개체마다 랜덤(미지정 개체는 id 기반 안정 배정).
  Element get element => _element ?? _elementFor(id);

  /// 강화 상한 레벨 (§2.1).
  int get maxLevel => potential * kLevelsPerPotential;

  /// 이 개체가 **정상 플레이로 만들어질 수 있는 값인지** 검사한다.
  ///
  /// 위반이 없으면 null, 있으면 짧은 사유 코드(로그·에러 응답용).
  ///
  /// 서버 PvP 편성 검증이 쓴다 — 드롭 롤이 기기 권위라 세이브 편집으로
  /// 5성 만렙 전설을 위조할 수 있는데, 소유 여부만 보면 그 곤충으로 트로피를
  /// 쌓아 **랭킹이 오염**된다. 위조 자체는 못 막아도 *효과*는 여기서 막는다.
  ///
  /// ⚠️ 생성자 `assert` 는 릴리스에서 **꺼진다** — 서버 컨테이너는 릴리스로
  /// 돌므로 assert 를 믿으면 안 되고, 반드시 이 함수로 검사해야 한다.
  ///
  /// [levelCap] 은 **이 개체의 돌파 티어**에 해당하는 수련 상한
  /// (`PetConfig.levelCap(breakthroughTier)`), [maxBreakthroughTier] 는
  /// 설정의 최대 티어. core_models 는 core_run 을 모르므로 값으로 받는다.
  String? integrityError(
    Species species, {
    required int levelCap,
    required int maxBreakthroughTier,
  }) {
    // ⚠️ NaN 은 모든 비교가 false 라 범위 검사를 **통과해 버린다** — 먼저 거른다.
    if (!sizeMm.isFinite) return 'size_not_finite';
    // 롤·브리딩 모두 종 범위로 clamp 하므로 범위 밖 = 위조다.
    // 부동소수 저장/파싱 오차만 허용한다.
    // 성별 범위(2026-10-24 §12 암수).
    final range = species.sizeRangeFor(sex);
    if (sizeMm < range.min - 0.001 || sizeMm > range.max + 0.001) {
      return 'size_out_of_range';
    }
    if (potential < kPotentialMin || potential > kPotentialMax) {
      return 'potential_out_of_range';
    }
    for (final part in BugPart.values) {
      if (enhancement.levelOf(part) < 0) return 'enhance_negative';
    }
    if (enhancement.total > maxLevel) return 'enhance_over_cap';
    if (breakthroughTier < 0 || breakthroughTier > maxBreakthroughTier) {
      return 'breakthrough_out_of_range';
    }
    if (level < 1 || level > levelCap) return 'level_over_cap';
    return null;
  }

  /// 이 개체의 사이즈에 대응하는 스탯 배율 (종 사이즈 범위 기준).
  /// 성별 범위(2026-10-24 §12 암수) 안에서의 위치로 잰다.
  double statMultiplier(Species species) {
    final r = species.sizeRangeFor(sex);
    return sizeToStatMultiplier(sizeMm, r.min, r.max);
  }

  /// 사이즈 배율만 적용한 유효 기본 스탯 (강화 미적용).
  Stats baseEffectiveStats(Species species) =>
      species.baseStats.scaled(statMultiplier(species));

  /// 채집/조우 시 개체 하나를 롤한다.
  ///
  /// - 사이즈: 종 범위 내 정규분포 (§2.1)
  /// - 기질/성별: 미지정 시 균등 롤 (기질 5종 균등, 성별 50/50)
  /// - [potential]: 출현 테이블이 정하는 값이라 **필수 주입** (밸런스를 모델에 박지 않음)
  ///
  /// 결정론: 같은 [rng] 상태 + 같은 인자 → 같은 개체.
  factory IndividualBug.roll({
    required String id,
    required Species species,
    required Random rng,
    required int potential,
    Temperament? temperament,
    Sex? sex,
    double variantChance = 0,
  }) {
    assert(
      potential >= kPotentialMin && potential <= kPotentialMax,
      'potential must be in [$kPotentialMin, $kPotentialMax], got $potential',
    );
    final maleSize = rollSizeMm(rng, species.sizeMinMm, species.sizeMaxMm);
    final temp =
        temperament ??
        Temperament.values[rng.nextInt(Temperament.values.length)];
    final resolvedSex = sex ?? (rng.nextBool() ? Sex.male : Sex.female);
    final element = Element.values[rng.nextInt(Element.values.length)];
    // 성별 범위(2026-10-24 §12 암수): 수컷 범위로 굴린 뒤 성별이 정해지면 난수 없이 옮긴다.
    final size = species.remapFromMale(maleSize, resolvedSex);
    // 이색 롤은 **맨 마지막** — 앞의 rng 소비 순서를 바꾸면 같은 seed 의
    // 기존 롤 결과가 달라진다(breed 와 같은 규칙).
    return IndividualBug(
      id: id,
      speciesId: species.id,
      sizeMm: size,
      potential: potential,
      temperament: temp,
      sex: resolvedSex,
      element: element,
      variant: _rollVariant(rng, variantChance),
      // 난수를 쓰지 않는다(종류·크기는 id 로) — 기존 롤 순서 그대로.
      passiveV2: true,
    );
  }

  /// 이색 롤. 걸리면 무지개/알비노를 절반씩.
  static BugVariant _rollVariant(Random rng, double chance) {
    if (chance <= 0 || rng.nextDouble() >= chance) return BugVariant.none;
    return rng.nextBool() ? BugVariant.rainbow : BugVariant.albino;
  }

  /// 브리딩(§2.5)으로 자식 개체(**알**)를 롤한다.
  ///
  /// - 사이즈: **부모 평균 ± 변이**(정규분포), [mutationChance] 확률로 돌연변이 보너스,
  ///   최종적으로 종 범위로 clamp.
  /// - 포텐셜: 부모 중 **높은 쪽**을 기준으로 상속 — [potUpChance] 상승(+1) /
  ///   [potDownChance] 하락(−1) / 나머지 유지. [kPotentialMin]~[kPotentialMax] clamp.
  /// - **오행·기질: 부모에게서 상속**([elementInheritChance]/[temperamentInheritChance]).
  /// - **혈통 특성**: 부모 특성을 상속하거나 새로 얻는다([traitWeights] 참조).
  /// - 성별: 균등 랜덤. 생애주기: **알**.
  ///
  /// ## 오행·기질을 상속시키는 이유 (2026-08-15 개편)
  /// 예전엔 둘 다 **균등 재추첨**이라, 짝짓기 자식이 야생 드롭과 구분되지 않았다.
  /// 오행 상생 순서가 편성 전략의 핵심(§2.3)인데 원하는 속성을 노릴 수단이
  /// 없어서, 짝짓기를 돌릴 이유 자체가 없었다. 부모에게서 물려받게 하면
  /// **같은 오행 부모를 모아 계통을 만든다**는 목표가 생긴다.
  ///
  /// 계수는 밸런스라 **인자로 주입**(모델에 상수 박지 않음). 결정론: 같은 [rng]+인자 → 같은 자식.
  ///
  /// ⚠️ rng 소비 순서를 바꾸면 **같은 seed 의 기존 브리딩 슬롯 결과가 달라진다**.
  /// 새 롤은 반드시 기존 롤 **뒤에** 붙인다(사이즈 → 포텐셜 → 오행 → 기질 → 특성 → 성별).
  factory IndividualBug.breed({
    required String id,
    required Species species,
    required Random rng,
    required double parentAvgSizeMm,
    required int motherPotential,
    required int fatherPotential,
    required double sizeVariancePct,
    required double mutationChance,
    required double mutationBonusPct,
    required double potUpChance,
    required double potDownChance,
    Element? motherElement,
    Element? fatherElement,
    Temperament? motherTemperament,
    Temperament? fatherTemperament,
    BugTrait motherTrait = BugTrait.none,
    BugTrait fatherTrait = BugTrait.none,
    double elementInheritChance = 0,
    double temperamentInheritChance = 0,
    double traitInheritChance = 0,
    double traitNewChance = 0,
    Map<BugTrait, double> traitWeights = const {},
    double variantChance = 0,
    List<double>? childPotentialWeights,
  }) {
    var size = parentAvgSizeMm * (1 + nextGaussian(rng) * sizeVariancePct);
    if (rng.nextDouble() < mutationChance) size *= (1 + mutationBonusPct);
    size = size.clamp(species.sizeMinMm, species.sizeMaxMm).toDouble();

    final basePot = motherPotential > fatherPotential
        ? motherPotential
        : fatherPotential;
    final r = rng.nextDouble();
    var pot = basePot;
    if (r < potUpChance) {
      pot = basePot + 1;
    } else if (r < potUpChance + potDownChance) {
      pot = basePot - 1;
    }
    pot = pot.clamp(kPotentialMin, kPotentialMax);
    // 개체 등급 개편(2026-10-11): 자식 등급은 **주운 알과 같은 확률** — 부모 등급을 물려주면
    // 오른 개체가 높은 등급 알을 낳아 정수가 폭증한다(시뮬 3.7일 → 27일). 같은 r 을 쓴다(rng 소비 그대로).
    if (childPotentialWeights != null && childPotentialWeights.isNotEmpty) {
      final total = childPotentialWeights.fold<double>(0, (a, b) => a + b);
      var acc = 0.0;
      pot = childPotentialWeights.length;
      for (var i = 0; i < childPotentialWeights.length; i++) {
        acc += childPotentialWeights[i] / total;
        if (r < acc) {
          pot = i + 1;
          break;
        }
      }
      pot = pot.clamp(kPotentialMin, kPotentialMax);
    }

    // 부모 값이 하나라도 없으면(구버전 슬롯) 상속을 건너뛰고 예전처럼 랜덤 —
    // 이미 돌고 있던 짝짓기가 수령 시점에 터지지 않게 한다.
    final element = _inherit<Element>(
      rng,
      motherElement,
      fatherElement,
      elementInheritChance,
      Element.values,
    );
    final temperament = _inherit<Temperament>(
      rng,
      motherTemperament,
      fatherTemperament,
      temperamentInheritChance,
      Temperament.values,
    );
    final trait = _rollTrait(
      rng,
      motherTrait,
      fatherTrait,
      traitInheritChance,
      traitNewChance,
      traitWeights,
    );

    final sex = rng.nextBool() ? Sex.male : Sex.female;
    // 성별 범위(2026-10-24 §12 암수): 수컷 범위로 clamp 한 크기를 성별이 정해진 뒤 옮긴다(난수 없음).
    size = species.remapFromMale(size, sex);
    // ⚠️ 이색 롤은 기존 롤(사이즈→포텐셜→오행→기질→특성→성별) **뒤에** 붙는다 —
    // 순서를 바꾸면 돌고 있던 슬롯의 결과가 달라진다.
    final variant = _rollVariant(rng, variantChance);
    return IndividualBug(
      id: id,
      speciesId: species.id,
      sizeMm: size,
      potential: pot,
      temperament: temperament,
      sex: sex,
      element: element,
      trait: trait,
      stage: LifeStage.egg,
      variant: variant,
      passiveV2: true,
      bred: true,
    );
  }

  /// 자식이 부모 값을 가질 확률(높은 순) — 짝짓기 확인 창의 "자식 예상". [_inherit] 와 같은 규칙이다(테스트가 굴려서 맞춰 본다).
  static Map<T, double> inheritOdds<T>(
    T mother,
    T father,
    double chance,
    int n,
  ) {
    if (mother == father) {
      return {mother: chance > 0 ? 1 : 1 / n};
    }
    final each = chance / 2 + (1 - chance) / n;
    return {mother: each, father: each};
  }

  /// 자식이 부모의 혈통 특성을 물려받을 확률([_rollTrait] 와 같은 규칙). 부모가 둘 다 없으면 빈 맵.
  static Map<BugTrait, double> traitOdds(
    BugTrait mother,
    BugTrait father,
    double chance,
  ) {
    final parents = {if (!mother.isNone) mother, if (!father.isNone) father};
    if (parents.isEmpty) return const {};
    if (mother == father) return {mother: chance > 0 ? 1 : 0};
    return {for (final t in parents) t: chance / parents.length};
  }

  /// 부모 둘 중 하나에게서 물려받거나([chance]), 실패하면 [all] 중 균등 랜덤.
  ///
  /// **부모가 같은 값이면 그 값이 확정**이다(둘 중 무엇을 고르든 같으므로).
  /// 이게 계통 육성의 핵심 — 같은 오행 부모를 모으면 자식도 그 오행이 된다.
  static T _inherit<T>(
    Random rng,
    T? mother,
    T? father,
    double chance,
    List<T> all,
  ) {
    // rng 소비 횟수를 분기마다 다르게 하면 결정론이 깨지기 쉬우므로
    // **항상 두 번** 뽑고(상속 판정 + 선택) 쓰지 않는 쪽만 버린다.
    final roll = rng.nextDouble();
    final pick = rng.nextDouble();
    if (mother != null && father != null && chance > 0) {
      // 같은 값이면 확정(2026-12-27 — 화면·가이드는 "반드시"라는데 확률을 굴려 오행 84% · 기질 72% 였다).
      if (mother == father) return mother;
      if (roll < chance) return pick < 0.5 ? mother : father;
    }
    return all[(pick * all.length).floor().clamp(0, all.length - 1)];
  }

  /// 혈통 특성 롤.
  ///
  /// 1. 부모 중 특성 보유자가 있으면 [inheritChance] 로 물려받는다
  ///    (둘 다 있고 같으면 그 특성 확정, 다르면 50/50).
  /// 2. 상속에 실패했고 부모가 특성이 없으면 [newChance] 로 새 특성이 열린다
  ///    — 1세대에서도 특성이 나올 수 있어야 시작할 동기가 생긴다.
  /// 3. 그 외에는 [BugTrait.none].
  static BugTrait _rollTrait(
    Random rng,
    BugTrait mother,
    BugTrait father,
    double inheritChance,
    double newChance,
    Map<BugTrait, double> weights,
  ) {
    final roll = rng.nextDouble();
    final pick = rng.nextDouble();
    final parents = [if (!mother.isNone) mother, if (!father.isNone) father];
    if (parents.length == 2 && mother == father && inheritChance > 0) {
      return mother; // 둘 다 같은 특성이면 확정(2026-12-27, [_inherit] 와 같은 이유 — 55% 였다)
    }
    if (parents.isNotEmpty) {
      if (roll >= inheritChance) return BugTrait.none;
      return parents[(pick * parents.length).floor().clamp(
        0,
        parents.length - 1,
      )];
    }
    if (roll >= newChance) return BugTrait.none;
    return _weightedTrait(pick, weights);
  }

  /// [t] (0~1) 위치로 가중 추첨. 가중치가 비어 있으면 특성 없음.
  static BugTrait _weightedTrait(double t, Map<BugTrait, double> weights) {
    var total = 0.0;
    for (final e in weights.entries) {
      if (e.key.isNone || e.value <= 0) continue;
      total += e.value;
    }
    if (total <= 0) return BugTrait.none;
    var acc = 0.0;
    final target = t * total;
    for (final e in weights.entries) {
      if (e.key.isNone || e.value <= 0) continue;
      acc += e.value;
      if (target < acc) return e.key;
    }
    return BugTrait.none;
  }

  IndividualBug copyWith({
    String? id,
    String? speciesId,
    double? sizeMm,
    int? potential,
    Temperament? temperament,
    Sex? sex,
    PartLevels? enhancement,
    LifeStage? stage,
    DateTime? stageSince,
    int? level,
    int? breakthroughTier,
    DateTime? breakthroughEndsAt,
    bool clearBreakthrough = false,
    BugTrait? trait,
    BugVariant? variant,
    int? synthUps,
    List<int>? rolls,
    bool? fromGacha,
    bool? newGen,
    int? legacySynthUps,
    bool? passiveV2,
    int? passiveRoll,
    int? passiveFreeUsed,
    Grade? rarity,
    int? rarityWorth,
    int? gradeWorth,
    int? legacyRollUps,
    bool? bred,
    Element? element,
  }) => IndividualBug(
    id: id ?? this.id,
    speciesId: speciesId ?? this.speciesId,
    sizeMm: sizeMm ?? this.sizeMm,
    potential: potential ?? this.potential,
    temperament: temperament ?? this.temperament,
    sex: sex ?? this.sex,
    enhancement: enhancement ?? this.enhancement,
    stage: stage ?? this.stage,
    stageSince: stageSince ?? this.stageSince,
    level: level ?? this.level,
    breakthroughTier: breakthroughTier ?? this.breakthroughTier,
    breakthroughEndsAt: clearBreakthrough
        ? null
        : (breakthroughEndsAt ?? this.breakthroughEndsAt),
    trait: trait ?? this.trait,
    variant: variant ?? this.variant,
    synthUps: synthUps ?? this.synthUps,
    rolls: rolls ?? this.rolls,
    fromGacha: fromGacha ?? this.fromGacha,
    newGen: newGen ?? this.newGen,
    legacySynthUps: legacySynthUps ?? this.legacySynthUps,
    passiveV2: passiveV2 ?? this.passiveV2,
    passiveRoll: passiveRoll ?? this.passiveRoll,
    passiveFreeUsed: passiveFreeUsed ?? this.passiveFreeUsed,
    rarity: rarity ?? this.rarity,
    rarityWorth: rarityWorth ?? this.rarityWorth,
    gradeWorth: gradeWorth ?? this.gradeWorth,
    legacyRollUps: legacyRollUps ?? this.legacyRollUps,
    bred: bred ?? this.bred,
    element: element ?? this.element,
  );

  factory IndividualBug.fromJson(Map<String, dynamic> json) => IndividualBug(
    id: json['id'] as String,
    speciesId: json['speciesId'] as String,
    sizeMm: (json['sizeMm'] as num).toDouble(),
    potential: (json['potential'] as num).toInt(),
    // 모르는 기질·성별·오행 키는 **던지지 않고 기본값으로 떨어뜨린다** —
    // 신버전이 값을 추가해도 구버전 앱이 세이브를 통째로 못 읽으면 안 된다
    // (BugTrait·LifeStage 가 이미 쓰던 방식을 나머지에도 맞췄다).
    temperament:
        Temperament.fromKeyOrNull(json['temperament'] as String? ?? '') ??
        Temperament.steadfast,
    sex: Sex.fromKeyOrNull(json['sex'] as String? ?? '') ?? Sex.male,
    enhancement: json['enhancement'] == null
        ? PartLevels.zero
        : PartLevels.fromJson(json['enhancement'] as Map<String, dynamic>),
    stage: json['stage'] == null
        ? LifeStage.adult
        : LifeStage.fromKey(json['stage'] as String),
    stageSince: json['stageSince'] == null
        ? null
        : DateTime.parse(json['stageSince'] as String).toUtc(),
    level: (json['level'] as num?)?.toInt() ?? 1,
    breakthroughTier: (json['breakthroughTier'] as num?)?.toInt() ?? 0,
    breakthroughEndsAt: json['breakthroughEndsAt'] == null
        ? null
        : DateTime.parse(json['breakthroughEndsAt'] as String).toUtc(),
    // 모르는 특성 키는 none 으로 떨어진다(BugTrait.fromKey) — 신규 특성이
    // 추가돼도 구버전 앱이 세이브를 통째로 못 읽는 일이 없어야 한다.
    trait: json['trait'] == null
        ? BugTrait.none
        : BugTrait.fromKey(json['trait'] as String),
    // 이색도 모르는 키는 none(구버전 호환). 없는 키 = 평범한 개체(대다수).
    variant: json['variant'] == null
        ? BugVariant.none
        : BugVariant.fromKey(json['variant'] as String),
    synthUps: (json['su'] as num?)?.toInt() ?? 0,
    // 숫자가 아닌 칸이 섞이면 롤을 통째로 버린다(처음 롤로) — 모르는 값은 던지지 않고 무시한다.
    rolls: json['rl'] is List && (json['rl'] as List).every((v) => v is num)
        ? [
            for (final v in json['rl'] as List)
              ((v as num).toInt()).clamp(0, 100),
          ]
        : null,
    fromGacha: json['gc'] == true,
    newGen: json['ng'] == true,
    legacySynthUps: json['ls'] is num ? (json['ls'] as num).toInt() : null,
    passiveV2: json['p2'] == true,
    passiveRoll: json['pr'] is num
        ? ((json['pr'] as num).toInt()).clamp(0, 100)
        : null,
    passiveFreeUsed: json['pfu'] is num
        ? ((json['pfu'] as num).toInt()).clamp(0, 999)
        : 0,
    // 모르는 키는 null(= id 롤) — 던지지 않는다.
    rarity: json['ry'] is String
        ? Grade.fromKeyOrNull(json['ry'] as String)
        : null,
    rarityWorth: json['rw'] is num
        ? ((json['rw'] as num).toInt()).clamp(0, 1 << 30)
        : 0,
    gradeWorth: json['gw'] is num
        ? ((json['gw'] as num).toInt()).clamp(0, 1 << 30)
        : 0,
    bred: json['bd'] == true,
    legacyRollUps: json['lru'] is num
        ? ((json['lru'] as num).toInt()).clamp(0, 99)
        : 0,
    element: json['element'] == null
        ? null
        : Element.fromKeyOrNull(json['element'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'speciesId': speciesId,
    'sizeMm': sizeMm,
    'potential': potential,
    'temperament': temperament.key,
    'sex': sex.key,
    'enhancement': enhancement.toJson(),
    'stage': stage.key,
    if (stageSince != null) 'stageSince': stageSince!.toUtc().toIso8601String(),
    'level': level,
    'breakthroughTier': breakthroughTier,
    if (breakthroughEndsAt != null)
      'breakthroughEndsAt': breakthroughEndsAt!.toUtc().toIso8601String(),
    // 특성 없는 개체(야생 = 대다수)는 키를 아예 싣지 않는다 — 세이브 크기가
    // 곧 업로드 비용이라, 곤충 100마리 × 상시 필드는 그냥 낭비다(§3).
    if (trait != BugTrait.none) 'trait': trait.key,
    // 이색 아닌 개체(대다수)는 키를 싣지 않는다 — trait 와 같은 이유(§3).
    if (variant != BugVariant.none) 'variant': variant.key,
    // 합성 안 한 개체(대다수)는 키를 싣지 않는다 — 세이브 크기(§3). 짧은 키.
    if (synthUps > 0) 'su': synthUps,
    // 등급 올리기로 좋아진 롤만(처음 롤은 id 로 다시 계산한다) · 뽑기 출신만 — 세이브 크기(§3).
    if (rolls != null) 'rl': rolls,
    if (fromGacha) 'gc': true,
    if (newGen) 'ng': true,
    // 0 이어도 싣는다 — null(아직 새 규칙으로 안 올림)과 갈라야 한다.
    if (legacySynthUps != null) 'ls': legacySynthUps,
    if (passiveV2) 'p2': true,
    if (passiveRoll != null) 'pr': passiveRoll,
    if (passiveFreeUsed > 0) 'pfu': passiveFreeUsed,
    // 정해서 준 희귀도만(대다수는 id 롤) — 세이브 크기(§3).
    if (rarity != null) 'ry': rarity!.key,
    if (rarityWorth > 0) 'rw': rarityWorth,
    if (gradeWorth > 0) 'gw': gradeWorth,
    if (legacyRollUps > 0) 'lru': legacyRollUps,
    if (bred) 'bd': true,
    'element': element.key,
  };

  @override
  bool operator ==(Object other) => other is IndividualBug && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'IndividualBug($id, $speciesId, ${sizeMm.toStringAsFixed(1)}mm, '
      'P$potential, ${temperament.key}, ${sex.key})';
}
