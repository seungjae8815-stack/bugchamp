import 'package:core_models/core_models.dart' show LifeStage;
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/game_data.dart';
import '../../domain/providers.dart';
import '../../domain/save_controller.dart';
import '../../domain/unlocks.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/sheet_close.dart';
import '../../ui/art.dart';
import '../../ui/colors.dart';
import '../../ui/toast.dart';
import '../shop/attendance_sheet.dart' show grantChips;

/// 지금 받을 수 있는 신규 미션 날 번호(빨간 점·창 공용).
List<int> newbieReady(GameData data, SaveGame save, DateTime now) {
  final cfg = data.missionConfig?.newbie;
  if (cfg == null) return const [];
  return newbieClaimable(
    save,
    cfg,
    data.battleConfig ?? const BattleConfig(),
    now.toUtc(),
    conquerLevel: data.dexConfig?.conquerLevel ?? 1,
  );
}

/// 며칠째인가(0 = 대상 아님·다 받음 — 버튼을 숨긴다).
int newbieToday(GameData data, SaveGame save, DateTime now) {
  final cfg = data.missionConfig?.newbie;
  if (cfg == null) return 0;
  return newbieDay(
    save,
    cfg,
    data.battleConfig ?? const BattleConfig(),
    now.toUtc(),
  );
}

/// 다음에 할 일 하나 — 열린 날 중 아직 안 채운 첫 목표. 받을 것이 있거나 다 했으면 null.
/// 지금 할 수 없는 것(부화한 곤충이 없는데 펫 장착 등)은 뒤로 미룬다.
AchievementDef? newbieNextGoal(GameData data, SaveGame save, DateTime now) {
  final cfg = data.missionConfig?.newbie;
  if (cfg == null || newbieReady(data, save, now).isNotEmpty) return null;
  final today = newbieToday(data, save, now);
  final got = newbieClaimed(save);
  final left = [
    for (var d = 1; d <= cfg.days.length && d <= today; d++)
      if (!got.contains(d))
        for (final g in cfg.days[d - 1].goals)
          if (!achievementDone(
            save,
            g,
            conquerLevel: data.dexConfig?.conquerLevel ?? 1,
          ))
            g,
  ];
  final hatched = save.bugs.where((b) => b.stage != LifeStage.egg).length;
  bool can(AchievementDef g) => switch (g.kind) {
    'pets' || 'train' => hatched > save.equippedBugIds.length,
    'duel' => hatched >= 3,
    _ => true,
  };
  return left.where(can).firstOrNull ?? left.firstOrNull;
}

/// 목표를 하는 곳(탭 번호). 홈(0)은 사냥·보스.
int _goalTab(AchievementDef g) => switch (g.kind) {
  'pets' || 'train' || 'dexConquer' => kStorageTabIndex,
  'gear' => kEquipTabIndex,
  'skills' => kSkillTabIndex,
  'duel' => kBattleTabIndex,
  'researchTotal' => kResearchTabIndex,
  _ => 0,
};

/// 신규 7일 미션 창(2026-12-26) — 규칙·기록은 core_save `newbie_missions.dart`, 받기는 서버 `/offer/claim`.
Future<void> showNewbieSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xF2141F0E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.8,
      ),
      builder: (_) => const SafeArea(top: false, child: _NewbieBody()),
    );

class _NewbieBody extends ConsumerStatefulWidget {
  const _NewbieBody();

  @override
  ConsumerState<_NewbieBody> createState() => _NewbieBodyState();
}

class _NewbieBodyState extends ConsumerState<_NewbieBody> {
  bool _busy = false;

  Future<void> _claim(AppLocalizations l) async {
    setState(() => _busy = true);
    final err = await ref
        .read(saveControllerProvider.notifier)
        .claimOffer('newbie');
    if (!mounted) return;
    setState(() => _busy = false);
    showCenterToast(
      context,
      err == null
          ? l.newbieClaimed
          : err == 'nothing_to_claim'
          ? l.todayNothing
          : l.fairyRerollNetwork,
    );
  }

