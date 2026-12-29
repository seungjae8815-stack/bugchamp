import 'dart:math' as math;
import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/guild_service.dart' show guildProvider, kGuildOpen;
import '../../domain/iap_service.dart';
import '../../domain/providers.dart';
import '../../domain/store_iap_service.dart';
import '../../domain/save_controller.dart';
import 'package:core_save/core_save.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/art.dart';
import '../../ui/bug_grade.dart';
import '../../ui/fairy_art.dart';
import '../../ui/format.dart';
import '../../ui/labels.dart';
import '../../ui/skins.dart';
import '../../domain/audio_service.dart';
import '../../ui/game_dialog.dart';
import '../../ui/guest_warning.dart';
import '../../ui/jelly_confirm.dart';
import '../../ui/jelly_short.dart';
import '../../ui/toast.dart';
import '../../ui/colors.dart';
import '../../ui/red_dot.dart';
import '../../ui/tour.dart';
import 'attendance_sheet.dart';

/// 상점 탭 — 인앱결제 카탈로그(iap.json).
///
/// (2026-08) 제작 탭은 제거했다 — 물약 제작은 사용률이 낮고 광고 버프와 역할이
/// 겹쳤다. `craft.json`·`SaveController.craft` 는 남아 있어 되살리기 쉽다.
class CraftScreen extends ConsumerWidget {
  const CraftScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final save = ref.watch(saveControllerProvider).requireValue;

    return Scaffold(
      appBar: AppBar(title: Text(l.tabStore)),
      // 상점 배경 — 숲속 좌판. 목록이 그 위에 얹힌다.
      // 없으면 기본 배경이라 화면이 깨지지 않는다(§6).
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/ui/shop_bg.webp',
              fit: BoxFit.cover,
              filterQuality: FilterQuality.medium,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
          // 글자가 읽히도록 어둡게 깐다.
          const Positioned.fill(child: ColoredBox(color: Color(0xCC0E1408))),
          _StoreSection(save: save),
        ],
      ),
    );
  }
}

/// 인앱결제 상품 목록. 구매는 [iapServiceProvider] 를 통해 처리한다.
class _StoreSection extends ConsumerWidget {
  const _StoreSection({required this.save});

  final SaveGame save;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final data = ref.watch(gameDataProvider).requireValue;
    final cfg = data.iapConfig;
    if (cfg == null || cfg.products.isEmpty) {
      return Center(child: Text(l.comingSoon));
    }
    final now = ref.read(clockProvider).now().toUtc();
    final locale = Localizations.localeOf(context).languageCode;
    // 아직 안 산 스타터는 **맨 위**(2026-10-02 출시 점검 — 뽑기·교환소 다음 3번째라 잘 안 보였다).
    final starter = save.starterBought
        ? null
        : cfg.sorted.where((p) => p.type == IapType.starter).firstOrNull;
    // 올인원 패스는 스타터 **바로 밑**(2026-10-25 사장님) — 뽑기·교환소보다 위.
    final allPass = cfg.sorted
        .where((p) => p.type == IapType.allPass)
        .firstOrNull;
    final top = [?starter, ?allPass];
    // 이미 산 1회 패키지는 숨긴다(성장 기금은 받기 버튼이 카드에 있어 남긴다).
    final battle = data.battleConfig ?? const BattleConfig();
    bool owned(IapProduct p) =>
        (p.type == IapType.starter || p.type == IapType.oncePack) &&
        iapPurchaseBlock(save, p, battle: battle, now: now) == IapBlock.owned;
    final rest = [
      for (final p in cfg.sorted)
        // 길드가 닫힌 빌드에서는 길드 패스를 팔지 않는다.
        if (!top.contains(p) &&
            !owned(p) &&
            (kGuildOpen || p.type != IapType.guildPass))
          p,
    ];
    // 묶음(2026-11-26 사장님 — 제목 없는 한 줄 23개라 무엇이 무엇인지 안 보였다).
    List<IapProduct> of(Set<IapType> t) => [
      for (final p in rest)
        if (t.contains(p.type)) p,
    ];
    final jelly = of({IapType.jelly, IapType.piggy, IapType.fund});
    final passes = of({
      IapType.pass,
      IapType.buffPass,
      IapType.growthPass,
      IapType.researchPass,
      IapType.seasonPass,
      IapType.guildPass,
      IapType.allPass,
    });
    final looks = of({IapType.skin});
    final packs = [
      for (final p in rest)
        if (!jelly.contains(p) && !passes.contains(p) && !looks.contains(p)) p,
    ];
    // 스토어가 붙어 있으면 현지 통화 가격으로 덮어쓴다(없으면 원화 참고값).
    final prices = ref.watch(storePricesProvider).value ?? const {};
    final devMode = !ref.watch(iapServiceProvider).isStore;
    Widget card(IapProduct p) => StoreProductCard(
      product: p,
      save: save,
      now: now,
      locale: locale,
      storePrice: prices[p.id],
    );
    final rows = <Widget>[
      if (devMode) _devBanner(l),
      _sectionTitle(l.shopSecToday),
      const _OffersCard(),
      if (top.isNotEmpty) ...[
        _sectionTitle(l.shopSecPick),
        for (final (i, p) in top.indexed)
          tourMark(i == 0 ? 'shop.top' : null, card(p)),
      ],
      // 젤리 소비처(뽑기·교환소)를 상품보다 **위**에 둔다 — 젤리를 이미
      // 가진 사람이 쓸 곳을 먼저 봐야, 젤리가 남아서 안 사는 상태가 끊긴다.
      _sectionTitle(l.shopSecSpend),
      tourMark('shop.gacha', const _GachaCard()),
      // 개체 등급이 켜지면 성장물약(등급 올리기 재료)을 뽑기 바로 아래에.
      if (individualGradeOn(data)) const _PotionCard(),
      tourMark('shop.exchange', const _ExchangeCard()),
      for (final (title, list) in [
        (l.shopSecJelly, jelly),
        (l.shopSecPass, passes),
        (l.shopSecPack, packs),
        (l.shopSecLook, looks),
      ])
        if (list.isNotEmpty) ...[_sectionTitle(title), ...list.map(card)],
      _restoreRow(context, ref, l),
    ];

    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: rows.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, i) => rows[i],
    );
  }

  /// 묶음 제목 한 줄.
  Widget _sectionTitle(String text) => Padding(
    padding: const EdgeInsets.only(top: 8, left: 4),
    child: Text(
      text,
      style: const TextStyle(
        color: Color(0xFFFFD977),
        fontSize: 16,
        fontWeight: FontWeight.w900,
      ),
    ),
  );

  /// 개발용 로컬 결제일 때만 보이는 경고 — 실제 결제가 아님을 숨기지 않는다.
  Widget _devBanner(AppLocalizations l) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0x22EBA52F),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: const Color(0x55EBA52F)),
    ),
    child: Row(
      children: [
        const Icon(Icons.science_rounded, color: kHoney, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            l.storeDevMode,
            style: const TextStyle(
              color: Color(0xFFEBD24A),
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );

  /// 비소모성 구매 복원(스토어 심사 필수 항목).
  Widget _restoreRow(BuildContext ctx, WidgetRef ref, AppLocalizations l) =>
      Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Center(
          child: TextButton.icon(
            onPressed: () async {
              await ref.read(iapServiceProvider).restore();
              if (!ctx.mounted) return;
              showCenterToast(ctx, l.storeRestoreDone);
            },
            icon: const Icon(Icons.restore_rounded, size: 18),
            label: Text(l.storeRestore),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0x99FFFFFF),
            ),
          ),
        ),
      );
}

/// 상품 1개 카드 — 이름·설명·지급 내용·가격·구매 버튼.
/// 상점 밖(버프 창 맨 위의 무한 버프 패스, 2026-10-15)에서도 같은 카드를 쓴다 — 구매 막기·가격·결과 안내가 한 곳.
class StoreProductCard extends ConsumerWidget {
  const StoreProductCard({
    super.key,
    required this.product,
    required this.save,
    required this.now,
    required this.locale,
    this.storePrice,
  });

  final IapProduct product;
  final SaveGame save;
  final DateTime now;
  final String locale;

  /// 스토어가 알려준 현지 가격 표시(예: "₩5,500", "$4.99"). null 이면 원화 참고값.
  final String? storePrice;

  /// 이미 보유해서 다시 살 수 없는 상품인지.
  bool get _owned => switch (product.type) {
    IapType.removeAds => save.adsRemoved,
    // 기간제라 '보유'로 잠그지 않는다 — 재구매로 기간을 잇는다.
    IapType.buffPass || IapType.growthPass => false,
    IapType.skin => save.ownedSkins.contains(product.skinId),
    _ => false, // 젤리·패스는 반복 구매 가능 · 1회/주간 상품은 [_block]
  };

