import 'dart:math' as math;

import 'package:core_models/core_models.dart';
import 'package:meta/meta.dart';

import 'character_stats.dart';
import 'enums.dart';

/// 도감(§2.1) 보상 설정 (assets/data/dex.json, §6).
///
/// 도감은 **곤충이 사라져도 남는 기록**이다. 분해·방생으로 개체는 없어지지만
/// "이 종을 잡아봤다 / 성충까지 키웠다"는 남으므로, 수집 자체에 보상을 걸 수 있는
/// 유일한 축이다.
///
/// 보상이 두 겹인 이유:
///  - **마일스톤**(일시금): 눈앞의 목표. "3종만 더 채우면 젤리 20개".
///  - **정복 비례 영구 보너스**: 장기 축. 도감을 채울수록 캐릭터가 세진다.
///
/// ⚠️ 영구 보너스는 **적응형 몬스터 체력 기준(§7) 밖**에 적용해야 한다.
/// 기준에 넣으면 도감을 채워도 몬스터가 같이 세져서 모을 이유가 사라진다.
@immutable
class DexConfig {
  const DexConfig({
    this.discoverMilestones = const [],
    this.conquerMilestones = const [],
    this.bossMilestones = const [],
    this.variantMilestones = const [],
    this.attackPerConquer = 0,
    this.hpPerConquer = 0,
    this.rewardPerDiscover = 0,
    this.bonusSpeciesCap = 1 << 30,
    this.conquerLevel = 1,
    this.sets = const [],
    this.setStages = const [DexSetStage(potential: 0, wins: 0, share: 1)],
    this.bigSizeRatio = 0.95,
  });

  /// 도감 세트의 단계(2026-12-27 사장님 확정) — 앞 단계부터 차례로. 정복은 모든 단계의 바탕 조건이다.
  final List<DexSetStage> setStages;

  /// "대물" 도장 — 종 최대 크기의 이 비율 이상(암수 따로, 표시만).
  final double bigSizeRatio;

  /// 한 종이 채운 세트 단계(0 = 아직). [potential] 은 도감의 역대 최고, [wins] 는 그 종이 직접 이긴 결투 판 수.
  int setStageOf({
    required bool conquered,
    required int potential,
    required int wins,
  }) {
    if (!conquered) return 0;
    var n = 0;
    for (final s in setStages) {
      if (potential < s.potential || wins < s.wins) break;
      n++;
    }
    return n;
  }

  /// 세트 [s] 가 [stage] 단계일 때의 보너스.
  double setValueAt(DexSet s, int stage) => stage <= 0
      ? 0
      : s.value *
            setStages[stage > setStages.length
                    ? setStages.length - 1
                    : stage - 1]
                .share;

  /// 도감 세트(2026-12-27) — 한 무리의 종이 모두 같은 단계에 닿으면 영구 보너스.
  final List<DexSet> sets;

  /// 종마다 채운 단계([stages], [setStageOf])로 받는 세트 보너스 합 — `applySpeciesPassives` 로 곱해 얹는다.
  Map<UpgradeKind, double> setBonus(Map<String, int> stages) {
    final out = <UpgradeKind, double>{};
    for (final s in sets) {
      final v = setValueAt(s, s.stageOf(stages));
      if (v > 0) out[s.stat] = (out[s.stat] ?? 0) + v;
    }
    return out;
  }

  /// 발견(한 번이라도 보유) 마일스톤.
  final List<DexMilestone> discoverMilestones;

  /// 정복으로 인정할 **수련 레벨**(2026-08-31). 1 이면 예전 기준(성충만).
  ///
  /// 예전엔 부화만 시키면 자동으로 성충이 돼서, 도감 정복이 "알 20개를
  /// 부화했다"의 다른 이름이었다. 수련은 골드가 실제로 드는 행동이다.
  final int conquerLevel;

  /// 정복(성충까지 키움) 마일스톤.
  final List<DexMilestone> conquerMilestones;

  /// 보스 수집 마일스톤(2026-09-15). 잡아 본 사냥터 보스 수(난이도별로 따로, 최대 44).
  ///
  /// 골드가 아니라 젤리·화석으로 준다 — 골드는 난이도마다 규모가 수만 배
  /// 달라지고 난이도를 넘기면 초기화돼서, 정액이면 쉬움에선 과하고 극한에선
  /// 티도 안 난다. 영구 능력치도 붙이지 않는다(90일 표를 흔들지 않게).
  final List<DexMilestone> bossMilestones;

