import 'dart:convert';
import 'dart:math' as math;

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';

import 'boss_dex.dart';
import 'first_free.dart';
import 'save_game.dart';
import 'skill_extras.dart';
import 'tier_progress.dart';

/// 캐릭터 스킬 진행 규칙(CLAUDE.md §2.8) — **조각 · 해금 · 수련 · 등급 승급 · 장착**.
///
/// 규칙이 여기 한 곳에만 있다. 솔로 루프는 기기 권위라 지금은 앱이 부르지만,
/// 뽑기처럼 서버 권위로 돌릴 때 서버가 **같은 함수**를 부른다 — 두 벌이 되면
/// "앱에선 됐는데 서버가 거부"가 조용히 생긴다.
///
/// 시간은 인자로 받고(§5 결정론), 무작위도 주입된 [math.Random] 으로만 쓴다.

/// 등급 승급 재료로 **그 등급 만능 조각**을 가리키는 소스 키.
const String kGradeShardSource = '*';

/// 스킬 액션 결과. 실패면 [save] 가 null 이고 [error] 에 사유 키.
class SkillOp {
  const SkillOp.ok(SaveGame this.save, {this.extra = const {}}) : error = null;
  const SkillOp.fail(String this.error) : save = null, extra = const {};

  final SaveGame? save;
  final String? error;
  final Map<String, Object?> extra;

  bool get isOk => save != null;
}

/// 조각을 넣는다 — 해금까지 한 번에 정리한다.
///
/// 미보유 스킬은 조각이 등급별 해금 수([SkillConfig.unlockShardsFor])만큼 모이면 **자동으로 레벨 1**.
/// "조각이 다 모였는데 버튼을 또 눌러야" 하면 모은 순간의 기쁨이 한 박자 늦는다.
/// 만렙 스킬 조각은 그대로 쌓인다 — 등급 승급 재료다.
SaveGame grantSkillShards(
  SaveGame s,
  SkillConfig cfg,
  Map<String, int> shards,
) {
  if (shards.isEmpty) return s;
  final bag = Map<String, int>.from(s.skillShards);
  for (final e in shards.entries) {
    if (e.value <= 0 || cfg.byId(e.key) == null) continue;
    bag[e.key] = (bag[e.key] ?? 0) + e.value;
  }
  return _unlockReady(s.copyWith(skillShards: bag), cfg);
}

SaveGame _unlockReady(SaveGame s, SkillConfig cfg) {
  final bag = Map<String, int>.from(s.skillShards);
  final levels = Map<String, int>.from(s.skillLevels);
  var changed = false;
  for (final def in cfg.skills) {
    final have = bag[def.id] ?? 0;
    final need = cfg.unlockShardsFor(def.grade);
    if ((levels[def.id] ?? 0) > 0 || have < need) continue;
    levels[def.id] = 1;
    final left = have - need;
    if (left > 0) {
      bag[def.id] = left;
    } else {
      bag.remove(def.id);
    }
    changed = true;
  }
  if (!changed) return s;
  return s.copyWith(skillShards: bag, skillLevels: levels);
}

/// 해금에 드는 것 — 그 스킬 조각을 먼저, 모자란 만큼 **그 등급 만능 조각**으로 1:1(2026-10-10 실기 지적).
/// 만능 조각은 "그 등급 스킬 아무 데나"인데 해금에는 못 써서, 만능 조각을 들고도 미해금 스킬을 못 열었다.
/// 자기 조각만으로 다 차면 [grantSkillShards] 가 이미 자동으로 열었으므로 여기는 만능을 섞을 때만 쓰인다.
({int shards, int gradeShards, bool enough}) skillUnlockCost(
  SaveGame s,
  SkillConfig cfg,
  SkillDef def,
) {
  final need = cfg.unlockShardsFor(def.grade);
  final fromOwn = math.min(need, s.skillShards[def.id] ?? 0);
  final short = need - fromOwn;
  return (
    shards: fromOwn,
    gradeShards: short,
    enough: short <= s.gradeShards(def.grade),
  );
}

