import 'dart:math' as math;

import 'package:core_models/core_models.dart';

import 'iap_config.dart';

/// 전체 피해가 목표의 [share] 배에 닿으면 열리는 상자 — 그 주에 한 번이라도 공격한 사람 모두 받는다.
typedef WorldBossBox = ({
  double share,
  int fossil,
  int potions,
  int bossEggs,
  IapGrant grant,
});

/// 월드 보스(2026-12-27 사장님 확정, `battle.json → worldBoss`) — 모두가 같은 보스를 한 주(결투 시즌) 동안 함께 친다.
/// ❌ 젤리 금지(매주 되풀이되는 통로 — §2.6) · 순위에는 보상이 없다.
class WorldBossConfig {
  const WorldBossConfig({
    this.attacksPerDay = 0,
    this.teamMax = 3,
    this.attackFossil = 0,
    this.powerExp = 0.3,
    this.damageScale = 1000,
    this.variance = 0.15,
    this.weakMult = 1.3,
    this.maxHitShare = 0.02,
    this.firstGoal = 1,
    this.minGoal = 1,
    this.bosses = const [],
    this.boxes = const [],
  });

  factory WorldBossConfig.fromJson(Map<String, dynamic>? j) {
    if (j == null) return const WorldBossConfig();
    double d(String k, double or) => (j[k] as num?)?.toDouble() ?? or;
    int n(Map<String, dynamic> m, String k) => (m[k] as num?)?.toInt() ?? 0;
    return WorldBossConfig(
      attacksPerDay: n(j, 'attacksPerDay'),
      teamMax: math.max(1, n(j, 'teamMax')),
      attackFossil: n(j, 'attackFossil'),
      powerExp: d('powerExp', 0.3),
      damageScale: d('damageScale', 1000),
      variance: d('variance', 0.15),
      weakMult: d('weakMult', 1.3),
      maxHitShare: d('maxHitShare', 0.02),
      firstGoal: d('firstGoal', 1),
      minGoal: d('minGoal', 1),
      bosses: [
        for (final b in (j['bosses'] as List? ?? const []))
          (
            id: '${(b as Map)['id']}',
            name: LocalizedText.fromJson(
              Map<String, dynamic>.from(b['name'] as Map),
            ),
          ),
      ],
      boxes: [
        for (final b
            in (j['boxes'] as List? ?? const []).cast<Map<String, dynamic>>())
          (
            share: (b['share'] as num).toDouble(),
            fossil: n(b, 'fossil'),
            potions: n(b, 'potions'),
            bossEggs: n(b, 'bossEggs'),
            grant: IapGrant.fromJson(
              b['grant'] as Map<String, dynamic>? ?? const {},
            ),
          ),
      ],
    );
  }

  /// 하루 공격 수. 0 이면 월드 보스가 없다.
  final int attacksPerDay;
  final int teamMax;
  final int attackFossil;

  /// 피해 = [damageScale] × 전투력 합^[powerExp]. 전투력은 유저끼리 수천 배까지 벌어져서 그대로 쓰면
  /// 한 사람이 전체의 40% 를 넣는다(2026-12-27 실제 세이브 112명 측정).
  final double powerExp;
  final double damageScale;
  final double variance;

  /// 이번 주 약점 오행 곤충의 피해 배율.
  final double weakMult;

  /// 한 번의 피해는 목표의 이 비율까지(조작 앱 한 명이 다음 주 목표를 망치지 못하게 — SQL 이 자른다).
  final double maxHitShare;

  /// 첫 주 목표 · 어느 주든 목표의 바닥. 그 밖에는 바로 앞 보스가 받은 전체 피해가 목표다.
  final double firstGoal;
  final double minGoal;
  final List<({String id, LocalizedText name})> bosses;
  final List<WorldBossBox> boxes;

  bool get enabled => attacksPerDay > 0 && bosses.isNotEmpty;

  static int _weekNo(String week) =>
      DateTime.parse('${week}T00:00:00Z').millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay ~/
      7;

  /// [week](시즌 시작 월요일 날짜)의 보스·약점 — 모두에게 같다. 4 × 5 = 20주에 한 바퀴.
  ({String id, LocalizedText name}) bossOf(String week) =>
      bosses[_weekNo(week) % bosses.length];
  Element weakOf(String week) =>
      Element.values[_weekNo(week) % Element.values.length];

  /// 공격 한 번의 피해. [roll] = 0~1.
  double damage(
    Iterable<({double power, Element element})> team,
    Element weak,
    double roll,
  ) {
    var sum = 0.0, weighted = 0.0;
    for (final b in team) {
      final p = math.max(0.0, b.power);
      sum += p;
      weighted += p * (b.element == weak ? weakMult : 1);
    }
    if (sum <= 0) return 0;
    return damageScale *
        math.pow(sum, powerExp) *
        (weighted / sum) *
        (1 + variance * (2 * roll - 1));
  }

  /// 전체 피해 [damage] 로 열린 상자 수.
  int boxesOpen(double damage, double goal) =>
      goal <= 0 ? 0 : boxes.where((b) => damage >= goal * b.share).length;
}
