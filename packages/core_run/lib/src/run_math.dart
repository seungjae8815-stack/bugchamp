import 'dart:math' as math;

import 'package:core_models/core_models.dart'
    show
        kMaxOfflineAccrual,
        kMaxMonsterHp,
        Species,
        Grade,
        IndividualBug,
        clampCurrency,
        MaterialKind,
        kMaxCurrency;
import 'package:meta/meta.dart';

import 'character_stats.dart';
import 'enums.dart';
import 'monster_config.dart';
import 'bug_rarity_config.dart';
import 'pet_config.dart';
import 'run_config.dart';

/// v2 런의 **순수 결정론 수식**. 실시간 루프(앱)는 이 함수들만 호출한다.
///
/// [depth] = 진행 깊이(0-based). 지역1에서는 depth = stageNumber - 1.

/// 치명확률 상한을 씌우고, **넘친 만큼은 치명피해로 돌린다**.
///
/// 왜 상한이 필요한가 (2026-09-07 제보): 치명타는 연출이 다르다 — 노란 숫자·
/// 큰 글씨·강한 화면 흔들림(0.7 vs 0.4). 확률이 100%가 되면 **모든 타격이
/// 그렇게 되어** 특별한 연출이 기본값이 된다. 대비가 사라지면서 때리는
/// 손맛이 통째로 죽는다. 변동이 있어야 한 방이 특별하다.
///
/// 왜 버리지 않고 돌리는가: 그냥 자르면 상한 뒤의 투자가 **전부 낭비**가 된다.
/// 확률이 못 올라간 만큼 한 방을 키워 준다.
///
/// ⚠️ 변환은 **전력 중립**이다 — `1 + raw x (cd-1)` 이 그대로 보존된다
/// (증명: 새 배율 = 1 + cap x (raw x (cd-1) / cap) = 1 + raw x (cd-1)).
/// 그래서 적응형 몬스터 체력 기준([baselineHitPower], §7)이 흔들리지 않는다.
/// 이 성질이 깨지면 상한을 만지는 순간 전 구간 난이도가 같이 움직인다.
CharacterStats capCritChance(CharacterStats s, double cap) {
  if (cap <= 0 || cap >= 1) return s;
  final raw = s.critChance;
  if (raw <= cap) return s;
  final over = math.max(0.0, s.critDamage - 1) * raw / cap;
  return CharacterStats(
    attack: s.attack,
    attackSpeed: s.attackSpeed,
    rewardMultiplier: s.rewardMultiplier,
    critChance: cap,
    critDamage: 1 + over,
    bossDamage: s.bossDamage,
    maxHp: s.maxHp,
    defense: s.defense,
    hpRegen: s.hpRegen,
    xpMultiplier: s.xpMultiplier,
    bugFind: s.bugFind,
    materialFind: s.materialFind,
    evade: s.evade,
    boostBonus: s.boostBonus,
  );
}

/// 적응형 체력·타격 수 계산의 기준이 되는 **1타 데미지**(영구 전력만).
///
/// 왜 `attack` 만으로는 안 되는가: [RunConfig.hpAdaptTargetHits] 는 "몇 대에
/// 죽나"인데, 치명타는 그 타격 수를 그대로 나눠버린다. 치명타 30% × 배수 4 면
/// 실제 타격 수가 기준의 **절반**이라, 6대로 맞춰도 화면에선 2~3대다(실측).
/// 그래서 치명타 기대값을 기준에 넣는다 — 그래야 설정값이 화면과 일치한다.
///
/// ⚠️ 들어가는 것: **공격 계열 영구 전력**(공격력·치명타·보스데미지, 펫 포함).
///    빠지는 것:
///      - 공격속도 — 타격 *수*가 아니라 시간이다. 넣으면 공속 업그레이드가
///        체력을 밀어올려 아무 효과가 없어진다.
///      - 버프·탭 부스트·장비 — §6. 기준에 넣으면 켜거나 입은 보람이 사라진다.
double baselineHitPower(CharacterStats s, {bool boss = false}) {
  final crit =
      1 + s.critChance.clamp(0.0, 1.0) * math.max(0.0, s.critDamage - 1);
  final bossMul = boss ? math.max(1.0, s.bossDamage) : 1.0;
  return s.attack * crit * bossMul;
}

/// 서식지 최대 HP. 월드 경계마다 [RunConfig.worldHpMult] 점프(벽).
///
/// [playerAttack] 을 주면 **적응형 보정**이 걸린다(§7 밸런스, 2026-08).
/// 넘길 값은 [baselineHitPower] — 생 `attack` 이 아니다.
///
/// 왜 필요한가: 몬스터 체력은 스테이지당 x1.015 로 자라는데 공격 업그레이드는
/// 레벨당 x1.15 로 자란다. 한 스테이지에 레벨을 여러 개 사므로 공격이 항상
/// 앞서가고, 스테이지 100 부터는 무엇을 해도 **한 방**이 된다(실측).
/// 그래서 "기준선 대비 얼마나 세졌는지"를 체력에 일부 반영한다.
///
/// 두 가지를 일부러 지켰다:
///  1. **보정은 월드 안에서만** 건다. 월드 관문(worldHpMult)에 걸면 벽이
///     같이 뭉개져 "뚫는 맛"이 사라진다 — 관문 배율은 보정 밖에 곱한다.
///  2. 지수 [RunConfig.hpAdaptPower] < 1 이라 **강해질수록 타격 수는 줄어든다**.
///     1.0 이면 항상 같은 횟수가 되어 성장 실감이 사라진다.
/// [tier] = 난이도 회차(0=쉬움). 회차가 오르면 몬스터가 통째로 세진다
/// (`docs/design_difficulty_loop.md`). **적응형 보정 밖에 곱한다** —
/// 안쪽에 넣으면 보정이 회차 상승을 그대로 상쇄해 아무 일도 안 일어난다.
/// [abyssFloor] — 심연 층(0 = 심연 밖). 심연에서는 난이도·스테이지가 극한 끝으로 고정되므로
/// 그 기준값에 층 배율(`AbyssConfig.hpGrowth^(층-1)`)만 곱한다.
int habitatMaxHp(
  RunConfig c,
  int depth, {
  double? playerAttack,
  int tier = 0,
  int abyssFloor = 0,
}) {
  if (abyssFloor > 0) {
    final hp =
        habitatMaxHp(c, depth, playerAttack: playerAttack, tier: tier) *
        c.abyss.scale(c.abyss.hpGrowth, abyssFloor);
    return hp >= kMaxMonsterHp ? kMaxMonsterHp : hp.round();
  }
  // 사냥터 표(2026-09-14)가 있으면 그 값 × 회차 배율. 곡선·적응형은 안 본다.
  // 난이도별 표(2026-09-15)가 있으면 회차 배율 없이 그대로.
  final zone = c.zoneOf(depth + 1);
  final tierHp = c.zoneMode ? c.zoneTier(tier)?.hpAt(zone) : null;
  final tableHp = tierHp ?? (c.zoneMode ? c.zoneHpAt(zone) : null);
  if (tableHp != null) {
    final hp = tableHp * (tierHp != null ? 1.0 : c.tierHits(tier));
    return hp >= kMaxMonsterHp ? kMaxMonsterHp : hp.round();
  }
  final base = c.hpBase * math.pow(c.hpGrowth, depth);
  final gate = c.worldMult(c.worldHpMult, depth);
  if (playerAttack == null || c.hpAdaptPower <= 0 || c.hpAdaptTargetHits <= 0) {
    // 적응형이 꺼져 있으면(사냥터 구조) 회차 배율을 체력에 **직접** 곱한다.
    // 적응형이 켜진 채로 곱하면 타격 수가 그대로 배가 돼 스펀지가 되지만,
    // 몬스터가 고정이면 "회차가 오르면 세진다"를 만들 다른 자리가 없다.
    final hp = base * gate * c.tierHits(tier);
    return hp >= kMaxMonsterHp ? kMaxMonsterHp : hp.round();
  }
  // 기준선 = 이 깊이에서 목표 타격 수로 잡으려면 필요한 공격력.
  //
  // ⚠️ 회차는 **목표 타격 수**를 늘려서 반영한다. 체력에 직접 곱하면 타격
  // 수가 그대로 배가 되어(극한에서 13,777대) 지루한 스펀지가 된다.
  final onCurve = base / c.tierTargetHits(tier);
  // ⚠️ 상한도 회차와 함께 열어야 한다. 안 그러면 목표 타격 수를 아무리
  // 올려도 **상한이 먼저 걸려** 체력이 전 회차 동일해진다(2026-08-30 실측:
  // 목표 14→504 인데 체력은 그대로였다). 회차 난이도가 통째로 무효가 된다.
  final ratio = (playerAttack / onCurve).clamp(
    c.hpAdaptMinRatio,
    c.hpAdaptMaxRatio * c.tierHits(tier),
  );
  final hp = base * math.pow(ratio, c.hpAdaptPower) * gate;
  // ⚠️ int64 포화 방어. 회차마다 보정 상한을 열어 주므로(위) 극한 회차의
  // 월드보스가 한계(9.22e18)에 **딱 닿는다**(2026-08-30 실측 여유 1.00배).
  // 넘으면 `.round()` 가 포화시켜 조용히 이상한 값이 되고, 그 체력으로
  // 나눈 타격 수·시간이 전부 틀어진다. 여유를 두고 자른다.
  return hp >= kMaxMonsterHp ? kMaxMonsterHp : hp.round();
}