/// 첫 스킬 무료(2026-11-26 사장님 A안) — 조각이 12개 스킬에 흩어져 들어와 무료 유저 첫 해금이 다 챙겨도 약 15일·
/// 보스만 잡으면 약 58일이었다(결제자도 19명 중 5명만 스킬을 열었다). **일반** 스킬 하나를 조각 없이 연다 · 계정당 1회
/// (`ffu` 의 [kFreeSkillPickKey] — 서버가 줄지 않게 합치고, 그 업로드의 해금 조각 몫을 한 번 봐준다).
const kFreeSkillPickKey = 'skillPick';

/// 무료로 고를 수 있는 일반 스킬이 남았나.
bool freeSkillPickAvailable(SaveGame s, SkillConfig cfg) =>
    firstFreeAvailable(s, kFreeSkillPickKey) &&
    cfg.skills.any(
      (d) => d.grade == Grade.common && (s.skillLevels[d.id] ?? 0) == 0,
    );

/// [id] 일반 스킬을 무료로 연다(레벨 1).
SkillOp pickFreeSkill(SaveGame s, SkillConfig cfg, String id) {
  final def = cfg.byId(id);
  if (def == null) return const SkillOp.fail('unknown_skill');
  if (def.grade != Grade.common) return const SkillOp.fail('not_common');
  if ((s.skillLevels[id] ?? 0) > 0) return const SkillOp.fail('already_owned');
  if (!firstFreeAvailable(s, kFreeSkillPickKey)) {
    return const SkillOp.fail('free_used');
  }
  return SkillOp.ok(
    markFirstFree(
      s.copyWith(skillLevels: {...s.skillLevels, id: 1}),
      kFreeSkillPickKey,
    ),
  );
}

/// 만능 조각을 섞어 해금(레벨 1). 만능은 자동으로 태우지 않는다 — 유저가 고른 스킬에만 쓴다.
SkillOp unlockSkill(SaveGame s, SkillConfig cfg, String id) {
  final def = cfg.byId(id);
  if (def == null) return const SkillOp.fail('unknown_skill');
  if ((s.skillLevels[id] ?? 0) > 0) return const SkillOp.fail('already_owned');
  final cost = skillUnlockCost(s, cfg, def);
  if (!cost.enough) return const SkillOp.fail('not_enough_shards');
  final bag = Map<String, int>.from(s.skillShards);
  final left = (bag[id] ?? 0) - cost.shards;
  if (left > 0) {
    bag[id] = left;
  } else {
    bag.remove(id);
  }
  return SkillOp.ok(
    s.copyWith(
      skillShards: bag,
      skillGradeShards: _addGrade(
        s.skillGradeShards,
        def.grade,
        -cost.gradeShards,
      ),
      skillLevels: {...s.skillLevels, id: 1},
    ),
  );
}

/// 레벨 +1 수련에 드는 것. 모자란 조각은 **그 등급 만능 조각**으로 1:1 메운다.
({int shards, int gradeShards, bool enough}) skillTrainCost(
  SaveGame s,
  SkillConfig cfg,
  SkillDef def,
) {
  final lv = s.skillLevels[def.id] ?? 0;
  final need = cfg.shardsForLevel(def, lv);
  final fromOwn = math.min(need, s.skillShards[def.id] ?? 0);
  final short = need - fromOwn;
  return (
    shards: fromOwn,
    gradeShards: short,
    enough: short <= s.gradeShards(def.grade),
  );
}

/// 수련 시작 — 조각(부족분은 등급 만능)을 쓰고 타이머를 건다. 한 번에 한 스킬.
SkillOp startSkillTraining(
  SaveGame s,
  SkillConfig cfg,
  String id,
  DateTime now,
) {
  final def = cfg.byId(id);
  if (def == null) return const SkillOp.fail('unknown_skill');
  final lv = s.skillLevels[id] ?? 0;
  if (lv <= 0) return const SkillOp.fail('not_owned');
  if (lv >= cfg.maxLevel) return const SkillOp.fail('max_level');
  if (s.skillTrainingId != null) return const SkillOp.fail('training_busy');
  final cost = skillTrainCost(s, cfg, def);
  if (!cost.enough) return const SkillOp.fail('not_enough_shards');

  final bag = Map<String, int>.from(s.skillShards);
  final left = (bag[id] ?? 0) - cost.shards;
  if (left > 0) {
    bag[id] = left;
  } else {
    bag.remove(id);
  }
  final endsAt = now.toUtc().add(cfg.trainDuration(def, lv));
  return SkillOp.ok(
    s.copyWith(
      skillShards: bag,
      skillGradeShards: _addGrade(
        s.skillGradeShards,
        def.grade,
        -cost.gradeShards,
      ),
      skillTrainingId: id,
      skillTrainingEndsAt: endsAt,
    ),
    extra: {'endsAt': endsAt.toIso8601String(), 'level': lv + 1},
  );
}

