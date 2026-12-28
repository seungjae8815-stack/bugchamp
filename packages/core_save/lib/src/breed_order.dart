import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';

import 'abyss_progress.dart';
import 'save_game.dart';

/// 짝짓기 주문(2026-12-28)의 기록 — 서버 소유 `ofr`: 마지막으로 보상을 받은 주.
const kOfferBreedOrder = 'boW';

/// 이번 주 주문(꺼졌으면 null). 주 경계 = 결투 시즌(월 09시).
BreedOrder? breedOrderNow(
  PetConfig pet,
  BattleConfig battle,
  List<Species> all,
  DateTime now,
) => pet.breedOrder.orderOf(abyssWeekId(now, battle), all);

bool breedOrderClaimed(SaveGame s, BreedOrder o) =>
    s.offers[kOfferBreedOrder] == o.week;

/// 짝짓기로 낳은 곤충인가 — 표식이 생기기 전 자식은 혈통 특성(짝짓기로만 생긴다)으로 알아본다.
bool isBredBug(IndividualBug b) => b.bred || !b.trait.isNone;

/// 주문에 맞는 곤충(성충 — 시간이 지나 자란 것까지). 없으면 null.
IndividualBug? breedOrderMatch(
  SaveGame s,
  BreedOrder o,
  PetConfig pet,
  DateTime now,
) => s.bugs
    .where(
      (b) =>
          b.speciesId == o.species.id &&
          b.element == o.element &&
          b.temperament == o.temperament &&
          isBredBug(b) &&
          effectiveStage(b.stage, b.stageSince, now, pet) == LifeStage.adult,
    )
    .firstOrNull;

/// 보상을 받는다(서버만 — `/offer/claim` kind `breedOrder`). 이미 받았거나 맞는 곤충이 없으면 null.
SaveGame? claimBreedOrder(
  SaveGame s,
  PetConfig pet,
  BattleConfig battle,
  List<Species> all,
  DateTime now,
) {
  final o = breedOrderNow(pet, battle, all, now);
  if (o == null ||
      breedOrderClaimed(s, o) ||
      breedOrderMatch(s, o, pet, now) == null) {
    return null;
  }
  final r = pet.breedOrder;
  return s.copyWith(
    bossEggs: s.bossEggs + r.bossEggs,
    growthPotions: s.growthPotions + r.potions,
    materials: {
      ...s.materials,
      MaterialKind.fossil: s.materialCount(MaterialKind.fossil) + r.fossil,
    },
    offers: {...s.offers, kOfferBreedOrder: o.week},
  );
}