/// 보스 최대 HP. 월드 마지막 보스(1-100)는 [RunConfig.worldBossHpMult] 추가
/// — 다음 월드로 가는 관문 벽.
int bossMaxHp(
  RunConfig c,
  int depth, {
  double? playerAttack,
  int tier = 0,
  int abyssFloor = 0,
}) {
  if (abyssFloor > 0) {
    final hp =
        bossMaxHp(c, depth, playerAttack: playerAttack, tier: tier) *
        c.abyss.scale(c.abyss.hpGrowth, abyssFloor);
    return hp >= kMaxMonsterHp ? kMaxMonsterHp : hp.round();
  }
  // 사냥터 보스 표(2026-09-14): 보스는 **전력 관문**이라 일반 몬스터 배율이
  // 아니라 따로 맞춘다("이 사냥터에서 T일 키운 전력으로 딱 잡히는 체력").
  final zone = c.zoneOf(depth + 1);
  final tierBoss = c.zoneMode ? c.zoneTier(tier)?.bossHpAt(zone) : null;
  final tableBoss = tierBoss ?? (c.zoneMode ? c.zoneBossHpAt(zone) : null);
  if (tableBoss != null) {
    final hp = tableBoss * (tierBoss != null ? 1.0 : c.tierHits(tier));
    return hp >= kMaxMonsterHp ? kMaxMonsterHp : hp.round();
  }
  final worldFinal = c.isWorldFinal(depth + 1) ? c.worldBossHpMult : 1.0;
  // ⚠️ 서식지 체력에 **또 곱하므로** 여기서도 상한을 본다. 서식지 쪽만
  // 막으면 보스에서 넘친다(2026-08-30 실측: 9.22e18 로 포화).
  final hp =
      habitatMaxHp(c, depth, playerAttack: playerAttack, tier: tier) *
      c.bossHpMult *
      worldFinal;
  return hp >= kMaxMonsterHp ? kMaxMonsterHp : hp.round();
}

/// 파괴 보상 골드. 보스면 [c.bossRewardMult] 배. 월드마다 [c.worldGoldMult] 점프.
int rewardGold(
  RunConfig c,
  int depth,
  double rewardMultiplier, {
  bool boss = false,
  int tier = 0,
  bool parked = false,
  int abyssFloor = 0,
}) {
  if (abyssFloor > 0) {
    final g =
        rewardGold(c, depth, rewardMultiplier, boss: boss, tier: tier) *
        c.abyss.scale(c.abyss.goldGrowth, abyssFloor);
    return g >= kMaxCurrency ? kMaxCurrency : clampCurrency(g.roundToDouble());
  }
  final zone = c.zoneOf(depth + 1);
  final tierGold = c.zoneMode ? c.zoneTier(tier)?.goldAt(zone) : null;
  final tableGold = tierGold ?? (c.zoneMode ? c.zoneGoldAt(zone) : null);
  final base =
      (tableGold ??
          c.goldBase *
              math.pow(c.goldGrowth, depth) *
              c.worldMult(c.worldGoldMult, depth)) *
      rewardMultiplier *
      // ⚠️ 보상도 회차와 함께 오른다. 몬스터만 세지면 회차를 넘어갈 이유가
      // 없다 — 더 오래 걸리고 덜 버는 선택지가 되기 때문이다.
      // 난이도별 표는 그 회차의 보상이 이미 들어 있어 배율을 곱하지 않는다.
      (tierGold != null ? 1.0 : c.tierReward(tier));
  return (base *
          (boss ? c.bossRewardMult : 1.0) *
          (parked ? c.endParkedRewardMult : 1.0))
      .round();
}

/// 파괴 보상 경험치. 골드와 같은 월드 점프를 따른다.
/// 깊이 [depth] 에서 처치당 재료 수량에 곱할 배율.
///
/// 골드처럼 지수 성장시켜 **재료:골드 비율이 구간마다 뒤집히지 않게** 한다.
/// `materialAmountGrowth` 가 1.0 이면 1.0 을 돌려줘 기존 동작 그대로다.
/// 재료 드롭 판정 — **확률은 1에서 자르고, 넘친 배율은 수량으로** 돌린다.
///
/// 재료발견 배율 `1 + 0.1×레벨` 을 확률에만 곱했더니 레벨 10 에서 이미
/// 100% 였고, **그 뒤 174 레벨이 전부 헛돈**이었다(2026-09-09 실측).
/// 상점은 184 레벨까지 팔고 있었다.
///
/// 기대값은 `chance × amountMult = min(1,p) × max(1,p) = p` 로 예전 공식과
/// 같다 — `balance_sim` 이 재던 값이 바로 이거라 시뮬은 안 고쳐도 된다.
/// ⚠️ 앱(실시간)과 서버(정산)가 **이 함수 하나**를 쓴다(§4).
({double chance, double amountMult}) materialDrop(
  RunConfig c,
  double materialFind,
) {
  final p = c.materialDropChance * materialFind;
  if (p <= 1) return (chance: p, amountMult: 1.0);
  return (chance: 1.0, amountMult: p);
}

