import 'package:core_run/core_run.dart';
import 'package:meta/meta.dart';

/// 스킬 재미 요소의 저장 값(2026-12-28, 세이브 `skX`) — 목표 스킬 · 보스 세트 · 갈림길 · 찾은 연계 · 효과 색.
/// 한 덩어리로 묶어 구버전 업로드가 떨궈도 서버가 이 키 하나만 되돌리면 되게 한다(feat 32).
/// 값은 모두 `enforceSkillRules` 가 규칙 안으로 접는다. 힘은 사냥에만 쓰이고 결투엔 안 실린다.
@immutable
class SkillExtras {
  const SkillExtras({
    this.goal,
    this.bossSet,
    this.forks = const {},
    this.forkReadyAt = const {},
    this.chainsFound = const {},
    this.tints = const {},
    this.tintsOwned = const {},
  });

  /// 보스 첫 처치 조각을 받을 스킬 id(없으면 무작위).
  final String? goal;

  /// 보스전 전용 장착 목록(null = 사냥 세트를 그대로 쓴다).
  final List<String>? bossSet;

  /// 갈림길 선택 — `스킬id@레벨` → 0·1.
  final Map<String, int> forks;

  /// 다시 고른 갈림길이 켜지는 시각(UTC 초). 없으면 이미 켜져 있다.
  final Map<String, int> forkReadyAt;

  /// 찾은 연계 id.
  final Set<String> chainsFound;

  /// 스킬 id → 지금 쓰는 효과 색 id · 산 색(`스킬id:색id`).
  final Map<String, String> tints;
  final Set<String> tintsOwned;

  bool get isEmpty =>
      goal == null &&
      bossSet == null &&
      forks.isEmpty &&
      chainsFound.isEmpty &&
      tints.isEmpty &&
      tintsOwned.isEmpty;

  /// [now] 에 켜져 있는 갈림길만.
  Map<String, int> activeForks(DateTime now) {
    if (forkReadyAt.isEmpty) return forks;
    final sec = now.toUtc().millisecondsSinceEpoch ~/ 1000;
    return {
      for (final e in forks.entries)
        if ((forkReadyAt[e.key] ?? 0) <= sec) e.key: e.value,
    };
  }

  /// 이 순간의 보정 — [weekly] 는 심연 안에서만 넘긴다(`SkillConfig.abyssWeeklySkills`).
  SkillTuning tuning(DateTime now, {Set<String> weekly = const {}}) =>
      SkillTuning(forks: activeForks(now), weekly: weekly);

  SkillExtras copyWith({
    String? goal,
    bool clearGoal = false,
    List<String>? bossSet,
    bool clearBossSet = false,
    Map<String, int>? forks,
    Map<String, int>? forkReadyAt,
    Set<String>? chainsFound,
    Map<String, String>? tints,
    Set<String>? tintsOwned,
  }) => SkillExtras(
    goal: clearGoal ? null : (goal ?? this.goal),
    bossSet: clearBossSet ? null : (bossSet ?? this.bossSet),
    forks: forks ?? this.forks,
    forkReadyAt: forkReadyAt ?? this.forkReadyAt,
    chainsFound: chainsFound ?? this.chainsFound,
    tints: tints ?? this.tints,
    tintsOwned: tintsOwned ?? this.tintsOwned,
  );

  Map<String, dynamic> toJson() => {
    if (goal != null) 'g': goal,
    if (bossSet != null) 'b': bossSet,
    if (forks.isNotEmpty) 'f': forks,
    if (forkReadyAt.isNotEmpty) 'fa': forkReadyAt,
    if (chainsFound.isNotEmpty) 'c': chainsFound.toList(),
    if (tints.isNotEmpty) 't': tints,
    if (tintsOwned.isNotEmpty) 'to': tintsOwned.toList(),
  };

  /// 꼴이 어긋난 값은 건너뛴다(세이브 하나가 통째로 안 열리면 안 된다).
  factory SkillExtras.fromJson(Object? raw) {
    if (raw is! Map) return const SkillExtras();
    Map<String, int> ints(Object? m) => {
      if (m is Map)
        for (final e in m.entries)
          if (e.value is num && (e.value as num).isFinite)
            '${e.key}': (e.value as num).toInt(),
    };
    List<String> strings(Object? l) => [
      if (l is List)
        for (final v in l)
          if (v is String) v,
    ];
    return SkillExtras(
      goal: raw['g'] is String ? raw['g'] as String : null,
      bossSet: raw['b'] is List ? strings(raw['b']) : null,
      forks: ints(raw['f']),
      forkReadyAt: ints(raw['fa']),
      chainsFound: strings(raw['c']).toSet(),
      tints: {
        if (raw['t'] is Map)
          for (final e in (raw['t'] as Map).entries)
            if (e.value is String) '${e.key}': e.value as String,
      },
      tintsOwned: strings(raw['to']).toSet(),
    );
  }
}