  /// 계정당 1회·주 1회 차단(core_save `iapPurchaseBlock` — 서버 지급과 같은 기록을 본다).
  ///
  /// ⚠️ 주간 묶음은 **여기서만** 막는다. 결제가 끝난 영수증을 서버가 거절하면 구글이 3일 뒤
  /// 환불하고 완료 통보가 꼬인다(2026-09-11 사고) — 그래서 서버는 같은 주 두 번째 영수증도 지급한다.
  IapBlock _block(WidgetRef ref) => iapPurchaseBlock(
    save,
    product,
    battle:
        ref.read(gameDataProvider).value?.battleConfig ?? const BattleConfig(),
    now: now,
    iap: ref.read(gameDataProvider).value?.iapConfig,
  );

  (IconData, Color) get _style => switch (product.type) {
    IapType.fund => (Icons.trending_up_rounded, kHoney),
    IapType.piggy => (Icons.savings_rounded, const Color(0xFFF48FB1)),
    IapType.seasonPass => (Icons.event_available_rounded, kHoney),
    IapType.removeAds => (Icons.block_rounded, const Color(0xFF5FD3C8)),
    IapType.buffPass => (Icons.auto_awesome_rounded, kHoney),
    IapType.starter => (Icons.card_giftcard_rounded, kHoney),
    IapType.pass => (Icons.workspace_premium_rounded, const Color(0xFFB98BFF)),
    IapType.jelly => (Icons.bubble_chart_rounded, const Color(0xFF7FD3F5)),
    IapType.skin => (Icons.palette_rounded, const Color(0xFFF48FB1)),
    IapType.oncePack => (Icons.redeem_rounded, kHoney),
    IapType.growthPass => (Icons.spa_rounded, const Color(0xFF8FE3A0)),
    IapType.weekly => (Icons.date_range_rounded, const Color(0xFF7FD3F5)),
    IapType.researchPass => (Icons.science_rounded, const Color(0xFF8FC3FF)),
    IapType.allPass => (Icons.all_inclusive_rounded, kHoney),
    IapType.guildPass => (Icons.card_membership_rounded, kHoney),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final (icon, color) = _style;
    final name = product.name?.resolve(locale) ?? product.id;
    final desc = product.desc?.resolve(locale);
    final block = _block(ref);
    // 채집함 가득 참(알을 주는 상품)은 산 것처럼 칠하지 않는다 — 누르면 안내만 한다.
    final owned =
        _owned || block == IapBlock.owned || block == IapBlock.thisWeek;
    final ownedLabel = switch (block) {
      IapBlock.owned => l.storePurchased,
      IapBlock.thisWeek => l.storeWeeklyDone,
      IapBlock.none || IapBlock.storageFull || IapBlock.notYet => l.storeOwned,
    };
    // 패스는 남은 기간을 보여준다.
    //
    // ⚠️ 곤충학자 패스와 **무한 버프 패스는 칸이 다르다**(`passExpiresAt` /
    // `buffPassExpiresAt`). 예전엔 곤충학자 패스만 봐서, 무한 버프 패스는
    // 사고 나서도 남은 기간이 안 보였다(2026-09-01 실기 지적).
    final passEndsAt = switch (product.type) {
      IapType.pass => save.passActive(now) ? save.passExpiresAt : null,
      IapType.buffPass =>
        save.buffPassActive(now) ? save.buffPassExpiresAt : null,
      IapType.growthPass =>
        save.growthPassActive(now) ? save.growthPassExpiresAt : null,
      IapType.researchPass =>
        save.researchPassActive(now) ? save.researchPassExpiresAt : null,
      IapType.guildPass => switch (guildPassUntil(save)) {
        final t? when t.isAfter(now) => t,
        _ => null,
      },
      // 올인원은 네 패스를 함께 늘린다 — 넷 다 켜져 있을 때 가장 먼저 끝나는 날(하나라도 꺼졌으면 안 보인다).
      IapType.allPass =>
        save.passActive(now) &&
                save.buffPassActive(now) &&
                save.growthPassActive(now) &&
                save.researchPassActive(now)
            ? [
                save.passExpiresAt!,
                save.buffPassExpiresAt!,
                save.growthPassExpiresAt!,
                save.researchPassExpiresAt!,
              ].reduce((a, b) => a.isBefore(b) ? a : b)
            : null,
      _ => null,
    };
    // 남은 날은 **올림**(마지막 날이 "0일 남음"으로 보였다 — 2026-10-08 상점 점검).
    final passLeft = passEndsAt == null
        ? null
        : (passEndsAt.difference(now).inMinutes / (24 * 60)).ceil();

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: const Color(0x22000000),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            // 상품 그림(assets/images/shop/). 없으면 타입 아이콘.
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: gameImageChain(
                [
                  if (product.image != null)
                    'assets/images/shop/${product.image}.webp',
                  'assets/images/shop/${product.id}.webp',
                ],
                size: 44,
                fit: BoxFit.cover,
                fallback: Icon(icon, color: color, size: 24),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      // 두 줄까지 — "요정·스킬 성장 패스 (30일)" 이 한국어에서도 잘렸다(2026-10-09 점검).
                      child: Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    // 묶음 할인 배지(2026-10-25 — 올인원 패스: 4종을 따로 살 때보다 40% 싸다).
                    if (product.discountPct > 0) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x33E0533F),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '-${product.discountPct}%',
                          style: const TextStyle(
                            color: Color(0xFFFF8A75),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                    if (product.bonusPct > 0) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x333FA84E),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '+${product.bonusPct}%',
                          style: const TextStyle(
                            color: Color(0xFF7CE38B),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (desc != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    desc,
                    style: const TextStyle(
                      color: Color(0x99FFFFFF),
                      fontSize: 11,
                      height: 1.3,
                    ),
                  ),
                ],
                // 첫 구매 보너스(2026-11-09) — 지급과 같은 판정(core_save `iapFirstBonusAvailable`).
                if (iapFirstBonusAvailable(save, product)) ...[
                  const SizedBox(height: 3),
                  Text(
                    AppLocalizations.of(
                      context,
                    ).storeFirstBonus(product.firstBonusJelly),
                    style: const TextStyle(
                      color: kHoney,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ] else if (ref.watch(gameDataProvider).value?.iapConfig
                    case final iap?
                    when iapTierBonusJelly(save, product, iap, now) > 0) ...[
                  // 난이도 진입 기념(2026-11-18) — 지급과 같은 판정(core_save `iapTierBonusJelly`).
                  const SizedBox(height: 3),
                  Text(
                    AppLocalizations.of(context).tierBonusLine(
                      '${iapTierBonusJelly(save, product, iap, now)}',
                    ),
                    style: const TextStyle(
                      color: kHoney,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
                if (product.grant.jelly > 0 || product.grant.gold > 0) ...[
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      if (product.grant.jelly > 0) ...[
                        jellyIcon(size: 14),
                        const SizedBox(width: 3),
                        Text('${product.grant.jelly}', style: _grantStyle),
                        const SizedBox(width: 8),
                      ],
                      if (product.grant.gold > 0) ...[
                        goldIcon(size: 14),
                        const SizedBox(width: 3),
                        Text(
                          formatCompact(product.grant.gold),
                          style: _grantStyle,
                        ),
                      ],
                    ],
                  ),
                ],
                _OfferInfo(product: product, save: save, now: now),
                if (block == IapBlock.thisWeek) ...[
                  const SizedBox(height: 3),
                  Text(
                    l.storeWeeklyNext,
                    style: const TextStyle(
                      color: Color(0xFF7FD3F5),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
                if (passLeft != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    l.storePassLeft(passLeft),
                    style: const TextStyle(
                      color: Color(0xFFB98BFF),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 92,
            height: 38,
            child: FilledButton(
              onPressed: owned ? null : () => _buy(context, ref, l, name),
              style: FilledButton.styleFrom(
                // 아직 살 수 없으면(저금통이 덜 참 등) 흐리게 — 누르면 이유를 알려 준다.
                backgroundColor: block == IapBlock.notYet
                    ? kHoney.withValues(alpha: 0.35)
                    : kHoney,
                foregroundColor: kHoneyInk,
                disabledBackgroundColor: const Color(0x33FFFFFF),
                padding: EdgeInsets.zero,
              ),
              // 한 줄로 줄여 넣는다 — "이번 주 완료"·"Done this week" 가 큰 글씨에서 버튼 밖으로 넘쳤다(2026-10-09 점검).
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    owned
                        ? ownedLabel
                        : (storePrice ??
                              '₩${formatThousands(product.priceKrw)}'),
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _buy(
    BuildContext ctx,
    WidgetRef ref,
    AppLocalizations l,
    String name,
  ) => buyIapProduct(ctx, ref, product, name);
}

/// 상점 맨 위 — 오늘의 무료 선물 + 지금 걸려 있는 혜택(첫 결제 선물 · 난이도 진입 기념). 2026-11-18 사장님.
///
/// 무료를 맨 위에 두는 이유: 무과금 유저가 상점을 매일 열 이유가 없어 상품을 못 봤다(탭 빨간 점과 한 세트).
class _OffersCard extends ConsumerWidget {
  const _OffersCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final save = ref.watch(saveControllerProvider).requireValue;
    final iap = ref.watch(gameDataProvider).requireValue.iapConfig;
    if (iap == null) return const SizedBox.shrink();
    final locale = Localizations.localeOf(context).languageCode;
    final clock = ref.read(clockProvider);
    final nowUtc = clock.now().toUtc();
    final freeOn = !iap.shopDailyFree.isEmpty;
    final freeTaken =
        save.dailyClaims[kShopFreeDailyKey] == dailyDateKey(clock.now());
    final freeDesc = iap.shopDailyFreeDesc?.resolve(locale) ?? '';
    final gift = iapFirstGiftAvailable(save, iap);
    final tierEnd = iapTierBonusEndsAt(save, iap);
    // 첫 구매 2배가 남은 팩에는 안 붙는다 — 받을 팩이 하나도 없으면 줄을 띄우지 않는다.
    final tierOn =
        tierEnd != null &&
        nowUtc.isBefore(tierEnd) &&
        iap.products.any((p) => iapTierBonusJelly(save, p, iap, nowUtc) > 0);
    // 출석 패스(2026-11-18) — 하루 한 번 서버에 출석. 무료 줄은 누구나, 유료 줄은 산 사람만.
    final battle =
        ref.watch(gameDataProvider).requireValue.battleConfig ??
        const BattleConfig();
    final seasonId = seasonPassId(save, iap, nowUtc);
    if (!freeOn && !gift && !tierOn && seasonId == null) {
      return const SizedBox.shrink();
    }

    // 줄 그림 = `assets/images/ui/icon/<art>.webp`(2026-11-24 사장님 — 다른 상품처럼 그림으로).
    Widget line(
      String art,
      IconData icon,
      String title,
      String sub, {
      Widget? trailing,
    }) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          gameIcon(art, size: 40, fallback: icon),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 13.5,
                  ),
                ),
                if (sub.isNotEmpty)
                  Text(
                    sub,
                    style: const TextStyle(
                      color: Color(0xCCFFFFFF),
                      fontSize: 11.5,
                      height: 1.3,
                    ),
                  ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing],
        ],
      ),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
      decoration: BoxDecoration(
        color: const Color(0x33EBA52F),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kHoney),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (freeOn)
            line(
              'shop_free',
              Icons.card_giftcard_rounded,
              l.shopFreeTitle,
              freeTaken ? l.shopFreeTomorrow : freeDesc,
              trailing: FilledButton(
                onPressed: freeTaken
                    ? null
                    : () async {
                        final ok = await ref
                            .read(saveControllerProvider.notifier)
                            .claimShopFree();
                        if (ok && context.mounted) {
                          showCenterToast(context, l.shopFreeGot(freeDesc));
                        }
                      },
                style: FilledButton.styleFrom(
                  backgroundColor: kHoney,
                  foregroundColor: kHoneyInk,
                ),
                child: Text(freeTaken ? l.todayDone : l.giftClaim),
              ),
            ),
          if (gift)
            line(
              'first_gift',
              Icons.redeem_rounded,
              l.firstGiftTitle,
              l.firstGiftBody(iap.firstGiftDesc?.resolve(locale) ?? ''),
            ),
          if (tierOn)
            line(
              'tier_bonus',
              Icons.timer_rounded,
              l.tierBonusTitle('${iap.tierBonusJellyPct}'),
              '${l.tierBonusLeft(formatShortDuration(tierEnd.difference(nowUtc), locale))}\n${l.tierBonusOnlyUsed}',
            ),
          if (seasonId != null)
            () {
              final days = seasonDays(save, seasonId);
              final can = seasonCanCheckIn(save, iap, battle, nowUtc);
              return line(
                'attendance',
                Icons.event_available_rounded,
                l.seasonTitle('$days', '${seasonLength(iap)}'),
                can ? l.attendanceShopCan : l.attendanceShopDone,
                trailing: RedDotBadge(
                  show: can,
                  child: FilledButton(
                    onPressed: () => showAttendanceSheet(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: kHoney,
                      foregroundColor: kHoneyInk,
                    ),
                    child: Text(l.attendanceTitle),
                  ),
                ),
              );
            }(),
        ],
      ),
    );
  }
}

/// 성장 기금 · 젤리 저금통 · 출석 패스 유료 줄 카드의 "지금 얼마" 줄(2026-11-18, core_save `offers.dart` 과 같은 판정).
/// 다른 상품에는 아무것도 그리지 않는다.
class _OfferInfo extends ConsumerWidget {
  const _OfferInfo({
    required this.product,
    required this.save,
    required this.now,
  });

  final IapProduct product;
  final SaveGame save;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final data = ref.watch(gameDataProvider).requireValue;
    final iap = data.iapConfig;
    if (iap == null) return const SizedBox.shrink();
    Widget text(String s) => Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Text(
        s,
        style: const TextStyle(
          color: kHoney,
          fontSize: 11.5,
          height: 1.3,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
    switch (product.type) {
      case IapType.fund:
        final bosses = ref
            .read(saveControllerProvider.notifier)
            .collectedBossCount;
        final c = fundClaimable(save, iap, bosses);
        final owned = fundOwned(save, iap);
        final claimed = int.tryParse(save.offers[kOfferFundClaimed] ?? '') ?? 0;
        // 보상 표(2026-11-24 사장님 — 설명만으로는 언제 얼마를 받는지 알 수 없었다).
        final table = InkWell(
          onTap: () => _showFundTable(context, iap, bosses, claimed, owned),
          // 누르는 범위를 넓힌다(글자만이면 높이 19 — 기금 구매 판단의 유일한 상세인데 누르기 어려웠다).
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              l.fundDetail,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                decoration: TextDecoration.underline,
                decorationColor: Colors.white,
              ),
            ),
          ),
        );
        Widget withTable(Widget w) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [w, table],
        );
        if (!owned) {
          return withTable(
            c.jelly > 0
                ? text(l.fundBuyNow('${c.jelly}'))
                : const SizedBox.shrink(),
          );
        }
        if (c.count <= 0) {
          final ms = iap.fundMilestones;
          return withTable(
            text(
              claimed >= ms.length
                  ? l.fundAllDone
                  : l.fundNext(
                      '$bosses',
                      '${ms[claimed].bosses}',
                      '${ms[claimed].jelly}',
                    ),
            ),
          );
        }
        return withTable(
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: kHoney,
                foregroundColor: kHoneyInk,
              ),
              onPressed: () async {
                final err = await ref
                    .read(saveControllerProvider.notifier)
                    .claimOffer('fund');
                if (!context.mounted) return;
                showCenterToast(
                  context,
                  err == null
                      ? l.fundClaimed('${c.jelly}')
                      : err == 'nothing_to_claim'
                      ? l.todayNothing
                      : l.fairyRerollNetwork,
                );
              },
              child: Text(l.fundClaim('${c.jelly}')),
            ),
          ),
        );
      case IapType.piggy:
        final n = piggyJelly(save, iap, now);
        return text(
          n >= iap.piggyCap
              ? l.piggyFull('$n')
              : n < iap.piggyMin
              ? l.piggyLow('$n', '${iap.piggyCap}', '${iap.piggyMin}')
              : l.piggyNow('$n', '${iap.piggyCap}'),
        );
      case IapType.seasonPass:
        final id = seasonPassId(save, iap, now);
        if (id == null) return text(l.seasonNotOpen);
        final backlog = seasonPaidBacklog(save, iap, id);
        if (backlog.isEmpty) return const SizedBox.shrink();
        final jelly = backlog.fold(0, (a, g) => a + g.jelly);
        return text(l.seasonBacklog('${backlog.length}', '$jelly'));
      default:
        return const SizedBox.shrink();
    }
  }
}

