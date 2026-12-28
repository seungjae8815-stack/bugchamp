import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/game_data.dart';
import '../../domain/providers.dart';
import '../../domain/save_controller.dart';
import '../../ui/sheet_close.dart';
import '../../ui/art.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/colors.dart';
import '../../ui/game_dialog.dart';
import '../../ui/labels.dart';
import '../../ui/toast.dart';
import '../battle/world_boss_screen.dart';
import '../shop/attendance_sheet.dart';
import 'festival_sheet.dart';

/// "오늘 할 일" 한 줄(2026-11-16 사장님 — 숙제 피로 불평 대응, `docs/_proposal_next_features.md` #1).
/// [done]/[max] 는 횟수(미션은 진행도/목표), [locked] 는 아직 열리지 않음(점심 전·잡은 보스 없음).
typedef TodayItem = ({
  String id,
  int done,
  int max,
  bool ready,
  bool locked,
  int hour,
});

/// 지금 상태의 "오늘 할 일" 줄들 — 화면과 빨간 점이 같은 판정을 쓴다. [now] 는 로컬 벽시계(일일보상과 같다).
List<TodayItem> todayItems(GameData data, SaveGame save, DateTime now) {
  final today = dailyDateKey(now);
  final items = <TodayItem>[];
  for (final rw in data.dailyConfig?.rewards ?? const <DailyReward>[]) {
    final locked = now.hour < rw.hour;
    final done =
        (save.dailyClaims[rw.id] == today ? 1 : 0) +
        (save.dailyClaims[dailyBonusKey(rw.id)] == today ? 1 : 0);
    items.add((
      id: 'daily:${rw.id}',
      done: done,
      max: 2,
      ready: !locked && done < 2,
      locked: locked,
      hour: rw.hour,
    ));
  }
  final mcfg = data.missionConfig;
  if (mcfg != null && mcfg.missions.isNotEmpty) {
    final def = mcfg.missions[mcfg.activeIndex(save.missionClaims)];
    final goal = missionGoal(save, def, data.runConfig);
    // 깰 수 없는 미션(목표 0 — 무료 교체 대상)은 할 일이 아니다.
    if (goal > 0) {
      items.add((
        id: 'mission:${def.id}',
        done: save.missionProgressCount(def.id).clamp(0, goal),
        max: goal,
        ready: todayMissionReady(data, save, def, today),
        locked: false,
        hour: 0,
      ));
    }
  }
  final sk = data.skillConfig;
  if (sk != null) {
    final used = skillDailyUsed(save, today);
    items.add((
      id: 'skillDraw',
      done: used.freeDraws,
      max: sk.gachaFreePerDay,
      ready: used.freeDraws < sk.gachaFreePerDay,
      locked: false,
      hour: 0,
    ));
    final run = data.runConfig;
    final noBoss = run == null || bestSweepTier(save, run) < 0;
    items.add((
      id: 'sweep',
      done: used.sweeps,
      max: sk.sweepFreePerDay,
      ready: !noBoss && used.sweeps < sk.sweepFreePerDay,
      locked: noBoss,
      hour: 0,
    ));
  }
  return items;
}

/// 모두 받기가 지금 미션을 받아도 되나 — 오늘 젤리 한도를 다 쓴 젤리 미션은 뺀다
/// (받으면 젤리 없이 다음 미션으로 넘어간다 — 그건 미션 줄에서 안내를 보고 손으로 고를 일).
bool todayMissionReady(
  GameData data,
  SaveGame save,
  MissionDef def,
  String today,
) =>
    missionClaimable(save, def, data.runConfig) &&
    missionJellyAvailable(save, def, today);

/// 홈 미션 칸 아래 버튼이 연다. [onBuffs] = 버프 창 열기(버프는 무료로 켤 때 60초 기다림이 있어 모두 받기에 넣지 않는다).
Future<void> showTodaySheet(
  BuildContext context, {
  required VoidCallback onBuffs,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: const Color(0xF2141F0E),
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
  ),
  constraints: BoxConstraints(
    maxHeight: MediaQuery.sizeOf(context).height * 0.72,
  ),
  builder: (ctx) => SafeArea(top: false, child: _TodayBody(onBuffs: onBuffs)),
);

class _TodayBody extends ConsumerStatefulWidget {
  const _TodayBody({required this.onBuffs});

  final VoidCallback onBuffs;