  /// 이색 수집 마일스톤(2026-11-12 사장님 확정 — 이색을 모두 모으면 젤리 10). 이색을 얻어 본 종 수(`SaveGame.dexVariants`).
  final List<DexMilestone> variantMilestones;

  /// 정복 1종당 공격 배율 가산(0.01 = +1%).
  final double attackPerConquer;

  /// 정복 1종당 최대체력 배율 가산.
  final double hpPerConquer;

  /// 발견 1종당 골드 +% — 도감을 채우는 초반 동기. 골드 배율에 `1 + 이 값 × 발견 수` 를 **곱한다**
  /// (2026-10-14 — 더하면 강화로 자란 골드 배율에 묽어져 후반에 +0.3% 였다).
  final double rewardPerDiscover;

  /// 종 수 비례 보너스(공격·체력·골드)는 이 수까지만 센다(2026-12-27 — 종이 늘어도 상한이 그대로다).
  final int bonusSpeciesCap;

  /// [discovered]종 발견 · [conquered]종 정복 상태에서 **받을 수 있는** 마일스톤 중
  /// 아직 안 받은 것들([claimed] 에 없는 것).
  List<DexMilestone> claimable(
    int discovered,
    int conquered,
    Set<String> claimed, {
    int bosses = 0,
    int variants = 0,
  }) => [
    for (final m in discoverMilestones)
      if (discovered >= m.count && !claimed.contains(m.id)) m,
    for (final m in conquerMilestones)
      if (conquered >= m.count && !claimed.contains(m.id)) m,
    for (final m in bossMilestones)
      if (bosses >= m.count && !claimed.contains(m.id)) m,
    for (final m in variantMilestones)
      if (variants >= m.count && !claimed.contains(m.id)) m,
  ];

  /// 도감 진행도로 얻는 영구 스탯 보너스. 정복 수에 비례한다.
  ///
  /// 발견이 아니라 **정복**에 거는 이유: 발견은 드롭 운이지만 정복은
  /// 부화기를 돌려 키운 결과다. 시간을 쓴 쪽에 보상이 가야 한다.
  CharacterStats apply(CharacterStats s, int discovered, int conquered) {
    if (discovered <= 0 && conquered <= 0) return s;
    discovered = math.min(discovered, bonusSpeciesCap);
    conquered = math.min(conquered, bonusSpeciesCap);
    final hpMult = 1 + hpPerConquer * conquered;
    return CharacterStats(
      attack: s.attack * (1 + attackPerConquer * conquered),
      maxHp: s.maxHp * hpMult,
      // 곱 — 가산이면 강화로 자란 골드 배율(후반 수십 배)에 묽어진다(2026-10-14 사장님 확정).
      rewardMultiplier:
          s.rewardMultiplier * (1 + rewardPerDiscover * discovered),
      attackSpeed: s.attackSpeed,
      critChance: s.critChance,
      critDamage: s.critDamage,
      bossDamage: s.bossDamage,
      defense: s.defense,
      // 회복 = 최대 체력 비율 — 체력 배율을 같이 탄다(장비 체력 옵션과 같은 규칙).
      hpRegen: s.hpRegen * hpMult,
      xpMultiplier: s.xpMultiplier,
      bugFind: s.bugFind,
      materialFind: s.materialFind,
      evade: s.evade,
      boostBonus: s.boostBonus,
    );
  }

  factory DexConfig.fromJson(Map<String, dynamic> json) => DexConfig(
    discoverMilestones: _milestones(json['discoverMilestones'], 'dex_d'),
    conquerMilestones: _milestones(json['conquerMilestones'], 'dex_c'),
    bossMilestones: _milestones(json['bossMilestones'], 'dex_b'),
    variantMilestones: _milestones(json['variantMilestones'], 'dex_v'),
    attackPerConquer: (json['attackPerConquer'] as num?)?.toDouble() ?? 0,
    hpPerConquer: (json['hpPerConquer'] as num?)?.toDouble() ?? 0,
    rewardPerDiscover: (json['rewardPerDiscover'] as num?)?.toDouble() ?? 0,
    bonusSpeciesCap: (json['bonusSpeciesCap'] as num?)?.toInt() ?? 1 << 30,
    conquerLevel: (json['conquerLevel'] as num?)?.toInt() ?? 1,
    sets: [
      for (final e in (json['sets'] as List?) ?? const [])
        ?DexSet.fromJson(e as Map<String, dynamic>),
    ],
    setStages: json['setStages'] is List
        ? [
            for (final e in json['setStages'] as List)
              DexSetStage(
                potential: ((e as Map)['potential'] as num?)?.toInt() ?? 0,
                wins: (e['wins'] as num?)?.toInt() ?? 0,
                share: (e['share'] as num).toDouble(),
              ),
          ]
        : const [DexSetStage(potential: 0, wins: 0, share: 1)],
    bigSizeRatio: (json['bigSizeRatio'] as num?)?.toDouble() ?? 0.95,
  );