/// [abyssFloor] = 심연 층 — 골드([rewardGold])와 같은 층 배율 × `abyss.materialMult`(강화 재료 비용이 골드 비용을 따라가므로).
double materialAmountMult(
  RunConfig c,
  int depth, {
  int tier = 0,
  int abyssFloor = 0,
}) {
  if (abyssFloor > 0) {
    return materialAmountMult(c, depth, tier: tier) *
        c.abyss.scale(c.abyss.goldGrowth, abyssFloor) *
        c.abyss.materialMult;
  }
  if (c.materialFollowsGold && c.zoneMode) {
    final base = c.zoneTier(0)?.goldAt(1);
    final here = c.zoneTier(tier)?.goldAt(c.zoneOf(depth + 1));
    if (base != null && here != null && base > 0) {
      final m = c.materialTierMult;
      return here / base * (m.isEmpty ? 1.0 : m[tier.clamp(0, m.length - 1)]);
    }
  }
  return c.materialAmountGrowth <= 1.0
      ? 1.0
      : math.pow(c.materialAmountGrowth, depth).toDouble();
}

int rewardXp(RunConfig c, int depth, {bool boss = false, bool parked = false}) {
  final base =
      c.xpBase *
      math.pow(c.xpGrowth, depth) *
      c.worldMult(c.worldGoldMult, depth);
  // 경험치도 함께 깎는다. 골드만 깎으면 눌러앉아 레벨을 올리는 길이 남아,
  // "회차를 넘기는 쪽이 늘 이득"이 깨진다.
  return (base *
          (boss ? c.bossRewardMult : 1.0) *
          (parked ? c.endParkedRewardMult : 1.0))
      .round();
}

/// 업그레이드 [level] → 다음 레벨 구매 비용(골드).
/// 업그레이드 [level] → 다음 레벨 구매에 드는 골드.
///
/// ⚠️ **재화 상한으로 자른다.** 비용은 지수라 레벨 300 쯤에서 int64 를 넘고,
/// 그 뒤 `double.round()` 는 무한대에서 **예외를 던진다**(레벨 5400 부근).
/// 화면은 살 수 없는 레벨의 비용도 그려야 하므로 여기서 막지 않으면
/// 강화 화면이 통째로 죽는다.
int upgradeCost(UpgradeSpec spec, int level) {
  final v = spec.baseCost * math.pow(spec.costGrowth, level);
  // ⚠️ **반올림을 유지한 채** 자른다. `clampCurrency` 는 버림이라 그대로
  // 넘기면 낮은 레벨의 비용이 1 씩 달라져 성장 곡선 검사가 어긋난다.
  return v >= kMaxCurrency ? kMaxCurrency : clampCurrency(v.roundToDouble());
}

/// [level] 에서 [count] 레벨을 사려 할 때 **상한(`maxLevel`)까지 실제로 살 수 있는** 레벨 수.
///
/// 묶음 구매(×10/×100)가 상한 근처에서 상한 너머 레벨의 비용까지 더해, 남은 3레벨을 살 골드가
/// 있어도 버튼이 꺼져 있었다(2026-10-09 점검). 비용·구매 판정·버튼 글자가 모두 이 수를 쓴다.
int upgradeBuyableCount(UpgradeSpec spec, int level, int count) {
  if (count <= 0) return 0;
  final max = spec.capLevel;
  if (max == null) return count;
  final left = max - level;
  if (left <= 0) return 0;
  return left < count ? left : count;
}

/// 재화 합을 상한에서 멈춘다(지수 비용을 100개 더하면 int64 를 넘는다).
int _addCapped(int a, int b) => a >= kMaxCurrency - b ? kMaxCurrency : a + b;

/// [level] 부터 [count] 레벨 연속 구매 총비용(배치 구매 ×10/×100 용).
/// **상한까지만** 더한다([upgradeBuyableCount]) — 상한 너머 레벨은 살 수 없으니 값도 없다.
int bulkUpgradeCost(UpgradeSpec spec, int level, int count) {
  final n = upgradeBuyableCount(spec, level, count);
  var total = 0;
  for (var i = 0; i < n; i++) {
    total = _addCapped(total, upgradeCost(spec, level + i));
  }
  return total;
}

/// 업그레이드 [level] → 다음 레벨 구매에 드는 재료 비용(재료 미요구면 0).
int upgradeMaterialCost(UpgradeSpec spec, int level) {
  if (spec.materialKind == null) return 0;
  // 초반은 골드로만(2026-11-12 — 재료 수급이 느려 처음 강화가 멈췄다).
  if (level < spec.materialFreeLevels) return 0;
  final v = spec.materialBaseCost * math.pow(spec.materialCostGrowth, level);
  return v >= kMaxCurrency ? kMaxCurrency : v.round();
}

/// [level] 부터 [count] 레벨 연속 구매의 재료 총비용(상한까지만).
int bulkUpgradeMaterialCost(UpgradeSpec spec, int level, int count) {
  final n = upgradeBuyableCount(spec, level, count);
  var total = 0;
  for (var i = 0; i < n; i++) {
    total = _addCapped(total, upgradeMaterialCost(spec, level + i));
  }
  return total;
}

/// 강화 대성공(2026-11-10 사장님 확정) — [level] 에서 한 레벨을 살 때 1레벨이 덤으로 붙나.
///
/// [seed](계정 — 앱은 세이브 생성 시각과 난이도)·[kind]·[level] 마다 **정해진 값**이다.
/// 매번 굴리면 앱을 껐다 켜며 다시 굴릴 수 있다. 확률은 `run_config.json → upgradeLucky.chance`.
bool upgradeLuckyAt(
  RunConfig c, {
  required int seed,
  required UpgradeKind kind,
  required int level,
}) {
  if (c.upgradeLuckyChance <= 0) return false;
  final mixed =
      ((seed & 0x7fffffff) * 1000003 + kind.index * 7919 + level) & 0x7fffffff;
  return math.Random(mixed).nextDouble() < c.upgradeLuckyChance;
}

/// [level] 에서 한 레벨을 샀을 때의 새 레벨 — 대성공이면 덤 1레벨(상한까지). 앱 구매·시뮬 공용.
int upgradeLevelAfterBuy(
  RunConfig c,
  UpgradeSpec spec, {
  required int seed,
  required int level,
}) {
  final lucky =
      upgradeLuckyAt(c, seed: seed, kind: spec.kind, level: level) &&
      spec.canBuyAt(level + 1);
  return level + (lucky ? 2 : 1);
}

