import 'package:core_models/core_models.dart' show MaterialKind;
import 'package:core_run/core_run.dart' show IapProduct, IapType;
import 'package:core_save/core_save.dart'
    show iapFirstBonusAvailable, iapTierBonusJelly;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/providers.dart';
import '../domain/save_controller.dart';
import '../domain/store_iap_service.dart' show storePricesProvider;
import '../features/shop/craft_screen.dart' show buyIapProduct;
import '../l10n/app_localizations.dart';
import 'art.dart';
import 'colors.dart';
import 'format.dart';
import 'game_dialog.dart';

/// 젤리 부족 → **상점으로 안내**(2026-10-02 출시 점검 — 약 25곳이 토스트만 띄우고 끝나
/// 구매 의향이 가장 높은 순간을 흘려보냈다). [showCenterToast] 가 "젤리 부족" 문구를 받으면
/// 이 창으로 바꿔 띄우므로, 부족을 알리는 곳은 따로 손대지 않아도 모두 여기로 온다.
bool _open = false;

Future<void> showJellyShort(BuildContext context) async {
  if (_open) return; // 연달아 불려도 창은 하나
  final l = AppLocalizations.of(context);
  final nav = Navigator.of(context, rootNavigator: true);
  final container = ProviderScope.containerOf(context, listen: false);
  _open = true;
  // 보유 젤리 · 첫 구매 보너스가 남은 팩(2026-11-09) — 이 창은 토스트 문구로 열려 필요한 양을 모른다.
  final save = container.read(saveControllerProvider).value;
  final iap = container.read(gameDataProvider).value?.iapConfig;
  final held = save?.materials[MaterialKind.jelly] ?? 0;
  final bonus =
      save != null &&
      iap != null &&
      iap.products.any((p) => !p.hidden && iapFirstBonusAvailable(save, p));
  // 바로 살 수 있게 가장 싼 팩 + 한 단계 위(2026-11-18 사장님 — 상점에선 젤리 팩이 카드 5개 아래였다).
  final packs = [...?iap?.byType(IapType.jelly)]
    ..sort((a, b) => a.priceKrw.compareTo(b.priceKrw));
  try {
    final go = await showGameDialog<bool>(
      context,
      title: l.jellyShortTitle,
      iconWidget: jellyIcon(size: 34),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.jellyShortBody,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              height: 1.4,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (save != null) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  l.jellyShortHaveLabel,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
                const SizedBox(width: 6),
                jellyIcon(size: 20),
                const SizedBox(width: 3),
                Text(
                  formatThousands(held),
                  style: const TextStyle(
                    color: kHoney,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ],
          // 첫 구매 2배 — 눈에 띄는 띠(2026-11-24 사장님: 본문에 묻혀 안 보였다).
          if (bonus) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFE082), Color(0xFFFFB300)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                l.jellyShortFirstBonus,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: kHoneyInk,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
          const SizedBox(height: 4),
          for (final p in packs.take(2)) _PackButton(p),
        ],
      ),
      actions: [
        gameDialogButton(l.actionClose, () => nav.pop(false), primary: false),
        gameDialogButton(l.jellyShortGoShop, () => nav.pop(true)),
      ],
    );
    if (go != true) return;
    // 열려 있는 창·화면을 닫고 상점 탭으로.
    nav.popUntil((r) => r.isFirst);
    container.read(tabIndexProvider.notifier).set(kShopTabIndex);
  } finally {
    _open = false;
  }
}

/// 젤리 팩 한 줄 — 누르면 그 자리에서 결제하고, 지급까지 끝나면 창을 닫는다(하던 일로 돌아간다).
class _PackButton extends ConsumerStatefulWidget {
  const _PackButton(this.product);

  final IapProduct product;

  @override
  ConsumerState<_PackButton> createState() => _PackButtonState();
}

class _PackButtonState extends ConsumerState<_PackButton> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = widget.product;
    final locale = Localizations.localeOf(context).languageCode;
    final save = ref.watch(saveControllerProvider).value;
    final price =
        ref.watch(storePricesProvider).value?[p.id] ??
        '₩${formatThousands(p.priceKrw)}';
    final name = p.name?.resolve(locale) ?? p.id;
    final first = save != null && iapFirstBonusAvailable(save, p);
    // 난이도 진입 기념 보너스(48시간) — 상점 카드와 같은 판정.
    final iap = ref.watch(gameDataProvider).value?.iapConfig;
    final tier = save == null || iap == null
        ? 0
        : iapTierBonusJelly(
            save,
            p,
            iap,
            ref.read(clockProvider).now().toUtc(),
          );
    Future<void> buy() async {
      setState(() => _busy = true);
      final nav = Navigator.of(context, rootNavigator: true);
      final ok = await buyIapProduct(context, ref, p, name);
      if (!mounted) return;
      setState(() => _busy = false);
      if (ok) nav.pop(false);
    }

    // 꿀색 판 + 짙은 글씨(2026-11-24 사장님 — 창 테마 버튼 위의 기본 글씨는 안 읽혔고 설명이 한 줄에서 잘렸다).
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Opacity(
        opacity: _busy ? 0.5 : 1,
        child: Material(
          color: kHoney,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _busy ? null : buy,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 68),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    gameImageChain(
                      [
                        if (p.image != null)
                          'assets/images/shop/${p.image}.webp',
                      ],
                      size: 44,
                      fallback: jellyIcon(size: 34),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            p.desc?.resolve(locale) ?? name,
                            style: const TextStyle(
                              color: kHoneyInk,
                              fontSize: 14,
                              height: 1.25,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          if (first || tier > 0)
                            Container(
                              margin: const EdgeInsets.only(top: 4),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFB3261E),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              // 한 줄에 — 좁으면 줄여 그린다(두 줄로 꺾이면 "더" 만 떨어졌다).
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  first
                                      ? l.jellyShortBonus(
                                          '${p.firstBonusJelly}',
                                        )
                                      : l.jellyShortTier('$tier'),
                                  maxLines: 1,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: kHoneyInk,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        price,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
