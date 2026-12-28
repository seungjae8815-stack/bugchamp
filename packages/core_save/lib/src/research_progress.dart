import 'dart:math' as math;

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';

import 'save_game.dart';
import 'tier_progress.dart';

/// 연구소 진행 규칙(설계 `docs/superpowers/specs/2026-10-22-research-lab-design.md`) —
/// **가격 · 시작 · 완료 · 즉시 완료 · 칸 구매 · 표본 드롭**.
///
/// 규칙이 여기 한 곳에만 있다(앱·서버 공용 — 스킬 [SkillOp] 과 같은 이유).
/// 시간은 인자로, 무작위는 주입된 [math.Random] 으로만 쓴다(§5 결정론).

/// 연구 액션 결과. 실패면 [save] 가 null 이고 [error] 에 사유 키.
class ResearchOp {
  const ResearchOp.ok(SaveGame this.save, {this.extra = const {}})
    : error = null;
  const ResearchOp.fail(String this.error) : save = null, extra = const {};

  final SaveGame? save;
  final String? error;
  final Map<String, Object?> extra;

  bool get isOk => save != null;
}

/// 표본이 나오는 곳.
enum ResearchDropSource { elite, bossFirst, bossRepeat }

/// 연구 한 단계를 시작하는 값. [materialsEach] 는 일반 재료([kRegularMaterials]) **각각** 낸다.
class ResearchPrice {
  const ResearchPrice({
    required this.samples,
    required this.gold,
    required this.materialsEach,
    required this.fossil,
    required this.time,
    required this.level,
    this.mode = ResearchMode.normal,
  });

  final int samples;
  final int gold;
  final int materialsEach;
  final int fossil;
  final Duration time;

  /// 이번에 올리는 레벨(현재 + 1).
  final int level;

  /// 이 값을 매긴 연구 방법(2026-12-28).
  final ResearchMode mode;
}

/// 연구 [id] 의 다음 레벨 값. 골드·재료는 **가 본 최고 자리** 사냥 분치라 호출자가
/// [huntAtTop] 으로 계산해 준다(지금 서 있는 사냥터로 재면 내려가 싸게 사는 길이 생긴다).
/// 시간에는 연구 시간 단축 효과를 넣는다(최소 1초).
ResearchPrice researchPrice(
  SaveGame s,
  ResearchConfig cfg,
  String id, {
  required ({int gold, int materialsEach}) Function(double minutes) huntAtTop,
  // 연구 패스가 켜져 있나(2026-10-25 — 시간 −[ResearchConfig.passTimeCut]). 시작하는 순간 기준.
  bool pass = false,
  // 시작하는 주(`abyssWeekId` — 결투 시즌 주). 주간 연구 주제(2026-11-15)를 고른다. null = 주제 없음.
  String? weekId,
  ResearchMode mode = ResearchMode.normal,
}) {
  final def = cfg.byId(id)!;
  final level = (s.researchLevels[id] ?? 0) + 1;
  final cost = cfg.costAt(def, level);
  final cut = researchTimeCut(
    cfg,
    s.researchLevels,
    pass: pass,
    doctrines: s.researchDoctrines,
  );
  // 절약 학파 · 화석 절약 교리(2026-11-16) — 골드·재료·화석 비용을 줄인다 · 시간 학파는 표본 비용([ResearchConfig.samplesAt]).
  final fx = researchFxOf(s, cfg);
  final costCut = fx.of(ResearchEffect.researchCost);
  final fossilCut = fx.of(ResearchEffect.fossilCost);
  final base = cfg.timeAt(def, level);
  final mult = cfg.timeMultOf(
    def,
    level,
    seed: researchSeedOf(s),
    weekId: weekId,
  );
  final ms = (base.inMilliseconds * (1 - cut) * mult * cfg.modeMult(mode).time)
      .round();
  return ResearchPrice(
    samples: cfg.samplesAt(def, level, fx, mode: mode),
    gold: cost.goldMinutes > 0
        ? huntAtTop(cost.goldMinutes * (1 - costCut)).gold
        : 0,
    materialsEach: cost.materialMinutes > 0
        ? huntAtTop(cost.materialMinutes * (1 - costCut)).materialsEach
        : 0,
    fossil: (cost.fossil * (1 - fossilCut)).round(),
    time: Duration(milliseconds: math.max(1000, ms)),
    level: level,
    mode: mode,
  );
}

