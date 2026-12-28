import 'dart:math' as math;

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';

import 'abyss_progress.dart';
import 'save_game.dart';

/// 결투 승리 골드(2026-12-28 사장님 확정) — 지금 사냥터 몬스터 [BattleConfig.winKills] 마리분.
/// 처치 수로 재서 앱·서버가 전력을 몰라도 같은 값이 나온다(골드 배율은 강화 몫만).
int duelWinGold(SaveGame s, RunConfig run, BattleConfig battle) {
  final flat = battle.winGold(s.pvpTrophies, 1);
  if (battle.winKills <= 0) return flat;
  final perKill = rewardGold(
    run,
    s.stageNumber - 1,
    deriveStats(
      run,
      upgradeLevels: s.upgradeLevels,
      characterLevel: s.level,
      bugsCollected: s.bugBuffCount,
    ).rewardMultiplier,
    tier: s.difficultyTier,
    abyssFloor: activeAbyssFloor(s),
  );
  return math.max(flat, addCurrency(0, perKill.toDouble() * battle.winKills));
}
