import 'dart:math' as math;

import 'package:core_models/core_models.dart';

/// 이번 주 주문이 바라는 곤충.
typedef BreedOrder = ({
  String week,
  Species species,
  Element element,
  Temperament temperament,
});

/// 짝짓기 주문(2026-12-28 사장님 확정, `pets.json → breedOrder`) — 매주 모두에게 같은 주문 하나.
/// 짝짓기로 낳아 성충까지 키운 곤충이 종·오행·기질에 모두 맞으면 보상을 받는다(곤충은 그대로 가진다).
/// ❌ 되풀이되는 통로라 젤리는 주지 않는다(§2.6).
class BreedOrderConfig {
  const BreedOrderConfig({
    this.bossEggs = 0,
    this.potions = 0,
    this.fossil = 0,
  });

  final int bossEggs;
  final int potions;
  final int fossil;

  bool get enabled => bossEggs + potions + fossil > 0;

  /// [weekId](결투 시즌 시작 날짜)의 주문 — 처음부터 야생에 나오는 종만 돈다(늦게 열리는 종이면 신규 유저가 못 맞춘다).
  BreedOrder? orderOf(String? weekId, List<Species> all) {
    final day = weekId == null
        ? null
        : DateTime.tryParse('${weekId}T00:00:00Z');
    final pool = [
      for (final s in all)
        if (s.wildFromTier == 0 && s.availableFrom == null) s,
    ];
    if (!enabled || day == null || pool.isEmpty) return null;
    final week = day.millisecondsSinceEpoch ~/ (7 * 86400000);
    // 종 수와 서로소인 보폭 — 이번 주 곤충(뽑기)과 겹치지 않게 다른 값에서 시작한다.
    var step = 11;
    while (step.gcd(pool.length) != 1) {
      step++;
    }
    final rng = math.Random(week * 7919);
    return (
      week: weekId!,
      species: pool[(week * step) % pool.length],
      element: Element.values[rng.nextInt(Element.values.length)],
      temperament: Temperament.values[rng.nextInt(Temperament.values.length)],
    );
  }

  factory BreedOrderConfig.fromJson(Map<String, dynamic>? j) =>
      BreedOrderConfig(
        bossEggs: (j?['bossEggs'] as num?)?.toInt() ?? 0,
        potions: (j?['potions'] as num?)?.toInt() ?? 0,
        fossil: (j?['fossil'] as num?)?.toInt() ?? 0,
      );
}