/// 이 세이브의 연구 효과 — 연구 레벨([levels] 를 주면 그것) + 켜진 교리 + 공명. 앱·서버 공용.
ResearchEffects researchFxOf(
  SaveGame s,
  ResearchConfig cfg, {
  Map<String, int>? levels,
}) => researchEffects(
  cfg,
  levels ?? s.researchLevels,
  doctrines: s.researchDoctrines,
);

/// 바꾸는 중인 교리 중 켜질 시각이 지난 것을 켠다(멱등 — 앱 저장·서버 업로드 병합이 같은 함수).
SaveGame settleDoctrines(SaveGame s, DateTime now) {
  if (s.researchDoctrinePending.isEmpty) return s;
  final ms = now.millisecondsSinceEpoch;
  final active = Map<String, String>.from(s.researchDoctrines);
  final pending = Map<String, String>.from(s.researchDoctrinePending);
  final at = Map<String, int>.from(s.researchDoctrineAt);
  var changed = false;
  for (final pair in s.researchDoctrinePending.keys) {
    if ((at[pair] ?? 0) > ms) continue;
    active[pair] = pending.remove(pair)!;
    at.remove(pair);
    changed = true;
  }
  if (!changed) return s;
  return s.copyWith(
    researchDoctrines: active,
    researchDoctrinePending: pending,
    researchDoctrineAt: at,
  );
}

/// 갈림길 교리 고르기(2026-11-16 사장님 확정 — 다시 고르기 = 무료 + 대기). 서버 `/research/doctrine` 이 이 함수로 판정한다.
///
/// - 그 짝에서 처음 고르면 바로 켜진다.
/// - 다른 쪽으로 바꾸면 지금 교리가 꺼지고 [ResearchConfig.doctrineRespecSeconds] 뒤에 새 교리가 켜진다(그동안 그 짝은 효과 없음).
///   대기 중에 또 바꾸면 처음부터 다시 기다린다.
/// - [instant] = 대기 중인 교리를 젤리로 바로 켠다(값표 [ResearchConfig.instantJelly] — 연구 즉시 완료와 같다).
/// 실패: `unknown_doctrine` · `locked` · `already` · `not_pending` · `not_enough_jelly`. 성공하면 `extra['jelly']` = 쓴 젤리.
ResearchOp chooseDoctrine(
  SaveGame s,
  ResearchConfig cfg,
  String pairId,
  String doctrineId,
  DateTime now, {
  bool instant = false,
}) {
  final pair = cfg.doctrinePair(pairId);
  if (pair == null || pair.side(doctrineId) == null) {
    return const ResearchOp.fail('unknown_doctrine');
  }
  if (!pair.unlocked(s.researchLevels)) return const ResearchOp.fail('locked');
  s = settleDoctrines(s, now);
  final active = Map<String, String>.from(s.researchDoctrines);
  final pending = Map<String, String>.from(s.researchDoctrinePending);
  final at = Map<String, int>.from(s.researchDoctrineAt);
  if (instant) {
    if (pending[pairId] != doctrineId) {
      return const ResearchOp.fail('not_pending');
    }
    final left = Duration(
      milliseconds: (at[pairId] ?? 0) - now.millisecondsSinceEpoch,
    );
    final cost = cfg.instantJelly(left);
    final have = s.materialCount(MaterialKind.jelly);
    if (have < cost) return const ResearchOp.fail('not_enough_jelly');
    active[pairId] = doctrineId;
    pending.remove(pairId);
    at.remove(pairId);
    return ResearchOp.ok(
      s.copyWith(
        materials: Map<MaterialKind, int>.from(s.materials)
          ..[MaterialKind.jelly] = have - cost,
        researchDoctrines: active,
        researchDoctrinePending: pending,
        researchDoctrineAt: at,
      ),
      extra: {'jelly': cost},
    );
  }
  if (active[pairId] == doctrineId || pending[pairId] == doctrineId) {
    return const ResearchOp.fail('already');
  }
  if (active[pairId] == null && pending[pairId] == null) {
    active[pairId] = doctrineId;
  } else {
    active.remove(pairId);
    pending[pairId] = doctrineId;
    at[pairId] = now.millisecondsSinceEpoch + cfg.doctrineRespecSeconds * 1000;
  }
  return ResearchOp.ok(
    s.copyWith(
      researchDoctrines: active,
      researchDoctrinePending: pending,
      researchDoctrineAt: at,
    ),
    extra: const {'jelly': 0},
  );
}

