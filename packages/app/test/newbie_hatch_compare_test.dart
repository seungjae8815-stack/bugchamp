import 'dart:convert';
import 'dart:io';

import 'package:app/data/game_data.dart';
import 'package:app/domain/providers.dart';
import 'package:app/domain/unlocks.dart';
import 'package:app/features/play/newbie_sheet.dart';
import 'package:app/features/storage/hatch_reveal.dart';
import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart' show UpgradeKind;
import 'package:core_save/core_save.dart';
import 'package:flutter_test/flutter_test.dart';

/// 부화 비교(가진 같은 종) · 신규 7일 미션 버튼 판정(2026-12-26).
void main() {
  Map<String, dynamic> j(String f) =>
      jsonDecode(File('assets/data/$f').readAsStringSync())
          as Map<String, dynamic>;
  final data = GameData.fromDecoded(
    species: j('species.json'),
    traps: j('traps.json'),
    fields: j('fields.json'),
    spawns: j('spawns.json'),
    petConfig: j('pets.json'),
    missionConfig: j('missions.json'),
    battleConfig: j('battle.json'),
    runConfig: j('run_config.json'),
    roadmapConfig: j('roadmap.json'),
  );
  final t0 = DateTime.utc(2026, 12, 27);
  final sp = data.speciesById['stag_saw']!;
  IndividualBug bug(
    String id,
    int roll, {
    LifeStage stage = LifeStage.larva,
    String species = 'stag_saw',
  }) => IndividualBug(
    id: id,
    speciesId: species,
    sizeMm: 40,
    potential: 1,
    temperament: Temperament.steadfast,
    sex: Sex.male,
    stage: stage,
    stageSince: t0,
    rolls: List.filled(8, roll),
  );

  test('같은 종만 견주고 알·아직 안 본 곤충·자기 자신은 뺀다', () {
    final me = bug('me', 50);
    SaveGame save(List<IndividualBug> b) =>
        SaveGame.initial(createdAt: t0).copyWith(bugs: [me, ...b]);
    expect(
      hatchRival(
        save([
          bug('egg', 99, stage: LifeStage.egg),
          bug('other', 99, species: 'stag_giant'),
          bug('later', 99),
        ]),
        data,
        me,
        sp,
        t0,
        unseen: {'later'},
      ),
      isNull,
    );
    final low = hatchRival(save([bug('a', 20)]), data, me, sp, t0)!;
    final best = hatchRival(
      save([bug('a', 20), bug('b', 90)]),
      data,
      me,
      sp,
      t0,
    )!;
    expect(best.avg, greaterThan(low.avg));
  });

  test('신규 계정에게만 버튼이 보인다', () {
    final from = DateTime.parse('${data.missionConfig!.newbie.from}T03:00:00Z');
    final fresh = SaveGame.initial(createdAt: from);
    final old = SaveGame.initial(
      createdAt: from.subtract(const Duration(days: 3)),
    );
    expect(newbieToday(data, fresh, from), 1);
    expect(newbieReady(data, fresh, from), isEmpty);
    expect(newbieToday(data, old, from), 0);
  });

  test('다음 할 일 — 첫날은 모루부터, 할 수 없는 것(펫)은 미루고, 다 하면 없다', () {
    final from = DateTime.parse('${data.missionConfig!.newbie.from}T03:00:00Z');
    final fresh = SaveGame.initial(createdAt: from);
    expect(newbieNextGoal(data, fresh, from)?.kind, 'gear');
    final geared = fresh.copyWith(
      equippedItems: {
        EquipSlot.values.first: EquipItem(
          slot: EquipSlot.values.first,
          tier: 0,
          options: const [],
        ),
      },
    );
    // 부화한 곤충이 없으면 펫 장착을 시키지 않는다.
    expect(newbieNextGoal(data, geared, from)?.kind, 'dexDiscover');
    expect(
      newbieNextGoal(data, geared.copyWith(bugs: [bug('a', 50)]), from)?.kind,
      'pets',
    );
  });

  test('차례로 열기 — 보스를 모으면 열리고, 쓰고 있거나 난이도를 넘긴 계정은 안 잠근다', () {
    final fresh = SaveGame.initial(createdAt: t0);
    expect(lockedTabs(data, fresh).keys, {kResearchTabIndex, kFairyTabIndex});
    expect(bossesToUnlock(data, fresh, 'attack'), 0);
    expect(bossesToUnlock(data, fresh, 'crit'), 1);
    final two = fresh.copyWith(bossDex: {'e01', 'e02'});
    expect(lockedTabs(data, two), isEmpty);
    for (final k in data.runConfig!.unlockBosses.keys) {
      expect(bossesToUnlock(data, two, k), 0, reason: k);
      // 오타면 영영 안 가려진다 — 키가 실제 강화·탭인지.
      expect({
        for (final u in UpgradeKind.values) u.key,
        'tab:fairy',
        'tab:research',
      }, contains(k));
    }
    expect(lockedTabs(data, fresh.copyWith(researchLevels: {'x': 1})).keys, {
      kFairyTabIndex,
    });
    expect(lockedTabs(data, fresh.copyWith(maxTierReached: 1)), isEmpty);
    // 요정 알만 있어도(결제 상품·정예 드롭) 요정 탭은 열려 있다. 아직 안 써 봤으니 NEW 는 뜬다.
    final egg = fresh.copyWith(
      fairy: fresh.fairy.copyWith(
        eggs: const [FairyEgg(id: 'e1', grade: FairyGrade.common)],
      ),
    );
    expect(lockedTabs(data, egg).keys, {kResearchTabIndex});
    expect(
      isNewUnlock(data, egg.copyWith(bossDex: {'e01'}), 'tab:fairy'),
      isTrue,
    );
  });

  test('새로 열렸어요 — 그 보스로 열린 것만, NEW 는 열린 뒤에만', () {
    final one = SaveGame.initial(createdAt: t0).copyWith(bossDex: {'e01'});
    final first = newlyUnlocked(data, one, 1);
    expect(first, containsAll(['crit', 'bossDamage', 'tab:fairy']));
    expect(first, isNot(contains('tab:research')));
    expect(newlyUnlocked(data, one, 3), isEmpty);
    expect(newlyUnlocked(data, one.copyWith(maxTierReached: 1), 1), isEmpty);
    expect(isNewUnlock(data, one, 'crit'), isTrue);
    expect(isNewUnlock(data, one, 'tab:research'), isFalse);
    // 처음부터 열려 있던 것에는 달지 않는다.
    expect(isNewUnlock(data, one, 'attack'), isFalse);
  });
}