/// 수련 완료. [viaJelly] 면 남은 시간만큼 젤리로 즉시(돌파와 같은 구조),
/// 아니면 타이머가 끝난 뒤에만.
SkillOp completeSkillTraining(
  SaveGame s,
  SkillConfig cfg,
  DateTime now, {
  bool viaJelly = false,
}) {
  final id = s.skillTrainingId;
  final endsAt = s.skillTrainingEndsAt;
  if (id == null || endsAt == null) return const SkillOp.fail('no_training');
  final remaining = endsAt.difference(now.toUtc());
  var mats = s.materials;
  var jelly = 0;
  if (remaining > Duration.zero) {
    if (!viaJelly) return const SkillOp.fail('not_ready');
    jelly = cfg.trainJelly(remaining);
    final have = s.materialCount(MaterialKind.jelly);
    if (have < jelly) return const SkillOp.fail('not_enough_jelly');
    mats = Map<MaterialKind, int>.from(s.materials)
      ..[MaterialKind.jelly] = have - jelly;
  }
  final lv = ((s.skillLevels[id] ?? 0) + 1).clamp(1, cfg.maxLevel);
  return SkillOp.ok(
    s.copyWith(
      materials: mats,
      skillLevels: {...s.skillLevels, id: lv},
      clearSkillTraining: true,
    ),
    extra: {'level': lv, 'jelly': jelly},
  );
}

/// [from] 등급에서 승급 재료로 쓸 수 있는 조각 수 — 소스별.
///
/// 소스 = 그 등급 스킬 id, 또는 [kGradeShardSource](그 등급 만능 조각).
/// ⚠️ 수련에 쓸 조각까지 태우지 않도록 **어느 소스를 쓸지는 호출부(유저)가 고른다.**
Map<String, int> gradeUpSources(SaveGame s, SkillConfig cfg, Grade from) => {
  for (final def in cfg.skills)
    if (def.grade == from && (s.skillShards[def.id] ?? 0) > 0)
      def.id: s.skillShards[def.id]!,
  if (s.gradeShards(from) > 0) kGradeShardSource: s.gradeShards(from),
};

/// 등급 승급 — [from] 등급 조각 `gradeUpRatio × times` 개를 [sources] 순서대로
/// 꺼내 한 단계 위 등급 만능 조각 [times] 개를 만든다.
SkillOp gradeUpShards(
  SaveGame s,
  SkillConfig cfg, {
  required Grade from,
  required List<String> sources,
  required int times,
}) {
  final to = SkillConfig.nextGrade(from);
  if (to == null) return const SkillOp.fail('max_grade');
  if (times <= 0 || cfg.gradeUpRatio <= 0) {
    return const SkillOp.fail('bad_amount');
  }
  final avail = gradeUpSources(s, cfg, from);
  var need = cfg.gradeUpRatio * times;
  final bag = Map<String, int>.from(s.skillShards);
  var grades = Map<String, int>.from(s.skillGradeShards);
  for (final src in sources.toSet()) {
    if (need <= 0) break;
    final take = math.min(need, avail[src] ?? 0);
    if (take <= 0) continue;
    need -= take;
    if (src == kGradeShardSource) {
      grades = _addGrade(grades, from, -take);
    } else {
      final left = (bag[src] ?? 0) - take;
      if (left > 0) {
        bag[src] = left;
      } else {
        bag.remove(src);
      }
    }
  }
  if (need > 0) return const SkillOp.fail('not_enough_shards');
  return SkillOp.ok(
    s.copyWith(
      skillShards: bag,
      skillGradeShards: _addGrade(grades, to, times),
    ),
    extra: {'grade': to.key, 'made': times},
  );
}

