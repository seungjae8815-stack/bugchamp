import 'dart:math' as math;

import 'package:core_models/core_models.dart' show ChatRules, MaterialKind;
import 'package:core_run/core_run.dart' show GuildWarCard;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/guild_service.dart';
import '../../domain/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/art.dart';
import '../../ui/labels.dart';
import '../../ui/format.dart';
import '../../ui/game_dialog.dart';
import '../../ui/toast.dart';
import '../../ui/colors.dart';
import 'guild_art.dart';
import 'guild_boss_tab.dart' show guildBossErrorText;
import 'guild_screen.dart' show guildDisplayName;

const _honey = kHoney;
const _dim = Color(0x99FFFFFF);
const _green = Color(0xFF9CE37D);
const _red = Color(0xFFE57373);

String guildWarThemeLabel(AppLocalizations l, String? theme) => switch (theme) {
  'breed' => l.guildWarBreed,
  'forge' => l.guildWarForge,
  'hunt' => l.guildWarHunt,
  'duel' => l.guildWarDuel,
  'train' => l.guildWarTrain,
  'boss' => l.guildWarBoss,
  _ => l.guildWarClash,
};

/// [gradeOn] = 개체 등급이 켜졌나 — 켜지면 합성이 없어지고 등급 올리기가 그 점수를 받는다.
String guildWarThemeHint(
  AppLocalizations l,
  String? theme, {
  bool gradeOn = false,
  double forgeBase = 0.05,
}) => switch (theme) {
  'breed' => gradeOn ? l.guildWarBreedHintGrade : l.guildWarBreedHint,
  'forge' => l.guildWarForgeHint((1 / forgeBase).round()),
  'hunt' => l.guildWarHuntHint,
  'duel' => l.guildWarDuelHint,
  'train' => l.guildWarTrainHint,
  'boss' => l.guildWarBossHint,
  _ => l.guildWarClashHint,
};

/// 일차 그림 — `war_<테마>`(breed·forge·hunt·duel·train·boss·clash, `guild.json → war.days[].theme`).
/// 없는 그림은 뜻이 같은 게임 그림으로, 그것도 없으면 글리프 — 파일만 넣으면 뜬다.
Widget guildWarThemeIcon(String? theme, {double size = 22, Color? color}) {
  final t = theme ?? 'clash';
  final icon = switch (t) {
    'breed' => Icons.egg_rounded,
    'forge' => Icons.hardware_rounded,
    'hunt' => Icons.track_changes_rounded,
    'duel' => Icons.sports_mma_rounded,
    'train' => Icons.fitness_center_rounded,
    'boss' => Icons.pest_control_rounded,
    _ => Icons.flash_on_rounded,
  };
  final glyph = Icon(icon, size: size * 0.8, color: color ?? _dim);
  final near = switch (t) {
    'forge' => 'icon/forge_auto',
    'duel' => 'nav/battle',
    'train' => 'icon/train_point',
    'boss' => 'guild/tab_boss',
    _ => null,
  };
  return guildArt(
    'war_$t',
    size: size,
    fallback: near == null
        ? glyph
        : gameImage(
            'assets/images/ui/$near.webp',
            width: size,
            height: size,
            fallback: glyph,
          ),
  );
}

String guildTierLabel(AppLocalizations l, String tier) => switch (tier) {
  'silver' => l.leagueSilver,
  'gold' => l.leagueGold,
  'platinum' => l.leaguePlatinum,
  'diamond' => l.leagueDiamond,
  _ => l.leagueBronze,
};

String guildWarCardName(AppLocalizations l, String card) => switch (card) {
  GuildWarCard.focus => l.guildWarCardFocus,
  GuildWarCard.disrupt => l.guildWarCardDisrupt,
  _ => l.guildWarCardStakes,
};

Widget _cardArt(String card, {double height = 64}) => guildArt(
  'card_$card',
  width: height * 0.75,
  height: height,
  fallback: Icon(Icons.style_rounded, color: _honey, size: height * 0.6),
);

/// 지난주 승리 깃발.
Widget _winFlag() => guildArt(
  'win_flag',
  size: 24,
  fallback: const Icon(Icons.flag_rounded, color: _honey, size: 20),
);

