import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/providers.dart';
import '../../domain/save_controller.dart';
import '../../domain/store_iap_service.dart' show storePricesProvider;
import '../../l10n/app_localizations.dart';
import '../../ui/sheet_close.dart';
import '../../ui/art.dart';
import '../../ui/colors.dart';
import '../../ui/format.dart';
import '../../ui/game_dialog.dart';
import '../../ui/toast.dart';
import 'craft_screen.dart' show buyIapProduct;

/// 출석부 그림(`assets/images/ui/icon/attendance.webp`) — 홈 버튼·상점 줄·창 제목 공용.
Widget attendanceIcon({required double size}) =>
    gameIcon('attendance', size: size, fallback: Icons.event_available_rounded);

/// 출석부(2026-11-24 사장님) — 왼쪽 줄은 누구나 받는 무료 보상, 오른쪽 줄은 출석 패스 보상.
/// 규칙·기록은 core_save `offers.dart`(서버 소유 `ofr`), 출석은 서버 행동 `/offer/claim`.
Future<void> showAttendanceSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xF2141F0E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.86,
      ),
      builder: (ctx) => const SafeArea(top: false, child: _AttendanceBody()),
    );

class _AttendanceBody extends ConsumerStatefulWidget {
  const _AttendanceBody();

  @override
  ConsumerState<_AttendanceBody> createState() => _AttendanceBodyState();
}

