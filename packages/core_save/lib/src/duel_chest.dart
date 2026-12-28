import 'dart:math' as math;

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';

import 'iap_grant.dart';
import 'offers.dart';
import 'save_game.dart';

/// 매일 결투 상자(2026-12-27 사장님 확정, `battle.json → duelChest`) — 하루에 결투를 정한 수만큼 끝내면(지든 이기든) 한 번 받는다.
/// 기록은 서버 소유 `ofr` — 판수는 서버가 결투를 확정할 때만 센다. ❌ 젤리 금지(매일 도는 통로 — §2.6).
const kOfferDuelDay = 'dlD'; // 아래 판수를 센 날(기준 시간대 날짜)
const kOfferDuelCount = 'dlN'; // 그날 끝낸 결투 수
const kOfferDuelChest = 'dlC'; // 마지막으로 상자를 받은 날

/// 오늘 끝낸 결투 수.
int duelsToday(SaveGame s, BattleConfig cfg, DateTime now) =>
    s.offers[kOfferDuelDay] == seasonDayKey(cfg, now)
    ? int.tryParse(s.offers[kOfferDuelCount] ?? '') ?? 0
    : 0;

/// 결투 한 경기가 끝났다(서버만 부른다 — 연습 결투는 리그가 닫힌 정산 기간에만 센다).
SaveGame noteDuelDone(SaveGame s, BattleConfig cfg, DateTime now) => s.copyWith(
  offers: {
    ...s.offers,
    kOfferDuelDay: seasonDayKey(cfg, now),
    kOfferDuelCount: '${duelsToday(s, cfg, now) + 1}',
  },
);

bool duelChestClaimed(SaveGame s, BattleConfig cfg, DateTime now) =>
    s.offers[kOfferDuelChest] == seasonDayKey(cfg, now);

bool duelChestReady(SaveGame s, BattleConfig cfg, DateTime now) =>
    cfg.duelChest.fights > 0 &&
    duelsToday(s, cfg, now) >= cfg.duelChest.fights &&
    !duelChestClaimed(s, cfg, now);

/// 상자를 받는다. 아직이거나 오늘 받았으면 null.
SaveGame? claimDuelChest(SaveGame s, BattleConfig cfg, DateTime now) {
  if (!duelChestReady(s, cfg, now)) return null;
  final out = applyGrantGoods(s, cfg.duelChest.grant, null);
  return out.copyWith(
    materials: {
      ...out.materials,
      MaterialKind.fossil:
          (out.materials[MaterialKind.fossil] ?? 0) +
          math.max(0, cfg.duelChest.fossil),
    },
    offers: {...out.offers, kOfferDuelChest: seasonDayKey(cfg, now)},
  );
}