/// 성장 기금 보상 표 — 마일스톤마다 모을 보스 수 · 젤리 · 지금 상태.
void _showFundTable(
  BuildContext context,
  IapConfig iap,
  int bosses,
  int claimed,
  bool owned,
) {
  final l = AppLocalizations.of(context);
  final ms = iap.fundMilestones;
  showGameDialog<void>(
    context,
    title: l.fundDetailTitle,
    iconWidget: gameImage(
      'assets/images/shop/growth_fund.webp',
      width: 34,
      height: 34,
      fallback: jellyIcon(size: 30),
    ),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.fundDetailNote('$bosses', '${ms.isEmpty ? 0 : ms.last.bosses}'),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12.5,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < ms.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l.fundRowBoss('${ms[i].bosses}'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
                jellyIcon(size: 18),
                const SizedBox(width: 3),
                SizedBox(
                  width: 38,
                  child: Text(
                    '${ms[i].jelly}',
                    style: const TextStyle(
                      color: kHoney,
                      fontWeight: FontWeight.w900,
                      fontSize: 13.5,
                    ),
                  ),
                ),
                SizedBox(
                  width: 92,
                  child: Text(
                    owned && i < claimed
                        ? l.fundGot
                        : bosses < ms[i].bosses
                        ? ''
                        : owned
                        ? l.fundReady
                        : l.fundInstant,
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      color: owned && i < claimed
                          ? Colors.white54
                          : const Color(0xFF9CE57A),
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
    actions: [
      gameDialogButton(
        l.actionClose,
        () => Navigator.of(context, rootNavigator: true).pop(),
        primary: false,
      ),
    ],
  );
}

/// 상품 하나를 산다 — 상점 카드와 젤리 부족 창(2026-11-18)이 같은 길을 쓴다. 지급까지 끝났으면 true.
Future<bool> buyIapProduct(
  BuildContext ctx,
  WidgetRef ref,
  IapProduct product,
  String name,
) async {
  final l = AppLocalizations.of(ctx);
  // 화면이 낡았을 수 있다(다른 기기에서 샀다) — 결제창을 열기 직전에 최신 세이브로 한 번 더 본다.
  final latest = ref.read(saveControllerProvider).value;
  if (latest == null) return false;
  final block = iapPurchaseBlock(
    latest,
    product,
    battle:
        ref.read(gameDataProvider).value?.battleConfig ?? const BattleConfig(),
    now: ref.read(clockProvider).now().toUtc(),
    iap: ref.read(gameDataProvider).value?.iapConfig,
  );
  if (block != IapBlock.none) {
    showCenterToast(ctx, switch (block) {
      IapBlock.thisWeek => l.storeWeeklyNext,
      IapBlock.storageFull => l.storeStorageFull,
      IapBlock.notYet => switch (ref.read(gameDataProvider).value?.iapConfig) {
        // 저금통은 이유를 말한다(얼마 쌓였고 얼마부터 살 수 있는지).
        final c? when product.type == IapType.piggy => l.piggyLow(
          '${piggyJelly(latest, c, ref.read(clockProvider).now().toUtc())}',
          '${c.piggyCap}',
          '${c.piggyMin}',
        ),
        _ => l.storeNotYet,
      },
      _ => l.storePurchased,
    });
    return false;
  }
  // 길드 패스 몫은 길드에서만 받는다 — 길드 없이 사면 쓸 수 없으니 결제창을 열기 전에 막는다.
  if (product.type == IapType.guildPass) {
    final v = await ref.read(guildProvider.future);
    if (!ctx.mounted) return false;
    if (v.guild == null) {
      showCenterToast(ctx, l.guildPassNeedGuild);
      return false;
    }
  }
  final iapCfg = ref.read(gameDataProvider).value?.iapConfig;
  final giftBefore = iapCfg != null && iapFirstGiftAvailable(latest, iapCfg);
  final outcome = await ref.read(iapServiceProvider).buy(product);
  if (!ctx.mounted) return outcome == PurchaseOutcome.success;
  // 첫 결제 선물이 이번 결제에 얹혔으면 함께 알린다(표식이 생겼는지로 본다 — 지급과 같은 기록).
  final after = ref.read(saveControllerProvider).value;
  final giftGot =
      giftBefore && after != null && !iapFirstGiftAvailable(after, iapCfg);
  // 결과마다 다른 안내를 준다 — 취소를 "실패"라고 하면 사용자가 불안해한다.
  final msg = switch (outcome) {
    PurchaseOutcome.success when giftGot =>
      '${l.storeBought(name)}\n${l.firstGiftGot(iapCfg.firstGiftDesc?.resolve(Localizations.localeOf(ctx).languageCode) ?? '')}',
    PurchaseOutcome.success => l.storeBought(name),
    PurchaseOutcome.canceled => l.storeCanceled,
    PurchaseOutcome.pending => l.storePending,
    PurchaseOutcome.unavailable => l.storeUnavailable,
    PurchaseOutcome.notInStore => l.storeNotRegistered,
    PurchaseOutcome.failed => l.storeFailed,
  };
  showCenterToast(ctx, msg);
  // 게스트가 결제했으면 바로 계정 연동을 권한다 — 앱을 지우면 산 물건까지 잃는다(2026-10-09).
  if (outcome == PurchaseOutcome.success && ctx.mounted) {
    await maybeWarnGuest(ctx, ref, 0, afterPurchase: true);
  }
  return outcome == PurchaseOutcome.success;
}

/// 곤충 알 뽑기(가챠) — 젤리의 제1 소비처(§2.6 각주, 2026-08-31 확정).
///
/// 파는 것: 고급+ 보장 · 이색 1/30 · 10회 천장(영웅+). **스탯이 아니라
/// 드롭의 시간 절약**이다 — 야생과 같은 포텐셜 분포를 쓴다.
class _GachaCard extends ConsumerWidget {
  const _GachaCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final save = ref.watch(saveControllerProvider).requireValue;
    final cfg = ref.watch(gameDataProvider).requireValue.petConfig;
    if (cfg == null || cfg.gachaJellyCost <= 0) return const SizedBox.shrink();
    final have = save.materialCount(MaterialKind.jelly);
    final toPity = cfg.gachaEpicPity <= 0
        ? 0
        : cfg.gachaEpicPity - save.gachaPity;
    // 개체 등급(2026-10-11) — 뽑기는 희귀 이상 개체, 천장은 영웅 이상 개체.
    final gradeOn = cfg.individualGrade.enabled;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: const Color(0x22000000),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x66E9A6FF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🥚', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 6),
              Text(
                l.gachaTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
              const SizedBox(width: 4),
              // 확률 공개는 제목 옆 물음표로(2026-10-02 사장님 — 요정 도움말과 같은 모양).
              InkWell(
                onTap: () => _showEggOdds(context, ref, l, cfg),
                borderRadius: BorderRadius.circular(12),
                child: const Padding(
                  padding: EdgeInsets.all(3),
                  child: Icon(
                    Icons.help_outline_rounded,
                    size: 17,
                    color: Color(0xFFE9A6FF),
                  ),
                ),
              ),
              const Spacer(),
              jellyIcon(size: 15),
              const SizedBox(width: 3),
              Text(
                formatCompact(have),
                style: const TextStyle(
                  color: Color(0xFFBFE3FF),
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            // 켜지면 보장 등급을 JSON(gachaGradeWeights 의 첫 0 아닌 칸)에서 읽는다 — 문구에 박아 두면 확률을 바꿔도 화면이 거짓말한다.
            gradeOn
                ? l.gachaDescGrade(
                    gradeLabel(l, _gachaFloorGrade(cfg.individualGrade)),
                  )
                : l.gachaDesc,
            style: const TextStyle(
              color: Color(0xB3FFFFFF),
              fontSize: 11.5,
              height: 1.35,
            ),
          ),
          if (toPity > 0) ...[
            const SizedBox(height: 4),
            Text(
              gradeOn
                  ? l.gachaPityLeftGrade(
                      toPity,
                      gradeLabel(
                        l,
                        gradeOfPotential(
                          cfg.individualGrade.gachaPityMinPotential,
                        ),
                      ),
                    )
                  : l.gachaPityLeft(toPity),
              style: const TextStyle(
                color: Color(0xFFE9A6FF),
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          if (_pickup(ref) case final sp?) ...[
            const SizedBox(height: 8),
            _pickupRow(context, ref, l, cfg, sp),
          ],
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              // 모자라도 누를 수 있게 — 누르면 상점 안내(회색 버튼은 왜 안 되는지도, 어디서 사는지도 안 보였다).
              onPressed: () => _draw(context, ref, l),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF7E57C2),
              ),
              child: Text(
                firstFreeAvailable(save, 'gacha')
                    ? l.gachaDrawFree
                    : l.gachaDraw(cfg.gachaJellyCost),
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ),
          // 10회 뽑기(1.0.22 출시 점검) — 값·확률·천장은 한 번씩과 같다(할인 없음). 카드 고르기 없이 한 번에.
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => _drawMany(context, ref, l, 10),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFE9A6FF),
                side: const BorderSide(color: Color(0xFF7E57C2)),
              ),
              child: Text(
                l.gachaDrawMany('10', '${cfg.gachaJellyCost * 10}'),
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 이번 주 곤충(2026-12-27) 한 줄 — 그림 · 확률 · 바뀔 때까지 남은 시간.
  Widget _pickupRow(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l,
    PetConfig cfg,
    Species sp,
  ) {
    final now = ref.read(clockProvider).now().toUtc();
    final battle =
        ref.read(gameDataProvider).requireValue.battleConfig ??
        const BattleConfig();
    final left = seasonEndAt(now, battle).difference(now);
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0x33EBA52F),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kHoney),
      ),
      child: Row(
        children: [
          bugStageImage(
            sp.id,
            LifeStage.adult,
            size: 52,
            fallback: bugAvatar(sp, size: 44),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    gameIcon(
                      'gacha_pickup',
                      size: 18,
                      fallback: Icons.star_rounded,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        l.gachaPickupTitle(
                          sp.name.resolve(
                            Localizations.localeOf(context).languageCode,
                          ),
                        ),
                        style: const TextStyle(
                          color: kHoney,
                          fontWeight: FontWeight.w900,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  l.gachaPickupSub(
                    (cfg.gachaPickupChance * 100).toStringAsFixed(0),
                    left.inDays > 0
                        ? l.boardTimeLeftDays(
                            left.inDays,
                            left.inHours % 24,
                            left.inMinutes % 60,
                          )
                        : remainLabel(l, left),
                  ),
                  style: const TextStyle(
                    color: Color(0xDDFFFFFF),
                    fontSize: 11.5,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// [count] 번 한 번에 뽑기 — 젤리 확인 창 → 결과 한 장(알 목록).
  Future<void> _drawMany(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l,
    int count,
  ) async {
    final save = ref.read(saveControllerProvider).requireValue;
    final cfg = ref.read(gameDataProvider).requireValue.petConfig;
    if (cfg == null) return;
    final free = save.storageCapacity - save.storageUsed;
    if (free < count) {
      showCenterToast(context, l.gachaStorageNeed('$count', '$free'));
      return;
    }
    final jelly = cfg.gachaJellyCost * count;
    if (!await confirmJellySpend(
      context,
      title: l.gachaDrawManyTitle('$count'),
      body: l.gachaDrawManyConfirm('$jelly', '$count'),
      jelly: jelly,
      actionLabel: l.gachaDrawManyTitle('$count'),
    )) {
      return;
    }
    if (!context.mounted) return;
    final r = await ref
        .read(saveControllerProvider.notifier)
        .gachaDrawMany(count);
    if (!context.mounted) return;
    if (r.bugs.isEmpty) {
      showCenterToast(context, switch (r.error) {
        'storage_full' => l.gachaStorageNeed('$count', '$free'),
        'no_jelly' => l.notEnoughJelly,
        _ => l.gachaOff,
      });
      return;
    }
    final data = ref.read(gameDataProvider).requireValue;
    final locale = Localizations.localeOf(context).languageCode;
    // 좋은 것부터(개체 등급 → 희귀도 → 이색).
    final bugs = [...r.bugs]
      ..sort((a, b) {
        final g = bugGradeSortKey(data, b).compareTo(bugGradeSortKey(data, a));
        if (g != 0) return g;
        return b.variant.index.compareTo(a.variant.index);
      });
    AudioService.instance.sfxRare();
    await showGameDialog<void>(
      context,
      title: l.gachaResultTitle,
      iconWidget: dialogIcon('egg'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final bug in bugs)
                if (data.speciesById[bug.speciesId] case final sp?)
                  SizedBox(
                    width: 64,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        bugStageImage(
                          bug.speciesId,
                          LifeStage.adult,
                          sex: bug.sex,
                          size: 48,
                          fallback: bugAvatar(sp, size: 44),
                          skin: bug.variant == BugVariant.none
                              ? null
                              : SkinView(bug.variant.key),
                        ),
                        Text(
                          sp.name.resolve(locale),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          cfg.individualGrade.enabled
                              ? gradeLabel(l, bug.individualGrade)
                              : '${bug.potential}★',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: gradeColor(
                              cfg.individualGrade.enabled
                                  ? bug.individualGrade
                                  : bugRarityOf(data, bug, sp),
                            ),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        // 희귀도는 보석(◆)으로 — 위 줄의 개체 등급과 섞이지 않게.
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              rarityGem(bugRarityOf(data, bug, sp), size: 10),
                              const SizedBox(width: 2),
                              Text(
                                gradeLabel(l, bugRarityOf(data, bug, sp)) +
                                    (bug.variant != BugVariant.none
                                        ? ' · ${l.dexVariant}'
                                        : ''),
                                style: const TextStyle(
                                  color: Color(0xB3FFFFFF),
                                  fontSize: 9.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l.gachaResultHint,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0x99FFFFFF), fontSize: 11),
          ),
        ],
      ),
      actions: [gameDialogButton(l.actionClose, popOnTap(context))],
    );
  }

  Future<void> _draw(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l,
  ) async {
    // ⚠️ **뽑기(젤리 차감·결과 확정)는 카드를 고른 뒤에 한다.**
    // 먼저 뽑아 두고 카드만 뒤집는 연출이면, 어느 카드를 골라도 같은 결과라
    // 고르는 행위가 거짓말이 된다. 실패(젤리 부족·채집함 가득)도 카드를
    // 고르기 전에 알려야 한다 — 그래서 사전 검사만 여기서 한다.
    final save = ref.read(saveControllerProvider).requireValue;
    final cfg = ref.read(gameDataProvider).requireValue.petConfig;
    if (cfg == null) return;
    if (save.storageFull) {
      showCenterToast(context, l.gachaStorageFull);
      return;
    }
    final cost = firstFreeCost(save, 'gacha', cfg.gachaJellyCost);
    if (save.materialCount(MaterialKind.jelly) < cost) {
      showCenterToast(context, l.notEnoughJelly);
      return;
    }

    final picked = await showGameDialog<bool>(
      context,
      title: l.gachaPickTitle,
      iconWidget: dialogAsset('assets/images/ui/gacha_card_back.webp'),
      barrierDismissible: false,
      content: _GachaPicker(cost: cost, hint: l.gachaPickHint),
      // 바깥을 눌러 닫히지 않는 창이라 아이폰(뒤로가기 없음)은 카드를 골라 젤리를 써야만 나갈 수 있었다
      // (2026-10-19 점검). 젤리는 카드를 고른 뒤에 빠지므로 닫으면 아무것도 쓰지 않는다.
      // 고른 카드가 떠오르는 0.9초 사이에 닫아도 창이 사라지며 연출이 멈춰 두 번 닫히지 않는다.
      actions: [gameDialogButton(l.actionClose, popOnTap(context, false))],
    );
    if (picked != true || !context.mounted) return;

    final r = await ref.read(saveControllerProvider.notifier).gachaDraw();
    if (!context.mounted) return;
    if (r.bug == null) {
      showCenterToast(context, switch (r.error) {
        'storage_full' => l.gachaStorageFull,
        'no_jelly' => l.notEnoughJelly,
        _ => l.gachaOff,
      });
      return;
    }
    final bug = r.bug!;
    final data = ref.read(gameDataProvider).requireValue;
    final sp = data.speciesById[bug.speciesId];
    if (sp == null) return;
    final locale = Localizations.localeOf(context).languageCode;
    if (AudioService.captureLog) {
      debugPrint(
        '[capture-gacha] ${DateTime.now().millisecondsSinceEpoch} '
        '${bug.speciesId} ${sp.grade.key} ${bug.potential} ${bug.variant.key}',
      );
    }
    AudioService.instance.sfxRare();
    await showGameDialog<void>(
      context,
      title: l.gachaResultTitle,
      iconWidget: dialogIcon('egg'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          bugStageImage(
            bug.speciesId,
            LifeStage.adult,
            sex: bug.sex,
            size: 96,
            fallback: bugAvatar(sp, size: 84),
            skin: bug.variant == BugVariant.none
                ? null
                : SkinView(bug.variant.key),
          ),
          const SizedBox(height: 8),
          Text(
            sp.name.resolve(locale),
            style: TextStyle(
              color: gradeColor(shownGrade(data, bug, sp)),
              fontWeight: FontWeight.w900,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 3),
          if (cfg.individualGrade.enabled)
            // 개체 등급이 주인공 — 등급 이름을 그 색으로, 희귀도(곤충마다 — 1.0.22)는 옆에 작게.
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: gradeLabel(l, bug.individualGrade),
                    style: TextStyle(
                      color: gradeColor(bug.individualGrade),
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                    ),
                  ),
                  TextSpan(
                    text:
                        ' · ${l.igSpeciesRarity(gradeLabel(l, bugRarityOf(data, bug, sp)))}'
                        '${bug.variant != BugVariant.none ? ' · ${l.dexVariant}!' : ''}',
                  ),
                ],
              ),
              style: const TextStyle(color: Color(0xDDFFFFFF), fontSize: 12.5),
            )
          else
            Text(
              '${gradeLabel(l, bugRarityOf(data, bug, sp))} · ${bug.potential}★'
              '${bug.variant != BugVariant.none ? ' · ${l.dexVariant}!' : ''}',
              style: const TextStyle(color: Color(0xDDFFFFFF), fontSize: 12.5),
            ),
          const SizedBox(height: 6),
          Text(
            l.gachaResultHint,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0x99FFFFFF), fontSize: 11),
          ),
        ],
      ),
      actions: [gameDialogButton(l.actionClose, popOnTap(context))],
    );
  }
}

/// 성장물약 구매(개체 등급 2026-10-11 — §2.8 예외, 사장님 확정). 젤리 `potionJelly` 개씩 · 하루 상한.
class _PotionCard extends ConsumerWidget {
  const _PotionCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final save = ref.watch(saveControllerProvider).requireValue;
    final cfg = ref.watch(gameDataProvider).requireValue.petConfig;
    if (cfg == null || !cfg.individualGrade.enabled) {
      return const SizedBox.shrink();
    }
    final ig = cfg.individualGrade;
    final ctrl = ref.read(saveControllerProvider.notifier);
    final left = ctrl.growthPotionsLeftToday();
    final jellyHave = save.materialCount(MaterialKind.jelly);
    // "최대" = 오늘 남은 수와 가진 젤리로 살 수 있는 수 중 작은 쪽(최소 1 — 모자라면 확인 창이 상점 안내).
    final affordable = ig.potionJelly <= 0 ? left : jellyHave ~/ ig.potionJelly;
    final maxN = math.max(1, math.min(left, affordable));

    Widget buyBtn(int n, {bool primary = false}) => Expanded(
      child: FilledButton(
        onPressed: left <= 0 ? null : () => _buy(context, ref, l, ig, n),
        style: FilledButton.styleFrom(
          backgroundColor: primary
              ? const Color(0xFF7E57C2)
              : const Color(0xFF4F3F73),
          minimumSize: const Size(0, 38),
        ),
        child: jellyPrice(cost: n * ig.potionJelly, label: l.igPotionBuy('$n')),
      ),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: const Color(0x22000000),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x6680DEEA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              gameImage(
                'assets/images/ui/icon/potion.webp',
                width: 24,
                height: 24,
                fallback: const Text('🧪', style: TextStyle(fontSize: 18)),
              ),
              const SizedBox(width: 6),
              Text(
                l.igPotionShopTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
              const Spacer(),
              Text(
                l.igPotionOwned('${save.growthPotions}'),
                style: const TextStyle(
                  color: Color(0xFFB2EBF2),
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            // 남은 수가 0 이면 이 줄에선 빼고 아래 "오늘은 더 살 수 없어요"만 보인다.
            left > 0
                ? '${l.igPotionShopDescBase} ${l.igPotionLeftToday('$left')}'
                : l.igPotionShopDescBase,
            style: const TextStyle(
              color: Color(0xB3FFFFFF),
              fontSize: 11.5,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          if (left <= 0)
            Text(
              l.igPotionDailyLimit,
              style: const TextStyle(
                color: Color(0xFFFF8A65),
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            )
          else
            Row(
              children: [
                buyBtn(1),
                if (maxN > 1) ...[
                  const SizedBox(width: 8),
                  buyBtn(maxN, primary: true),
                ],
              ],
            ),
        ],
      ),
    );
  }

  Future<void> _buy(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l,
    IndividualGradeConfig ig,
    int n,
  ) async {
    final jelly = n * ig.potionJelly;
    if (!await confirmJellySpend(
      context,
      title: l.igPotionShopTitle,
      body: l.igPotionBuyConfirm('$n', '$jelly'),
      jelly: jelly,
      actionLabel: l.igPotionBuy('$n'),
    )) {
      return;
    }
    if (!context.mounted) return;
    final r = await ref
        .read(saveControllerProvider.notifier)
        .buyGrowthPotions(n);
    if (!context.mounted) return;
    showCenterToast(context, switch (r.error) {
      null => l.igPotionBought('$n'),
      'daily_limit' => l.igPotionDailyLimit,
      'no_jelly' => l.notEnoughJelly,
      _ => l.igGradeFailed,
    });
  }
}

/// 알 카드 3장 중 하나를 고르는 연출.
///
/// ⚠️ **결과를 정하지 않는다.** 고른 뒤에 진짜 뽑기가 돌아간다 — 미리 뽑아
/// 두고 카드만 뒤집으면 어느 카드를 골라도 같은 결과라, 고르는 행위가
/// 거짓말이 된다. 여기서 파는 건 결과가 아니라 **고르는 순간의 긴장**이다.
class _GachaPicker extends StatefulWidget {
  const _GachaPicker({required this.cost, required this.hint});

  final int cost;
  final String hint;

  @override
  State<_GachaPicker> createState() => _GachaPickerState();
}

class _GachaPickerState extends State<_GachaPicker>
    with SingleTickerProviderStateMixin {
  /// 고른 카드. null 이면 아직 고르는 중.
  int? _chosen;

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _pick(int i) async {
    if (_chosen != null) return;
    setState(() => _chosen = i);
    AudioService.instance.sfxCatch();
    // 고른 카드가 떠오르며 흔들리는 동안 기다린다 — 이 0.9초가 연출의 전부다.
    await _c.forward();
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.hint,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0x99FFFFFF), fontSize: 11.5),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 132,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 3; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: _card(i),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            jellyIcon(size: 14),
            const SizedBox(width: 3),
            Text(
              '${widget.cost}',
              style: const TextStyle(
                color: Color(0xFFBFE3FF),
                fontWeight: FontWeight.w900,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _card(int i) {
    final chosen = _chosen == i;
    final dimmed = _chosen != null && !chosen;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = _c.value;
        // 고른 카드는 떠오르며 커지고, 나머지는 흐려진다.
        final lift = chosen ? -14.0 * t : 0.0;
        final scale = chosen ? 1 + 0.12 * t : (dimmed ? 1 - 0.08 * t : 1.0);
        // 마지막 0.3 구간에서 좌우로 떤다 — "무엇이 나올까"의 긴장.
        final shake = chosen && t > 0.55
            ? math.sin((t - 0.55) * 40) * 3 * (1 - t)
            : 0.0;
        return Opacity(
          opacity: dimmed ? 1 - 0.6 * t : 1,
          child: Transform.translate(
            offset: Offset(shake, lift),
            child: Transform.scale(
              scale: scale,
              child: GestureDetector(
                onTap: () => _pick(i),
                child: Container(
                  width: 82,
                  height: 120,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF6C3A80), Color(0xFF2E1740)],
                    ),
                    border: Border.all(
                      color: chosen ? kHoney : const Color(0x66E9A6FF),
                      width: chosen ? 2 : 1.2,
                    ),
                    boxShadow: chosen
                        ? [
                            BoxShadow(
                              color: kHoney.withValues(alpha: 0.45 * t),
                              blurRadius: 18,
                            ),
                          ]
                        : null,
                  ),
                  clipBehavior: Clip.antiAlias,
                  alignment: Alignment.center,
                  // 카드 뒷면 그림이 있으면 그걸 쓰고, 없으면 이모지 폴백(§6).
                  child: Image.asset(
                    'assets/images/ui/gacha_card_back.webp',
                    fit: BoxFit.cover,
                    width: 82,
                    height: 120,
                    filterQuality: FilterQuality.medium,
                    errorBuilder: (_, _, _) =>
                        const Text('🥚', style: TextStyle(fontSize: 34)),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 교환소 — 젤리를 **지금 스테이지 기준** 골드·재료로 바꾼다.
///
/// 상점 맨 위에 두는 이유: 영구 소비처를 다 산 유저는 젤리가 남아서 팩을 안
/// 산다. 쓸 곳을 먼저 보여줘야 그 상태가 끊긴다(2026-08-18 경제 분석).
class _ExchangeCard extends ConsumerStatefulWidget {
  const _ExchangeCard();

  @override
  ConsumerState<_ExchangeCard> createState() => _ExchangeCardState();
}

class _ExchangeCardState extends ConsumerState<_ExchangeCard> {
  /// 한 번에 몇 묶음 교환할지. 후반엔 10개씩 바꾸는 게 답답해서 배수를 둔다.
  int _trades = 1;

  /// 0 골드 · 1 재료 · 2 요정 가루(2026-10-01).
  int _mode = 0;
  bool get _wantGold => _mode == 0;
  bool get _wantDust => _mode == 2;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final save = ref.watch(saveControllerProvider).requireValue;
    final cfg = ref.watch(gameDataProvider).requireValue.runConfig;
    if (cfg == null) return const SizedBox.shrink();

    final ctrl = ref.read(saveControllerProvider.notifier);
    final out = ctrl.exchangeJelly(trades: _trades, wantGold: _wantGold);
    final dustOut = ctrl.exchangeDust(trades: _trades);
    // 하루 상한이 있으면 오늘 남은 가루(없으면 null).
    final dustLeft = ctrl.exchangeDustLeftToday();
    final dustOn =
        (ref
                .watch(gameDataProvider)
                .requireValue
                .fairyConfig
                ?.exchangeDustPerJelly ??
            0) >
        0;
    final cost = cfg.exchangeJellyPerTrade * _trades;
    final have = save.materialCount(MaterialKind.jelly);
    final enough = have >= cost;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0x22000000),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x559BE7FF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 머리그림 — 없으면 그냥 안 나온다(§6 폴백).
          Image.asset(
            'assets/images/ui/exchange.webp',
            height: 96,
            width: double.infinity,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.swap_horiz_rounded,
                      color: Color(0xFF9BE7FF),
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      l.exchangeTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                    const Spacer(),
                    // 눌러서 **보유 재화·재료 전부**를 본다. 교환 결과가 재료로
                    // 가는데 지금 뭘 얼마나 가졌는지 모르면 얼마를 바꿀지 못 정한다.
                    GestureDetector(
                      onTap: () => _showHoldings(context, l, save),
                      behavior: HitTestBehavior.opaque,
                      child: Row(
                        children: [
                          jellyIcon(size: 15),
                          const SizedBox(width: 3),
                          Text(
                            formatCompact(have),
                            style: const TextStyle(
                              color: Color(0xFF9BE7FF),
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 13,
                            color: Color(0x99FFFFFF),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  !_wantDust
                      ? l.exchangeHint(
                          _hoursLabel(
                            ref
                                    .watch(gameDataProvider)
                                    .value
                                    ?.runConfig
                                    ?.exchangeGoldHours ??
                                1,
                          ),
                        )
                      : dustLeft == null
                      ? l.exchangeHintDust
                      : '${l.exchangeHintDust} · ${l.exchangeDustLeft('$dustLeft')}',
                  style: const TextStyle(
                    color: Color(0x99FFFFFF),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _pick(
                        l.exchangeToGold,
                        _mode == 0,
                        goldIcon(size: 16),
                        () => setState(() => _mode = 0),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _pick(
                        l.exchangeToMaterial,
                        _mode == 1,
                        // 재료는 3종을 고루 주므로 대표로 키틴을 보인다.
                        materialImage(
                          MaterialKind.chitin,
                          size: 16,
                          fallback: const Icon(Icons.science_rounded, size: 15),
                        ),
                        () => setState(() => _mode = 1),
                      ),
                    ),
                    if (dustOn) ...[
                      const SizedBox(width: 6),
                      Expanded(
                        child: _pick(
                          l.exchangeToDust,
                          _wantDust,
                          fairyDustImage(size: 16),
                          () => setState(() => _mode = 2),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (final n in const [1, 5, 10])
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: _qty(n),
                      ),
                    const Spacer(),
                    jellyIcon(size: 14),
                    const SizedBox(width: 3),
                    Text(
                      '$cost',
                      style: TextStyle(
                        color: enough
                            ? const Color(0xFF9BE7FF)
                            : const Color(0xFFFF8A6B),
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: FilledButton.icon(
                    onPressed: !enough
                        ? () => showJellyShort(context)
                        : (_wantDust ? dustOut == null : out == null)
                        ? null
                        : () async {
                            // 무엇을 얼마나 받는지 보여 주고 확인받는다(받을 양은 버튼과 같은 계산).
                            if (!await confirmJellySpend(
                              context,
                              title: l.exchangeTitle,
                              body: _wantDust
                                  ? l.exchangeConfirmDust(
                                      cost,
                                      formatCompact(dustOut!),
                                    )
                                  : _wantGold
                                  ? l.exchangeConfirmGold(
                                      cost,
                                      formatCompact(out!.gold),
                                    )
                                  : l.exchangeConfirmMaterial(
                                      cost,
                                      formatCompact(out!.materials),
                                    ),
                              jelly: cost,
                              actionLabel: l.jellyActExchange,
                            )) {
                              return;
                            }
                            if (!context.mounted) return;
                            final ok = _wantDust
                                ? await ctrl.tradeJellyForDust(trades: _trades)
                                : await ctrl.tradeJelly(
                                    trades: _trades,
                                    wantGold: _wantGold,
                                  );
                            if (!context.mounted) return;
                            showCenterToast(
                              context,
                              ok ? l.exchangeDone : l.notEnoughJelly,
                            );
                          },
                    icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                    label: Text(
                      _wantDust
                          ? (dustOut == null
                                ? ((dustLeft ?? 1 << 30) <
                                          cfg.exchangeJellyPerTrade * _trades
                                      ? l.exchangeDustCapReached
                                      : l.notEnoughJelly)
                                : l.exchangeGetDust(formatCompact(dustOut)))
                          : out == null
                          ? l.notEnoughJelly
                          : (_wantGold
                                ? l.exchangeGetGold(formatCompact(out.gold))
                                : l.exchangeGetMaterial(
                                    formatCompact(out.materials),
                                  )),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF7E57C2),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pick(String label, bool on, Widget icon, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: on ? const Color(0x332E6DA4) : const Color(0x18000000),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: on ? const Color(0xFF9BE7FF) : const Color(0x22FFFFFF),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 켜졌을 때만 또렷하게 — 아이콘은 색을 못 바꾸므로 투명도로.
              Opacity(opacity: on ? 1 : 0.55, child: icon),
              const SizedBox(width: 5),
              // 3칸이라 영어("To materials")가 넘쳤다 — 칸에 맞게 줄인다.
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      color: on ? Colors.white : const Color(0xB3FFFFFF),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _qty(int n) {
    final on = _trades == n;
    return GestureDetector(
      onTap: () => setState(() => _trades = n),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: on ? const Color(0xFF2E6DA4) : const Color(0x18000000),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: on ? const Color(0xFF9BE7FF) : const Color(0x22FFFFFF),
          ),
        ),
        child: Text(
          '×$n',
          style: TextStyle(
            color: on ? Colors.white : const Color(0x99FFFFFF),
            fontSize: 12,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

/// 보유 재화·재료 전부를 한눈에. 교환소의 젤리 수치를 누르면 뜬다.
Future<void> _showHoldings(
  BuildContext context,
  AppLocalizations l,
  SaveGame save,
) => showGameDialog<void>(
  context,
  title: l.exchangeHoldings,
  iconWidget: dialogAsset('assets/images/ui/exchange.webp'),
  content: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      _holdRow(goldIcon(size: 20), l.curGold, formatCompact(save.gold)),
      for (final k in MaterialKind.values)
        _holdRow(
          materialImage(k, size: 20, fallback: const SizedBox(width: 20)),
          materialLabel(l, k),
          formatCompact(save.materialCount(k)),
        ),
    ],
  ),
  actions: [gameDialogButton(l.actionClose, popOnTap(context))],
);

Widget _holdRow(Widget icon, String name, String amount) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 4),
  child: Row(
    children: [
      icon,
      const SizedBox(width: 8),
      Text(
        name,
        style: const TextStyle(color: Color(0xDDFFFFFF), fontSize: 13),
      ),
      const Spacer(),
      Text(
        amount,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: 13.5,
        ),
      ),
    ],
  ),
);

/// 상품 카드의 지급량 글자(젤리·골드 공통).
const _grantStyle = TextStyle(
  color: Color(0xFFEBD24A),
  fontSize: 12,
  fontWeight: FontWeight.w800,
);

/// 이번 주 뽑기에서 잘 나오는 종(꺼져 있으면 null).
Species? _pickup(WidgetRef ref) {
  final data = ref.watch(gameDataProvider).requireValue;
  return data.petConfig?.bugRarity.enabled == true
      ? data.gachaPickup(ref.read(clockProvider).now().toUtc())
      : null;
}

/// 곤충 알 뽑기 확률 공개 — 등급(종마다) · 포텐셜 · 이색 · 천장. 숫자는 pets.json 에서.
void _showEggOdds(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l,
  PetConfig cfg,
) {
  final data = ref.read(gameDataProvider).requireValue;
  String pct(double v) => (v * 100).toStringAsFixed(v * 100 < 10 ? 2 : 1);
  // 곤충 희귀도(1.0.22)가 켜지면 희귀도 표는 `bugRarity.gachaWeights` · 종은 전 종 고르게(뽑기 `gachaDraw` 와 같은 규칙).
  final rarityOn = cfg.bugRarity.enabled;
  final gw = rarityOn
      ? {
          for (final g in Grade.values)
            if (g.index < cfg.bugRarity.gachaWeights.length &&
                cfg.bugRarity.gachaWeights[g.index] > 0)
              g: cfg.bugRarity.gachaWeights[g.index],
        }
      : cfg.gachaWeights;
  final gTotal = gw.values.fold<double>(0, (a, b) => a + b);
  final pTotal = cfg.gachaPotentialWeights.values.fold<double>(
    0,
    (a, b) => a + b,
  );
  final ig = cfg.individualGrade;
  final igTotal = ig.gachaGradeWeights.fold<double>(0, (a, b) => a + b);
  int speciesOf(Grade g) => data.allSpecies
      .where((s) => rarityOn || s.grade == g)
      .length
      .clamp(1, 999);
  final now = ref.read(clockProvider).now().toUtc();
  final pickup = rarityOn ? data.gachaPickup(now) : null;
  final kinds = data.allSpecies.where((s) => s.availableAt(now)).length;
  const head = TextStyle(
    color: kHoney,
    fontSize: 13,
    fontWeight: FontWeight.w900,
  );
  const body = TextStyle(color: Colors.white, fontSize: 12.5, height: 1.4);
  showGameDialog<void>(
    context,
    title: l.eggOddsTitle,
    iconWidget: dialogIcon('egg', size: 40),
    content: ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 380),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 이번 주 곤충이 켜져 있으면 종 확률이 고르지 않다 — 따로 적는다.
            if (pickup != null) ...[
              Text(l.eggOddsKindHead, style: head),
              const SizedBox(height: 4),
              Text(
                l.eggOddsPickup(
                  pickup.name.resolve(
                    Localizations.localeOf(context).languageCode,
                  ),
                  pct(cfg.gachaPickupChance),
                ),
                style: body.copyWith(color: kHoney),
              ),
              Text(
                l.eggOddsPickupRest(
                  kinds - 1,
                  pct((1 - cfg.gachaPickupChance) / (kinds - 1)),
                ),
                style: body,
              ),
              const SizedBox(height: 4),
              Text(
                l.eggOddsPickupNote,
                style: const TextStyle(color: Colors.white70, fontSize: 11.5),
              ),
              const SizedBox(height: 10),
            ],
            Text(
              pickup != null
                  ? l.eggOddsRarityHead
                  : ig.enabled
                  ? l.eggOddsSpeciesHead
                  : l.eggOddsGradeHead,
              style: head,
            ),
            const SizedBox(height: 4),
            for (final g in Grade.values.reversed)
              if ((gw[g] ?? 0) > 0 && gTotal > 0)
                Text(
                  pickup != null
                      ? '${gradeLabel(l, g)}  ${pct(gw[g]! / gTotal)}%'
                      : l.eggOddsGradeLine(
                          gradeLabel(l, g),
                          pct(gw[g]! / gTotal),
                          pct(gw[g]! / gTotal / speciesOf(g)),
                        ),
                  style: body.copyWith(color: gradeColor(g)),
                ),
            const SizedBox(height: 10),
            if (ig.enabled) ...[
              // 개체 등급(2026-10-11) — 포텐셜 대신 등급(희귀 70% · 영웅 27% · 전설 3%).
              Text(l.eggOddsIndividualHead, style: head),
              const SizedBox(height: 4),
              for (var i = ig.gachaGradeWeights.length - 1; i >= 0; i--)
                if (ig.gachaGradeWeights[i] > 0 && igTotal > 0)
                  Text(
                    '${gradeLabel(l, gradeOfPotential(i + 1))}  '
                    '${pct(ig.gachaGradeWeights[i] / igTotal)}%',
                    style: body.copyWith(
                      color: gradeColor(gradeOfPotential(i + 1)),
                    ),
                  ),
            ] else ...[
              Text(l.eggOddsPotentialHead, style: head),
              const SizedBox(height: 4),
              for (final e in cfg.gachaPotentialWeights.entries)
                if (e.value > 0 && pTotal > 0)
                  Text(
                    '${'★' * e.key}  ${pct(e.value / pTotal)}%',
                    style: body.copyWith(color: const Color(0xFFFFC928)),
                  ),
            ],
            const SizedBox(height: 10),
            Text(l.eggOddsVariant(pct(cfg.gachaVariantChance)), style: body),
            if (cfg.gachaEpicPity > 0)
              Text(
                l.eggOddsPity(
                  '${cfg.gachaEpicPity}',
                  ig.enabled
                      ? gradeLabel(
                          l,
                          gradeOfPotential(ig.gachaPityMinPotential),
                        )
                      : gradeLabel(l, cfg.gachaPityGrade),
                ),
                style: body,
              ),
            // 전설 천장(2026-10-12, 개체 등급이 켜져 있을 때만) — 영웅 이상 천장과 따로 센다.
            if (ig.enabled && ig.gachaLegendPity > 0)
              Text(
                l.eggOddsPity(
                  '${ig.gachaLegendPity}',
                  gradeLabel(l, Grade.legendary),
                ),
                style: body,
              ),
            const SizedBox(height: 6),
            Text(
              l.eggOddsNote,
              style: const TextStyle(color: Colors.white54, fontSize: 11),
            ),
          ],
        ),
      ),
    ),
    actions: [
      gameDialogButton(
        l.actionClose,
        () => Navigator.of(context, rootNavigator: true).pop(),
      ),
    ],
  );
}

/// 교환소 시간 표기 — 정수면 "5", 아니면 "1.5".
String _hoursLabel(double h) =>
    h == h.roundToDouble() ? '${h.round()}' : h.toStringAsFixed(1);

/// 뽑기가 보장하는 가장 낮은 개체 등급 — `gachaGradeWeights` 의 첫 0 아닌 칸(지금 희귀).
Grade _gachaFloorGrade(IndividualGradeConfig ig) {
  final w = ig.gachaGradeWeights;
  for (var i = 0; i < w.length; i++) {
    if (w[i] > 0) return gradeOfPotential(i + 1);
  }
  return Grade.common;
}

/// 탭 안 상품 한 줄(2026-11-26 사장님 — 요정·스킬 입문이 한 달 넘게 0건: 상점 맨 아래라 필요한 곳에서 안 보였다).
/// 안 산 사람에게만 · 팝업이 아니라 줄 · 누르면 그 자리에서 결제(젤리 부족 창과 같은 [buyIapProduct]).
/// 글은 상품 설명 첫 줄(효과 한 줄)을 쓴다 — 새 문구를 두 벌로 두지 않으려고.
class StoreHintLine extends ConsumerStatefulWidget {
  const StoreHintLine({super.key, required this.productId});

  final String productId;

  @override
  ConsumerState<StoreHintLine> createState() => _StoreHintLineState();
}

class _StoreHintLineState extends ConsumerState<StoreHintLine> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(gameDataProvider).value;
    final save = ref.watch(saveControllerProvider).value;
    final p = data?.iapConfig?.byId(widget.productId);
    if (data == null || save == null || p == null) {
      return const SizedBox.shrink();
    }
    final now = ref.read(clockProvider).now().toUtc();
    final battle = data.battleConfig ?? const BattleConfig();
    if (iapPurchaseBlock(save, p, battle: battle, now: now) == IapBlock.owned) {
      return const SizedBox.shrink();
    }
    final locale = Localizations.localeOf(context).languageCode;
    final name = p.name?.resolve(locale) ?? p.id;
    final hook = (p.desc?.resolve(locale) ?? name).split('\n').first;
    final price =
        ref.watch(storePricesProvider).value?[p.id] ??
        '₩${formatThousands(p.priceKrw)}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Opacity(
        opacity: _busy ? 0.5 : 1,
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 6, 6, 6),
          decoration: BoxDecoration(
            color: const Color(0x33EBA52F),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0x88EBA52F)),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: gameImage(
                  'assets/images/shop/${p.image ?? p.id}.webp',
                  width: 34,
                  height: 34,
                  fit: BoxFit.cover,
                  fallback: jellyIcon(size: 26),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: kHoney,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      hook,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: kHoney,
                  foregroundColor: kHoneyInk,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  minimumSize: const Size(0, 40),
                ),
                onPressed: _busy
                    ? null
                    : () async {
                        setState(() => _busy = true);
                        await buyIapProduct(context, ref, p, name);
                        if (mounted) setState(() => _busy = false);
                      },
                child: Text(
                  price,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
