import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:test/test.dart';

/// 알 드롭 예산(2026-12-26, `docs/_proposal_egg_flow.md`) — 알 수가 **시간**으로 정해진다.
///
/// ⚠️ 이 테스트가 지키는 것: 처치가 빨라져도(굴림 수가 늘어도) 알이 늘지 않는다.
/// 처치당 3% × 곤충 감각(최대 ×13)이던 시절 꺼 둔 8시간에 알 수천 개가 떨어지고 채집함은 50칸이었다.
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
  final t0 = DateTime.utc(2026, 12, 26, 3);

  test('실데이터: 알 예산이 켜져 있고, 곤충 감각을 다 올려도 3배쯤이다', () {
    expect(run.eggBudgetOn, isTrue);
    final spec = run.upgrades[UpgradeKind.bugFind]!;
    expect(spec.valueAt(spec.maxLevel!), inInclusiveRange(2.5, 3.5));
  });

  test('접속 중: 시간당 알 수가 처치 속도와 무관하다 · 신규 부스트는 발견한 종이 적을 때만', () {
    double perHour(double secondsPerKill, {int discovered = 20}) =>
        3600 /
        secondsPerKill *
        eggChanceOnline(
          run,
          bugFind: 1,
          seconds: secondsPerKill,
          discovered: discovered,
        );
    expect(perHour(0.5), closeTo(run.eggsPerHourOnline, 1e-9));
    expect(perHour(30), closeTo(run.eggsPerHourOnline, 1e-9));
    expect(
      perHour(1, discovered: 0),
      closeTo(run.eggsPerHourOnline * run.eggEarlyMult, 1e-9),
    );
    // 오래 못 잡아도 한 번에 알 하나까지.
    expect(
      eggChanceOnline(run, bugFind: 3, seconds: 1e9, discovered: 20),
      lessThanOrEqualTo(1.0),
    );
  });

  test('방치 재료 = 켜 둔 사냥의 idleMaterialShare · 초반은 줄지 않는다', () {
    SaveGame at(int tier, int stage) =>
        SaveGame.initial(createdAt: t0).copyWith(
          lastSeen: t0,
          difficultyTier: tier,
          maxTierReached: tier,
          stageNumber: stage,
        );
    expect(run.idleMaterialShare, 0.3);
    expect(idleMaterialMult(at(0, 1), run), 1);
    final deep = at(3, 1001);
    final mult = 0.3 * materialAmountMult(run, 1000, tier: 3);
    expect(idleMaterialMult(deep, run), closeTo(mult, 1e-6));
    final d = rollIdleDrops(
      save: deep,
      rolls: 20000,
      species: species,
      run: run,
      pet: pets,
      bugFind: 0,
      materialFind: 1,
      seconds: 1,
      now: t0,
      rng: Random(7),
      newId: () => 'x',
    );
    final got = d.materials.values.fold(0, (a, b) => a + b);
    expect(
      got / (20000 * run.materialDropChance * 1.5 * mult),
      closeTo(1, 0.05),
    );
  });

  test('방치: 8시간에 굴림 수가 100배여도 알 수는 같다(상한 약 10개)', () {
    int eggs(int rolls) {
      var n = 0, id = 0;
      for (var seed = 0; seed < 40; seed++) {
        final d = rollIdleDrops(
          save: SaveGame.initial(createdAt: t0).copyWith(lastSeen: t0),
          rolls: rolls,
          species: species,
          run: run,
          pet: pets,
          bugFind: 1,
          materialFind: 0,
          seconds: 8 * 3600,
          now: t0,
          rng: Random(seed),
          newId: () => 'e${id++}',
        );
        n += d.bugs.length + d.blocked;
      }
      return n;
    }

    final want = run.eggsPerHourOffline * 8 * 40;
    expect(eggs(500), closeTo(want, want * 0.2));
    expect(eggs(50000), closeTo(want, want * 0.2));
  });

  test('희귀 천장: 희귀 이상 없이 알이 문턱만큼 나왔으면 다음 알은 희귀 이상 — 드롭을 강제하지는 않는다', () {
    final due = SaveGame.initial(
      createdAt: t0,
    ).copyWith(lastSeen: t0, rarePity: run.rarePityEggs);
    var id = 0;
    final none = rollIdleDrops(
      save: due,
      rolls: 100,
      species: species,
      run: run,
      pet: pets,
      bugFind: 1,
      materialFind: 0,
      seconds: 0, // 지난 시간이 없으면 천장이 차 있어도 알은 없다
      now: t0,
      rng: Random(1),
      newId: () => 'p${id++}',
    );
    expect(none.bugs, isEmpty);
    final d = rollIdleDrops(
      save: due,
      rolls: 100,
      species: species,
      run: run,
      pet: pets,
      bugFind: 1,
      materialFind: 0,
      seconds: 3600.0 * 100,
      now: t0,
      rng: Random(1),
      newId: () => 'q${id++}',
    );
    final byId = {for (final s in species) s.id: s};
    final first = d.bugs.first;
    expect(
      pets.rarityOf(first, byId[first.speciesId]!).index,
      greaterThanOrEqualTo(Grade.rare.index),
    );
  });
}