Map<String, int> _addGrade(Map<String, int> m, Grade g, int delta) {
  if (delta == 0) return m;
  final out = Map<String, int>.from(m);
  final v = (out[g.key] ?? 0) + delta;
  if (v > 0) {
    out[g.key] = v;
  } else {
    out.remove(g.key);
  }
  return out;
}

/// 지금 쓸 장착 목록 — [boss] 면 보스 세트(따로 정하지 않았으면 사냥 세트).
List<String> skillSetOf(SaveGame s, {required bool boss}) =>
    (boss ? s.skillExtras.bossSet : null) ?? s.equippedSkills;

SaveGame _withSkillSet(SaveGame s, List<String> set, {required bool boss}) =>
    boss
    ? s.copyWith(skillExtras: s.skillExtras.copyWith(bossSet: set))
    : s.copyWith(equippedSkills: set);

/// 장착/해제. 칸은 처음 가 본 최고 난이도로 열린다. [boss] 면 보스 세트를 고친다(처음이면 사냥 세트에서 시작).
SkillOp toggleSkillEquip(
  SaveGame s,
  SkillConfig cfg,
  String id, {
  bool boss = false,
}) {
  final next = [...skillSetOf(s, boss: boss)];
  if (next.remove(id)) return SkillOp.ok(_withSkillSet(s, next, boss: boss));
  if (cfg.byId(id) == null) return const SkillOp.fail('unknown_skill');
  if ((s.skillLevels[id] ?? 0) <= 0) return const SkillOp.fail('not_owned');
  if (next.length >= cfg.slotsFor(s.topTier)) {
    return const SkillOp.fail('slots_full');
  }
  next.add(id);
  return SkillOp.ok(_withSkillSet(s, next, boss: boss));
}

/// [index] 칸을 한 칸 앞으로 — 칸 순서가 연계를 정한다.
SkillOp moveSkillForward(SaveGame s, int index, {bool boss = false}) {
  final next = [...skillSetOf(s, boss: boss)];
  if (index <= 0 || index >= next.length) return const SkillOp.fail('bad_slot');
  next.insert(index - 1, next.removeAt(index));
  return SkillOp.ok(_withSkillSet(s, next, boss: boss));
}

/// 보스 세트를 없애고 사냥 세트를 그대로 쓴다.
SkillOp clearBossSkillSet(SaveGame s) => SkillOp.ok(
  s.copyWith(skillExtras: s.skillExtras.copyWith(clearBossSet: true)),
);

// ───────────────────────── 목표 스킬 ─────────────────────────

/// 지금 조각을 받을 목표 스킬 — 만렙이거나 아직 고를 수 없는 등급이면 null.
SkillDef? activeSkillGoal(SaveGame s, SkillConfig cfg) {
  final def = cfg.byId(s.skillExtras.goal ?? '');
  if (def == null || !cfg.goalAllowed(def, s.topTier)) return null;
  return (s.skillLevels[def.id] ?? 0) >= cfg.maxLevel ? null : def;
}

/// 목표 스킬 정하기([id] null = 목표 없음).
SkillOp setSkillGoal(SaveGame s, SkillConfig cfg, String? id) {
  if (id == null) {
    return SkillOp.ok(
      s.copyWith(skillExtras: s.skillExtras.copyWith(clearGoal: true)),
    );
  }
  final def = cfg.byId(id);
  if (def == null) return const SkillOp.fail('unknown_skill');
  if (!cfg.goalAllowed(def, s.topTier)) return const SkillOp.fail('goal_grade');
  if ((s.skillLevels[id] ?? 0) >= cfg.maxLevel) {
    return const SkillOp.fail('max_level');
  }
  return SkillOp.ok(s.copyWith(skillExtras: s.skillExtras.copyWith(goal: id)));
}

