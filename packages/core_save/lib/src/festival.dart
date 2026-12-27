import 'dart:math' as math;

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';

import 'duel_chest.dart';
import 'iap_grant.dart';
import 'offers.dart';
import 'save_game.dart';

/// 숲 축제(2026-12-27, `missions.json → festival`) — 도토리·산 개수·오늘 받은 할 일은 모두 서버 소유 `ofr` 에 적는다.
/// 받기·교환은 서버 행동 `/offer/claim`(kind `festival` · `festival:<물건 id>`)만 바꾼다.
const kOfferFestRound = 'fsR'; // 아래 기록이 속한 회차(1부터)
const kOfferFestPoints = 'fsP'; // 가진 도토리
const kOfferFestBuys = 'fsB'; // 이번 회차에 산 개수("egg:1,potion:2")
const kOfferFestDay = 'fsD'; // 아래 두 값이 속한 날(기준 시간대 날짜)
const kOfferFestBase = 'fsM'; // 그날 시작할 때의 받은 미션 수
const kOfferFestTasks = 'fsT'; // 그날 받은 할 일 id, 쉼표로 이음

/// 지금 열린 축제(없으면 null). [open] = 할 일을 할 수 있는 기간 · false 면 교환만.
/// [daysLeft] = 이 기간(할 일 또는 교환)이 오늘 포함 며칠 남았나.
({int round, bool open, int daysLeft})? festivalAt(
  FestivalConfig cfg,
  BattleConfig battle,
  DateTime now,
) {
  final from = DateTime.tryParse('${cfg.from}T00:00:00Z');
  if (from == null || cfg.days <= 0 || cfg.everyDays < cfg.days) return null;
  final today = DateTime.parse('${seasonDayKey(battle, now)}T00:00:00Z');
  final d = today.difference(from).inDays;
  if (d < 0) return null;
  final into = d % cfg.everyDays;
  final round = d ~/ cfg.everyDays + 1;
  if (into < cfg.days) {
    return (round: round, open: true, daysLeft: cfg.days - into);
  }
  final shop = cfg.days + cfg.shopDays - into;
  return shop > 0 ? (round: round, open: false, daysLeft: shop) : null;
}

int _missionsTaken(SaveGame s) {
  var n = 0;
  for (final e in s.missionClaims.entries) {
    if (e.key != kMissionSwapKey) n += e.value;
  }
  return n;
}

/// 새 회차·새 날이면 기록을 새로 연다(멱등). 서버는 업로드를 합치기 **전에** 저장본에, 앱은 저장할 때마다 부른다.
/// [before] = 이번 저장 직전의 세이브 — 오늘 처음 저장이 미션 받기일 때 그 미션까지 세려고 기준을 여기서 잰다.
SaveGame noteFestivalDay(
  SaveGame s,
  FestivalConfig cfg,
  BattleConfig battle,
  DateTime now, {
  SaveGame? before,
}) {
  final f = festivalAt(cfg, battle, now);
  if (f == null) return s;
  final day = seasonDayKey(battle, now);
  final newRound = s.offers[kOfferFestRound] != '${f.round}';
  if (!newRound && s.offers[kOfferFestDay] == day) return s;
  final o = {...s.offers}..remove(kOfferFestTasks);
  if (newRound) {
    o
      ..remove(kOfferFestPoints)
      ..remove(kOfferFestBuys);
  }
  o[kOfferFestRound] = '${f.round}';
  o[kOfferFestDay] = day;
  o[kOfferFestBase] = '${_missionsTaken(before ?? s)}';
  return s.copyWith(offers: o);
}

int festivalPoints(SaveGame s) =>
    int.tryParse(s.offers[kOfferFestPoints] ?? '') ?? 0;

/// 이번 회차에 [id] 를 산 횟수.
int festivalBought(SaveGame s, String id) {
  for (final x in (s.offers[kOfferFestBuys] ?? '').split(',')) {
    final kv = x.split(':');
    if (kv.length == 2 && kv.first == id) return int.tryParse(kv.last) ?? 0;
  }
  return 0;
}

Set<String> _tasksTaken(SaveGame s) =>
    (s.offers[kOfferFestTasks] ?? '').split(',').toSet()..remove('');

bool festivalTaskTaken(SaveGame s, FestivalTask t) =>
    _tasksTaken(s).contains(t.id);

/// 할 일 [t] 의 오늘 진행 값.
int festivalProgress(
  SaveGame s,
  FestivalTask t,
  BattleConfig battle,
  DateTime now,
) => switch (t.kind) {
  'login' => 1,
  'missions' => math.max(
    0,
    _missionsTaken(s) -
        (int.tryParse(s.offers[kOfferFestBase] ?? '') ?? _missionsTaken(s)),
  ),
  'duels' => duelsToday(s, battle, now),
  _ => 0,
};

/// 지금 받을 수 있는 할 일([noteFestivalDay] 를 거친 세이브).
List<FestivalTask> festivalClaimable(
  SaveGame s,
  FestivalConfig cfg,
  BattleConfig battle,
  DateTime now,
) => festivalAt(cfg, battle, now)?.open != true
    ? const []
    : [
        for (final t in cfg.tasks)
          if (!festivalTaskTaken(s, t) &&
              festivalProgress(s, t, battle, now) >= t.goal)
            t,
      ];

/// 다 한 할 일의 도토리를 모두 받는다. 없으면 null.
SaveGame? claimFestival(
  SaveGame s,
  FestivalConfig cfg,
  BattleConfig battle,
  DateTime now,
) {
  final cur = noteFestivalDay(s, cfg, battle, now);
  final done = festivalClaimable(cur, cfg, battle, now);
  if (done.isEmpty) return null;
  return cur.copyWith(
    offers: {
      ...cur.offers,
      kOfferFestPoints:
          '${festivalPoints(cur) + done.fold(0, (a, t) => a + t.points)}',
      kOfferFestTasks: {
        ..._tasksTaken(cur),
        for (final t in done) t.id,
      }.join(','),
    },
  );
}

/// 도토리로 [id] 하나를 바꾼다. 기간 밖 · 도토리 부족 · 다 샀으면 null.
SaveGame? buyFestival(
  SaveGame s,
  FestivalConfig cfg,
  BattleConfig battle,
  DateTime now,
  String id, {
  FairyConfig? fairy,
}) {
  final item = cfg.item(id);
  if (item == null || festivalAt(cfg, battle, now) == null) return null;
  final cur = noteFestivalDay(s, cfg, battle, now);
  if (festivalPoints(cur) < item.price ||
      festivalBought(cur, id) >= item.limit ||
      (item.grant.hasFairy && fairy == null)) {
    return null;
  }
  final out = applyGrantGoods(cur, item.grant, fairy);
  return out.copyWith(
    bossEggs: out.bossEggs + item.bossEggs,
    growthPotions: out.growthPotions + item.potions,
    materials: item.fossil <= 0
        ? null
        : {
            ...out.materials,
            MaterialKind.fossil:
                (out.materials[MaterialKind.fossil] ?? 0) + item.fossil,
          },
    offers: {
      ...out.offers,
      kOfferFestPoints: '${festivalPoints(cur) - item.price}',
      kOfferFestBuys: [
        for (final e in cfg.shop)
          if (festivalBought(cur, e.id) + (e.id == id ? 1 : 0) case final n
              when n > 0)
            '${e.id}:$n',
      ].join(','),
    },
  );
}
