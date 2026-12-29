import 'dart:math' as math;

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:flutter/material.dart' hide Element;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/game_data.dart';
import '../../domain/game_server.dart';
import '../../domain/providers.dart';
import '../../domain/save_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/art.dart';
import '../../ui/avatar.dart';
import '../../ui/colors.dart';
import '../../ui/format.dart';
import '../../ui/game_dialog.dart';
import '../../ui/labels.dart';
import '../../ui/toast.dart';
import '../shop/attendance_sheet.dart' show grantChips;
import 'duel_bug_build.dart';

const _gold = Color(0xFFFFD977);
const _b = TextStyle(color: Colors.white, fontSize: 13, height: 1.4);

/// 월드 보스에 내보낼 수 있는 성충(표본 제외). 부상·훈련 중이어도 나간다.
List<IndividualBug> worldBossAdults(SaveGame s, PetConfig? cfg, DateTime now) =>
    [
      for (final b in s.bugs)
        if (!s.retiredBugs.contains(b.id) &&
            (cfg == null
                    ? b.stage
                    : effectiveStage(b.stage, b.stageSince, now, cfg)) ==
                LifeStage.adult)
          b,
    ];

/// 월드 보스(2026-12-27 사장님 확정) — 규칙은 core_run `WorldBossConfig`, 피해·상자는 서버 `/worldboss/*`.
class WorldBossScreen extends ConsumerStatefulWidget {
  const WorldBossScreen({super.key});

  @override
  ConsumerState<WorldBossScreen> createState() => _WorldBossScreenState();
}

class _WorldBossScreenState extends ConsumerState<WorldBossScreen> {
  ServerResult? _res;
  bool _busy = false;

  /// 직접 고른 곤충. null 이면 약점을 따져 자동으로 고른다.
  List<String>? _picked;