  static List<DexMilestone> _milestones(Object? raw, String prefix) {
    if (raw is! List) return const [];
    final out = <DexMilestone>[];
    for (final e in raw) {
      if (e is! Map) continue;
      final m = Map<String, dynamic>.from(e);
      final count = (m['count'] as num?)?.toInt();
      if (count == null) continue;
      out.add(
        DexMilestone(
          // id 는 **저장되는 키**다(중복 수령 방지). count 로 만들면 JSON 에서
          // 마일스톤 개수를 바꿔도 이미 받은 것이 유지된다.
          id: '${prefix}_$count',
          count: count,
          gold: (m['gold'] as num?)?.toInt() ?? 0,
          jelly: (m['jelly'] as num?)?.toInt() ?? 0,
          fossil: (m['fossil'] as num?)?.toInt() ?? 0,
        ),
      );
    }
    out.sort((a, b) => a.count.compareTo(b.count));
    return out;
  }
}

/// 도감 세트 단계 하나 — 세트의 모든 종이 정복 + 개체 등급 [potential] 이상 + 결투 [wins]승이면 보너스의 [share] 배.
@immutable
class DexSetStage {
  const DexSetStage({
    required this.potential,
    required this.wins,
    required this.share,
  });

  final int potential;
  final int wins;
  final double share;
}

/// 도감 세트 하나(`dex.json → sets`). 공격·체력은 쓰지 않는다 — 전 종 정복 보너스(공격 +30%·체력 +40%)가 이미 상한이다.
@immutable
class DexSet {
  const DexSet({
    required this.id,
    required this.name,
    required this.species,
    required this.stat,
    required this.value,
  });

  final String id;
  final LocalizedText name;
  final List<String> species;
  final UpgradeKind stat;

  /// 마지막 단계의 보너스.
  final double value;

  /// 세트의 단계 = 가장 뒤처진 종의 단계.
  int stageOf(Map<String, int> stages) => species.isEmpty
      ? 0
      : species.map((id) => stages[id] ?? 0).reduce((a, b) => a < b ? a : b);

  /// 능력치 키가 틀리면 null(게임이 죽지 않게 — 오타는 데이터 테스트가 잡는다).
  static DexSet? fromJson(Map<String, dynamic> j) {
    final stat = UpgradeKind.fromKeyOrNull(j['stat'] as String? ?? '');
    if (stat == null) return null;
    return DexSet(
      id: j['id'] as String,
      name: LocalizedText.fromJson(j['name'] as Map<String, dynamic>),
      species: (j['species'] as List).cast<String>(),
      stat: stat,
      value: (j['value'] as num).toDouble(),
    );
  }
}

/// 도감 마일스톤 하나(발견/정복 N종 달성 시 일시금).
@immutable
class DexMilestone {
  const DexMilestone({
    required this.id,
    required this.count,
    this.gold = 0,
    this.jelly = 0,
    this.fossil = 0,
  });

  /// 수령 여부를 저장할 키(`SaveGame.claimedDex`).
  final String id;

  /// 필요한 종 수.
  final int count;
  final int gold;
  final int jelly;

  /// 화석 조각(제련 재료) — 보스 수집 마일스톤이 준다.
  final int fossil;

  /// 정복 마일스톤인가(발견이면 false). 화면 문구를 가른다.
  bool get isConquer => id.startsWith('dex_c');

  /// 보스 수집 마일스톤인가.
  bool get isBoss => id.startsWith('dex_b');
}

/// 종 목록에서 **도감에 실릴 종**만 고른다(현재는 전부).
///
/// 함수로 둔 이유: 나중에 이벤트 한정·미출시 종이 생기면 여기만 바꾸면 된다.
/// 도감 분모가 화면·마일스톤·보너스 세 곳에서 쓰이므로 한 곳에서 정해야 한다.
List<Species> dexSpecies(Iterable<Species> all) => all.toList()
  ..sort((a, b) {
    final g = a.grade.index.compareTo(b.grade.index);
    return g != 0 ? g : a.id.compareTo(b.id);
  });