/// 가진 [gold]·[material](업그레이드가 요구하는 재료 수)로 [level] 부터 **연속으로 살 수 있는** 레벨 수
/// ("최대" 구매). 상한·[limit] 에서 멈춘다. 앱 `buyUpgrade` 의 한 레벨씩 사는 판정과 같다.
int maxAffordableUpgrades(
  UpgradeSpec spec,
  int level, {
  required int gold,
  int material = 0,
  int limit = 1000,
}) {
  final n = upgradeBuyableCount(spec, level, limit);
  var g = gold;
  var m = material;
  var bought = 0;
  for (var i = 0; i < n; i++) {
    final cost = upgradeCost(spec, level + i);
    if (g < cost) break;
    final mat = upgradeMaterialCost(spec, level + i);
    if (spec.materialKind != null && m < mat) break;
    g -= cost;
    if (spec.materialKind != null) m -= mat;
    bought++;
  }
  return bought;
}

/// 캐릭터 레벨 [level] → [level]+1 로 가는 데 필요한 경험치.
int xpForNextLevel(int level) => (25 * math.pow(1.45, level - 1)).round();

/// 서식지 곤충의 반격 위협도(초당 피해). 보스면 [c.bossThreatMult] 배.
/// 적 HP 와 같은 월드 점프를 따른다(플레이어 체력 업그레이드도 곱연산이므로).
double habitatThreat(
  RunConfig c,
  int depth, {
  bool boss = false,
  double? playerToughness,
  double? gearToughness,
  int tier = 0,
  int abyssFloor = 0,
}) {
  final zone = c.zoneOf(depth + 1);
  final tierTable = c.zoneMode ? c.zoneTier(tier) : null;
  final tierThreat = tierTable?.threatAt(zone);
  final tableThreat = tierThreat ?? (c.zoneMode ? c.zoneThreatAt(zone) : null);
  // 심연 층은 **표 위협**에만 곱한다 — 적응형(맷집 비례)과 큰 쪽이 쓰이므로, 층이 깊어지면
  // 표 쪽이 적응형을 넘어서는 순간부터 진짜 벽이 된다.
  final abyss = abyssFloor > 0
      ? c.abyss.scale(c.abyss.threatGrowth, abyssFloor)
      : 1.0;
  final base =
      (tableThreat ??
          c.threatBase *
              math.pow(c.threatGrowth, depth) *
              c.worldMult(c.worldHpMult, depth)) *
      abyss;
  // 회차가 오르면 **맞는 게 아프다** — 여기가 난이도의 본체다. 체력을
  // 부풀리면 타격 수만 늘어 지루해지지만, 공격이 세지면 체력·방어·회복과
  // 장비 옵션이 실제 선택이 된다(docs/design_difficulty_loop.md).
  final bossMult = boss ? c.bossThreatMult : 1.0;
  // 표 값은 난이도별 표면 그대로, 아니면 회차 배율을 곱한다. 적응형 몫은
  // 난이도별 표의 threatAdaptMult(없으면 회차 배율)를 곱한다.
  final tableMult = tierThreat != null ? 1.0 : c.tierThreat(tier);
  final adaptMult = tierTable?.threatAdaptMult ?? c.tierThreat(tier);
  if (playerToughness == null || c.threatAdaptTargetPct <= 0) {
    return base * tableMult * bossMult;
  }
  // 몬스터 공격을 **내 방어 전력에 비례**시킨다. 한 대가 늘 체력의 일정
  // 비율을 가져가므로, 깊이와 무관하게 "맞으면 아프다"가 유지된다.
  //
  // ⚠️ 지수를 1 이 아닌 값으로 두면 못 쓴다. 방어 축은 **제곱으로** 작동해서
  // (체력으로 한 번, 방어력 나눗셈으로 또 한 번) 지수를 0.1 만 바꿔도 결과가
  // 수십~수만 배로 흔들린다(1.6 → 0%, 1.8 → 265%). 튜닝 손잡이로 쓸 수 없다.
  //
  // 대신 **기준에서 무엇을 빼느냐**로 투자 보람을 만든다(§6 과 같은 원칙):
  //   기준에 넣는 것   업그레이드·펫의 체력·방어 → 곡선을 따라가는 유지비
  //   기준 밖(순수 이득) 회복 · 장비(옷·바지) · 방어 스킬 · 버프
  // 회복은 애초에 이 식에 없으므로 올린 만큼 그대로 버틴다.
  // ── 후반 보정 ──
  // 초반·중반은 이미 빠듯하거나 벽이다(시뮬 수지 -125 ~ -378%). 건드리면
  // 신규가 먼저 죽는다. 그래서 보정은 **[threatAdaptDepthStart] 이후에만**
  // 켜지고, 거기서부터 월드 단위로 서서히 붙는다.
  final late = math.max(0.0, (depth - c.threatAdaptDepthStart) / 100);

  // 장비 방어를 정해진 몫만 기준에 섞는다(0 이면 예전 동작 그대로).
  // 섞는 것은 **초과분**뿐이다 — 장비를 뺀 영구 전력은 이미 기준에 있다.
  var tough = playerToughness;
  final share = c.threatEquipShare * math.min(1.0, late);
  if (gearToughness != null && share > 0) {
    final extra = gearToughness - playerToughness;
    if (extra > 0) tough += extra * share;
  }
  // 깊이가 깊을수록 같은 전력이라도 더 아프다 — 기준 밖 전력(장비·도감·
  // 종패시브)이 후반에 몰려 붙는 것을 여기서 되받는다.
  final depthMult = c.threatAdaptDepthGain <= 0
      ? 1.0
      : math.min(c.threatAdaptDepthMax, 1 + c.threatAdaptDepthGain * late);
  final threat = tough * c.threatAdaptTargetPct * depthMult;
  // 초반(전력이 미미할 때)에는 곡선 절대값이 더 크면 그쪽을 쓴다.
  return math.max(base * tableMult, threat * adaptMult) * bossMult;
}

double toughnessOf(CharacterStats s) => s.maxHp * (1 + s.defense / 100);

/// 처치 회복량(체력 단위). **앱과 시뮬이 같은 식**을 쓴다.
///
/// `최대 × killHealPct + 잃은 체력 × killHealMissingPct`. 잃은 체력 비례 몫이
/// 있어야 체력이 한 높이를 오르내린다(RunConfig.killHealMissingPct 참조).
/// 가득 찬 상태보다 더 채우지는 않는다.
double killHealAmount(
  RunConfig c, {
  required double hp,
  required double maxHp,
  bool boss = false,
}) {
  if (maxHp <= 0) return 0;
  final missing = math.max(0.0, maxHp - hp);
  final flat = maxHp * (boss ? c.bossKillHealPct : c.killHealPct);
  final part =
      missing * (boss ? c.bossKillHealMissingPct : c.killHealMissingPct);
  return math.min(missing, flat + part);
}