  /// 방금 넣은 피해와 몇 번째 공격인지(연출을 다시 돌리는 열쇠).
  double _dealt = 0;
  int _hits = 0;
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final r = await ref.read(gameServerProvider).worldBossStatus();
    // 공격 뒤 다시 읽기만 실패했으면 보던 상태를 남긴다 — 공격이 안 된 것처럼 보였다.
    if (mounted && (r.isOk || !(_res?.isOk ?? false))) setState(() => _res = r);
  }

  Future<void> _run(AppLocalizations l, List<String>? attack) async {
    setState(() => _busy = true);
    final r = await ref
        .read(saveControllerProvider.notifier)
        .worldBossAction(attack: attack);
    if (!mounted) return;
    if (r.isOk) {
      if (attack != null) {
        // 화면을 내린 채 치면 보스가 안 보여 아무 일도 없는 것 같았다.
        if (_scroll.hasClients && _scroll.offset > 0) {
          await _scroll.animateTo(
            0,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
          if (!mounted) return;
        }
        _dealt = (r.data?['dealt'] as num?)?.toDouble() ?? 0;
        _hits++;
      } else {
        showCenterToast(context, l.worldBossGot);
      }
    } else {
      showCenterToast(context, switch (r.error) {
        'no_attacks' => l.guildBossNoAttacks,
        'boss_closed' => l.worldBossClosed,
        'nothing_to_claim' => l.todayNothing,
        'not_adult' || 'bug_retired' || 'bug_not_owned' => l.worldBossBadBug,
        _ => l.fairyRerollNetwork,
      });
    }
    await _load();
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _pick(
    AppLocalizations l,
    GameData data,
    List<IndividualBug> sorted,
    Map<String, double> power,
    Element weak,
    List<String> team,
    int max,
  ) async {
    final sel = [...team];
    final ok = await showGameDialog<bool>(
      context,
      title: l.worldBossPick(max),
      iconWidget: worldBossIcon(),
      content: StatefulBuilder(
        builder: (context, set) => ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.5,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final b in sorted)
                  if (data.speciesById[b.speciesId] case final Species sp)
                    ListTile(
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                      leading: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            sel.contains(b.id)
                                ? Icons.check_circle_rounded
                                : Icons.circle_outlined,
                            color: sel.contains(b.id) ? _gold : Colors.white38,
                            size: 22,
                          ),
                          const SizedBox(width: 6),
                          bugStageImage(
                            sp.id,
                            LifeStage.adult,
                            size: 40,
                            sex: b.sex,
                            fallback: bugAvatar(sp, size: 36),
                          ),
                        ],
                      ),
                      title: Text(
                        sp.name.resolve(
                          Localizations.localeOf(context).languageCode,
                        ),
                        style: const TextStyle(color: Colors.white),
                      ),
                      subtitle: Row(
                        children: [
                          elementIcon(b.element, size: 14),
                          if (b.element == weak) ...[
                            const SizedBox(width: 4),
                            Text(
                              l.worldBossWeakTag,
                              style: const TextStyle(
                                color: _gold,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ],
                      ),
                      trailing: Text(
                        formatCompact(power[b.id]!.round()),
                        style: const TextStyle(
                          color: _gold,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      onTap: () => set(() {
                        if (!sel.remove(b.id)) {
                          if (sel.length >= max) sel.removeAt(0);
                          sel.add(b.id);
                        }
                      }),
                    ),
              ],
            ),
          ),
        ),
      ),
      actions: [gameDialogButton(l.mailConfirm, popOnTap(context, true))],
    );
    if (ok == true && sel.isNotEmpty && mounted) setState(() => _picked = sel);
  }

  Widget _card(String title, Widget child) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
    decoration: BoxDecoration(
      color: const Color(0xE61A130A),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0x99D4A64A), width: 1.2),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: _gold,
            fontWeight: FontWeight.w900,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    ),
  );

  Widget _hero(
    AppLocalizations l,
    ({String id, LocalizedText name}) boss,
    Element weak,
    bool closed,
    Duration left,
  ) {
    final lang = Localizations.localeOf(context).languageCode;
    return SizedBox(
      height: 270,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 34,
            // 공격할 때마다 새로 도는 흔들림 + 떠오르는 피해 숫자.
            child: TweenAnimationBuilder<double>(
              key: ValueKey(_hits),
              tween: Tween(begin: _hits == 0 ? 1 : 0, end: 1),
              duration: const Duration(milliseconds: 1100),
              builder: (context, t, child) => Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  Transform.translate(
                    offset: Offset(
                      math.sin(t * 40) * 9 * math.max(0, 1 - t * 2.2),
                      0,
                    ),
                    child: child,
                  ),
                  if (t < 1)
                    Positioned(
                      top: 60 - 60 * t,
                      child: Opacity(
                        opacity: t < 0.7 ? 1 : (1 - t) / 0.3,
                        child: Text(
                          formatThousands(_dealt.round()),
                          style: const TextStyle(
                            color: Color(0xFFFFE082),
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                            shadows: [
                              Shadow(blurRadius: 6, color: Colors.black),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              child: LivingBoss(
                hits: _hits,
                floats: boss.id == 'storm',
                child: worldBossImage(boss.id, size: 190),
              ),
            ),
          ),
          Positioned(
            top: 4,
            child: Text(
              boss.name.resolve(lang),
              style: const TextStyle(
                color: _gold,
                fontSize: 20,
                fontWeight: FontWeight.w900,
                shadows: [Shadow(blurRadius: 6, color: Colors.black)],
              ),
            ),
          ),
          Positioned(
            bottom: 6,
            left: 0,
            right: 0,
            // 긴 번역은 줄여 그린다.
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xCC000000),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      elementIcon(weak, size: 18),
                      const SizedBox(width: 5),
                      Text(
                        l.worldBossWeak(elementLabel(l, weak)),
                        style: _b.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        closed
                            ? l.worldBossClosed
                            : l.worldBossLeft(
                                left.inDays > 0
                                    ? l.boardTimeLeftDays(
                                        left.inDays,
                                        left.inHours % 24,
                                        left.inMinutes % 60,
                                      )
                                    : l.boardTimeLeft(
                                        left.inHours,
                                        left.inMinutes % 60,
                                      ),
                              ),
                        style: _b.copyWith(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<(Widget, int)> _goods(WorldBossBox b) => [
    if (b.fossil > 0)
      (
        materialImage(
          MaterialKind.fossil,
          size: 26,
          fallback: const Icon(Icons.circle, size: 18),
        ),
        b.fossil,
      ),
    if (b.potions > 0)
      (
        gameIcon('potion', size: 26, fallback: Icons.science_rounded),
        b.potions,
      ),
    if (b.bossEggs > 0)
      (
        gameIcon('egg_place', size: 26, fallback: Icons.egg_rounded),
        b.bossEggs,
      ),
    ...grantChips(b.grant),
  ];

  /// 전체 피해 막대 + 상자 네 칸.
  Widget _boxes(
    AppLocalizations l,
    WorldBossConfig cfg,
    double damage,
    double goal,
    int taken,
  ) {
    final top = goal * cfg.boxes.last.share;
    final open = cfg.boxesOpen(damage, goal);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            children: [
              LinearProgressIndicator(
                value: top <= 0 ? 0 : (damage / top).clamp(0, 1),
                minHeight: 14,
                backgroundColor: const Color(0x33FFFFFF),
                color: const Color(0xFFFF8A3D),
              ),
              // 상자가 열리는 자리 — 막대 끝이 목표(100%)가 아니라 마지막 상자라서 눈금으로 보여 준다.
              for (final b in cfg.boxes)
                if (b.share < cfg.boxes.last.share)
                  Positioned.fill(
                    child: Align(
                      alignment: Alignment(
                        b.share / cfg.boxes.last.share * 2 - 1,
                        0,
                      ),
                      child: Container(width: 2, color: Colors.white70),
                    ),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l.worldBossProgress(
            formatCompact(goal),
            '${goal <= 0 ? 0 : (damage / goal * 100).floor()}',
            formatCompact(damage),
          ),
          textAlign: TextAlign.center,
          style: _b.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, box) in cfg.boxes.indexed)
              Expanded(
                child: Column(
                  children: [
                    gameIcon(
                      i < open ? 'wb_box_open' : 'wb_box',
                      size: 42,
                      fallback: Icons.inventory_2_rounded,
                      dim: i >= open,
                    ),
                    Text(
                      '${(box.share * 100).round()}%',
                      style: _b.copyWith(
                        color: i < open ? _gold : Colors.white54,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    for (final (icon, n) in _goods(box))
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          icon,
                          const SizedBox(width: 2),
                          Text('$n', style: _b),
                        ],
                      ),
                    if (i < taken)
                      Text(
                        l.newbieGot,
                        style: _b.copyWith(fontSize: 11, color: Colors.white54),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _rankRow(String rank, Map r, {bool me = false}) => Container(
    margin: const EdgeInsets.symmetric(vertical: 2),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: me ? const Color(0x33FFD977) : const Color(0x14FFFFFF),
      borderRadius: BorderRadius.circular(9),
    ),
    child: Row(
      children: [
        SizedBox(
          width: 34,
          child: Text(rank, style: _b.copyWith(fontWeight: FontWeight.w900)),
        ),
        AvatarCircle(id: r['avatar'] as String?, size: 26),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            (ref.read(gameDataProvider).value?.chatRules ?? const ChatRules())
                .maskNickname(
                  '${r['nickname']}',
                  fallback: AppLocalizations.of(context).nicknameFallback,
                ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _b,
          ),
        ),
        Text(
          formatCompact((r['damage'] as num).round()),
          style: _b.copyWith(color: _gold, fontWeight: FontWeight.w900),
        ),
      ],
    ),
  );

  Widget _body(AppLocalizations l, GameData data, SaveGame save, Map d) {
    final battle = data.battleConfig!;
    final cfg = battle.worldBoss;
    double n(String k) => (d[k] as num?)?.toDouble() ?? 0;
    final now = ref.read(clockProvider).now().toUtc();
    final week = '${d['week']}';
    final weak = cfg.weakOf(week);
    final closed = d['closed'] == true;
    final lang = Localizations.localeOf(context).languageCode;

    final power = duelPowersOf(save, data);
    double score(IndividualBug b) =>
        (power[b.id] ?? 0) * (b.element == weak ? cfg.weakMult : 1);
    final adults = worldBossAdults(save, data.petConfig, now)
      ..removeWhere((b) => power[b.id] == null)
      ..sort((a, b) => score(b).compareTo(score(a)));
    final ids = {for (final b in adults) b.id};
    var team = [...?_picked?.where(ids.contains)];
    if (team.isEmpty) team = [for (final b in adults.take(cfg.teamMax)) b.id];
    final byId = {for (final b in adults) b.id: b};

    final left = math.max(0, cfg.attacksPerDay - n('dayHits').toInt());
    final canClaim =
        n('open') > worldBossBoxesTaken(save, week) ||
        n('prevOpen') > worldBossBoxesTaken(save, '${d['prevWeek']}');
    final top = (d['top'] as List? ?? const []).cast<Map>();
    final myRank = d['myRank'] as num?;

    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
      children: [
        _hero(
          l,
          cfg.bossOf(week),
          weak,
          closed,
          (DateTime.tryParse('${d['closesAt']}') ?? now).difference(now),
        ),
        _card(
          l.worldBossTeam,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (team.isEmpty)
                Text(keepWords(l.worldBossNoAdult), style: _b)
              else
                InkWell(
                  key: const Key('worldBossTeam'),
                  onTap: _busy
                      ? null
                      : () => _pick(
                          l,
                          data,
                          adults,
                          power,
                          weak,
                          team,
                          cfg.teamMax,
                        ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final id in team)
                        if (data.speciesById[byId[id]!.speciesId]
                            case final Species sp)
                          Expanded(
                            child: Column(
                              children: [
                                bugStageImage(
                                  sp.id,
                                  LifeStage.adult,
                                  size: 54,
                                  sex: byId[id]!.sex,
                                  fallback: bugAvatar(sp, size: 46),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                  ),
                                  child: Text(
                                    sp.name.resolve(lang),
                                    maxLines: 2,
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.ellipsis,
                                    style: _b.copyWith(
                                      fontSize: 11,
                                      height: 1.15,
                                    ),
                                  ),
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    elementIcon(byId[id]!.element, size: 13),
                                    const SizedBox(width: 3),
                                    Text(
                                      formatCompact(power[id]!.round()),
                                      style: _b.copyWith(
                                        color: byId[id]!.element == weak
                                            ? _gold
                                            : Colors.white70,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                      gameIcon('swap', size: 26, fallback: Icons.swap_horiz),
                    ],
                  ),
                ),
              const SizedBox(height: 10),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: kHoney,
                  foregroundColor: const Color(0xFF2B1D07),
                  padding: const EdgeInsets.symmetric(vertical: 11),
                ),
                onPressed: _busy || closed || left <= 0 || team.isEmpty
                    ? null
                    : () => _run(l, team),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    gameIcon(
                      'wb_attack',
                      size: 22,
                      fallback: Icons.flash_on_rounded,
                      color: const Color(0xFF2B1D07),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          closed
                              ? l.worldBossClosed
                              : l.worldBossAttack(left, cfg.attacksPerDay),
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                keepWords(l.worldBossNote(cfg.attackFossil)),
                textAlign: TextAlign.center,
                style: _b.copyWith(fontSize: 11.5, color: Colors.white60),
              ),
            ],
          ),
        ),
        _card(
          l.worldBossBoxTitle,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                keepWords(l.worldBossBoxNote),
                style: _b.copyWith(fontSize: 12, color: Colors.white70),
              ),
              const SizedBox(height: 8),
              _boxes(
                l,
                cfg,
                n('damage'),
                n('goal'),
                worldBossBoxesTaken(save, week),
              ),
              if (canClaim) ...[
                const SizedBox(height: 10),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: kHoney,
                    foregroundColor: const Color(0xFF2B1D07),
                  ),
                  onPressed: _busy ? null : () => _run(l, null),
                  child: Text(
                    l.worldBossClaim,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ],
          ),
        ),
        _card(
          l.worldBossRank(n('people').toInt()),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (top.isEmpty) Text(keepWords(l.worldBossRankEmpty), style: _b),
              for (final (i, r) in top.indexed)
                _rankRow('${i + 1}', r, me: r['me'] == true),
              if (myRank != null && !top.any((r) => r['me'] == true))
                _rankRow('$myRank', {
                  'nickname': save.nickname,
                  'avatar': save.avatar,
                  'damage': d['myDamage'],
                }, me: true),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final data = ref.watch(gameDataProvider).value;
    final save = ref.watch(saveControllerProvider).value;
    final r = _res;
    return Scaffold(
      backgroundColor: const Color(0xFF120E08),
      appBar: AppBar(
        backgroundColor: const Color(0xCC1A130A),
        foregroundColor: Colors.white,
        titleSpacing: 0,
        title: Row(
          children: [
            worldBossIcon(size: 26),
            const SizedBox(width: 6),
            Text(
              l.worldBossTitle,
              style: const TextStyle(color: _gold, fontWeight: FontWeight.w900),
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: gameImage(
              'assets/images/ui/wb_bg.webp',
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
              fallback: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0, -0.7),
                    radius: 1.3,
                    colors: [Color(0xFF5A2413), Color(0xFF120E08)],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: r == null || data == null || save == null
                ? const Center(child: CircularProgressIndicator())
                : !r.isOk
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          keepWords(l.worldBossOffline),
                          style: _b,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        FilledButton(
                          onPressed: () {
                            setState(() => _res = null);
                            _load();
                          },
                          child: Text(l.worldBossRetry),
                        ),
                      ],
                    ),
                  )
                : _body(l, data, save, r.data!),
          ),
        ],
      ),
    );
  }
}

/// 보스 그림 — `ui/wb_{id}.webp`. 그림이 올 때까지 사냥터 최종 보스 그림으로 대신한다.
Widget worldBossImage(String id, {required double size}) => gameImageChain(
  [
    'assets/images/ui/wb_$id.webp',
    'assets/images/bosses/${const {'crystal': 'e10', 'storm': 'n10', 'thorn': 'h10', 'magma': 'x10'}[id] ?? 'e10'}.webp',
  ],
  size: size,
  fallback: Icon(Icons.pest_control_rounded, size: size * 0.8, color: _gold),
);

/// 월드 보스 아이콘(홈 배너·제목).
Widget worldBossIcon({double size = 30}) => gameIcon(
  'world_boss',
  size: size,
  fallback: Icons.pest_control_rounded,
  color: _gold,
);

/// 숨 쉬는 보스 — 그림 한 장을 발 기준으로 살짝 늘였다 줄인다(나방은 떠 있는다). 맞으면 하얗게 번쩍인다.
class LivingBoss extends StatefulWidget {
  const LivingBoss({
    super.key,
    required this.hits,
    required this.floats,
    required this.child,
  });

  final int hits;
  final bool floats;
  final Widget child;

  @override
  State<LivingBoss> createState() => _LivingBossState();
}

class _LivingBossState extends State<LivingBoss>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 기기의 '애니메이션 줄이기'를 켰으면 가만히 둔다.
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (context, child) {
      final w = math.sin(_c.value * 2 * math.pi);
      return Transform.translate(
        offset: Offset(0, widget.floats ? w * 7 : 0),
        child: Transform(
          alignment: Alignment.bottomCenter,
          transform: Matrix4.diagonal3Values(1 - w * 0.012, 1 + w * 0.025, 1)
            ..rotateZ(math.sin(_c.value * 2 * math.pi + 1) * 0.012),
          child: child,
        ),
      );
    },
    child: TweenAnimationBuilder<double>(
      key: ValueKey(widget.hits),
      tween: Tween(begin: widget.hits == 0 ? 0 : 0.75, end: 0),
      duration: const Duration(milliseconds: 260),
      builder: (context, v, child) => ColorFiltered(
        colorFilter: ColorFilter.mode(
          Colors.white.withValues(alpha: v),
          BlendMode.srcATop,
        ),
        child: child,
      ),
      child: widget.child,
    ),
  );
}
