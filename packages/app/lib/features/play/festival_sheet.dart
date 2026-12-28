import 'package:core_models/core_models.dart' show MaterialKind;
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/game_data.dart';
import '../../domain/providers.dart';
import '../../domain/save_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/sheet_close.dart';
import '../../ui/art.dart';
import '../../ui/colors.dart';
import '../../ui/game_dialog.dart';
import '../../ui/toast.dart';
import '../shop/attendance_sheet.dart' show grantChips;

/// 지금 열린 축제(없으면 null — 홈 버튼을 숨긴다).
({int round, bool open, int daysLeft})? festivalNow(
  GameData data,
  DateTime now,
) {
  final cfg = data.missionConfig?.festival;
  if (cfg == null) return null;
  return festivalAt(
    cfg,
    data.battleConfig ?? const BattleConfig(),
    now.toUtc(),
  );
}

/// 새 날·새 회차 기록까지 반영한 세이브 — 자정이 지나고 아직 저장이 없을 때도 어제 기록을 보여 주지 않는다.
SaveGame _today(GameData data, SaveGame s, DateTime now) => noteFestivalDay(
  s,
  data.missionConfig?.festival ?? const FestivalConfig(),
  data.battleConfig ?? const BattleConfig(),
  now.toUtc(),
);

/// 받을 도토리가 있나(홈 버튼 빨간 점).
bool festivalReady(GameData data, SaveGame save, DateTime now) =>
    festivalClaimable(
      _today(data, save, now),
      data.missionConfig?.festival ?? const FestivalConfig(),
      data.battleConfig ?? const BattleConfig(),
      now.toUtc(),
    ).isNotEmpty;

/// 숲 축제 창(2026-12-27) — 규칙·기록은 core_save `festival.dart`, 받기·교환은 서버 `/offer/claim`.
Future<void> showFestivalSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xF2141F0E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      builder: (_) => const SafeArea(top: false, child: _FestivalBody()),
    );

Widget _acorn(double size, {Color color = kHoney}) =>
    gameIcon('acorn', size: size, fallback: Icons.eco_rounded, color: color);

class _FestivalBody extends ConsumerStatefulWidget {
  const _FestivalBody();

  @override
  ConsumerState<_FestivalBody> createState() => _FestivalBodyState();
}

class _FestivalBodyState extends ConsumerState<_FestivalBody> {
  bool _busy = false;

  static const _bold = TextStyle(
    color: Colors.white,
    fontWeight: FontWeight.w900,
    fontSize: 13,
  );

  Future<void> _send(AppLocalizations l, String kind, String done) async {
    setState(() => _busy = true);
    final err = await ref
        .read(saveControllerProvider.notifier)
        .claimOffer(kind);
    if (!mounted) return;
    setState(() => _busy = false);
    showCenterToast(
      context,
      err == null
          ? done
          : err == 'nothing_to_claim'
          ? l.todayNothing
          : l.fairyRerollNetwork,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final data = ref.watch(gameDataProvider).requireValue;
    final now = ref.read(clockProvider).now().toUtc();
    final save = _today(
      data,
      ref.watch(saveControllerProvider).requireValue,
      now,
    );
    final cfg = data.missionConfig?.festival ?? const FestivalConfig();
    final battle = data.battleConfig ?? const BattleConfig();
    final at = festivalNow(data, now);
    if (at == null) return const SizedBox.shrink();
    final ready = festivalClaimable(save, cfg, battle, now);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              gameIcon(
                'festival',
                size: 30,
                fallback: Icons.celebration_rounded,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.festivalTitle,
                  style: _bold.copyWith(fontSize: 17),
                ),
              ),
              _acorn(24),
              const SizedBox(width: 4),
              Text(
                '${festivalPoints(save)}',
                style: _bold.copyWith(fontSize: 17, color: kHoney),
              ),
              const SheetCloseButton(),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            at.open
                ? l.festivalLeft(at.daysLeft)
                : l.festivalShopOnly(at.daysLeft),
            style: _bold.copyWith(fontSize: 12, color: kHoney),
          ),
          const SizedBox(height: 2),
          Text(
            l.festivalSub,
            style: const TextStyle(color: Colors.white70, fontSize: 11.5),
          ),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (at.open) ...[
                    _head(l.festivalTasks),
                    for (final t in cfg.tasks)
                      _task(l, locale, save, t, battle, now),
                    const SizedBox(height: 6),
                    FilledButton(
                      onPressed: ready.isNotEmpty && !_busy
                          ? () => _send(l, 'festival', l.festivalGot)
                          : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: kHoney,
                        foregroundColor: kHoneyInk,
                        minimumSize: const Size.fromHeight(44),
                      ),
                      child: Text(
                        ready.isEmpty ? l.todayNothing : l.mailClaimAll,
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ],
                  _head(l.festivalShop),
                  for (final e in cfg.shop) _item(l, locale, save, e),
                  if (cfg.shop.any((e) => e.bossEggs > 0))
                    Text(
                      l.festivalEggNote,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _head(String t) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 6),
    child: Text(t, style: _bold.copyWith(fontSize: 14)),
  );

