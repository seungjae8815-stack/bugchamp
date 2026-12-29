import 'package:core_models/core_models.dart' show ChatRules;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/guild_service.dart';
import '../../domain/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/art.dart';
import '../../ui/colors.dart';
import '../../ui/format.dart';
import '../../ui/game_dialog.dart';
import 'guild_mission_tab.dart' show guildHelpMission, guildMissionKindLabel;

/// 길드 도움 요청 모음(2026-12-29 사장님 — 요청마다 알림을 띄우면 길드원이 많을 때 너무 잦다).
/// 홈의 "길드 도움 N건" 한 줄에서 연다. 요청마다 모자란 전투력과 내가 도우면 성공하는지 보여 준다.
Future<void> showGuildHelpSheet(BuildContext context, WidgetRef ref) {
  final l = AppLocalizations.of(context);
  // 그 사이 다른 길드원이 끝냈을 수 있다 — 열 때 한 번 새로 받는다.
  ref.read(guildMissionProvider.notifier).refreshIfStale();
  return showGameDialog<void>(
    context,
    title: l.guildHelpTitle,
    iconWidget: gameIcon(
      'tab_mission',
      size: 40,
      fallback: Icons.flag_rounded,
      assetPath: 'assets/images/ui/guild/tab_mission.webp',
    ),
    content: const _HelpList(),
    actions: [gameDialogButton(l.actionClose, popOnTap(context))],
  );
}

class _HelpList extends ConsumerStatefulWidget {
  const _HelpList();

  @override
  ConsumerState<_HelpList> createState() => _HelpListState();
}

class _HelpListState extends ConsumerState<_HelpList> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final v = ref.watch(guildMissionProvider).value;
    final data = ref.watch(gameDataProvider).value;
    final rules = data?.chatRules ?? const ChatRules();
    final list = v == null
        ? const <GuildMissionInfo>[]
        : openHelpRequests(v, ref.read(clockProvider).now());
    final power = ref.read(guildMissionProvider.notifier).myPower;
    const dim = TextStyle(color: Color(0xAAFFFFFF), fontSize: 11.5);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.guildMissionHelpLeft(
            v?.helpRewardsLeft ?? 0,
            data?.guildConfig.mission.helpRewardsPerDay ?? 0,
          ),
          textAlign: TextAlign.center,
          style: dim,
        ),
        const SizedBox(height: 6),
        if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              l.guildHelpEmpty,
              textAlign: TextAlign.center,
              style: dim,
            ),
          ),
        for (final m in list)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${rules.maskNickname(m.ownerNick, fallback: l.nicknameFallback)} · ${guildMissionKindLabel(l, m.kind)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        m.total >= m.need
                            ? l.guildHelpReady(m.helperMax)
                            : power >= m.need - m.total
                            ? l.guildHelpEnough
                            : l.guildHelpShort(formatCompact(m.need - m.total)),
                        style: power >= m.need - m.total
                            ? dim.copyWith(color: const Color(0xFF9FE08A))
                            : dim,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                FilledButton(
                  key: ValueKey('guildHelp:${m.id}'),
                  onPressed: _busy
                      ? null
                      : () async {
                          setState(() => _busy = true);
                          await guildHelpMission(context, ref, m.id);
                          if (mounted) setState(() => _busy = false);
                        },
                  style: FilledButton.styleFrom(
                    backgroundColor: kHoney,
                    foregroundColor: kHoneyInk,
                    visualDensity: VisualDensity.compact,
                  ),
                  child: Text(l.guildMissionHelp),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
