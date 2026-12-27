import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:test/test.dart';

Map<String, dynamic> _read(String f) =>
    jsonDecode(File('../app/assets/data/$f').readAsStringSync())
        as Map<String, dynamic>;

/// 새 곤충 10종(2026-12-27) — 보통부터 야생에, 합쳐서 정해진 몫만 · 도감 비례 보너스는 20종까지.
void main() {
  final species = [
    for (final s in _read('species.json')['species'] as List)
      Species.fromJson(s as Map<String, dynamic>),
  ];
  final run = RunConfig.fromJson(_read('run_config.json'));

  Map<String, int> roll(int topTier, int n) {
    final rng = Random(7);
    final got = <String, int>{};
    for (var i = 0; i < n; i++) {
      final s = pickWildSpecies(rng, species, run: run, topTier: topTier)!;
      got[s.id] = (got[s.id] ?? 0) + 1;
    }
    return got;
  }

  test('쉬움에서는 새 종이 안 나오고, 보통부터 합쳐 20% · 종마다 고르게', () {
    final later = {
      for (final s in species)
        if (s.wildFromTier > 0) s.id,
    };
    expect(roll(0, 20000).keys.toSet().intersection(later), isEmpty);
    const n = 60000;
    for (final tier in [1, 3]) {
      final got = roll(tier, n);
      expect(got.length, species.length);
      for (final e in got.entries) {
        final want = later.contains(e.key) ? 0.02 : 0.04;
        expect(e.value / n, closeTo(want, 0.004), reason: e.key);
      }
    }
  });

  test('도감 비례 보너스는 20종 몫까지만', () {
    final dex = DexConfig.fromJson(_read('dex.json'));
    const s = CharacterStats(
      attack: 100,
      maxHp: 100,
      rewardMultiplier: 1,
      attackSpeed: 1,
      critChance: 0,
      critDamage: 1,
      bossDamage: 1,
      defense: 0,
      hpRegen: 0,
      xpMultiplier: 1,
      bugFind: 1,
      materialFind: 1,
      evade: 0,
      boostBonus: 0,
    );
    final a = dex.apply(s, 20, 20), b = dex.apply(s, 30, 30);
    expect(a.attack, closeTo(130, 1e-9));
    expect(b.attack, a.attack);
    expect(b.maxHp, a.maxHp);
    expect(b.rewardMultiplier, a.rewardMultiplier);
    expect(dex.apply(s, 5, 5).attack, lessThan(a.attack));
  });
}