/// 영감 판정 seed(2026-11-15, [ResearchConfig.inspiredAt]) — 계정(세이브 생성 시각 초). 앱·서버 공용.
int researchSeedOf(SaveGame s) => s.createdAt.millisecondsSinceEpoch ~/ 1000;

/// 연구 시작 — 재화를 쓰고 칸에 건다. 실패하면 세이브는 그대로.
ResearchOp startResearch(
  SaveGame s,
  ResearchConfig cfg,
  String id,
  DateTime now,
  ResearchPrice price,
) {
  final def = cfg.byId(id);
  if (def == null) return const ResearchOp.fail('unknown_research');
  final lv = s.researchLevels[id] ?? 0;
  if (lv >= def.maxLevel) return const ResearchOp.fail('max_level');
  if (price.level != lv + 1) return const ResearchOp.fail('stale_price');
  final req = def.requires;
  if (req != null && (s.researchLevels[req.id] ?? 0) < req.level) {
    return const ResearchOp.fail('locked');
  }
  if (s.researchSlots.any((r) => r.id == id)) {
    return const ResearchOp.fail('already_running');
  }
  if (s.researchSlots.length >=
      cfg.slotsFor(s.topTier, s.researchSlotsBought, abyss: s.abyssUnlocked)) {
    return const ResearchOp.fail('slots_full');
  }
  if (price.samples < 0 ||
      price.gold < 0 ||
      price.materialsEach < 0 ||
      price.fossil < 0) {
    return const ResearchOp.fail('not_enough');
  }
  if (s.researchSamples < price.samples ||
      s.gold < price.gold ||
      s.materialCount(MaterialKind.fossil) < price.fossil ||
      kRegularMaterials.any((m) => s.materialCount(m) < price.materialsEach)) {
    return const ResearchOp.fail('not_enough');
  }
  final mats = Map<MaterialKind, int>.from(s.materials);
  for (final m in kRegularMaterials) {
    mats[m] = (mats[m] ?? 0) - price.materialsEach;
  }
  if (price.fossil > 0) {
    mats[MaterialKind.fossil] = (mats[MaterialKind.fossil] ?? 0) - price.fossil;
  }
  return ResearchOp.ok(
    s.copyWith(
      gold: s.gold - price.gold,
      materials: mats,
      researchSamples: s.researchSamples - price.samples,
      researchSlots: [
        ...s.researchSlots,
        ResearchSlot(
          id: id,
          level: price.level,
          endsAt: now.toUtc().add(price.time),
        ),
      ],
      researchModes: _withMode(s, id, price.level, price.mode),
    ),
  );
}

/// `rsM` 열쇠 — 연구·레벨마다 고른 방법(보통이면 안 적는다).
String researchModeKey(String id, int level) => '$id:$level';

/// 연구 [id] Lv [level] 을 시작한 방법.
ResearchMode researchModeOf(SaveGame s, String id, int level) {
  final i = s.researchModes[researchModeKey(id, level)] ?? 0;
  return i > 0 && i < ResearchMode.values.length
      ? ResearchMode.values[i]
      : ResearchMode.normal;
}