/// 업그레이드 레벨 + 캐릭터 레벨 + 곤충 수로부터 유효 능력치 파생.
/// 설정에 없는 업그레이드는 **중립값**으로 대체(부분 설정 안전).
CharacterStats deriveStats(
  RunConfig c, {
  required Map<UpgradeKind, int> upgradeLevels,
  required int characterLevel,
  required int bugsCollected,
}) {
  double v(UpgradeKind k, double neutral) {
    final spec = c.upgrades[k];
    if (spec == null) return neutral;
    return spec.valueAt(upgradeLevels[k] ?? 0);
  }

  final levelScale = 1 + c.levelStatPerLevel * (characterLevel - 1);
  final bugBuffAmp = v(UpgradeKind.bugBuff, 1.0);
  final bugBuff = 1 + 0.01 * bugBuffAmp * math.min(bugsCollected, 50);

  return CharacterStats(
    attack: v(UpgradeKind.attack, 5.0) * levelScale,
    attackSpeed: v(UpgradeKind.attackSpeed, 1.0),
    rewardMultiplier: v(UpgradeKind.reward, 1.0) * bugBuff,
    // ⚠️ 0.9 로 자르면 안 된다. 그 뒤 `capCritChance` 가 85% 를 넘친 몫을
    // 치명피해로 돌리는데, 여기서 먼저 잘리면 돌릴 게 5% 뿐이라 레벨 91 부터
    // **70 레벨이 헛돈**이었다(2026-09-09). 100% 초과는 어차피 의미가 없고
    // 적응형 체력 기준(`baselineHitPower`)도 1.0 에서 자르므로 §7 과 맞는다.
    // 강화가 줄 수 있는 치명확률은 예산(critBudgetUpgrade)까지 — 상한 100% 를
    // 강화·장비·그 외가 나눠 쓴다(RunConfig 참조).
    critChance: v(UpgradeKind.crit, 0.0).clamp(0.0, c.critBudgetUpgrade),
    critDamage: v(UpgradeKind.critDamage, 2.0),
    bossDamage: v(UpgradeKind.bossDamage, 1.0),
    maxHp: v(UpgradeKind.maxHp, 100.0) * levelScale,
    defense: v(UpgradeKind.defense, 0.0),
    // 회복은 **최대 체력의 비율**(초당)이다. 예전엔 HP/초 절대값이라 캐릭터
    // 레벨·장비로 체력이 불어나는 만큼 회복이 희석돼, 후반엔 초당 0.03% 로
    // 사실상 0 이었다(2026-09-14 실측). 회복 195 레벨이 죽은 투자였다.
    // 비율로 두면 체력이 얼마가 되든 "5초 버티면 이만큼 찬다"가 유지된다.
    hpRegen:
        v(UpgradeKind.maxHp, 100.0) * levelScale * v(UpgradeKind.regen, 0.0),
    xpMultiplier: v(UpgradeKind.xp, 1.0),
    bugFind: v(UpgradeKind.bugFind, 1.0),
    materialFind: v(UpgradeKind.materialFind, 1.0),
    // 회피는 강화 예산(evadeBudgetUpgrade)까지 — 치명확률과 같은 출처별 예산 구조.
    evade: v(UpgradeKind.evade, 0.0).clamp(0.0, c.evadeBudgetUpgrade),
    boostBonus: v(UpgradeKind.boost, 1.0),
  );
}

/// 몬스터 물기 한 대가 빗나갈 확률 — 출처를 다 더한 회피에 최종 상한([RunConfig.evadeMax])을 씌운다.
///
/// 앱(물기 판정)·시뮬(체력 궤적·보스 생존)이 **같은 함수**를 쓴다. 적응형 위협 기준(맷집)과는
/// 무관하다 — 위협은 그대로 오고 일부가 빗나갈 뿐이다(기준 밖 = 순수 이득).
double evadeChance(RunConfig c, CharacterStats s) =>
    s.evade.clamp(0.0, c.evadeMax);

/// 전투력(CP): 능력치를 하나의 지표로 집계한 **표시용** 값.
/// 밸런스 계산에 쓰이지 않는 순수 표시 지표라 코드 공식으로 둔다.
/// 공격 성능(DPS 근사) + 생존력(유효 체력)을 가중 합산한다.
///
/// double 인 이유: 곱연산 성장(valueGrowth)에서는 후반 스탯이 int64 를 넘는다
/// — `.round()` 는 9.2e18 에서 조용히 포화해 CP 가 멈춘 것처럼 보였다.
double combatPower(CharacterStats s) {
  final dps =
      s.attack *
      s.attackSpeed *
      (1 + s.critChance * (s.critDamage - 1)) *
      s.bossDamage;
  // 생존력 = 방어로 늘어난 체력 + 회복 10초분, 회피만큼 덜 맞는다(2026-10-14 — 회피·회복력을 올려도 숫자가
  // 그대로라 "죽은 강화"처럼 보였다). 회피는 최종 상한(evadeMax 0.6)을 넘지 않게 0.9 에서 자른다.
  final effectiveHp =
      (s.maxHp * (1 + s.defense / 100) + s.hpRegen * 10) /
      (1 - s.evade.clamp(0.0, 0.9));
  return dps * 6 + effectiveHp * 0.4;
}

/// (스테이지, 서식지 인덱스)에 대응하는 **몬스터 id** — 결정론.
///
/// 예전 `habitatKindAt` 은 `(stage*7 + index*3) % 종류수` 였다. 주기가 딱
/// 떨어져 20마리가 5개짜리 고리를 정확히 네 번 돌았다 — 무작위가 아니라
/// **행진**이었다(2026-09-09 "매번 비슷하다"의 정체).
/// 지금은 스테이지를 씨앗으로 섞고 연속 중복을 없앤다([monsterOrder]).
String monsterIdAt(RunConfig c, int stageNumber, int habitatIndex) {
  final ids = c.regionForStage(stageNumber).monsterKeys;
  if (ids.isEmpty) return HabitatKind.tree.key;
  final order = monsterOrder(
    ids: ids,
    stageNumber: stageNumber,
    count: c.habitatsPerStage <= 0 ? ids.length : c.habitatsPerStage,
  );
  return order[habitatIndex % order.length];
}

/// 구버전 호출부용. 새 몬스터 id 는 enum 에 없으므로 **나무로 떨어진다** —
/// 그림은 `monsterIdAt` 이 준 id 로 그리므로 화면에는 영향이 없다.
HabitatKind habitatKindAt(RunConfig c, int stageNumber, int habitatIndex) =>
    HabitatKind.fromKeyOrNull(monsterIdAt(c, stageNumber, habitatIndex)) ??
    HabitatKind.tree;

/// 오프라인 정산 결과.
class OfflineReport {
  const OfflineReport({
    required this.gold,
    required this.xp,
    required this.accrued,
    this.bugs = 0,
    this.materials = const {},
    this.bugsBlocked = 0,
    this.fairyStones = 0,
    this.duelStones = 0,
    this.potions = 0,
    this.buffBonus,
    this.buffMissed,
    this.passMissedGold = 0,
  });

  /// 곤충학자 패스가 있었다면 **더 받았을** 골드(상한 연장 + 방치 골드 배율 — 같은 정산 함수로 잰 값). 패스가 있으면 0.
  final int passMissedGold;

  final int gold;
  final int xp;
  final Duration accrued;

  /// 방치 중 정예에게서 나온 희귀 드롭(2026-10-14) — 요정 속성석 · 결투석 · 성장물약(하루 한도 안).
  final int fairyStones;
  final int duelStones;
  final int potions;

  /// 켜져 있던 버프로 **더 받은** 몫(버프 없이 계산한 값과의 차이). 없으면 null.
  final OfflineGain? buffBonus;

  /// 정산 구간 내내 버프 5종이 다 켜져 있었다면 **더 받았을** 몫(지금 받은 값과의 차이). 없으면 null.
  final OfflineGain? buffMissed;