  Widget _box({required bool lit, required Widget child}) => Container(
    margin: const EdgeInsets.only(bottom: 6),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: lit ? const Color(0x33EBA52F) : const Color(0x22000000),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: lit ? kHoney : const Color(0x22FFFFFF)),
    ),
    child: child,
  );

  Widget _task(
    AppLocalizations l,
    String locale,
    SaveGame save,
    FestivalTask t,
    BattleConfig battle,
    DateTime now,
  ) {
    final taken = festivalTaskTaken(save, t);
    final n = festivalProgress(save, t, battle, now).clamp(0, t.goal);
    return Opacity(
      opacity: taken ? 0.55 : 1,
      child: _box(
        lit: !taken && n >= t.goal,
        child: Row(
          children: [
            Expanded(
              child: Text(
                t.name.resolve(locale),
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
            Text(
              taken ? l.newbieGot : '$n/${t.goal}',
              style: _bold.copyWith(color: Colors.white70, fontSize: 12.5),
            ),
            const SizedBox(width: 10),
            _acorn(18),
            const SizedBox(width: 2),
            Text('${t.points}', style: _bold),
          ],
        ),
      ),
    );
  }

  /// 교환은 되돌릴 수 없어 한 번 묻는다(2026-12-28).
  Future<void> _buy(
    AppLocalizations l,
    FestivalItem e,
    String name,
    Widget icon,
    int count,
  ) async {
    final ok = await showGameDialog<bool>(
      context,
      title: '$name ×$count',
      iconWidget: SizedBox(
        width: 40,
        height: 40,
        child: FittedBox(child: icon),
      ),
      content: Text(
        l.festivalBuyAsk(e.price),
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 13),
      ),
      actions: [
        gameDialogButton(
          l.actionCancel,
          () => Navigator.pop(context, false),
          primary: false,
        ),
        gameDialogButton(
          l.festivalBuy,
          () => Navigator.pop(context, true),
          primary: true,
        ),
      ],
    );
    if (ok != true || !mounted) return;
    await _send(l, 'festival:${e.id}', l.festivalBought(name));
  }

  Widget _item(
    AppLocalizations l,
    String locale,
    SaveGame save,
    FestivalItem e,
  ) {
    final left = e.limit - festivalBought(save, e.id);
    final enough = festivalPoints(save) >= e.price;
    final name = e.name.resolve(locale);
    final (icon, count) = _goods(e);
    return _box(
      lit: false,
      child: Row(
        children: [
          SizedBox(width: 32, height: 32, child: FittedBox(child: icon)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$name ×$count', style: _bold),
                Text(
                  left > 0 ? l.festivalStock(left) : l.festivalSoldOut,
                  style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                ),
              ],
            ),
          ),
          FilledButton(
            // 모자라도 누를 수 있게 — 왜 안 되는지 알려 준다.
            onPressed: left <= 0 || _busy
                ? null
                : enough
                ? () => _buy(l, e, name, icon, count)
                : () => showCenterToast(context, l.festivalNeed),
            style: FilledButton.styleFrom(
              backgroundColor: enough ? kHoney : const Color(0xFF4A4433),
              foregroundColor: enough ? kHoneyInk : Colors.white70,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              minimumSize: const Size(76, 44),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _acorn(18, color: enough ? kHoneyInk : kHoney),
                const SizedBox(width: 3),
                Text(
                  '${e.price}',
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 물건 그림과 개수(물건 하나에 한 가지만 담는다).
  (Widget, int) _goods(FestivalItem e) => e.bossEggs > 0
      ? (
          gameIcon('egg_place', size: 32, fallback: Icons.egg_rounded),
          e.bossEggs,
        )
      : e.potions > 0
      ? (
          gameIcon('potion', size: 32, fallback: Icons.science_rounded),
          e.potions,
        )
      : e.fossil > 0
      ? (
          materialImage(
            MaterialKind.fossil,
            size: 32,
            fallback: const Icon(Icons.circle, size: 20),
          ),
          e.fossil,
        )
      : grantChips(e.grant).first;
}