/// 목표까지 남은 새 보스 수(해금 또는 다음 수련) — 0 이면 조각은 다 모였다. 만능 조각은 세지 않는다
/// (유저가 고른 곳에만 쓰는 조각이라).
int skillGoalBossesLeft(SaveGame s, SkillConfig cfg, SkillDef def) {
  final lv = s.skillLevels[def.id] ?? 0;
  final need = lv > 0
      ? cfg.shardsForLevel(def, lv)
      : cfg.unlockShardsFor(def.grade);
  final short = need - (s.skillShards[def.id] ?? 0);
  if (short <= 0 || cfg.bossFirstKillShards <= 0) return 0;
  return (short / cfg.bossFirstKillShards).ceil();
}

// ───────────────────────── 갈림길 ─────────────────────────

/// 고를 수 있는데 아직 안 고른 갈림길 레벨(낮은 것부터).
List<int> openForks(SaveGame s, SkillDef def) => [
  for (final lv in def.forks.keys.toList()..sort())
    if ((s.skillLevels[def.id] ?? 0) >= lv &&
        s.skillExtras.forks[def.forkKey(lv)] == null)
      lv,
];

/// 갈림길 고르기 — 처음은 바로, 다시 고르면 [SkillConfig.forkRepickHours] 뒤에 켜진다(무료).
SkillOp chooseSkillFork(
  SaveGame s,
  SkillConfig cfg,
  String id,
  int level,
  int option,
  DateTime now,
) {
  final def = cfg.byId(id);
  final options = def?.forks[level];
  if (def == null || options == null)
    return const SkillOp.fail('unknown_skill');
  if (option < 0 || option >= options.length) {
    return const SkillOp.fail('bad_option');
  }
  if ((s.skillLevels[id] ?? 0) < level) return const SkillOp.fail('fork_level');
  final x = s.skillExtras;
  final key = def.forkKey(level);
  final had = x.forks[key];
  if (had == option) return SkillOp.ok(s);
  final sec = now.toUtc().millisecondsSinceEpoch ~/ 1000;
  return SkillOp.ok(
    s.copyWith(
      skillExtras: x.copyWith(
        forks: {...x.forks, key: option},
        forkReadyAt: had == null
            ? x.forkReadyAt
            : {
                for (final e in x.forkReadyAt.entries)
                  if (e.value > sec) e.key: e.value,
                key: sec + (cfg.forkRepickHours * 3600).round(),
              },
      ),
    ),
  );
}

// ───────────────────────── 연계 · 효과 색 ─────────────────────────

/// 처음 터진 연계를 기록한다(이미 있으면 같은 세이브).
SaveGame noteSkillChain(SaveGame s, String chainId) =>
    s.skillExtras.chainsFound.contains(chainId)
    ? s
    : s.copyWith(
        skillExtras: s.skillExtras.copyWith(
          chainsFound: {...s.skillExtras.chainsFound, chainId},
        ),
      );

String _tintKey(String skill, String tint) => '$skill:$tint';

bool skillTintOwned(SaveGame s, String skill, String tint) =>
    s.skillExtras.tintsOwned.contains(_tintKey(skill, tint));

/// 효과 색 고르기 — 만렙 스킬만. 처음이면 그 스킬 조각(모자라면 그 등급 만능)을 쓴다. [tint] null = 원래 색.
SkillOp setSkillTint(SaveGame s, SkillConfig cfg, String id, String? tint) {
  final def = cfg.byId(id);
  // 패시브는 발동 효과가 없다 — 사도 보이는 게 없으므로 팔지 않는다.
  if (def == null || !def.isActive) return const SkillOp.fail('unknown_skill');
  final x = s.skillExtras;
  if (tint == null) {
    return SkillOp.ok(
      s.copyWith(skillExtras: x.copyWith(tints: {...x.tints}..remove(id))),
    );
  }
  if (cfg.tintById(tint) == null) return const SkillOp.fail('bad_option');
  if ((s.skillLevels[id] ?? 0) < cfg.maxLevel) {
    return const SkillOp.fail('tint_level');
  }
  var out = s;
  if (!skillTintOwned(s, id, tint)) {
    final own = math.min(cfg.tintShards, s.skillShards[id] ?? 0);
    final wild = cfg.tintShards - own;
    if (wild > s.gradeShards(def.grade)) {
      return const SkillOp.fail('not_enough_shards');
    }
    final bag = {...s.skillShards, id: (s.skillShards[id] ?? 0) - own}
      ..removeWhere((_, v) => v <= 0);
    out = s.copyWith(
      skillShards: bag,
      skillGradeShards: _addGrade(s.skillGradeShards, def.grade, -wild),
    );
  }
  return SkillOp.ok(
    out.copyWith(
      skillExtras: x.copyWith(
        tints: {...x.tints, id: tint},
        tintsOwned: {...x.tintsOwned, _tintKey(id, tint)},
      ),
    ),
  );
}

