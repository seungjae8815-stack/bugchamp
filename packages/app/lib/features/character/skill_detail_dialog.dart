import 'package:core_models/core_models.dart' as core;
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/game_data.dart';
import '../../domain/combat_power.dart';
import '../../domain/providers.dart';
import '../../domain/save_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/art.dart';
import '../../ui/colors.dart';
import '../../ui/format.dart';
import '../../ui/game_dialog.dart';
import '../../ui/labels.dart';
import '../../ui/toast.dart';

String _num(double x) {
  final s = x.toStringAsFixed(1);
  return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
}

String _pct(double x) => (x * 100).toStringAsFixed(x * 100 < 10 ? 1 : 0);
String _pct0(double x) => '${(x * 100).round()}';

/// 스킬 효과 한 줄 — 갈림길·심연 이번 주 스킬·쿨타임 감소까지 넣은 값.
String skillEffectText(
  AppLocalizations l,
  SkillDef def,
  SkillStat st,
  double cooldownMult,
) {
  final v = st.value();
  final d = _num(st.seconds);
  final text = switch (def.effect) {
    'materialFind' when def.isActive => l.skillFxMaterialBurst(_num(v), d),
    'materialFind' => l.skillFxMaterialFind(_pct(v)),
    'bugFind' => l.skillFxBugFind(_pct(v)),
    'bossDamage' => l.skillFxBossDamage(_pct(v)),
    'perPetAttack' => l.skillFxPerPetAttack(_pct(v)),
    'killHeal' => l.skillFxKillHeal(_pct(v)),
    'revive' => l.skillFxRevive(_pct(v)),
    'attackSpeed' => l.skillFxAttackSpeed(v.toStringAsFixed(2), d),
    'areaDamage' => l.skillFxAreaDamage(_num(v)),
    'petPower' => l.skillFxPetPower(v.toStringAsFixed(2), d),
    'burstDamage' => l.skillFxBurstDamage(_num(v)),
    'invulnerable' => l.skillFxInvulnerable(d),
    _ => def.effect,
  };
  return [
    text,
    for (final e in st.stats.entries) _statText(l, e.key, e.value),
    if (st.cooldown > 0)
      l.skillCooldown('${(st.cooldown * cooldownMult).round()}'),
  ].join(' · ');
}

String _statText(AppLocalizations l, UpgradeKind k, double v) =>
    passiveText(l, core.SpeciesPassive(statKey: k.key, value: v));

/// 갈림길 한쪽이 하는 일.
String skillForkText(AppLocalizations l, SkillForkOption o) => [
  for (final e in o.mods.entries)
    switch (e.key) {
      'power' => l.skillModPower(_pct0(e.value - 1)),
      'bossPower' => l.skillModBossPower(_pct0(e.value - 1)),
      'huntPower' => l.skillModHuntPower(_pct0(e.value - 1)),
      'duration' when e.value < 1 => l.skillModShorter(_pct0(1 - e.value)),
      'duration' => l.skillModLonger(_pct0(e.value - 1)),
      'cooldown' => l.skillModCooldown(_pct0(1 - e.value)),
      'timing' => l.skillModTiming(_num(e.value)),
      'reflect' => l.skillModReflect(_num(e.value)),
      'refund' => l.skillModRefund(_num(e.value)),
      'guard' => l.skillModGuard(_num(e.value)),
      'pets' => l.skillModPets(_num(e.value)),
      'autoReflect' => l.skillModAutoReflect,
      _ => '',
    },
  for (final e in o.stats.entries) _statText(l, e.key, e.value),
].where((t) => t.isNotEmpty).join(' · ');

/// 타이밍 보너스 — "정예 몬스터일 때 · 위력 ×2".
String skillTimingText(AppLocalizations l, SkillDef def, SkillStat st) {
  final t = def.timing;
  double bonus(double v) => 1 + (v - 1) * st.mod('timing');
  return [
    if (t['bossHpBelow'] case final v?) l.skillTimeBossHp(_pct0(v)),
    if (t['elite'] != null) l.skillTimeElite,
    if (t['eliteHpBelow'] case final v?) l.skillTimeEliteHp(_pct0(v)),
    if (t['fresh'] case final v?) l.skillTimeFresh(_num(v)),
    if (t['petsUp'] case final v?) l.skillTimePets(_num(v)),
    if (t['window'] case final v?) l.skillTimeWindow(_num(v)),
    if (t['mult'] case final v?) l.skillTimePower(_num(bonus(v))),
    if (t['durationMult'] case final v?) l.skillTimeDuration(_num(bonus(v))),
    if (t['cooldownRefund'] case final v?)
      l.skillTimeReflect(_pct0((v * st.mod('refund')).clamp(0.0, 1.0))),
  ].join(' · ');
}

