import 'dart:math' as math;

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';

import 'boss_dex.dart';
import 'save_game.dart';
import 'tier_progress.dart';

/// 보스 알(2026-12-26 사장님 확정) — 사냥터 보스를 **처음** 잡으면 알 1개(난이도 4 × 11 = 계정당 44개가 끝).
/// [RunConfig.bossEggGachaChance](0.5) 확률로 뽑기와 똑같은 알(희귀도·등급·이색 표 그대로), 나머지는 일반 희귀도 알 —
/// 그래서 좋은 것이 나올 확률이 모두 뽑기의 절반이다(뽑기하는 의미를 남긴다).
///
/// 처치 때는 [SaveGame.bossEggs] 에 받을 알로 적기만 하고, 채집함에 자리가 있을 때 여기서 꺼낸다 —
/// 가득 찬 채집함에 넣으면 상한 정리가 다른 곤충을 조용히 밀어낸다.
SaveGame dropBossEggs(
  SaveGame s, {
  required RunConfig run,
  required PetConfig pet,
  required List<Species> species,
  required DateTime now,
  required math.Random rng,
  required String Function() newId,
}) {
  final n = math.min(s.bossEggs, s.storageCapacity - s.storageUsed);
  final pool = [
    for (final sp in species)
      if (sp.availableAt(now)) sp,
  ];
  if (n <= 0 || pool.isEmpty) return s;
  final ig = pet.individualGrade;
  final rarity = pet.bugRarity;
  final got = <IndividualBug>[];
  for (var i = 0; i < n; i++) {
    final gacha = rng.nextDouble() < run.bossEggGachaChance;
    var id = newId();
    // 희귀도는 id 로 정해진다(서버가 다시 계산한다) — 일반 알은 일반이 나오는 id 를 고른다.
    while (!gacha &&
        rarity.enabled &&
        BugRarityConfig.pickWith(
              rarity.wildWeights,
              IndividualBug.rarityRollOf(id),
            ) !=
            Grade.common) {
      id = newId();
    }
    got.add(
      IndividualBug.roll(
        id: id,
        // 일반 알은 야생과 같은 규칙(새 종은 보통부터), 뽑기 알은 전 종에서.
        species: gacha
            ? pool[rng.nextInt(pool.length)]
            : pickWildSpecies(rng, pool, run: run, topTier: s.topTier) ??
                  pool.first,
        rng: rng,
        potential: gacha && ig.enabled
            ? ig.gachaPotential(rng.nextDouble())
            : wildPotentialOf(
                pet,
                rng.nextDouble(),
                rng.nextDouble(),
              ).clamp(1, 5),
        variantChance: gacha ? pet.gachaVariantChance : pet.variantWildChance,
      ).copyWith(
        stage: LifeStage.egg,
        stageSince: now,
        fromGacha: gacha,
        newGen: ig.enabled,
      ),
    );
  }
  return s.copyWith(bugs: [...s.bugs, ...got], bossEggs: s.bossEggs - n);
}

/// 서버 업로드 검사 — 이번 업로드로 받을 수 있는 보스 알 수(저장본의 받을 알 + 새로 모은 보스).
int bossEggBudget(
  SaveGame stored,
  SaveGame client,
  RunConfig run,
  RoadmapConfig? roadmap,
) {
  if (run.bossEggGachaChance <= 0) return 0;
  final had = collectedBosses(stored, run, roadmap);
  final has = collectedBosses(client, run, roadmap);
  return stored.bossEggs +
      bossDexSlots(run)
          .where(
            // 가 본 난이도 +1 까지만(그 위는 정상 업로드에 없다).
            (x) =>
                x.tier <= stored.topTier + 1 &&
                has.contains(x.id) &&
                !had.contains(x.id),
          )
          .length;
}
