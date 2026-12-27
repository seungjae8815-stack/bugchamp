import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:test/test.dart';

/// 보스 알(2026-12-26) — 좋은 것이 나올 확률이 모두 뽑기의 절반 · 자리가 없으면 기다린다.
void main() {
  Map<String, dynamic> read(String f) =>
      jsonDecode(File('../app/assets/data/$f').readAsStringSync())
          as Map<String, dynamic>;
  final run = RunConfig.fromJson(read('run_config.json'));
  final pets = PetConfig.fromJson(read('pets.json'));
  final species = (read('species.json')['species'] as List)
      .cast<Map<String, dynamic>>()
      .map(Species.fromJson)
      .toList();
  final t0 = DateTime.utc(2026, 12, 26);
  final rng = Random(7);
  var seq = 0;
  SaveGame drop(SaveGame s) => dropBossEggs(
    s,
    run: run,
    pet: pets,
    species: species,
    now: t0,
    rng: rng,
    newId: () => 'boss-${seq++}-${rng.nextInt(1 << 31)}',
  );

  test('희귀도·등급이 뽑기 표의 절반, 나머지는 일반', () {
    const n = 8000;
    final eggs = drop(
      SaveGame.initial(createdAt: t0).copyWith(storageCapacity: n, bossEggs: n),
    ).bugs;
    expect(eggs.length, n);
    double share(bool Function(IndividualBug) f) => eggs.where(f).length / n;
    final w = pets.bugRarity.gachaWeights;
    final sum = w.reduce((a, b) => a + b);
    for (final g in Grade.values.skip(1)) {
      expect(
        share((b) => pets.bugRarity.ownRarityOf(b) == g),
        closeTo(w[g.index] / sum / 2, 0.02),
        reason: g.key,
      );
    }
    expect(
      share((b) => pets.bugRarity.ownRarityOf(b) == Grade.common),
      closeTo(0.5, 0.02),
    );
    expect(share((b) => b.potential >= 3), closeTo(0.5, 0.02));
    expect(eggs.every((b) => b.stage == LifeStage.egg), isTrue);
  });

  test('자리가 없으면 아무것도 밀어내지 않고 기다린다 · 빈 만큼만 들어온다', () {
    final s = SaveGame.initial(
      createdAt: t0,
    ).copyWith(storageCapacity: 2, bossEggs: 3);
    final a = drop(s);
    expect((a.bugs.length, a.bossEggs), (2, 1));
    expect(identical(drop(a), a), isTrue);
    expect(SaveGame.fromJson(a.toJson()).bossEggs, 1);
  });
}