  /// 방치 중 얻은 곤충 수(알) · 재료(드롭 + 자동 방생 환산, 화석 포함) — 팝업 표시용(2026-10-04).
  final int bugs;
  final Map<MaterialKind, int> materials;

  /// 채집함이 가득 차서 못 받은 곤충 수.
  final int bugsBlocked;

  bool get isEmpty => gold <= 0 && xp <= 0;

  static const OfflineReport empty = OfflineReport(
    gold: 0,
    xp: 0,
    accrued: Duration.zero,
  );
}

/// 방치 보상의 한 몫(버프로 더 받은 것 · 놓친 것) — 복귀 팝업 표시용(2026-10-14).
///
/// 골드·경험치는 정확한 값이고, 재료·곤충·희귀 드롭은 **기댓값**이다(난수를 또 굴리지 않는다 —
/// 화면은 "약"으로 보여 준다).
@immutable
class OfflineGain {
  const OfflineGain({
    this.gold = 0,
    this.xp = 0,
    this.materials = 0,
    this.bugs = 0,
    this.rareBugs = 0,
    this.fairyStones = 0,
    this.duelStones = 0,
    this.potions = 0,
  });

  final int gold;
  final int xp;
  final double materials;
  final double bugs;

  /// [bugs] 중 희귀 종 이상.
  final double rareBugs;
  final double fairyStones;
  final double duelStones;
  final double potions;

  /// [other] 를 뺀 몫(음수는 0) — 화면에 보일 "더 받은/놓친" 차이.
  OfflineGain minus(OfflineGain other) {
    double d(double a, double b) => a > b ? a - b : 0;
    return OfflineGain(
      gold: gold > other.gold ? gold - other.gold : 0,
      xp: xp > other.xp ? xp - other.xp : 0,
      materials: d(materials, other.materials),
      bugs: d(bugs, other.bugs),
      rareBugs: d(rareBugs, other.rareBugs),
      fairyStones: d(fairyStones, other.fairyStones),
      duelStones: d(duelStones, other.duelStones),
      potions: d(potions, other.potions),
    );
  }

  /// 화면에 "약 1" 이상으로 보일 것이 하나도 없으면 참 — 0.3마리 같은 몫은 말하지 않는다.
  bool get isEmpty =>
      gold <= 0 &&
      xp <= 0 &&
      materials < 0.5 &&
      bugs < 0.5 &&
      fairyStones < 0.5 &&
      duelStones < 0.5 &&
      potions < 0.5;
}

/// 방치 진행 결과 — 골드/경험치뿐 아니라 **스테이지 진행**과 처치 수를 함께 낸다.
///
/// 서버가 권위를 가질 때 스테이지가 서버에만 남으면 재시작마다 진행이
/// 사라지므로(로컬 스크롤러는 연출), 방치 정산이 스테이지도 올려야 한다.
@immutable
class IdleProgress {
  const IdleProgress({
    required this.newStage,
    required this.gold,
    required this.xp,
    required this.habitatClears,
    required this.bossClears,
    required this.accrued,
  });

  /// 정산 후 도달 스테이지(시작 스테이지 이상).
  final int newStage;
  final int gold;
  final int xp;

  /// 처치한 서식지 수(소수) — 드롭 롤·`killMonsters` 미션 근거.
  final double habitatClears;

  /// 처치한 보스 수 — `killBosses` 미션 근거.
  final int bossClears;
  final Duration accrued;

  bool get isEmpty => gold <= 0 && xp <= 0 && bossClears == 0;

  /// 진행 없이 스테이지만 유지하는 결과(예산 0·dps 0 인 경우).
  IdleProgress copyStage(int stage) => IdleProgress(
    newStage: stage,
    gold: 0,
    xp: 0,
    habitatClears: 0,
    bossClears: 0,
    accrued: Duration.zero,
  );

  static const IdleProgress empty = IdleProgress(
    newStage: 1,
    gold: 0,
    xp: 0,
    habitatClears: 0,
    bossClears: 0,
    accrued: Duration.zero,
  );
}

/// 경과시간 동안의 방치 진행을 **스테이지가 오르며** 시뮬레이션한다.
///
/// 한 스테이지 = 서식지 [RunConfig.habitatsPerStage] 개 + 보스 1.
/// 스테이지를 다 밀면 다음 스테이지로 넘어가고, 그러면 적 HP 가 커져
/// (`hpGrowth`) 처치가 느려진다 — 그래서 무한히 오르지 않고 전투력에 수렴한다.
///
/// [maxStageAdvance] 는 안전장치(dps 가 비정상으로 크면 루프가 길어질 수 있다).
/// 서버·앱이 **같은 함수**를 써야 "서버가 준 스테이지"와 앱 연출이 어긋나지 않는다.
IdleProgress simulateIdleProgress({
  required RunConfig config,
  required int startStage,
  required CharacterStats stats,
  required Duration elapsed,
  Duration maxAccrual = kMaxOfflineAccrual,
  double efficiency = 0.5,
  int maxStageAdvance = 500,
  int tier = 0,
  int abyssFloor = 0,
  int? finalStage,
}) {
  if (elapsed <= Duration.zero) {
    return IdleProgress.empty.copyStage(startStage);
  }
  // 1타 데미지는 화면과 같은 기준(치명타 포함)을 쓴다 — 여기서 치명타를 빼면
  // 체력에는 반영되고 화력에는 안 실려 방치 수입이 이중으로 깎인다.
  final hit = baselineHitPower(stats);
  final bossHit = baselineHitPower(stats, boss: true);
  final dps = hit * stats.attackSpeed;
  if (dps <= 0) return IdleProgress.empty.copyStage(startStage);

  final capped = elapsed > maxAccrual ? maxAccrual : elapsed;
  var budget = capped.inMilliseconds / 1000.0;
  final eff = efficiency <= 0 ? 1.0 : efficiency;
  final bossDps = bossHit * stats.attackSpeed;

  var stage = startStage;
  var gold = 0.0;
  var xp = 0.0;
  var habitatClears = 0.0;
  var bossClears = 0;
  var advanced = 0;

  // ── 사냥터 모드: 그 자리에서 몬스터만 잡는다 ──
  // 보스는 유저가 "도전"을 눌러야 나오고, 사냥터는 보스를 깨야 바뀐다.
  // 방치 정산이 스테이지를 밀어 버리면 보스를 안 깼는데 다음 사냥터로 가는
  // 셈이라, 여기서는 처치 수(→ 도전 게이지)와 보상만 쌓는다.
  if (config.zoneMode) {
    final depth = stage - 1;
    final habHp = habitatMaxHp(
      config,
      depth,
      playerAttack: hit,
      tier: tier,
      abyssFloor: abyssFloor,
    ).toDouble();
    final habTime = (habHp / dps + 0.6) / eff;
    final n = habTime <= 0 ? 0.0 : budget / habTime;
    gold +=
        n *
        rewardGold(
          config,
          depth,
          stats.rewardMultiplier,
          tier: tier,
          abyssFloor: abyssFloor,
        );
    xp += n * rewardXp(config, depth);
    return IdleProgress(
      newStage: stage,
      gold: gold.round(),
      xp: (xp * stats.xpMultiplier).round(),
      habitatClears: n,
      bossClears: 0,
      accrued: capped,
    );
  }

  while (budget > 0 && advanced < maxStageAdvance) {
    final depth = stage - 1;
    // 캠페인 끝에 눌러앉은 상태인가 — 보상이 깎인다(회차를 넘기게 만든다).
    final parked = finalStage != null && finalStage > 0 && stage >= finalStage;
    final habHp = habitatMaxHp(
      config,
      depth,
      playerAttack: hit,
      tier: tier,
      abyssFloor: abyssFloor,
    ).toDouble();
    final bossHp = bossMaxHp(
      config,
      depth,
      playerAttack: bossHit,
      tier: tier,
      abyssFloor: abyssFloor,
    ).toDouble();
    // 효율을 시간에 반영: 실제로 한 번 처치하는 데 드는 예산(초).
    final habTime = (habHp / dps + 0.6) / eff;
    final bossTime = (bossHp / bossDps + 0.6) / eff;
    final stageTime = config.habitatsPerStage * habTime + bossTime;

    final goldHab = rewardGold(
      config,
      depth,
      stats.rewardMultiplier,
      tier: tier,
      abyssFloor: abyssFloor,
      parked: parked,
    );
    final xpHab = rewardXp(config, depth, parked: parked);

    if (budget >= stageTime) {
      // 스테이지 전체(서식지들 + 보스)를 밀고 다음 스테이지로.
      gold +=
          config.habitatsPerStage * goldHab +
          rewardGold(
            config,
            depth,
            stats.rewardMultiplier,
            boss: true,
            tier: tier,
            abyssFloor: abyssFloor,
            parked: parked,
          );
      xp +=
          config.habitatsPerStage * xpHab +
          rewardXp(config, depth, boss: true, parked: parked);
      habitatClears += config.habitatsPerStage;
      bossClears += 1;
      budget -= stageTime;
      // 캠페인 끝에서는 전진하지 않고 그 자리에서 파밍한다 — 앱의 실시간
      // 루프와 같은 규칙. 이 가드가 없으면 서버 정산이 1000 을 지나 전진해
      // 회차 전환 전에 스테이지가 앞서 나간다(1708 사고의 서버판).
      if (finalStage == null || finalStage <= 0 || stage < finalStage) {
        stage += 1;
      }
      advanced += 1; // 반복 상한은 그대로 소모한다(무한 루프 방지).
    } else {
      // 남은 예산으로 서식지만(보스 못 잡으면 스테이지는 안 넘어간다).
      final n = budget / habTime;
      final cleared = n > config.habitatsPerStage
          ? config.habitatsPerStage.toDouble()
          : n;
      gold += cleared * goldHab;
      xp += cleared * xpHab;
      habitatClears += cleared;
      budget = 0;
    }
  }

  return IdleProgress(
    newStage: stage,
    gold: gold.round(),
    xp: (xp * stats.xpMultiplier).round(),
    habitatClears: habitatClears,
    bossClears: bossClears,
    accrued: capped,
  );
}