/// 사냥터 보스 처치 조각. [firstKill] = 그 난이도에서 이 보스를 처음 잡았나.
({SaveGame save, Map<String, int> shards}) grantBossShards(
  SaveGame s,
  SkillConfig cfg,
  math.Random rng, {
  required int tier,
  required bool firstKill,
}) {
  // 목표 스킬을 정했으면 첫 처치 조각은 그 스킬로(2026-12-28).
  final goal = firstKill ? activeSkillGoal(s, cfg) : null;
  final shards = goal != null
      ? {goal.id: cfg.bossFirstKillShards}
      : cfg.rollBossShards(rng, tier: tier, firstKill: firstKill);
  return (save: grantSkillShards(s, cfg, shards), shards: shards);
}

/// 정예 처치 조각(확률).
({SaveGame save, Map<String, int> shards}) grantEliteShards(
  SaveGame s,
  SkillConfig cfg,
  math.Random rng, {
  required int tier,
}) {
  final shards = cfg.rollEliteShards(rng, tier: tier);
  return (save: grantSkillShards(s, cfg, shards), shards: shards);
}

/// 세이브의 스킬 필드를 규칙 안으로 접는다(서버 업로드 · 앱 로드 공용).
///
/// 레벨은 만렙 이하, 장착은 **보유한 스킬만 · 중복 없이 · 열린 칸 수까지**, 조각은 양수만.
/// 조각 **증가량** 상한은 저장본과 비교해야 해서 서버 `mergeSave` 가 따로 본다.
SaveGame enforceSkillRules(SaveGame s, SkillConfig cfg) {
  final levels = <String, int>{
    for (final e in s.skillLevels.entries)
      if (e.value > 0) e.key: e.value.clamp(1, cfg.maxLevel),
  };
  final slots = cfg.slotsFor(s.topTier);
  List<String> fit(List<String> ids) {
    final out = <String>[];
    for (final id in ids) {
      if (out.length >= slots) break;
      if ((levels[id] ?? 0) <= 0 || out.contains(id)) continue;
      out.add(id);
    }
    return out;
  }

  final equipped = fit(s.equippedSkills);
  Map<String, int> positive(Map<String, int> m) => {
    for (final e in m.entries)
      if (e.value > 0) e.key: e.value,
  };
  final bag = positive(s.skillShards);
  final grades = positive(s.skillGradeShards);
  final changed =
      !_sameMap(levels, s.skillLevels) ||
      !_sameList(equipped, s.equippedSkills) ||
      !_sameMap(bag, s.skillShards) ||
      !_sameMap(grades, s.skillGradeShards);
  var out = !changed
      ? s
      : s.copyWith(
          skillLevels: levels,
          equippedSkills: equipped,
          skillShards: bag,
          skillGradeShards: grades,
        );
  if (!s.skillExtras.isEmpty) {
    final x = _fitExtras(s.skillExtras, cfg, levels, fit);
    if (jsonEncode(x) != jsonEncode(s.skillExtras)) {
      out = out.copyWith(skillExtras: x);
    }
  }
  // 해금 조각이 낮아져(2026-12-28 일반 30 · 희귀 60) 이미 다 모인 스킬은 바로 연다.
  return _unlockReady(out, cfg);
}