  /// 목표 줄을 누르면 그 일을 하는 탭으로 간다. 아직 안 열린 탭이면 여는 법을 알린다.
  void _go(AppLocalizations l, AchievementDef g) {
    final tab = _goalTab(g);
    final locked = lockedTabs(
      ref.read(gameDataProvider).requireValue,
      ref.read(saveControllerProvider).requireValue,
    )[tab];
    if (locked != null) {
      showCenterToast(context, l.tabLocked(locked));
      return;
    }
    ref.read(tabIndexProvider.notifier).set(tab);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final data = ref.watch(gameDataProvider).requireValue;
    final save = ref.watch(saveControllerProvider).requireValue;
    final now = ref.read(clockProvider).now();
    final days = data.missionConfig?.newbie.days ?? const <NewbieDay>[];
    final got = newbieClaimed(save);
    final ready = newbieReady(data, save, now);
    // 다 받으면 0 이 된다 — 그때는 모든 칸이 '받음'이라 열린 것으로 그린다.
    final today = got.length >= days.length
        ? days.length
        : newbieToday(data, save, now);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              gameIcon('mission', size: 30, fallback: Icons.flag_rounded),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.newbieTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 17,
                  ),
                ),
              ),
              const SheetCloseButton(),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l.newbieSub,
            style: const TextStyle(color: Colors.white70, fontSize: 11.5),
          ),
          const SizedBox(height: 10),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (var d = 1; d <= days.length; d++)
                    _day(
                      l,
                      locale,
                      save,
                      days[d - 1],
                      d,
                      open: d <= today,
                      claimed: got.contains(d),
                      ready: ready.contains(d),
                      conquerLevel: data.dexConfig?.conquerLevel ?? 1,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          FilledButton(
            onPressed: ready.isNotEmpty && !_busy ? () => _claim(l) : null,
            style: FilledButton.styleFrom(
              backgroundColor: kHoney,
              foregroundColor: kHoneyInk,
              minimumSize: const Size.fromHeight(46),
            ),
            child: Text(
              ready.isEmpty ? l.todayNothing : l.mailClaimAll,
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }

  Widget _day(
    AppLocalizations l,
    String locale,
    SaveGame save,
    NewbieDay day,
    int n, {
    required bool open,
    required bool claimed,
    required bool ready,
    required int conquerLevel,
  }) => Opacity(
    opacity: claimed || !open ? 0.55 : 1,
    child: Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: ready ? const Color(0x33EBA52F) : const Color(0x22000000),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ready ? kHoney : const Color(0x22FFFFFF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                l.newbieDayN('$n'),
                style: TextStyle(
                  color: open ? kHoney : Colors.white70,
                  fontWeight: FontWeight.w900,
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  claimed
                      ? l.newbieGot
                      : open
                      ? ''
                      : l.newbieLocked,
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ),
              for (final (icon, count) in grantChips(day.grant)) ...[
                const SizedBox(width: 6),
                icon,
                const SizedBox(width: 2),
                Text(
                  '$count',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                  ),
                ),
              ],
            ],
          ),
          for (final g in day.goals)
            _goal(l, locale, save, g, conquerLevel, open: open && !claimed),
        ],
      ),
    ),
  );

  Widget _goal(
    AppLocalizations l,
    String locale,
    SaveGame save,
    AchievementDef g,
    int conquerLevel, {
    required bool open,
  }) {
    final v = achievementProgress(
      save,
      g,
      conquerLevel: conquerLevel,
    ).clamp(0, g.goal);
    final done = v >= g.goal;
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              g.desc[locale] ?? g.desc['en'] ?? g.id,
              style: const TextStyle(color: Colors.white, fontSize: 12.5),
            ),
          ),
          Text(
            '$v/${g.goal}',
            style: TextStyle(
              color: done ? const Color(0xFF9CCC65) : Colors.white70,
              fontWeight: FontWeight.w900,
              fontSize: 12.5,
            ),
          ),
          if (open && !done)
            const Icon(Icons.chevron_right, size: 18, color: kHoney),
        ],
      ),
    );
    return open && !done ? InkWell(onTap: () => _go(l, g), child: row) : row;
  }
}
