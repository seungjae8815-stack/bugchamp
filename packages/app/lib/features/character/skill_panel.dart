import 'dart:async';
import 'dart:math' as math;

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/providers.dart';
import '../shop/craft_screen.dart' show StoreHintLine;
import '../../domain/save_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/art.dart';
import '../../ui/format.dart';
import '../../ui/game_dialog.dart';
import '../../ui/labels.dart';
import '../../ui/toast.dart';
import '../../domain/combat_power.dart';
import 'skill_detail_dialog.dart';
import 'skill_gacha_dialog.dart';
import 'skill_grade_up_dialog.dart';
import '../../ui/colors.dart';
import '../../domain/red_dots.dart';
import '../../ui/red_dot.dart';
import '../../ui/tour.dart';

const _honey = kHoney;

/// 장착 칸 한 변(논리 px). 칸 5개가 한 줄에 들어가야 한다.
const double _kSlotChip = 44;

/// 스킬 탭의 스킬 패널(CLAUDE.md §2.8).
///
/// 위: 장착 칸 · 만능 조각 · 수련 중 막대. 아래: 12종을 **등급 순**으로.
/// 한 줄 = 이름·등급·레벨 · 효과 · 조각 진행 · [장착][수련].
class SkillPanel extends ConsumerStatefulWidget {
  const SkillPanel({super.key, required this.save});
  final SaveGame save;

  @override
  ConsumerState<SkillPanel> createState() => _SkillPanelState();
}

class _SkillPanelState extends ConsumerState<SkillPanel> {
  Timer? _tick;

  /// 지금 고치는 세트 — 보스 세트인가.
  bool _boss = false;

  List<String> get _set => skillSetOf(widget.save, boss: _boss);