/// 모르는 id·범위 밖 선택을 버린다(앱 로드 · 서버 업로드 공용 — 업로드로 쓰레기를 쌓지 못하게).
SkillExtras _fitExtras(
  SkillExtras x,
  SkillConfig cfg,
  Map<String, int> levels,
  List<String> Function(List<String>) fit,
) {
  final forks = <String, int>{};
  for (final def in cfg.skills) {
    for (final e in def.forks.entries) {
      final key = def.forkKey(e.key);
      final pick = x.forks[key];
      if (pick == null || pick < 0 || pick >= e.value.length) continue;
      if ((levels[def.id] ?? 0) >= e.key) forks[key] = pick;
    }
  }
  final owned = {
    for (final d in cfg.skills)
      for (final t in cfg.tints)
        if (x.tintsOwned.contains(_tintKey(d.id, t.id))) _tintKey(d.id, t.id),
  };
  return SkillExtras(
    goal: cfg.byId(x.goal ?? '') == null ? null : x.goal,
    bossSet: x.bossSet == null ? null : fit(x.bossSet!),
    forks: forks,
    forkReadyAt: {
      for (final e in x.forkReadyAt.entries)
        if (forks.containsKey(e.key)) e.key: e.value,
    },
    chainsFound: {
      for (final c in cfg.chains)
        if (x.chainsFound.contains(c.id)) c.id,
    },
    tints: {
      for (final e in x.tints.entries)
        if (owned.contains(_tintKey(e.key, e.value))) e.key: e.value,
    },
    tintsOwned: owned,
  );
}

bool _sameMap(Map<String, int> a, Map<String, int> b) =>
    a.length == b.length && a.entries.every((e) => b[e.key] == e.value);

