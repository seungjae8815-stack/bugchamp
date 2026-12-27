import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';

import 'iap_grant.dart';
import 'offers.dart';
import 'save_game.dart';

/// 월드 보스 기록(2026-12-27) — 서버 소유 `ofr`. 공격·상자는 서버 행동 `/worldboss/*` 만 바꾼다.
const kOfferBossDay = 'wbD'; // 아래 횟수를 센 날(기준 시간대 날짜)
const kOfferBossHits = 'wbN'; // 그날 공격한 수(빨간 점용 — 판정은 DB `world_boss_hits`)
const kOfferBossBoxes = 'wbC'; // 받은 상자 수 "주:개수,주:개수"(최근 두 주)

int worldBossHitsToday(SaveGame s, BattleConfig cfg, DateTime now) =>
    s.offers[kOfferBossDay] == seasonDayKey(cfg, now)
    ? int.tryParse(s.offers[kOfferBossHits] ?? '') ?? 0
    : 0;

/// 공격 한 번을 적고 화석을 준다(서버만 부른다). [hits] = DB 가 센 오늘 공격 수.
SaveGame noteWorldBossHit(
  SaveGame s,
  BattleConfig cfg,
  DateTime now, {
  required int hits,
}) => s.copyWith(
  materials: _addFossil(s, cfg.worldBoss.attackFossil),
  offers: {
    ...s.offers,
    kOfferBossDay: seasonDayKey(cfg, now),
    kOfferBossHits: '$hits',
  },
);

Map<MaterialKind, int> _addFossil(SaveGame s, int n) => {
  ...s.materials,
  MaterialKind.fossil: (s.materials[MaterialKind.fossil] ?? 0) + n,
};

Map<String, int> _boxes(SaveGame s) => {
  for (final x in (s.offers[kOfferBossBoxes] ?? '').split(','))
    if (x.split(':') case [final w, final n]) w: int.tryParse(n) ?? 0,
};

/// 그 주 상자를 몇 개까지 받았나.
int worldBossBoxesTaken(SaveGame s, String week) => _boxes(s)[week] ?? 0;

/// 그 주에 열린 상자 [open] 개 중 아직 안 받은 것을 모두 받는다. 없으면 null.
/// 그 주에 공격했는지는 부르는 쪽(서버)이 DB 로 확인한다.
SaveGame? claimWorldBossBoxes(
  SaveGame s,
  WorldBossConfig cfg,
  String week,
  int open, {
  FairyConfig? fairy,
}) {
  final from = worldBossBoxesTaken(s, week);
  if (open <= from) return null;
  var out = s;
  for (final b in cfg.boxes.take(open).skip(from)) {
    out = applyGrantGoods(out, b.grant, fairy);
    out = out.copyWith(
      materials: _addFossil(out, b.fossil),
      growthPotions: out.growthPotions + b.potions,
      bossEggs: out.bossEggs + b.bossEggs,
    );
  }
  final all = {..._boxes(s), week: open};
  final keep = (all.keys.toList()..sort()).reversed.take(2);
  return out.copyWith(
    offers: {
      ...out.offers,
      kOfferBossBoxes: [for (final w in keep) '$w:${all[w]}'].join(','),
    },
  );
}