/// 오프라인 동안의 골드/경험치 추정 (현재 스테이지·능력치 기준 파밍 속도 × 시간).
/// 상한 [maxAccrual](기본 8h), 효율 [efficiency](실시간 대비).
/// 경과시간 동안 처치했을 서식지 수(효율 반영). 소수 단위다.
///
/// 방치 수입·드롭을 **같은 근거**로 계산하기 위해 분리했다.
/// 서버가 드롭을 굴릴 때도 이 값을 쓴다 — 공식이 두 벌이 되면
/// "골드는 맞는데 곤충 수가 다른" 상황이 생긴다.
double estimateClears({
  required RunConfig config,
  required int stageNumber,
  required CharacterStats stats,
  required Duration elapsed,
  Duration maxAccrual = kMaxOfflineAccrual,
  double efficiency = 0.5,
  int tier = 0,
  int abyssFloor = 0,
}) {
  if (elapsed <= Duration.zero) return 0;
  final capped = elapsed > maxAccrual ? maxAccrual : elapsed;
  final secs = capped.inMilliseconds / 1000.0;
  final hit = baselineHitPower(stats);
  final dps = hit * stats.attackSpeed;
  if (dps <= 0) return 0;
  // ⚠️ 회차를 빼먹으면 몬스터가 회차당 3배씩 약하게 잡혀 처치 수가 그만큼
  // 부풀고, 보상 쪽만 회차 배율이 실려 **오프라인 골드가 회차당 3배 과지급**
  // 된다(3^회차). 처치 수와 보상은 반드시 같은 회차로 잰다.
  final hp = habitatMaxHp(
    config,
    stageNumber - 1,
    playerAttack: hit,
    tier: tier,
    abyssFloor: abyssFloor,
  ).toDouble();
  final timePerClear = hp / dps + 0.6; // + 이동시간 근사
  if (timePerClear <= 0) return 0;
  return secs / timePerClear * efficiency;
}

OfflineReport computeOfflineReward({
  required RunConfig config,
  required int stageNumber,
  required CharacterStats stats,
  required Duration elapsed,
  Duration maxAccrual = kMaxOfflineAccrual,
  double efficiency = 0.5,
  int tier = 0,
  int abyssFloor = 0,
  int? finalStage,
}) {
  if (elapsed <= Duration.zero) return OfflineReport.empty;
  final capped = elapsed > maxAccrual ? maxAccrual : elapsed;
  final clears = estimateClears(
    config: config,
    stageNumber: stageNumber,
    stats: stats,
    elapsed: elapsed,
    maxAccrual: maxAccrual,
    efficiency: efficiency,
    tier: tier,
    abyssFloor: abyssFloor,
  );
  if (clears <= 0) return OfflineReport.empty;

  final depth = stageNumber - 1;
  // 온라인과 같은 규칙 — 끝에 눌러앉으면 방치 수입도 깎인다. 여기만 빼면
  // "켜 두면 손해, 꺼 두면 이득"이 되어 눌러앉기가 오히려 최적이 된다.
  final parked =
      finalStage != null && finalStage > 0 && stageNumber >= finalStage;
  final goldPer = rewardGold(
    config,
    depth,
    stats.rewardMultiplier,
    tier: tier,
    abyssFloor: abyssFloor,
    parked: parked,
  );
  final xpPer = (rewardXp(config, depth, parked: parked) * stats.xpMultiplier)
      .round();

  return OfflineReport(
    gold: (clears * goldPer).round(),
    xp: (clears * xpPer).round(),
    accrued: capped,
  );
}

/// 접속 중 처치 한 번의 알 확률. [seconds] = 직전 처치 뒤 켜 둔 시간, [discovered] = 도감에서 발견한 종 수.
/// 알 예산이 켜지면 시간당 개수가 처치 속도와 무관하게 같다(확률 = 시간당 목표 × 지난 시간).
double eggChanceOnline(
  RunConfig c, {
  required double bugFind,
  required double seconds,
  required int discovered,
}) {
  if (!c.eggBudgetOn) return c.bugDropChance * bugFind;
  final boost = discovered < c.eggEarlySpecies ? c.eggEarlyMult : 1.0;
  return math.min(1.0, c.eggsPerHourOnline * bugFind * boost * seconds / 3600);
}