  @override
  ConsumerState<_TodayBody> createState() => _TodayBodyState();
}

class _TodayBodyState extends ConsumerState<_TodayBody> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final data = ref.watch(gameDataProvider).requireValue;
    final save = ref.watch(saveControllerProvider).requireValue;
    final now = ref.read(clockProvider).now();
    final items = todayItems(data, save, now);
    final anyReady = items.any((e) => e.ready);
    final utc = now.toUtc();
    final buffsOff = save.buffPassActive(utc)
        ? 0
        : BuffKind.values
              .where((k) => save.buffRemaining(k, utc) == null)
              .length;
    final iap = data.iapConfig;
    final attend =
        iap != null &&
        seasonCanCheckIn(
          save,
          iap,
          data.battleConfig ?? const BattleConfig(),
          utc,
        );
    // 바로가기 줄(2026-12-28) — 여러 화면에 흩어진 매일 할 일을 한곳에서 찾게. 모두 받기·빨간 점에는 안 넣는다.
    final battle = data.battleConfig ?? const BattleConfig();
    final hasAdult = worldBossAdults(save, data.petConfig, utc).isNotEmpty;
    final fights = battle.duelChest.fights;
    final duelLeft =
        hasAdult && fights > 0 && !duelChestClaimed(save, battle, utc);
    final bossMax = battle.worldBoss.attacksPerDay;
    final bossHits = worldBossHitsToday(save, battle, utc);
    final bossLeft =
        hasAdult &&
        battle.worldBoss.enabled &&
        bossHits < bossMax &&
        !seasonClosed(utc, battle);
    final festTasks = data.missionConfig?.festival.tasks ?? const [];
    final festTaken = festTasks.where((t) => festivalTaskTaken(save, t)).length;
    final festLeft =
        festivalNow(data, now)?.open == true && festTaken < festTasks.length;
    final fairy = data.fairyConfig;
    final errandLeft =
        fairy != null &&
        fairy.errands.isNotEmpty &&
        save.fairy.errand == null &&
        save.fairy.fairies.where((x) => !save.fairy.isBusy(x.id)).length >=
            fairy.errandTeam;
    void go(int tab) {
      Navigator.of(context).pop();
      ref.read(tabIndexProvider.notifier).set(tab);
    }

    // 줄 목록만 스크롤하고 "모두 받기"는 아래에 고정한다(2026-11-25 점검 — 작은 화면에서 버튼이 접혀 안 보였다).
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              gameIcon('today', size: 26, fallback: Icons.checklist_rounded),
              const SizedBox(width: 6),
              Text(
                l.todayTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
              const Spacer(),
              const SheetCloseButton(),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            l.todaySub,
            style: const TextStyle(
              color: kHoney,
              fontWeight: FontWeight.w700,
              fontSize: 11.5,
            ),
          ),
          const SizedBox(height: 12),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final it in items) _row(l, data, it),
                  // 출석(2026-11-25) — 서버에 출석하는 일이라 모두 받기에 넣지 않고 출석부를 연다.
                  if (attend)
                    _line(
                      icon: attendanceIcon(size: _iconSize),
                      title: l.attendanceTitle,
                      sub: null,
                      trailing: TextButton(
                        onPressed: () {
                          final nav = Navigator.of(context);
                          nav.pop();
                          showAttendanceSheet(nav.context);
                        },
                        child: Text(l.attendanceCheckIn),
                      ),
                      highlight: false,
                    ),
                  if (duelLeft)
                    _line(
                      icon: _art('duel_ticket', Icons.sports_mma_rounded),
                      title: l.duelChestTitle,
                      sub:
                          '${duelsToday(save, battle, utc).clamp(0, fights)}/$fights',
                      trailing: TextButton(
                        onPressed: () => go(kBattleTabIndex),
                        child: Text(l.todayGo),
                      ),
                      highlight: false,
                    ),
                  if (bossLeft)
                    _line(
                      icon: worldBossIcon(size: _iconSize),
                      title: l.worldBossTitle,
                      sub: '$bossHits/$bossMax',
                      trailing: TextButton(
                        onPressed: () {
                          final nav = Navigator.of(context)..pop();
                          nav.push(
                            MaterialPageRoute<void>(
                              builder: (_) => const WorldBossScreen(),
                            ),
                          );
                        },
                        child: Text(l.todayGo),
                      ),
                      highlight: false,
                    ),
                  if (festLeft)
                    _line(
                      icon: _art('festival', Icons.celebration_rounded),
                      title: l.festivalTitle,
                      sub: '$festTaken/${festTasks.length}',
                      trailing: TextButton(
                        onPressed: () {
                          final nav = Navigator.of(context)..pop();
                          showFestivalSheet(nav.context);
                        },
                        child: Text(l.todayGo),
                      ),
                      highlight: false,
                    ),
                  if (errandLeft)
                    _line(
                      icon: _art(
                        'fairy',
                        Icons.auto_awesome_rounded,
                        path: 'assets/images/ui/tab/fairy.webp',
                      ),
                      title: l.fairyErrandSend,
                      sub: null,
                      trailing: TextButton(
                        onPressed: () => go(kFairyTabIndex),
                        child: Text(l.todayGo),
                      ),
                      highlight: false,
                    ),
                  if (buffsOff > 0)
                    _line(
                      icon: buffImage(
                        BuffKind.goldRush,
                        size: _iconSize,
                        fallback: _glyph(Icons.local_fire_department_rounded),
                      ),
                      title: l.todayBuffsOff('$buffsOff'),
                      sub: null,
                      trailing: TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          widget.onBuffs();
                        },
                        child: Text(l.todayBuffsGo),
                      ),
                      highlight: false,
                    ),
                  // 상점 오늘의 무료 선물(2026-11-18) — 모두 받기에 넣지 않는다(상점을 열어 보게 하려는 것).
                  if (!(data.iapConfig?.shopDailyFree.isEmpty ?? true) &&
                      save.dailyClaims[kShopFreeDailyKey] != dailyDateKey(now))
                    _line(
                      icon: _art('shop_free', Icons.card_giftcard_rounded),
                      title: l.shopFreeTitle,
                      sub: null,
                      trailing: TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          ref
                              .read(tabIndexProvider.notifier)
                              .set(kShopTabIndex);
                        },
                        child: Text(l.todayShopGo),
                      ),
                      highlight: false,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          FilledButton(
            onPressed: anyReady && !_busy ? () => _claimAll(l) : null,
            style: FilledButton.styleFrom(
              backgroundColor: kHoney,
              foregroundColor: kHoneyInk,
              minimumSize: const Size.fromHeight(44),
            ),
            child: Text(
              anyReady ? l.mailClaimAll : l.todayNothing,
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(AppLocalizations l, GameData data, TodayItem it) {
    // 줄 아이콘은 그림(2026-11-24 사장님) — 이미 있는 그림(스킬 뽑기·소탕·미션)을 먼저 쓴다.
    final mission = it.id.startsWith('mission:')
        ? (data.missionConfig?.missions ?? const <MissionDef>[])
              .where((d) => d.id == it.id.substring('mission:'.length))
              .firstOrNull
        : null;
    final (Widget icon, String title, String? sub) = switch (it.id) {
      'daily:lunch' => (
        _art('daily_lunch', Icons.wb_sunny_rounded),
        l.dailyLunch,
        it.locked ? null : l.todayDailyTwice,
      ),
      'daily:dinner' => (
        _art('daily_dinner', Icons.nightlight_round),
        l.dailyDinner,
        it.locked ? null : l.todayDailyTwice,
      ),
      'skillDraw' => (
        _art(
          'skill_draw',
          Icons.auto_awesome_rounded,
          path: 'assets/images/ui/skill/gacha.webp',
        ),
        l.todaySkillDraw,
        null,
      ),
      'sweep' => (
        _art(
          'sweep',
          Icons.flash_on_rounded,
          path: 'assets/images/ui/skill/sweep.webp',
        ),
        l.todaySweep,
        it.locked ? l.todaySweepNoBoss : null,
      ),
      _ when it.id.startsWith('mission:') => (
        mission == null
            ? _glyph(Icons.assignment_rounded)
            : missionImage(
                mission.type,
                size: _iconSize,
                fallback: _glyph(Icons.assignment_rounded),
              ),
        l.missionsTitle,
        mission == null ? null : missionLabel(l, mission.type),
      ),
      _ => (_glyph(Icons.circle_outlined), it.id, null),
    };
    final count = it.locked && it.hour > 0
        ? l.todayOpensAt('${it.hour}')
        : '${it.done}/${it.max}';
    final status = it.ready
        ? l.giftClaim
        : it.locked
        ? null
        : it.max > 0 && it.done >= it.max
        ? l.todayDone
        : l.todayInProgress;
    return _line(
      icon: icon,
      title: title,
      sub: [?sub, if (!(it.locked && sub != null)) count].join(' · '),
      trailing: it.ready
          ? FilledButton(
              onPressed: _busy ? null : () => _claimAll(l, only: it.id),
              style: FilledButton.styleFrom(
                backgroundColor: kHoney,
                foregroundColor: kHoneyInk,
                minimumSize: const Size(64, 36),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              child: Text(
                l.giftClaim,
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            )
          : status == null
          ? null
          : Text(
              status,
              style: TextStyle(
                color: it.ready ? kHoney : Colors.white54,
                fontWeight: FontWeight.w900,
                fontSize: 12.5,
              ),
            ),
      highlight: it.ready,
    );
  }

  static const _iconSize = 30.0;

  /// 그림이 없을 때만 쓰는 글리프.
  Widget _glyph(IconData icon) =>
      Icon(icon, color: const Color(0xFFFFD977), size: 22);

  /// `assets/images/ui/icon/<name>.webp`(또는 [path]) — 없으면 [fallback] 글리프.
  Widget _art(String name, IconData fallback, {String? path}) => gameIcon(
    name,
    size: _iconSize,
    fallback: fallback,
    color: const Color(0xFFFFD977),
    assetPath: path,
  );

  Widget _line({
    required Widget icon,
    required String title,
    required String? sub,
    required Widget? trailing,
    required bool highlight,
  }) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: BoxDecoration(
      color: highlight ? const Color(0x33EBA52F) : const Color(0x22000000),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: highlight ? kHoney : const Color(0x22FFFFFF)),
    ),
    child: Row(
      children: [
        icon,
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                ),
              ),
              if (sub != null && sub.isNotEmpty)
                Text(
                  sub,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xCCFFFFFF),
                    fontSize: 11,
                  ),
                ),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing],
      ],
    ),
  );

  /// 받을 수 있는 것을 모두 — 일일보상·스킬 무료 뽑기·무료 소탕(키스톤과 같은 함수) + 지금 미션.
  /// [only] = 그 줄(`TodayItem.id`)만 받는다(줄의 받기 버튼).
  Future<void> _claimAll(AppLocalizations l, {String? only}) async {
    setState(() => _busy = true);
    final ctrl = ref.read(saveControllerProvider.notifier);
    final mineOnly = only != null && only.startsWith('mission:');
    final got = mineOnly
        ? (count: 0, gold: 0, materials: <MaterialKind, int>{}, shards: 0)
        : await ctrl.claimDailyFreebies(only: only);
    // 받는 사이 창을 닫았으면 여기서 끝(닫힌 뒤 ref 를 읽으면 예외) — 미션은 줄에 그대로 남는다.
    if (!mounted) return;
    var count = got.count;
    var gold = got.gold;
    final mats = Map<MaterialKind, int>.from(got.materials);
    var potions = 0;
    final data = ref.read(gameDataProvider).requireValue;
    final save = ref.read(saveControllerProvider).requireValue;
    final mcfg = data.missionConfig;
    if (mcfg != null &&
        mcfg.missions.isNotEmpty &&
        (only == null || mineOnly)) {
      final def = mcfg.missions[mcfg.activeIndex(save.missionClaims)];
      final today = dailyDateKey(ref.read(clockProvider).now());
      if (todayMissionReady(data, save, def, today)) {
        final m = await ctrl.claimMission(def.id);
        if (m != null) {
          count++;
          gold = addCurrency(gold, m.gold);
          for (final e in m.materials.entries) {
            mats[e.key] = (mats[e.key] ?? 0) + e.value;
          }
          potions = ctrl.takeLastPotions();
        }
      }
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (count == 0) {
      showCenterToast(context, l.todayNothing);
      return;
    }
    final extra = [
      if (got.shards > 0) l.todayShards('${got.shards}'),
      if (potions > 0) l.igPotionBought('$potions'),
    ];
    await showRewardPopup(
      context,
      title: only == null ? l.todayClaimedTitle : l.todayClaimedOne,
      subtitle: extra.isEmpty ? null : extra.join(' · '),
      iconWidget: gameIcon(
        'today',
        size: 34,
        fallback: Icons.checklist_rounded,
      ),
      gold: gold,
      materials: mats,
    );
  }
}
