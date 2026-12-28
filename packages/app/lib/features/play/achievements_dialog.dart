import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/game_data.dart';
import '../../domain/audio_service.dart';
import '../../domain/providers.dart';
import '../../domain/save_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/art.dart';
import '../../ui/game_dialog.dart';

/// 업적 · 칭호 창(2026-11-10) — 진행도를 보여 주고, 달성한 업적을 눌러 칭호로 단다(다시 누르면 뗀다).
Future<void> showAchievementsDialog(BuildContext context) {
  final l = AppLocalizations.of(context);
  return showGameDialog<void>(
    context,
    title: l.achievementsTitle,
    iconWidget: gameIcon(
      'event_fun',
      size: 40,
      fallback: Icons.emoji_events_rounded,
    ),
    content: Consumer(
      builder: (context, ref, _) {
        final save = ref.watch(saveControllerProvider).value;
        final data = ref.watch(gameDataProvider).value;
        final run = data?.runConfig;
        if (save == null || run == null) return const SizedBox.shrink();
        final lang = Localizations.localeOf(context).languageCode;
        final conquer = data?.dexConfig?.conquerLevel ?? 1;
        String pick(Map<String, String> m) =>
            m[lang] ?? m['en'] ?? m['ko'] ?? '';
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.55,
          ),
          child: ListView(
            shrinkWrap: true,
            children: [
              Text(
                l.achievementsBody,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 6),
              for (final d in run.achievements)
                () {
                  final p = achievementProgress(save, d, conquerLevel: conquer);
                  final done = p >= d.goal;
                  final on = save.title == d.id;
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    onTap: done
                        ? () => ref
                              .read(saveControllerProvider.notifier)
                              .setTitle(on ? null : d.id)
                        : null,
                    leading: Icon(
                      on
                          ? Icons.workspace_premium_rounded
                          : done
                          ? Icons.emoji_events_rounded
                          : Icons.lock_outline_rounded,
                      color: done ? const Color(0xFFFFD977) : Colors.white30,
                    ),
                    title: Text(
                      '「${pick(d.title)}」',
                      style: TextStyle(
                        color: done ? Colors.white : Colors.white54,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    subtitle: Text(
                      '${pick(d.desc)} · ${p.clamp(0, d.goal)}/${d.goal}',
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                      ),
                    ),
                    trailing: on
                        ? Text(
                            l.achievementsWearing,
                            style: const TextStyle(
                              color: Color(0xFFFFD977),
                              fontWeight: FontWeight.w900,
                              fontSize: 11,
                            ),
                          )
                        : null,
                  );
                }(),
            ],
          ),
        );
      },
    ),
    actions: [gameDialogButton(l.actionClose, popOnTap(context))],
  );
}

String _pick(BuildContext context, Map<String, String> m) =>
    m[Localizations.localeOf(context).languageCode] ?? m['en'] ?? m['ko'] ?? '';

/// 새 칭호 창(2026-12-28) — 이루는 순간 알려 주고 바로 달 수 있다. 여럿이면 마지막 하나만 크게.
Future<void> showTitleGot(BuildContext context, List<String> ids) async {
  final l = AppLocalizations.of(context);
  final container = ProviderScope.containerOf(context);
  final run = container.read(gameDataProvider).value?.runConfig;
  final defs = [
    for (final d in run?.achievements ?? const <AchievementDef>[])
      if (ids.contains(d.id)) d,
  ];
  if (defs.isEmpty) return;
  final d = defs.last;
  AudioService.instance.sfxRare();
  final wear = await showGameDialog<bool>(
    context,
    title: l.titleGotTitle,
    iconWidget: gameIcon(
      'event_fun',
      size: 44,
      fallback: Icons.emoji_events_rounded,
    ),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '「${_pick(context, d.title)}」',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFFFFD977),
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _pick(context, d.desc),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70, fontSize: 13),
        ),
        if (defs.length > 1) ...[
          const SizedBox(height: 8),
          Text(
            l.titleGotMore('${defs.length - 1}'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ],
    ),
    actions: [
      gameDialogButton(
        l.actionClose,
        () => Navigator.pop(context, false),
        primary: false,
      ),
      gameDialogButton(l.titleWear, () => Navigator.pop(context, true)),
    ],
  );
  if (wear == true) {
    await container.read(saveControllerProvider.notifier).setTitle(d.id);
  }
}

/// 가장 가까운 업적 한 줄(프로필) — 시작도 안 한 것뿐이면 null.
Widget? nearestTitleLine(BuildContext context, SaveGame? save, GameData data) {
  final run = data.runConfig;
  if (save == null || run == null) return null;
  final conquer = data.dexConfig?.conquerLevel ?? 1;
  AchievementDef? best;
  var bestRatio = 0.0, bestN = 0;
  for (final d in run.achievements) {
    final n = achievementProgress(save, d, conquerLevel: conquer);
    final r = n / d.goal;
    if (r < 1 && r > bestRatio) {
      best = d;
      bestRatio = r;
      bestN = n;
    }
  }
  if (best == null) return null;
  return Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Text(
      AppLocalizations.of(context).titleNearest(
        '「${_pick(context, best.title)}」',
        '$bestN',
        '${best.goal}',
      ),
      textAlign: TextAlign.center,
      style: const TextStyle(color: Colors.white70, fontSize: 12),
    ),
  );
}
