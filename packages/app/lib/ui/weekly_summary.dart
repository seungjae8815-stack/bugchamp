import 'dart:async';
import 'dart:math' as math;

import 'package:core_save/core_save.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/providers.dart';
import '../l10n/app_localizations.dart';
import 'game_dialog.dart';
import 'home_news.dart';

/// 주간 요약(2026-11-12 사장님 확정) — 새 결투 주(월 09시)에 지난주 기록 한 장.
///
/// 기기 설정(SharedPreferences)에 센다 — 진행·보상과 무관한 안내라 세이브에 넣지 않는다(세이브 크기·서버 검사 밖).
/// 기기를 바꾸면 그 주 기록은 처음부터다(괜찮다 — 자랑거리일 뿐).
class WeeklyStats {
  static const _week = 'wk.id';
  static const _levels = 'wk.levels';
  static const _lucky = 'wk.lucky';
  static const _awaken = 'wk.awaken';
  static const _abyss = 'wk.abyss';

  /// 아직 안 본 지난주 기록(강화·대성공·각성·심연 순) — 열어 볼 때까지 남는다.
  static const _unseen = 'wk.unseen';

  /// 강화를 샀다 — 오른 레벨·대성공·각성 수를 더한다.
  static Future<void> addUpgrade({
    int levels = 0,
    int lucky = 0,
    int awaken = 0,
  }) async {
    try {
      final p = await SharedPreferences.getInstance();
      for (final (key, n) in [
        (_levels, levels),
        (_lucky, lucky),
        (_awaken, awaken),
      ]) {
        if (n > 0) await p.setInt(key, (p.getInt(key) ?? 0) + n);
      }
    } catch (_) {}
  }

  /// 이번 주 심연 층을 본 순간(앱이 뒤로 갈 때) — 가장 높은 값만 남긴다.
  static Future<void> noteAbyss(int floor) async {
    if (floor <= 0) return;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setInt(_abyss, math.max(p.getInt(_abyss) ?? 0, floor));
    } catch (_) {}
  }
}

/// 앱 시작 시 — 지난번에 센 주와 지금 주가 다르면 그 기록을 접어 두고 새로 센다.
/// 접어 둔 기록은 홈 확성기 버튼에 걸어 둔다([homeNewsProvider]).
Future<void> queueWeeklySummary(BuildContext context, WidgetRef ref) async {
  final SharedPreferences p;
  try {
    p = await SharedPreferences.getInstance();
  } catch (_) {
    return;
  }
  if (!context.mounted) return;
  final battle = ref.read(gameDataProvider).value?.battleConfig;
  if (battle == null) return;
  final week = abyssWeekId(ref.read(clockProvider).now().toUtc(), battle);
  final last = p.getString(WeeklyStats._week);
  if (last != week) {
    const keys = [
      WeeklyStats._levels,
      WeeklyStats._lucky,
      WeeklyStats._awaken,
      WeeklyStats._abyss,
    ];
    final counts = [for (final k in keys) p.getInt(k) ?? 0];
    // 처음 세기 시작한 기기(지난 기록 없음)·아무것도 안 한 주는 알리지 않는다.
    if (last != null && counts.any((n) => n > 0)) {
      await p.setStringList(WeeklyStats._unseen, [
        for (final n in counts) '$n',
      ]);
    } else {
      await p.remove(WeeklyStats._unseen);
    }
    await p.setString(WeeklyStats._week, week);
    for (final k in keys) {
      await p.remove(k);
    }
  }
  final unseen = p.getStringList(WeeklyStats._unseen);
  if (unseen == null || unseen.length != 4 || !context.mounted) return;
  final [levels, lucky, awaken, abyss] = [
    for (final v in unseen) int.tryParse(v) ?? 0,
  ];
  ref.read(homeNewsProvider.notifier).add('weekly', (context) async {
    await p.remove(WeeklyStats._unseen);
    if (!context.mounted) return;
    final l = AppLocalizations.of(context);
    final nav = Navigator.of(context);
    final lines = [
      if (levels > 0) (Icons.trending_up_rounded, l.weeklyLevels('$levels')),
      if (lucky > 0) (Icons.auto_awesome_rounded, l.weeklyLucky('$lucky')),
      if (awaken > 0) (Icons.bolt_rounded, l.weeklyAwaken('$awaken')),
      if (abyss > 0) (Icons.layers_rounded, l.weeklyAbyss('$abyss')),
    ];
    await showGameDialog<void>(
      context,
      title: l.weeklyTitle,
      subtitle: l.weeklySubtitle,
      icon: Icons.event_note_rounded,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (icon, text) in lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Icon(icon, color: const Color(0xFFFFD977), size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      text,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      actions: [
        gameDialogButton(l.whatsNewOk, () {
          if (nav.mounted && nav.canPop()) nav.pop();
        }),
      ],
    );
  });
}
