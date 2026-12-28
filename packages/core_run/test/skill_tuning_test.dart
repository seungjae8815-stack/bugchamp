import 'dart:convert';
import 'dart:io';

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:test/test.dart';

/// 스킬 재미 요소(2026-12-28) — 실데이터 검사와 수치 함수.
void main() {
  final raw =
      jsonDecode(File('../app/assets/data/skills.json').readAsStringSync())
          as Map<String, dynamic>;
  final cfg = SkillConfig.fromJson(raw);
  const quiet = (
    boss: false,
    elite: false,
    hpFraction: 1.0,
    sinceSpawn: 9.0,
    timeToBite: 9.0,
    petsUp: 0,
    petsEquipped: 0,
  );

  test('데이터 — 모든 스킬에 5·10레벨 갈림길 둘씩, 아는 키만, 이름표가 있다', () {
    for (final d in cfg.skills) {
      expect(d.forks.keys.toList(), [5, 10], reason: d.id);
      for (final options in d.forks.values) {
        expect(options, hasLength(2), reason: d.id);
        for (final o in options) {
          expect(cfg.forkTypes, contains(o.type), reason: d.id);
          expect(kSkillForkMods, containsAll(o.mods.keys), reason: d.id);
          expect(o.mods.isNotEmpty || o.stats.isNotEmpty, isTrue);
          // 능력치를 얹는 갈림길은 패시브만(액티브는 켜질 때만 쓰인다).
          if (o.stats.isNotEmpty) expect(d.isActive, isFalse, reason: d.id);
        }
      }
      if (d.isActive) expect(d.timing, isNotEmpty, reason: d.id);
    }
  });

  test('데이터 — 연계는 액티브끼리·아는 효과, 모든 액티브가 하나 이상 받는다', () {
    for (final c in cfg.chains) {
      expect(cfg.byId(c.from)?.isActive, isTrue, reason: c.id);
      expect(cfg.byId(c.to)?.isActive, isTrue, reason: c.id);
      expect(kSkillChainEffects, contains(c.effect));
    }
    expect(cfg.chains.map((c) => c.id).toSet(), hasLength(cfg.chains.length));
    for (final d in cfg.actives) {
      expect(cfg.chains.any((c) => c.to == d.id), isTrue, reason: d.id);
    }
    expect(cfg.elements.keys.toSet(), Element.values.toSet());
  });

  test('연계는 바로 앞 칸일 때만', () {
    const eq = ['gale_hunt', 'crit_strike', 'tenacity', 'pupa_guard'];
    expect(cfg.chainInto(eq, 1)?.id, 'gale_hunt>crit_strike');
    expect(cfg.chainInto(eq, 0), isNull);
    expect(cfg.chainInto(eq, 3), isNull);
  });

  test('심연 이번 주 스킬 — 둘씩, 20주 동안 짝이 겹치지 않는다', () {
    final seen = <String>{};
    for (var i = 0; i < 20; i++) {
      final id = DateTime.utc(
        2027,
        1,
        4,
      ).add(Duration(days: 7 * i)).toIso8601String().substring(0, 10);
      final s = cfg.abyssWeeklySkills(id);
      expect(s, hasLength(2));
      expect(s.every((x) => cfg.byId(x) != null), isTrue);
      seen.add(s.join());
    }
    expect(seen, hasLength(20));
    expect(cfg.abyssWeeklySkills(null), isEmpty);
  });

  test('배율 스킬은 1 을 넘는 몫만 · 방벽은 주간 배율이 지속에', () {
    final gale = cfg.byId('gale_hunt')!;
    final strong = cfg.statAt(
      gale,
      5,
      const SkillTuning(forks: {'gale_hunt@5': 1}),
    );
    final up = gale.forks[5]![1].mods['power']!;
    expect(strong.value(), closeTo(1 + (gale.valueAt(5) - 1) * up, 1e-9));
    // 레벨이 모자라면 골라 둔 갈림길도 안 켜진다.
    expect(
      cfg.statAt(gale, 4, const SkillTuning(forks: {'gale_hunt@5': 1})).mods,
      isEmpty,
    );
    final guard = cfg.byId('pupa_guard')!;
    expect(
      cfg.statAt(guard, 1, const SkillTuning(weekly: {'pupa_guard'})).seconds,
      closeTo(guard.durationAt(1) * cfg.abyssWeeklyPower, 1e-9),
    );
  });

  test('타이밍 — 여섯 액티브의 좋은 순간', () {
    Map<String, double> t(String id) => cfg.byId(id)!.timing;
    for (final d in cfg.actives) {
      expect(skillTimingNow(d.timing, quiet), isFalse, reason: d.id);
    }
    expect(skillTimingNow(const {}, quiet), isFalse);
    bool at(String id, SkillMoment m) => skillTimingNow(t(id), m);
    SkillMoment m({
      bool boss = false,
      bool elite = false,
      double hp = 1,
      double spawn = 9,
      double bite = 9,
      int up = 0,
      int eq = 0,
    }) => (
      boss: boss,
      elite: elite,
      hpFraction: hp,
      sinceSpawn: spawn,
      timeToBite: bite,
      petsUp: up,
      petsEquipped: eq,
    );
    expect(at('crit_strike', m(boss: true, hp: 0.2)), isTrue);
    expect(at('crit_strike', m(hp: 0.2)), isFalse);
    expect(at('net_sweep', m(elite: true)), isTrue);
    expect(at('lure_sap', m(elite: true, hp: 0.9)), isFalse);
    expect(at('lure_sap', m(elite: true, hp: 0.3)), isTrue);
    expect(at('gale_hunt', m(spawn: 0.5)), isTrue);
    expect(at('queen_call', m(up: 2, eq: 3)), isFalse);
    expect(at('queen_call', m(up: 3, eq: 3)), isTrue);
    expect(at('pupa_guard', m(bite: 0.3)), isTrue);
  });

  test('패시브 갈림길 — 능력치가 함께 붙고, 군집 정예형은 한 마리여도 여럿으로 센다', () {
    Map<UpgradeKind, double> stats(
      String id,
      int lv,
      int pets,
      Map<String, int> forks,
    ) => skillPassiveStats(
      cfg,
      levels: {id: lv},
      equipped: [id],
      petCount: pets,
      tune: SkillTuning(forks: forks),
    );
    expect(
      stats('tenacity', 5, 3, {'tenacity@5': 1})[UpgradeKind.critDamage],
      greaterThan(0),
    );
    final one = stats('swarm', 5, 1, const {})[UpgradeKind.attack]!;
    final few = stats('swarm', 5, 1, {'swarm@5': 1})[UpgradeKind.attack]!;
    expect(few, greaterThan(one * 3));
  });
}
