import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/providers.dart';
import '../../domain/save_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/art.dart';
import '../../ui/bug_grade.dart';
import '../../ui/format.dart';
import '../../ui/game_dialog.dart';
import '../../ui/safe_grid.dart';
import '../../ui/labels.dart';
import '../../ui/skins.dart';
import '../../ui/tier_label.dart';
import '../../ui/toast.dart';
import '../../ui/colors.dart';
import 'size_rank_dialog.dart';

const _honey = kHoney;

/// 도감(§2.1) — 종 20개의 **영구 기록**.
///
/// 왜 필요한가: 채집함에 50~100마리를 모으는데 실제로 쓰이는 건 6마리(펫 3 +
/// 결투 3)뿐이고, 나머지는 합성 재료나 분해감이었다. 수집 게임인데 수집이
/// 보상되지 않았다. 도감은 곤충이 사라져도 남으므로 **모으는 행위 자체**에
/// 보상을 걸 수 있는 유일한 축이다.
class DexScreen extends ConsumerWidget {
  const DexScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final data = ref.watch(gameDataProvider).requireValue;
    final save = ref.watch(saveControllerProvider).requireValue;
    final cfg = data.dexConfig;
    final locale = Localizations.localeOf(context).languageCode;
    final all = dexSpecies(data.allSpecies);
    final run = data.runConfig;
    // 보스 수집(2026-09-15) — 사냥터 구조가 아니면 탭 자체가 없다.
    final bosses = run == null
        ? const <String>{}
        : collectedBosses(save, run, data.roadmapConfig);
    final bossSlots = run != null && run.zoneMode
        ? bossDexSlots(run)
        : const <({int tier, int zone, String id})>[];

    final claimable = cfg == null
        ? const <DexMilestone>[]
        : cfg.claimable(
            save.dexDiscovered,
            save.dexConqueredWith(cfg.conquerLevel),
            save.claimedDex,
            bosses: bosses.length,
            variants: save.dexVariants,
          );

    final setStages = cfg == null
        ? const <String, int>{}
        : dexSetStages(save, cfg);

    final bugGrid = GridView.builder(
      padding: EdgeInsets.fromLTRB(
        12,
        12,
        12,
        12 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        // 폭 비율로 잡으면 넓은 폰에서 칸 아래가 비었다 — 내용 높이(그림 + 이름 두 줄 + 크기)에 맞춘다.
        mainAxisExtent: 90 + MediaQuery.textScalerOf(context).scale(50),
      ),
      itemCount: all.length,
      itemBuilder: (context, i) =>
          _tile(context, l, locale, all[i], save.dex[all[i].id]),
    );
    // 받기 버튼만 세 탭에 늘 — 진행도 막대는 곤충 탭에만(보스·세트 수는 탭 이름에 있다).
    final claim = claimable.isEmpty
        ? const SizedBox.shrink()
        : _claimBar(context, ref, l, claimable);
    final bugTab = Column(
      children: [
        _summary(l, save, cfg, all.length),
        if ((run?.wildWishChance ?? 0) > 0)
          _wishLine(l, locale, data.speciesById[save.wildWish], run!),
        const Divider(height: 1, color: Color(0x22FFFFFF)),
        Expanded(child: SafeGrid(child: bugGrid)),
      ],
    );

