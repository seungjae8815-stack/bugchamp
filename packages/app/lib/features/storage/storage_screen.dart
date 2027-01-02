import 'dart:math' as math;

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:flutter/material.dart' hide Element;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/red_dots.dart';
import '../../ui/red_dot.dart';
import '../../ui/sheet_close.dart';
import '../../ui/toast.dart';
import 'specimen_box.dart';
import '../../data/game_data.dart';
import '../../domain/audio_service.dart';
import '../../domain/bug_auto_filter.dart';
import '../../domain/play_prefs.dart';
import '../../domain/providers.dart';
import '../../domain/save_controller.dart';
import 'package:core_save/core_save.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/art.dart';
import '../../ui/grade_rarity_rows.dart';
import '../../ui/concept_card.dart';
import '../../ui/format.dart';
import '../../ui/game_dialog.dart';
import '../shop/craft_screen.dart' show StoreHintLine;
import '../../ui/jelly_confirm.dart';
import '../../ui/safe_grid.dart';
import '../../ui/labels.dart';
import '../../ui/skins.dart';
import '../battle/duel_bug_build.dart';
import '../battle/training_screen.dart';
import '../../ui/bug_grade.dart';
import 'breed_order_card.dart';
import 'dex_screen.dart';
import 'grade_panel.dart';
import 'nutrient_panel.dart';
import 'hatch_reveal.dart';
import 'passive_panel.dart';
import '../../ui/colors.dart';
import '../../ui/tour.dart';

const _honey = kHoney;

/// 채집함 **보기 거르기**(2026-10-14 사장님 확정) — 보이는 목록만 좁힌다. 세이브에는 넣지 않는다(화면 설정).
enum StorageViewStage { all, egg, adult, other }

class StorageViewFilter {
  const StorageViewFilter({
    this.stage = StorageViewStage.all,
    this.minGrade,
    this.speciesId,
    this.passiveKey,
    this.role,
    this.minRarity,
    this.rarityUpOnly = false,
  });

  final StorageViewStage stage;

  /// 이 등급 **이상**만(null = 전체). 개체 등급이 켜지면 개체 등급, 꺼지면 종 등급(`shownGrade`).
  final Grade? minGrade;

  /// 이 종만(null = 전체).
  final String? speciesId;

  /// 이 펫 패시브 종류만(`UpgradeKind.key`, null = 전체) — 값은 `passiveOf` 로 낸다(1.0.21).
  final String? passiveKey;

  /// 이 결투 역할(종의 `duelRole`)만(null = 전체, 1.0.21).
  final DuelRole? role;

  /// 이 희귀도 **이상**만(null = 전체, 1.0.22 — 곤충 희귀도).
  final Grade? minRarity;

  /// 지금 희귀도를 올릴 수 있는 곤충만(1.0.22 — `rarityUpReadyIds`).
  final bool rarityUpOnly;

  bool get isActive =>
      stage != StorageViewStage.all ||
      minGrade != null ||
      speciesId != null ||
      passiveKey != null ||
      role != null ||
      minRarity != null ||
      rarityUpOnly;

  StorageViewFilter copyWith({
    StorageViewStage? stage,
    Grade? Function()? minGrade,
    String? Function()? speciesId,
    String? Function()? passiveKey,
    DuelRole? Function()? role,
    Grade? Function()? minRarity,
    bool? rarityUpOnly,
  }) => StorageViewFilter(
    stage: stage ?? this.stage,
    minGrade: minGrade == null ? this.minGrade : minGrade(),
    speciesId: speciesId == null ? this.speciesId : speciesId(),
    passiveKey: passiveKey == null ? this.passiveKey : passiveKey(),
    role: role == null ? this.role : role(),
    minRarity: minRarity == null ? this.minRarity : minRarity(),
    rarityUpOnly: rarityUpOnly ?? this.rarityUpOnly,
  );

  bool accepts(
    LifeStage st,
    Grade grade,
    String species, {
    String? passive,
    DuelRole? duelRole,
  }) {
    final stageOk = switch (stage) {
      StorageViewStage.all => true,
      StorageViewStage.egg => st == LifeStage.egg,
      StorageViewStage.adult => st == LifeStage.adult,
      StorageViewStage.other => st != LifeStage.egg && st != LifeStage.adult,
    };
    if (!stageOk) return false;
    if (minGrade != null && grade.index < minGrade!.index) return false;
    if (speciesId != null && species != speciesId) return false;
    if (passiveKey != null && passive != passiveKey) return false;
    if (role != null && duelRole != role) return false;
    return true;
  }

  /// [bug] 가 이 조건에 맞는가 — 그리드·보이는 수가 같은 판정을 쓴다.
  /// [ready] = 지금 희귀도를 올릴 수 있는 곤충 id(`rarityUpReadyIds` — 그리드가 한 번 계산해 넘긴다).
  bool acceptsBug(
    GameData data,
    IndividualBug bug,
    LifeStage st, {
    Set<String> ready = const {},
  }) {
    final sp = data.species(bug.speciesId);
    if (rarityUpOnly && !ready.contains(bug.id)) return false;
    if (minRarity != null &&
        bugRarityOf(data, bug, sp).index < minRarity!.index) {
      return false;
    }
    return accepts(
      st,
      shownGrade(data, bug, sp),
      bug.speciesId,
      passive: passiveKey == null ? null : storagePassiveKeyOf(data, bug),
      duelRole: sp.duelRole,
    );
  }
}

/// 곤충의 펫 패시브 종류(`UpgradeKind.key`) — 화면·합산과 같은 `passiveOf`. 설정이 없으면 종 패시브.
String? storagePassiveKeyOf(GameData data, IndividualBug bug) {
  final sp = data.species(bug.speciesId);
  final cfg = data.petConfig;
  return cfg == null ? sp.passive?.statKey : passiveOf(bug, sp, cfg)?.statKey;
}

/// 앱을 켜 둔 동안 유지되는 보기 조건(자동 합성·분해 필터와 같은 방식 — 세이브 밖).
class StorageViewFilterNotifier extends Notifier<StorageViewFilter> {
  @override
  StorageViewFilter build() => const StorageViewFilter();

  void set(StorageViewFilter next) => state = next;
}

final storageViewFilterProvider =
    NotifierProvider<StorageViewFilterNotifier, StorageViewFilter>(
      StorageViewFilterNotifier.new,
    );

/// 채집함: 상단 장착 3슬롯 + 아이콘 그리드(단계·티어순) + 탭 시 상세 팝업.
class StorageScreen extends ConsumerWidget {
  const StorageScreen({super.key, required this.save});