  @override
  void initState() {
    super.initState();
    // 수련 남은 시간을 1초마다 다시 그린다 — 세이브는 안 바뀌어도 시계는 간다.
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && widget.save.skillTrainingId != null) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  SaveController get _ctrl => ref.read(saveControllerProvider.notifier);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cfg = ref.watch(gameDataProvider).value?.skillConfig;
    if (cfg == null) return const SizedBox.shrink();
    final save = widget.save;
    final locale = Localizations.localeOf(context).languageCode;
    final slots = cfg.slotsFor(save.topTier);
    final sorted = [...cfg.skills]
      ..sort((a, b) => a.grade.index.compareTo(b.grade.index));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(l, cfg, save, slots, locale),
        ?_gradeUpHint(l, cfg, save, locale),
        if (save.skillTrainingId != null) ...[
          const SizedBox(height: 6),
          _trainingBar(l, cfg, save, locale),
        ],
        const SizedBox(height: 6),
        Expanded(
          child: tourMark(
            'skill.list',
            ListView(
              padding: EdgeInsets.zero,
              children: [
                // 첫 스킬 무료(2026-11-26) — 일반 스킬 줄의 "무료로 열기"로 고른다.
                if (freeSkillPickAvailable(save, cfg)) _freePickBanner(l),
                // 스킬 입문 패키지(희귀 스킬 하나 바로 해금) — 안 산 사람에게만 한 줄(2026-11-26).
                const StoreHintLine(productId: 'skill_starter'),
                for (final def in sorted)
                  _row(l, cfg, save, def, locale, slots),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    l.skillHowToGet,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _header(
    AppLocalizations l,
    SkillConfig cfg,
    SaveGame save,
    int slots,
    String locale,
  ) {
    final more = slots < cfg.maxSlots;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: _box(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // 버튼 셋이 먼저 자리를 잡고, 남은 폭에서 말줄임 — 영어("Equipped 2/5")가 길어
              // 오른쪽 [Upgrade] 버튼이 잘렸다(2026-10-09 점검).
              Expanded(
                child: Text(
                  l.skillSlotsInfo('${_set.length}', '$slots'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _honey,
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              // 오늘 무료 뽑기·무료 소탕이 남았으면 빨간 점(2026-10-19 — 하루 무료를 모르고 지나갔다).
              RedDotBadge(
                show: ref.watch(redDotsProvider).skillDraw,
                child: tourMark(
                  'skill.gacha',
                  _button(
                    l.skillGacha,
                    () => _open(SkillGachaDialog(cfg: cfg, locale: locale)),
                    accent: _honey,
                    art: 'gacha',
                  ),
                ),
              ),
              const SizedBox(width: 5),
              RedDotBadge(
                show: ref.watch(redDotsProvider).skillSweep,
                child: tourMark(
                  'skill.sweep',
                  _button(
                    l.skillSweep,
                    () => _open(SkillSweepDialog(cfg: cfg, locale: locale)),
                    accent: const Color(0xFF4FC3F7),
                    art: 'sweep',
                  ),
                ),
              ),
              const SizedBox(width: 5),
              // 놀고 있는 조각으로 승급할 수 있으면 빨간 점(2026-10-08 사장님 — 최상위 유저도 몰라서 수천 개를 쌓아 뒀다).
              Stack(
                clipBehavior: Clip.none,
                children: [
                  tourMark(
                    'skill.grade',
                    _button(
                      l.skillGradeUp,
                      () => _open(SkillGradeUpDialog(cfg: cfg, locale: locale)),
                      accent: const Color(0xFFCE93D8),
                      art: 'gradeup',
                    ),
                  ),
                  if (skillIdleGradeUps(cfg, save).isNotEmpty)
                    const Positioned(top: -3, right: -3, child: RedDot()),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          // 등급 만능 조각 = **스킬 재료**. 일반은 아래 등급이 없어 만들 수 없으니 뺀다.
          //
          // 제목 없이 '희귀 만능 0' 만 있으면 그게 재료인지 모른다(실기 지적
          // 2026-09-16). 무엇을 모으는 중인지 한 줄로 말해 준다.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.skillShardsTitle,
                style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                // 순서: **조각 4등급 먼저, 그 뒤에 만능 조각**(사장님 지시
                // 2026-09-20). 등급마다 조각·만능을 붙여 놓으니 같은 줄에
                // 두 종류가 번갈아 나와 무엇이 무엇인지 읽기 어려웠다.
                child: tourMark(
                  'skill.shards',
                  Wrap(
                    spacing: 8,
                    runSpacing: 3,
                    children: [
                      for (final g in kSkillGrades)
                        _shardTally(l, cfg, save, g),
                      // 만능은 일반 등급이 없다 — 아래 등급이 없어 만들 수 없다.
                      for (final g in kSkillGrades.skip(1))
                        if (save.gradeShards(g) > 0)
                          _shardTally(l, cfg, save, g, wild: true),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: [
              _button(
                l.skillSetHunt,
                () => setState(() => _boss = false),
                on: !_boss,
              ),
              _button(
                l.skillSetBoss,
                () => setState(() => _boss = true),
                on: _boss,
              ),
              _button(
                '${l.skillChainsButton} '
                '${save.skillExtras.chainsFound.length}/${cfg.chains.length}',
                () => showSkillChains(context, cfg, save),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: tourMark(
                  'skill.slots',
                  Wrap(
                    runSpacing: 5,
                    children: [
                      for (var i = 0; i < cfg.maxSlots; i++) ...[
                        if (i > 0) _slotLink(cfg, save, i),
                        _slotChip(cfg, save, i, slots, locale),
                      ],
                    ],
                  ),
                ),
              ),
              if (_boss && save.skillExtras.bossSet != null)
                _button(l.skillSetReset, () => _run(_ctrl.clearBossSkillSet())),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              !_boss
                  ? l.skillOrderHint
                  : save.skillExtras.bossSet == null
                  ? l.skillSetBossSame
                  : '${l.skillSetBossOwn} · ${l.skillOrderHint}',
              style: const TextStyle(color: Colors.white54, fontSize: 10.5),
            ),
          ),
          if (_goalText(l, cfg, save, locale) case final goal?)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                goal,
                style: const TextStyle(
                  color: Color(0xFFCE93D8),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          if (_abyssText(l, cfg, save, locale) case final week?)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                week,
                style: const TextStyle(color: Color(0xFF80DEEA), fontSize: 11),
              ),
            ),
          if (more)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l.skillNextSlotHint,
                style: const TextStyle(color: Colors.white38, fontSize: 10.5),
              ),
            ),
        ],
      ),
    );
  }

  String? _goalText(
    AppLocalizations l,
    SkillConfig cfg,
    SaveGame save,
    String locale,
  ) {
    final goal = activeSkillGoal(save, cfg);
    if (goal == null) return l.skillGoalHintTab;
    final name = goal.name.resolve(locale);
    final left = skillGoalBossesLeft(save, cfg, goal);
    return left > 0 ? l.skillGoalLeft(name, '$left') : l.skillGoalReady(name);
  }

  /// 심연이 열린 사람에게만 — 이번 주 강해지는 스킬 둘.
  String? _abyssText(
    AppLocalizations l,
    SkillConfig cfg,
    SaveGame save,
    String locale,
  ) {
    final data = ref.read(gameDataProvider).value;
    if (!save.abyssUnlocked || data == null) return null;
    final names = [
      for (final id in abyssWeeklySkillsNow(
        data,
        ref.read(clockProvider).now(),
      ))
        ?cfg.byId(id)?.name.resolve(locale),
    ];
    return names.isEmpty
        ? null
        : l.skillAbyssWeekly(names.join(' · '), '${cfg.abyssWeeklyPower}');
  }

  Future<void> _run(Future<String?> op) async {
    final err = await op;
    if (!mounted || err == null) return;
    showCenterToast(context, skillErrText(AppLocalizations.of(context), err));
  }

  /// 칸 사이 — 찾은 연계가 이어지면 꿀색 줄.
  Widget _slotLink(SkillConfig cfg, SaveGame save, int i) {
    final chain = cfg.chainInto(_set, i);
    final linked =
        chain != null && save.skillExtras.chainsFound.contains(chain.id);
    return SizedBox(
      width: 7,
      height: _kSlotChip,
      child: Center(
        child: Container(
          height: 4,
          color: linked ? _honey : Colors.transparent,
        ),
      ),
    );
  }

  void _open(Widget dialog) => showDialog<void>(
    context: context,
    barrierColor: const Color(0xB3000000),
    builder: (_) => dialog,
  );

  /// 등급 한 칸 — **그 등급 스킬 조각의 합**과 **만능 조각 수**.
  ///
  /// 예전엔 만능 조각만 '희귀 만능 0' 식으로 있어서, 정작 모으고 있는
  /// 스킬 조각이 몇 개인지 화면 어디에도 없었다(실기 지적 2026-09-20).
  /// 승급이 **같은 등급 10개** 단위라 등급별 합계가 바로 쓰이는 숫자다.
  /// 만능은 겹치지 않게 뒤에 따로 붙인다 — 합쳐 세면 승급 계산이 틀어진다.
  Widget _shardTally(
    AppLocalizations l,
    SkillConfig cfg,
    SaveGame save,
    Grade g, {
    bool wild = false,
  }) {
    int count;
    if (wild) {
      count = save.gradeShards(g);
    } else {
      count = 0;
      for (final def in cfg.skills) {
        if (def.grade == g) count += save.skillShards[def.id] ?? 0;
      }
    }
    return Tooltip(
      message: wild
          ? '${l.skillGradeWild(gradeLabel(l, g))} $count'
          : '${gradeLabel(l, g)} ${l.skillShardsTitle} $count',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          skillShardImage(g, size: 14, wild: wild),
          const SizedBox(width: 2),
          Text(
            '$count',
            style: TextStyle(
              color: gradeColor(g),
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _slotChip(
    SkillConfig cfg,
    SaveGame save,
    int i,
    int slots,
    String locale,
  ) {
    final open = i < slots;
    final def = i < _set.length ? cfg.byId(_set[i]) : null;
    final color = def == null ? Colors.white24 : gradeColor(def.grade);
    // 액티브는 **원**, 패시브는 **둥근 사각**(사장님 지시 2026-09-20).
    // 홈 스킬 바에서 누를 수 있는 칸이 원이라 모양이 곧 "누르는 것"이라는
    // 뜻이 된다. 글자를 넣기엔 칸이 작아 모양으로 가른다 — 무엇을 꼈는지는
    // 그림이 말하고, 이름은 길게 눌러(툴팁) 확인한다.
    final active = def?.isActive ?? false;
    final chip = Container(
      width: _kSlotChip,
      height: _kSlotChip,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: def == null
            ? const Color(0x22000000)
            : color.withValues(alpha: 0.25),
        shape: active ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: active ? null : BorderRadius.circular(9),
        border: Border.all(
          color: open ? color : const Color(0x11FFFFFF),
          width: active ? 1.6 : 1.2,
        ),
      ),
      child: !open
          ? const Icon(Icons.lock_rounded, size: 14, color: Colors.white24)
          : def == null
          ? const Icon(Icons.add_rounded, size: 16, color: Colors.white38)
          : skillImage(
              def.id,
              size: _kSlotChip - 11,
              fallback: Icon(
                active ? Icons.flash_on_rounded : Icons.shield_moon_rounded,
                size: 17,
                color: Colors.white,
              ),
            ),
    );
    if (def == null) return chip;
    return Tooltip(
      message:
          '${def.name.resolve(locale)} · '
          '${def.isActive ? AppLocalizations.of(context).skillKindActive : AppLocalizations.of(context).skillKindPassive}',
      child: GestureDetector(
        onTap: i == 0
            ? null
            : () => _run(_ctrl.moveSkillForward(i, boss: _boss)),
        child: chip,
      ),
    );
  }

  Widget _trainingBar(
    AppLocalizations l,
    SkillConfig cfg,
    SaveGame save,
    String locale,
  ) {
    final def = cfg.byId(save.skillTrainingId!);
    final endsAt = save.skillTrainingEndsAt!;
    final now = ref.read(clockProvider).now().toUtc();
    final left = endsAt.difference(now);
    final done = left <= Duration.zero;
    final lv = (save.skillLevels[save.skillTrainingId!] ?? 0) + 1;
    final total = def == null ? Duration.zero : cfg.trainDuration(def, lv - 1);
    final progress = total.inSeconds <= 0
        ? 1.0
        : (1 - left.inSeconds / total.inSeconds).clamp(0.0, 1.0);
    final jelly = cfg.trainJelly(left);
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
      decoration: _box(border: const Color(0xAA4FC3F7)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.skillTrainingNow(
                    def?.name.resolve(locale) ?? '?',
                    '$lv',
                    formatShortDuration(left, l.localeName),
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 5,
                    backgroundColor: const Color(0x33FFFFFF),
                    color: const Color(0xFF4FC3F7),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (done)
            _button(l.skillTrainClaim, () => _complete(l, cfg, locale))
          else
            _button(
              l.actionInstant,
              () => _confirmInstant(l, cfg, jelly, locale),
              accent: const Color(0xFF4FC3F7),
              jellyCost: jelly,
            ),
        ],
      ),
    );
  }

  Widget _row(
    AppLocalizations l,
    SkillConfig cfg,
    SaveGame save,
    SkillDef def,
    String locale,
    int slots,
  ) {
    final lv = save.skillLevels[def.id] ?? 0;
    final owned = lv > 0;
    final maxed = lv >= cfg.maxLevel;
    final equipped = _set.contains(def.id);
    final isGoal = !maxed && save.skillExtras.goal == def.id;
    final have = save.skillShards[def.id] ?? 0;
    final need = owned
        ? cfg.shardsForLevel(def, lv)
        : cfg.unlockShardsFor(def.grade);
    // 모자란 만큼 메울 수 있는 그 등급 만능 조각(수련·해금 둘 다, 2026-10-10) — 진행도에 같이 보여야
    // "만능 조각이 있는데 왜 안 되지"가 안 생긴다.
    final wild = math.min(
      save.gradeShards(def.grade),
      math.max(0, need - have),
    );
    final canUnlock = !owned && skillUnlockCost(save, cfg, def).enough;
    final freePick =
        !owned &&
        def.grade == Grade.common &&
        freeSkillPickAvailable(save, cfg);
    final color = gradeColor(def.grade);
    final training = save.skillTrainingId == def.id;

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.fromLTRB(0, 0, 8, 0),
      decoration: _box(border: equipped ? _honey : const Color(0x22FFFFFF)),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: color),
            const SizedBox(width: 6),
            // 스킬 아트. 미보유는 흑백 실루엣으로 — 채워 갈 대상이 보여야 한다.
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: _SkillArt(
                id: def.id,
                owned: owned,
                active: def.isActive,
                size: 38,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: InkWell(
                onTap: () => _open(SkillDetailDialog(def: def)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            def.isActive
                                ? Icons.bolt_rounded
                                : Icons.auto_awesome_rounded,
                            size: 15,
                            color: def.isActive
                                ? const Color(0xFF4FC3F7)
                                : _honey,
                          ),
                          const SizedBox(width: 4),
                          // 이름 + 등급을 한 칸으로 — 따로 두면 빈 칸(Spacer)이 자리를 절반 가져가
                          // 영어·일본어 이름이 "Lurin…" 으로 잘렸다(2026-12-27 에뮬 점검).
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Row(
                                children: [
                                  Text(
                                    def.name.resolve(locale),
                                    style: TextStyle(
                                      color: owned
                                          ? Colors.white
                                          : Colors.white60,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${gradeLabel(l, def.grade)} · '
                                    '${def.isActive ? l.skillKindActive : l.skillKindPassive}',
                                    style: TextStyle(
                                      color: color,
                                      fontSize: 10.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          if (!owned)
                            Icon(
                              Icons.lock_rounded,
                              size: 14,
                              color: Colors.white38,
                              semanticLabel: l.skillLocked,
                            )
                          else
                            Text(
                              maxed ? l.skillMaxLevel : 'Lv.$lv',
                              style: const TextStyle(
                                color: _honey,
                                fontWeight: FontWeight.w800,
                                fontSize: 11.5,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _effectText(l, def, lv.clamp(1, cfg.maxLevel)),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                      if (!maxed) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(3),
                                child: LinearProgressIndicator(
                                  value: need <= 0
                                      ? 1
                                      : ((have + wild) / need).clamp(0.0, 1.0),
                                  minHeight: 4,
                                  backgroundColor: const Color(0x22FFFFFF),
                                  color: color,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              maxLines: 1,
                              wild > 0
                                  ? l.skillShardProgressWild(
                                      '$have',
                                      '$wild',
                                      '$need',
                                    )
                                  : l.skillShardProgress('$have', '$need'),
                              style: const TextStyle(
                                color: Colors.white54,
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 3),
                      // 누르면 상세 — 고를 갈림길이 있으면 그 말을, 목표면 목표 표시를 앞에.
                      Text(
                        '${[if (isGoal) l.skillGoalBadge, openForks(save, def).isNotEmpty ? l.skillForkPick : l.skillDetailOpen].join(' · ')} ›',
                        style: TextStyle(
                          color: isGoal || openForks(save, def).isNotEmpty
                              ? _honey
                              : Colors.white60,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (owned) ...[
              const SizedBox(width: 8),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _button(
                    equipped ? l.skillUnequip : l.skillEquip,
                    () => _toggle(l, def),
                    on: equipped,
                  ),
                  if (!maxed && !training) ...[
                    const SizedBox(height: 4),
                    _button(
                      l.skillTrain,
                      () => _train(l, cfg, save, def, locale),
                      dim: save.skillTrainingId != null,
                    ),
                  ],
                ],
              ),
            ] else if (freePick) ...[
              const SizedBox(width: 8),
              Center(
                child: _button(
                  l.skillFreePickGo,
                  () => _freePick(l, def, locale),
                  on: true,
                ),
              ),
            ] else if (canUnlock) ...[
              const SizedBox(width: 8),
              Center(
                child: _button(
                  l.skillUnlock,
                  () => _unlock(l, cfg, save, def, locale),
                  on: true,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _effectText(AppLocalizations l, SkillDef def, int lv) {
    final data = ref.read(gameDataProvider).requireValue;
    return skillEffectText(
      l,
      def,
      data.skillConfig!.statAt(
        def,
        lv,
        skillTuneOf(widget.save, data, ref.read(clockProvider).now()),
      ),
      skillCooldownMultOf(widget.save, data),
    );
  }

  Future<void> _toggle(AppLocalizations l, SkillDef def) async {
    final err = await _ctrl.toggleSkill(def.id, boss: _boss);
    if (!mounted || err == null) return;
    showCenterToast(context, skillErrText(l, err));
  }

  /// 만능 조각을 섞어 해금 — 무엇을 얼마나 태우는지 먼저 보여 주고 확인받는다(만능은 되돌릴 수 없다).
  Future<void> _unlock(
    AppLocalizations l,
    SkillConfig cfg,
    SaveGame save,
    SkillDef def,
    String locale,
  ) async {
    final cost = skillUnlockCost(save, cfg, def);
    final ok = await showGameDialog<bool>(
      context,
      title: l.skillUnlockTitle(def.name.resolve(locale)),
      icon: Icons.lock_open_rounded,
      content: Text(
        '${_effectText(l, def, 1)}\n\n'
        '${l.skillUnlockCostWithAny('${cost.shards}', '${cost.gradeShards}')}',
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 13),
      ),
      actions: [
        TextButton(
          onPressed: () =>
              Navigator.of(context, rootNavigator: true).pop(false),
          child: Text(l.actionCancel),
        ),
        FilledButton(
          onPressed: cost.enough
              ? () => Navigator.of(context, rootNavigator: true).pop(true)
              : null,
          child: Text(cost.enough ? l.skillUnlock : l.skillErrNotEnoughShards),
        ),
      ],
    );
    if (ok != true || !mounted) return;
    final err = await _ctrl.unlockSkill(def.id);
    if (!mounted) return;
    showCenterToast(
      context,
      err == null
          ? l.skillUnlocked(def.name.resolve(locale))
          : skillErrText(l, err),
    );
  }

  Widget _freePickBanner(AppLocalizations l) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFFFFE082), Color(0xFFFFB300)],
      ),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(
      l.skillFreePickBanner,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: Color(0xFF3A2A08),
        fontSize: 13,
        fontWeight: FontWeight.w900,
      ),
    ),
  );

  Future<void> _freePick(
    AppLocalizations l,
    SkillDef def,
    String locale,
  ) async {
    final name = def.name.resolve(locale);
    final ok = await showGameDialog<bool>(
      context,
      title: l.skillFreePickTitle(name),
      icon: Icons.lock_open_rounded,
      content: Text(
        '${_effectText(l, def, 1)}\n\n${l.skillFreePickBody}',
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 13),
      ),
      actions: [
        TextButton(
          onPressed: () =>
              Navigator.of(context, rootNavigator: true).pop(false),
          child: Text(l.actionCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(true),
          child: Text(l.skillFreePickGo),
        ),
      ],
    );
    if (ok != true || !mounted) return;
    final err = await _ctrl.pickFreeSkill(def.id);
    if (!mounted) return;
    showCenterToast(
      context,
      err == null ? l.skillUnlocked(name) : skillErrText(l, err),
    );
  }

  Future<void> _train(
    AppLocalizations l,
    SkillConfig cfg,
    SaveGame save,
    SkillDef def,
    String locale,
  ) async {
    if (save.skillTrainingId != null) {
      showCenterToast(context, l.skillErrTrainingBusy);
      return;
    }
    final lv = save.skillLevels[def.id] ?? 0;
    final cost = skillTrainCost(save, cfg, def);
    final time = formatShortDuration(cfg.trainDuration(def, lv), l.localeName);
    final costText = cost.gradeShards > 0
        ? l.skillTrainCostWithAny('${cost.shards}', '${cost.gradeShards}', time)
        : l.skillTrainCostShards('${cost.shards}', time);
    final ok = await showGameDialog<bool>(
      context,
      title: l.skillTrainTitle(def.name.resolve(locale)),
      iconWidget: gameIcon(
        'gradeup',
        size: 40,
        fallback: Icons.auto_awesome_rounded,
        assetPath: 'assets/images/ui/skill/gradeup.webp',
      ),
      subtitle: 'Lv.$lv → Lv.${lv + 1}',
      content: Text(
        '${_effectText(l, def, lv + 1)}\n\n$costText',
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 13),
      ),
      actions: [
        TextButton(
          onPressed: () =>
              Navigator.of(context, rootNavigator: true).pop(false),
          child: Text(l.actionCancel),
        ),
        FilledButton(
          onPressed: cost.enough
              ? () => Navigator.of(context, rootNavigator: true).pop(true)
              : null,
          child: Text(cost.enough ? l.skillTrain : l.skillErrNotEnoughShards),
        ),
      ],
    );
    if (ok != true || !mounted) return;
    final err = await _ctrl.startSkillTraining(def.id);
    if (!mounted || err == null) return;
    showCenterToast(context, skillErrText(l, err));
  }

  Future<void> _confirmInstant(
    AppLocalizations l,
    SkillConfig cfg,
    int jelly,
    String locale,
  ) async {
    final ok = await showGameDialog<bool>(
      context,
      title: l.skillTrainConfirmTitle,
      icon: Icons.bolt_rounded,
      content: Text(
        l.skillTrainConfirm('$jelly'),
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 13),
      ),
      actions: [
        TextButton(
          onPressed: () =>
              Navigator.of(context, rootNavigator: true).pop(false),
          child: Text(l.actionCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(true),
          child: jellyPrice(cost: jelly, label: l.actionInstant),
        ),
      ],
    );
    if (ok != true || !mounted) return;
    await _complete(l, cfg, locale, viaJelly: true);
  }

  Future<void> _complete(
    AppLocalizations l,
    SkillConfig cfg,
    String locale, {
    bool viaJelly = false,
  }) async {
    final id = widget.save.skillTrainingId;
    final err = await _ctrl.completeSkillTraining(viaJelly: viaJelly);
    if (!mounted) return;
    if (err != null) {
      showCenterToast(context, skillErrText(l, err));
      return;
    }
    final save = ref.read(saveControllerProvider).value;
    final def = id == null ? null : cfg.byId(id);
    if (save == null || def == null) return;
    showCenterToast(
      context,
      l.skillLevelUpDone(def.name.resolve(locale), '${save.skillLevels[id]}'),
    );
  }

  /// 승급 안내 띠 — "안 쓰는 조각으로 영웅 만능 조각 12개를 만들 수 있어요" + 바로 승급 창.
  Widget? _gradeUpHint(
    AppLocalizations l,
    SkillConfig cfg,
    SaveGame save,
    String locale,
  ) {
    final ups = skillIdleGradeUps(cfg, save);
    if (ups.isEmpty) return null;
    // 가장 높은 등급 하나만 크게 말한다(여러 줄이면 안 읽힌다).
    final top = ups.keys.reduce((a, b) => a.index > b.index ? a : b);
    const purple = Color(0xFFCE93D8);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: InkWell(
        onTap: () => _open(SkillGradeUpDialog(cfg: cfg, locale: locale)),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0x33CE93D8),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: purple, width: 1.4),
          ),
          child: Row(
            children: [
              skillButtonImage(
                'gradeup',
                size: 22,
                fallback: const Icon(Icons.upgrade_rounded, color: purple),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.skillGradeUpHint(gradeLabel(l, top), '${ups[top]}'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                l.skillGradeUpHintGo,
                style: const TextStyle(
                  color: purple,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: purple, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  Widget _button(
    String text,
    VoidCallback onTap, {
    bool on = false,
    bool dim = false,
    Color? accent,
    String? art,

    /// 값이 있으면 글자 대신 **젤리 가격표**(아이콘+숫자)를 그린다.
    int? jellyCost,
  }) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Container(
      constraints: const BoxConstraints(minWidth: 54),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        // 장착은 **꽉 찬 꿀색**, 해제는 어두운 판(사장님 지시 2026-09-20).
        // 옅은 칠(0x33)로만 갈랐더니 무엇을 끼고 있는지 한눈에 안 보였다.
        color: on ? _honey : (accent ?? Colors.white).withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: on ? _honey : (accent ?? Colors.white).withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 버튼 아트(없으면 글자만) — 있어도 없어도 배치가 같아야 한다.
          if (art != null) ...[
            skillButtonImage(art, size: 16, fallback: const SizedBox.shrink()),
            const SizedBox(width: 4),
          ],
          if (jellyCost != null)
            jellyPrice(
              cost: jellyCost,
              label: text,
              size: 13,
              fontSize: 11.5,
              color: dim ? const Color(0x66FFFFFF) : Colors.white,
            )
          else
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                // 꿀색 판 위에서는 흰 글자가 묻는다.
                color: on
                    ? kHoneyInk
                    : (dim ? const Color(0x66FFFFFF) : Colors.white),
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
        ],
      ),
    ),
  );

  BoxDecoration _box({Color border = const Color(0x22FFFFFF)}) => BoxDecoration(
    color: const Color(0x55121A10),
    borderRadius: BorderRadius.circular(10),
    border: Border.all(color: border),
  );
}

/// 스킬 카드·스킬 바의 아트 썸네일.
///
/// 미보유 스킬은 **흑백 실루엣**으로 둔다(도감의 미수집 보스와 같은 규칙) —
/// 무엇을 모으는 중인지 보이지 않으면 해금이 목표가 되지 않는다.
/// 애셋이 없으면 예전 Material 아이콘으로 폴백한다.
class _SkillArt extends StatelessWidget {
  const _SkillArt({
    required this.id,
    required this.owned,
    required this.active,
    required this.size,
  });

  final String id;
  final bool owned;
  final bool active;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(
      active ? Icons.bolt_rounded : Icons.auto_awesome_rounded,
      size: size * 0.62,
      color: active ? const Color(0xFF4FC3F7) : _honey,
    );
    final art = skillImage(id, size: size, fallback: fallback);
    if (owned) return art;
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix(<double>[
        0.2126, 0.7152, 0.0722, 0, 0, //
        0.2126, 0.7152, 0.0722, 0, 0, //
        0.2126, 0.7152, 0.0722, 0, 0, //
        0, 0, 0, 0.45, 0,
      ]),
      child: art,
    );
  }
}

/// **놀고 있는 조각**(장착하지도 목표로 정하지도 않은 스킬의 조각 + 그 등급 만능 조각)으로 만들 수 있는 윗등급 만능 조각 수.
/// 장착 스킬의 조각은 수련 재료라 세지 않는다(승급 창도 기본은 아무것도 고르지 않는다).
Map<Grade, int> skillIdleGradeUps(SkillConfig cfg, SaveGame save) {
  final ratio = cfg.gradeUpRatio;
  if (ratio <= 0) return const {};
  final out = <Grade, int>{};
  for (var i = 0; i + 1 < kSkillGrades.length; i++) {
    final g = kSkillGrades[i];
    var idle = save.gradeShards(g);
    for (final d in cfg.skills) {
      if (d.grade != g ||
          save.equippedSkills.contains(d.id) ||
          skillSetOf(save, boss: true).contains(d.id) ||
          save.skillExtras.goal == d.id) {
        continue;
      }
      idle += save.skillShards[d.id] ?? 0;
    }
    final n = idle ~/ ratio;
    if (n > 0) out[kSkillGrades[i + 1]] = n;
  }
  return out;
}