    if (bossSlots.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(l.dexTitle)),
        body: Column(
          children: [
            claim,
            Expanded(child: bugTab),
          ],
        ),
      );
    }
    final sets = cfg?.sets ?? const <DexSet>[];
    return DefaultTabController(
      length: sets.isEmpty ? 2 : 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.dexTitle),
          bottom: TabBar(
            indicatorColor: _honey,
            labelColor: _honey,
            unselectedLabelColor: const Color(0x99FFFFFF),
            tabs: [
              Tab(text: '${l.dexTabBugs} ${save.dexDiscovered}/${all.length}'),
              Tab(
                text: '${l.dexTabBosses} ${bosses.length}/${bossSlots.length}',
              ),
              if (sets.isNotEmpty)
                Tab(
                  text:
                      '${l.dexTabSets} '
                      '${sets.fold(0, (a, s) => a + s.stageOf(setStages))}'
                      '/${sets.length * cfg!.setStages.length}',
                ),
            ],
          ),
        ),
        body: Column(
          children: [
            claim,
            Expanded(
              child: TabBarView(
                children: [
                  bugTab,
                  _bossList(
                    context,
                    l,
                    locale,
                    data.roadmapConfig,
                    bosses,
                    bossSlots,
                  ),
                  if (sets.isNotEmpty)
                    _setList(
                      context,
                      l,
                      locale,
                      data.speciesById,
                      cfg!,
                      save,
                      setStages,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 도감 세트(2026-12-27) — 다음 단계를 채운 종은 밝게, 아직인 종은 흐리게 + 남은 것.
  Widget _setList(
    BuildContext context,
    AppLocalizations l,
    String locale,
    Map<String, Species> byId,
    DexConfig cfg,
    SaveGame save,
    Map<String, int> stages,
  ) => ListView(
    padding: EdgeInsets.fromLTRB(
      12,
      10,
      12,
      12 + MediaQuery.viewPaddingOf(context).bottom,
    ),
    children: [
      Row(
        children: [
          gameIcon(
            'dex_set',
            size: 24,
            fallback: Icons.collections_bookmark_rounded,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l.dexSetsHint,
              style: const TextStyle(color: Color(0xB3FFFFFF), fontSize: 11.5),
            ),
          ),
        ],
      ),
      for (final s in cfg.sets) _setCard(l, locale, byId, cfg, save, s, stages),
    ],
  );

  Widget _setCard(
    AppLocalizations l,
    String locale,
    Map<String, Species> byId,
    DexConfig cfg,
    SaveGame save,
    DexSet s,
    Map<String, int> stages,
  ) {
    final stage = s.stageOf(stages);
    final done = stage >= cfg.setStages.length;
    final next = done ? null : cfg.setStages[stage];
    // 지금 채우는 단계(다 채웠으면 마지막 단계) 기준으로 종마다 됐는지 본다.
    final target = done ? stage : stage + 1;
    bool met(String id) => (stages[id] ?? 0) >= target;
    final n = s.species.where(met).length;
    final wins = speciesDuelWins(save);
    final grade = potentialText(l, next?.potential ?? 1, true);
    final goal = next == null
        ? ''
        : stage == 0
        ? l.dexSetGoal1(cfg.conquerLevel)
        : next.potential >= kPotentialMax
        ? l.dexSetGoalMax(grade, next.wins)
        : l.dexSetGoal(grade, next.wins);
    String bonus(int at) => passiveText(
      l,
      SpeciesPassive(statKey: s.stat.key, value: cfg.setValueAt(s, at)),
    );
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: stage > 0 ? const Color(0x33EBA52F) : const Color(0x22000000),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: done ? _honey : const Color(0x22FFFFFF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  s.name.resolve(locale),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
              ),
              if (stage > 0) ...[
                Text(
                  l.dexSetStage(stage),
                  style: const TextStyle(
                    color: Color(0xFF9BE07A),
                    fontWeight: FontWeight.w900,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Text(
                '$n/${s.species.length}',
                style: const TextStyle(
                  color: _honey,
                  fontWeight: FontWeight.w900,
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          if (stage > 0)
            Text(
              '✓ ${bonus(stage)}',
              style: const TextStyle(
                color: Color(0xFF9BE07A),
                fontWeight: FontWeight.w800,
                fontSize: 12.5,
              ),
            ),
          Text(
            next == null
                ? l.dexSetDone
                : '${l.dexSetNext(goal)}'
                      ' → ${bonus(target)}',
            style: const TextStyle(
              color: Color(0xB3FFFFFF),
              fontWeight: FontWeight.w700,
              fontSize: 11.5,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final id in s.species)
                if (byId[id] case final sp?)
                  SizedBox(
                    width: 58,
                    child: Column(
                      children: [
                        Opacity(
                          opacity: met(id) ? 1 : 0.35,
                          child: bugStageImage(
                            id,
                            LifeStage.adult,
                            size: 44,
                            fallback: bugAvatar(sp, size: 40),
                          ),
                        ),
                        fitWord(
                          sp.name.resolve(locale),
                          maxLines: 3,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                        ),
                        if (next != null && stage == 0)
                          _need(
                            'Lv.${save.dex[id]?.maxLevel ?? 0}/${cfg.conquerLevel}',
                            met(id),
                          )
                        else if (next != null) ...[
                          _need(
                            save.dex[id] == null
                                ? '—'
                                : potentialText(
                                    l,
                                    save.dex[id]!.maxPotential,
                                    true,
                                  ),
                            (save.dex[id]?.maxPotential ?? 0) >= next.potential,
                          ),
                          _need(
                            l.dexSetWins(
                              (wins[id] ?? 0).clamp(0, next.wins),
                              next.wins,
                            ),
                            (wins[id] ?? 0) >= next.wins,
                          ),
                        ],
                      ],
                    ),
                  ),
            ],
          ),
        ],
      ),
    );
  }

  /// 종 칸 아래 작은 줄 — 채운 조건은 초록, 남은 조건은 꿀색.
  Widget _need(String text, bool ok) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      ok ? '✓ $text' : text,
      style: TextStyle(
        color: ok ? const Color(0xFF9BE07A) : _honey,
        fontSize: 10,
        fontWeight: FontWeight.w800,
      ),
    ),
  );

  /// 보스 수집 — 난이도마다 11칸. 안 잡은 보스는 **검은 실루엣**(2026-09-15 확정).
  Widget _bossList(
    BuildContext context,
    AppLocalizations l,
    String locale,
    RoadmapConfig? roadmap,
    Set<String> got,
    List<({int tier, int zone, String id})> slots,
  ) {
    final tiers = <int>{for (final b in slots) b.tier}.toList()..sort();
    return ListView(
      padding: EdgeInsets.fromLTRB(
        12,
        10,
        12,
        12 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      children: [
        Text(
          l.dexBossHint,
          style: const TextStyle(color: Color(0x99FFFFFF), fontSize: 11.5),
        ),
        for (final t in tiers) ...[
          const SizedBox(height: 12),
          _bossTierHeader(l, t, [
            for (final b in slots)
              if (b.tier == t) b,
          ], got),
          const SizedBox(height: 6),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 4,
            crossAxisSpacing: 6,
            mainAxisSpacing: 6,
            childAspectRatio: 0.8,
            children: [
              for (final b in slots)
                if (b.tier == t)
                  _bossTile(
                    context,
                    l,
                    locale,
                    b,
                    roadmap?.boss(b.id),
                    got.contains(b.id),
                  ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _bossTierHeader(
    AppLocalizations l,
    int tier,
    List<({int tier, int zone, String id})> inTier,
    Set<String> got,
  ) {
    final n = inTier.where((b) => got.contains(b.id)).length;
    return Row(
      children: [
        Text(
          tierName(l, tier),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 14,
          ),
        ),
        const Spacer(),
        Text(
          '$n/${inTier.length}',
          style: TextStyle(
            color: n == inTier.length ? const Color(0xFFCE7AE0) : _honey,
            fontWeight: FontWeight.w900,
            fontSize: 12.5,
          ),
        ),
      ],
    );
  }

  /// 보스 그림. 미수집이면 같은 그림을 까맣게 — 모양만 보이고 정체는 감춘다.
  Widget _bossArt(String id, double w, double h, bool found) {
    final art = gameImage(
      'assets/images/bosses/$id.webp',
      width: w,
      height: h,
      fallback: const Icon(Icons.bug_report_rounded, color: Color(0x55FFFFFF)),
    );
    if (found) return art;
    return ColorFiltered(
      colorFilter: const ColorFilter.mode(Color(0xFF0E1A0B), BlendMode.srcIn),
      child: art,
    );
  }

  String _bossWhere(AppLocalizations l, RunConfig run, int tier, int zone) =>
      '${tierName(l, tier)} · '
      '${run.isFinalZone(zone) ? l.zoneFinalLabel : l.zoneLabel(zone)}';

  Widget _bossTile(
    BuildContext context,
    AppLocalizations l,
    String locale,
    ({int tier, int zone, String id}) b,
    BossInfo? info,
    bool found,
  ) {
    final run = ProviderScope.containerOf(
      context,
    ).read(gameDataProvider).requireValue.runConfig!;
    final isFinal = run.isFinalZone(b.zone);
    return GestureDetector(
      onTap: () => showGameDialog<void>(
        context,
        title: found ? (info?.name.resolve(locale) ?? '') : '???',
        subtitle: _bossWhere(l, run, b.tier, b.zone),
        icon: Icons.menu_book_rounded,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 140, child: _bossArt(b.id, 200, 140, found)),
            const SizedBox(height: 10),
            Text(
              found ? (info?.desc.resolve(locale) ?? '') : l.dexBossNotFound,
              style: const TextStyle(
                color: Color(0xB3FFFFFF),
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ],
        ),
        actions: [gameDialogButton(l.actionClose, popOnTap(context))],
      ),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: found ? const Color(0x22000000) : const Color(0x2EFFFFFF),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: found
                ? (isFinal ? const Color(0xFFCE7AE0) : _honey)
                : const Color(0x22FFFFFF),
            width: found ? 1.4 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(height: 50, child: _bossArt(b.id, 60, 50, found)),
            const SizedBox(height: 2),
            Text(
              isFinal ? l.zoneFinalLabel : l.zoneLabel(b.zone),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: found ? _honey : const Color(0x66FFFFFF),
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              found ? (info?.name.resolve(locale) ?? '') : '???',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: found ? Colors.white : const Color(0x66FFFFFF),
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 곤충 탭 요약 — 발견·정복·이색 진행도 + 지금 붙은 영구 보너스.
  Widget _summary(
    AppLocalizations l,
    SaveGame save,
    DexConfig? cfg,
    int total,
  ) {
    final discovered = save.dexDiscovered;
    final conquered = save.dexConqueredWith(cfg?.conquerLevel ?? 1);
    final cap = cfg?.bonusSpeciesCap ?? 0;
    final conqueredBonus = conquered.clamp(0, cap);
    final discoveredBonus = discovered.clamp(0, cap);
    return Container(
      color: const Color(0xFF15200D),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _bar(
                  l.dexDiscovered,
                  discovered,
                  total,
                  const Color(0xFF6FCF6F),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: _bar(l.dexConquered, conquered, total, _honey)),
              const SizedBox(width: 10),
              // 이색은 1/300 이라 정복보다 훨씬 긴 목표다 — 머리에 띄워야
              // "아직 0/20 이네"가 계속 눈에 밟힌다(수집 게임의 제일 긴 축).
              Expanded(
                child: _bar(
                  l.dexVariant,
                  save.dexVariants,
                  total,
                  const Color(0xFFCE7AE0),
                ),
              ),
            ],
          ),
          if (cfg != null) ...[
            const SizedBox(height: 8),
            // 지금 붙어 있는 영구 보너스 — "모으면 세진다"가 숫자로 보여야 한다.
            Text(
              l.dexBonusSummary(
                (cfg.attackPerConquer * conqueredBonus * 100).toStringAsFixed(
                  1,
                ),
                (cfg.hpPerConquer * conqueredBonus * 100).toStringAsFixed(1),
                (cfg.rewardPerDiscover * discoveredBonus * 100).toStringAsFixed(
                  1,
                ),
              ),
              style: const TextStyle(color: Color(0xB3FFFFFF), fontSize: 11.5),
            ),
          ],
        ],
      ),
    );
  }

  Widget _claimBar(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l,
    List<DexMilestone> claimable,
  ) => Container(
    color: const Color(0xFF15200D),
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
    width: double.infinity,
    child: FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: _honey,
        foregroundColor: kHoneyInk,
      ),
      onPressed: () async {
        final got = await ref
            .read(saveControllerProvider.notifier)
            .claimDexMilestones();
        if (!context.mounted || got.isEmpty) return;
        final gold = got.fold<int>(0, (a, m) => a + m.gold);
        final jelly = got.fold<int>(0, (a, m) => a + m.jelly);
        final fossil = got.fold<int>(0, (a, m) => a + m.fossil);
        final text = l.dexClaimedSnack(formatCompact(gold), jelly);
        showCenterToast(
          context,
          fossil > 0 ? '$text\n${l.dexClaimedFossil(fossil)}' : text,
        );
      },
      icon: const Icon(Icons.card_giftcard_rounded, size: 18),
      label: Text(l.dexClaim(claimable.length)),
    ),
  );

  Widget _bar(String label, int now, int total, Color color) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Text(
            label,
            style: const TextStyle(color: Color(0xB3FFFFFF), fontSize: 11.5),
          ),
          const Spacer(),
          Text(
            '$now/$total',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
      const SizedBox(height: 3),
      ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: LinearProgressIndicator(
          value: total <= 0 ? 0 : (now / total).clamp(0.0, 1.0),
          minHeight: 6,
          backgroundColor: const Color(0x33FFFFFF),
          valueColor: AlwaysStoppedAnimation(color),
        ),
      ),
    ],
  );

  /// 정복 기준 수련 레벨(`dex.json → conquerLevel`). 설정을 못 읽으면 1(옛 기준).
  int _needLevel(BuildContext context) =>
      ProviderScope.containerOf(
        context,
      ).read(gameDataProvider).value?.dexConfig?.conquerLevel ??
      1;

  /// 종 칸 하나. 미발견은 **실루엣**으로 — 뭐가 남았는지는 보이되 정체는 감춘다.
  Widget _tile(
    BuildContext context,
    AppLocalizations l,
    String locale,
    Species sp,
    DexEntry? entry,
  ) {
    final found = entry != null;
    final conquered = entry?.conquered(_needLevel(context)) ?? false;
    final variant = entry?.variantFound ?? false;
    // 곤충 희귀도(1.0.22) — 종에 희귀도가 없으니 칸 테두리는 그 종으로 얻은 **최고 희귀도** 색(없으면 회색).
    final rarityOn =
        ProviderScope.containerOf(
          context,
        ).read(gameDataProvider).value?.petConfig?.bugRarity.enabled ??
        false;
    final frameColor = rarityOn
        ? (entry?.maxRarity == null
              ? const Color(0xFF8A8F94)
              : gradeColor(entry!.maxRarity!))
        : gradeColor(sp.grade);
    // 한 종을 **끝까지** 모았는가 = 발견 + 정복 + 이색. 하나씩 채워 나가는
    // 느낌을 주려면 "완료"라는 종착점이 눈에 보여야 한다(2026-08-31 지시).
    final complete = found && conquered && variant;
    final art = bugStageImage(
      sp.id,
      LifeStage.adult,
      size: 54,
      fallback: bugAvatar(sp, size: 46),
    );
    final cfg = ProviderScope.containerOf(
      context,
    ).read(gameDataProvider).value?.dexConfig;
    final big = found && cfg != null && isBigCatch(entry, sp, cfg);
    final tile = GestureDetector(
      onTap: () => _detail(context, l, locale, sp, entry),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          // 완료 칸은 배경까지 바꾼다 — 테두리만으로는 격자에서 안 읽힌다.
          // 못 만난 종은 밝은 판에 — 검은 실루엣이 어두운 바탕에 묻혔다.
          color: complete
              ? const Color(0x33CE7AE0)
              : found
              ? const Color(0x22000000)
              : const Color(0x2EFFFFFF),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: complete
                ? const Color(0xFFCE7AE0)
                : conquered
                ? _honey
                : frameColor.withValues(alpha: found ? 0.7 : 0.18),
            width: complete ? 2 : (conquered ? 1.6 : 1.2),
          ),
          boxShadow: complete
              ? [
                  BoxShadow(
                    color: const Color(0xFFCE7AE0).withValues(alpha: 0.35),
                    blurRadius: 10,
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 54,
              child: found
                  // 이색을 얻은 종은 도감 그림도 그 색으로 — 곤충이 사라져도
                  // "이 종의 이색을 가졌었다"가 눈에 남는다.
                  ? (variant
                        // 이색 기록이 있으면 **스킨과 같은 연출**(색+후광+반짝임)로
                        // 그린다 — 색만 바꾸면 "그림이 이상하다"로 읽힌다.
                        ? SkinAura(
                            effect: 'rainbow',
                            size: 54,
                            child: ColorFiltered(
                              colorFilter: bugSkinFilter('rainbow')!,
                              child: art,
                            ),
                          )
                        : art)
                  // 미발견: 같은 실루엣을 까맣게 칠한다. 크기·형태만 보이고
                  // 무슨 곤충인지는 모른다 — "뭐가 남았지"를 궁금하게 만든다.
                  : ColorFiltered(
                      colorFilter: const ColorFilter.mode(
                        Color(0xFF0E1A0B),
                        BlendMode.srcIn,
                      ),
                      child: art,
                    ),
            ),
            const SizedBox(height: 3),
            Text(
              found ? sp.name.resolve(locale) : '???',
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: found ? Colors.white : const Color(0x66FFFFFF),
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 1),
            // 알로만 만난 종은 크기 기록이 없다(2026-10-14 — 알 크기는 부화 뒤 공개).
            // 암수 최대를 성별 아이콘과 함께(2026-10-24 §12 암수 — 사장님: 채집함과 같은 아이콘).
            FittedBox(
              fit: BoxFit.scaleDown,
              child: found && (entry.maxSizeMm > 0 || entry.maxSizeMmF > 0)
                  ? _sexSizes(entry, fontSize: 10.5)
                  : Text(
                      '—',
                      style: TextStyle(
                        color: found ? _honey : const Color(0x44FFFFFF),
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
            // 진행 표식 — 무엇이 남았는지가 칸에서 바로 읽혀야 "하나씩
            // 모아 가는" 느낌이 난다. 완료는 왕관 하나로 갈음한다.
            SizedBox(
              height: 14,
              child: complete
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        gameImage(
                          'assets/images/ui/icon/dex_crown.webp',
                          width: 14,
                          height: 14,
                          fallback: const Text(
                            '👑',
                            style: TextStyle(fontSize: 11),
                          ),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          l.dexCompleteShort,
                          style: const TextStyle(
                            color: Color(0xFFCE7AE0),
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (conquered)
                          gameIcon(
                            'dex_conquer',
                            size: 14,
                            fallback: Icons.verified_rounded,
                          ),
                        if (variant)
                          gameImage(
                            'assets/images/ui/icon/variant_shiny.webp',
                            width: 13,
                            height: 13,
                            fallback: const Text(
                              '✨',
                              style: TextStyle(fontSize: 10),
                            ),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
    if (!big) return tile;
    return Stack(
      fit: StackFit.expand,
      children: [
        tile,
        Positioned(top: 4, right: 4, child: _bigStamp(l, 24)),
      ],
    );
  }

  /// "대물" 도장(2026-12-27) — 최대 크기에 가까운 개체를 잡아 본 종. 표시만(능력치 없음).
  Widget _bigStamp(AppLocalizations l, double size) => Semantics(
    label: l.dexBig,
    child: gameIcon(
      'dex_big',
      size: size,
      fallback: Icons.workspace_premium_rounded,
    ),
  );

  static String _pct(double v) => '${(v * 100).round()}%';

  /// 찾는 곤충 한 줄(2026-12-28) — 정한 종 또는 정하는 법.
  Widget _wishLine(
    AppLocalizations l,
    String locale,
    Species? wish,
    RunConfig run,
  ) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
    child: Row(
      children: [
        if (wish != null) ...[
          bugStageImage(
            wish.id,
            LifeStage.adult,
            size: 26,
            fallback: bugAvatar(wish, size: 24),
          ),
          const SizedBox(width: 6),
        ],
        Expanded(
          child: Text(
            wish == null
                ? l.wildWishNone(_pct(run.wildWishChance))
                : l.wildWishOn(
                    wish.name.resolve(locale),
                    _pct(run.wildWishChance),
                  ),
            style: TextStyle(
              color: wish == null ? const Color(0xB3FFFFFF) : _honey,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );

  /// 상세 창의 "찾는 곤충으로 정하기" — 아직 야생에 안 나오는 종이면 언제부터인지.
  Widget _wishButton(BuildContext context, AppLocalizations l, Species sp) =>
      Consumer(
        builder: (context, ref, _) {
          final run = ref.watch(gameDataProvider).value?.runConfig;
          final save = ref.watch(saveControllerProvider).value;
          if (save == null || (run?.wildWishChance ?? 0) <= 0) {
            return const SizedBox.shrink();
          }
          if (sp.wildFromTier > save.topTier) {
            return Text(
              l.wildWishLater,
              style: const TextStyle(color: Color(0x99FFFFFF), fontSize: 12),
            );
          }
          final on = save.wildWish == sp.id;
          return SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('wildWish'),
              onPressed: () => ref
                  .read(saveControllerProvider.notifier)
                  .setWildWish(on ? null : sp.id),
              icon: Icon(
                on ? Icons.close_rounded : Icons.search_rounded,
                size: 16,
              ),
              label: Text(on ? l.wildWishClear : l.wildWishSet),
              style: OutlinedButton.styleFrom(
                foregroundColor: _honey,
                side: const BorderSide(color: Color(0x66EBA52F)),
              ),
            ),
          );
        },
      );

  void _detail(
    BuildContext context,
    AppLocalizations l,
    String locale,
    Species sp,
    DexEntry? entry,
  ) {
    final found = entry != null;
    final need = _needLevel(context);
    final container = ProviderScope.containerOf(context);
    final dexCfg = container.read(gameDataProvider).value?.dexConfig;
    // 개체 등급(2026-10-11) — 켜지면 "최고 포텐셜 N★" 대신 "최고 등급 이름".
    final gradeOn =
        ProviderScope.containerOf(
          context,
        ).read(gameDataProvider).value?.petConfig?.individualGrade.enabled ??
        false;
    // 곤충 희귀도(1.0.22) — 켜지면 종 희귀도 대신 이 종으로 얻은 최고 희귀도를 보여 준다.
    final rarityOn =
        ProviderScope.containerOf(
          context,
        ).read(gameDataProvider).value?.petConfig?.bugRarity.enabled ??
        false;
    // 패시브 종류도 업데이트 전 곤충까지 곤충마다(`legacyRandom`) — 종 패시브 줄을 감춘다.
    final legacyRandom =
        ProviderScope.containerOf(
          context,
        ).read(gameDataProvider).value?.petConfig?.passiveV2.legacyRandom ??
        false;
    // 펫 패시브 v2(2026-10-14) — 켜지면 패시브는 개체마다 달라 종 하나로 말할 수 없다.
    final passiveV2On =
        ProviderScope.containerOf(
          context,
        ).read(gameDataProvider).value?.petConfig?.passiveV2.enabled ??
        false;
    showGameDialog<void>(
      context,
      title: found ? sp.name.resolve(locale) : '???',
      icon: Icons.menu_book_rounded,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!found)
            Text(
              sp.wildFromTier > 0 ? l.dexNotFoundLater : l.dexNotFound,
              style: const TextStyle(color: Color(0x99FFFFFF), height: 1.4),
            )
          else ...[
            // 켜지면 종 등급은 "종 희귀도"다 — 등급 이름만 두면 개체 등급처럼 읽힌다.
            // 곤충 희귀도(1.0.22)가 켜지면 종에는 희귀도가 없다 — 이 줄 대신 아래 "최고 희귀도" 줄.
            if (!rarityOn)
              Text(
                gradeOn
                    ? l.igSpeciesRarity(gradeLabel(l, sp.grade))
                    : gradeLabel(l, sp.grade),
                style: TextStyle(
                  color: gradeColor(sp.grade),
                  fontWeight: FontWeight.w900,
                  fontSize: 12.5,
                ),
              ),
            if (sp.desc != null) ...[
              const SizedBox(height: 6),
              Text(
                sp.desc!.resolve(locale),
                style: const TextStyle(
                  color: Color(0xB3FFFFFF),
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
            ],
            const SizedBox(height: 10),
            // 암수 최대를 성별 아이콘과 함께(2026-10-24 §12 암수).
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Text(
                    l.dexMaxSize,
                    style: const TextStyle(
                      color: Color(0x99FFFFFF),
                      fontSize: 12,
                    ),
                  ),
                  const Spacer(),
                  if (entry.maxSizeMm > 0 || entry.maxSizeMmF > 0)
                    // 좁은 시트·큰 글씨에서 넘치지 않게 줄인다(2026-10-25 점검).
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: _sexSizes(entry, fontSize: 12.5),
                      ),
                    )
                  else
                    const Text(
                      '—',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                ],
              ),
            ),
            _wishButton(context, l, sp),
            // 종별 최대 크기 순위(2026-11-10) — 발견한 종만.
            if (found)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => showSizeRankDialog(
                    context,
                    sp.id,
                    sp.name.resolve(locale),
                  ),
                  icon: const Icon(Icons.leaderboard_rounded, size: 15),
                  label: Text(l.sizeRankButton),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFFFD977),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ),
            gradeOn
                ? _row(
                    l.igDexMaxGrade,
                    potentialText(l, entry.maxPotential, true),
                  )
                : _row(l.dexMaxPotential, '${entry.maxPotential}★'),
            if (rarityOn)
              _row(
                l.dexBestRarity,
                entry.maxRarity == null ? '—' : gradeLabel(l, entry.maxRarity!),
              ),
            if (dexCfg != null)
              _row(
                l.dexBigStamp,
                isBigCatch(entry, sp, dexCfg)
                    ? l.dexConqueredYes
                    : l.dexBigNeed((dexCfg.bigSizeRatio * 100).round()),
              ),
            _row(
              l.dexDuelWins,
              '${speciesDuelWins(container.read(saveControllerProvider).requireValue)[sp.id] ?? 0}',
            ),
            // 미달이면 **얼마나 남았는지** 보여준다 — "아니오"만 뜨면 무엇을
            // 해야 하는지 알 수 없다(수련 레벨이 기준이라는 걸 화면에서 처음 본다).
            _row(
              l.dexConquered,
              entry.conquered(need)
                  ? l.dexConqueredYes
                  : l.dexConquerNeed(need, entry.maxLevel),
            ),
            _row(
              l.dexVariant,
              entry.variantFound ? l.dexConqueredYes : l.dexConqueredNo,
            ),
            if (entry.conquered(need) && entry.variantFound) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0x33CE7AE0),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFCE7AE0)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    gameImage(
                      'assets/images/ui/icon/dex_crown.webp',
                      width: 18,
                      height: 18,
                      fallback: const Text(
                        '👑',
                        style: TextStyle(fontSize: 12.5),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        l.dexComplete,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFFE9C2FF),
                          fontWeight: FontWeight.w900,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
          // 패시브는 **미발견이어도 보여준다** — "이 종을 잡으면 뭐가 좋은지"가
          // 보여야 도감이 목표가 된다. 정체(이름·생김새)만 감춘다.
          if (sp.passive != null || passiveV2On) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0x22EBA52F),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _honey.withValues(alpha: 0.6)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    passiveV2On ? l.passiveCardTitle : l.speciesPassiveTitle,
                    style: const TextStyle(
                      color: Color(0x99FFFFFF),
                      fontSize: 10.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  if (passiveV2On) ...[
                    Text(
                      l.dexPassiveV2,
                      style: const TextStyle(
                        color: _honey,
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    ),
                    // 업데이트 전 곤충은 종 패시브 **종류**를 그대로 가진다(크기는 새 규칙).
                    if (sp.passive != null && !legacyRandom) ...[
                      const SizedBox(height: 2),
                      Text(
                        l.dexPassiveLegacy(
                          passiveKindLabel(l, sp.passive!.statKey),
                        ),
                        style: const TextStyle(
                          color: Color(0xCCFFFFFF),
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ] else
                    Text(
                      passiveText(l, sp.passive!),
                      style: const TextStyle(
                        color: _honey,
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                  const SizedBox(height: 2),
                  Text(
                    l.speciesPassiveHint,
                    style: const TextStyle(
                      color: Color(0x99FFFFFF),
                      fontSize: 10.5,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
      actions: [gameDialogButton(l.actionClose, popOnTap(context))],
    );
  }

  /// 암수 최대 크기 — 성별 아이콘(채집함 칸과 같은 `sexIcon`) + mm, 기록이 있는 성별만.
  Widget _sexSizes(DexEntry entry, {required double fontSize}) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (entry.maxSizeMm > 0) ...[
        sexArt(Sex.male, size: fontSize + 2),
        Text(
          formatSizeMm(entry.maxSizeMm),
          style: TextStyle(
            color: _honey,
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
      if (entry.maxSizeMm > 0 && entry.maxSizeMmF > 0) const SizedBox(width: 5),
      if (entry.maxSizeMmF > 0) ...[
        sexArt(Sex.female, size: fontSize + 2),
        Text(
          formatSizeMm(entry.maxSizeMmF),
          style: TextStyle(
            color: _honey,
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ],
  );

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0x99FFFFFF), fontSize: 12),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 12.5,
          ),
        ),
      ],
    ),
  );
}
