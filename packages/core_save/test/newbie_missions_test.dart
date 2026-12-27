import 'dart:convert';
import 'dart:io';

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:test/test.dart';

/// 신규 7일 미션(2026-12-26) — 실제 missions.json 으로 본다.
void main() {
  Map<String, dynamic> read(String f) =>
      jsonDecode(File('../app/assets/data/$f').readAsStringSync())
          as Map<String, dynamic>;
  final cfg = MissionConfig.fromJson(read('missions.json')).newbie;
  final battle = BattleConfig.fromJson(read('battle.json'));
  final t0 = DateTime.parse('${cfg.from}T03:00:00Z');
  final done = SaveGame.initial(createdAt: t0).copyWith(
    equippedBugIds: ['a', 'b', 'c'],
    equippedItems: {
      EquipSlot.values.first: EquipItem(
        slot: EquipSlot.values.first,
        tier: 0,
        options: const [],
      ),
    },
    dex: {for (var i = 0; i < 20; i++) 's$i': const DexEntry()},
    bossDex: {for (var i = 0; i < 11; i++) 'b$i'},
  );

  test('7일 · 목표 종류와 보상이 모두 있다 · 젤리 합 50 · 조각 합 50', () {
    expect(cfg.days.length, 7);
    for (final d in cfg.days) {
      expect(d.goals, isNotEmpty);
      expect(d.grant.isEmpty, isFalse);
      for (final g in d.goals) {
        expect(AchievementDef.kinds, contains(g.kind), reason: g.id);
        expect(g.desc.keys, containsAll(['ko', 'en', 'ja']));
      }
    }
    expect(cfg.days.fold(0, (a, d) => a + d.grant.jelly), 50);
    expect(
      cfg.days.fold(0, (a, d) => a + (d.grant.skillGradeShards['rare'] ?? 0)),
      50,
    );
  });

  test('날마다 한 칸씩 열리고 한 번만 받는다 · 늦어도 마감이 없다', () {
    expect(newbieDay(done, cfg, battle, t0), 1);
    final a = claimNewbie(done, cfg, battle, t0)!;
    expect(newbieClaimed(a), {1});
    expect(
      a.skillGradeShards['rare'],
      cfg.days[0].grant.skillGradeShards['rare'],
    );
    expect(claimNewbie(a, cfg, battle, t0), isNull);
    // 한 달 뒤 — 목표를 채운 칸만 남김없이.
    final late = t0.add(const Duration(days: 30));
    final can = newbieClaimable(a, cfg, battle, late);
    expect(can, contains(2));
    expect(can, isNot(contains(3))); // 장비·스킬이 없다
    expect(
      newbieClaimable(SaveGame.initial(createdAt: t0), cfg, battle, late),
      isEmpty,
    );
  });

  test('시작일 전에 만든 계정은 대상이 아니다 · 다 받으면 사라진다', () {
    final old = SaveGame.initial(
      createdAt: t0.subtract(const Duration(days: 2)),
    );
    expect(newbieDay(old, cfg, battle, t0), 0);
    final all = done.copyWith(offers: {kOfferNewbieClaimed: '1,2,3,4,5,6,7'});
    expect(newbieDay(all, cfg, battle, t0), 0);
  });
}
