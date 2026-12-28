import 'dart:async';

import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/providers.dart';
import '../../domain/save_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/art.dart';
import '../../ui/game_dialog.dart';
import '../../ui/format.dart';
import '../../ui/colors.dart';

/// 강화 갈림길 창(2026-12-28 사장님 확정) — 강화 설명 + 레벨마다 둘 중 하나. 첫 선택은 바로, 바꾸면 무료지만 몇 시간 뒤.
Future<void> showUpgradeForkDialog(
  BuildContext context, {
  required UpgradeKind kind,
  required String title,
  required String body,
}) {
  final l = AppLocalizations.of(context);
  return showGameDialog<void>(
    context,
    title: title,
    iconWidget: upgradeImage(
      kind,
      size: 44,
      fallback: const Icon(Icons.call_split_rounded, color: kHoney),
    ),
    content: Consumer(
      builder: (context, ref, _) {
        final save = ref.watch(saveControllerProvider).value;
        final run = ref.watch(gameDataProvider).value?.runConfig;
        final forks = run?.upgradeForks[kind];
        if (save == null || run == null || forks == null) {
          return const SizedBox.shrink();
        }
        final now = ref.read(clockProvider).now().toUtc();
        final hours = run.upgradeForkRepickHours.round().toString();
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              keepWords(body),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 12.5),
            ),
            for (final f in forks.entries) ...[
              const SizedBox(height: 10),
              Text(
                [
                  l.skillForkAt('${f.key}'),
                  ?_status(l, save, kind, f.key, now),
                ].join(' · '),
                style: const TextStyle(
                  color: kHoney,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 4),
              for (final (i, o) in f.value.indexed)
                huntChoiceCard(
                  name: huntModText(context, o.name),
                  desc: huntModText(context, o.desc),
                  selected: save.upgradeForks[upgradeForkKey(kind, f.key)] == i,
                  onTap: save.upgradeLevel(kind) < f.key
                      ? null
                      : () => unawaited(
                          _pick(context, ref, l, kind, f.key, i, o, hours),
                        ),
                ),
            ],
            Text(
              l.skillForkNote(hours),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white54, fontSize: 11.5),
            ),
          ],
        );
      },
    ),
    actions: [gameDialogButton(l.actionClose, popOnTap(context))],
  );
}

/// 잠김·대기 안내(없으면 null).
String? _status(
  AppLocalizations l,
  SaveGame save,
  UpgradeKind kind,
  int at,
  DateTime now,
) {
  if (save.upgradeLevel(kind) < at) return l.skillForkLocked('$at');
  final ready = save.upgradeForkReadyAt[upgradeForkKey(kind, at)];
  if (ready == null) return null;
  final wait = DateTime.fromMillisecondsSinceEpoch(
    ready * 1000,
    isUtc: true,
  ).difference(now);
  return wait > Duration.zero
      ? l.skillForkWait(formatShortDuration(wait, l.localeName))
      : null;
}

Future<void> _pick(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l,
  UpgradeKind kind,
  int at,
  int option,
  AbyssMutation o,
  String hours,
) async {
  final had = ref
      .read(saveControllerProvider)
      .requireValue
      .upgradeForks[upgradeForkKey(kind, at)];
  if (had == option) return;
  if (had != null) {
    final ok = await showGameDialog<bool>(
      context,
      title: l.skillForkPick,
      content: Text(
        l.skillForkConfirm(huntModText(context, o.name), hours),
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 13),
      ),
      actions: [
        gameDialogButton(
          l.actionCancel,
          popOnTap(context, false),
          primary: false,
        ),
        gameDialogButton(l.skillForkChange, popOnTap(context, true)),
      ],
    );
    if (ok != true) return;
  }
  await ref
      .read(saveControllerProvider.notifier)
      .chooseUpgradeForkNow(kind, at, option);
}

/// 고를 수 있는 칸 하나 — 이름 + 효과(갈림길·축복 공용).
Widget huntChoiceCard({
  required String name,
  required String desc,
  required bool selected,
  Widget? icon,
  VoidCallback? onTap,
}) => Padding(
  padding: const EdgeInsets.only(bottom: 6),
  child: InkWell(
    borderRadius: BorderRadius.circular(10),
    onTap: onTap,
    child: Opacity(
      opacity: onTap == null && !selected ? 0.5 : 1,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? kHoney.withValues(alpha: 0.22)
              : const Color(0x18FFFFFF),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? kHoney : const Color(0x33FFFFFF),
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            if (icon != null) ...[icon, const SizedBox(width: 10)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                    ),
                  ),
                  Text(
                    keepWords(desc),
                    style: const TextStyle(
                      color: Color(0xFFC5E1A5),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  ),
);

String huntModText(BuildContext context, Map<String, String> m) =>
    m[Localizations.localeOf(context).languageCode] ?? m['en'] ?? m['ko'] ?? '';