String _elementText(
  AppLocalizations l,
  core.Element e,
  SkillElementFx fx,
  SkillDef def,
) => switch (e) {
  core.Element.fire => l.skillElementFire(_num(fx.seconds)),
  core.Element.water => l.skillElementWater(_pct0(fx.value)),
  core.Element.wood =>
    def.duration > Duration.zero
        ? l.skillElementWood(_pct0(fx.value))
        : l.skillElementWoodBurst(_pct0(fx.burst)),
  core.Element.metal => l.skillElementMetal(_num(fx.seconds), _pct0(fx.value)),
  core.Element.earth => l.skillElementEarth(_num(fx.seconds), _pct0(fx.value)),
};

String _chainText(AppLocalizations l, SkillChain c) => switch (c.effect) {
  'power' => l.skillChainPower(_pct0(c.value)),
  'duration' => l.skillChainDuration(_pct0(c.value)),
  'blocked' => l.skillChainBlocked(_pct0(c.value), '${c.max}'),
  'materialKill' => l.skillChainMaterial(_num(1 + c.value)),
  _ => '',
};

/// 장비·연구 쿨타임 감소(사냥 화면 `_skillCdMult` 와 같은 식).
double skillCooldownMultOf(SaveGame save, GameData data) {
  final run = data.runConfig;
  if (run == null) return 1;
  return skillCooldownMult(
    run,
    gearCut: equipmentSkillCooldownCut(
      equipmentBonus(save.equippedItems.values, data.itemConfig),
      budget: run.skillCooldownBudgetGear,
    ),
    research: data.researchFxOf(save),
  );
}

String skillErrText(AppLocalizations l, String err) => switch (err) {
  'not_enough_shards' => l.skillErrNotEnoughShards,
  'training_busy' => l.skillErrTrainingBusy,
  'not_enough_jelly' => l.notEnoughJelly,
  'slots_full' => l.skillSlotsFull,
  'already_owned' => l.skillErrAlreadyOwned,
  'not_owned' => l.skillErrNotOwned,
  'max_level' => l.skillErrMaxLevel,
  'not_ready' => l.skillErrNotReady,
  'max_grade' => l.skillErrMaxGrade,
  'no_free' => l.skillErrNoFree,
  'goal_grade' => l.skillErrGoalGrade,
  // 매핑 안 된 서버 코드를 원문으로 띄우지 않는다(2026-10-02 출시 점검).
  _ => l.guildErrGeneric,
};

const _titleStyle = TextStyle(
  color: kHoney,
  fontWeight: FontWeight.w800,
  fontSize: 12.5,
);
const _bodyStyle = TextStyle(color: Colors.white, fontSize: 12.5, height: 1.4);
const _noteStyle = TextStyle(color: Colors.white60, fontSize: 11, height: 1.35);

/// 스킬 하나의 상세(2026-12-28) — 효과·타이밍·오행 덤 · 목표 정하기 · 갈림길 · 효과 색.
class SkillDetailDialog extends ConsumerWidget {
  const SkillDetailDialog({super.key, required this.def});
  final SkillDef def;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final save = ref.watch(saveControllerProvider).requireValue;
    final data = ref.watch(gameDataProvider).requireValue;
    final cfg = data.skillConfig!;
    final now = ref.read(clockProvider).now().toUtc();
    final ctrl = ref.read(saveControllerProvider.notifier);
    final lv = save.skillLevels[def.id] ?? 0;
    final st = cfg.statAt(
      def,
      lv.clamp(1, cfg.maxLevel),
      skillTuneOf(save, data, now),
    );
    final isGoal = activeSkillGoal(save, cfg)?.id == def.id;
    final maxed = lv >= cfg.maxLevel;

