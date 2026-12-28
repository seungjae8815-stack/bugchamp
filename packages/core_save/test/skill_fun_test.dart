import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:test/test.dart';

/// 스킬 재미 요소(2026-12-28) — 목표 스킬 · 갈림길 · 보스 세트 · 연계 기록 · 효과 색. 실데이터로 본다.
void main() {
  final cfg = SkillConfig.fromJson(
    jsonDecode(File('../app/assets/data/skills.json').readAsStringSync())
        as Map<String, dynamic>,
  );
  final t0 = DateTime.utc(2027, 1, 5, 3);
  SaveGame fresh() => SaveGame.initial(createdAt: t0);
  SaveGame ok(SkillOp r) {
    expect(r.error, isNull);
    return r.save!;
  }

  test('목표 스킬 — 보스 첫 처치 10개가 그 스킬로, 해금까지 등급별 마리 수', () {
    var s = ok(setSkillGoal(fresh(), cfg, 'gale_hunt'));
    expect(skillGoalBossesLeft(s, cfg, cfg.byId('gale_hunt')!), 6);
    for (var i = 0; i < 6; i++) {
      final g = grantBossShards(s, cfg, Random(i), tier: 0, firstKill: true);
      expect(g.shards, {'gale_hunt': 10});
      s = g.save;
    }
    expect(s.skillLevels['gale_hunt'], 1);
    // 재처치는 무작위 그대로 — 목표가 아래 보스 반복 파밍이 되지 않게.
    var other = 0;
    for (var i = 0; i < 400; i++) {
      final g = grantBossShards(s, cfg, Random(i), tier: 0, firstKill: false);
      if (g.shards.keys.any((k) => k != 'gale_hunt')) other++;
    }
    expect(other, greaterThan(0));
  });

  test('목표 등급 — 쉬움은 희귀까지, 못 고르는 등급이 남아 있어도 무작위로 받는다', () {
    expect(setSkillGoal(fresh(), cfg, 'swarm').error, 'goal_grade');
    expect(setSkillGoal(fresh(), cfg, 'crit_strike').error, 'goal_grade');
    final forged = fresh().copyWith(
      skillExtras: const SkillExtras(goal: 'crit_strike'),
    );
    expect(activeSkillGoal(forged, cfg), isNull);
    final maxed = fresh().copyWith(
      skillLevels: {'gale_hunt': cfg.maxLevel},
      skillExtras: const SkillExtras(goal: 'gale_hunt'),
    );
    expect(activeSkillGoal(maxed, cfg), isNull);
  });

  test('갈림길 — 첫 선택은 바로, 다시 고르면 기다린 뒤에 켜진다', () {
    var s = fresh().copyWith(skillLevels: {'crit_strike': 5});
    final def = cfg.byId('crit_strike')!;
    expect(openForks(s, def), [5]);
    expect(
      chooseSkillFork(s, cfg, 'crit_strike', 10, 0, t0).error,
      'fork_level',
    );
    s = ok(chooseSkillFork(s, cfg, 'crit_strike', 5, 0, t0));
    expect(s.skillExtras.activeForks(t0), {'crit_strike@5': 0});
    final strong = cfg.statAt(def, 5, s.skillExtras.tuning(t0));
    expect(strong.value(boss: true), greaterThan(def.valueAt(5)));
    expect(strong.value(), def.valueAt(5));

    s = ok(chooseSkillFork(s, cfg, 'crit_strike', 5, 1, t0));
    expect(s.skillExtras.activeForks(t0), isEmpty);
    final later = t0.add(
      Duration(minutes: (cfg.forkRepickHours * 60).round() + 1),
    );
    expect(s.skillExtras.activeForks(later), {'crit_strike@5': 1});
  });

  test('보스 세트 — 따로 고치고 사냥 세트는 그대로, 순서는 앞으로 옮긴다', () {
    var s = fresh().copyWith(
      skillLevels: {'gale_hunt': 1, 'crit_strike': 1, 'tenacity': 1},
      equippedSkills: ['gale_hunt', 'crit_strike'],
    );
    expect(skillSetOf(s, boss: true), s.equippedSkills);
    s = ok(toggleSkillEquip(s, cfg, 'gale_hunt', boss: true));
    s = ok(toggleSkillEquip(s, cfg, 'tenacity', boss: true));
    expect(skillSetOf(s, boss: true), ['crit_strike', 'tenacity']);
    expect(s.equippedSkills, ['gale_hunt', 'crit_strike']);
    s = ok(moveSkillForward(s, 1, boss: true));
    expect(skillSetOf(s, boss: true), ['tenacity', 'crit_strike']);
    // 칸 상한도 같은 규칙(쉬움 2칸).
    final many = enforceSkillRules(
      s.copyWith(
        skillExtras: s.skillExtras.copyWith(
          bossSet: ['tenacity', 'crit_strike', 'gale_hunt', 'swarm'],
        ),
      ),
      cfg,
    );
    expect(many.skillExtras.bossSet, ['tenacity', 'crit_strike']);
    expect(ok(clearBossSkillSet(s)).skillExtras.bossSet, isNull);
  });

  test('효과 색 — 만렙만, 그 스킬 조각을 한 번만 쓴다', () {
    final low = fresh().copyWith(
      skillLevels: {'gale_hunt': 9},
      skillShards: {'gale_hunt': 999},
    );
    expect(setSkillTint(low, cfg, 'gale_hunt', 'gold').error, 'tint_level');
    // 패시브는 발동 효과가 없다.
    expect(setSkillTint(low, cfg, 'tenacity', 'gold').error, 'unknown_skill');
    var s = low.copyWith(
      skillLevels: {'gale_hunt': 10},
      skillShards: {'gale_hunt': cfg.tintShards - 5},
    );
    expect(
      setSkillTint(s, cfg, 'gale_hunt', 'gold').error,
      'not_enough_shards',
    );
    s = s.copyWith(skillGradeShards: {'rare': 5});
    s = ok(setSkillTint(s, cfg, 'gale_hunt', 'gold'));
    expect(s.skillShards, isEmpty);
    expect(s.gradeShards(Grade.rare), 0);
    s = ok(setSkillTint(s, cfg, 'gale_hunt', null));
    s = ok(setSkillTint(s, cfg, 'gale_hunt', 'gold'));
    expect(s.skillExtras.tints['gale_hunt'], 'gold');
  });

  test('저장 왕복 · 쓰레기 값은 규칙 안으로 접힌다', () {
    final chain = cfg.chains.first.id;
    var s = fresh().copyWith(skillLevels: {'gale_hunt': 5});
    s = noteSkillChain(s, chain);
    s = ok(setSkillGoal(s, cfg, 'gale_hunt'));
    final back = SaveGame.fromJson(
      jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>,
    );
    expect(back.skillExtras.toJson(), s.skillExtras.toJson());
    // 안 쓰면 세이브에 아무것도 안 실린다.
    expect(fresh().toJson().containsKey('skX'), isFalse);

    final junk = SkillExtras.fromJson({
      'g': 'nope',
      'f': {'gale_hunt@5': 9, 'crit_strike@5': 0, 'x': 1},
      'c': ['a>b', chain],
      't': {'gale_hunt': 'gold'},
      'to': ['gale_hunt:zzz'],
      'b': 3,
    });
    final fit = enforceSkillRules(s.copyWith(skillExtras: junk), cfg);
    expect(fit.skillExtras.toJson(), {
      'c': [chain],
    });
    expect(SkillExtras.fromJson('x').isEmpty, isTrue);
  });

  test('해금 조각이 낮아져 이미 다 모인 스킬은 불러올 때 바로 열린다', () {
    final s = enforceSkillRules(
      fresh().copyWith(skillShards: {'gale_hunt': 75, 'swarm': 75}),
      cfg,
    );
    expect(s.skillLevels, {'gale_hunt': 1});
    expect(s.skillShards, {'gale_hunt': 15, 'swarm': 75});
  });
}
