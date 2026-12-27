import 'dart:convert';
import 'dart:io';

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:test/test.dart';

/// 매일 결투 상자(2026-12-27) — 실제 battle.json 으로 본다.
void main() {
  final cfg = BattleConfig.fromJson(
    jsonDecode(File('../app/assets/data/battle.json').readAsStringSync())
        as Map<String, dynamic>,
  );
  // 23:00 KST — 한 시간 뒤면 다음 날이다.
  final t = DateTime.utc(2026, 12, 28, 14);

  test('3번을 끝내야 열리고 하루 한 번 · 날이 바뀌면 판수가 0부터', () {
    var s = SaveGame.initial(createdAt: t);
    for (var i = 0; i < cfg.duelChest.fights; i++) {
      expect(claimDuelChest(s, cfg, t), isNull);
      s = noteDuelDone(s, cfg, t);
    }
    final got = claimDuelChest(s, cfg, t)!;
    expect(
      got.materials[MaterialKind.fossil]! -
          (s.materials[MaterialKind.fossil] ?? 0),
      cfg.duelChest.fossil,
    );
    expect(got.skillGradeShards['rare'], 3);
    expect(claimDuelChest(noteDuelDone(got, cfg, t), cfg, t), isNull);
    final next = t.add(const Duration(hours: 2));
    expect(duelsToday(got, cfg, next), 0);
    expect(duelChestReady(got, cfg, next), isFalse);
  });

  test('젤리는 없다(매일 도는 통로)', () {
    expect(cfg.duelChest.fights, 3);
    expect(cfg.duelChest.grant.jelly, 0);
  });
}