/// 서버가 다음 업로드에서 시작·완료를 함께 재야 해서 최근 [kResearchModeKeep] 레벨 몫만 남긴다.
Map<String, int> _withMode(SaveGame s, String id, int level, ResearchMode m) {
  final out = pruneResearchModes(s.researchModes, {
    ...s.researchLevels,
    id: level - 1,
  });
  if (m != ResearchMode.normal) out[researchModeKey(id, level)] = m.index;
  return out;
}

/// 한 연구에서 남겨 두는 방법 기록 수 — 오프라인으로 몇 레벨을 끝내고 한꺼번에 올려도 서버가 값을 안다.
const int kResearchModeKeep = 5;

/// 낡았거나 말이 안 되는 방법 기록을 지운다(앱 시작 · 서버 업로드 공용).
Map<String, int> pruneResearchModes(
  Map<String, int> modes,
  Map<String, int> levels,
) => {
  for (final e in modes.entries)
    if (e.key.split(':') case [final id, final lv])
      if (int.tryParse(lv) case final n?
          when e.value > 0 &&
              e.value < ResearchMode.values.length &&
              n <= (levels[id] ?? 0) + 1 &&
              n > (levels[id] ?? 0) - kResearchModeKeep)
        e.key: e.value,
};

/// 지금 권할 연구(2026-12-28 — 빈 칸을 누르면 이것이 열린다). 목표([goal], [ResearchConfig.goalTargets])가 있으면 그 길에서,
/// 없으면 전체에서 — 선행이 열렸고 진행 중이 아닌 것 중 **레벨이 가장 낮은**(같으면 목록 순) 연구. 없으면 null.
/// [canAfford] 를 주면 지금 시작할 수 있는 것을 먼저 고른다.
String? recommendResearch(
  SaveGame s,
  ResearchConfig cfg, {
  String? goal,
  bool Function(String id)? canAfford,
}) {
  final targets = goal == null ? const <String, int>{} : cfg.goalTargets(goal);
  final running = {for (final r in s.researchSlots) r.id};
  String? pick(bool onGoal, bool affordable) {
    String? best;
    var low = 1 << 30;
    for (final d in cfg.defs) {
      final lv = s.researchLevels[d.id] ?? 0;
      final max = onGoal ? targets[d.id] ?? 0 : d.maxLevel;
      final req = d.requires;
      if (lv >= max ||
          lv >= low ||
          running.contains(d.id) ||
          (req != null && (s.researchLevels[req.id] ?? 0) < req.level) ||
          (affordable && canAfford != null && !canAfford(d.id))) {
        continue;
      }
      best = d.id;
      low = lv;
    }
    return best;
  }

  if (goal != null) {
    final hit = pick(true, true) ?? pick(true, false);
    if (hit != null) return hit;
  }
  return pick(false, true) ?? pick(false, false);
}

/// [now] 에 끝난 연구들(`연구:레벨`) — 심연 칸까지.
List<String> dueResearch(SaveGame s, DateTime now) => [
  for (final r in [...s.researchSlots, ?s.abyssLabSlot])
    if (!now.isBefore(r.endsAt)) researchModeKey(r.id, r.level),
];

/// 끝난 칸을 모두 레벨에 반영하고 비운다. 끝난 칸이 없으면 그대로.
/// 2026-12-28 사장님 확정: 앱도 저장할 때마다 부른다(끝난 연구 65명 중 30명이 받지 않은 채 중간값 16일을 뒀다).
/// 칸이 말없이 사라지지 않게 끝난 연구는 기기에 적어 두고(`PlayPrefs.researchUnseen`) 연구소를 열 때 결과 창으로 보여 준다.
SaveGame claimResearch(SaveGame s, ResearchConfig cfg, DateTime now) {
  final done = [
    for (final r in s.researchSlots)
      if (!now.isBefore(r.endsAt)) r,
  ];
  if (done.isEmpty) return s;
  final levels = Map<String, int>.from(s.researchLevels);
  for (final r in done) {
    levels[r.id] = math.max(levels[r.id] ?? 0, r.level);
  }
  return s.copyWith(
    researchLevels: levels,
    researchSlots: [
      for (final r in s.researchSlots)
        if (now.isBefore(r.endsAt)) r,
    ],
  );
}

