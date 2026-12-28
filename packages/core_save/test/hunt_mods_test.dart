import 'dart:convert';
import 'dart:io';

import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:test/test.dart';

/// 강화 갈림길 · 심연 축복 · 표본 보너스 · 결투 승리 골드(2026-12-28).
void main() {
  Map<String, dynamic> data(String f) =>
      jsonDecode(File('../app/assets/data/$f.json').readAsStringSync())
          as Map<String, dynamic>;
  final run = RunConfig.fromJson(data('run_config'));
  final battle = BattleConfig.fromJson(data('battle'));
  final now = DateTime.utc(2026, 12, 28);
  final base = SaveGame.initial(createdAt: now).copyWith(abyssUnlocked: true);
  final spec = run.abyss;

  test('배율 키는 모두 아는 것 · 갈림길은 둘 중 하나', () {
    final all = [
      ...spec.blessings,
      for (final l in run.upgradeForks.values)
        for (final o in l.values) ...o,
    ];
    expect(run.upgradeForks, isNotEmpty);
    expect(spec.blessings.length, greaterThanOrEqualTo(6));
    for (final m in all) {
      expect(m.mult, isNotEmpty);
      expect(AbyssMutation.keys, containsAll(m.mult.keys), reason: m.id);
      for (final t in [m.name, m.desc]) {
        expect(t.keys, containsAll(['ko', 'en', 'ja']));
      }
    }
    for (final b in spec.blessings) {
      expect(UpgradeKind.fromKeyOrNull(b.icon), isNotNull, reason: b.id);
    }
    for (final l in run.upgradeForks.entries) {
      for (final e in l.value.entries) {
        expect(e.value.length, 2);
        expect(run.upgrade(l.key).maxLevel!, greaterThanOrEqualTo(e.key));
      }
    }
  });

  test('갈림길 — 레벨이 돼야 고르고, 첫 선택은 바로 · 바꾸면 기다린다', () {
    const k = UpgradeKind.attack;
    expect(chooseUpgradeFork(base, run, k, 50, 0, now), isNull);
    final s = base.copyWith(upgradeLevels: {k: 60});
    expect(openUpgradeForks(s, run, k), [50]);
    final a = chooseUpgradeFork(s, run, k, 50, 0, now)!;
    expect(openUpgradeForks(a, run, k), isEmpty);
    expect(huntMods(a, run, now)!.of('monsterHp'), lessThan(1));
    final b = chooseUpgradeFork(a, run, k, 50, 1, now)!;
    expect(huntMods(b, run, now), isNull);
    final later = now.add(const Duration(hours: 5));
    expect(huntMods(b, run, later)!.of('bossHp'), lessThan(1));
    // 난이도가 바뀌어 강화가 초기화되면 꺼지고, 다시 닿으면 켜진다. 저장했다 읽어도 같다.
    expect(huntMods(b.copyWith(upgradeLevels: {k: 10}), run, later), isNull);
    final back = SaveGame.fromJson(
      jsonDecode(jsonEncode(b.toJson())) as Map<String, dynamic>,
    );
    expect(huntMods(back, run, later)!.of('bossHp'), lessThan(1));
  });

  test('심연 축복 — 깬 10층마다 3장, 심연 안에서만, 새 주에 비운다', () {
    final s = base.copyWith(
      inAbyss: true,
      abyssWeek: '2026-12-28',
      abyssFloor: 26,
      abyssWeekTop: 25,
    );
    expect(pendingBlessingFloors(s, run), [10, 20]);
    final offer = blessingOfferOf(s, run, 10);
    expect(offer.length, 3);
    expect(offer.map((b) => b.id).toSet().length, 3);
    expect(blessingOfferOf(s, run, 10), offer);
    expect(pickBlessing(s, run, 30, offer[0].id), isNull);
    expect(pickBlessing(s, run, 10, 'none'), isNull);
    final p = pickBlessing(s, run, 10, offer[0].id)!;
    expect(pendingBlessingFloors(p, run), [20]);
    expect(pickBlessing(p, run, 10, offer[1].id), isNull);
    expect(p.inAbyss, isTrue);
    expect(huntMods(p, run, now)!.mult, offer[0].mult);
    expect(huntMods(p.copyWith(inAbyss: false), run, now), isNull);
    expect(applyAbyssWeek(p, '2027-01-04', run: run).abyssBlessings, isEmpty);
    // 이미 인정한 축복은 후보가 달라져도(계정 시각·카드 목록) 남는다 — 모르는 카드만 버린다.
    final other = run.abyss.blessings.firstWhere(
      (b) => !offer.any((o) => o.id == b.id),
    );
    expect(
      enforceBlessings(
        run.abyss,
        const {},
        kept: {'10': other.id, '20': 'gone'},
        accountSeed: 1,
        week: '2026-12-28',
        top: 25,
      ),
      {'10': other.id},
    );
  });

  test('표본 보너스는 상한에서 멈춘다', () {
    final k = battle.kotk;
    double at(int n) => k.specimenBonusOf(n)[UpgradeKind.attack] ?? 0;
    expect(at(0), 0);
    expect(at(3), closeTo(0.03, 1e-9));
    expect(at(99), at(k.specimenCap));
    // 화면은 공격·체력을 한 숫자로 보여 준다.
    expect(
      k.specimenBonus[UpgradeKind.maxHp],
      k.specimenBonus[UpgradeKind.attack],
    );
  });

  test('결투 승리 골드는 지금 사냥터를 따라 커진다', () {
    final early = duelWinGold(base, run, battle);
    final late = duelWinGold(
      base.copyWith(difficultyTier: 3, stageNumber: 1001, maxTierReached: 3),
      run,
      battle,
    );
    expect(early, greaterThanOrEqualTo(battle.winGoldBase));
    expect(late, greaterThan(early * 100));
  });
}
