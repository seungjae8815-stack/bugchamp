import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart' show guildPassUntil;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/guild_service.dart';
import '../../domain/pass_expiry.dart' show passDaysLeft;
import '../../domain/providers.dart';
import '../../domain/save_controller.dart';
import '../../domain/store_iap_service.dart' show storePricesProvider;
import '../../l10n/app_localizations.dart';
import '../../ui/colors.dart';
import '../../ui/format.dart';
import '../../ui/game_dialog.dart';
import '../../ui/labels.dart';
import '../../ui/toast.dart';
import '../shop/craft_screen.dart' show buyIapProduct;
import 'guild_art.dart';
import 'guild_growth.dart' show guildGrowthErrorText;

const _dim = Color(0x99FFFFFF);

/// 길드 선물함(2026-12-29) — 길드원이 산 상품의 상자 · 길드 패스 몫을 한 번에 받는다.
Future<void> showGuildGiftDialog(BuildContext context, WidgetRef ref) {
  final l = AppLocalizations.of(context);
  ref.read(guildGiftProvider.notifier).refresh();
  return showGameDialog<void>(
    context,
    title: l.guildGiftTitle,
    iconWidget: guildArt(
      'gift_large',
      size: 36,
      fallback: const Icon(Icons.card_giftcard_rounded, color: kHoney),
    ),
    content: const GuildGiftCard(),
    actions: [
      gameDialogButton(l.actionClose, popOnTap(context), primary: false),
    ],
  );
}

class GuildGiftCard extends ConsumerStatefulWidget {
  const GuildGiftCard({super.key});

  @override
  ConsumerState<GuildGiftCard> createState() => _GuildGiftCardState();
}

class _GuildGiftCardState extends ConsumerState<GuildGiftCard> {
  bool _busy = false;