  final SaveGame save;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final data = ref.watch(gameDataProvider).requireValue;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.storageTitle),
        actions: [
          // 도감 — 채집함은 '지금 가진 것', 도감은 '지금까지 잡은 것'이라
          // 같은 화면 계열에 둔다(탭을 하나 더 늘리면 하단바가 6개가 된다).
          // 애셋(ui/dex.webp)이 들어오면 자동으로 그림으로 바뀐다.
          IconButton(
            key: TourKeys.named('storage.dex'),
            tooltip: l.dexTitle,
            // 받을 마일스톤 보상이 있으면 빨간 점(2026-10-19).
            icon: RedDotBadge(
              show: ref.watch(redDotsProvider).dex,
              child: gameImage(
                'assets/images/ui/dex.webp',
                width: 26,
                height: 26,
                fallback: const Icon(Icons.menu_book_rounded),
              ),
            ),
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const DexScreen())),
          ),
          // 표본함(2026-11-12 사장님: 채집함 머리 줄 → 도감 옆). 왕중왕전에서 진 곤충 진열장.
          IconButton(
            tooltip: l.specimenBoxTitle,
            icon: Badge(
              isLabelVisible: save.specimenCount > 0,
              label: Text('${save.specimenCount}'),
              child: specimenBoxIcon(size: 26),
            ),
            onPressed: () => showSpecimenBox(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // 재료는 **칸 수 바보다 위**에 둔다 — 강화·제작에 쓸 재고를 가장 먼저
          // 확인하는 정보라 화면 중간에 있으면 눈에 안 들어온다.
          KeyedSubtree(
            key: TourKeys.named('storage.mats'),
            child: _materialsStrip(context, l, save),
          ),
          KeyedSubtree(
            key: TourKeys.named('storage.cap'),
            child: _capacityBar(context, ref, data, l, save),
          ),
          KeyedSubtree(
            key: TourKeys.named('storage.pets'),
            child: _equipStrip(context, ref, data, l, save),
          ),
          // 정리 도구 — 장착 펫 **바로 아래**. 왼쪽은 무엇을 받을지(필터),
          // 오른쪽은 이미 가진 것을 어떻게 정리할지(합성·분해)로 나눈다.
          KeyedSubtree(
            key: TourKeys.named('storage.tools'),
            child: _toolBar(context, ref, data, l, save),
          ),
          const Divider(height: 1, color: Color(0x22FFFFFF)),
          // 보기 거르기 — 보이는 목록만 좁힌다(세이브는 그대로).
          if (save.bugs.isNotEmpty) _viewFilterBar(context, ref, data, l, save),
          Expanded(
            child: KeyedSubtree(
              key: TourKeys.named('storage.grid'),
              child: SafeGrid(child: _grid(context, ref, data, l, save)),
            ),
          ),
          _bottomBar(context, ref, data, l, save),
        ],
      ),
    );
  }

  /// 하단 짝짓기·부화기 — **한 줄에 둘**(2026-10-24 사장님: 세로 두 줄이 격자를 눌렀다).
  Widget _bottomBar(
    BuildContext context,
    WidgetRef ref,
    GameData data,
    AppLocalizations l,
    SaveGame save,
  ) {
    if (data.petConfig == null) return const SizedBox.shrink();
    return Material(
      color: const Color(0xFF15200D),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
        child: Row(
          children: [
            Expanded(
              child: KeyedSubtree(
                key: TourKeys.named('storage.breed'),
                child: _breedingBar(context, ref, data, l, save),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: KeyedSubtree(
                key: TourKeys.named('storage.hatch'),
                child: _incubatorBar(context, ref, data, l, save),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 채집함 칸 수 바: 사용량 게이지 + 젤리 확장 버튼.
  ///
  /// 가득 차면 새 곤충이 들어오지 않으므로(획득 차단) 상태를 눈에 띄게 보여준다.
  Widget _capacityBar(
    BuildContext context,
    WidgetRef ref,
    GameData data,
    AppLocalizations l,
    SaveGame save,
  ) {
    final cfg = data.petConfig;
    if (cfg == null) return const SizedBox.shrink();
    final used = save.storageUsed; // 표본(왕중왕전)은 칸 밖
    final cap = save.storageCapacity;
    final full = save.storageFull;
    final atMax = cap >= cfg.storageSlotsMax;
    // ⚠️ 확장은 살수록 비싸진다(2026-08-18). UI 가 정액을 보여주면 실제
    // 차감액과 어긋나 "가격이 다르다"가 된다.
    final expandCost = cfg.storageExpandCost(cap);

    return Container(
      color: const Color(0xFF15200D),
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        full
                            ? l.storageFullBanner
                            : l.storageCapacityLabel(used, cap),
                        style: TextStyle(
                          color: full
                              ? const Color(0xFFFF8A65)
                              : const Color(0xDDFFFFFF),
                          fontWeight: FontWeight.w800,
                          fontSize: 12.5,
                          height: 1.25,
                        ),
                      ),
                    ),
                    // 가득 찼을 때도 몇 칸인지 바로 보이게 — 안내 문구만 있으면
                    // "얼마나 늘려야 하나"를 알 수 없다.
                    // 평소엔 왼쪽 글에 이미 있다(두 번 보였다).
                    if (full) ...[
                      const SizedBox(width: 8),
                      Text(
                        l.storageCapacityCount(used, cap),
                        style: const TextStyle(
                          color: Color(0xFFFF8A65),
                          fontWeight: FontWeight.w900,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: cap <= 0 ? 0 : (used / cap).clamp(0.0, 1.0),
                    minHeight: 6,
                    backgroundColor: const Color(0x33FFFFFF),
                    valueColor: AlwaysStoppedAnimation(
                      full ? const Color(0xFFFF8A65) : _honey,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (atMax)
            Text(
              l.storageExpandMaxed,
              style: const TextStyle(color: Color(0x88FFFFFF), fontSize: 11.5),
            )
          else
            FilledButton.tonalIcon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF3E7D4F),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0x553E7D4F),
                disabledForegroundColor: const Color(0x99FFFFFF),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                minimumSize: const Size(0, 40),
              ),
              onPressed: () => _expandStorage(context, ref, l, cfg, cap),
              // 가로 아이콘+글씨는 폭이 모자라 글씨가 잘려 아이콘만 보였다.
              icon: const SizedBox.shrink(),
              label: Text(
                l.storageExpand(cfg.storageExpandAmount, expandCost),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 12.5,
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// 정리 도구 줄 — 왼쪽 **필터**(무엇을 받을지) / 오른쪽 **자동 합성·자동 분해**
  /// (이미 가진 것을 어떻게 정리할지). 셋 다 채집함 칸을 다루는 도구라
  /// 한 줄에 모으고, 성격만 좌우로 갈라 둔다.
  Widget _toolBar(
    BuildContext context,
    WidgetRef ref,
    GameData data,
    AppLocalizations l,
    SaveGame save,
  ) {
    final min = save.bugFilterMinGrade;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      child: Row(
        children: [
          // 이름이 길어져(종 희귀도) 좁은 폰·영어에서 오른쪽 버튼과 부딪히지 않게 남는 폭에 맞춰 줄인다.
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: _toolButton(
                  // 이 필터는 **종 희귀도**를 본다(개체 등급이 아니다 — 2026-10-14 사장님 확정 이름).
                  label: l.rarityFilterButton,
                  // 지금 기준을 버튼에 달아 둔다 — 열어보지 않아도 무엇을 받는지 보인다.
                  badge: _rarityChipLabel(l, min),
                  badgeColor: min == Grade.common
                      ? const Color(0x66FFFFFF)
                      : gradeColor(min),
                  asset: 'assets/images/ui/icon/filter_tile.webp',
                  fallbackIcon: Icons.filter_alt_outlined,
                  onTap: () => _showBugFilter(context, ref, l),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // 개체 등급이 켜지면 합성(같은 종 3마리 → +1)은 등급 올리기로 바뀐다 — 그 자리에 정수 보관함.
          // 정수를 먹이기에 흡수한 뒤(2026-11-09)엔 **옛 정수가 남은 유저에게만** 보인다 — 새 유저에겐 빈 보관함이 헷갈린다.
          // 추출(2026-11-14) 뒤엔 양분·정수 통 — 통이 비어 있으면 숨긴다(새 유저에겐 빈 보관함이 헷갈린다).
          if (essenceAbsorbed(data) &&
              !save.essence.values.any((v) => v > 0) &&
              !save.nutrients.values.any((v) => v > 0))
            const SizedBox.shrink()
          else if (individualGradeOn(data))
            _toolButton(
              label: l.igVaultButton,
              asset: 'assets/images/ui/icon/essence.webp',
              fallbackIcon: Icons.blur_on_rounded,
              onTap: () => showEssenceVault(context, ref, data),
            )
          else
            _toolButton(
              label: l.autoSynthTitle,
              asset: 'assets/images/ui/auto_synth.webp',
              fallbackIcon: Icons.auto_awesome_motion_outlined,
              onTap: () => _runAutoSynth(context, ref, data, l),
            ),
          const SizedBox(width: 8),
          _toolButton(
            label: l.autoReleaseTitle,
            asset: 'assets/images/ui/auto_release.webp',
            fallbackIcon: Icons.recycling_rounded,
            onTap: () => _runAutoRelease(context, ref, data, l),
          ),
        ],
      ),
    );
  }

  /// 도구 버튼 한 개. [asset] 이 있으면 그림, 없으면 [fallbackIcon] 으로 그린다.
  Widget _toolButton({
    required String label,
    required IconData fallbackIcon,
    required VoidCallback onTap,
    String? asset,
    String? badge,
    Color? badgeColor,
  }) {
    // 아이콘 그림은 **자체 타일 프레임**을 갖고 있다(art_prompts §4c).
    // 그 위에 버튼 배경까지 그리면 테두리가 두 겹이 되므로, 그림이 있는
    // 버튼은 배경을 지우고 그림을 키워 그림 자체가 버튼이 되게 한다.
    final hasArt = asset != null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: hasArt ? 4 : 10,
          vertical: hasArt ? 0 : 6,
        ),
        decoration: hasArt
            ? null
            : BoxDecoration(
                color: const Color(0x18FFFFFF),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0x33FFFFFF)),
              ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (asset != null)
              gameImage(
                asset,
                width: 30,
                height: 30,
                fallback: Icon(fallbackIcon, size: 17, color: _honey),
              )
            else
              Icon(fallbackIcon, size: 17, color: _honey),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xDDFFFFFF),
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (badge != null) ...[
              const SizedBox(width: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: (badgeColor ?? _honey).withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: badgeColor ?? _honey),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// 채집함 칸 늘리기(확인 → 결제) — 채집함 위 버튼과 부화기 창이 함께 쓴다.
  Future<void> _expandStorage(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l,
    PetConfig cfg,
    int cap,
  ) async {
    final cost = cfg.storageExpandCost(cap);
    // 확인부터 — 모자라면 확인 창이 상점 안내로 바뀐다.
    if (!await confirmJellySpend(
      context,
      title: l.storageExpandTitle,
      body: l.storageExpandConfirm(cost, cfg.storageExpandAmount),
      jelly: cost,
      actionLabel: l.jellyActExpand,
    )) {
      return;
    }
    if (!context.mounted) return;
    final ok = await ref.read(saveControllerProvider.notifier).expandStorage();
    if (ok && context.mounted) _snack(context, l.storageExpandedSnack);
  }

  /// 부화기가 쉬는 이유(2027-01-02 사장님) — 빈 칸이 있는데 넣을 알이 없을 때만. 기존 유저 셋 중 하나가 채집함이 가득 차
  /// 알을 못 받아 부화기를 놀리는데 화면은 "부화할 알이 없어요"뿐이었다. 정리할 곤충이 있으면 바로 아래 정리 버튼이 해결한다.
  Widget _incubatorIdle(
    BuildContext ctx,
    WidgetRef r,
    AppLocalizations l,
    PetConfig cfg,
    SaveGame save, {
    required bool canTidy,
  }) {
    final (text, action, onTap) = save.storageFull
        ? canTidy
              ? (l.incubatorIdleFullTidy, null, null)
              : save.storageCapacity < cfg.storageSlotsMax
              ? (
                  l.incubatorIdleFull,
                  l.storageExpandTitle,
                  () => _expandStorage(ctx, r, l, cfg, save.storageCapacity),
                )
              : (l.incubatorIdleFull, null, null)
        : save.bugFilterMinGrade != Grade.common
        ? (
            l.incubatorIdleFilter(_rarityChipLabel(l, save.bugFilterMinGrade)),
            l.incubatorIdleFilterBtn,
            () => _showBugFilter(ctx, r, l),
          )
        : (l.incubatorIdleNoEgg, null, null);
    return Container(
      key: const ValueKey('incubatorIdle'),
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0x33FF8A65),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0x66FF8A65)),
      ),
      child: Column(
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFFFCCBC),
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              height: 1.35,
            ),
          ),
          if (action != null)
            TextButton(
              onPressed: onTap,
              style: TextButton.styleFrom(foregroundColor: _honey),
              child: Text(action),
            ),
        ],
      ),
    );
  }

  /// 받을 **종 희귀도** 고르기 — 기준 미만 종은 채집함에 **안 들어오고 재료로 환산**된다(§2.1).
  /// 칸이 50~100개뿐이라 필터가 없으면 후반엔 일반 곤충이 칸을 채우고,
  /// 정작 쓸 개체가 드롭 차단에 걸린다.
  /// ⚠️ 비교 대상은 희귀도(1.0.22 곤충 희귀도 — 꺼져 있으면 종 희귀도)다 — 개체 등급과는 상관없다.
  Future<void> _showBugFilter(
    BuildContext ctx,
    WidgetRef ref,
    AppLocalizations l,
  ) => showGameDialog<void>(
    ctx,
    title: l.igFilterTitle,
    iconWidget: dialogIcon('filter'),
    content: Consumer(
      builder: (context, r, _) {
        final save = r.watch(saveControllerProvider).requireValue;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final g in Grade.values)
                  _gradeChip(
                    label: _rarityChipLabel(l, g),
                    color: gradeColor(g),
                    selected: save.bugFilterMinGrade == g,
                    onTap: () => r
                        .read(saveControllerProvider.notifier)
                        .setBugFilterMinGrade(g),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              save.bugFilterMinGrade == Grade.common
                  ? l.rarityFilterAll
                  : l.igFilterSnack(gradeLabel(l, save.bugFilterMinGrade)),
              style: const TextStyle(
                color: Color(0xCCFFFFFF),
                fontSize: 11.5,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l.rarityFilterHint,
              style: const TextStyle(
                color: Color(0x99FFFFFF),
                fontSize: 11,
                height: 1.35,
              ),
            ),
          ],
        );
      },
    ),
    actions: [gameDialogButton(l.actionClose, () => Navigator.pop(ctx))],
  );

  /// 받을 종 희귀도 칩 이름 — 일반 = 필터 없음(모든 종), 전설 = 그 종만, 나머지 = "~ 종 이상".
  String _rarityChipLabel(AppLocalizations l, Grade g) => switch (g) {
    Grade.common => l.rarityFilterAll,
    Grade.legendary => l.rarityFilterOnly(gradeLabel(l, g)),
    _ => l.rarityFilterAtLeast(gradeLabel(l, g)),
  };

  /// 등급 칩 하나(선택 표시 포함).
  Widget _gradeChip({
    required String label,
    required Color color,
    required bool selected,
    required VoidCallback onTap,
  }) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: selected
            ? color.withValues(alpha: 0.45)
            : const Color(0x18FFFFFF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: selected ? color : const Color(0x33FFFFFF)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : const Color(0x99FFFFFF),
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );

  /// 자동 합성 실행: 대상 조건을 고르고, **예상 결과를 보여준 뒤** 확인받는다.
  ///
  /// 곤충이 사라지는 동작이라 되돌릴 수 없다 — 무엇이 없어지는지 모르고
  /// 누르게 두면 안 된다.
  Future<void> _runAutoSynth(
    BuildContext ctx,
    WidgetRef ref,
    GameData data,
    AppLocalizations l,
  ) async {
    final ctrl = ref.read(saveControllerProvider.notifier);
    final fodder = data.petConfig?.synthFodder ?? 3;
    final ok = await showGameDialog<bool>(
      ctx,
      title: l.autoSynthTitle,
      iconWidget: dialogAsset('assets/images/ui/auto_synth.webp'),
      content: _cleanupPanel(
        ctx: ctx,
        data: data,
        l: l,
        filterProvider: autoSynthFilterProvider,
        hint: l.autoSynthHint(fodder),
        preview: (f) async {
          final p = await ctrl.autoSynthesize(dryRun: true, filter: f);
          // 아직 실행 전이므로 **예정형**으로 적는다 — 완료 문구를 그대로 쓰면
          // 이미 합성된 줄 알고 창을 닫는다.
          return (
            summary: p.fused == 0 ? null : l.autoSynthPreview(p.fused, p.used),
            consumed: p.consumed,
          );
        },
      ),
      actions: [
        gameDialogButton(l.actionClose, () => Navigator.pop(ctx, false)),
        gameDialogButton(l.autoSynthRun, () => Navigator.pop(ctx, true)),
      ],
    );
    if (ok != true) return;
    final done = await ctrl.autoSynthesize(
      filter: ref.read(autoSynthFilterProvider),
    );
    if (!ctx.mounted) return;
    _snack(
      ctx,
      done.fused == 0
          ? l.autoSynthNone
          : l.autoSynthDone(done.fused, done.used),
    );
  }

  /// 자동 분해 실행 — 조건에 맞는 곤충을 한 번에 재료로 바꾼다.
  ///
  /// ⚠️ 젤리는 나오지 않는다(§2.6, 자동으로 굴러가는 통로에 젤리 금지).
  /// 4성↑ 을 대상에 넣으면 손해라, 그 사실을 패널에 적어 둔다.
  Future<void> _runAutoRelease(
    BuildContext ctx,
    WidgetRef ref,
    GameData data,
    AppLocalizations l,
  ) async {
    final ctrl = ref.read(saveControllerProvider.notifier);
    final gradeOn = individualGradeOn(data);
    // 개체 등급이 켜지면 같은 대상을 **정수로** 바꾸는 버튼이 하나 더 붙는다(분해 = 재료, 정수 = 등급 올리기).
    final ok = await showGameDialog<Object>(
      ctx,
      title: l.autoReleaseTitle,
      iconWidget: dialogAsset('assets/images/ui/auto_release.webp'),
      content: _cleanupPanel(
        ctx: ctx,
        data: data,
        l: l,
        filterProvider: autoReleaseFilterProvider,
        hint: l.autoReleaseHint,
        preview: (f) async {
          final p = await ctrl.autoRelease(dryRun: true, filter: f);
          return (
            summary: p.released == 0
                ? null
                : l.autoReleasePreview(p.released, p.materials),
            consumed: p.consumed,
          );
        },
      ),
      actions: [
        gameDialogButton(l.actionClose, () => Navigator.pop(ctx, false)),
        if (gradeOn && !essenceAbsorbed(data))
          gameDialogButton(
            l.igBulkEssence,
            () => Navigator.pop(ctx, 'essence'),
            primary: false,
          ),
        gameDialogButton(l.autoReleaseRun, () => Navigator.pop(ctx, true)),
      ],
    );
    if (ok == 'essence') {
      final p = await ctrl.autoRelease(
        dryRun: true,
        filter: ref.read(autoReleaseFilterProvider),
      );
      if (!ctx.mounted) return;
      await convertBulkToEssence(ctx, ref, data, p.consumed);
      return;
    }
    if (ok != true) return;
    final done = await ctrl.autoRelease(
      filter: ref.read(autoReleaseFilterProvider),
    );
    if (!ctx.mounted) return;
    if (done.released == 0) {
      _snack(ctx, l.autoReleaseNone);
      return;
    }
    // 받은 재료를 아이콘과 함께 — 닫기를 눌러야 닫힌다(2026-11-12 사장님, 한 마리 분해와 같은 창).
    await showRewardPopup(
      ctx,
      title: l.autoReleaseTitle,
      subtitle: l.autoReleaseDoneCount(done.released),
      iconWidget: dialogAsset('assets/images/ui/auto_release.webp'),
      materials: done.byKind,
    );
  }

  /// 자동 합성·자동 분해가 함께 쓰는 패널 — 대상 조건 + **사라지는 것 미리보기**.
  ///
  /// 조건을 바꿀 때마다 다시 계산한다. 총 마리 수만 보여주면 "몇 마리"는 알아도
  /// "무엇이" 없어지는지는 모른다 — 그래서 종 이름까지 적는다.
  Widget _cleanupPanel({
    required BuildContext ctx,
    required GameData data,
    required AppLocalizations l,
    required BugAutoFilterProvider filterProvider,
    required String hint,
    required Future<({String? summary, List<String> consumed})> Function(
      BugAutoFilter filter,
    )
    preview,
  }) => Consumer(
    builder: (context, r, _) {
      final filter = r.watch(filterProvider);
      final save = r.watch(saveControllerProvider).requireValue;
      final locale = Localizations.localeOf(context).languageCode;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            hint,
            style: const TextStyle(
              color: Color(0xDDFFFFFF),
              fontSize: 12.5,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            individualGradeOn(data) ? l.igAutoFilterRarity : l.autoFilterGrades,
            style: const TextStyle(
              color: _honey,
              fontSize: 11.5,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final g in Grade.values)
                _gradeChip(
                  label: gradeLabel(l, g),
                  color: gradeColor(g),
                  selected: filter.grades.contains(g),
                  onTap: () =>
                      r.read(filterProvider.notifier).set(filter.toggled(g)),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            individualGradeOn(data)
                ? l.igAutoFilterGrade(
                    gradeLabel(l, gradeOfPotential(filter.maxPotential)),
                  )
                : l.autoFilterPotential(filter.maxPotential),
            style: const TextStyle(
              color: _honey,
              fontSize: 11.5,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            children: [
              for (var p = 1; p <= 5; p++)
                _gradeChip(
                  label: individualGradeOn(data)
                      ? gradeLabel(l, gradeOfPotential(p))
                      : '$p★',
                  color: individualGradeOn(data)
                      ? gradeColor(gradeOfPotential(p))
                      : _honey,
                  selected: filter.maxPotential == p,
                  onTap: () => r
                      .read(filterProvider.notifier)
                      .set(filter.copyWith(maxPotential: p)),
                ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: Color(0x22FFFFFF)),
          ),
          if (filter.grades.isEmpty)
            Text(
              l.autoFilterEmpty,
              style: const TextStyle(color: Color(0xFFFF8A65), fontSize: 12),
            )
          else
            FutureBuilder<({String? summary, List<String> consumed})>(
              // 키를 두지 않는다 — 필터가 바뀌면 future 가 새로 와서 다시 계산하고, 그동안은 **이전 결과를 그대로** 보인다.
              // 키를 바꾸던 시절엔 누를 때마다 로딩 동그라미(높이 40)로 접혔다 펴져 창이 반짝였다(2026-11-12 사장님).
              future: preview(filter),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const SizedBox(
                    height: 40,
                    child: Center(
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  );
                }
                final res = snap.data!;
                if (res.summary == null) {
                  return Text(
                    l.autoReleaseNone,
                    style: const TextStyle(
                      color: Color(0x99FFFFFF),
                      fontSize: 12,
                    ),
                  );
                }
                // 사라지는 개체를 종별로 묶어 이름과 마리 수로 보여준다.
                final byId = {for (final b in save.bugs) b.id: b};
                final counts = <String, int>{};
                for (final id in res.consumed) {
                  final sp = byId[id]?.speciesId;
                  if (sp == null) continue;
                  counts[sp] = (counts[sp] ?? 0) + 1;
                }
                final lines = counts.entries.toList()
                  ..sort((a, b) => b.value.compareTo(a.value));
                const shown = 5;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      res.summary!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l.autoPreviewTitle,
                      style: const TextStyle(
                        color: Color(0x99FFFFFF),
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 4),
                    for (final e in lines.take(shown))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Text(
                          l.autoPreviewLine(
                            data.speciesById[e.key]?.name.resolve(locale) ??
                                e.key,
                            e.value,
                          ),
                          style: const TextStyle(
                            color: Color(0xDDFFFFFF),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    if (lines.length > shown)
                      Text(
                        l.autoPreviewMore(lines.length - shown),
                        style: const TextStyle(
                          color: Color(0x99FFFFFF),
                          fontSize: 11.5,
                        ),
                      ),
                  ],
                );
              },
            ),
        ],
      );
    },
  );

  /// 브리딩 진입 바(슬롯 수·완료 알림 점).
  Widget _breedingBar(
    BuildContext context,
    WidgetRef ref,
    GameData data,
    AppLocalizations l,
    SaveGame save,
  ) {
    if (data.petConfig == null) return const SizedBox.shrink();
    final used = save.breeding.length;
    final cap = save.breedingCapacity;
    return SizedBox(
      height: 42,
      child: FilledButton(
        onPressed: () => _showBreeding(context, ref, data),
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF7E57C2),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        // 반 폭이라 글자가 넘치면 줄인다(자르지 않는다).
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              gameImage(
                'assets/images/ui/icon/breeding.webp',
                width: 20,
                height: 20,
                fallback: const Text('🧬', style: TextStyle(fontSize: 16)),
              ),
              const SizedBox(width: 6),
              Text(
                l.breedingTitle,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0x33000000),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  l.breedingSlotsLabel(used, cap),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              // 산란 끝 · 또는 빈 칸에 넣을 암수가 있음(2026-10-19 — 빈 칸도 손해다).
              if (ref.watch(redDotsProvider).breeding) ...[
                const SizedBox(width: 6),
                const RedDot(size: 9),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// 채집함 하단(탭바 바로 위) 부화기 진입 버튼. 부화 완료 있으면 알림 점.
  /// 특정 성별의 성충 목록(브리딩 후보).
  List<IndividualBug> _adultsBySex(
    SaveGame save,
    GameData data,
    DateTime now,
    Sex sex,
  ) {
    final cfg = data.petConfig;
    final list = save.bugs.where((b) {
      if (b.sex != sex) return false;
      // 표본(왕중왕전)은 짝짓기에 못 쓴다.
      if (save.retiredBugs.contains(b.id)) return false;
      final st = cfg == null
          ? b.stage
          : effectiveStage(b.stage, b.stageSince, now, cfg);
      return st == LifeStage.adult;
    }).toList();
    // 좋은 개체가 위로 오게 정렬한다 — 목록이 길어지면 등급이 섞여 있는 것만으로
    // 짝을 고르는 게 일이 된다. 쿨다운 중인 개체는 지금 못 쓰므로 맨 뒤로.
    list.sort((a, b) {
      final ac = save.breedOnCooldown(a.id, now) ? 1 : 0;
      final bc = save.breedOnCooldown(b.id, now) ? 1 : 0;
      if (ac != bc) return ac - bc;
      // 켜지면 개체 등급 → 종 희귀도, 꺼지면 종 등급 → 포텐셜(`bugGradeSortKey`).
      final g = bugGradeSortKey(data, b).compareTo(bugGradeSortKey(data, a));
      if (g != 0) return g;
      return b.sizeMm.compareTo(a.sizeMm);
    });
    return list;
  }

  /// 브리딩 시트: 진행 슬롯(산란중/수령) + 슬롯 확장 + 새 브리딩(짝 선택).
  void _showBreeding(BuildContext context, WidgetRef ref, GameData data) {
    final cfg = data.petConfig;
    if (cfg == null) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      backgroundColor: const Color(0xF2141F0E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Consumer(
          builder: (ctx, r, _) {
            final l = AppLocalizations.of(ctx);
            final save = r.watch(saveControllerProvider).requireValue;
            final now = r.read(clockProvider).now().toUtc();
            final locale = Localizations.localeOf(ctx).languageCode;
            final slots = [...save.breeding]
              ..sort((a, b) => a.endsAt.compareTo(b.endsAt));
            final canAdd = save.breeding.length < save.breedingCapacity;
            final canExpand = save.breedingCapacity < cfg.breedingSlotsMax;
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      gameImage(
                        'assets/images/ui/icon/breeding.webp',
                        width: 26,
                        height: 26,
                        fallback: const Text(
                          '🧬',
                          style: TextStyle(fontSize: 20),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l.breedingTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 17,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        l.breedingSlotsLabel(
                          save.breeding.length,
                          save.breedingCapacity,
                        ),
                        style: const TextStyle(
                          color: _honey,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                      const SheetCloseButton(),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const BreedOrderCard(),
                  for (final slot in slots) ...[
                    _breedRow(ctx, r, cfg, data, slot, now, locale),
                    const SizedBox(height: 8),
                  ],
                  if (canAdd)
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _breedPickPair(ctx, r, data),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: Text(l.breedingNew),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFCBB6F0),
                          side: const BorderSide(color: Color(0x557E57C2)),
                          minimumSize: const Size(0, 44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  if (canExpand) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () async {
                          final cost = cfg.breedingExpandCost(
                            save.breedingCapacity,
                          );
                          if (!await confirmJellySpend(
                            ctx,
                            title: l.breedingExpandTitle,
                            body: l.slotExpandConfirm(cost),
                            jelly: cost,
                            actionLabel: l.jellyActExpand,
                          )) {
                            return;
                          }
                          if (!ctx.mounted) return;
                          final ok = await r
                              .read(saveControllerProvider.notifier)
                              .expandBreedingSlots();
                          // 다른 확장과 같이 끝났다고 알려 준다(출시 전 점검).
                          if (ok && ctx.mounted) {
                            _snack(ctx, l.breedingExpandedSnack);
                          }
                        },
                        icon: const Icon(Icons.add_box_rounded, size: 18),
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(l.breedingExpandTitle),
                            const SizedBox(width: 8),
                            jellyIcon(size: 14),
                            const SizedBox(width: 3),
                            Text(
                              '${cfg.breedingExpandCost(save.breedingCapacity)}',
                            ),
                          ],
                        ),
                        style: _pillStyle(const Color(0xFF7E57C2)),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _breedRow(
    BuildContext ctx,
    WidgetRef r,
    PetConfig cfg,
    GameData data,
    BreedingSlot slot,
    DateTime now,
    String locale,
  ) {
    final l = AppLocalizations.of(ctx);
    final sp = data.speciesById[slot.speciesId];
    if (sp == null) return const SizedBox.shrink();
    final ready = !now.isBefore(slot.endsAt);
    final remaining = slot.endsAt.difference(now);
    final total = researchScaledSeconds(
      data.iapConfig?.skinnedBreedSeconds(
            cfg.breedingDuration(slot.motherRarity ?? sp.grade),
            save.ownedSkins,
            sp.id,
          ) ??
          cfg.breedingDuration(slot.motherRarity ?? sp.grade),
      data.researchFxOf(save),
      ResearchEffect.breedTime,
    );
    final fill = ready
        ? 1.0
        : (total > 0 ? (1 - remaining.inSeconds / total).clamp(0.0, 1.0) : 1.0);
    final saveNow = r.watch(saveControllerProvider).requireValue;
    // 처음 써 보는 즉시 산란은 무료(2026-11-12).
    final jelly = firstFreeCost(saveNow, 'breed', cfg.breedingJelly(remaining));
    final storageFull = saveNow.storageFull;
    return _sectionBox(
      child: Row(
        children: [
          bugStageImage(
            sp.id,
            LifeStage.adult,
            size: 34,
            fallback: bugAvatar(sp, size: 30),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        sp.name.resolve(locale),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _rowTitle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    gameImage(
                      'assets/images/ui/icon/breeding.webp',
                      width: 18,
                      height: 18,
                      fallback: const Text('🧬🥚', style: _rowTitle),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: fill,
                    minHeight: 6,
                    backgroundColor: const Color(0x33000000),
                    valueColor: const AlwaysStoppedAnimation(Color(0xFF7E57C2)),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  ready ? l.breedingInProgress : _remainLabel(l, remaining),
                  style: _rowSub,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ready
              ? FilledButton(
                  onPressed: () async {
                    // 채집함이 가득 차면 수령이 거부된다 — 이유를 알려준다.
                    if (storageFull) {
                      AudioService.instance.sfxError();
                      return _snack(ctx, l.storageFullSnack);
                    }
                    final ok = await r
                        .read(saveControllerProvider.notifier)
                        .collectBreeding(slot.id);
                    if (!ok) return;
                    AudioService.instance.sfxBreed();
                    if (ctx.mounted) _snack(ctx, l.breedingGotEgg);
                  },
                  style: _pillStyle(const Color(0xFF3E7D4F)),
                  child: _pillText(l.incubatorCollect),
                )
              : FilledButton(
                  onPressed: () async {
                    // 채집함이 가득이면 젤리를 묻기 전에 막는다 — 확인받고 거절하면 헛걸음이다.
                    if (storageFull) {
                      AudioService.instance.sfxError();
                      return _snack(ctx, l.storageFullSnack);
                    }
                    if (!await confirmJellySpend(
                      ctx,
                      title: l.breedingInstantTitle,
                      body: l.breedingInstantConfirm(jelly),
                      jelly: jelly,
                    )) {
                      return;
                    }
                    if (!ctx.mounted) return;
                    final ok = await r
                        .read(saveControllerProvider.notifier)
                        .collectBreeding(slot.id, viaJelly: true);
                    if (!ok) return;
                    AudioService.instance.sfxBreed();
                    if (ctx.mounted) _snack(ctx, l.breedingGotEgg);
                  },
                  style: _pillStyle(const Color(0xFF7E57C2)),
                  child: jelly == 0
                      ? _pillText(l.firstFreeInstant)
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            jellyIcon(size: 13),
                            const SizedBox(width: 3),
                            Text('$jelly'),
                          ],
                        ),
                ),
        ],
      ),
    );
  }

  /// 짝 선택 시트(단일): 엄마(♀) 선택 → 같은 종 아빠(♂) 선택 → 산란 시작.
  void _breedPickPair(BuildContext context, WidgetRef ref, GameData data) {
    IndividualBug? mother;
    showModalBottomSheet<void>(
      context: context,
      // 기본 높이 제한(화면 9/16)에 그리드가 걸려 RenderFlex 오버플로우가 나던
      // 문제 방지 — 시트가 내용 높이만큼 커지도록 한다.
      isScrollControlled: true,
      // 꽉 차면 머리 줄의 닫기(X)가 아이폰 노치 밑으로 숨지 않게(안쪽 SafeArea 는 위쪽을 못 지킨다 — 시트가 지운다).
      useSafeArea: true,
      backgroundColor: const Color(0xF2141F0E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Consumer(
          builder: (ctx, r, _) => StatefulBuilder(
            builder: (ctx, setSheet) {
              final l = AppLocalizations.of(ctx);
              final save = r.watch(saveControllerProvider).requireValue;
              final now = r.read(clockProvider).now().toUtc();
              final locale = Localizations.localeOf(ctx).languageCode;
              final picking = mother == null;
              final list = picking
                  ? _adultsBySex(save, data, now, Sex.female)
                  : _adultsBySex(
                      save,
                      data,
                      now,
                      Sex.male,
                    ).where((b) => b.speciesId == mother!.speciesId).toList();
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  // stretch: 타일 Wrap 영역이 전체 너비를 차지해야 가운데 정렬이 작동.
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        if (!picking)
                          GestureDetector(
                            onTap: () => setSheet(() => mother = null),
                            child: const Padding(
                              padding: EdgeInsets.only(right: 8),
                              child: Icon(
                                Icons.arrow_back_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        Expanded(
                          child: Text(
                            picking
                                ? l.breedingPickMother
                                : l.breedingPickFather,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        const SheetCloseButton(),
                      ],
                    ),
                    const SizedBox(height: 4),
                    // 무엇이 상속되는지 여기서 말하지 않으면, 짝짓기가 그냥
                    // "알 뽑기"로 보인다 — 개편의 요점이 안 전달된다.
                    Text(
                      l.breedInheritHint,
                      style: const TextStyle(
                        color: Color(0x99FFFFFF),
                        fontSize: 11,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (list.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Text(
                          picking ? l.breedingNoFemales : l.breedingNoMate,
                          style: const TextStyle(color: Color(0x99FFFFFF)),
                        ),
                      )
                    else
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 380),
                        child: GridView.builder(
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 8,
                                childAspectRatio: 0.82,
                              ),
                          itemCount: list.length,
                          itemBuilder: (c, i) {
                            final b = list[i];
                            final until = save.breedCooldowns[b.id];
                            return _breedPickTile(
                              ctx,
                              data,
                              locale,
                              b,
                              cooldown: until == null || !now.isBefore(until)
                                  ? null
                                  : until.difference(now),
                              () async {
                                // 상세를 보여 주고 짝짓기를 확인받는다(2026-09-29 사장님 요청).
                                final go = await _confirmBug(
                                  ctx,
                                  data,
                                  locale,
                                  b,
                                  LifeStage.adult,
                                  confirm: l.breedingConfirm,
                                  preview: picking
                                      ? null
                                      : _childOdds(l, data, save, mother!, b),
                                  extra: picking
                                      ? null
                                      : l.breedingTimeInfo(
                                          remainLabel(
                                            l,
                                            Duration(
                                              // 산란 시간은 **어미** 희귀도 + 스킨 단축(시작할 때 `startBreeding` 과 같은 값).
                                              // 예전엔 지금 고르는 곤충(아빠)의 희귀도로 보여 줘 일반 아빠 + 전설 엄마가
                                              // "1시간"이라더니 35시간이 됐다(2026-11-27 채팅 제보).
                                              seconds: researchScaledSeconds(
                                                _breedPreviewSeconds(
                                                  data,
                                                  save,
                                                  mother ?? b,
                                                ),
                                                data.researchFxOf(save),
                                                ResearchEffect.breedTime,
                                              ),
                                            ),
                                          ),
                                        ),
                                );
                                if (!go) return;
                                if (picking) {
                                  setSheet(() => mother = b);
                                } else {
                                  final seed = math.Random().nextInt(1 << 31);
                                  final ok = await r
                                      .read(saveControllerProvider.notifier)
                                      .startBreeding(mother!.id, b.id, seed);
                                  if (ctx.mounted && ok) Navigator.pop(ctx);
                                }
                              },
                            );
                          },
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _breedPickTile(
    BuildContext ctx,
    GameData data,
    String locale,
    IndividualBug bug,
    VoidCallback onTap, {
    Duration? cooldown,
  }) {
    final sp = data.species(bug.speciesId);
    final waiting = cooldown != null && cooldown > Duration.zero;
    return GestureDetector(
      // 쿨다운 중이면 눌러도 실패하므로 아예 막고, 왜 못 쓰는지 보여준다.
      onTap: waiting ? null : onTap,
      child: Opacity(
        opacity: waiting ? 0.45 : 1,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0x22000000),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: gradeColor(
                shownGrade(data, bug, sp),
              ).withValues(alpha: 0.7),
              width: 1.4,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              // 쿨다운 표시는 **그림 위에 겹친다.** 줄을 하나 더 쌓으면
              // 타일 비율(0.82)이 고정이라 세로가 넘친다(실측 10px).
              Stack(
                alignment: Alignment.bottomCenter,
                clipBehavior: Clip.none,
                children: [
                  bugStageImage(
                    bug.speciesId,
                    LifeStage.adult,
                    sex: bug.sex,
                    size: 60,
                    fallback: bugAvatar(sp, size: 50),
                  ),
                  // 켜지면 아래 줄 이름표가 이미 개체 등급이다(두 번 보이지 않게).
                  if (!individualGradeOn(data))
                    Positioned(
                      left: -6,
                      top: -4,
                      child: _eggBadge(
                        gradeLabel(
                          AppLocalizations.of(ctx),
                          shownGrade(data, bug, sp),
                        ),
                        gradeColor(shownGrade(data, bug, sp)),
                      ),
                    ),
                  if (waiting)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xCC1A1005),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0x88FFB0A0)),
                      ),
                      child: Text(
                        AppLocalizations.of(ctx).breedCooldownLeft(
                          remainLabel(AppLocalizations.of(ctx), cooldown),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFFFB0A0),
                          fontSize: 9.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              fitWord(
                sp.name.resolve(locale),
                maxLines: 2,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  sexArt(bug.sex, size: 12),
                  const SizedBox(width: 3),
                  _potentialMark(ctx, data, bug.potential, 9),
                ],
              ),
              // 오행·특성은 이제 **상속되는 값**이라(§2.5) 짝을 고르는 기준이다.
              // 여기 안 보이면 보관함을 오가며 확인해야 해서 계통 육성이 안 된다.
              const SizedBox(height: 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  elementIcon(bug.element, size: 12),
                  // 특성은 **이름으로**(2026-10-22 사장님 — 12px 아이콘은 "강인"인지 읽히지 않았다).
                  // 채집함 칸과 같은 이름표. 칸 폭이 좁은 언어(영·일)는 줄이기만 한다(높이는 그대로).
                  if (!bug.trait.isNone) ...[
                    const SizedBox(width: 3),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: _eggBadge(
                          traitLabel(AppLocalizations.of(ctx), bug.trait),
                          traitColor(bug.trait),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _incubatorBar(
    BuildContext context,
    WidgetRef ref,
    GameData data,
    AppLocalizations l,
    SaveGame save,
  ) {
    if (data.petConfig == null) return const SizedBox.shrink();
    final used = save.incubating.length;
    final cap = save.incubatorCapacity;
    return SizedBox(
      height: 42,
      child: FilledButton(
        onPressed: () => _showIncubator(context, ref, data),
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF2E6DA4),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              gameImage(
                'assets/images/ui/icon/incubator.webp',
                width: 20,
                height: 20,
                fallback: const Text('🥚', style: TextStyle(fontSize: 16)),
              ),
              const SizedBox(width: 6),
              Text(
                l.incubatorTitle,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0x33000000),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  l.incubatorSlots(used, cap),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              // 부화 끝 · 또는 빈 칸에 넣을 알이 있음(2026-10-19).
              if (ref.watch(redDotsProvider).incubator) ...[
                const SizedBox(width: 6),
                const RedDot(size: 9),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// 부화기 전용 시트: 슬롯(부화 중/빈) + 확장 + 대기 알 넣기.
  void _showIncubator(BuildContext context, WidgetRef ref, GameData data) {
    final cfg = data.petConfig;
    if (cfg == null) return;
    showModalBottomSheet<void>(
      context: context,
      // 자동 부화 줄(새로 부화 · 정리 · 순서)이 늘어 작은 폰에서 넘친다 — 내용 높이만큼 열고 넘치면 스크롤.
      isScrollControlled: true,
      backgroundColor: const Color(0xF2141F0E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Consumer(
          builder: (ctx, r, _) {
            final l = AppLocalizations.of(ctx);
            final save = r.watch(saveControllerProvider).requireValue;
            final now = r.read(clockProvider).now().toUtc();
            final locale = Localizations.localeOf(ctx).languageCode;
            final used = save.incubating.length;
            final cap = save.incubatorCapacity;
            final incing = save.incubating.entries.toList()
              ..sort((a, b) => a.value.compareTo(b.value));
            final tidyAll = hatchTidy(
              save,
              cfg,
              data.speciesById,
              from: {for (final b in save.bugs) b.id},
            );

            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        gameImage(
                          'assets/images/ui/icon/incubator.webp',
                          width: 26,
                          height: 26,
                          fallback: const Text(
                            '🥚',
                            style: TextStyle(fontSize: 20),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l.incubatorTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 17,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          l.incubatorSlots(used, cap),
                          style: const TextStyle(
                            color: _honey,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                        const SheetCloseButton(),
                      ],
                    ),
                    const SizedBox(height: 18),
                    // 캡슐 슬롯(확장 전엔 1개만 열림).
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (var i = 0; i < cfg.incubatorSlotsMax; i++)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                              ),
                              child: _capsule(
                                ctx,
                                r,
                                data,
                                cfg,
                                save,
                                l,
                                locale,
                                now,
                                slotIndex: i,
                                occupant: (i < cap && i < incing.length)
                                    ? incing[i]
                                    : null,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (used < cap &&
                        _waitingEggs(data, cfg, save, now).isEmpty)
                      _incubatorIdle(
                        ctx,
                        r,
                        l,
                        cfg,
                        save,
                        canTidy: tidyAll.isOk,
                      ),
                    const SizedBox(height: 14),
                    // 자동 부화 켜기·끄기(2026-12-26 사장님) — 끄면 예전처럼 손으로 넣고 꺼낸다(부화할 알을 직접 고른다).
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          l.hatchAutoSwitch,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Switch(
                          key: const ValueKey('hatchAutoSwitch'),
                          value: !save.hatchManual,
                          onChanged: (v) => r
                              .read(saveControllerProvider.notifier)
                              .setHatchManual(!v),
                        ),
                      ],
                    ),
                    if (save.hatchManual) ...[
                      // 완료가 2개 이상이면 한 번에 — 캡슐을 하나씩 두드리게 하는 건
                      // 확장 슬롯을 팔아 놓고 그만큼 손가락 노동을 파는 셈이다.
                      Builder(
                        builder: (_) {
                          final now2 = r.read(clockProvider).now().toUtc();
                          final doneIds = [
                            for (final e in incing)
                              if (!now2.isBefore(e.value)) e.key,
                          ];
                          if (doneIds.length < 2) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Center(
                              child: FilledButton.icon(
                                onPressed: () async {
                                  final got = <String>[];
                                  for (final id in doneIds) {
                                    if (await r
                                        .read(saveControllerProvider.notifier)
                                        .collectIncubated(id)) {
                                      got.add(id);
                                    }
                                  }
                                  if (got.isEmpty) return;
                                  AudioService.instance.sfxHatch();
                                  if (ctx.mounted) {
                                    _snack(
                                      ctx,
                                      l.incubatorCollectAllDone(got.length),
                                    );
                                    // 부화 공개 연출(2026-10-14) — 차례로, 모두 건너뛰기 가능.
                                    await showHatchReveal(ctx, r, got);
                                  }
                                },
                                icon: gameIcon(
                                  'hatch_collect',
                                  size: 20,
                                  fallback: Icons.done_all_rounded,
                                  color: Colors.white,
                                ),
                                label: Text(
                                  l.incubatorCollectAll(doneIds.length),
                                ),
                                style: FilledButton.styleFrom(
                                  backgroundColor: _honey,
                                  foregroundColor: kHoneyInk,
                                  textStyle: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      // 빈 칸이 있고 기다리는 알이 있으면 좋은 알부터 한 번에(1.0.22 출시 점검 — 칸마다 눌러 고르고 확인했다).
                      Builder(
                        builder: (_) {
                          final now2 = r.read(clockProvider).now().toUtc();
                          final free = cap - used;
                          if (free <= 0) return const SizedBox.shrink();
                          final waiting = _waitingEggs(data, cfg, save, now2);
                          if (waiting.isEmpty) return const SizedBox.shrink();
                          final n = math.min(free, waiting.length);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Center(
                              child: FilledButton.icon(
                                key: const ValueKey('incubatorAutoPlace'),
                                onPressed: () async {
                                  final ctrl = r.read(
                                    saveControllerProvider.notifier,
                                  );
                                  var placed = 0;
                                  for (final b in waiting.take(n)) {
                                    if (await ctrl.placeInIncubator(b.id)) {
                                      placed++;
                                    }
                                  }
                                  if (placed > 0 && ctx.mounted) {
                                    _snack(
                                      ctx,
                                      l.incubatorAutoPlaced('$placed'),
                                    );
                                  }
                                },
                                icon: gameIcon(
                                  'egg_place',
                                  size: 20,
                                  fallback: Icons.egg_rounded,
                                  color: Colors.white,
                                ),
                                label: Text(l.incubatorAutoPlace('$n')),
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFF2E6DA4),
                                  textStyle: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                    // 자동 부화(2026-12-26) — 넣기·꺼내기는 스스로 한다. 여기서는 새로 부화한 곤충을 보고 순서를 고른다.
                    if (save.hatchNew.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Center(
                          child: FilledButton.icon(
                            key: const ValueKey('hatchNewView'),
                            onPressed: () async {
                              final ids = [...save.hatchNew];
                              final ctrl = r.read(
                                saveControllerProvider.notifier,
                              );
                              AudioService.instance.sfxHatch();
                              await showHatchReveal(ctx, r, ids);
                              // 다 본 뒤 정리할 것이 있으면 바로 묻는다 — 목록을 먼저 비우면 정리할 수 없다.
                              if (ctx.mounted) {
                                final now = r
                                    .read(saveControllerProvider)
                                    .value;
                                final plan = now == null
                                    ? null
                                    : hatchTidy(now, cfg, data.speciesById);
                                // 연결이 끊겨 정리하지 못했으면 목록을 남겨 다시 정리할 수 있게.
                                if (plan != null &&
                                    plan.isOk &&
                                    !await _tidyHatched(
                                      ctx,
                                      r,
                                      l,
                                      data,
                                      plan,
                                    )) {
                                  return;
                                }
                              }
                              await ctrl.clearHatchNew(ids);
                            },
                            icon: gameIcon(
                              'hatch_collect',
                              size: 20,
                              fallback: Icons.done_all_rounded,
                              color: Colors.white,
                            ),
                            label: Text(
                              l.hatchNewView('${save.hatchNew.length}'),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: _honey,
                              foregroundColor: kHoneyInk,
                              textStyle: const TextStyle(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ),
                    // 한 번에 정리 — 한 마리씩 먹이던 일을 한 번에(같은 종 가장 귀한 곤충에게). 정리할 것이 있을 때만.
                    // 전부터 쌓인 곤충도 함께(2027-01-02) — 사라질 곤충은 확인 창이 보여 준다.
                    if (tidyAll.isOk)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Center(
                          child: FilledButton.icon(
                            key: const ValueKey('hatchTidy'),
                            onPressed: () =>
                                _tidyHatched(ctx, r, l, data, tidyAll),
                            icon: gameIcon('extract', size: 20),
                            label: Text(
                              l.hatchTidyBtn('${tidyAll.extra['fed']}'),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF2E6DA4),
                              textStyle: const TextStyle(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ),
                    // 자동 정리 — 곤충학자 패스 혜택(깜짝선물 자동 수령과 같은 결). 패스가 없으면 패스 구매 창(누른 때만).
                    // 자동 부화를 껐으면 숨긴다 — 손으로 받은 곤충은 받을 때 바로 보여 줘서 정리할 목록이 없다.
                    if (!save.hatchManual)
                      Builder(
                        builder: (_) {
                          final pass = save.passActive(now);
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  '${l.hatchTidyAuto} · ${l.hatchTidyAutoSub}',
                                  maxLines: 2,
                                  style: const TextStyle(
                                    color: Color(0xCCFFFFFF),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Switch(
                                key: const ValueKey('hatchTidyAuto'),
                                value: pass && save.hatchTidyAuto,
                                onChanged: (v) {
                                  if (!pass) {
                                    // 사장님 확정(2026-12-26) — 패스가 없으면 그 자리에서 살 수 있게 창을 띄운다(유저가 누른 때만).
                                    showGameDialog<void>(
                                      ctx,
                                      title: l.hatchTidyAuto,
                                      iconWidget: gameIcon(
                                        'extract',
                                        size: 40,
                                        fallback: Icons.auto_awesome_rounded,
                                      ),
                                      content: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            l.hatchTidyAutoPassBody,
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 13,
                                              height: 1.4,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          const StoreHintLine(
                                            productId: 'idle_pass',
                                          ),
                                        ],
                                      ),
                                      actions: [
                                        gameDialogButton(
                                          l.actionClose,
                                          () => Navigator.of(
                                            ctx,
                                            rootNavigator: true,
                                          ).pop(),
                                          primary: false,
                                        ),
                                      ],
                                    );
                                    return;
                                  }
                                  r
                                      .read(saveControllerProvider.notifier)
                                      .setHatchTidyAuto(v);
                                },
                              ),
                            ],
                          );
                        },
                      ),
                    if (!save.hatchManual)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              l.hatchOrderLabel,
                              style: const TextStyle(
                                color: Color(0xCCFFFFFF),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            for (final rare in const [false, true]) ...[
                              const SizedBox(width: 6),
                              // ChoiceChip 은 어두운 창에서 흰 알약으로 떠서 쓰지 않는다.
                              InkWell(
                                key: ValueKey('hatchOrder$rare'),
                                onTap: () => r
                                    .read(saveControllerProvider.notifier)
                                    .setHatchRare(rare),
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: save.hatchRare == rare
                                        ? kHoney
                                        : const Color(0x22FFFFFF),
                                    border: Border.all(
                                      color: save.hatchRare == rare
                                          ? Colors.transparent
                                          : const Color(0x33FFFFFF),
                                    ),
                                  ),
                                  child: Text(
                                    rare ? l.hatchOrderRare : l.hatchOrderFast,
                                    style: TextStyle(
                                      color: save.hatchRare == rare
                                          ? kHoneyInk
                                          : const Color(0xCCFFFFFF),
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    Center(
                      child: Text(
                        save.hatchManual
                            ? l.incubatorHintManual
                            : l.incubatorHint,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0x99FFFFFF),
                          fontSize: 11.5,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// 캡슐 1개. 잠김(🔒·확장) / 빈(넣기) / 부화중(액체 차오름) / 완료(수령).
  Widget _capsule(
    BuildContext ctx,
    WidgetRef r,
    GameData data,
    PetConfig cfg,
    SaveGame save,
    AppLocalizations l,
    String locale,
    DateTime now, {
    required int slotIndex,
    required MapEntry<String, DateTime>? occupant,
  }) {
    final ctrl = r.read(saveControllerProvider.notifier);
    final unlocked = slotIndex < save.incubatorCapacity;
    final isNextUnlock = slotIndex == save.incubatorCapacity;

    late final Widget center; // 캡슐 안 콘텐츠(그림 뒤 → 유리로 은은히 비침)
    VoidCallback? onTap;
    double fill = 0;
    var done = false;
    // 부화 진행 중이면 남은 시간·대상 — 시간바와 가속 버튼이 쓴다.
    Duration? hatchRem;
    String? hatchBugId;

    if (!unlocked) {
      // 잠긴 캡슐: 자물쇠 아이콘(코드) + 회색 처리(그림). 다음 슬롯이면 젤리 확장.
      final expCost = cfg.incubatorExpandCost(save.incubatorCapacity);
      final canExp = save.materialCount(MaterialKind.jelly) >= expCost;
      // 자물쇠 **바로 밑**에 값을 붙인다. 예전엔 캡슐 아래쪽(y=0.68)에 따로
      // 떠 있어서 자물쇠와 무관한 표시로 읽혔다(실기 지적 2026-08-19).
      center = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.lock_rounded, color: Color(0xCCFFFFFF), size: 26),
          const SizedBox(height: 5),
          // ⚠️ 값이 있든 없든 **같은 높이**를 차지한다. 안 그러면 값이 붙은
          // 캡슐만 Column 이 길어져 자물쇠가 위로 밀리고, 잠긴 캡슐들끼리
          // 자물쇠 높이가 어긋난다(실기 지적 2026-08-19).
          SizedBox(
            height: 16,
            child: isNextUnlock
                ? FittedBox(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        jellyIcon(size: 13),
                        const SizedBox(width: 3),
                        Text(
                          '$expCost',
                          style: TextStyle(
                            color: canExp ? _honey : const Color(0x99FFFFFF),
                            fontWeight: FontWeight.w900,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  )
                : null,
          ),
        ],
      );
      if (isNextUnlock) {
        onTap = () async {
          if (!await confirmJellySpend(
            ctx,
            title: l.incubatorExpandTitle,
            body: l.slotExpandConfirm(expCost),
            jelly: expCost,
            actionLabel: l.jellyActExpand,
          )) {
            return;
          }
          if (!ctx.mounted) return;
          final ok = await ctrl.expandIncubator();
          if (ok && ctx.mounted) _snack(ctx, l.incubatorExpandedSnack);
        };
      }
    } else if (occupant == null) {
      center = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.add_circle_outline,
            color: Color(0xCCEBA52F),
            size: 26,
          ),
          const SizedBox(height: 4),
          Text(
            l.incubatorPlace,
            style: const TextStyle(color: Color(0xDDFFFFFF), fontSize: 11),
          ),
        ],
      );
      onTap = () => _showEggPicker(ctx, r, data);
    } else {
      final bug = _findBug(save, occupant.key);
      final sp = bug == null ? null : data.species(bug.speciesId);
      // 줄어든 시간(스킨·연구·신규 단축)을 총시간으로 쓴다 — 원래 시간을 쓰면 막 넣은 알의 바가 이미 차 있다.
      // shortcut: 신규 단축의 마지막(5번째) 알은 넣는 순간 단축이 끝나 원래 시간으로 그린다 — 넣은 시각을 저장하게 되면 고친다.
      final total = bug == null || sp == null
          ? 1
          : _incubateSeconds(data, save, bug, sp);
      final rem = occupant.value.difference(now);
      done = rem <= Duration.zero;
      fill = total > 0 ? (1 - rem.inSeconds / total).clamp(0.0, 1.0) : 1.0;
      if (!done) {
        hatchRem = rem;
        hatchBugId = occupant.key;
      }
      center = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (bug != null)
            bugStageImage(
              bug.speciesId,
              LifeStage.egg,
              size: 46,
              fallback: bugAvatar(sp!, size: 40),
              // 이색 알은 캡슐 안에서도 색이 달라야 한다(채집함 격자와 같은 규칙, 2026-10-14).
              skin: bugView(r.watch(skinOfProvider), bug),
            ),
          const SizedBox(height: 4),
          // ⚠️ 캡슐 폭이 좁아 1시간을 넘으면(`1시간 12분`) 두 줄로 접혔고,
          // `부화 완료!` 도 마찬가지였다(2026-08-30 지적). 자르면 남은 시간의
          // 뜻이 사라지므로(`1시간 1…`) **줄여서** 한 줄에 담는다.
          // 남은 시간은 캡슐 위 막대에 있다 — 여기는 끝났을 때만.
          if (done)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  l.incubatorReady,
                  maxLines: 1,
                  softWrap: false,
                  style: const TextStyle(
                    color: _honey,
                    fontWeight: FontWeight.w900,
                    fontSize: 10.5,
                    shadows: [Shadow(color: Colors.black, blurRadius: 3)],
                  ),
                ),
              ),
            ),
        ],
      );
      onTap = done
          ? () async {
              final ok = await ctrl.collectIncubated(occupant.key);
              if (!ok) return;
              AudioService.instance.sfxHatch();
              if (ctx.mounted) {
                _snack(
                  ctx,
                  (sp?.isIncompleteMetamorphosis ?? false)
                      ? l.incubatorCollectedNymphSnack
                      : l.incubatorCollectedSnack,
                );
                await showHatchReveal(ctx, r, [occupant.key]);
              }
            }
          // 부화 중 탭 → 광고 보고 시간 당기기. 대기 자체가 이탈 지점이라
          // "기다림을 줄일 수단"을 주는 대신 광고 노출을 얻는다.
          : null; // 가속은 캡슐 아래 버튼이 담당한다.
    }

    const radius = BorderRadius.vertical(
      top: Radius.circular(42),
      bottom: Radius.circular(16),
    );
    // 위: 시간바 / 가운데: 캡슐 / 아래: 가속 버튼 2개.
    // 예전엔 진행도를 캡슐 안 초록 액체로 그려서 "이게 뭔지" 알기 어려웠다.
    // ⚠️ 슬롯 높이를 **못 박는다**. 비었을 때/부화 중/완료의 내용물이 달라
    //    높이가 흔들리면 캡슐이 커졌다 작아졌다 한다.
    return SizedBox(
      height: 28 + 4 + 176 + 6 + 62,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 시간바·버튼 자리는 부화 중이 아니어도 비워서 유지한다.
          //    조건부로 넣고 빼면 부화가 끝나는 순간 칸 높이가 바뀌어 캡슐이
          //    커졌다 작아졌다 한다.
          SizedBox(
            height: 28,
            child: hatchRem == null
                ? null
                : _hatchBar(fill, _remainLabel(l, hatchRem)),
          ),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            // ⚠️ 너비까지 못 박아야 한다. 높이만 고정하면 BoxFit.contain 이
            //    칸 너비에 맞춰 스케일해 슬롯마다 그림 크기가 달라진다.
            child: Center(
              child: SizedBox(
                width: 96,
                height: 176,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (done)
                      Container(
                        margin: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          borderRadius: radius,
                          boxShadow: [
                            BoxShadow(
                              color: _honey.withValues(alpha: 0.5),
                              blurRadius: 18,
                            ),
                          ],
                        ),
                      ),
                    // 콘텐츠(알/넣기/자물쇠) — 캡슐 그림 뒤.
                    Padding(padding: const EdgeInsets.all(10), child: center),
                    // 캡슐 프레임 그림(하나). 잠김이면 회색 처리. 없으면 유리 그라데이션 폴백.
                    Positioned.fill(
                      child: IgnorePointer(
                        child: ColorFiltered(
                          colorFilter: unlocked
                              ? const ColorFilter.mode(
                                  Color(0x00000000),
                                  BlendMode.dst,
                                )
                              : const ColorFilter.matrix(<double>[
                                  0.30,
                                  0.40,
                                  0.11,
                                  0,
                                  -18,
                                  0.30,
                                  0.40,
                                  0.11,
                                  0,
                                  -18,
                                  0.30,
                                  0.40,
                                  0.11,
                                  0,
                                  -12,
                                  0,
                                  0,
                                  0,
                                  1,
                                  0,
                                ]),
                          child: Image.asset(
                            'assets/images/ui/incubator_capsule.png',
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => Container(
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0x3AA9D8FF),
                                    Color(0x14203040),
                                  ],
                                ),
                                borderRadius: radius,
                                border: Border.all(
                                  color: const Color(0x88A9D8FF),
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 62,
            child: hatchRem == null || hatchBugId == null
                ? null
                : _hatchActions(ctx, r, cfg, save, l, hatchBugId, hatchRem),
          ),
        ],
      ),
    );
  }

  /// 부화 진행 시간바(캡슐 **위**). 남은 시간을 숫자로도 같이 보여준다.
  Widget _hatchBar(double fill, String remainText) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: fill.clamp(0.0, 1.0),
          minHeight: 6,
          backgroundColor: const Color(0x33FFFFFF),
          valueColor: const AlwaysStoppedAnimation(Color(0xFF6FC96F)),
        ),
      ),
      const SizedBox(height: 2),
      Text(
        remainText,
        style: const TextStyle(
          color: Color(0xE6FFFFFF),
          fontWeight: FontWeight.w800,
          fontSize: 11,
          shadows: [Shadow(color: Colors.black, blurRadius: 3)],
        ),
      ),
    ],
  );

  /// 캡슐 아래 가속 버튼 — 젤리 즉시부화.
  ///
  /// "무료로 단축"(광고 자리)은 제거했다(2026-08-20). 광고가 비용이던 시절의
  /// 잔재라, 광고 없는 운영에서는 젤리 즉시부화의 값어치를 공짜로 깎기만 했다.
  Widget _hatchActions(
    BuildContext ctx,
    WidgetRef r,
    PetConfig cfg,
    SaveGame save,
    AppLocalizations l,
    String bugId,
    Duration rem,
  ) {
    // 처음 써 보는 즉시 부화는 무료(2026-11-12).
    final cost = firstFreeCost(save, 'hatch', cfg.incubateJelly(rem));
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _hatchBtn(
          cost,
          const Color(0xFF7E57C2),
          l,
          () => _instantHatch(ctx, r, l, bugId, cost),
        ),
      ],
    );
  }

  /// 한 번에 정리하면 먹일 마릿수.
  /// 한 번에 정리(확인 → 실행 → 안내) — 부화기 창의 버튼.
  Future<bool> _tidyHatched(
    BuildContext ctx,
    WidgetRef r,
    AppLocalizations l,
    GameData data,
    GradeOp plan,
  ) async {
    final gone = {...plan.extra['gone'] as List<String>};
    final lang = Localizations.localeOf(ctx).languageCode;
    final kinds = <String, int>{};
    for (final b in r.read(saveControllerProvider).requireValue.bugs) {
      if (!gone.contains(b.id)) continue;
      final name =
          data.speciesById[b.speciesId]?.name.resolve(lang) ?? b.speciesId;
      kinds[name] = (kinds[name] ?? 0) + 1;
    }
    final ok = await showGameDialog<bool>(
      ctx,
      title: l.hatchTidyTitle,
      iconWidget: gameIcon(
        'extract',
        size: 40,
        fallback: Icons.auto_awesome_rounded,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l.hatchTidyBody('${gone.length}'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          // 사라질 곤충 — 종이 많아도 창이 넘치지 않게 스크롤.
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 130),
            child: SingleChildScrollView(
              child: Text(
                [for (final e in kinds.entries) noBreak('${e.key} ×${e.value}')]
                    .join(' · '),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFFFCCBC),
                  fontSize: 12.5,
                  height: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
      actions: [
        gameDialogButton(
          l.actionCancel,
          () => Navigator.of(ctx, rootNavigator: true).pop(false),
          primary: false,
        ),
        gameDialogButton(
          l.hatchTidyTitle,
          () => Navigator.of(ctx, rootNavigator: true).pop(true),
        ),
      ],
    );
    if (ok != true || !ctx.mounted) return true;
    final res = await r
        .read(saveControllerProvider.notifier)
        .tidyHatched(only: gone);
    if (!ctx.mounted) return res.isOk;
    showCenterToast(
      ctx,
      res.isOk
          ? l.hatchTidyDone(
              '${res.extra['fed']}',
              '${(res.extra['ups'] as Map?)?.length ?? 0}',
            )
          : res.error == 'offline'
          ? l.rarityNeedOnline
          : l.igGradeFailed,
    );
    return res.isOk;
  }

  /// 젤리 즉시 부화(확인 → 실행 → 효과음·안내). 캡슐 아래 버튼과 곤충 상세의 부화기 버튼이 함께 쓴다.
  Future<void> _instantHatch(
    BuildContext ctx,
    WidgetRef r,
    AppLocalizations l,
    String bugId,
    int cost,
  ) async {
    if (!await confirmJellySpend(
      ctx,
      title: l.incubatorInstant,
      body: l.incubatorInstantConfirm(cost),
      jelly: cost,
    )) {
      return;
    }
    if (!ctx.mounted) return;
    if (!await r.read(saveControllerProvider.notifier).instantIncubate(bugId)) {
      return;
    }
    AudioService.instance.sfxHatch();
    final ctrl = r.read(saveControllerProvider.notifier);
    // 자동 부화가 바로 꺼낸다(꺼 두었으면 여기서 꺼낸다) — 이 곤충은 여기서 공개하고 "새로 부화" 목록에서 뺀다.
    if (r.read(saveControllerProvider).value?.hatchManual ?? false) {
      await ctrl.collectIncubated(bugId);
    }
    await ctrl.clearHatchNew([bugId]);
    if (ctx.mounted) {
      _snack(ctx, l.incubatorReady);
      await showHatchReveal(ctx, r, [bugId]);
    }
  }

  /// 곤충 상세(알)의 부화기 버튼 — 장착 자리에 놓인다(2026-10-14 사장님 확정).
  ///
  /// - 부화기 밖 · 빈 칸 있음 → "부화기에 넣기 · 시간"(확인 없이 바로 넣는다)
  /// - 부화기 밖 · 가득 참 · 확장 가능 → 젤리로 1칸 확장 후 넣기
  /// - 부화기 밖 · 가득 참 · 최대 → 흐린 버튼(먼저 끝나는 알 남은 시간) → 부화기 창
  /// - 부화 중 → 남은 시간 + 젤리 즉시 부화 / 끝났으면 → 수령
  Widget _eggIncubatorButton(
    BuildContext ctx,
    WidgetRef r,
    GameData data,
    PetConfig cfg,
    SaveGame save,
    IndividualBug bug,
    Species sp,
    DateTime now,
  ) {
    final l = AppLocalizations.of(ctx);
    final ctrl = r.read(saveControllerProvider.notifier);
    Widget btn({
      required String label,
      required Color bg,
      required VoidCallback onTap,
      Widget? lead,
      String? sub,
      Key? key,
    }) => FilledButton(
      key: key,
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        minimumSize: const Size(0, 40),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5),
          ),
          if (sub != null)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (lead != null) ...[lead, const SizedBox(width: 3)],
                Flexible(
                  child: Text(
                    sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );

    Future<void> place() async {
      if (!await ctrl.placeInIncubator(bug.id)) return;
      if (ctx.mounted) _snack(ctx, l.incubatorPlacedSnack);
    }

    final endsAt = save.incubating[bug.id];
    if (endsAt != null) {
      final rem = endsAt.difference(now);
      if (rem <= Duration.zero) {
        return btn(
          key: const ValueKey('eggIncubatorCollect'),
          label: l.incubatorCollect,
          bg: const Color(0xFFE08A2E),
          onTap: () async {
            if (!await ctrl.collectIncubated(bug.id)) return;
            AudioService.instance.sfxHatch();
            if (ctx.mounted) {
              _snack(
                ctx,
                sp.isIncompleteMetamorphosis
                    ? l.incubatorCollectedNymphSnack
                    : l.incubatorCollectedSnack,
              );
              await showHatchReveal(ctx, r, [bug.id]);
            }
          },
        );
      }
      final cost = firstFreeCost(save, 'hatch', cfg.incubateJelly(rem));
      return btn(
        key: const ValueKey('eggIncubatorHatching'),
        label: l.incubatorHatching(_remainLabel(l, rem)),
        bg: const Color(0xFF7E57C2),
        lead: cost > 0 ? jellyIcon(size: 12) : null,
        sub: cost > 0 ? '$cost · ${l.incubatorInstant}' : l.firstFreeInstant,
        onTap: () => _instantHatch(ctx, r, l, bug.id, cost),
      );
    }
    if (save.incubating.length < save.incubatorCapacity) {
      return btn(
        key: const ValueKey('eggIncubatorPlace'),
        label: l.eggToIncubator(
          _remainLabel(
            l,
            Duration(seconds: _incubateSeconds(data, save, bug, sp)),
          ),
        ),
        // 신규 부화 단축이 남아 있으면 보이게(2026-11-12 점검 — 6번째에 갑자기 5시간이 되면 고장으로 읽혔다).
        sub:
            save.beginnerHatches < cfg.beginnerHatchCount &&
                cfg.beginnerHatchMaxSec > 0
            ? l.beginnerHatchTag(
                '${cfg.beginnerHatchCount - save.beginnerHatches}',
                '${cfg.beginnerHatchMaxSec ~/ 60}',
              )
            : null,
        bg: const Color(0xFF2E6DA4),
        onTap: place,
      );
    }
    // 칸이 찼다 — 자동 부화가 차례대로 넣는다. 이 알을 먼저 넣고 싶으면 고른다(칸 확장은 부화기 창에서).
    if (!save.hatchManual) {
      final pinned = save.hatchFirst.contains(bug.id);
      return btn(
        key: const ValueKey('eggHatchFirst'),
        label: pinned ? l.hatchFirstOn : l.hatchFirstPick,
        sub: pinned ? l.hatchFirstCancel : l.hatchFirstSub,
        bg: pinned ? const Color(0xFFE08A2E) : const Color(0xFF2E6DA4),
        onTap: () => ctrl.toggleHatchFirst(bug.id),
      );
    }
    // 자동 부화를 껐다 — 예전처럼 칸 확장 · 가득 참 안내.
    if (save.incubatorCapacity < cfg.incubatorSlotsMax) {
      final cost = cfg.incubatorExpandCost(save.incubatorCapacity);
      return btn(
        key: const ValueKey('eggIncubatorExpand'),
        label: l.eggIncubatorFullExpand('$cost'),
        bg: const Color(0xFF3E7D4F),
        onTap: () async {
          if (!await confirmJellySpend(
            ctx,
            title: l.incubatorExpandTitle,
            body: l.slotExpandConfirm(cost),
            jelly: cost,
            actionLabel: l.jellyActExpand,
          )) {
            return;
          }
          if (!ctx.mounted) return;
          if (!await ctrl.expandIncubator()) return;
          await place();
        },
      );
    }
    // 최대 칸까지 다 찼다 — 먼저 끝나는 알을 알려 주고 부화기 창으로 보낸다(흐린 색 = 지금은 못 넣는다).
    final first = save.incubating.values.isEmpty
        ? now
        : save.incubating.values.reduce((a, b) => a.isBefore(b) ? a : b);
    final wait = first.difference(now);
    return btn(
      key: const ValueKey('eggIncubatorFull'),
      label: wait <= Duration.zero
          ? '${l.incubatorFull} · ${l.incubatorReady}'
          : l.eggIncubatorFullWait(_remainLabel(l, wait)),
      bg: const Color(0x44FFFFFF),
      onTap: () => _showIncubator(ctx, r, data),
    );
  }

  /// 즉시부화 버튼 — **두 줄**(윗줄 젤리 비용 / 아랫줄 "즉시 부화").
  ///
  /// 한 줄에 다 넣으면 좁은 캡슐에서 잘리거나(말줄임) 깨알만 해진다
  /// (FittedBox 축소 — 둘 다 실기에서 지적당했다 2026-08-20). 캡슐 아래
  /// 공간은 세로 여유(62px)가 있으니 세로로 푼다.
  Widget _hatchBtn(
    int cost,
    Color bg,
    AppLocalizations l,
    VoidCallback? onTap,
  ) => SizedBox(
    width: double.infinity,
    height: 44,
    child: FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: bg,
        disabledBackgroundColor: const Color(0x33FFFFFF),
        padding: EdgeInsets.zero,
        minimumSize: const Size(0, 44),
        visualDensity: VisualDensity.compact,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 영어 "First one free" 가 캡슐 폭을 넘쳤다(2026-12-27) — 넘칠 때만 줄인다.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (cost > 0) ...[
                  jellyIcon(size: 12),
                  const SizedBox(width: 3),
                ],
                Text(
                  cost > 0 ? '$cost' : l.firstFreeInstant,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 1),
          Text(
            l.incubatorInstant,
            maxLines: 1,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11),
          ),
        ],
      ),
    ),
  );

  /// 부화할 알 선택 다이얼로그(빈 캡슐 탭 시).
  void _showEggPicker(BuildContext ctx, WidgetRef r, GameData data) {
    final cfg = data.petConfig;
    if (cfg == null) return;
    final l = AppLocalizations.of(ctx);
    final save = r.read(saveControllerProvider).requireValue;
    final now = r.read(clockProvider).now().toUtc();
    final locale = Localizations.localeOf(ctx).languageCode;
    final eggs = _waitingEggs(data, cfg, save, now);
    showGameDialog<void>(
      ctx,
      title: l.incubatorPick,
      iconWidget: dialogAsset('assets/images/ui/incubator_capsule.png'),
      content: eggs.isEmpty
          ? Text(
              l.incubatorNoEggs,
              style: const TextStyle(color: Color(0x99FFFFFF)),
            )
          : ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: SizedBox(
                width: double.maxFinite,
                // ⚠️ `Wrap` 은 타일 폭(고정 96)으로 줄당 개수를 정하므로 좁은
                // 폰에서는 두 칸밖에 안 들어갔다. 3칸을 못 박고 **폭을 화면에
                // 맞춰 나눈다** — 알이 많을수록 스크롤이 줄어야 고르기 쉽다.
                child: GridView.builder(
                  padding: EdgeInsets.zero,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    // 알 42 + 이름 · 부화 시간 · 희귀도 · 등급 · 속성 다섯 줄(2026-10-14 사장님 — 한 줄에 몰려 헷갈렸다).
                    childAspectRatio: 0.58,
                  ),
                  itemCount: eggs.length,
                  itemBuilder: (_, i) =>
                      _eggPickTile(ctx, r, data, l, locale, eggs[i]),
                ),
              ),
            ),
      actions: [gameDialogButton(l.actionClose, () => Navigator.pop(ctx))],
    );
  }

  /// 부화기를 기다리는 알 — **좋은 알부터**(알 고르기 창 · 자동 넣기 공용).
  /// 슬롯이 1~3개뿐이라 **무엇을 먼저 넣을지**가 이 화면의 유일한 결정이다. 획득 순서로 늘어놓으면 전설 알이 스크롤
  /// 아래에 묻혀 일반 알을 먼저 돌리게 된다. 등급 → 획득 순. ⚠️ 크기로 정렬하지 않는다 — 알의 크기는 부화 전까지
  /// 숨기므로(2026-10-14 사장님 확정) 순서로 크기 순위가 새어 나간다. `List.sort` 는 안정 정렬이 아니라 획득 순(세이브 순서)을
  /// 인덱스로 명시한다.
  List<IndividualBug> _waitingEggs(
    GameData data,
    PetConfig cfg,
    SaveGame save,
    DateTime now,
  ) {
    final eggs = save.bugs
        .where(
          (b) =>
              effectiveStage(b.stage, b.stageSince, now, cfg) ==
                  LifeStage.egg &&
              !save.incubating.containsKey(b.id),
        )
        .toList();
    final order = {
      for (var i = 0; i < save.bugs.length; i++) save.bugs[i].id: i,
    };
    eggs.sort((a, b) {
      final g = bugGradeSortKey(data, b).compareTo(bugGradeSortKey(data, a));
      if (g != 0) return g;
      return (order[a.id] ?? 0).compareTo(order[b.id] ?? 0);
    });
    return eggs;
  }

  Widget _eggPickTile(
    BuildContext ctx,
    WidgetRef r,
    GameData data,
    AppLocalizations l,
    String locale,
    IndividualBug bug,
  ) {
    final sp = data.species(bug.speciesId);
    final variant = bug.variant != BugVariant.none;
    return GestureDetector(
      onTap: () async {
        // 상세를 보여 주고 부화 시작을 확인받는다(2026-09-29 사장님 요청).
        final go = await _confirmBug(
          ctx,
          data,
          locale,
          bug,
          LifeStage.egg,
          confirm: l.incubatorStartConfirm,
          // 스킨으로 줄어든 시간까지 반영한 실제 부화 시간(부화기와 같은 계산).
          extra: data.petConfig == null
              ? null
              : l.incubatorTimeInfo(
                  remainLabel(
                    l,
                    Duration(
                      seconds: _incubateSeconds(
                        data,
                        r.read(saveControllerProvider).requireValue,
                        bug,
                        sp,
                      ),
                    ),
                  ),
                ),
          skin: bugView(r.read(skinOfProvider), bug),
        );
        if (!go) return;
        final ok = await r
            .read(saveControllerProvider.notifier)
            .placeInIncubator(bug.id);
        if (ok && ctx.mounted) {
          Navigator.pop(ctx);
          _snack(ctx, l.incubatorPlacedSnack);
        }
      },
      child: SizedBox(
        // 폭은 **격자가 정한다**(3칸). 고정 폭을 주면 좁은 폰에서 칸을
        // 넘쳐 이름이 잘린다.
        width: double.infinity,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0x22000000),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              // 이색은 **테두리부터** 다르다 — 1/300 이라 목록에서 놓치면
              // 일반 알을 먼저 돌려 버린다.
              // 테두리는 등급·희귀도 어느 쪽 색도 쓰지 않는다 — 두 색이 섞여 헷갈렸다(2026-10-14). 줄마다 이름을 붙였다.
              color: variant ? kHoney : const Color(0x33FFFFFF),
              width: variant ? 1.8 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  bugStageImage(
                    bug.speciesId,
                    LifeStage.egg,
                    size: 42,
                    fallback: bugAvatar(sp, size: 36),
                    // 대화상자 안이라 read — 이 창이 열려 있는 동안 스킨이 바뀌지 않는다.
                    skin: bugView(r.read(skinOfProvider), bug),
                  ),
                  // 혈통 특성 — **알 단계에서 안 보이던 것**이 여기 있다.
                  // 짝짓기로 만든 알과 주운 알을 못 가르면 무엇을 먼저
                  // 부화할지 정할 수 없다. 보관함 그리드와 같은 표식(이름
                  // 뱃지)을 쓴다 — 색깔 점은 색을 외우기 전엔 뜻이 없다.
                  if (!bug.trait.isNone)
                    Positioned(
                      left: -4,
                      bottom: -2,
                      child: _eggBadge(
                        traitLabel(l, bug.trait),
                        traitColor(bug.trait),
                      ),
                    ),
                  if (variant)
                    Positioned(
                      right: -4,
                      top: -2,
                      // 이색 종류(무지개·알비노)를 적는다 — "이색"만으로는 어느 쪽인지 모른다.
                      child: _eggBadge(
                        variantLabel(l, bug.variant),
                        const Color(0xFFE0A020),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 3),
              // 긴 이름(두점박이사슴벌레)이 잘렸다(1.0.22 사장님 실기) — 자르지 않고 칸 폭에 맞춰 줄인다.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  sp.name.resolve(locale),
                  maxLines: 1,
                  style: const TextStyle(color: Colors.white, fontSize: 10),
                ),
              ),
              const SizedBox(height: 3),
              // 부화 시간 · 희귀도(종) · 등급(개체) · 속성 — 줄마다 이름을 붙인다(2026-10-14 사장님). 예전엔 종 희귀도와
              // 개체 등급이 이름 없이 색 글자로만 붙어 있어 어느 것이 무엇인지 헷갈렸다.
              if (data.petConfig != null)
                _eggInfoLine(
                  icon: const Icon(
                    Icons.hourglass_bottom_rounded,
                    size: 10,
                    color: Color(0xAAFFFFFF),
                  ),
                  value: remainLabel(
                    l,
                    Duration(
                      seconds: _incubateSeconds(
                        data,
                        r.read(saveControllerProvider).requireValue,
                        bug,
                        sp,
                      ),
                    ),
                  ),
                  color: const Color(0xCCFFFFFF),
                ),
              _eggInfoLine(
                label: l.eggPickRarity,
                value: gradeLabel(l, bugRarityOf(data, bug, sp)),
                color: gradeColor(bugRarityOf(data, bug, sp)),
              ),
              _eggInfoLine(
                label: l.igGradeLabel,
                value: gradeLabel(l, shownGrade(data, bug, sp)),
                color: gradeColor(shownGrade(data, bug, sp)),
              ),
              _eggInfoLine(
                label: l.bugInfoElement,
                icon: elementIcon(bug.element, size: 10),
                value: elementLabel(l, bug.element),
                color: elementColor(bug.element),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 알 고르기 칸의 한 줄 — "이름 값"(이름은 흐리게, 값은 색). 좁은 칸이라 넘치면 줄인다.
  Widget _eggInfoLine({
    String? label,
    Widget? icon,
    required String value,
    required Color color,
  }) => Padding(
    padding: const EdgeInsets.only(top: 1),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (label != null) ...[
            Text(
              label,
              style: const TextStyle(color: Color(0x99FFFFFF), fontSize: 9),
            ),
            const SizedBox(width: 3),
          ],
          if (icon != null) ...[icon, const SizedBox(width: 2)],
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 9.5,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    ),
  );

  /// 알 위에 얹는 작은 이름표(특성·이색). 알 그림이 42px 뿐이라 글자를
  /// 8px 까지 줄이고 테두리를 넣어 배경과 안 섞이게 한다.
  /// 곤충(알·성충) 상세 + 확인 버튼 — 짝짓기·부화 시작 공용. 확인이면 true.
  /// 짝짓기 자식 예상(2026-12-27) — 수령할 때 굴리는 `BreedingSlot.hatch` 와 같은 확률(순혈·잡종 교리 포함).
  List<(String, String)> _childOdds(
    AppLocalizations l,
    GameData data,
    SaveGame save,
    IndividualBug mother,
    IndividualBug father,
  ) {
    final cfg = data.petConfig!;
    final fx = data.researchFxOf(save);
    double inherit(double p) =>
        researchScaledChance(p, fx, ResearchEffect.inheritChance);
    String pct(double p) => '${(p * 100).toStringAsFixed(p < 0.1 ? 1 : 0)}%';
    String line<T>(Map<T, double> odds, String Function(T) label) => [
      for (final e in odds.entries) '${label(e.key)} ${pct(e.value)}',
    ].join(' · ');
    final traits = IndividualBug.traitOdds(
      mother.trait,
      father.trait,
      cfg.breedingTraitInherit,
    );
    return [
      (
        l.bugInfoElement,
        line(
          IndividualBug.inheritOdds(
            mother.element,
            father.element,
            inherit(cfg.breedingElementInherit),
            Element.values.length,
          ),
          (e) => elementLabel(l, e),
        ),
      ),
      (
        l.bugInfoTemperament,
        line(
          IndividualBug.inheritOdds(
            mother.temperament,
            father.temperament,
            inherit(cfg.breedingTemperamentInherit),
            Temperament.values.length,
          ),
          (e) => temperamentLabel(l, e),
        ),
      ),
      (
        l.breedPreviewTrait,
        traits.isEmpty
            ? l.breedPreviewNewTrait(
                pct(
                  researchScaledChance(
                    cfg.breedingTraitNew,
                    fx,
                    ResearchEffect.traitChance,
                  ),
                ),
              )
            : line(traits, (e) => traitLabel(l, e)),
      ),
      (
        l.breedPreviewShiny,
        pct(
          mother.variant != BugVariant.none || father.variant != BugVariant.none
              ? cfg.variantBreedParentChance
              : cfg.variantBreedChance,
        ),
      ),
      (l.bugInfoSize, l.breedPreviewSize),
      (l.breedPreviewRarity, l.breedPreviewRandom),
    ];
  }

  Future<bool> _confirmBug(
    BuildContext ctx,
    GameData data,
    String locale,
    IndividualBug bug,
    LifeStage stage, {
    required String confirm,
    String? extra,
    List<(String, String)>? preview,
    SkinView? skin,
  }) async {
    final l = AppLocalizations.of(ctx);
    final sp = data.species(bug.speciesId);
    Widget row(String k, Widget v) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 86,
            child: Text(
              k,
              style: const TextStyle(color: Color(0xAAFFFFFF), fontSize: 12),
            ),
          ),
          Expanded(child: v),
        ],
      ),
    );
    Text val(String t, [Color c = Colors.white]) => Text(
      t,
      style: TextStyle(color: c, fontSize: 13, fontWeight: FontWeight.w900),
    );
    final ok = await showGameDialog<bool>(
      ctx,
      title: sp.name.resolve(locale),
      iconWidget: bugStageImage(
        bug.speciesId,
        stage,
        sex: bug.sex,
        size: 56,
        fallback: bugAvatar(sp, size: 48),
        skin: skin,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 4,
            runSpacing: 3,
            children: [
              // 개체 등급이 켜지면 등급·희귀도는 아래 줄로만 — 같은 말이 두세 번 나왔다(2026-12-28).
              if (!individualGradeOn(data))
                _eggBadge(
                  gradeLabel(l, shownGrade(data, bug, sp)),
                  gradeColor(shownGrade(data, bug, sp)),
                ),
              if (!bug.trait.isNone)
                _eggBadge(traitLabel(l, bug.trait), traitColor(bug.trait)),
              if (bug.variant != BugVariant.none)
                _eggBadge(
                  variantLabel(l, bug.variant),
                  const Color(0xFFE0A020),
                ),
            ],
          ),
          const SizedBox(height: 8),
          row(
            individualGradeOn(data) ? l.igGradeLabel : l.bugInfoPotential,
            val(
              potentialText(l, bug.potential, individualGradeOn(data)),
              potentialColor(bug.potential, individualGradeOn(data)),
            ),
          ),
          if (individualGradeOn(data))
            row(
              l.eggPickRarity,
              val(
                gradeLabel(l, bugRarityOf(data, bug, sp)),
                gradeColor(bugRarityOf(data, bug, sp)),
              ),
            ),
          row(
            l.bugInfoSex,
            Row(
              children: [
                sexArt(bug.sex, size: 14),
                const SizedBox(width: 4),
                val(sexLabel(l, bug.sex)),
              ],
            ),
          ),
          row(
            l.bugInfoElement,
            Row(
              children: [
                elementIcon(bug.element, size: 14),
                const SizedBox(width: 4),
                val(elementLabel(l, bug.element), elementColor(bug.element)),
              ],
            ),
          ),
          row(l.bugInfoTemperament, val(temperamentLabel(l, bug.temperament))),
          row(l.bugInfoSpecialty, val(specialtyLabel(l, sp.specialty))),
          // 알의 크기는 부화 전까지 숨긴다(2026-10-14 사장님 확정 — 능력치 숫자만 숨김).
          row(
            l.bugInfoSize,
            val(
              stage == LifeStage.egg
                  ? l.eggSizeHidden(
                      sp.sizeRangeFor(bug.sex).min.toStringAsFixed(0),
                      sp.sizeRangeFor(bug.sex).max.toStringAsFixed(0),
                    )
                  : l.bugSize(bug.sizeMm.toStringAsFixed(1)),
            ),
          ),
          if (preview != null) ...[
            const Divider(color: Color(0x44FFFFFF), height: 18),
            Text(
              l.breedPreviewTitle,
              style: const TextStyle(
                color: kHoney,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            for (final (k, v) in preview) row(k, val(v)),
          ],
          if (extra != null) ...[
            const SizedBox(height: 8),
            Text(
              extra,
              style: const TextStyle(
                color: Color(0xFFEBD24A),
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ],
      ),
      actions: [
        gameDialogButton(
          l.actionCancel,
          () => Navigator.pop(ctx, false),
          primary: false,
        ),
        gameDialogButton(confirm, () => Navigator.pop(ctx, true)),
      ],
    );
    return ok == true;
  }

  Widget _eggBadge(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(4),
      border: Border.all(color: const Color(0xAA000000), width: 0.5),
    ),
    child: Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 9.5,
        fontWeight: FontWeight.w900,
        shadows: [Shadow(color: Colors.black, blurRadius: 2)],
      ),
    ),
  );

  // ── 정렬 ──────────────────────────────────────────────────────
  int _stageRank(LifeStage s) => switch (s) {
    LifeStage.adult => 3,
    LifeStage.pupa => 2,
    LifeStage.larva => 1,
    LifeStage.egg => 0,
  };

  /// 장착 → **등급↑** → 성장단계↑ → 포텐셜↑ → 레벨↑ → 종 순.
  ///
  /// 등급을 맨 앞에 두는 이유: 채집함을 여는 목적이 대부분 "좋은 놈 찾기"다.
  /// `Grade` enum 의 선언 순서(일반→전설)가 곧 등급 순서라 index 로 비교한다.
  List<({IndividualBug bug, LifeStage stage, bool equipped})> _sorted(
    GameData data,
    SaveGame save,
    DateTime now,
  ) {
    final cfg = data.petConfig;
    // 표본(왕중왕전)은 표본함에 따로 — 채집함 목록에 섞지 않는다(2026-11-10).
    final list = save.bugs.where((b) => !save.retiredBugs.contains(b.id)).map((
      b,
    ) {
      final st = cfg == null
          ? b.stage
          : effectiveStage(b.stage, b.stageSince, now, cfg);
      return (bug: b, stage: st, equipped: save.isEquipped(b.id));
    }).toList();
    // 켜지면 개체 등급 → 종 희귀도(`bugGradeSortKey`), 꺼지면 예전 순서(종 등급 → 단계 → 포텐셜) 그대로.
    final gradeOn = individualGradeOn(data);
    int gradeRank(IndividualBug b) =>
        gradeOn ? bugGradeSortKey(data, b) : bugGradeSortKey(data, b);
    list.sort((a, b) {
      if (a.equipped != b.equipped) return a.equipped ? -1 : 1;
      final gr = gradeRank(b.bug) - gradeRank(a.bug);
      if (gr != 0) return gr;
      final sr = _stageRank(b.stage) - _stageRank(a.stage);
      if (sr != 0) return sr;
      if (a.bug.potential != b.bug.potential) {
        return b.bug.potential - a.bug.potential;
      }
      if (a.bug.level != b.bug.level) return b.bug.level - a.bug.level;
      return a.bug.speciesId.compareTo(b.bug.speciesId);
    });
    return list;
  }

  Widget _grid(
    BuildContext context,
    WidgetRef ref,
    GameData data,
    AppLocalizations l,
    SaveGame save,
  ) {
    if (save.bugs.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            l.storageEmpty,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xCCFFFFFF),
              fontSize: 15,
              height: 1.4,
            ),
          ),
        ),
      );
    }
    final view = ref.watch(storageViewFilterProvider);
    final ready = _rarityReadyIds(data, save);
    final items = _sorted(data, save, ref.read(clockProvider).now().toUtc())
        .where((it) => view.acceptsBug(data, it.bug, it.stage, ready: ready))
        .toList();
    if (items.isEmpty) {
      // 거른 결과가 비면 이유와 되돌리기를 함께 보여 준다 — 빈 화면만 있으면 곤충이 사라진 줄 안다.
      // 세로가 모자라면 스크롤(2026-10-24 실기 — 유충·번데기 0마리에서 50px 넘쳤다).
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l.storageViewEmpty,
                key: const ValueKey('storageViewEmpty'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xCCFFFFFF),
                  fontSize: 13.5,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => ref
                    .read(storageViewFilterProvider.notifier)
                    .set(const StorageViewFilter()),
                child: Text(l.storageViewReset),
              ),
            ],
          ),
        ),
      );
    }
    // 결투 전투력(2026-10-12) — 세이브가 바뀔 때만 다시 계산한다(그리드 칸마다 계산하지 않는다).
    final powers = ref.watch(duelPowerByBugProvider);
    // 칸 비율이 고정이라 큰 글씨에서 칸 안 글자가 그림을 밀어낸다 — 격자만 글씨 배율 1.15 로 묶는다(2026-10-25 점검).
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
        // 4칸(2026-10-24 문의 "곤충 그림이 너무 작다" — 5칸이던 시절 그림 48dp). 칸이 넓어진 만큼 그림도 60dp.
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
          childAspectRatio: 0.82,
        ),
        itemCount: items.length,
        itemBuilder: (context, i) {
          final it = items[i];
          return _bugCell(
            context,
            ref,
            data,
            it.bug,
            it.stage,
            it.equipped,
            it.stage == LifeStage.adult ? powers[it.bug.id] : null,
            canRarityUp: ready.contains(it.bug.id),
          );
        },
      ),
    );
  }

  /// 지금 희귀도를 올릴 수 있는 곤충(1.0.22) — 꺼져 있으면 비어 있다. 그리드·보기 줄이 한 번씩 계산한다(한 번 훑기).
  Set<String> _rarityReadyIds(GameData data, SaveGame save) {
    final pet = data.petConfig;
    if (pet == null || !bugRarityOn(data)) return const {};
    return rarityUpReadyIds(save, pet, data.speciesById);
  }

  /// 희귀도 자동 올리기(1.0.22) — 미리 계산한 결과(몇 번 · 재료 몇 마리 · 어느 곤충이 무엇이 되는지)를 보여 주고 확인받는다.
  Future<void> _runAutoRarityUp(
    BuildContext context,
    WidgetRef ref,
    GameData data,
    AppLocalizations l,
  ) async {
    final pet = data.petConfig;
    if (pet == null) return;
    final save = ref.read(saveControllerProvider).requireValue;
    final pre = autoRarityUp(save, pet, data.speciesById);
    if (!pre.isOk) {
      showCenterToast(context, l.rarityAutoNone);
      return;
    }
    final locale = Localizations.localeOf(context).languageCode;
    final ups = pre.extra['ups'] as int;
    final fodder = pre.extra['fodder'] as int;
    final finals = (pre.extra['bugs'] as Map).cast<String, String>();
    final byId = {for (final b in save.bugs) b.id: b};
    final go = await showGameDialog<String>(
      context,
      title: l.rarityAutoTitle,
      iconWidget: gameIcon(
        'nutrient',
        size: 40,
        fallback: Icons.diamond_rounded,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            data.petConfig?.bugRarity.worthOn == true
                ? l.rarityAutoFeedBody('$ups', '$fodder')
                : l.rarityAutoBody('$ups', '$fodder'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 180),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (final e in finals.entries)
                    if (byId[e.key] case final b?)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 1.5),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                data.species(b.speciesId).name.resolve(locale),
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xDDFFFFFF),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            rarityGem(
                              bugRarityOf(data, b, data.species(b.speciesId)),
                              size: 12,
                            ),
                            const Icon(
                              Icons.arrow_right_alt_rounded,
                              size: 16,
                              color: Color(0x99FFFFFF),
                            ),
                            rarityGem(Grade.values.byName(e.value), size: 12),
                            const SizedBox(width: 3),
                            Text(
                              gradeLabel(l, Grade.values.byName(e.value)),
                              style: TextStyle(
                                color: rarityGemColor(
                                  Grade.values.byName(e.value),
                                ),
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l.rarityAutoSafe,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0x99FFFFFF), fontSize: 11),
          ),
        ],
      ),
      actions: [
        gameDialogButton(
          l.rarityAutoShowList,
          popOnTap(context, 'list'),
          primary: false,
        ),
        gameDialogButton(l.rarityAutoRun, popOnTap(context, 'run')),
      ],
    );
    if (!context.mounted || go == null) return;
    if (go == 'list') {
      final view = ref.read(storageViewFilterProvider);
      ref
          .read(storageViewFilterProvider.notifier)
          .set(view.copyWith(rarityUpOnly: true));
      return;
    }
    final r = await ref
        .read(saveControllerProvider.notifier)
        .autoRarityUpBugs();
    if (!context.mounted) return;
    if (!r.isOk) {
      showCenterToast(context, switch (r.error) {
        'none' => l.rarityAutoNone,
        'offline' => l.rarityNeedOnline,
        _ => l.igGradeFailed,
      });
      return;
    }
    AudioService.instance.sfxLevelUp();
    // 다 올렸으면 "올릴 수 있음" 거르기를 푼다 — 남겨 두면 빈 목록만 보인다.
    final view = ref.read(storageViewFilterProvider);
    if (view.rarityUpOnly) {
      ref
          .read(storageViewFilterProvider.notifier)
          .set(view.copyWith(rarityUpOnly: false));
    }
    showCenterToast(context, l.rarityAutoDone('${r.extra['ups']}'));
  }

  /// 보기 거르기 줄 — 지금 조건 요약 + 보이는 수 + 초기화. 누르면 조건 시트.
  Widget _viewFilterBar(
    BuildContext context,
    WidgetRef ref,
    GameData data,
    AppLocalizations l,
    SaveGame save,
  ) {
    final view = ref.watch(storageViewFilterProvider);
    final locale = Localizations.localeOf(context).languageCode;
    final now = ref.read(clockProvider).now().toUtc();
    final cfg = data.petConfig;
    final ready = _rarityReadyIds(data, save);
    final shown = save.bugs.where((b) {
      if (save.retiredBugs.contains(b.id)) return false;
      final st = cfg == null
          ? b.stage
          : effectiveStage(b.stage, b.stageSince, now, cfg);
      return view.acceptsBug(data, b, st, ready: ready);
    }).length;
    final parts = <String>[
      if (view.stage != StorageViewStage.all) _viewStageLabel(l, view.stage),
      if (view.minGrade != null)
        l.storageViewGradeAtLeast(gradeLabel(l, view.minGrade!)),
      if (view.speciesId != null)
        data.speciesById[view.speciesId]?.name.resolve(locale) ??
            view.speciesId!,
      if (view.passiveKey != null) _passiveKindName(l, view.passiveKey!),
      if (view.role != null) duelRoleLabel(l, view.role!),
      if (view.minRarity != null)
        l.storageViewRarityAtLeast(gradeLabel(l, view.minRarity!)),
      if (view.rarityUpOnly) l.storageViewRarityUp,
    ];
    // 단계 빠른 칩은 뺐다(2026-10-24 사장님 — 격자 자리를 먹는다). 단계 거르기는 보기 시트의 "단계"(유충·번데기)로.
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
      child: _viewFilterRow(
        context,
        ref,
        data,
        l,
        save,
        view,
        ready,
        parts,
        shown,
      ),
    );
  }

  Widget _viewFilterRow(
    BuildContext context,
    WidgetRef ref,
    GameData data,
    AppLocalizations l,
    SaveGame save,
    StorageViewFilter view,
    Set<String> ready,
    List<String> parts,
    int shown,
  ) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            key: const ValueKey('storageViewButton'),
            onTap: () => _showViewFilter(context, data),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: view.isActive
                    ? _honey.withValues(alpha: 0.18)
                    : const Color(0x18FFFFFF),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: view.isActive ? _honey : const Color(0x33FFFFFF),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.tune_rounded, size: 16, color: _honey),
                  const SizedBox(width: 5),
                  Text(
                    l.storageViewButton,
                    style: const TextStyle(
                      color: Color(0xDDFFFFFF),
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      parts.isEmpty ? l.storageViewAll : parts.join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: view.isActive
                            ? Colors.white
                            : const Color(0x99FFFFFF),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    l.storageViewCount('$shown', '${save.storageUsed}'),
                    style: const TextStyle(
                      color: Color(0x99FFFFFF),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // 희귀도를 올릴 수 있는 곤충이 있으면 바로 옆에(1.0.22) — 누르면 자동 올리기 미리보기.
        if (ready.isNotEmpty) ...[
          const SizedBox(width: 6),
          InkWell(
            key: const ValueKey('rarityAutoButton'),
            onTap: () => _runAutoRarityUp(context, ref, data, l),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0x337CFC8A),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF7CFC8A)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.diamond_rounded,
                    size: 14,
                    color: Color(0xFF7CFC8A),
                  ),
                  const Icon(
                    Icons.arrow_upward_rounded,
                    size: 12,
                    color: Color(0xFF7CFC8A),
                  ),
                  Text(
                    '${ready.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        if (view.isActive) ...[
          const SizedBox(width: 4),
          IconButton(
            tooltip: l.storageViewReset,
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.close_rounded,
              size: 18,
              color: Color(0xCCFFFFFF),
            ),
            onPressed: () => ref
                .read(storageViewFilterProvider.notifier)
                .set(const StorageViewFilter()),
          ),
        ],
      ],
    );
  }

  /// 패시브 종류 이름 — 모르는 키(데이터 실수)는 키 그대로 보여 눈에 띄게.
  String _passiveKindName(AppLocalizations l, String key) {
    final t = passiveKindLabel(l, key);
    return t.isEmpty ? key : t;
  }

  String _viewStageLabel(AppLocalizations l, StorageViewStage s) => switch (s) {
    StorageViewStage.all => l.storageViewAll,
    StorageViewStage.egg => l.storageViewStageEgg,
    StorageViewStage.adult => l.storageViewStageAdult,
    StorageViewStage.other => l.storageViewStageOther,
  };

  /// 보기 조건 시트 — 단계 · 개체 등급(이상) · 종 · 패시브 종류 · 결투 역할. 칩을 누르면 바로 적용된다.
  void _showViewFilter(BuildContext context, GameData data) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: const Color(0xF2141F0E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Consumer(
          builder: (ctx, r, _) {
            final l = AppLocalizations.of(ctx);
            final locale = Localizations.localeOf(ctx).languageCode;
            final view = r.watch(storageViewFilterProvider);
            final save = r.watch(saveControllerProvider).requireValue;
            final ctrl = r.read(storageViewFilterProvider.notifier);
            // 종 목록 = 지금 가진 종(+ 고른 종) — 20종을 다 늘어놓으면 없는 종을 눌러 빈 화면만 보게 된다.
            final ids = {
              for (final b in save.bugs) b.speciesId,
              ?view.speciesId,
            };
            final species = [for (final id in ids) ?data.speciesById[id]]
              ..sort((a, b) {
                final g = b.grade.index - a.grade.index;
                if (g != 0) return g;
                return a.name.resolve(locale).compareTo(b.name.resolve(locale));
              });
            // 패시브 종류 = 새 곤충이 받을 수 있는 종류(표 순서) + 업데이트 전 곤충이 실제로 가진 종 패시브 종류.
            // 가진 곤충의 패시브 종류만(종 거르기와 같은 원칙 — 눌렀는데 빈 목록이 뜨지 않게). 순서는 데이터 순서.
            final owned = {
              for (final b in save.bugs) ?storagePassiveKeyOf(data, b),
            };
            final passiveKeys = <String>[
              for (final k
                  in data.petConfig?.passiveV2.kinds.keys ?? const <String>[])
                if (owned.contains(k)) k,
              for (final k in owned)
                if (!(data.petConfig?.passiveV2.kinds.containsKey(k) ?? false))
                  k,
            ];
            final selPassive = view.passiveKey;
            if (selPassive != null && !passiveKeys.contains(selPassive)) {
              passiveKeys.add(selPassive);
            }
            Widget head(String t) => Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 6),
              child: Text(
                t,
                style: const TextStyle(
                  color: _honey,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            );
            const neutral = Color(0xFF8FA3B3);
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.storageViewTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      if (view.isActive)
                        TextButton(
                          onPressed: () => ctrl.set(const StorageViewFilter()),
                          child: Text(l.storageViewReset),
                        ),
                      const SheetCloseButton(),
                    ],
                  ),
                  Text(
                    l.storageViewHint,
                    style: const TextStyle(
                      color: Color(0x99FFFFFF),
                      fontSize: 11.5,
                    ),
                  ),
                  head(l.storageViewStage),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final st in StorageViewStage.values)
                        _gradeChip(
                          label: _viewStageLabel(l, st),
                          color: neutral,
                          selected: view.stage == st,
                          onTap: () => ctrl.set(view.copyWith(stage: st)),
                        ),
                    ],
                  ),
                  head(l.storageViewGrade),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _gradeChip(
                        label: l.storageViewAll,
                        color: neutral,
                        selected: view.minGrade == null,
                        onTap: () =>
                            ctrl.set(view.copyWith(minGrade: () => null)),
                      ),
                      // 일반 이상 = 전체라 빼고 고급부터.
                      for (final g in Grade.values.skip(1))
                        _gradeChip(
                          label: l.storageViewGradeAtLeast(gradeLabel(l, g)),
                          color: gradeColor(g),
                          selected: view.minGrade == g,
                          onTap: () =>
                              ctrl.set(view.copyWith(minGrade: () => g)),
                        ),
                    ],
                  ),
                  if (bugRarityOn(data)) ...[
                    head(l.storageViewRarity),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _gradeChip(
                          label: l.storageViewAll,
                          color: neutral,
                          selected: view.minRarity == null,
                          onTap: () =>
                              ctrl.set(view.copyWith(minRarity: () => null)),
                        ),
                        for (final g in Grade.values.skip(1))
                          _gradeChip(
                            label: l.storageViewRarityAtLeast(gradeLabel(l, g)),
                            color: rarityGemColor(g),
                            selected: view.minRarity == g,
                            onTap: () =>
                                ctrl.set(view.copyWith(minRarity: () => g)),
                          ),
                        _gradeChip(
                          label: l.storageViewRarityUp,
                          color: const Color(0xFF7CFC8A),
                          selected: view.rarityUpOnly,
                          onTap: () => ctrl.set(
                            view.copyWith(rarityUpOnly: !view.rarityUpOnly),
                          ),
                        ),
                      ],
                    ),
                  ],
                  head(l.storageViewSpecies),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _gradeChip(
                        label: l.storageViewAll,
                        color: neutral,
                        selected: view.speciesId == null,
                        onTap: () =>
                            ctrl.set(view.copyWith(speciesId: () => null)),
                      ),
                      for (final sp in species)
                        _gradeChip(
                          label: sp.name.resolve(locale),
                          // 곤충 희귀도(1.0.22)가 켜지면 종에는 희귀도가 없다 — 종 칩은 한 색.
                          color: bugRarityOn(data)
                              ? const Color(0xFFB08A4E)
                              : gradeColor(sp.grade),
                          selected: view.speciesId == sp.id,
                          onTap: () =>
                              ctrl.set(view.copyWith(speciesId: () => sp.id)),
                        ),
                    ],
                  ),
                  head(l.storageViewPassive),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _gradeChip(
                        label: l.storageViewAll,
                        color: neutral,
                        selected: view.passiveKey == null,
                        onTap: () =>
                            ctrl.set(view.copyWith(passiveKey: () => null)),
                      ),
                      for (final k in passiveKeys)
                        _gradeChip(
                          label: _passiveKindName(l, k),
                          color: _honey,
                          selected: view.passiveKey == k,
                          onTap: () =>
                              ctrl.set(view.copyWith(passiveKey: () => k)),
                        ),
                    ],
                  ),
                  head(l.storageViewRole),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _gradeChip(
                        label: l.storageViewAll,
                        color: neutral,
                        selected: view.role == null,
                        onTap: () => ctrl.set(view.copyWith(role: () => null)),
                      ),
                      for (final r in DuelRole.values)
                        _gradeChip(
                          label: duelRoleLabel(l, r),
                          color: neutral,
                          selected: view.role == r,
                          onTap: () => ctrl.set(view.copyWith(role: () => r)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: Text(l.actionClose),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// 아이콘 셀: 이미지 + 티어(★) + 성충 레벨 + 장착중. 등급색 테두리.
  /// 곤충 칸 — 돌파가 끝나 받을 수 있으면 빨간 점(2026-10-19: 상세를 열어야만 보였다).
  Widget _bugCell(
    BuildContext context,
    WidgetRef ref,
    GameData data,
    IndividualBug bug,
    LifeStage stage,
    bool equipped,
    double? duelPower, {
    bool canRarityUp = false,
  }) => RedDotBadge(
    show: ref.watch(redDotsProvider).breakthroughBugs.contains(bug.id),
    top: -2,
    right: -2,
    size: 9,
    // 칸을 꽉 채운다(2026-10-24 실기 — 빨간 점 Stack 이 느슨한 제약을 줘 카드가 내용 폭만큼만 그려져 칸 사이가 벌어졌다).
    child: SizedBox.expand(
      child: _bugCellBody(
        context,
        ref,
        data,
        bug,
        stage,
        equipped,
        duelPower,
        canRarityUp: canRarityUp,
      ),
    ),
  );

  Widget _bugCellBody(
    BuildContext context,
    WidgetRef ref,
    GameData data,
    IndividualBug bug,
    LifeStage stage,
    bool equipped,
    double? duelPower, {
    bool canRarityUp = false,
  }) {
    final species = data.species(bug.speciesId);
    final now = ref.read(clockProvider).now().toUtc();
    final injured = ref
        .read(saveControllerProvider)
        .requireValue
        .isInjured(bug.id, now);
    return GestureDetector(
      onTap: () => _showBugDetail(context, ref, data, bug.id),
      child: Container(
        // 개체 등급이 켜지면 테두리도 개체 등급(종 희귀도는 상세에 작게).
        decoration: _gradeFrame(
          shownGrade(data, bug, species),
          equipped: equipped,
        ),
        foregroundDecoration: injured
            ? BoxDecoration(
                // 회색조 + 어둡게 = "지금은 쓸 수 없다"가 한눈에 읽힌다.
                color: const Color(0x99000000),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xAAE07A5F), width: 1.6),
              )
            : null,
        child: Column(
          children: [
            const SizedBox(height: 3),
            // 성충 레벨(상단)
            SizedBox(
              height: 13,
              child: stage == LifeStage.adult
                  ? Text(
                      'Lv.${bug.level}',
                      style: const TextStyle(
                        color: Color(0xCCFFFFFF),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  : null,
            ),
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // 칸 높이에 맞춰 줄인다(2026-10-25 출시 전 점검 — 320~360dp·큰 글씨에서 60 이 그림 영역보다 커 위아래가 잘렸다).
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: bugStageImage(
                        bug.speciesId,
                        stage,
                        sex: bug.sex,
                        size: 60,
                        fallback: bugAvatar(species, size: 54),
                        skin: bugView(ref.watch(skinOfProvider), bug),
                      ),
                    ),
                  ),
                  // 왕중왕전 우승 곤충(2026-11-12) — 아래 가운데 황금 왕관.
                  if (ref
                      .read(saveControllerProvider)
                      .requireValue
                      .kotkChampBugs
                      .contains(bug.id))
                    Positioned(
                      bottom: 0,
                      child: Tooltip(
                        message: AppLocalizations.of(context).kotkChampMark,
                        child: rankImage(
                          'crown',
                          size: 18,
                          fallback: const Icon(
                            Icons.emoji_events_rounded,
                            size: 16,
                            color: Color(0xFFFFD977),
                          ),
                        ),
                      ),
                    ),
                  if (equipped)
                    Positioned(
                      // 음수 좌표는 Stack 이 잘랐다(2026-10-25 점검).
                      top: 0,
                      left: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: _honey,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          AppLocalizations.of(context).equippedBadge,
                          style: const TextStyle(
                            color: kHoneyInk,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  if (ref
                      .read(saveControllerProvider)
                      .requireValue
                      .lockedBugIds
                      .contains(bug.id))
                    // 안쪽에 두고 회색 판을 깐다 — 음수 좌표는 Stack 이 잘랐고 노랑은
                    // 곤충 그림에 묻혔다(2026-10-02 사장님 실기 지적).
                    Positioned(
                      top: 1,
                      right: 1,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: const BoxDecoration(
                          color: Color(0xEE3A3A3A),
                          shape: BoxShape.circle,
                          border: Border.fromBorderSide(
                            BorderSide(color: Color(0xFFE0E0E0), width: 1),
                          ),
                        ),
                        child: const Icon(
                          Icons.lock_rounded,
                          size: 11,
                          color: Color(0xFFE6E6E6),
                        ),
                      ),
                    ),
                  // 부상 표시는 칸 한가운데 크게 — 구석의 작은 이모지는
                  // 그리드에서 눈에 들어오지 않았다.
                  if (injured)
                    Positioned.fill(
                      child: Center(
                        child: gameImage(
                          'assets/images/ui/icon/injury.webp',
                          width: 38,
                          height: 38,
                          fallback: const Text(
                            '🩹',
                            style: TextStyle(fontSize: 30),
                          ),
                        ),
                      ),
                    ),
                  // 혈통 특성 표식 — 짝짓기로 만든 개체를 그리드에서 바로
                  // 골라낼 수 있어야 "키운 것"과 "주운 것"이 구분된다.
                  //
                  // **이름을 적는다.** 색깔 원은 색을 외우기 전엔 아무 뜻이
                  // 없어서, 알 위에 점 하나가 찍힌 것으로만 보였다.
                  // 장착 뱃지(좌상단)와 겹치지 않게 아래쪽에 둔다.
                  if (!bug.trait.isNone)
                    Positioned(
                      left: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: traitColor(bug.trait).withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                            color: const Color(0xAA000000),
                            width: 0.5,
                          ),
                        ),
                        child: Text(
                          traitLabel(AppLocalizations.of(context), bug.trait),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            shadows: [
                              Shadow(color: Colors.black, blurRadius: 2),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // 티어(별) + 성별.
            //
            // 성별은 **짝짓기의 전제 조건**인데(§2.5 같은 종 ♂+♀) 그리드에
            // 안 보여서, 짝을 지으려면 칸을 하나씩 열어 봐야 했다. 알·유충은
            // 아직 성별이 정해져 봐야 쓸 데가 없으므로 성충에만 붙인다.
            // 칸이 좁아 영어 "Legendary"·일본어 등급 이름이 넘쳤다(2026-10-12 출시 점검) —
            // 줄 폭에 맞춰 **줄이기만** 한다(scaleDown 이라 높이도 늘지 않아 아래 전투력 줄과 겹치지 않는다).
            Padding(
              padding: const EdgeInsets.only(bottom: 4, left: 3, right: 3),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (stage == LifeStage.adult) ...[
                      sexArt(bug.sex, size: 10),
                      const SizedBox(width: 3),
                    ],
                    // 희귀도 보석(1.0.22) — 이름표(개체 등급)와 모양으로 가른다. 올릴 수 있으면 초록 화살표.
                    if (bugRarityOn(data)) ...[
                      rarityGem(bugRarityOf(data, bug, species), size: 10),
                      if (canRarityUp)
                        const Icon(
                          Icons.arrow_upward_rounded,
                          size: 10,
                          color: Color(0xFF7CFC8A),
                          shadows: [Shadow(color: Colors.black, blurRadius: 2)],
                        ),
                      const SizedBox(width: 2),
                    ],
                    _potentialMark(context, data, bug.potential, 8.5),
                  ],
                ),
              ),
            ),
            // 결투 전투력(성충만, 2026-10-12 사장님 요청) — 결투 탭·순위표와 같은 값. 칸이 좁아 줄여서 맞춘다.
            if (duelPower != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 3, left: 2, right: 2),
                child: SizedBox(
                  height: 15,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        gameImage(
                          'assets/images/ui/icon/combat_power.webp',
                          width: 11,
                          height: 11,
                          fallback: const Text(
                            '🔥',
                            style: TextStyle(fontSize: 9),
                          ),
                        ),
                        Text(
                          formatCompact(duelPower.round()),
                          key: ValueKey('duelPower_${bug.id}'),
                          style: const TextStyle(
                            color: Color(0xFFFFB27A),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// 포텐셜 표시 — 개체 등급이 켜지면 등급 이름표, 꺼지면 예전 별.
  Widget _potentialMark(
    BuildContext context,
    GameData data,
    int potential,
    double size,
  ) => individualGradeOn(data)
      ? individualGradeTag(
          AppLocalizations.of(context),
          potential,
          fontSize: size,
        )
      : _stars(potential, size);

  Widget _stars(int n, double size) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < n; i++)
        Icon(
          Icons.star_rounded,
          size: size,
          color: const Color(0xFFFFE24A),
          shadows: const [
            Shadow(
              color: Color(0xFF7A4E00),
              blurRadius: 0.5,
              offset: Offset(0, 0.6),
            ),
            Shadow(color: Colors.black87, blurRadius: 2),
          ],
        ),
    ],
  );

  /// 등급별 선명한 대표색(테두리·글로우용).
  Color _gradeBright(Grade g) => switch (g) {
    Grade.common => const Color(0xFFB6C2CC),
    Grade.uncommon => const Color(0xFF5CD65C),
    Grade.rare => const Color(0xFF3FA9FF),
    Grade.epic => const Color(0xFFC072F0),
    Grade.legendary => const Color(0xFFFFC93C),
  };

  /// 액자형 등급 프레임. 높은 등급일수록 두꺼운 테두리 + 그라데이션 + 글로우.
  BoxDecoration _gradeFrame(Grade g, {bool equipped = false}) {
    final c = _gradeBright(g);
    final lux = g.index; // 0(일반)~4(전설)
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          c.withValues(alpha: 0.16 + lux * 0.05),
          const Color(0xE60A1206),
        ],
      ),
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: c, width: 1.4 + lux * 0.5),
      boxShadow: [
        if (lux >= 2)
          BoxShadow(
            color: c.withValues(alpha: 0.35 + lux * 0.08),
            blurRadius: 6.0 + lux * 3,
            spreadRadius: lux >= 4 ? 1.0 : 0.0,
          ),
        if (equipped)
          BoxShadow(
            color: _honey.withValues(alpha: 0.7),
            blurRadius: 10,
            spreadRadius: 1,
          ),
      ],
    );
  }

  // ── 상단 장착 슬롯 ────────────────────────────────────────────
  Widget _equipStrip(
    BuildContext context,
    WidgetRef ref,
    GameData data,
    AppLocalizations l,
    SaveGame save,
  ) {
    final cfg = data.petConfig;
    final maxEquip = cfg?.maxEquip ?? 3;
    var atkPct = '0';
    var hpPct = '0';
    if (cfg != null) {
      final now = ref.read(clockProvider).now().toUtc();
      final pets = <PetStat>[];
      for (final id in save.equippedBugIds) {
        final bug = _findBug(save, id);
        if (bug == null) continue;
        final sp = data.speciesById[bug.speciesId];
        if (sp == null) continue;
        pets.add(
          petStatOf(
            bug,
            sp,
            cfg,
            now,
            trainMult: trainPetMult(
              save,
              bug.id,
              (data.battleConfig ?? const BattleConfig()).training,
            ),
          ),
        );
      }
      final pb = computePetBonus(
        pets,
        cfg,
        share: researchPetShareMult(data.researchFxOf(save)),
      );
      atkPct = ((pb.attackMult - 1) * 100).toStringAsFixed(0);
      hpPct = ((pb.hpMult - 1) * 100).toStringAsFixed(0);
    }
    return Container(
      // 여백 10/8 → 6/4(2026-10-24 — 격자에 자리를 더 준다).
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              gameIcon('equip', size: 18, fallback: Icons.pets),
              const SizedBox(width: 5),
              // 색을 명시한다 — 기본 텍스트색이 어두워 배경에 묻혀 안 보였다.
              Text(
                l.equipTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 8),
              // 보너스는 제목 옆에 — 무엇을 얻고 있는지가 제목보다 중요하다.
              Expanded(
                child: Text(
                  l.petBonus(atkPct, hpPct),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _honey,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
              _autoEquipButton(context, ref, data, l, save),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < maxEquip; i++)
                Expanded(child: _equipSlot(context, ref, data, save, i)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _equipSlot(
    BuildContext context,
    WidgetRef ref,
    GameData data,
    SaveGame save,
    int index,
  ) {
    final id = index < save.equippedBugIds.length
        ? save.equippedBugIds[index]
        : null;
    final bug = id == null ? null : _findBug(save, id);
    final species = bug == null ? null : data.species(bug.speciesId);
    final cfg = data.petConfig;
    final stage = (bug == null || cfg == null)
        ? LifeStage.adult
        : effectiveStage(
            bug.stage,
            bug.stageSince,
            ref.read(clockProvider).now().toUtc(),
            cfg,
          );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: GestureDetector(
        onTap: bug == null
            ? null
            : () => _showBugDetail(context, ref, data, bug.id),
        child: Container(
          // 96(2026-10-24 사장님 — 118 은 격자를 눌렀다). 그림도 58 → 44.
          height: 96,
          decoration: bug == null
              ? BoxDecoration(
                  color: const Color(0x22000000),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0x33FFFFFF)),
                )
              : _gradeFrame(shownGrade(data, bug, species!), equipped: true),
          child: bug == null
              ? const Center(
                  child: Icon(
                    Icons.add_circle_outline,
                    color: Color(0x66FFFFFF),
                    size: 26,
                  ),
                )
              : Column(
                  children: [
                    // 그림을 키우고 Lv 를 그림 위에 겹친다(2026-10-24 사장님 — 카드 높이는 그대로, 그림만 크게).
                    Expanded(
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(
                            top: 2,
                            child: bugStageImage(
                              bug.speciesId,
                              stage,
                              sex: bug.sex,
                              size: 64,
                              fallback: bugAvatar(species!, size: 56),
                              skin: bugView(ref.watch(skinOfProvider), bug),
                            ),
                          ),
                          Positioned(
                            top: 4,
                            right: 6,
                            child: Text(
                              'Lv.${bug.level}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 11,
                                shadows: [
                                  Shadow(
                                    color: Color(0xCC000000),
                                    blurRadius: 3,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // 정수가 넉넉하면 바로 등급 올리기(2026-12-28 — 충분한데 안 올린 채 두는 유저가 많았다).
                          if (canGradeUp(data, save, bug))
                            Positioned(
                              top: 0,
                              left: 0,
                              child: GestureDetector(
                                key: Key('equipGradeUp_$index'),
                                behavior: HitTestBehavior.opaque,
                                onTap: () =>
                                    openGradeUp(context, ref, data, bug.id),
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    4,
                                    4,
                                    8,
                                    8,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _honey,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      AppLocalizations.of(context).gradeUpReady,
                                      style: const TextStyle(
                                        color: kHoneyInk,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // 어떤 곤충을 끼웠는지 그림만으로는 헷갈린다 — 이름을 적는다.
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Text(
                        species.name.resolve(
                          Localizations.localeOf(context).languageCode,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6, top: 1),
                      child: _potentialMark(context, data, bug.potential, 11),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  /// 자동 장착 — 보너스가 가장 큰 곤충으로 슬롯을 채운다.
  ///
  /// 재화가 드는 일이 아니라 되돌리기 쉬우므로 확인 없이 바로 적용하고,
  /// 결과만 알린다(이미 최적이면 그렇다고 알린다 — 눌렀는데 아무 반응이
  /// 없으면 고장으로 보인다).
  Widget _autoEquipButton(
    BuildContext context,
    WidgetRef ref,
    GameData data,
    AppLocalizations l,
    SaveGame save,
  ) => RedDotBadge(
    show: ref.watch(redDotsProvider).petHint,
    child: OutlinedButton.icon(
      onPressed: save.bugs.isEmpty
          ? null
          : () async {
              final changed = await ref
                  .read(saveControllerProvider.notifier)
                  .autoEquipBest();
              if (!context.mounted) return;
              if (changed) AudioService.instance.sfxReward();
              showCenterToast(
                context,
                changed ? l.autoEquipDone : l.autoEquipAlready,
              );
            },
      icon: const Icon(Icons.auto_awesome, size: 16),
      label: Text(
        l.autoEquip,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFFBFE3A6),
        side: const BorderSide(color: Color(0x88BFE3A6)),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        minimumSize: const Size(0, 40),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    ),
  );

  // ── 재화 스트립(용도 캡션 + 탭 → 상세) ─────────────────────────
  Widget _materialsStrip(
    BuildContext context,
    AppLocalizations l,
    SaveGame save,
  ) => Container(
    padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // 재료마다 **같은 폭**을 나눠 갖고, 그 안에서 축소한다.
            // 자연 크기로 두면 수량이 K·M 단위로 올라갈 때 줄이 넘쳐 잘렸다.
            for (final k in MaterialKind.values)
              Expanded(
                child: InkWell(
                  onTap: () => _showMaterialInfo(context, l, k),
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 2,
                      vertical: 2,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          materialImage(
                            k,
                            size: 26,
                            fallback: Icon(materialIcon(k), size: 22),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            formatCompact(save.materialCount(k)),
                            // 색을 안 주면 테마 기본색을 상속해 어두운 배경에 묻힌다.
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
                              shadows: [
                                Shadow(color: Colors.black, blurRadius: 3),
                                Shadow(
                                  color: Color(0xCC000000),
                                  offset: Offset(0, 1),
                                  blurRadius: 2,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        // 설명은 아이콘 **아래**에 오른쪽 정렬 — 위에 있으면 수량보다 먼저
        // 읽혀서 정작 봐야 할 숫자가 뒤로 밀린다.
        Padding(
          padding: const EdgeInsets.only(top: 2, right: 4),
          child: Align(
            alignment: Alignment.centerRight,
            child: Text(
              l.materialsHint,
              style: const TextStyle(
                color: Color(0x99FFFFFF),
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  void _showMaterialInfo(
    BuildContext context,
    AppLocalizations l,
    MaterialKind k,
  ) {
    showConceptCard(
      context,
      iconBox: Container(
        width: 46,
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0x22FFFFFF),
          borderRadius: BorderRadius.circular(10),
        ),
        child: materialImage(
          k,
          size: 40,
          fallback: Icon(materialIcon(k), size: 30, color: Colors.white),
        ),
      ),
      title: materialLabel(l, k),
      subtitle: materialTag(l, k),
      body: materialDesc(l, k),
      closeLabel: l.actionClose,
    );
  }

  IndividualBug? _findBug(SaveGame save, String id) {
    for (final b in save.bugs) {
      if (b.id == id) return b;
    }
    return null;
  }

  /// 이 종 알의 실제 부화 시간(초) — 스킨 편의 보너스까지(`placeInIncubator` 와 같은 계산).
  int _incubateSeconds(
    GameData data,
    SaveGame save,
    IndividualBug bug,
    Species sp,
  ) {
    final cfg = data.petConfig!;
    // 신규 부화 단축(2026-11-12) — 컨트롤러 `placeInIncubator` 와 같은 함수.
    return beginnerHatchSeconds(save, cfg, hatchBaseSeconds(data, save, bug));
  }

  static String _mmss(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  // ── 상세 팝업 ─────────────────────────────────────────────────
  void _showBugDetail(
    BuildContext context,
    WidgetRef ref,
    GameData data,
    String bugId,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      // 내용이 길면(성충·품질 카드) 시트 맨 위가 상태 표시줄 밑으로 들어갔다 — 위쪽 안전 영역을 지킨다.
      useSafeArea: true,
      backgroundColor: const Color(0xF2141F0E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Consumer(
          builder: (ctx, r, _) {
            final l = AppLocalizations.of(ctx);
            final save = r.watch(saveControllerProvider).requireValue;
            final bug = _findBug(save, bugId);
            if (bug == null) return const SizedBox.shrink();
            final species = data.species(bug.speciesId);
            final locale = Localizations.localeOf(ctx).languageCode;
            final petCfg = data.petConfig;
            final now = r.read(clockProvider).now().toUtc();
            final effStage = petCfg == null
                ? bug.stage
                : effectiveStage(bug.stage, bug.stageSince, now, petCfg);
            final equipped = save.isEquipped(bug.id);
            // 알은 능력치 숫자(품질·크기·펫 효과·훈련)를 부화 전까지 숨긴다(2026-10-14 사장님 확정).
            // 이색·기질·오행·성별·특성·종·개체 등급 같은 **타고난 표식**은 그대로 보인다.
            final isEgg = effStage == LifeStage.egg;
            // 개체 등급(2026-10-11) — 켜지면 등급 이름·테두리는 개체 등급, 종 등급은 "종 희귀도"로 작게.
            final gradeOn = individualGradeOn(data);
            final shownGrade = gradeOn
                ? bug.individualGrade
                : bugRarityOf(data, bug, species);
            final absorbed = essenceAbsorbed(data);
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 헤더
                  Row(
                    children: [
                      Container(
                        width: 62,
                        height: 62,
                        padding: const EdgeInsets.all(4),
                        decoration: _gradeFrame(shownGrade),
                        child: bugStageImage(
                          bug.speciesId,
                          effStage,
                          sex: bug.sex,
                          size: 54,
                          fallback: bugAvatar(species, size: 50),
                          skin: bugView(r.watch(skinOfProvider), bug),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 머리말(2026-10-15 사장님): "장수하늘소 알 Lv.1" → 등급 → 희귀도(느낌표로 설명).
                            Text(
                              bugTitleLine(
                                l,
                                species,
                                effStage,
                                bug.level,
                                locale,
                              ),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 3),
                            if (gradeOn)
                              GradeRarityRows(
                                grade: bug.individualGrade,
                                rarity: bugRarityOf(data, bug, species),
                                // 추출·양분 통(2026-11-14 사장님 확정) — 등급·희귀도 줄 옆 "올리기".
                                gradeAction: absorbed
                                    ? gradeUpChip(ctx, r, data, save, bug)
                                    : null,
                                rarityAction: absorbed
                                    ? rarityUpChip(
                                        ctx,
                                        r,
                                        data,
                                        save,
                                        bug,
                                        species,
                                      )
                                    : null,
                              )
                            else ...[
                              Text(
                                gradeLabel(l, shownGrade),
                                style: TextStyle(
                                  color: _gradeBright(shownGrade),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                              _potentialMark(ctx, data, bug.potential, 13),
                            ],
                            // 희귀도 올리기(1.0.22, 사장님 확정) — 같은 종 · 같은 희귀도 재료. 알은 부화한 뒤에.
                            // (등급 줄과 따로 — 한데 묶였을 때 알에 등급 줄이 두 번 나왔다, 출시 전 점검)
                            if (bugRarityOn(data) &&
                                !absorbed &&
                                effStage != LifeStage.egg) ...[
                              const SizedBox(height: 4),
                              _rarityUpButton(ctx, r, data, bug, species),
                            ],
                            // 결투 전투력(성충만) — 홈의 캐릭터 전투력과 헷갈리지 않게 이름을 붙인다.
                            if (effStage == LifeStage.adult &&
                                r.watch(duelPowerByBugProvider)[bug.id] !=
                                    null) ...[
                              const SizedBox(height: 2),
                              // 전투력 표식은 모든 화면에서 같은 그림(2026-10-15 — 이모지가 남아 있었다).
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  gameIcon(
                                    'combat_power',
                                    size: 14,
                                    fallback: Icons.flash_on_rounded,
                                    color: const Color(0xFFFFB27A),
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    l.bugDuelPower(
                                      formatCompact(
                                        r
                                            .watch(
                                              duelPowerByBugProvider,
                                            )[bug.id]!
                                            .round(),
                                      ),
                                    ),
                                    style: const TextStyle(
                                      color: Color(0xFFFFB27A),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            // 혈통 특성(§2.5) — 짝짓기 자식만 가진다.
                            // 야생 개체와 구분되는 유일한 표식이라 이름 바로
                            // 아래, 포텐셜과 같은 줄 높이에 둔다.
                            // 특성이 없어도 **줄을 남긴다.** 아무것도 안 뜨면
                            // "이 곤충은 특성이 없다"인지 "화면이 빠뜨렸다"인지
                            // 구분이 안 된다 — 없다는 것도 정보다.
                            const SizedBox(height: 4),
                            _traitBadge(l, bug.trait),
                          ],
                        ),
                      ),
                      // 잠금 — 잠근 곤충은 합성·분해 재료로 쓰지 않는다(2026-10-02 문의).
                      _lockButton(
                        ctx,
                        r,
                        l,
                        save.lockedBugIds.contains(bug.id),
                        bug.id,
                      ),
                      const SheetCloseButton(),
                    ],
                  ),
                  if (species.desc != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      species.desc!.resolve(locale),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xB3FFFFFF),
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  // 개체 정보 — 예전엔 짝짓기·부화 확인 창에만 있어 채집함에서 크기·오행을
                  // 볼 수 없었다(2026-10-01 사장님 지적).
                  _bugInfoCard(
                    l,
                    species,
                    bug,
                    trainLv: trainedPointsOf(save, bug.id),
                    hideStats: isEgg,
                  ),
                  const SizedBox(height: 6),
                  if (petCfg != null)
                    _injuryCard(ctx, r, petCfg, save, bug, now),
                  // 알은 장착할 수 없고 능력치도 숨기므로 펫 효과 카드를 빼고 부화기 버튼을 둔다(아래).
                  if (petCfg != null && !isEgg)
                    _petEffectCard(
                      l,
                      species,
                      bug,
                      effStage,
                      petCfg,
                      trainMult: trainPetMult(
                        save,
                        bug.id,
                        (data.battleConfig ?? const BattleConfig()).training,
                      ),
                    ),
                  if (petCfg != null &&
                      (effStage == LifeStage.larva ||
                          effStage == LifeStage.pupa)) ...[
                    const SizedBox(height: 6),
                    _evolveRow(
                      ctx,
                      r,
                      petCfg,
                      save,
                      bug,
                      species,
                      effStage,
                      now,
                    ),
                  ],
                  // 수련·돌파는 접지 않는다 — 펫 성장의 주된 골드 소비처이고, 돌파 완료 빨간 점이 이 줄의
                  // 받기 버튼을 가리킨다(접으면 점을 따라와도 버튼이 안 보였다, 2026-11-09 검토).
                  if (petCfg != null && effStage == LifeStage.adult) ...[
                    const SizedBox(height: 6),
                    _trainRow(ctx, r, petCfg, save, bug, now),
                  ],
                  // 성장·능력치 자세히(2026-11-09) — 품질·패시브·훈련 포인트·등급 올리기를 한데 접는다
                  // ([bugDetailMoreDefault]: 쉬움 사냥터 3 전엔 접힘 · 그 뒤·기존 유저는 펼침 · 고른 값은 기억).
                  ValueListenableBuilder<bool?>(
                    valueListenable: PlayPrefs.instance.bugDetailMore,
                    builder: (ctx, chosen, _) {
                      final more =
                          chosen ??
                          bugDetailMoreDefault(
                            topTier: save.topTier,
                            bestStage: save.bestStage,
                          );
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 6),
                          _detailMoreToggle(l, more),
                          if (more) ...[
                            if (gradeOn) ...[
                              const SizedBox(height: 6),
                              gradeQualityCard(l, species, bug, hidden: isEgg),
                            ],
                            // 펫 패시브 v2(2026-10-14) — 개체마다 다른 패시브. 알은 종류만(크기는 부화 뒤).
                            if (petCfg != null) ...[
                              const SizedBox(height: 6),
                              petPassiveCard(ctx, r, data, bug, isEgg: isEgg),
                            ],
                            if (petCfg != null &&
                                effStage == LifeStage.adult) ...[
                              const SizedBox(height: 6),
                              _trainPointsRow(ctx, data, save, bug),
                            ],
                            // 개체 등급이 켜지면 합성은 등급 올리기·정수로 바뀐다.
                            if (petCfg != null && gradeOn) ...[
                              const SizedBox(height: 6),
                              gradeActionsCard(ctx, r, data, save, bug),
                            ] else if (petCfg != null) ...[
                              const SizedBox(height: 6),
                              _synthRow(ctx, r, petCfg, save, bug),
                            ],
                          ],
                        ],
                      );
                    },
                  ),
                  // 부위 강화는 훈련 v2 에서 훈련 포인트로 흡수됐다(2026-10-08 사장님 — 채집함에서는 아예 뺀다).
                  const SizedBox(height: 12),
                  // 하단 액션: 장착이면 '해제' 단독, 아니면 '장착 + 분해'
                  if (equipped)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => r
                            .read(saveControllerProvider.notifier)
                            .unequipBug(bug.id),
                        icon: gameIcon(
                          'unequip',
                          size: 22,
                          fallback: Icons.link_off,
                          color: Colors.white,
                        ),
                        label: Text(l.unequipAction),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF556070),
                        ),
                      ),
                    )
                  else ...[
                    Builder(
                      builder: (_) {
                        final hatching = save.incubating.containsKey(bug.id);
                        return Row(
                          children: [
                            Expanded(
                              // 알은 장착 대신 **부화기 버튼**(2026-10-14 사장님 확정) — 알을 열어 본 김에 바로 넣는다.
                              child: isEgg && petCfg != null
                                  ? _eggIncubatorButton(
                                      ctx,
                                      r,
                                      data,
                                      petCfg,
                                      save,
                                      bug,
                                      species,
                                      now,
                                    )
                                  : FilledButton.icon(
                                      // 왕중왕전 표본(2026-11-10 사장님 확정)은 펫으로도 못 단다 — 진 곤충은 소모된다.
                                      onPressed:
                                          save.retiredBugs.contains(bug.id)
                                          ? () => showCenterToast(
                                              ctx,
                                              l.kotkRetiredBug,
                                            )
                                          : () => r
                                                .read(
                                                  saveControllerProvider
                                                      .notifier,
                                                )
                                                .equipBug(bug.id),
                                      icon: gameIcon(
                                        'equip',
                                        size: 22,
                                        fallback: Icons.pets,
                                        color: Colors.white,
                                      ),
                                      label: Text(l.equipAction),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFF2E7D32,
                                        ),
                                      ),
                                    ),
                            ),
                            // 부화 중인 알은 위 부화기 버튼이 상태(남은 시간·즉시 부화)를 보여 준다 — 아래에 같은 "부화 중"을
                            // 한 번 더 그리지 않는다(2026-10-14).
                            // 추출(2026-11-14 사장님 확정) — 양분·정수를 그 종 통에. 알·부화 중은 없다.
                            if (!hatching && absorbed && !isEgg) ...[
                              const SizedBox(width: 8),
                              // 세 버튼을 같은 폭으로(2026-11-16 점검 — 영어 "Extract"·"Disassemble" 이 좁은 화면에서 장착 버튼을 밀어냈다).
                              Expanded(
                                child: OutlinedButton.icon(
                                  key: const ValueKey('extractBtn'),
                                  onPressed: () =>
                                      confirmExtract(ctx, r, data, bug),
                                  // 그림 `ui/icon/extract.webp`, 없으면 플라스크.
                                  icon: gameIcon(
                                    'extract',
                                    size: 18,
                                    fallback: Icons.science_rounded,
                                    color: const Color(0xFFB39DDB),
                                  ),
                                  label: Text(
                                    l.extractAction,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFFB39DDB),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    side: const BorderSide(
                                      color: Color(0x66B39DDB),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                            if (!hatching) ...[
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: hatching
                                      ? null
                                      : () async {
                                          // 보상 팝업은 **앱 화면(네비게이터)** 기준으로 띄운다. 이 창을 연
                                          // `context` 는 곤충 칸이라, 분해로 곤충이 빠지면 칸도 사라져
                                          // `AppLocalizations.of` 가 null 로 앱을 죽였다(1.0.14 Crashlytics,
                                          // 2026-10-03). 네비게이터는 앱이 떠 있는 동안 계속 살아 있다.
                                          final host = Navigator.of(
                                            context,
                                          ).context;
                                          // 받을 재료·젤리를 **늘 먼저 보여 준다**(2026-11-14 사장님) — 이색·키운 개체는
                                          // 무엇을 잃는지도 적는다(2026-09-25 제보 — 버튼 한 번에 사라지면 클레임).
                                          if (!await confirmDisassemble(
                                            ctx,
                                            r,
                                            data,
                                            bug,
                                            precious:
                                                isPreciousBug(bug) ||
                                                trainedPointsOf(save, bug.id) >
                                                    0,
                                          )) {
                                            return;
                                          }
                                          if (!ctx.mounted) return;
                                          final res = await r
                                              .read(
                                                saveControllerProvider.notifier,
                                              )
                                              .disassembleBug(bug.id);
                                          if (!ctx.mounted) return;
                                          if (!res.ok) {
                                            // 실패를 침묵으로 두면 "전설 알이 분해가 안 된다"가
                                            // 버그로 읽힌다 — 사유를 말해 준다.
                                            showCenterToast(
                                              context,
                                              switch (res.error) {
                                                'equipped' =>
                                                  l.disassembleEquipped,
                                                'incubating' =>
                                                  l.disassembleIncubating,
                                                'locked' => l.disassembleLocked,
                                                _ => l.disassembleFailed,
                                              },
                                            );
                                            return;
                                          }
                                          Navigator.pop(ctx);
                                          // 무엇이 얼마나 들어왔는지 **아이콘으로** 보여준다 —
                                          // 재료가 2~32 개라 "분해 완료"만으로는 아무것도 안
                                          // 들어온 것처럼 보인다(2026-09-01 지적).
                                          // 글자보다 아이콘이 어느 재화인지 즉시 갈린다.
                                          final gained = <MaterialKind, int>{
                                            if (res.kind != null)
                                              res.kind!: res.amount,
                                            if (res.jelly > 0)
                                              MaterialKind.jelly: res.jelly,
                                          };
                                          if (!host.mounted) return;
                                          if (gained.isEmpty) {
                                            showCenterToast(
                                              host,
                                              l.disassembleSnack,
                                            );
                                            return;
                                          }
                                          await showRewardPopup(
                                            host,
                                            title: l.disassembleSnack,
                                            icon: Icons.call_split,
                                            iconWidget: gameIcon(
                                              'disassemble',
                                              size: 30,
                                              fallback: Icons.call_split,
                                            ),
                                            materials: gained,
                                          );
                                        },
                                  icon: hatching
                                      ? const Icon(
                                          Icons.hourglass_bottom_rounded,
                                          size: 18,
                                        )
                                      // 그림 `ui/icon/disassemble.webp`(없으면 갈래 아이콘).
                                      : gameIcon(
                                          'disassemble',
                                          size: 20,
                                          fallback: Icons.call_split,
                                          color: const Color(0xFFEF9A9A),
                                        ),
                                  label: Text(
                                    hatching
                                        ? l.incubatingLabel
                                        : l.disassembleAction,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFFEF9A9A),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    side: const BorderSide(
                                      color: Color(0x55EF9A9A),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// 훈련 포인트 요약(사용 / 예산) + 훈련소로 가기(훈련 v2 — 부위 강화 자리를 받는다).
  Widget _trainPointsRow(
    BuildContext ctx,
    GameData data,
    SaveGame save,
    IndividualBug bug,
  ) {
    final l = AppLocalizations.of(ctx);
    final sp = data.species(bug.speciesId);
    final cfg = (data.battleConfig ?? const BattleConfig()).training;
    final rec = bugTrainOf(save, bug, sp, cfg, enhance: data.enhanceConfig);
    final budget = trainBudgetOf(
      save,
      bug,
      sp,
      cfg,
      enhance: data.enhanceConfig,
    );
    return _sectionBox(
      child: Row(
        children: [
          gameIcon(
            'train_point',
            size: 24,
            fallback: Icons.fitness_center_rounded,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l.trainPtSummaryLine('${rec.allocated}', '$budget'),
              key: const ValueKey('bugTrainPoints'),
              style: _rowTitle,
            ),
          ),
          FilledButton(
            key: const ValueKey('bugGoTraining'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFE08A2E),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              minimumSize: const Size(0, 36),
              textStyle: const TextStyle(fontWeight: FontWeight.w900),
            ),
            onPressed: () {
              final nav = Navigator.of(ctx);
              nav.pop();
              nav.push(
                MaterialPageRoute<void>(
                  builder: (_) => TrainingScreen(initialBugId: bug.id),
                ),
              );
            },
            child: Text(l.trainGoCenter),
          ),
        ],
      ),
    );
  }

  Widget _sectionBox({required Widget child}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0x22000000),
      borderRadius: BorderRadius.circular(10),
    ),
    child: child,
  );

  /// "성장·능력치 자세히" 펼치기·접기 줄(2026-11-09) — 누른 값은 기기에 기억한다([PlayPrefs.bugDetailMore]).
  Widget _detailMoreToggle(AppLocalizations l, bool more) => InkWell(
    borderRadius: BorderRadius.circular(10),
    onTap: () => PlayPrefs.instance.setBugDetailMore(!more),
    child: Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0x1AFFFFFF),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              more ? l.bugDetailLess : l.bugDetailMore,
              style: const TextStyle(
                color: kHoney,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Icon(
            more ? Icons.expand_less_rounded : Icons.expand_more_rounded,
            color: kHoney,
          ),
        ],
      ),
    ),
  );

  /// 부상 회복 카드: 회복 중일 때만 표시(남은 시간 + 젤리 즉시회복).
  Widget _injuryCard(
    BuildContext ctx,
    WidgetRef r,
    PetConfig cfg,
    SaveGame save,
    IndividualBug bug,
    DateTime now,
  ) {
    final l = AppLocalizations.of(ctx);
    final until = save.injuredUntil(bug.id);
    if (until == null || !now.isBefore(until)) return const SizedBox.shrink();
    final remaining = until.difference(now);
    final jelly = cfg.injuryJelly(remaining);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: _sectionBox(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      gameImage(
                        'assets/images/ui/icon/injury.webp',
                        width: 18,
                        height: 18,
                        fallback: const Text(
                          '🩹',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          '${l.injuryTitle}  ${_remainLabel(l, remaining)}',
                          style: const TextStyle(
                            color: Color(0xFFEF9A9A),
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(l.injuryDesc, style: _rowSub),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: () async {
                // 결투 탭 회복실(_healWithJelly)과 같은 확인 창.
                if (!await confirmJellySpend(
                  ctx,
                  title: l.injuryHealConfirmTitle,
                  body: l.injuryHealConfirm(jelly),
                  jelly: jelly,
                  actionLabel: l.injuryHealConfirmTitle,
                )) {
                  return;
                }
                if (!ctx.mounted) return;
                final err = await r
                    .read(saveControllerProvider.notifier)
                    .healInjuryResult(bug.id, viaJelly: true);
                if (ctx.mounted && err != null) {
                  _snack(ctx, injuryHealErrorText(l, err));
                }
              },
              style: _pillStyle(const Color(0xFF7E57C2)),
              child: _pillText(l.injuryHealJelly(jelly)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _petEffectCard(
    AppLocalizations l,
    Species sp,
    IndividualBug bug,
    LifeStage stage,
    PetConfig cfg, {
    double trainMult = 1,
  }) {
    // 여기만 `petStatOf` 를 안 쓴다 — 호출부가 **이미 해석한 단계**를 넘기므로
    // (다시 계산하면 같은 화면 안에서 한 프레임 어긋날 수 있다) 단계만 갈아끼운다.
    final c = petContribution((
      // `petStatOf` 와 같은 규칙 — 켜지면 개체 등급이 기여 비율을 정한다.
      grade: cfg.individualGrade.enabled ? bug.individualGrade : sp.grade,
      sizeMult: bug.statMultiplier(sp),
      potential: bug.potential,
      enhanceTotal: 0, // 훈련 v2 — 부위 강화는 trainMult(훈련 포인트)로 이전
      stage: stage,
      level: bug.level,
      trait: bug.trait,
      variant: bug.variant,
      passive: passiveOf(bug, sp, cfg), // 펫 패시브 v2 — 합산과 같은 함수
      trainMult: trainMult,
      rarityMult: cfg.bugRarity.huntMultOf(cfg.rarityOf(bug, sp)),
    ), cfg);
    // 폭은 다른 카드처럼 가득 — 글자 폭만큼만 좁게 떠 있었다(2026-10-15 에뮬 확인).
    return SizedBox(
      width: double.infinity,
      child: _sectionBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.petEffectTitle,
              style: const TextStyle(
                color: _honey,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l.petAtkBonus((c.attack * 100).toStringAsFixed(1)),
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
            Text(
              l.petHpBonus((c.hp * 100).toStringAsFixed(1)),
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  static const _rowTitle = TextStyle(
    color: Colors.white,
    fontWeight: FontWeight.w800,
    fontSize: 13.5,
  );
  static const _rowSub = TextStyle(color: Color(0xB3FFFFFF), fontSize: 11.5);

  /// 혈통 특성 배지. 색으로 계열(공격/방어/양쪽)이 먼저 읽히게 한다.
  Widget _traitBadge(AppLocalizations l, BugTrait t) {
    if (t.isNone) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0x22FFFFFF),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0x33FFFFFF)),
        ),
        child: Text(
          l.traitNoneBadge,
          style: const TextStyle(
            color: Color(0x99FFFFFF),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }
    final c = traitColor(t);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withValues(alpha: 0.75)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          traitIcon(t, size: 13),
          const SizedBox(width: 3),
          Text(
            traitLabel(l, t),
            style: TextStyle(
              color: c,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  /// 돌파 비용 한 줄: 골드 + 재료 종류별 아이콘·수량.
  ///
  /// 재료가 **여러 종류**라는 게 요점이다. 하나로 묶어 '×3' 이라 적으면
  /// 무엇을 모아야 하는지 알 수 없다. 모자란 항목은 빨갛게 칠해, 버튼을
  /// 눌러보기 전에 **무엇이 부족한지** 바로 보이게 한다.
  Widget _breakthroughCost(SaveGame save, int gold, int mat) => Wrap(
    spacing: 10,
    runSpacing: 3,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      _costChip(
        goldIcon(size: 14),
        formatCompact(gold),
        enough: save.gold >= gold,
      ),
      for (final k in kBreakthroughMaterials)
        _costChip(
          materialImage(
            k,
            size: 14,
            fallback: Icon(materialIcon(k), size: 13, color: Colors.white70),
          ),
          formatCompact(mat),
          enough: save.materialCount(k) >= mat,
        ),
    ],
  );

  Widget _costChip(Widget icon, String amount, {required bool enough}) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      icon,
      const SizedBox(width: 3),
      Text(
        amount,
        style: TextStyle(
          color: enough ? const Color(0xE6FFFFFF) : const Color(0xFFFF6B6B),
          fontSize: 11.5,
          fontWeight: enough ? FontWeight.w600 : FontWeight.w800,
        ),
      ),
    ],
  );

  ButtonStyle _pillStyle(Color bg, {Color fg = Colors.white}) =>
      FilledButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        // ⚠️ 비활성 색을 **반드시** 지정한다. 안 주면 다크 배경에 기본 회색이
        //    깔려 "재화가 모자란다"를 알려야 할 글씨가 통째로 안 보인다.
        disabledBackgroundColor: bg.withValues(alpha: 0.30),
        disabledForegroundColor: const Color(0x99FFFFFF),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        minimumSize: const Size(0, 36),
        textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
      );

  /// 알약 버튼 안의 글자 — **줄바꿈 금지**.
  ///
  /// 남은 시간이 1시간을 넘으면 문구가 길어져(`1시간 12분`) 버튼 안에서 두 줄로
  /// 접혔다. 부화 완료(`부화 완료!`)도 마찬가지다(2026-08-30 지적).
  /// 버튼은 높이가 36 고정이라 두 줄이 되면 글자가 잘리고 줄 높이가 흔들린다.
  ///
  /// 자르지 않고 **줄여서** 담는다 — 남은 시간은 잘리면 뜻이 사라진다
  /// ("1시간 1..."). `FittedBox` 가 폭에 맞춰 글꼴만 줄인다.
  Widget _pillText(String text) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(text, maxLines: 1, softWrap: false),
  );

  /// 공용 포맷(`ui/labels.dart`) 로 위임 — 공방·부화기와 모양이 같아야 한다.
  String _remainLabel(AppLocalizations l, Duration d) => remainLabel(l, d);

  void _snack(BuildContext ctx, String text) => showCenterToast(ctx, text);

  /// 수련/돌파 행: 상한 미만이면 골드 수련, 상한 도달이면 돌파(타이머), 진행중이면 즉시완료/수령.
  Widget _trainRow(
    BuildContext ctx,
    WidgetRef r,
    PetConfig cfg,
    SaveGame save,
    IndividualBug bug,
    DateTime now,
  ) {
    final l = AppLocalizations.of(ctx);
    final ctrl = r.read(saveControllerProvider.notifier);
    final ends = bug.breakthroughEndsAt;

    // 돌파 진행 중.
    if (ends != null) {
      final rem = ends.difference(now);
      final done = rem <= Duration.zero;
      // 처음 써 보는 즉시 돌파는 무료(2026-11-12).
      final jellyCost = firstFreeCost(
        save,
        'breakthrough',
        cfg.breakthroughJelly(rem),
      );
      return _sectionBox(
        child: Row(
          children: [
            gameIcon(
              'breakthrough',
              size: 23,
              fallback: Icons.auto_graph,
              color: _honey,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${l.breakthroughTitle} · ${l.breakthroughTier(bug.breakthroughTier + 1)}',
                    style: _rowTitle,
                  ),
                  Text(
                    done
                        ? l.breakthroughDone
                        : l.breakthroughProgress(_remainLabel(l, rem)),
                    style: _rowSub,
                  ),
                ],
              ),
            ),
            done
                ? FilledButton(
                    onPressed: () async {
                      final ok = await ctrl.completeBreakthrough(bug.id);
                      if (ok && ctx.mounted) {
                        _snack(ctx, l.breakthroughDoneSnack);
                      }
                    },
                    style: _pillStyle(_honey, fg: kHoneyInk),
                    child: _pillText(l.breakthroughCollect),
                  )
                : FilledButton.icon(
                    onPressed: () async {
                      if (!await confirmJellySpend(
                        ctx,
                        title: l.breakthroughInstantTitle,
                        body: l.breakthroughInstantConfirm(jellyCost),
                        jelly: jellyCost,
                      )) {
                        return;
                      }
                      if (!ctx.mounted) return;
                      final ok = await ctrl.completeBreakthrough(
                        bug.id,
                        viaJelly: true,
                      );
                      if (ok && ctx.mounted) {
                        _snack(ctx, l.breakthroughDoneSnack);
                      }
                    },
                    icon: gameIcon(
                      'instant',
                      size: 17,
                      fallback: Icons.bolt,
                      color: Colors.white,
                    ),
                    label: Text(
                      jellyCost == 0
                          ? l.firstFreeInstant
                          : l.breakthroughInstant(jellyCost),
                    ),
                    style: _pillStyle(const Color(0xFF2E6DA4)),
                  ),
          ],
        ),
      );
    }

    final tier = bug.breakthroughTier;
    final cap = cfg.levelCap(tier);

    // 일반 수련(상한 미만).
    if (bug.level < cap) {
      final cost = cfg.trainCost(bug.level);
      final can = save.gold >= cost;
      return _sectionBox(
        child: Row(
          children: [
            gameIcon(
              'train_level',
              size: 24,
              fallback: Icons.fitness_center,
              color: const Color(0xFF9CCC65),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${l.trainLevel}  Lv.${bug.level}/$cap · ${l.breakthroughTier(tier + 1)}',
                    style: _rowTitle,
                  ),
                  Text('💰 ${formatCompact(cost)}', style: _rowSub),
                ],
              ),
            ),
            FilledButton(
              onPressed: () async {
                if (!can) {
                  _snack(ctx, l.notEnoughGold);
                  return;
                }
                final ok = await ctrl.trainBug(bug.id);
                if (!ctx.mounted) return;
                if (!ok) {
                  _snack(ctx, l.trainFailed);
                  return;
                }
                AudioService.instance.sfxEnhance();
                _snack(ctx, l.trainSnack);
              },
              style: _pillStyle(_honey, fg: kHoneyInk),
              child: _pillText(l.trainAction),
            ),
            // 골드가 되는 만큼 한 번에(출시 전 점검 — 1레벨씩 80번 가까이 눌러야 했다).
            const SizedBox(width: 6),
            FilledButton(
              key: const ValueKey('trainMaxBtn'),
              onPressed: () async {
                if (!can) {
                  _snack(ctx, l.notEnoughGold);
                  return;
                }
                final n = await ctrl.trainBugMax(bug.id);
                if (!ctx.mounted) return;
                if (n <= 0) {
                  _snack(ctx, l.trainFailed);
                  return;
                }
                AudioService.instance.sfxEnhance();
                _snack(ctx, l.trainMaxSnack(n));
              },
              style: _pillStyle(_honey, fg: kHoneyInk),
              child: _pillText(l.trainMaxAction),
            ),
          ],
        ),
      );
    }

    // 최고 티어 달성.
    if (tier >= cfg.maxTier) {
      return _sectionBox(
        child: Row(
          children: [
            gameIcon(
              'max_grade',
              size: 23,
              fallback: Icons.workspace_premium,
              color: _honey,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '${l.trainLevel} Lv.$cap · ${l.breakthroughMaxed}',
                style: _rowTitle,
              ),
            ),
          ],
        ),
      );
    }

    // 돌파 가능.
    final gold = cfg.breakthroughGoldCost(tier);
    final mat = cfg.breakthroughMatCost(tier);
    final canBreak =
        save.gold >= gold &&
        kBreakthroughMaterials.every((k) => save.materialCount(k) >= mat);
    return _sectionBox(
      child: Row(
        children: [
          gameIcon(
            'breakthrough',
            size: 23,
            fallback: Icons.auto_graph,
            color: _honey,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${l.breakthroughTitle} → ${l.breakthroughTier(tier + 2)}',
                  style: _rowTitle,
                ),
                const SizedBox(height: 3),
                // 재료를 이모지 하나로 묶어 '×3' 이라 적으면 **무엇이 3인지**
                // 알 수 없다(실제로는 키틴·미네랄·수액 각 mat 개). 종류마다
                // 아이콘과 수량을 따로 그리고, 모자란 건 빨갛게 표시한다.
                _breakthroughCost(save, gold, mat),
                const SizedBox(height: 2),
                Text(
                  '⏱${_remainLabel(l, Duration(seconds: researchScaledSeconds(cfg.breakthroughDuration(tier), r.read(gameDataProvider).requireValue.researchFxOf(save), ResearchEffect.trainTime)))}',
                  style: _rowSub,
                ),
              ],
            ),
          ),
          FilledButton(
            onPressed: () async {
              if (!canBreak) {
                _snack(ctx, l.notEnoughMaterials);
                return;
              }
              final ok = await ctrl.breakthrough(bug.id);
              if (ok && ctx.mounted) {
                _snack(ctx, l.breakthroughStartedSnack);
              }
            },
            style: _pillStyle(_honey, fg: kHoneyInk),
            child: _pillText(l.breakthroughDo),
          ),
        ],
      ),
    );
  }

  Widget _evolveRow(
    BuildContext ctx,
    WidgetRef r,
    PetConfig petCfg,
    SaveGame save,
    IndividualBug bug,
    Species? species,
    LifeStage effStage,
    DateTime now,
  ) {
    final l = AppLocalizations.of(ctx);
    final rem =
        stageRemaining(bug.stage, bug.stageSince, now, petCfg) ?? Duration.zero;
    return _sectionBox(
      child: Row(
        children: [
          gameIcon(
            'growth',
            size: 23,
            fallback: Icons.spa,
            color: const Color(0xFF9CCC65),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.evolveTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
                Text(
                  effStage.isFinal
                      ? l.evolveMaxed
                      : (rem <= Duration.zero
                            ? l.evolveReady
                            : l.evolveNext(
                                _mmss(rem),
                                stageLabel(l, effStage.next, species),
                              )),
                  style: const TextStyle(
                    color: Color(0xB3FFFFFF),
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          if (!effStage.isFinal)
            FilledButton.icon(
              onPressed: () async {
                if (!await confirmJellySpend(
                  ctx,
                  title: l.evolveAccelTitle,
                  body: l.evolveAccelConfirm(
                    petCfg.accelerateJelly,
                    stageLabel(l, effStage.next, species),
                  ),
                  jelly: petCfg.accelerateJelly,
                  actionLabel: l.accelerateAction,
                )) {
                  return;
                }
                if (!ctx.mounted) return;
                r
                    .read(saveControllerProvider.notifier)
                    .accelerateEvolution(bug.id);
              },
              icon: jellyIcon(size: 16),
              label: Text('${l.accelerateAction} ${petCfg.accelerateJelly}'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2E6DA4),
                minimumSize: const Size(0, 36),
              ),
            ),
        ],
      ),
    );
  }

  Widget _synthRow(
    BuildContext ctx,
    WidgetRef r,
    PetConfig petCfg,
    SaveGame save,
    IndividualBug bug,
  ) {
    final l = AppLocalizations.of(ctx);
    final maxed = bug.potential >= petCfg.synthMaxPotential;
    // 보호(장착·부화 중·이색·투자)를 뺀 **실제 재료 수**. 예전엔 보호를 빼지 않고
    // 세어서, 버튼이 켜졌는데 아무 일도 안 일어나거나 지켜야 할 개체가 사라졌다.
    final have = r
        .read(saveControllerProvider.notifier)
        .synthFodderCount(save, bug.id, bug.speciesId);
    final need = petCfg.synthFodder;
    final can = !maxed && have >= need;
    return _sectionBox(
      child: Row(
        children: [
          gameIcon(
            'star_up',
            size: 23,
            fallback: Icons.auto_awesome_motion,
            color: _honey,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.synthTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
                Text(
                  maxed ? l.synthMaxed : l.synthDesc(have, need),
                  style: const TextStyle(
                    color: Color(0xB3FFFFFF),
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          FilledButton(
            onPressed: () async {
              if (!can) {
                _snack(ctx, l.notEnoughMaterials);
                return;
              }
              final ctrl = r.read(saveControllerProvider.notifier);
              // ⚠️ **무엇이 사라지는지 먼저 보여준다.** 확인 없이 지우던 시절에
              // 이색·수련한 개체가 조용히 재료로 쓰였다(2026-09-25 제보).
              final fodder = ctrl.synthFodderFor(bug.id);
              if (fodder.length < need) {
                _snack(ctx, l.notEnoughMaterials);
                return;
              }
              final locale = Localizations.localeOf(ctx).languageCode;
              final data = r.read(gameDataProvider).value;
              final go = await showGameDialog<bool>(
                ctx,
                title: l.synthConfirmTitle,
                icon: Icons.auto_awesome_motion,
                subtitle: l.synthConfirm,
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final f in fodder)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          '· ${data?.speciesById[f.speciesId]?.name.resolve(locale) ?? f.speciesId}'
                          '  ★${f.potential} · ${f.sizeMm.toStringAsFixed(1)}mm',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                  ],
                ),
                actions: [
                  gameDialogButton(
                    l.actionCancel,
                    () => Navigator.pop(ctx, false),
                    primary: false,
                  ),
                  gameDialogButton(l.synthDo, () => Navigator.pop(ctx, true)),
                ],
              );
              if (go != true || !ctx.mounted) return;
              final ok = await ctrl.synthesize(bug.id);
              if (ok && ctx.mounted) _snack(ctx, l.synthSnack);
            },
            style: FilledButton.styleFrom(
              backgroundColor: kHoney,
              foregroundColor: kHoneyInk,
              minimumSize: const Size(0, 36),
            ),
            child: Text(l.synthDo),
          ),
        ],
      ),
    );
  }
}

/// 곤충 상세의 개체 정보(오행·성별·기질·주특기·크기). 두 칸씩 나란히.
Widget _bugInfoCard(
  AppLocalizations l,
  Species sp,
  IndividualBug bug, {
  int trainLv = 0,
  // 알이면 크기(내 값·배율)와 훈련 줄을 숨긴다(2026-10-14 사장님 확정 — 능력치 숫자는 부화 뒤 공개).
  bool hideStats = false,
}) {
  Widget cell(String k, Widget v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        // 이름 칸 — 영어 "Specialty"·"Training" 이 46px 에서 단어 중간에 꺾였다.
        SizedBox(
          width: 58,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              k,
              maxLines: 1,
              style: const TextStyle(color: Color(0xB3FFFFFF), fontSize: 11.5),
            ),
          ),
        ),
        Expanded(child: v),
      ],
    ),
  );
  Widget val(String t, [Color c = Colors.white]) => Text(
    t,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(color: c, fontSize: 12.5, fontWeight: FontWeight.w900),
  );
  // 크기 줄은 길어서(영어) 두 줄까지 — 한 줄이면 핵심인 "×배율"이 잘렸다.
  Widget val2(String t) => Text(
    t,
    maxLines: 2,
    overflow: TextOverflow.ellipsis,
    style: const TextStyle(
      color: Colors.white,
      fontSize: 12.5,
      fontWeight: FontWeight.w900,
    ),
  );
  Widget withIcon(Widget icon, Widget text) => Row(
    children: [
      icon,
      const SizedBox(width: 4),
      Flexible(child: text),
    ],
  );
  final mult = bug.statMultiplier(sp);
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(10, 6, 10, 7),
    decoration: BoxDecoration(
      color: const Color(0x22000000),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: cell(
                l.bugInfoElement,
                withIcon(
                  elementIcon(bug.element, size: 14),
                  val(elementLabel(l, bug.element), elementColor(bug.element)),
                ),
              ),
            ),
            Expanded(
              child: cell(
                l.bugInfoSex,
                withIcon(sexArt(bug.sex, size: 14), val(sexLabel(l, bug.sex))),
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: cell(
                l.bugInfoTemperament,
                withIcon(
                  temperamentIcon(bug.temperament, size: 14),
                  val(temperamentLabel(l, bug.temperament)),
                ),
              ),
            ),
            Expanded(
              child: cell(
                l.bugInfoSpecialty,
                val(specialtyLabel(l, sp.specialty)),
              ),
            ),
          ],
        ),
        cell(
          l.bugInfoSize,
          val2(
            // 종 범위는 종 정보라 그대로 둔다 — 이 알의 크기와 배율만 가린다.
            hideStats
                ? l.eggSizeHidden(
                    sp.sizeRangeFor(bug.sex).min.toStringAsFixed(0),
                    sp.sizeRangeFor(bug.sex).max.toStringAsFixed(0),
                  )
                : l.bugInfoSizeDetail(
                    bug.sizeMm.toStringAsFixed(1),
                    sp.sizeRangeFor(bug.sex).min.toStringAsFixed(0),
                    sp.sizeRangeFor(bug.sex).max.toStringAsFixed(0),
                    mult.toStringAsFixed(2),
                  ),
          ),
        ),
        // 훈련소 단계 합(결투 능력치) — 훈련소에서와 같은 표기. 알은 훈련할 수 없으니 뺀다.
        if (!hideStats)
          cell(
            l.trainingCenter,
            withIcon(
              gameIcon(
                'train_point',
                size: 14,
                fallback: Icons.star_rounded,
                color: const Color(0xFF8FD8FF),
              ),
              val(
                trainLv > 0 ? l.trainPtShort('$trainLv') : l.trainingNoneShort,
                trainLv > 0 ? const Color(0xFF8FD8FF) : const Color(0xB3FFFFFF),
              ),
            ),
          ),
        // 이색 — 값은 종류(무지개·알비노). 예전엔 "이색 | 이색"으로 같은 말이 두 번 보였다.
        if (bug.variant != BugVariant.none)
          cell(
            l.dexVariant,
            val(
              bug.variant == BugVariant.rainbow
                  ? l.variantRainbow
                  : l.variantAlbino,
              const Color(0xFFE0A020),
            ),
          ),
      ],
    ),
  );
}

/// 곤충 상세의 잠금 버튼 — 켜면 **밝은 회색** 자물쇠(2026-10-02 사장님: 노랑은 안 보였다), 끄면 흐린 열린 자물쇠.
Widget _lockButton(
  BuildContext ctx,
  WidgetRef r,
  AppLocalizations l,
  bool locked,
  String bugId,
) => Tooltip(
  message: locked ? l.bugUnlock : l.bugLock,
  child: InkWell(
    borderRadius: BorderRadius.circular(20),
    onTap: () async {
      final now = await r
          .read(saveControllerProvider.notifier)
          .toggleBugLock(bugId);
      if (ctx.mounted) {
        final gradeOn = individualGradeOn(
          r.read(gameDataProvider).requireValue,
        );
        showCenterToast(
          ctx,
          now
              ? (gradeOn ? l.bugLockedToastGrade : l.bugLockedToast)
              : l.bugUnlockedToast,
        );
      }
    },
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: locked ? const Color(0xCC3A3A3A) : const Color(0x22FFFFFF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: locked ? const Color(0xFFE0E0E0) : const Color(0x44FFFFFF),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            locked ? Icons.lock_rounded : Icons.lock_open_rounded,
            size: 20,
            color: locked ? const Color(0xFFF2F2F2) : Colors.white60,
          ),
          Text(
            locked ? l.bugLocked : l.bugLock,
            style: TextStyle(
              color: locked ? const Color(0xFFF2F2F2) : Colors.white60,
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    ),
  ),
);

/// 곤충 상세의 "희귀도 올리기 n/3" 버튼(1.0.22). 재료가 모자라면 무엇이 몇 마리 필요한지 알려 준다.
Widget _rarityUpButton(
  BuildContext ctx,
  WidgetRef r,
  GameData data,
  IndividualBug bug,
  Species sp,
) {
  final l = AppLocalizations.of(ctx);
  final pet = data.petConfig!;
  // 곤충 양분 게이지(2026-11-09) — 켜져 있으면 3마리 규칙 대신 게이지 버튼.
  if (pet.bugRarity.worthOn) return _rarityFeedButton(ctx, r, data, bug, sp);
  final save = r.watch(saveControllerProvider).requireValue;
  final cur = bugRarityOf(data, bug, sp);
  final need = pet.bugRarity.upFodder;
  final maxed = cur == Grade.legendary;
  final have = maxed
      ? 0
      : rarityUpFodder(save, bug, pet, data.speciesById).length;
  final ready = !maxed && have >= need;
  return InkWell(
    key: const ValueKey('rarityUpBtn'),
    borderRadius: BorderRadius.circular(10),
    onTap: () async {
      if (maxed) {
        showCenterToast(ctx, l.rarityUpMax);
        return;
      }
      if (!ready) {
        showCenterToast(ctx, l.rarityUpNeed(need, gradeLabel(l, cur), have));
        return;
      }
      final next = Grade.values[cur.index + 1];
      // 재료로 쓰일 곤충을 미리 보여 준다(출시 전 점검 — 자동으로 고르는데 무엇이 사라지는지 몰랐다).
      final locale = Localizations.localeOf(ctx).languageCode;
      final fodder = rarityUpFodder(
        save,
        bug,
        pet,
        data.speciesById,
      ).take(need).toList();
      final ok = await showGameDialog<bool>(
        ctx,
        title: l.rarityUpTitle,
        iconWidget: gameIcon(
          'nutrient',
          size: 40,
          fallback: Icons.auto_awesome_rounded,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.rarityUpConfirm(need, gradeLabel(l, cur), gradeLabel(l, next)),
              style: const TextStyle(
                color: Color(0xDDFFFFFF),
                fontSize: 13,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l.rarityUpFodderHead,
              style: const TextStyle(color: Color(0x99FFFFFF), fontSize: 11.5),
            ),
            for (final f in fodder)
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Row(
                  children: [
                    bugStageImage(
                      f.speciesId,
                      f.stage,
                      size: 26,
                      sex: f.sex,
                      fallback: bugAvatar(sp, size: 22),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${sp.name.resolve(locale)} Lv.${f.level} · '
                        // 개체 등급은 "등급"을 붙인다 — 희귀도 올리기 창이라 맨이름이면 희귀도로 읽혔다(출시 전 점검).
                        '${l.igGradeLabel} ${gradeLabel(l, shownGrade(data, f, sp))} · '
                        '${formatSizeMm(f.sizeMm)}mm',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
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
          gameDialogButton(l.actionClose, () => Navigator.pop(ctx, false)),
          gameDialogButton(l.rarityUpGo, () => Navigator.pop(ctx, true)),
        ],
      );
      if (ok != true || !ctx.mounted) return;
      final res = await r
          .read(saveControllerProvider.notifier)
          .rarityUpBug(bug.id);
      if (!ctx.mounted) return;
      if (res.isOk) {
        AudioService.instance.sfxRare();
        showCenterToast(ctx, l.rarityUpDone(gradeLabel(l, next)));
      } else if (res.error == 'offline') {
        showCenterToast(ctx, l.rarityNeedOnline);
      } else if (res.error == 'no_fodder') {
        // 창을 연 사이 재료가 바뀌었을 수 있다 — 지금 개수를 다시 센다.
        final now = rarityUpFodder(
          r.read(saveControllerProvider).requireValue,
          bug,
          pet,
          data.speciesById,
        ).length;
        showCenterToast(ctx, l.rarityUpNeed(need, gradeLabel(l, cur), now));
      } else {
        showCenterToast(ctx, l.igGradeFailed);
      }
    },
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: ready ? const Color(0x33EBA52F) : const Color(0x22FFFFFF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: ready ? const Color(0xFFEBA52F) : const Color(0x44FFFFFF),
        ),
      ),
      child: Text(
        maxed ? l.rarityUpMax : l.rarityUpBtn(have, need),
        style: TextStyle(
          color: ready ? const Color(0xFFFFD27A) : const Color(0xAAFFFFFF),
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );
}

/// 곤충 양분 게이지 버튼(2026-11-09 사장님 확정) — "양분 12 / 16" + 막대. 누르면 다음 단계까지·전부 먹이기를 고른다.
/// 재료는 core_save `rarityFeedPlan`(같은 종 · 이 곤충 이하 희귀도 · 가치 작은 것부터) — 사라질 곤충을 먼저 보여 준다.
Widget _rarityFeedButton(
  BuildContext ctx,
  WidgetRef r,
  GameData data,
  IndividualBug bug,
  Species sp,
) {
  final l = AppLocalizations.of(ctx);
  final pet = data.petConfig!;
  final cfg = pet.bugRarity;
  final save = r.watch(saveControllerProvider).requireValue;
  final cur = bugRarityOf(data, bug, sp);
  final maxed = cur == Grade.legendary;
  final worth = bugRarityWorth(bug, cfg);
  final next = maxed ? cur : Grade.values[cur.index + 1];
  final goal = cfg.worthOfRarity(next);
  final toNext = maxed
      ? const <IndividualBug>[]
      : rarityFeedPlan(save, bug, pet, data.speciesById, toNext: true);
  final ready = toNext.isNotEmpty;
  final base = cfg.worthOfRarity(cur);
  final frac = maxed || goal <= base
      ? 1.0
      : ((worth - base) / (goal - base)).clamp(0.0, 1.0);
  return InkWell(
    key: const ValueKey('rarityUpBtn'),
    borderRadius: BorderRadius.circular(10),
    onTap: () async {
      // 전설 희귀도라도 정수 흡수(2026-11-09) 뒤엔 등급 양분을 위해 먹인다.
      if (maxed && !essenceAbsorbed(data)) {
        showCenterToast(ctx, l.rarityUpMax);
        return;
      }
      final all = rarityFeedPlan(
        save,
        bug,
        pet,
        data.speciesById,
        toNext: false,
      );
      if (all.isEmpty) {
        showCenterToast(ctx, l.rarityFeedNone);
        return;
      }
      int sum(List<IndividualBug> xs) =>
          xs.fold(worth, (a, f) => a + bugFeedValue(f, cfg));
      final allTo = cfg.rarityForWorth(sum(all));
      final locale = Localizations.localeOf(ctx).languageCode;
      final go = await showGameDialog<bool>(
        ctx,
        title: l.rarityFeedTitle,
        iconWidget: gameIcon(
          'nutrient',
          size: 40,
          fallback: Icons.auto_awesome_rounded,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.rarityFeedBody,
              style: const TextStyle(
                color: Color(0xDDFFFFFF),
                fontSize: 13,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l.rarityFeedGauge(worth, goal, gradeLabel(l, next)),
              style: const TextStyle(
                color: Color(0xFFFFD27A),
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l.rarityUpFodderHead,
              style: const TextStyle(color: Color(0x99FFFFFF), fontSize: 11.5),
            ),
            // 전부 먹이기 기준으로 보여 준다(다음 단계까지는 이 목록의 앞쪽 [toNext] 마리).
            for (final f in all.take(12))
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(
                  '${sp.name.resolve(locale)} · '
                  '${gradeLabel(l, bugRarityOf(data, f, sp))} · '
                  '+${bugFeedValue(f, cfg)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            if (all.length > 12)
              Text(
                '… +${all.length - 12}',
                style: const TextStyle(color: Color(0x99FFFFFF), fontSize: 12),
              ),
            const SizedBox(height: 6),
            Text(
              l.rarityFeedNote,
              style: const TextStyle(color: Color(0x99FFFFFF), fontSize: 11),
            ),
          ],
        ),
        actions: [
          gameDialogButton(
            l.actionClose,
            () => Navigator.pop(ctx),
            primary: false,
          ),
          if (ready)
            gameDialogButton(
              l.rarityFeedToNext(toNext.length, gradeLabel(l, next)),
              () => Navigator.pop(ctx, true),
              primary: false,
            ),
          gameDialogButton(
            l.rarityFeedAll(all.length, gradeLabel(l, allTo)),
            () => Navigator.pop(ctx, false),
          ),
        ],
      );
      if (go == null || !ctx.mounted) return;
      final res = await r
          .read(saveControllerProvider.notifier)
          .rarityFeedBug(bug.id, toNext: go);
      if (!ctx.mounted) return;
      if (!res.isOk) {
        showCenterToast(
          ctx,
          res.error == 'offline' ? l.rarityNeedOnline : l.igGradeFailed,
        );
        return;
      }
      final to = Grade.fromKeyOrNull(res.extra['to'] as String? ?? '') ?? cur;
      final gradeGot = res.extra['grade'] as int? ?? 0;
      if (to.index > cur.index) {
        AudioService.instance.sfxRare();
        showCenterToast(ctx, l.rarityUpDone(gradeLabel(l, to)));
      } else if (maxed) {
        showCenterToast(ctx, l.rarityFeedGrade(gradeGot));
      } else {
        final w = res.extra['worth'] as int? ?? worth;
        showCenterToast(ctx, l.rarityFeedStored(w, goal));
      }
    },
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: ready ? const Color(0x33EBA52F) : const Color(0x22FFFFFF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: ready ? const Color(0xFFEBA52F) : const Color(0x44FFFFFF),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            maxed ? l.rarityUpMax : l.rarityWorthBtn(worth, goal),
            style: TextStyle(
              color: ready ? const Color(0xFFFFD27A) : const Color(0xAAFFFFFF),
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (!maxed) ...[
            const SizedBox(height: 3),
            SizedBox(
              width: 96,
              height: 4,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: frac,
                  backgroundColor: const Color(0x33FFFFFF),
                  color: const Color(0xFFEBA52F),
                ),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

/// 짝짓기 확인 창의 산란 시간 — 어미 희귀도 + 스킨 단축(연구 단축은 호출부가 곱한다).
int _breedPreviewSeconds(GameData data, SaveGame save, IndividualBug mother) {
  final sp = data.species(mother.speciesId);
  final sec = data.petConfig!.breedingDuration(bugRarityOf(data, mother, sp));
  return data.iapConfig?.skinnedBreedSeconds(sec, save.ownedSkins, sp.id) ??
      sec;
}
