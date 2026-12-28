import 'dart:math' as math;

import 'package:core_run/core_run.dart';

import 'save_game.dart';

/// 켜 둔 사냥에 곱하는 배율 묶음 — 강화 갈림길 · 심연 축복(2026-12-28 사장님 확정) · 주간 변이.
/// 앱은 [huntMods] 하나만 몬스터 체력·위협·내 능력치에 곱한다. 방치 정산·선물·결투에는 안 들어간다.

/// 갈림길 저장 키.
String upgradeForkKey(UpgradeKind kind, int at) => '${kind.key}@$at';

/// 고를 수 있는데 아직 안 고른 갈림길 레벨(낮은 것부터).
List<int> openUpgradeForks(SaveGame s, RunConfig run, UpgradeKind kind) => [
  for (final at in [...?run.upgradeForks[kind]?.keys]..sort())
    if (s.upgradeLevel(kind) >= at &&
        s.upgradeForks[upgradeForkKey(kind, at)] == null)
      at,
];

/// 갈림길 고르기 — 첫 선택은 바로, 다시 고르면 [RunConfig.upgradeForkRepickHours] 뒤에 켜진다(무료).
/// 못 고르면(없는 갈림길·레벨 부족) null, 같은 것을 다시 고르면 그대로.
SaveGame? chooseUpgradeFork(
  SaveGame s,
  RunConfig run,
  UpgradeKind kind,
  int at,
  int option,
  DateTime now,
) {
  final options = run.upgradeForks[kind]?[at];
  if (options == null || option < 0 || option >= options.length) return null;
  if (s.upgradeLevel(kind) < at) return null;
  final key = upgradeForkKey(kind, at);
  final had = s.upgradeForks[key];
  if (had == option) return s;
  final sec = _sec(now);
  return s.copyWith(
    upgradeForks: {...s.upgradeForks, key: option},
    upgradeForkReadyAt: had == null
        ? null
        : {
            for (final e in s.upgradeForkReadyAt.entries)
              if (e.value > sec) e.key: e.value,
            key: sec + (run.upgradeForkRepickHours * 3600).round(),
          },
  );
}

int _sec(DateTime t) => t.toUtc().millisecondsSinceEpoch ~/ 1000;

/// 지금 켜져 있는 갈림길 — 그 레벨에 닿아 있고 다시 고르기 대기가 끝난 것만.
Iterable<AbyssMutation> activeUpgradeForks(
  SaveGame s,
  RunConfig run,
  DateTime now,
) sync* {
  if (s.upgradeForks.isEmpty) return;
  final sec = _sec(now);
  for (final line in run.upgradeForks.entries) {
    for (final f in line.value.entries) {
      final key = upgradeForkKey(line.key, f.key);
      final pick = s.upgradeForks[key];
      if (pick == null || pick < 0 || pick >= f.value.length) continue;
      if (s.upgradeLevel(line.key) < f.key) continue;
      if ((s.upgradeForkReadyAt[key] ?? 0) > sec) continue;
      yield f.value[pick];
    }
  }
}

/// [week] 의 [floor] 층(10의 배수) 축복 후보 3장 — 계정·주·층마다 정해진 값(다시 굴릴 수 없다). 앱·서버 공용.
List<AbyssMutation> abyssBlessingOffer(
  AbyssConfig cfg, {
  required int accountSeed,
  required String week,
  required int floor,
}) {
  final day = DateTime.tryParse('${week}T00:00:00Z');
  if (day == null) return const [];
  final rng = math.Random(
    (accountSeed * 31 + day.millisecondsSinceEpoch ~/ 86400000 * 1009 + floor) &
        0x3fffffff,
  );
  return ([...cfg.blessings]..shuffle(rng)).take(3).toList();
}

int _accountSeed(SaveGame s) => s.createdAt.millisecondsSinceEpoch ~/ 1000;

/// 이번 주에 깼는데 아직 축복을 안 고른 층(낮은 것부터).
List<int> pendingBlessingFloors(SaveGame s, RunConfig run) {
  final every = run.abyss.milestoneEvery;
  if (run.abyss.blessings.isEmpty || every <= 0 || s.abyssWeek == null) {
    return const [];
  }
  return [
    for (var f = every; f <= s.abyssWeekTop; f += every)
      if (!s.abyssBlessings.containsKey('$f')) f,
  ];
}

/// [s] 의 [floor] 층 후보 3장.
List<AbyssMutation> blessingOfferOf(SaveGame s, RunConfig run, int floor) =>
    abyssBlessingOffer(
      run.abyss,
      accountSeed: _accountSeed(s),
      week: s.abyssWeek ?? '',
      floor: floor,
    );

/// 축복 [id] 고르기 — 아직 안 고른 층이고 후보에 있어야 한다. 아니면 null.
SaveGame? pickBlessing(SaveGame s, RunConfig run, int floor, String id) =>
    !pendingBlessingFloors(s, run).contains(floor) ||
        !blessingOfferOf(s, run, floor).any((b) => b.id == id)
    ? null
    : s.copyWith(abyssBlessings: {...s.abyssBlessings, '$floor': id});

/// 업로드된 축복을 규칙 안으로(서버) — 깬 층([top] 까지)의 후보에 있던 카드만, 이미 고른 것([kept])은 못 바꾼다.
Map<String, String> enforceBlessings(
  AbyssConfig cfg,
  Map<String, String> client, {
  required Map<String, String> kept,
  required int accountSeed,
  required String week,
  required int top,
}) {
  final out = <String, String>{};
  if (cfg.milestoneEvery <= 0) return out;
  for (var f = cfg.milestoneEvery; f <= top; f += cfg.milestoneEvery) {
    // 이미 인정한 축복은 다시 재지 않는다 — 카드 목록을 고쳐 배포해도 그 주에 고른 것이 사라지지 않게.
    final had = kept['$f'];
    if (had != null && cfg.blessings.any((b) => b.id == had)) {
      out['$f'] = had;
      continue;
    }
    final id = client['$f'];
    if (id == null) continue;
    final offer = abyssBlessingOffer(
      cfg,
      accountSeed: accountSeed,
      week: week,
      floor: f,
    );
    if (offer.any((b) => b.id == id)) out['$f'] = id;
  }
  return out;
}

/// 지금 사냥에 곱할 배율 — 갈림길(늘) × 심연 안이면 [mutation](주간 변이, 길들인 값) × 축복. 없으면 null.
AbyssMutation? huntMods(
  SaveGame s,
  RunConfig run,
  DateTime now, {
  AbyssMutation? mutation,
}) => AbyssMutation.combine([
  ...activeUpgradeForks(s, run, now),
  if (s.inAbyss) ...[
    mutation,
    for (final id in s.abyssBlessings.values) run.abyss.blessing(id),
  ],
]);
