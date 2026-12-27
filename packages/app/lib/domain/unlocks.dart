import 'dart:math' as math;

import 'package:core_save/core_save.dart';

import '../data/game_data.dart';
import 'providers.dart';

/// 차례로 열기(2026-12-27, `run_config.json → unlockBosses`) — 처음부터 강화 15줄·탭 9개가 다 보여 무엇을 할지 몰랐다.
/// 키 = 강화 `UpgradeKind.key` 또는 `tab:이름`, 값 = 모아야 하는 사냥터 보스 수. 없는 키는 처음부터 열려 있다.
/// 화면에서만 가린다(서버는 모른다). 난이도를 하나라도 넘긴 계정은 모두 열려 있다.
///
/// 열리기까지 남은 보스 수(0 = 열림).
int bossesToUnlock(GameData data, SaveGame save, String key) {
  final run = data.runConfig;
  final need = run?.unlockBosses[key] ?? 0;
  if (run == null || need <= 0 || save.topTier > 0) return 0;
  return math.max(
    0,
    need - collectedBosses(save, run, data.roadmapConfig).length,
  );
}

/// 보스 [bosses] 마리째에 새로 열리는 키들(이미 쓰고 있던 것은 뺀다) — 클리어 창의 "새로 열렸어요".
List<String> newlyUnlocked(GameData data, SaveGame save, int bosses) => [
  if (save.topTier == 0)
    for (final e
        in (data.runConfig?.unlockBosses ?? const <String, int>{}).entries)
      if (e.value == bosses &&
          !(e.key == 'tab:research' && save.researchLevels.isNotEmpty) &&
          !save.upgradeLevels.entries.any(
            (u) => u.key.key == e.key && u.value > 0,
          ))
        e.key,
];

/// 이미 쓰고 있는 탭인가 — 잠그지 않는다. 요정 알만 있어도(결제 상품·정예 드롭) 연다.
bool _tabInUse(SaveGame save, String key) => switch (key) {
  'tab:research' =>
    save.researchLevels.isNotEmpty || save.researchSlots.isNotEmpty,
  'tab:fairy' =>
    save.fairy.fairies.isNotEmpty ||
        save.fairy.eggs.isNotEmpty ||
        save.fairy.nest != null,
  _ => false,
};

/// 새로 열린 뒤 아직 안 써 본 것인가("NEW" 표시) — 강화는 한 번 사면, 탭은 한 번 열어 보면 꺼진다.
bool isNewUnlock(GameData data, SaveGame save, String key) =>
    save.topTier == 0 &&
    // 알만 있는 것은 아직 안 써 본 것이다 — 첫 보스가 알을 줘서 요정 탭 NEW 가 안 떴다(2026-12-27 에뮬 점검).
    (!_tabInUse(save, key) ||
        (key == 'tab:fairy' &&
            save.fairy.fairies.isEmpty &&
            save.fairy.nest == null)) &&
    (data.runConfig?.unlockBosses[key] ?? 0) > 0 &&
    bossesToUnlock(data, save, key) == 0;

/// 잠긴 하단 탭 → 남은 보스 수. 이미 쓰고 있는 탭은 잠그지 않는다.
Map<int, int> lockedTabs(GameData data, SaveGame save) {
  int left(String key) =>
      _tabInUse(save, key) ? 0 : bossesToUnlock(data, save, key);
  final research = left('tab:research');
  final fairy = left('tab:fairy');
  return {
    if (research > 0) kResearchTabIndex: research,
    if (fairy > 0) kFairyTabIndex: fairy,
  };
}