bool _sameList(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

// ───────────────────────── 뽑기 · 소탕 (3단계) ─────────────────────────

/// 오늘([dayKey]) 쓴 무료 뽑기·소탕 횟수. 날짜가 바뀌었으면 0.
({int freeDraws, int sweeps}) skillDailyUsed(SaveGame s, String dayKey) =>
    s.skillDayKey == dayKey
    ? (freeDraws: s.skillFreeDrawsUsed, sweeps: s.skillSweepsUsed)
    : (freeDraws: 0, sweeps: 0);

/// 뽑기 결과 한 건.
typedef SkillDraw = ({String id, Grade grade, int shards});

/// 스킬 뽑기 [times] 회. [free] 면 하루 무료 1회(times 는 1이어야 한다), 아니면 젤리.
///
/// 천장: [SkillConfig.gachaPity] 회째는 천장 등급 이상 확정. **천장 등급이 나왔을 때만**
/// 카운터를 되감는다(알 뽑기와 같다). 결과는 `extra['draws']`(List<SkillDraw>).
SkillOp drawSkills(
  SaveGame s,
  SkillConfig cfg,
  math.Random rng, {
  required String dayKey,
  required int times,
  bool free = false,
}) {
  if (times <= 0 || cfg.gachaGradeWeights.isEmpty) {
    return const SkillOp.fail('off');
  }
  final used = skillDailyUsed(s, dayKey);
  var mats = s.materials;
  if (free) {
    if (times != 1 || used.freeDraws >= cfg.gachaFreePerDay) {
      return const SkillOp.fail('no_free');
    }
  } else {
    final cost = cfg.gachaJellyCost * times;
    final have = s.materialCount(MaterialKind.jelly);
    if (have < cost) return const SkillOp.fail('not_enough_jelly');
    mats = Map<MaterialKind, int>.from(s.materials)
      ..[MaterialKind.jelly] = have - cost;
  }
  var pity = s.skillGachaPity;
  final draws = <SkillDraw>[];
  final grant = <String, int>{};
  for (var i = 0; i < times; i++) {
    final pityDue = cfg.gachaPity > 0 && pity >= cfg.gachaPity - 1;
    final r = cfg.rollGacha(rng, pityDue: pityDue);
    if (r == null) return const SkillOp.fail('off');
    final (id, grade) = r;
    pity = grade.index >= cfg.gachaPityGrade.index ? 0 : pity + 1;
    draws.add((id: id, grade: grade, shards: cfg.gachaShards));
    grant[id] = (grant[id] ?? 0) + cfg.gachaShards;
  }
  final next = grantSkillShards(
    s.copyWith(
      materials: mats,
      skillGachaPity: pity,
      skillDayKey: dayKey,
      skillFreeDrawsUsed: used.freeDraws + (free ? 1 : 0),
      skillSweepsUsed: used.sweeps,
    ),
    cfg,
    grant,
  );
  return SkillOp.ok(next, extra: {'draws': draws});
}

/// 소탕 기준 난이도 — 보스를 한 마리라도 잡아 본 가장 높은 난이도. 없으면 -1.
int bestSweepTier(SaveGame s, RunConfig run) {
  for (var tier = kBossDexTiers - 1; tier >= 0; tier--) {
    for (var zone = 1; zone <= run.zonesPerTier; zone++) {
      if (s.bossDex.contains(run.bossArtId(tier, zone))) return tier;
    }
  }
  return -1;
}

/// 소탕 조각의 등급 가중치 — 잡아 본 가장 높은 난이도 [tier] 의 보스 드롭 가중치(표가 없으면 뽑기 가중치).
/// [sweepBoss] 와 소탕 창의 확률 화면(확률형 아이템 표시 의무, 2026-10-09)이 **같은 값**을 본다.
Map<Grade, double> sweepGradeWeights(SkillConfig cfg, int tier) =>
    cfg.dropGradeWeightsByTier.isEmpty
    ? cfg.gachaGradeWeights
    : cfg.dropGradeWeightsByTier[tier.clamp(
        0,
        cfg.dropGradeWeightsByTier.length - 1,
      )];

/// 소탕 등급 확률(합 1, 가중치가 0 인 등급은 뺀다). 같은 등급 안에서는 스킬마다 균등하다([sweepBoss]).
Map<Grade, double> sweepGradeOdds(SkillConfig cfg, int tier) {
  final w = sweepGradeWeights(cfg, tier);
  final total = w.values.fold<double>(0, (a, b) => a + b);
  if (total <= 0) return const {};
  return {
    for (final e in w.entries)
      if (e.value > 0) e.key: e.value / total,
  };
}

/// 소탕 1회 — 이미 잡은 보스를 다시 잡은 것으로 치고 조각을 받는다(**개수 확정** — 어느 스킬인지는
/// [sweepGradeWeights] 등급 확률 → 그 등급 안에서 균등).
/// 하루 무료 [SkillConfig.sweepFreePerDay] 회, 그 뒤는 젤리, 합계 [SkillConfig.sweepMaxPerDay] 회.
/// 결과는 `extra['shards']`(스킬 id → 개수) · `extra['jelly']`.
SkillOp sweepBoss(
  SaveGame s,
  SkillConfig cfg,
  RunConfig run,
  math.Random rng, {
  required String dayKey,
}) {
  final tier = bestSweepTier(s, run);
  if (tier < 0) return const SkillOp.fail('no_boss');
  final used = skillDailyUsed(s, dayKey);
  if (used.sweeps >= cfg.sweepMaxPerDay) {
    return const SkillOp.fail('sweep_limit');
  }
  final paid = used.sweeps >= cfg.sweepFreePerDay;
  var mats = s.materials;
  if (paid) {
    final have = s.materialCount(MaterialKind.jelly);
    if (have < cfg.sweepJellyCost)
      return const SkillOp.fail('not_enough_jelly');
    mats = Map<MaterialKind, int>.from(s.materials)
      ..[MaterialKind.jelly] = have - cfg.sweepJellyCost;
  }
  final shards = <String, int>{};
  final n = cfg.sweepShardsFor(tier);
  final weights = sweepGradeWeights(cfg, tier);
  final total = weights.values.fold<double>(0, (a, b) => a + b);
  if (n > 0 && total > 0) {
    var pick = rng.nextDouble() * total;
    Grade? grade;
    for (final e in weights.entries) {
      if (e.value <= 0) continue;
      grade = e.key;
      pick -= e.value;
      if (pick <= 0) break;
    }
    final pool = [
      for (final d in cfg.skills)
        if (d.grade == grade) d,
    ];
    if (pool.isNotEmpty) shards[pool[rng.nextInt(pool.length)].id] = n;
  }
  final next = grantSkillShards(
    s.copyWith(
      materials: mats,
      skillDayKey: dayKey,
      skillFreeDrawsUsed: used.freeDraws,
      skillSweepsUsed: used.sweeps + 1,
    ),
    cfg,
    shards,
  );
  return SkillOp.ok(
    next,
    extra: {'shards': shards, 'jelly': paid ? cfg.sweepJellyCost : 0},
  );
}
