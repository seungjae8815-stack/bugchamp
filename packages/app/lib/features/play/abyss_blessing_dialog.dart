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
import '../../ui/colors.dart';
import 'upgrade_fork_dialog.dart' show huntChoiceCard, huntModText;

/// 심연 축복 창(2026-12-28 사장님 확정) — 이번 주에 깬 10층마다 카드 3장 중 1장. 고르면 다음 층으로 넘어간다.
Future<void> showAbyssBlessingDialog(BuildContext context) {
  final l = AppLocalizations.of(context);
  // 고르면 같은 자리에 다음 층 카드가 나온다 — 되돌릴 수 없으니 두 번 누름은 버린다.
  final sincePick = Stopwatch();
  return showGameDialog<void>(
    context,
    title: l.abyssBlessingTitle,
    icon: Icons.style_rounded,
    content: Consumer(
      builder: (context, ref, _) {
        final save = ref.watch(saveControllerProvider).value;
        final run = ref.watch(gameDataProvider).value?.runConfig;
        if (save == null || run == null) return const SizedBox.shrink();
        final floor = pendingBlessingFloors(save, run).firstOrNull;
        Widget art(AbyssMutation b) =>
            switch (UpgradeKind.fromKeyOrNull(b.icon)) {
              final kind? => upgradeImage(
                kind,
                size: 38,
                fallback: const Icon(Icons.style_rounded, color: kHoney),
              ),
              _ => const Icon(Icons.style_rounded, color: kHoney),
            };
        final owned = <String, int>{};
        for (final id in save.abyssBlessings.values) {
          owned[id] = (owned[id] ?? 0) + 1;
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.abyssBlessingBody(run.abyss.milestoneEvery),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 12.5),
            ),
            const SizedBox(height: 10),
            if (floor != null) ...[
              Text(
                l.abyssBlessingFloor(floor),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: kHoney,
                  fontWeight: FontWeight.w900,
                  fontSize: 14.5,
                ),
              ),
              const SizedBox(height: 6),
              for (final b in blessingOfferOf(save, run, floor))
                huntChoiceCard(
                  name: huntModText(context, b.name),
                  desc: huntModText(context, b.desc),
                  selected: false,
                  icon: art(b),
                  onTap: () {
                    if (sincePick.isRunning &&
                        sincePick.elapsedMilliseconds < 700) {
                      return;
                    }
                    sincePick
                      ..reset()
                      ..start();
                    unawaited(
                      ref
                          .read(saveControllerProvider.notifier)
                          .pickBlessingNow(floor, b.id),
                    );
                  },
                ),
            ],
            if (owned.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                l.abyssBlessingOwned(save.abyssBlessings.length),
                style: const TextStyle(
                  color: Color(0xFFD1C4E9),
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5,
                ),
              ),
              const SizedBox(height: 4),
              for (final e in owned.entries)
                if (run.abyss.blessing(e.key) case final b?)
                  Text(
                    '${huntModText(context, b.name)}'
                    '${e.value > 1 ? ' ×${e.value}' : ''} — '
                    '${huntModText(context, b.desc)}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
            ],
          ],
        );
      },
    ),
    actions: [gameDialogButton(l.actionClose, popOnTap(context))],
  );
}