    Future<bool> run(Future<String?> op, {String? done}) async {
      final err = await op;
      if (!context.mounted) return err == null;
      if (err != null) {
        showCenterToast(context, skillErrText(l, err));
      } else if (done != null) {
        showCenterToast(context, done);
      }
      return err == null;
    }

    Future<bool> confirm(String text) async =>
        await showGameDialog<bool>(
          context,
          title: def.name.resolve(locale),
          iconWidget: _art(40),
          content: Text(text, textAlign: TextAlign.center, style: _bodyStyle),
          actions: [
            TextButton(
              onPressed: popOnTap(context, false),
              child: Text(l.actionCancel),
            ),
            FilledButton(
              onPressed: popOnTap(context, true),
              child: Text(l.mailConfirm),
            ),
          ],
        ) ??
        false;

    final bug = save.equippedBugIds
        .map((id) => save.bugs.where((b) => b.id == id).firstOrNull)
        .nonNulls
        .firstOrNull;
    final elementFx = bug == null ? null : cfg.elements[bug.element];

    return GameDialog(
      title: def.name.resolve(locale),
      subtitle:
          '${gradeLabel(l, def.grade)} · '
          '${def.isActive ? l.skillKindActive : l.skillKindPassive}'
          '${lv > 0 ? ' · Lv.$lv' : ''}',
      iconWidget: _art(40),
      actions: [
        if (!maxed)
          isGoal
              ? TextButton(
                  onPressed: () => run(ctrl.setSkillGoal(null)),
                  child: Text(l.skillGoalClear),
                )
              : FilledButton(
                  onPressed: () => run(
                    ctrl.setSkillGoal(def.id),
                    done: l.skillGoalSetDone(def.name.resolve(locale)),
                  ),
                  child: Text(l.skillGoalSet),
                ),
        TextButton(onPressed: popOnTap(context), child: Text(l.actionClose)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            skillEffectText(l, def, st, skillCooldownMultOf(save, data)),
            textAlign: TextAlign.center,
            style: _bodyStyle,
          ),
          if (def.isActive) ...[
            const SizedBox(height: 12),
            Text(l.skillTimeTitle, style: _titleStyle),
            Text(skillTimingText(l, def, st), style: _bodyStyle),
            const SizedBox(height: 10),
            Text(
              bug == null
                  ? l.skillElementTitle
                  : '${l.skillElementTitle} · ${elementLabel(l, bug.element)}',
              style: _titleStyle,
            ),
            Text(
              bug == null || elementFx == null
                  ? l.skillElementNone
                  : _elementText(l, bug.element, elementFx, def),
              style: _bodyStyle,
            ),
          ],
          if (def.forks.isNotEmpty) ...[
            const SizedBox(height: 12),
            for (final e in def.forks.entries)
              _fork(l, locale, save, cfg, now, lv, e.key, e.value, (i) async {
                final old = save.skillExtras.forks[def.forkKey(e.key)];
                if (old == i) return;
                if (old != null &&
                    !await confirm(
                      l.skillForkConfirm(
                        cfg.forkTypes[e.value[i].type]?.resolve(locale) ?? '',
                        _num(cfg.forkRepickHours),
                      ),
                    )) {
                  return;
                }
                await run(ctrl.chooseSkillFork(def.id, e.key, i));
              }),
            Text(l.skillForkNote(_num(cfg.forkRepickHours)), style: _noteStyle),
          ],
          if (def.isActive && cfg.tints.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(l.skillTintTitle, style: _titleStyle),
            const SizedBox(height: 4),
            if (maxed)
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _tintChip(
                    l.skillTintDefault,
                    Colors.white,
                    on: save.skillExtras.tints[def.id] == null,
                    onTap: () => run(ctrl.setSkillTint(def.id, null)),
                  ),
                  for (final t in cfg.tints)
                    _tintChip(
                      t.name.resolve(locale),
                      Color(t.argb),
                      on: save.skillExtras.tints[def.id] == t.id,
                      owned: skillTintOwned(save, def.id, t.id),
                      onTap: () async {
                        if (!skillTintOwned(save, def.id, t.id) &&
                            !await confirm(
                              l.skillTintConfirm(
                                t.name.resolve(locale),
                                '${cfg.tintShards}',
                              ),
                            )) {
                          return;
                        }
                        await run(ctrl.setSkillTint(def.id, t.id));
                      },
                    ),
                ],
              ),
            const SizedBox(height: 4),
            Text(
              maxed ? l.skillTintNote('${cfg.tintShards}') : l.skillTintLocked,
              style: _noteStyle,
            ),
          ],
        ],
      ),
    );
  }

  Widget _art(double size) => skillImage(
    def.id,
    size: size,
    fallback: const Icon(Icons.auto_awesome_rounded, color: kHoney),
  );

  Widget _fork(
    AppLocalizations l,
    String locale,
    SaveGame save,
    SkillConfig cfg,
    DateTime now,
    int lv,
    int at,
    List<SkillForkOption> options,
    void Function(int) onPick,
  ) {
    final key = def.forkKey(at);
    final pick = save.skillExtras.forks[key];
    final open = lv >= at;
    final readyAt = save.skillExtras.forkReadyAt[key];
    final wait = readyAt == null
        ? Duration.zero
        : DateTime.fromMillisecondsSinceEpoch(
            readyAt * 1000,
            isUtc: true,
          ).difference(now);
    final status = !open
        ? l.skillForkLocked('$at')
        : pick != null && wait > Duration.zero
        ? l.skillForkWait(formatShortDuration(wait, l.localeName))
        : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            status == null
                ? l.skillForkAt('$at')
                : '${l.skillForkAt('$at')} · $status',
            style: _titleStyle,
          ),
          const SizedBox(height: 4),
          for (final (i, o) in options.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: open ? () => onPick(i) : null,
                child: Opacity(
                  opacity: open ? 1 : 0.5,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: pick == i
                          ? kHoney.withValues(alpha: 0.22)
                          : const Color(0x18FFFFFF),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: pick == i ? kHoney : const Color(0x33FFFFFF),
                        width: pick == i ? 1.6 : 1,
                      ),
                    ),
                    child: Text.rich(
                      TextSpan(
                        text: cfg.forkTypes[o.type]?.resolve(locale) ?? o.type,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                        children: [
                          TextSpan(
                            text: '  ${skillForkText(l, o)}',
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                      style: _bodyStyle,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _tintChip(
    String name,
    Color color, {
    required bool on,
    bool owned = true,
    required VoidCallback onTap,
  }) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Opacity(
      opacity: owned ? 1 : 0.6,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: on ? kHoney : color.withValues(alpha: 0.6),
            width: on ? 2 : 1,
          ),
        ),
        child: Text(
          name,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    ),
  );
}

/// 연계 목록 — 찾은 것은 앞뒤와 효과, 못 찾은 것은 뒤 스킬만 보인다(시험해 볼 거리).
Future<void> showSkillChains(
  BuildContext context,
  SkillConfig cfg,
  SaveGame save,
) {
  final l = AppLocalizations.of(context);
  final locale = Localizations.localeOf(context).languageCode;
  final found = save.skillExtras.chainsFound;
  Widget art(String? id) => id == null
      ? const SizedBox(
          width: 30,
          height: 30,
          child: Center(child: Text('?', style: _titleStyle)),
        )
      : skillImage(
          id,
          size: 30,
          fallback: const Icon(Icons.bolt_rounded, color: kHoney, size: 24),
        );
  String name(String id) => cfg.byId(id)?.name.resolve(locale) ?? '';
  return showGameDialog<void>(
    context,
    title: l.skillChainsTitle,
    subtitle: '${found.length} / ${cfg.chains.length}',
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.skillChainsBody, style: _noteStyle),
        const SizedBox(height: 10),
        for (final c in cfg.chains)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                art(found.contains(c.id) ? c.from : null),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 3),
                  child: Text('→', style: _titleStyle),
                ),
                art(c.to),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    found.contains(c.id)
                        ? '${name(c.from)} → ${name(c.to)}\n${_chainText(l, c)}'
                        : '??? → ${name(c.to)}',
                    style: found.contains(c.id) ? _bodyStyle : _noteStyle,
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
    actions: [gameDialogButton(l.actionClose, popOnTap(context))],
  );
}