class _AttendanceBodyState extends ConsumerState<_AttendanceBody> {
  static const _rowHeight = 74.0;
  static const _dayWidth = 50.0;
  bool _busy = false;
  ScrollController? _scroll;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final data = ref.watch(gameDataProvider).requireValue;
    final save = ref.watch(saveControllerProvider).requireValue;
    final iap = data.iapConfig;
    final battle = data.battleConfig ?? const BattleConfig();
    final now = ref.read(clockProvider).now().toUtc();
    final seasonId = iap == null ? null : seasonPassId(save, iap, now);
    if (iap == null || seasonId == null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          l.seasonNotOpen,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white),
        ),
      );
    }
    final days = seasonDays(save, seasonId);
    final max = seasonLength(iap);
    final can = seasonCanCheckIn(save, iap, battle, now);
    final paid = seasonPaidOn(save, seasonId);
    final pass = iap.firstOfType(IapType.seasonPass);
    final backlog = seasonPaidBacklog(save, iap, seasonId);
    // 한 바퀴를 다 돌았다 — 다음 출석이 새 바퀴의 1번째(그때까지 28/28 과 도장이 남는다).
    final roundDone = seasonRoundDone(save, iap, seasonId);
    final owedJelly = backlog.fold(0, (a, g) => a + g.jelly);
    // 오늘 줄이 보이게 — 처음 열 때 한 번만 자리를 잡는다.
    _scroll ??= ScrollController(
      initialScrollOffset: ((days - 1).clamp(0, max) * _rowHeight).toDouble(),
    );

    Future<void> checkIn() async {
      // 패스 없이 다 돈 바퀴에서 새 바퀴를 시작하면 지난 바퀴 패스 몫을 살 기회가 사라진다 — 먼저 묻는다.
      if (roundDone && !paid && pass != null && backlog.isNotEmpty) {
        final go = await showGameDialog<bool>(
          context,
          title: l.attendanceNewRoundTitle,
          iconWidget: attendanceIcon(size: 40),
          content: Text(
            l.attendanceNewRoundBody('$owedJelly'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13.5,
              height: 1.4,
            ),
          ),
          actions: [
            gameDialogButton(
              l.actionCancel,
              () => Navigator.of(context, rootNavigator: true).pop(false),
              primary: false,
            ),
            gameDialogButton(
              l.attendanceNewRoundGo,
              () => Navigator.of(context, rootNavigator: true).pop(true),
            ),
          ],
        );
        if (go != true || !context.mounted) return;
      }
      setState(() => _busy = true);
      final err = await ref
          .read(saveControllerProvider.notifier)
          .claimOffer('season');
      if (!context.mounted) return;
      setState(() => _busy = false);
      showCenterToast(
        context,
        err == null
            ? l.seasonChecked('${roundDone ? 1 : days + 1}')
            : err == 'nothing_to_claim'
            ? l.todayNothing
            : l.fairyRerollNetwork,
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              attendanceIcon(size: 34),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.attendanceTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 17,
                      ),
                    ),
                    Text(
                      l.attendanceProgress('$days', '$max'),
                      style: const TextStyle(
                        color: kHoney,
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SheetCloseButton(),
            ],
          ),
          // 사람마다 도는 바퀴(2026-11-24 사장님) — 마감이 없다는 걸 먼저 말해 준다.
          const SizedBox(height: 6),
          Text(
            roundDone ? l.attendanceRoundDone : l.attendanceRoundNote('$max'),
            style: TextStyle(
              color: roundDone ? kHoney : Colors.white70,
              fontSize: 11.5,
              height: 1.3,
              fontWeight: roundDone ? FontWeight.w800 : FontWeight.w400,
            ),
          ),
          const SizedBox(height: 10),
          // 줄 머리 — 무료 / 패스.
          Row(
            children: [
              const SizedBox(width: _dayWidth),
              Expanded(child: _head(l.attendanceFreeCol, false, true)),
              const SizedBox(width: 6),
              Expanded(child: _head(l.attendancePassCol, true, paid)),
            ],
          ),
          const SizedBox(height: 6),
          Flexible(
            child: ListView.builder(
              controller: _scroll,
              shrinkWrap: true,
              itemExtent: _rowHeight,
              itemCount: max,
              itemBuilder: (_, i) {
                final day = i + 1;
                final done = day <= days;
                final today = can && !roundDone && day == days + 1;
                String desc(List<LocalizedText?> t) =>
                    t.isEmpty ? '' : t[i % t.length]?.resolve(locale) ?? '';
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      // 두 자리 수("28번째")·큰 글자에서 꺾이지 않게 줄여 그린다.
                      SizedBox(
                        width: _dayWidth,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            l.attendanceDay('$day'),
                            maxLines: 1,
                            style: TextStyle(
                              color: today ? kHoney : Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: _cell(
                          seasonReward(iap.seasonFree, day),
                          desc(iap.seasonFreeDesc),
                          done: done,
                          today: today,
                          pass: false,
                          locked: false,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _cell(
                          seasonReward(iap.seasonPaid, day),
                          desc(iap.seasonPaidDesc),
                          // 패스를 안 샀으면 출석한 날 몫도 아직 안 받은 것(사면 바로 받는다).
                          done: done && paid,
                          today: today,
                          pass: true,
                          locked: !paid,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          if (!paid && pass != null && backlog.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                l.seasonBacklog(
                  '${backlog.length}',
                  '${backlog.fold(0, (a, g) => a + g.jelly)}',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: kHoney,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          if (!paid && pass != null)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
              decoration: BoxDecoration(
                color: const Color(0x337E57C2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0x887E57C2)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pass.name?.resolve(locale) ?? pass.id,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 13.5,
                          ),
                        ),
                        Text(
                          l.attendancePassStrip('$max'),
                          style: const TextStyle(
                            color: Color(0xDDFFFFFF),
                            fontSize: 11.5,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _busy
                        ? null
                        : () => buyIapProduct(
                            context,
                            ref,
                            pass,
                            pass.name?.resolve(locale) ?? pass.id,
                          ),
                    style: FilledButton.styleFrom(
                      backgroundColor: kHoney,
                      foregroundColor: kHoneyInk,
                      minimumSize: const Size(84, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    child: Text(
                      ref.watch(storePricesProvider).value?[pass.id] ??
                          '₩${formatThousands(pass.priceKrw)}',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ),
            ),
          FilledButton(
            onPressed: can && !_busy ? checkIn : null,
            style: FilledButton.styleFrom(
              backgroundColor: kHoney,
              foregroundColor: kHoneyInk,
              minimumSize: const Size.fromHeight(48),
            ),
            child: Text(
              can ? l.attendanceCheckIn : l.attendanceDone,
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }

  Widget _head(String text, bool pass, bool on) => Container(
    padding: const EdgeInsets.symmetric(vertical: 6),
    decoration: BoxDecoration(
      color: pass ? const Color(0xFF5E3FA0) : const Color(0xFF3F6B2E),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (!on) ...[
          const Icon(Icons.lock_rounded, color: Colors.white70, size: 13),
          const SizedBox(width: 4),
        ],
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 12.5,
            ),
          ),
        ),
      ],
    ),
  );

  /// 보상 한 칸 — 그림 + 수량, 아래에 이름. 받은 칸은 도장.
  Widget _cell(
    IapGrant g,
    String desc, {
    required bool done,
    required bool today,
    required bool pass,
    required bool locked,
  }) {
    final chips = grantChips(g);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: pass ? const Color(0x337E57C2) : const Color(0x22000000),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: today
              ? kHoney
              : pass
              ? const Color(0x667E57C2)
              : const Color(0x22FFFFFF),
          width: today ? 1.6 : 1,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Opacity(
            opacity: done ? 0.35 : (locked ? 0.7 : 1),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final (icon, n) in chips) ...[
                      icon,
                      const SizedBox(width: 2),
                      Text(
                        formatThousands(n),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xCCFFFFFF),
                    fontSize: 10,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),
          if (done)
            gameIcon(
              'attendance_stamp',
              size: 40,
              fallback: Icons.check_circle_rounded,
              color: const Color(0xFF8BC34A),
            ),
        ],
      ),
    );
  }
}

/// 보상에 든 물건마다 (그림, 수량) — 이미 있는 그림만 쓴다.
List<(Widget, int)> grantChips(IapGrant g) {
  const size = 26.0;
  Widget fairy(String name) => gameImage(
    'assets/images/fairies/$name.webp',
    width: size,
    height: size,
    fallback: const Icon(Icons.auto_awesome_rounded, color: kHoney, size: 20),
  );
  return [
    if (g.jelly > 0) (jellyIcon(size: size), g.jelly),
    if (g.fairyDust > 0) (fairy('fairy_dust'), g.fairyDust),
    for (final e in g.skillGradeShards.entries)
      (
        skillShardImage(
          Grade.fromKeyOrNull(e.key) ?? Grade.rare,
          size: size,
          wild: true,
        ),
        e.value,
      ),
    for (final e in g.fairyAccelerators.entries) (fairy(e.key), e.value),
    for (final e in g.fairyEggs.entries) (fairy('fairy_egg'), e.value),
  ];
}
