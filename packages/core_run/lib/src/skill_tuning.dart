import 'package:core_models/core_models.dart';
import 'package:meta/meta.dart';

import 'enums.dart';

/// 스킬 재미 요소(2026-12-28 사장님 확정, CLAUDE.md §2.8) — 갈림길 · 연계 · 타이밍 · 오행 덤 · 심연 이번 주 스킬 · 효과 색.
/// 수치는 모두 `skills.json`. 사냥(온라인)에만 쓰인다 — 결투·대회·방치 정산에는 없다.

/// 갈림길 보정 키 — 모르는 키는 로딩을 통과하고 효과만 조용히 사라진다(`data_test` 가 이 목록으로 잡는다).
/// 앞의 여덟은 배율(기본 1), `guard`(부활 뒤 무적 초)·`pets`(군집 최소 마릿수)·`autoReflect`(자동 발동도 반사)는 값.
const Set<String> kSkillForkMods = {
  'power',
  'bossPower',
  'huntPower',
  'duration',
  'cooldown',
  'timing',
  'reflect',
  'refund',
  'guard',
  'pets',
  'autoReflect',
};

/// 연계 효과 키: `power` 위력 +값 · `duration` 지속 +값 · `blocked` 막은 한 대마다 위력 +값(최대 max 대) ·
/// `materialKill` 이 스킬로 잡으면 그 몬스터 재료 ×(1+값).
const Set<String> kSkillChainEffects = {
  'power',
  'duration',
  'blocked',
  'materialKill',
};

Map<String, double> _doubles(Object? raw) => {
  if (raw is Map)
    for (final e in raw.entries) '${e.key}': (e.value as num).toDouble(),
};

/// 갈림길 한쪽 — [type] 이름표(`forkTypes`) · 보정 · 패시브에 함께 붙는 능력치.
@immutable
class SkillForkOption {
  const SkillForkOption({
    required this.type,
    this.mods = const {},
    this.stats = const {},
  });

  final String type;
  final Map<String, double> mods;
  final Map<UpgradeKind, double> stats;

  factory SkillForkOption.fromJson(Map<String, dynamic> json) =>
      SkillForkOption(
        type: json['type'] as String,
        mods: _doubles(json['mods']),
        stats: {
          for (final e in _doubles(json['stats']).entries)
            UpgradeKind.values.firstWhere((k) => k.key == e.key): e.value,
        },
      );
}

/// 앞 칸 [from] 을 쓴 뒤 바로 뒤 칸 [to] 를 쓰면 한 번 강해진다(자동 발동에서도).
@immutable
class SkillChain {
  const SkillChain({
    required this.from,
    required this.to,
    required this.effect,
    required this.value,
    this.max = 0,
  });

  final String from;
  final String to;
  final String effect;
  final double value;
  final int max;

  String get id => '$from>$to';

  factory SkillChain.fromJson(Map<String, dynamic> json) => SkillChain(
    from: json['from'] as String,
    to: json['to'] as String,
    effect: json['effect'] as String,
    value: (json['value'] as num).toDouble(),
    max: (json['max'] as num?)?.toInt() ?? 0,
  );
}

/// 첫 번째 장착 곤충의 오행이 액티브에 주는 덤. [burst] 는 지속이 없는 스킬에 대신 붙는 위력(목).
@immutable
class SkillElementFx {
  const SkillElementFx({required this.value, this.seconds = 0, this.burst = 0});

  final double value;
  final double seconds;
  final double burst;

  factory SkillElementFx.fromJson(Map<String, dynamic> json) => SkillElementFx(
    value: (json['value'] as num).toDouble(),
    seconds: (json['seconds'] as num?)?.toDouble() ?? 0,
    burst: (json['burst'] as num?)?.toDouble() ?? 0,
  );
}

/// 발동 효과 색 — 보이는 것만 바뀐다. [scale] 은 효과 크기 배율.
@immutable
class SkillTint {
  const SkillTint({
    required this.id,
    required this.name,
    required this.argb,
    this.scale = 1,
  });

  final String id;
  final LocalizedText name;
  final int argb;
  final double scale;

  factory SkillTint.fromJson(Map<String, dynamic> json) => SkillTint(
    id: json['id'] as String,
    name: LocalizedText.fromJson(
      Map<String, dynamic>.from(json['name'] as Map),
    ),
    argb: int.parse(json['color'] as String, radix: 16) | 0xFF000000,
    scale: (json['scale'] as num?)?.toDouble() ?? 1,
  );
}

/// 지금 적용되는 갈림길 선택(`스킬id@레벨` → 0·1)과 심연 이번 주 스킬.
@immutable
class SkillTuning {
  const SkillTuning({this.forks = const {}, this.weekly = const {}});

  static const none = SkillTuning();

  final Map<String, int> forks;
  final Set<String> weekly;
}

/// 갈림길·주간 배율까지 반영한 스킬 한 개의 지금 수치.
@immutable
class SkillStat {
  const SkillStat({
    required this.base,
    required this.scalesAboveOne,
    required this.seconds,
    required this.cooldown,
    this.weekly = 1,
    this.mods = const {},
    this.stats = const {},
  });

  /// 레벨만 반영한 효과값.
  final double base;

  /// 효과값이 배율(×1.5)이라 1 을 넘는 몫만 키우는가(공속·재료·곤충 배율).
  final bool scalesAboveOne;

  /// 지속(초) · 쿨타임(초).
  final double seconds;
  final double cooldown;
  final double weekly;
  final Map<String, double> mods;
  final Map<UpgradeKind, double> stats;

  double mod(String key, [double fallback = 1]) => mods[key] ?? fallback;

  /// 효과값. [boss] = 보스전, [extra] = 연계·타이밍 등 그때그때 붙는 배율.
  double value({bool boss = false, double extra = 1}) {
    final p =
        mod('power') * mod(boss ? 'bossPower' : 'huntPower') * weekly * extra;
    return scalesAboveOne ? 1 + (base - 1) * p : base * p;
  }
}

/// 스킬을 누르는 순간의 상황 — 타이밍 보너스 판정에 쓴다.
typedef SkillMoment = ({
  bool boss,
  bool elite,

  /// 지금 몬스터의 남은 체력(0~1).
  double hpFraction,

  /// 몬스터가 나온 뒤 지난 시간(초).
  double sinceSpawn,

  /// 다음 물기까지(초).
  double timeToBite,
  int petsUp,
  int petsEquipped,
});

/// 지금 누르면 타이밍 보너스가 붙는가. 조건이 여럿이면 모두 맞아야 한다(없으면 늘 false).
bool skillTimingNow(Map<String, double> timing, SkillMoment m) {
  final checks = [
    if (timing['bossHpBelow'] case final v?) m.boss && m.hpFraction <= v,
    if (timing['elite'] != null) m.elite,
    if (timing['eliteHpBelow'] case final v?) m.elite && m.hpFraction <= v,
    if (timing['fresh'] case final v?) m.sinceSpawn <= v,
    if (timing['petsUp'] case final v?)
      m.petsUp >= v && m.petsUp >= m.petsEquipped,
    if (timing['window'] case final v?) m.timeToBite <= v,
  ];
  return checks.isNotEmpty && checks.every((c) => c);
}
