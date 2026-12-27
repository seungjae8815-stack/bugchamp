import 'dart:convert';
import 'dart:io';

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:test/test.dart';

/// 월드 보스(2026-12-27) — 실제 battle.json 으로 본다.
void main() {
  final battle = BattleConfig.fromJson(
    jsonDecode(File('../app/assets/data/battle.json').readAsStringSync())
        as Map<String, dynamic>,
  );
  final cfg = battle.worldBoss;
  final now = DateTime.utc(2026, 12, 30, 3);
  final base = SaveGame.initial(createdAt: now);

  double hit(double power, {Element e = Element.fire, double roll = 0.5}) =>
      cfg.damage([(power: power, element: e)], Element.water, roll);

  test('강한 유저가 전체를 독차지하지 않는다 — 최고(818만)는 중간(1,213)의 20배 이하', () {
    expect(hit(8179355) / hit(1213), lessThan(20));
    expect(hit(8179355), greaterThan(hit(11880)));
  });

  test('약점 오행은 weakMult 배 · 빈 팀은 0', () {
    expect(
      hit(1000, e: Element.water) / hit(1000),
      closeTo(cfg.weakMult, 1e-9),
    );
    expect(cfg.damage(const [], Element.fire, 0.5), 0);
  });

  test('약한 곤충을 더 넣어서 손해 보지 않는다', () {
    const strong = (power: 1000.0, element: Element.water);
    for (final p in [1.0, 100.0, 1000.0]) {
      expect(
        cfg.damage(
          [strong, (power: p, element: Element.fire)],
          Element.water,
          0.5,
        ),
        greaterThan(cfg.damage([strong], Element.water, 0.5)),
      );
    }
  });

  test('보스·약점은 20주 동안 모든 조합이 한 번씩', () {
    final start = DateTime.utc(2026, 12, 28);
    expect({
      for (var w = 0; w < 20; w++)
        () {
          final id = abyssWeekId(
            start.add(Duration(days: 7 * w, hours: 12)),
            battle,
          );
          return '${cfg.bossOf(id).id}/${cfg.weakOf(id).name}';
        }(),
    }, hasLength(20));
  });

  test('상자 — 새로 열린 것만 받고 두 주까지 기억한다', () {
    final one = claimWorldBossBoxes(base, cfg, '2026-12-28', 1)!;
    expect(one.materialCount(MaterialKind.fossil), 100);
    expect(claimWorldBossBoxes(one, cfg, '2026-12-28', 1), isNull);
    final all = claimWorldBossBoxes(one, cfg, '2026-12-28', 4)!;
    expect(all.materialCount(MaterialKind.fossil), 100);
    expect(all.growthPotions - base.growthPotions, 1);
    expect(all.bossEggs - base.bossEggs, 1);
    final w3 = claimWorldBossBoxes(
      claimWorldBossBoxes(all, cfg, '2027-01-04', 1)!,
      cfg,
      '2027-01-11',
      1,
    )!;
    expect(worldBossBoxesTaken(w3, '2026-12-28'), 0);
    expect(worldBossBoxesTaken(w3, '2027-01-04'), 1);
    expect(
      worldBossBoxesTaken(SaveGame.fromJson(w3.toJson()), '2027-01-11'),
      1,
    );
  });

  test('젤리를 주지 않는다(매주 되풀이되는 통로)', () {
    expect(cfg.boxes, hasLength(4));
    for (final b in cfg.boxes) {
      expect(b.grant.jelly, 0);
    }
  });
}