/// 주간 길드전 탭(docs/design_guild.md §4). 보일 때 한 번 새로 받는다(주기 조회 없음).
class GuildWarTab extends ConsumerStatefulWidget {
  const GuildWarTab({super.key, required this.visible});
  final bool visible;

  @override
  ConsumerState<GuildWarTab> createState() => _GuildWarTabState();
}

class _GuildWarTabState extends ConsumerState<GuildWarTab> {
  bool _busy = false;

  @override
  void didUpdateWidget(GuildWarTab old) {
    super.didUpdateWidget(old);
    if (widget.visible && !old.visible) {
      ref.read(guildWarProvider.notifier).refresh();
    }
  }

  Future<void> _claim() async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    final r = await ref.read(guildWarProvider.notifier).claim();
    if (!mounted) return;
    setState(() => _busy = false);
    showCenterToast(
      context,
      r.error == null
          ? l.guildWarClaimed(_rewardText(l, r.coins, r.jelly, r.fossil))
          : guildBossErrorText(l, r.error!),
    );
  }

  Future<void> _plan(Future<String?> Function(GuildWarController c) run) async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    final err = await run(ref.read(guildWarProvider.notifier));
    if (!mounted) return;
    setState(() => _busy = false);
    showCenterToast(context, switch (err) {
      null => l.guildWarPlanSaved,
      'too_late' || 'card_used' => l.guildWarPlanLate,
      'forbidden' => l.guildErrForbidden,
      'notice_invalid' => l.guildErrNoticeInvalid,
      _ => l.guildErrGeneric,
    });
  }

  /// 카드 설명 + (길드장·부길드장이면) 걸 날 고르기.
  Future<void> _openCard(GuildWarView v, String card) async {
    final l = AppLocalizations.of(context);
    final war = ref.read(gameDataProvider).value?.guildConfig.war;
    final now = v.mineCards.indexOf(card) + 1; // 0 = 안 걸었다
    final locked = now > 0 && now <= v.day;
    final days = [
      if (v.canPlan && !locked)
        for (var d = GuildWarCard.firstDay; d <= GuildWarCard.lastDay; d++)
          if (d > v.day) d,
    ];
    // 0 = 빼기.
    final pick = await showGameDialog<int>(
      context,
      title: guildWarCardName(l, card),
      iconWidget: _cardArt(card, height: 72),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(switch (card) {
            GuildWarCard.focus => l.guildWarCardFocusDesc(
              ((war?.cardFocus ?? 0) * 100).round(),
            ),
            GuildWarCard.disrupt => l.guildWarCardDisruptDesc,
            _ => l.guildWarCardStakesDesc(war?.cardStakes ?? 0),
          }, style: const TextStyle(color: Colors.white, height: 1.4)),
          const SizedBox(height: 8),
          Text(
            l.guildWarCardRule,
            style: const TextStyle(color: _dim, fontSize: 12, height: 1.4),
          ),
          const SizedBox(height: 10),
          for (final d in days)
            Builder(
              builder: (ctx) {
                final other = v.mineCardOn(d);
                return Material(
                  type: MaterialType.transparency,
                  child: ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: guildWarThemeIcon(_themeOf(d), color: _honey),
                    title: Text(
                      l.guildWarDayOf(d, guildWarThemeLabel(l, _themeOf(d))),
                      style: const TextStyle(color: Colors.white),
                    ),
                    // 다른 카드가 걸린 날을 고르면 그 카드와 바뀐다.
                    subtitle: other == null || other == card
                        ? null
                        : Text(
                            l.guildWarCardReplaces(guildWarCardName(l, other)),
                            style: const TextStyle(color: _red, fontSize: 11.5),
                          ),
                    trailing: d == now
                        ? const Icon(Icons.check_rounded, color: _green)
                        : const Icon(Icons.chevron_right_rounded, color: _dim),
                    onTap: () => Navigator.of(ctx).pop(d),
                  ),
                );
              },
            ),
          if (now > 0 && days.isNotEmpty)
            Builder(
              builder: (ctx) => TextButton(
                onPressed: () => Navigator.of(ctx).pop(0),
                child: Text(l.guildWarCardClear),
              ),
            ),
        ],
      ),
      actions: [gameDialogButton(l.actionClose, popOnTap(context))],
    );
    if (pick == null || !mounted || pick == now) return;
    await _plan(
      (c) => pick == 0 ? c.setCard(now, null) : c.setCard(pick, card),
    );
  }

  Future<void> _openLineup(GuildWarView v) async {
    final l = AppLocalizations.of(context);
    final rules =
        ref.read(gameDataProvider).value?.chatRules ?? const ChatRules();
    final at = {for (final (i, u) in v.lineup.indexed) u: i};
    final order = [...?ref.read(guildProvider).value?.members]
      ..sort((a, b) {
        final x = at[a.userId] ?? v.lineup.length;
        final y = at[b.userId] ?? v.lineup.length;
        return x != y ? x - y : b.power.compareTo(a.power);
      });
    final picked = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xF2141F0E),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => SafeArea(
          child: SizedBox(
            height: MediaQuery.sizeOf(ctx).height * 0.75,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.guildWarLineup,
                    style: const TextStyle(
                      color: _honey,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l.guildWarLineupHint,
                    style: const TextStyle(
                      color: _dim,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                  Expanded(
                    child: ReorderableListView(
                      buildDefaultDragHandles: false,
                      onReorderItem: (from, to) =>
                          set(() => order.insert(to, order.removeAt(from))),
                      children: [
                        for (final (i, m) in order.indexed)
                          ReorderableDragStartListener(
                            key: ValueKey(m.userId),
                            index: i,
                            child: ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: Text(
                                '${i + 1}',
                                style: const TextStyle(
                                  color: _honey,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              title: Text(
                                rules.maskNickname(
                                  m.nickname,
                                  fallback: l.nicknameFallback,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    l.profileCombatPower(
                                      formatCompact(m.power),
                                    ),
                                    style: const TextStyle(
                                      color: _honey,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Icon(
                                    Icons.drag_handle_rounded,
                                    color: _dim,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.of(ctx).pop(const []),
                          child: Text(l.guildWarLineupReset),
                        ),
                      ),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => Navigator.of(
                            ctx,
                          ).pop([for (final m in order) m.userId]),
                          child: Text(l.actionSave),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    await _plan((c) => c.setLineup(picked));
  }

  Future<void> _editNote(GuildWarView v) async {
    final l = AppLocalizations.of(context);
    final input = TextEditingController(text: v.note?.body);
    final ok = await showGameDialog<bool>(
      context,
      title: l.guildWarNote,
      icon: Icons.edit_rounded,
      content: TextField(
        controller: input,
        autofocus: true,
        maxLength: ref
            .read(gameDataProvider)
            .value
            ?.guildConfig
            .war
            .noteMaxLength,
        maxLines: 3,
        style: const TextStyle(color: Colors.white, fontSize: 13.5),
        decoration: InputDecoration(
          hintText: l.guildWarNoteHint,
          hintMaxLines: 3,
          hintStyle: const TextStyle(color: Color(0x55FFFFFF)),
          filled: true,
          fillColor: const Color(0x22000000),
          border: const OutlineInputBorder(),
          counterStyle: const TextStyle(color: Color(0x66FFFFFF)),
        ),
      ),
      actions: [
        gameDialogButton(
          l.actionCancel,
          popOnTap(context, false),
          primary: false,
        ),
        gameDialogButton(l.guildSave, popOnTap(context, true)),
      ],
    );
    // 폐기하지 않는다 — 닫히는 애니메이션 중에도 입력칸이 쓴다.
    if (ok != true || !mounted) return;
    await _plan((c) => c.setNote(input.text));
  }

  /// 오늘의 작전 글. 없으면 쓸 수 있는 사람에게만 보인다.
  Widget _note(AppLocalizations l, GuildWarView v) {
    final n = v.note;
    final rules =
        ref.read(gameDataProvider).value?.chatRules ?? const ChatRules();
    final by = ref
        .read(guildProvider)
        .value
        ?.members
        .where((m) => m.userId == n?.by)
        .firstOrNull;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 6, 4, 8),
      decoration: BoxDecoration(
        color: const Color(0x22EBA52F),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.guildWarNote,
                  style: const TextStyle(
                    color: _honey,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              if (v.canPlan)
                TextButton(
                  key: const ValueKey('guildWarNoteEdit'),
                  onPressed: _busy ? null : () => _editNote(v),
                  style: TextButton.styleFrom(foregroundColor: _honey),
                  child: Text(
                    n == null ? l.guildWarNoteWrite : l.guildWarNoteEdit,
                  ),
                )
              else
                const SizedBox(height: 32),
            ],
          ),
          Text(
            n == null ? l.guildWarNoteHint : rules.mask(n.body),
            style: TextStyle(
              color: n == null ? _dim : Colors.white,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          if (n != null)
            Text(
              [
                if (by != null)
                  rules.maskNickname(by.nickname, fallback: l.nicknameFallback),
                l.guildWarNoteDay(n.day),
              ].join(' · '),
              style: const TextStyle(color: _dim, fontSize: 11, height: 1.6),
            ),
        ],
      ),
    );
  }

  /// 작전 — 카드(누르면 설명·날 고르기)와 7일차 출전 순서.
  Widget _plans(AppLocalizations l, GuildWarView v) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.guildWarCards,
          style: const TextStyle(color: _honey, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final card in GuildWarCard.all)
              // 야생 길드는 카드를 안 써서 방해가 헛수다.
              if (!(v.virtual && card == GuildWarCard.disrupt))
                Expanded(
                  child: InkWell(
                    key: ValueKey('guildWarCard:$card'),
                    onTap: _busy ? null : () => _openCard(v, card),
                    child: Column(
                      children: [
                        Opacity(
                          opacity: v.mineCards.contains(card) ? 1 : 0.55,
                          child: _cardArt(card),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          guildWarCardName(l, card),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          v.mineCards.contains(card)
                              ? l.guildWarCardOn(v.mineCards.indexOf(card) + 1)
                              : l.guildWarCardFree,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: v.mineCards.contains(card) ? _green : _dim,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ),
        // 야생 길드의 7일차 팀은 우리 순서를 따라와서 순서를 정할 이유가 없다.
        if (v.canPlan && !v.virtual && v.day < 7)
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton(
              onPressed: _busy ? null : () => _openLineup(v),
              style: OutlinedButton.styleFrom(
                foregroundColor: _honey,
                side: const BorderSide(color: _honey),
              ),
              child: Text(l.guildWarLineup),
            ),
          ),
      ],
    ),
  );

  String _rewardText(AppLocalizations l, int coins, int jelly, int fossil) => [
    l.guildWarCoins(coins),
    if (jelly > 0) '${materialLabel(l, MaterialKind.jelly)} $jelly',
    if (fossil > 0) '${materialLabel(l, MaterialKind.fossil)} $fossil',
  ].join(' · ');

  /// 야생 길드 이름(guild.json) — 모르는 id(새 서버)면 물음표.
  String _wildName(String? id, String locale) {
    final guilds = ref
        .read(gameDataProvider)
        .value
        ?.guildConfig
        .war
        .wild
        .guilds;
    final g = guilds?.where((g) => g.id == id).firstOrNull;
    return g?.name[locale] ?? g?.name['ko'] ?? '?';
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(guildWarProvider);
    final v = async.value;
    if (v == null && !async.hasError) {
      return const Center(child: CircularProgressIndicator());
    }
    if (v == null || !v.available) {
      return Center(
        child: TextButton(
          onPressed: () => ref.invalidate(guildWarProvider),
          child: Text(l.guildUnavailable, textAlign: TextAlign.center),
        ),
      );
    }
    final now = ref.read(clockProvider).now().toUtc();
    final rules =
        ref.watch(gameDataProvider).value?.chatRules ?? const ChatRules();
    String nick(Object? n) =>
        rules.maskNickname('${n ?? ''}', fallback: l.nicknameFallback);
    final claim = v.claimable;
    final result = v.result;
    final locale = Localizations.localeOf(context).languageCode;
    final species = ref.watch(gameDataProvider).value?.speciesById;
    final war = ref.watch(gameDataProvider).value?.guildConfig.war;
    final myEmblem = ref.watch(guildProvider).value?.guild?.emblemShown;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        12,
        8,
        12,
        12 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      children: [
        Text(
          l.guildWarTier(guildTierLabel(l, v.tier), v.gr),
          style: const TextStyle(color: _honey, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        if (v.note != null || v.canPlan) _note(l, v),
        if (claim != null)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
            decoration: BoxDecoration(
              color: const Color(0x2255C7F2),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0x8855C7F2)),
            ),
            child: Row(
              children: [
                guildCoinIcon(size: 22),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l.guildWarReward(
                      claim.won ? l.guildWarWin : l.guildWarLose,
                      _rewardText(l, claim.coins, claim.jelly, claim.fossil),
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                FilledButton(
                  onPressed: _busy ? null : _claim,
                  child: Text(l.guildMissionClaim),
                ),
              ],
            ),
          ),
        if (!v.open)
          Text(
            v.startWeek.isEmpty
                ? l.guildWarClosed
                : l.guildWarOpensOn(_dateLabel(context, v.startWeek)),
            style: const TextStyle(color: _dim, height: 1.4),
          )
        else if (!v.hasMatch)
          Text(
            l.guildWarNeedMembers(v.minMembers),
            style: const TextStyle(color: _dim, height: 1.4),
          )
        else ...[
          // 대진 — 우리 문장 VS 상대 문장(모르면 물음표).
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (myEmblem != null)
                GuildEmblem(
                  key: const ValueKey('guildWarEmblem:mine'),
                  emblem: myEmblem,
                  size: 48,
                ),
              if (v.flag) _winFlag(),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  'VS',
                  style: TextStyle(
                    color: _honey,
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                  ),
                ),
              ),
              if (v.opponentFlag) _winFlag(),
              if (v.opponentEmblem case final e?)
                GuildEmblem(
                  key: const ValueKey('guildWarEmblem:opponent'),
                  emblem: e,
                  size: 48,
                )
              else
                const Icon(Icons.help_outline_rounded, color: _dim, size: 40),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            v.virtual
                ? l.guildWarVsWild(_wildName(v.wild, locale))
                : l.guildWarVs(
                    v.opponent == null
                        ? '?'
                        : guildDisplayName(l, rules, v.opponent!),
                  ),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            [
              l.guildWarDayOf(v.day, guildWarThemeLabel(l, v.theme)),
              // 1~6일차는 오늘 점수 마감(KST 09시 = UTC 자정), 7일차는 이번 주 끝.
              if (v.day >= 1 && v.day < 7)
                l.guildWarDayLeft(
                  guildTimeLeft(
                    l,
                    DateTime.utc(
                      now.year,
                      now.month,
                      now.day + 1,
                    ).difference(now),
                  ),
                )
              else if (v.endsAt != null)
                l.guildMissionReset(
                  guildTimeLeft(l, v.endsAt!.difference(now)),
                ),
            ].join(' · '),
            style: const TextStyle(color: _dim, fontSize: 12),
          ),
          // 7일차 결과 — 아래로 내리지 않아도 이겼는지 보이게 맨 위에.
          if (result != null) ...[
            const SizedBox(height: 12),
            Text(
              result['draw'] == true
                  ? l.guildWarDraw
                  : (result['won'] == true ? l.guildWarWin : l.guildWarLose),
              style: TextStyle(
                color: result['won'] == true
                    ? _green
                    : (result['draw'] == true ? _dim : _red),
                fontWeight: FontWeight.w900,
                fontSize: 18,
              ),
            ),
            Text(
              l.guildWarPoints(
                result['points'] as int? ?? 0,
                result['theirPoints'] as int? ?? 0,
              ),
              style: const TextStyle(color: Colors.white),
            ),
            Text(
              l.guildWarClashResult(
                result['clash'] as int? ?? 0,
                result['theirClash'] as int? ?? 0,
              ),
              style: const TextStyle(color: _dim, fontSize: 12),
            ),
            const SizedBox(height: 6),
            for (final p in (result['pairs'] as List? ?? const []))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Icon(
                      (p as Map)['won'] == true
                          ? Icons.check_circle_rounded
                          : Icons.cancel_rounded,
                      color: p['won'] == true ? _green : _red,
                      size: 15,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${nick(p['me'])}  vs  '
                        '${p['them'] == null ? l.guildWarWildBug(species?[p['wild']]?.name.resolve(locale) ?? '') : nick(p['them'])}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0x18000000),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                guildWarThemeIcon(v.theme, size: 40, color: _honey),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        guildWarThemeHint(
                          l,
                          v.theme,
                          forgeBase: war?.forgeBase ?? 0.05,
                          gradeOn:
                              ref
                                  .watch(gameDataProvider)
                                  .value
                                  ?.petConfig
                                  ?.individualGrade
                                  .enabled ??
                              false,
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          height: 1.35,
                        ),
                      ),
                      if (v.theme != null && v.theme != 'clash') ...[
                        const SizedBox(height: 6),
                        Text(
                          l.guildWarMyToday(v.myToday),
                          style: const TextStyle(
                            color: _honey,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (v.day >= 1 && v.day <= v.mineMembers.length)
                          Text(
                            l.guildWarMembersToday(
                              v.mineMembers[v.day - 1],
                              ((war?.memberBonus ?? 0) *
                                      math.min(
                                        v.mineMembers[v.day - 1],
                                        war?.memberBonusMax ?? 0,
                                      ) *
                                      100)
                                  .round(),
                            ),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        Text(
                          l.guildWarMissionToo(
                            war?.points['mission'] ?? 0,
                            war?.points['missionHelp'] ?? 0,
                          ),
                          style: const TextStyle(color: _dim, fontSize: 12),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          for (var d = 1; d <= 7; d++) _dayRow(l, v, d),
          if (v.mineCards.isNotEmpty) _plans(l, v),
          if (v.needDays > 0)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                l.guildWarNeedDays(v.needDays, v.myDays),
                style: TextStyle(
                  color: v.myDays >= v.needDays ? _green : _dim,
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
            ),
        ],
      ],
    );
  }

  /// 서버의 `YYYY-MM-DD`(KST 주 시작일)를 로케일 날짜로. 못 읽으면 원문.
  /// 날짜만 쓰므로 시간대 변환 없이 그 숫자 그대로 보인다.
  static String _dateLabel(BuildContext context, String ymd) {
    final d = DateTime.tryParse(ymd);
    if (d == null) return ymd;
    return MaterialLocalizations.of(
      context,
    ).formatMediumDate(DateTime(d.year, d.month, d.day));
  }

  Widget _dayRow(AppLocalizations l, GuildWarView v, int d) {
    // 7일차(정면 대결)는 하루 점수 대신 이긴 판 수 — 결과가 나와야 보인다.
    final clash = d == 7 ? v.result : null;
    final a =
        clash?['clash'] as int? ?? (d - 1 < v.mine.length ? v.mine[d - 1] : 0);
    final b =
        clash?['theirClash'] as int? ??
        (d - 1 < v.theirs.length ? v.theirs[d - 1] : 0);
    final past = d < v.day;
    final today = d == v.day;
    final scored = d <= 6 ? past || today : clash != null;
    final mineCard = v.mineCardOn(d), theirCard = v.theirCardOn(d);
    final live = GuildWarCard.resolve(mineCard, theirCard);
    final war = ref.read(gameDataProvider).value?.guildConfig.war;
    final points =
        (war?.pointsOn(d) ?? 0) + (war?.stakesExtra(live.a, live.b) ?? 0);
    // 방해로 없어진 카드는 흐리게.
    Widget card(String? c, bool on) => SizedBox(
      width: 20,
      child: c == null
          ? null
          : Opacity(opacity: on ? 1 : 0.3, child: _cardArt(c, height: 24)),
    );
    final color = !past && !today
        ? const Color(0x44FFFFFF)
        : (a > b ? _green : (a < b ? _red : _dim));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Opacity(
            opacity: past || today ? 1 : 0.5,
            child: guildWarThemeIcon(_themeOf(d), color: today ? _honey : _dim),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 92,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                '$d · ${guildWarThemeLabel(l, _themeOf(d))}',
                maxLines: 1,
                style: TextStyle(
                  color: today ? _honey : _dim,
                  fontSize: 12,
                  fontWeight: today ? FontWeight.w900 : FontWeight.w500,
                ),
              ),
            ),
          ),
          card(mineCard, live.a != null),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                scored ? '$a  :  $b' : '—',
                style: TextStyle(color: color, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          card(theirCard, live.b != null),
          SizedBox(
            width: 52,
            child: Text(
              l.guildWarDayPoints(points),
              maxLines: 1,
              textAlign: TextAlign.right,
              style: TextStyle(color: today ? _honey : _dim, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  String? _themeOf(int d) {
    final days = ref.read(gameDataProvider).value?.guildConfig.war.days;
    return days == null || d > days.length ? null : days[d - 1].theme;
  }
}