/// 남은 시간을 젤리로 끝낸다 — 레벨을 바로 반영하고 칸을 비운다.
ResearchOp finishResearchNow(
  SaveGame s,
  ResearchConfig cfg,
  String id,
  DateTime now,
) {
  final slot = s.researchSlots.where((r) => r.id == id).firstOrNull;
  if (slot == null) return const ResearchOp.fail('not_running');
  final cost = cfg.instantJelly(slot.endsAt.difference(now));
  if (s.materialCount(MaterialKind.jelly) < cost) {
    return const ResearchOp.fail('not_enough_jelly');
  }
  final mats = Map<MaterialKind, int>.from(s.materials);
  mats[MaterialKind.jelly] = (mats[MaterialKind.jelly] ?? 0) - cost;
  return ResearchOp.ok(
    s.copyWith(
      materials: mats,
      researchLevels: {
        ...s.researchLevels,
        id: math.max(s.researchLevels[id] ?? 0, slot.level),
      },
      researchSlots: [
        for (final r in s.researchSlots)
          if (r.id != id) r,
      ],
    ),
    extra: {'jelly': cost},
  );
}

/// 연구 칸을 젤리로 산다 — **언제나 다음 칸 하나**가 열린다(2026-10-23 확정).
/// 지금 열린 칸이 n 개면 값은 `slotJelly[n − 1]`(2번째 칸 = [0] · 3번째 칸 = [1]), 산 칸 수는 n 이 된다
/// (`slotsFor = max(진행도 칸, 1 + 산 칸)` 이 n + 1 이 되게). 진행도로 이미 2칸인 어려움 유저가 사면 바로 3칸 —
/// 예전(`slotJelly[산 수]`, 산 수 + 1)은 어려움에서 첫 구매가 칸을 늘리지 않았다.
ResearchOp buyResearchSlot(SaveGame s, ResearchConfig cfg) {
  final n = cfg.slotsFor(
    s.topTier,
    s.researchSlotsBought,
    abyss: s.abyssUnlocked,
  );
  if (n >= ResearchConfig.maxSlots || n - 1 >= cfg.slotJelly.length) {
    return const ResearchOp.fail('max_slots');
  }
  final price = cfg.slotJelly[n - 1];
  if (s.materialCount(MaterialKind.jelly) < price) {
    return const ResearchOp.fail('not_enough_jelly');
  }
  final mats = Map<MaterialKind, int>.from(s.materials);
  mats[MaterialKind.jelly] = (mats[MaterialKind.jelly] ?? 0) - price;
  return ResearchOp.ok(
    s.copyWith(materials: mats, researchSlotsBought: n),
    extra: {'jelly': price},
  );
}

/// 지금 칸을 하나 더 사는 값 — 더 살 수 없으면 null(화면 가격표와 [buyResearchSlot] 이 같은 값).
int? researchSlotPrice(SaveGame s, ResearchConfig cfg) {
  final n = cfg.slotsFor(
    s.topTier,
    s.researchSlotsBought,
    abyss: s.abyssUnlocked,
  );
  if (n >= ResearchConfig.maxSlots || n - 1 >= cfg.slotJelly.length) {
    return null;
  }
  return cfg.slotJelly[n - 1];
}

/// 표본을 [n] 개 넣는다.
SaveGame grantResearchSamples(SaveGame s, int n) =>
    n <= 0 ? s : s.copyWith(researchSamples: s.researchSamples + n);

/// 표본 드롭 한 번 — 나온 개수(0 이면 꽝). 정예·보스 재처치는 확률, 보스 첫 처치는 확정.
int rollResearchDrop(
  ResearchConfig cfg,
  math.Random rng,
  ResearchDropSource src,
) => switch (src) {
  ResearchDropSource.elite =>
    rng.nextDouble() < cfg.eliteDropChance ? cfg.eliteDropAmount : 0,
  ResearchDropSource.bossFirst => cfg.bossFirstDrop,
  ResearchDropSource.bossRepeat =>
    rng.nextDouble() < cfg.bossRepeatChance ? cfg.bossRepeatDrop : 0,
};