/// 방치 토막([seconds] 동안 [clears] 번 처치)에서 기대하는 알 수 — 정산 굴림과 복귀 창 어림이 같은 값을 쓴다.
double idleEggsExpected(
  RunConfig c, {
  required double bugFind,
  required double seconds,
  required double clears,
}) => c.eggBudgetOn
    ? c.eggsPerHourOffline * bugFind * seconds / 3600
    : clears * math.min(1.0, c.bugDropChance * bugFind);

/// 난이도 [tier] 에서 주울 알의 id(2026-12-27) — 난이도 표([BugRarityConfig.wildWeightsAt])로 희귀도를 먼저 정하고
/// 그 희귀도가 나오는 id 를 고른다. 희귀도는 id 로 정해지므로 따로 저장하지 않는다(보스 알과 같은 방식).
String wildBugId(
  BugRarityConfig rarity,
  int tier,
  math.Random rng,
  String Function() newId,
) {
  final weights = rarity.wildWeightsAt(tier);
  if (!rarity.enabled || identical(weights, rarity.wildWeights)) return newId();
  final want = BugRarityConfig.pickWith(weights, rng.nextDouble());
  var id = newId();
  // 가장 드문 전설(1%)도 4,000번이면 못 찾을 일이 없다 — 끝없이 돌지 않게 막아 둔 값.
  for (
    var i = 0;
    i < 4000 &&
        BugRarityConfig.pickWith(
              rarity.wildWeights,
              IndividualBug.rarityRollOf(id),
            ) !=
            want;
    i++
  ) {
    id = newId();
  }
  return id;
}

/// 야생 드롭 하나 — 종과 그 곤충의 희귀도(방치 정산·실시간 처치·채집망 공용, 앱·서버 같은 함수).
///
/// - 곤충 희귀도가 꺼져 있으면 옛 규칙: [pickDropSpecies](희귀도 가중치 → 종), 희귀도 = 종 희귀도.
/// - 켜져 있으면(1.0.22, `docs/design_bug_rarity.md`): **종은 균등**, 희귀도는 곤충 [id] 롤(야생 표).
///   희귀 천장([pity])이면 희귀 이상 표 + 같은 id 롤([BugRarityConfig.pityRarityOf])로 정해 [fixed] 로 돌려준다
///   — 곤충에 `ry` 로 실어야 한다(서버가 id 로 다시 계산해 맞춰 본다).
/// [id] 는 그 곤충에 줄 id 다(받지 않고 재료로 바뀌어도 미리 만든다 — 필터가 희귀도를 봐야 해서).
({Species species, Grade rarity, Grade? fixed})? pickWildDrop(
  math.Random rng,
  List<Species> all, {
  required RunConfig run,
  required PetConfig pet,
  required String id,
  int topTier = 0,
  DateTime? now,
  bool pity = false,
  String? wish,
}) {
  final br = pet.bugRarity;
  if (!br.enabled) {
    final sp = pickDropSpecies(
      rng,
      [
        for (final s in all)
          if (s.wildFromTier <= topTier) s,
      ],
      weights: run.dropGradeWeights,
      now: now,
      minGrade: pity ? Grade.rare : null,
    );
    return sp == null ? null : (species: sp, rarity: sp.grade, fixed: null);
  }
  final sp = pickWildSpecies(
    rng,
    all,
    run: run,
    topTier: topTier,
    now: now,
    wish: wish,
  );
  if (sp == null) return null;
  if (pity) {
    final g = br.pityRarityOf(id);
    return (species: sp, rarity: g, fixed: g);
  }
  return (
    species: sp,
    rarity: BugRarityConfig.pickWith(
      br.wildWeights,
      IndividualBug.rarityRollOf(id),
    ),
    fixed: null,
  );
}

/// 야생에서 나올 종(2026-12-27) — 나중에 열리는 종([Species.wildFromTier])은 합쳐서 [RunConfig.newSpeciesDropShare] 만큼만.
/// 그냥 섞으면 종이 는 만큼 기존 종이 덜 나와 같은 종을 먹이는 성장이 느려진다. [topTier] = 가 본 최고 난이도.
Species? pickWildSpecies(
  math.Random rng,
  List<Species> all, {
  required RunConfig run,
  required int topTier,
  DateTime? now,
  // 찾는 곤충(종 id) — 아직 야생에 안 나오는 종이면 무시한다.
  String? wish,
}) {
  final base = <Species>[], later = <Species>[];
  for (final s in all) {
    if (now != null && !s.availableAt(now)) continue;
    if (s.wildFromTier == 0) {
      base.add(s);
    } else if (s.wildFromTier <= topTier) {
      later.add(s);
    }
  }
  if (wish != null && run.wildWishChance > 0) {
    final hit = [...base, ...later].where((s) => s.id == wish).firstOrNull;
    if (hit != null && rng.nextDouble() < run.wildWishChance) return hit;
  }
  final useLater =
      later.isNotEmpty &&
      (base.isEmpty || rng.nextDouble() < run.newSpeciesDropShare);
  return pickDropSpecies(rng, useLater ? later : base);
}

/// 드롭할 종을 고른다 — **등급 가중치**를 먼저 굴리고 그 등급 안에서 균등.
///
/// ⚠️ 예전에는 종 20개에서 그냥 균등하게 뽑았다. 그러면 등급 희소성이 오직
/// **종 개수 비율**에서만 나온다: 전설이 2종이라 전설이 드롭의 10% 였고,
/// 활동 중이면 13분에 한 마리씩 나왔다(2026-08-31 지적 "너무 쉽게 나온다").
/// 등급을 올리는 의미가 없고, 뽑기로 팔 것도 없어진다.
///
/// [weights] 가 비어 있으면 예전처럼 전 종 균등(구버전 데이터 호환).
/// [now] 가 주어지면 한정 종(기간)을 거른다.
Species? pickDropSpecies(
  math.Random rng,
  List<Species> all, {
  Map<Grade, double> weights = const {},
  DateTime? now,
  Grade? minGrade,
}) {
  final pool = [
    for (final s in all)
      if ((now == null || s.availableAt(now)) &&
          (minGrade == null || s.grade.index >= minGrade.index))
        s,
  ];
  if (pool.isEmpty) return null;
  if (weights.isEmpty) return pool[rng.nextInt(pool.length)];

  // 풀에 실제로 있는 등급만 후보로 — 없는 등급에 가중치가 걸리면 그만큼
  // 아무것도 안 나오는 구간이 생긴다(한정 종이 빠졌을 때 특히).
  final byGrade = <Grade, List<Species>>{};
  for (final s in pool) {
    (byGrade[s.grade] ??= []).add(s);
  }
  var total = 0.0;
  for (final g in byGrade.keys) {
    total += weights[g] ?? 0;
  }
  if (total <= 0) return pool[rng.nextInt(pool.length)];
  var pick = rng.nextDouble() * total;
  for (final e in byGrade.entries) {
    pick -= weights[e.key] ?? 0;
    if (pick <= 0) return e.value[rng.nextInt(e.value.length)];
  }
  return pool[rng.nextInt(pool.length)];
}
