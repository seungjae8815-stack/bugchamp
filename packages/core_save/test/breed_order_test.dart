import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:test/test.dart';

/// 짝짓기 주문 · 연구 방법·목표·추천 · 찾는 곤충 · 공방 첫 등급업(2026-12-28) — 실제 데이터로 본다.
void main() {
  Map<String, dynamic> read(String f) =>
      jsonDecode(File('../app/assets/data/$f').readAsStringSync())
          as Map<String, dynamic>;
  final pet = PetConfig.fromJson(read('pets.json'));
  final battle = BattleConfig.fromJson(read('battle.json'));
  final run = RunConfig.fromJson(read('run_config.json'));
  final research = ResearchConfig.fromJson(read('research.json'));
  final species = [
    for (final s in read('species.json')['species'] as List)
      Species.fromJson(s as Map<String, dynamic>),
  ];
  final t = DateTime.utc(2026, 12, 30);

  test('주문 — 20주에 처음 20종이 한 번씩, 새 종은 안 나온다', () {
    final seen = {
      for (var w = 0; w < 20; w++)
        breedOrderNow(
          pet,
          battle,
          species,
          t.add(Duration(days: 7 * w)),
        )!.species.id,
    };
    expect(seen, hasLength(20));
    expect(
      species.where((s) => s.wildFromTier > 0).map((s) => s.id).toSet(),
      isNot(anyElement(isIn(seen))),
    );
  });

  test('주문 보상 — 짝짓기로 낳은 성충만, 한 주에 한 번, 젤리 없음', () {
    final o = breedOrderNow(pet, battle, species, t)!;
    IndividualBug bug({bool bred = true, LifeStage stage = LifeStage.adult}) =>
        IndividualBug.fromJson({
          ...IndividualBug.roll(
            rng: Random(1),
            id: 'b',
            species: o.species,
            potential: 1,
          ).toJson(),
          if (bred) 'bd': true,
        }).copyWith(
          element: o.element,
          temperament: o.temperament,
          stage: stage,
          stageSince: t,
        );
    SaveGame with_(IndividualBug b) =>
        SaveGame.initial(createdAt: t).copyWith(bugs: [b]);
    SaveGame? claim(SaveGame s) => claimBreedOrder(s, pet, battle, species, t);

    expect(claim(with_(bug(bred: false))), isNull);
    expect(claim(with_(bug(stage: LifeStage.larva))), isNull);
    final before = with_(bug());
    final s = claim(before)!;
    expect(s.bugs, hasLength(1), reason: '곤충은 그대로 남는다');
    expect(s.growthPotions, pet.breedOrder.potions);
    expect(s.bossEggs, pet.breedOrder.bossEggs);
    expect(
      s.materialCount(MaterialKind.jelly),
      before.materialCount(MaterialKind.jelly),
    );
    expect(claim(s), isNull, reason: '같은 주에 두 번은 안 된다');
  });

  test('찾는 곤충 — 정한 종이 약 15% + 원래 몫, 아직 안 나오는 종은 무시', () {
    final rng = Random(7);
    int hits(String? wish, {int tier = 0}) => [
      for (var i = 0; i < 4000; i++)
        pickWildSpecies(rng, species, run: run, topTier: tier, wish: wish)!.id,
    ].where((id) => id == (wish ?? species.first.id)).length;
    expect(hits(species.first.id) / 4000, closeTo(0.15 + 0.85 / 20, 0.03));
    final later = species.firstWhere((s) => s.wildFromTier > 0).id;
    expect(hits(later), 0);
  });

  test('목표 교리 — 남은 레벨과 추천 연구가 이어진다(선행 연구부터)', () {
    final p = research.doctrines.first;
    final left = research.goalLeft(p.id, const {});
    expect(left, greaterThanOrEqualTo(p.requires.level));
    var s = SaveGame.initial(createdAt: t);
    for (var i = 0; i < left; i++) {
      final id = recommendResearch(s, research, goal: p.id)!;
      expect(research.goalTargets(p.id), contains(id));
      s = s.copyWith(
        researchLevels: {
          ...s.researchLevels,
          id: (s.researchLevels[id] ?? 0) + 1,
        },
      );
    }
    expect(research.goalLeft(p.id, s.researchLevels), 0);
    expect(p.unlocked(s.researchLevels), isTrue);
  });

  test('공방 — 첫 세 등급업만 싸고 넷째부터는 그대로 · 값은 계속 오른다', () {
    final raw = read('forge.json');
    final now = ForgeConfig.fromJson(raw);
    (raw['levelUp'] as Map).remove('earlyMult');
    final old = ForgeConfig.fromJson(raw);
    for (var lv = 0; lv < now.maxLevel; lv++) {
      if (lv < 3) {
        expect(now.levelUpGold(lv), lessThan(old.levelUpGold(lv)));
      } else {
        expect(now.levelUpGold(lv), old.levelUpGold(lv));
      }
      if (lv > 0) {
        expect(now.levelUpGold(lv), greaterThan(now.levelUpGold(lv - 1)));
      }
    }
  });
}
