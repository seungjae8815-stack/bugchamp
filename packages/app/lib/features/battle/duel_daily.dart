import 'package:core_models/core_models.dart' show ChatRules, MaterialKind;
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/game_server.dart';
import '../../domain/providers.dart';
import '../../domain/save_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/sheet_close.dart';
import '../../ui/art.dart';
import '../../ui/colors.dart';
import '../../ui/toast.dart';
import '../shop/attendance_sheet.dart' show grantChips;

/// 매일 결투 상자 줄(2026-12-27 사장님 확정) — 규칙은 core_save `duel_chest.dart`, 받기는 서버 `/offer/claim`.
class DuelChestBar extends ConsumerStatefulWidget {
  const DuelChestBar({super.key});

  @override
  ConsumerState<DuelChestBar> createState() => _DuelChestBarState();
}

class _DuelChestBarState extends ConsumerState<DuelChestBar> {
  bool _busy = false;

  Future<void> _claim(AppLocalizations l) async {
    setState(() => _busy = true);
    final err = await ref
        .read(saveControllerProvider.notifier)
        .claimOffer('duelChest');
    if (!mounted) return;
    setState(() => _busy = false);
    showCenterToast(
      context,
      err == null
          ? l.duelChestGot
          : err == 'nothing_to_claim'
          ? l.todayNothing
          : l.fairyRerollNetwork,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final data = ref.watch(gameDataProvider).requireValue;
    final save = ref.watch(saveControllerProvider).requireValue;
    final cfg = data.battleConfig ?? const BattleConfig();
    final chest = cfg.duelChest;
    if (chest.fights <= 0) return const SizedBox.shrink();
    final now = ref.read(clockProvider).now().toUtc();
    final claimed = duelChestClaimed(save, cfg, now);
    final ready = duelChestReady(save, cfg, now);
    final n = duelsToday(save, cfg, now).clamp(0, chest.fights);
    const bold = TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.w900,
      fontSize: 12.5,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 2),
      child: Material(
        color: ready ? const Color(0xF25A4212) : const Color(0xE62A2417),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: ready ? kHoney : const Color(0x33FFFFFF)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _busy
              ? null
              : ready
              ? () => _claim(l)
              : () => showCenterToast(
                  context,
                  claimed ? l.duelChestDone : l.duelChestHint(chest.fights),
                ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              children: [
                gameIcon(
                  'shop_free',
                  size: 26,
                  fallback: Icons.card_giftcard_rounded,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l.duelChestTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: bold,
                  ),
                ),
                materialImage(
                  MaterialKind.fossil,
                  size: 20,
                  fallback: const Icon(Icons.circle, size: 12),
                ),
                const SizedBox(width: 2),
                Text('${chest.fossil}', style: bold),
                for (final (icon, c) in grantChips(chest.grant)) ...[
                  const SizedBox(width: 6),
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: FittedBox(child: icon),
                  ),
                  const SizedBox(width: 2),
                  Text('$c', style: bold),
                ],
                const SizedBox(width: 10),
                Text(
                  claimed
                      ? l.newbieGot
                      : ready
                      ? l.duelChestClaim
                      : '$n/${chest.fights}',
                  style: bold.copyWith(
                    color: claimed ? Colors.white54 : kHoney,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 방어 기록(2026-12-27) — 누가 내 방어팀에 도전했고 어떻게 됐나(서버 `/duel/defense`, 최근 20경기).
Future<void> showDefenseLog(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: const Color(0xF2141F0E),
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
  ),
  constraints: BoxConstraints(
    maxHeight: MediaQuery.sizeOf(context).height * 0.7,
  ),
  builder: (_) => const SafeArea(top: false, child: _DefenseLog()),
);

class _DefenseLog extends ConsumerStatefulWidget {
  const _DefenseLog();

  @override
  ConsumerState<_DefenseLog> createState() => _DefenseLogState();
}

class _DefenseLogState extends ConsumerState<_DefenseLog> {
  late final _log = ref.read(gameServerProvider).duelDefenseLog();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final rules =
        ref.read(gameDataProvider).value?.chatRules ?? const ChatRules();
    final now = ref.read(clockProvider).now().toUtc();
    String ago(DateTime at) {
      final m = now.difference(at).inMinutes.clamp(0, 1 << 30);
      return m < 60
          ? l.agoMinutes(m < 1 ? 1 : m)
          : m < 60 * 24
          ? l.agoHours(m ~/ 60)
          : l.agoDays(m ~/ (60 * 24));
    }

    Widget message(String t) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Center(
        child: Text(
          t,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70, height: 1.4),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.defenseLogTitle,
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
            l.defenseLogSub,
            style: const TextStyle(color: Colors.white70, fontSize: 11.5),
          ),
          const SizedBox(height: 10),
          Flexible(
            child: FutureBuilder<ServerResult>(
              future: _log,
              builder: (context, snap) {
                final r = snap.data;
                if (r == null && !snap.hasError) {
                  return const Padding(
                    padding: EdgeInsets.all(28),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (r == null || !r.isOk) return message(l.fairyRerollNetwork);
                final log = [
                  for (final e in (r.data?['log'] as List? ?? const []))
                    if (e is Map) e,
                ];
                if (log.isEmpty) return message(l.defenseLogEmpty);
                return ListView.separated(
                  shrinkWrap: true,
                  itemCount: log.length,
                  separatorBuilder: (_, _) =>
                      const Divider(height: 1, color: Color(0x22FFFFFF)),
                  itemBuilder: (context, i) {
                    final e = log[i];
                    final w = (e['w'] as num?)?.toInt() ?? 0;
                    final lost = (e['l'] as num?)?.toInt() ?? 0;
                    final held = w >= lost;
                    final at = DateTime.tryParse('${e['at']}')?.toUtc();
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 74,
                            child: Text(
                              held ? l.defenseHeld : l.defenseLost,
                              style: TextStyle(
                                color: held
                                    ? const Color(0xFF9CCC65)
                                    : const Color(0xFFEF9A9A),
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              rules.maskNickname(
                                '${e['name'] ?? ''}',
                                fallback: l.nicknameFallback,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            '$w : $lost',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          SizedBox(
                            width: 76,
                            child: Text(
                              at == null ? '' : ago(at),
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                color: Colors.white54,
                                fontSize: 11.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