  Future<void> _claim() async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    final r = await ref.read(guildGiftProvider.notifier).claim();
    if (!mounted) return;
    setState(() => _busy = false);
    showCenterToast(
      context,
      r.error != null
          ? (r.error == 'nothing_to_claim'
                ? l.guildGiftNothing
                : guildGrowthErrorText(l, r.error!))
          : [
              if (r.coins > 0) l.guildCoins(r.coins),
              if (r.fossil > 0) l.guildShopFossil(r.fossil),
              if (r.rareShards > 0)
                l.guildShopSkillShard(gradeLabel(l, Grade.rare), r.rareShards),
            ].join(' · '),
    );
  }

  Future<void> _showName(GuildGiftInfo g) async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    final err = await ref
        .read(guildGiftProvider.notifier)
        .showName(g.id, show: g.name == null);
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) showCenterToast(context, guildGrowthErrorText(l, err));
  }

  Future<void> _buy(IapProduct p) async {
    setState(() => _busy = true);
    final ok = await buyIapProduct(
      context,
      ref,
      p,
      p.name?.resolve(Localizations.localeOf(context).languageCode) ?? p.id,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) await ref.read(guildGiftProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final v = ref.watch(guildGiftProvider).value;
    final data = ref.watch(gameDataProvider).value;
    final cfg = data?.guildConfig ?? const GuildConfig();
    if (v == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (!v.available) {
      return Text(
        l.guildErrStoreUnavailable,
        textAlign: TextAlign.center,
        style: const TextStyle(color: _dim),
      );
    }
    final can = v.canClaim;
    final waiting = v.gifts.where((g) => !g.claimed).length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.guildGiftNote(cfg.gift.perDay, cfg.gift.keepDays),
          textAlign: TextAlign.center,
          style: const TextStyle(color: _dim, fontSize: 11.5, height: 1.4),
        ),
        const SizedBox(height: 8),
        _passRow(l, v, data?.iapConfig),
        const SizedBox(height: 8),
        if (v.gifts.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Text(
              l.guildGiftEmpty,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _dim, fontSize: 12.5),
            ),
          ),
        // 최근 30개만 — 받기는 목록과 상관없이 오래된 것부터 모두 받는다.
        for (final g in v.gifts.take(30)) _giftRow(l, g, cfg.gift),
        const SizedBox(height: 10),
        FilledButton(
          key: const ValueKey('guildGiftClaim'),
          onPressed: _busy || !can ? null : _claim,
          style: FilledButton.styleFrom(
            backgroundColor: kHoney,
            foregroundColor: kHoneyInk,
            padding: const EdgeInsets.symmetric(vertical: 11),
          ),
          child: Text(
            can
                ? l.guildGiftClaim
                : waiting > 0
                ? l.guildGiftLimit
                : l.guildGiftNothing,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
        ),
      ],
    );
  }

  Widget _box({required Widget child}) => Container(
    margin: const EdgeInsets.only(bottom: 4),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(
      color: const Color(0x18FFFFFF),
      borderRadius: BorderRadius.circular(10),
    ),
    child: child,
  );

  /// 길드 패스 — 켜진 장수와 오늘 받을 몫, 내 남은 날, 사기.
  Widget _passRow(AppLocalizations l, GuildGiftView v, IapConfig? iap) {
    final p = iap?.firstOfType(IapType.guildPass);
    final save = ref.watch(saveControllerProvider).value;
    final now = ref.read(clockProvider).now().toUtc();
    final until = save == null ? null : guildPassUntil(save);
    final on = until != null && until.isAfter(now);
    final locale = Localizations.localeOf(context).languageCode;
    final desc = p?.desc?.resolve(locale);
    return _box(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              guildArt(
                'pass',
                size: 34,
                fallback: const Icon(
                  Icons.card_membership_rounded,
                  color: kHoney,
                  size: 28,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.guildPassNow(v.passes),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                    if (v.passCoins > 0 || v.passFossil > 0)
                      Text(
                        l.guildPassReady(
                          [
                            if (v.passCoins > 0) l.guildCoins(v.passCoins),
                            if (v.passFossil > 0)
                              l.guildShopFossil(v.passFossil),
                          ].join(' · '),
                        ),
                        style: const TextStyle(color: kHoney, fontSize: 11.5),
                      ),
                    if (on)
                      Text(
                        l.guildPassLeft(passDaysLeft(until, now)),
                        style: const TextStyle(color: _dim, fontSize: 11.5),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (p != null && !on) ...[
            if (desc != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  desc,
                  style: const TextStyle(
                    color: _dim,
                    fontSize: 11.5,
                    height: 1.4,
                  ),
                ),
              ),
            const SizedBox(height: 6),
            OutlinedButton(
              key: const ValueKey('guildPassBuy'),
              onPressed: _busy ? null : () => _buy(p),
              style: OutlinedButton.styleFrom(
                foregroundColor: kHoney,
                side: const BorderSide(color: kHoney),
              ),
              child: Text(
                l.guildPassBuy(
                  ref.watch(storePricesProvider).value?[p.id] ??
                      '₩${formatThousands(p.priceKrw)}',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _giftRow(AppLocalizations l, GuildGiftInfo g, GuildGiftConfig cfg) {
    final s = cfg.byId(g.size);
    return _box(
      child: Opacity(
        opacity: g.claimed ? 0.55 : 1,
        child: Row(
          children: [
            guildArt(
              'gift_${g.size}',
              size: 30,
              fallback: const Icon(
                Icons.card_giftcard_rounded,
                color: kHoney,
                size: 24,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    g.name != null
                        ? l.guildGiftFrom(
                            (ref.read(gameDataProvider).value?.chatRules ??
                                    const ChatRules())
                                .maskNickname(
                                  g.name!,
                                  fallback: l.nicknameFallback,
                                ),
                          )
                        : g.mine
                        ? l.guildGiftMine
                        : l.guildGiftAnon,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                    ),
                  ),
                  if (s != null)
                    Text(
                      [
                        l.guildCoins(s.coins),
                        l.guildShopFossil(s.fossil),
                        if (s.rareShards > 0)
                          l.guildShopSkillShard(
                            gradeLabel(l, Grade.rare),
                            s.rareShards,
                          ),
                      ].join(' · '),
                      style: const TextStyle(color: _dim, fontSize: 11),
                    ),
                  if (g.mine)
                    TextButton(
                      key: ValueKey('guildGiftName:${g.id}'),
                      onPressed: _busy ? null : () => _showName(g),
                      style: TextButton.styleFrom(
                        foregroundColor: kHoney,
                        visualDensity: VisualDensity.compact,
                      ),
                      child: Text(
                        g.name == null
                            ? l.guildGiftShowName
                            : l.guildGiftHideName,
                        style: const TextStyle(fontSize: 11.5),
                      ),
                    ),
                ],
              ),
            ),
            if (g.claimed)
              const Icon(Icons.check_rounded, size: 18, color: kHoney),
          ],
        ),
      ),
    );
  }
}
