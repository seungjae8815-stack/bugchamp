import 'dart:math' as math;

import 'package:core_battle/core_battle.dart';
import 'package:core_models/core_models.dart' hide Element;
import 'package:core_models/core_models.dart' as cm show Element;
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart' show kDefaultStorageCapacity;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/game_data.dart';
import '../../domain/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/element_wheel.dart';
import '../../ui/fairy_art.dart' show fairyNum;
import '../../ui/labels.dart';
import '../../ui/tier_label.dart';
import '../../ui/colors.dart';
import '../../ui/format.dart' show formatShortDuration;
import '../battle/training_screen.dart' show duelRoleLabel, trainSlotLabel;

const _honey = kHoney;

/// 공략집 — 설정 → 공략집. 곤충 개체 변수(오행·주특기·기질·크기·포텐셜·특성·이색)와
/// 결투·훈련·짝짓기 용어를 한 곳에서 설명한다(2026-10-01 사장님 요청 — 오행 관계도가
/// 대회 화면 안에만 숨어 있어 어디에도 안 보였다).
///
/// 숫자는 **JSON 에서 읽는다**(§6) — 상극 배율·훈련 칸 상한 보정·특성 %·이색 확률을 문구에
/// 박으면 밸런스를 바꿀 때 공략집만 옛 값으로 남는다(관계도 "1.5배"가 그렇게 남았다).
///
/// 훈련은 v2(포인트 배분 · 칸 10종 · 다시 찍기 · 결투석 · 탭 반격, docs/design_training_v2.md) 기준이다
/// (2026-10-09 점검 — 옛 v1 훈련 상한 보정·"5가지 능력치"·부위 강화 설명이 남아 있었다).
class GuideScreen extends ConsumerWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final data = ref.watch(gameDataProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(l.guideTitle)),
      body: data == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.fromLTRB(
                12,
                8,
                12,
                16 + MediaQuery.viewPaddingOf(context).bottom,
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 2, 4, 10),
                  child: Text(
                    l.guideIntro,
                    style: const TextStyle(
                      color: Color(0xB3FFFFFF),
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                  ),
                ),
                ..._sections(l, data),
              ],
            ),
    );
  }

  List<Widget> _sections(AppLocalizations l, GameData data) {
    final battle = data.battleConfig ?? const BattleConfig();
    final train = battle.training;
    final duel = DuelParams.fromJson(battle.duelJson);
    final pet = data.petConfig;
    // 개체 등급이 켜지면 포텐셜(★)·합성 대신 등급·정수 문구(2026-10-12 출시 점검).
    final gradeOn = pet?.individualGrade.enabled ?? false;
    final items = data.itemConfig;
    final forge = data.forgeConfig;
    final missions = data.missionConfig;
    String pct(double v) => '${(v * 100).round()}%';
    // 확률은 데이터에 소수(0.0033)로 있어 1/303 처럼 보인다 — 100 이상은 10 단위로 읽기 좋게.
    String odds(double p) {
      if (p <= 0) return '-';
      final n = 1 / p;
      return '1/${n >= 100 ? (n / 10).round() * 10 : n.round()}';
    }

    // 희귀도 확률표(일반 → 전설) → "일반 52% · 고급 28% · …"(0 인 칸은 뺀다).
    String rarityOdds(List<double> w) {
      final sum = w.fold<double>(0, (a, b) => a + b);
      if (sum <= 0) return '-';
      return [
        for (var i = 0; i < w.length && i < Grade.values.length; i++)
          if (w[i] > 0) '${gradeLabel(l, Grade.values[i])} ${_pct(w[i] / sum)}',
      ].join(' · ');
    }

    // 칸 상한 보정(v2 — battle.json training.slot*Mods). 옛 v1 보정(temperamentMods 등)은 이전 환산 전용이다.
    String mods(Map<TrainSlot, int>? m) {
      if (m == null || m.isEmpty) return '';
      return [
        for (final s in TrainSlot.values)
          if ((m[s] ?? 0) != 0)
            '${trainSlotLabel(l, s)} ${m[s]! > 0 ? '+' : ''}${m[s]}',
      ].join(' · ');
    }

    // 칸 1점 효과 — 훈련소 화면(`_effectLine`)과 같은 표기.
    String slotEffect(TrainSlot sl) {
      final e = train.slotEffect[sl] ?? 0;
      return switch (sl) {
        TrainSlot.evade || TrainSlot.crit => '${_signed(e)}p',
        TrainSlot.push => l.trainPushPer(_signed(e)),
        TrainSlot.mass => l.trainMassPer(
          _signed(e),
          _signed(-train.massSpeedPenalty),
        ),
        TrainSlot.tech => [
          l.trainTechFlip(
            _signed(train.techBySpecialty[Specialty.strike] ?? 0),
          ),
          l.trainTechBite(_signed(train.techBySpecialty[Specialty.grip] ?? 0)),
          l.trainTechCooldown(
            _signed(-(train.techBySpecialty[Specialty.toss] ?? 0)),
          ),
        ].join(' / '),
        TrainSlot.grit =>
          '${l.guideTrainGritEffect(_num(duel.clutchThresholdPerGrit), _pct(duel.clutchWakeHpPerGrit))}'
              ' · ${l.guideTrainGritPower(_pct(duel.clutchTapPowerPerGrit))}',
        // 지휘(1.0.21 D3) — 1점 효과 + 팀 오라 규칙(역할→능력치 짝 · 상한). 팀 오라 창(battle_screen)과 같은 문구.
        TrainSlot.command =>
          '${_signed(e)} · ${l.duelTeamAuraHelp} '
              '${[
                for (final (r, sl) in const [(DuelRole.attack, TrainSlot.attack), (DuelRole.defense, TrainSlot.defense), (DuelRole.hp, TrainSlot.hp)]) '${duelRoleLabel(l, r)} → ${l.duelTeamAuraHelpRole(trainSlotLabel(l, sl))}',
              ].join(' · ')} · '
              '${l.duelTeamAuraHelpCap(pct(battle.teamAura.capPerStat)).replaceAll('\n', ' · ')}',
        _ => _signed(e),
      };
    }

    final respecMax = train.respecMaxMinutes / 60;

    return [
      _Section(
        icon: Icons.brightness_7_rounded,
        title: l.guideElementTitle,
        initiallyExpanded: true,
        children: [
          _p(l.guideElementBody(duel.restrainMult.toStringAsFixed(1))),
          const SizedBox(height: 10),
          const Center(child: ElementWheel(size: 240)),
          const SizedBox(height: 8),
          for (final e in ElementWheel.cycle)
            _line(
              l.guideElementLine(
                elementLabel(l, e),
                elementLabel(l, _beats(e)),
              ),
            ),
        ],
      ),
      _Section(
        icon: Icons.sports_mma_rounded,
        title: l.guideSpecialtyTitle,
        children: [
          _p(l.guideSpecialtyBody),
          for (final (s, desc) in [
            (Specialty.strike, l.guideSpecialtyStrike),
            (Specialty.grip, l.guideSpecialtyGrip),
            (Specialty.toss, l.guideSpecialtyToss),
          ])
            _item(
              specialtyLabel(l, s),
              desc,
              mods(train.slotSpecialtyMods[s]),
              l,
            ),
        ],
      ),
      _Section(
        icon: Icons.psychology_rounded,
        title: l.guideTemperamentTitle,
        children: [
          _p(l.guideTemperamentBody),
          for (final (t, desc) in [
            (Temperament.aggressive, l.guideTempAggressive),
            (Temperament.cautious, l.guideTempCautious),
            (Temperament.cunning, l.guideTempCunning),
            (Temperament.steadfast, l.guideTempSteadfast),
            (Temperament.fickle, l.guideTempFickle),
          ])
            _item(
              temperamentLabel(l, t),
              desc,
              mods(train.slotTemperamentMods[t]),
              l,
            ),
        ],
      ),
      _Section(
        icon: Icons.straighten_rounded,
        title: l.guideSizeTitle,
        children: [
          _p(
            l.guideSizeBody(
              kStatMultiplierMin.toStringAsFixed(2),
              kStatMultiplierMax.toStringAsFixed(2),
            ),
          ),
        ],
      ),
      _Section(
        icon: Icons.star_rounded,
        title: gradeOn ? l.guidePotentialTitleGrade : l.guidePotentialTitle,
        children: [
          _p(
            gradeOn
                ? l.guidePotentialBodyGrade(train.pointsPerPotential)
                : l.guidePotentialBody(
                    train.pointsPerPotential,
                    pet?.synthFodder ?? 3,
                  ),
          ),
          // 등급 올리기 정수 비용 · 성장물약(2026-10-19 — 공략집에 물약이 없었다). 숫자는 pets.json individualGrade.
          if (gradeOn && pet != null) ...[
            _p(
              (pet.bugRarity.worthOn
                  ? l.guidePotionCostFeed
                  : l.guidePotionCost)(
                [
                  for (var g = 1; g < 5; g++)
                    '${pet.individualGrade.upgradeCost(g)}',
                ].join(' · '),
                '${pet.individualGrade.potionMaxPerUse}',
                '${pet.individualGrade.potionRollBonus}',
              ),
            ),
            _p(
              l.guidePotionGet(
                '${pet.individualGrade.potionJelly}',
                '${pet.individualGrade.potionDailyBuy}',
                _pct(pet.individualGrade.potionEliteChance),
                '${pet.individualGrade.potionBossFirst}',
                _pct(pet.individualGrade.potionBossChance),
                '${data.runConfig?.abyss.milestoneEvery ?? 10}',
                '${pet.individualGrade.potionAbyss10}',
                '${pet.individualGrade.potionDropDaily}',
                _num(data.buffConfig?.spec(BuffKind.gatherer)?.rareDrop ?? 1),
              ),
            ),
          ],
        ],
      ),
      // 곤충 희귀도(1.0.22) — 종이 아니라 곤충마다 · 희귀도 올리기. 숫자는 pets.json bugRarity.
      if (pet != null && pet.bugRarity.enabled)
        _Section(
          icon: Icons.diamond_rounded,
          title: l.guideRarityTitle,
          children: [
            _p(
              l.guideRarityBody(
                rarityOdds(pet.bugRarity.wildWeights),
                rarityOdds(pet.bugRarity.gachaWeights),
              ),
            ),
            if (pet.bugRarity.wildWeightsByTier.isNotEmpty)
              _p(
                l.guideRarityTier(
                  [
                    for (
                      var t = 1;
                      t <= pet.bugRarity.wildWeightsByTier.length;
                      t++
                    )
                      '${tierName(l, t)}: ${rarityOdds(pet.bugRarity.wildWeightsAt(t))}',
                  ].join('\n'),
                ),
              ),
            _p(
              l.guideRarityEffect(
                _rangePct(pet.bugRarity.huntMult),
                _signed(pet.bugRarity.duelMult.last - 1),
              ),
            ),
            // 양분 게이지(2026-11-09)면 새 설명 — 숫자는 pets.json `worth` 그대로.
            if (pet.bugRarity.worthOn)
              _p(
                l.guideRarityFeed(
                  '${pet.bugRarity.feedOfRarity(Grade.common)}',
                  '${pet.bugRarity.feedOfRarity(Grade.epic)}',
                  '${pet.bugRarity.worthOfRarity(Grade.legendary)}',
                ),
              )
            else if (pet.bugRarity.upFodder > 0)
              _p(l.guideRarityUp('${pet.bugRarity.upFodder}')),
          ],
        ),
      // 펫 패시브 v2(1.0.21) — 종류는 곤충마다 · 크기 = 개체 등급 × 종 희귀도 × 타고난 세기. 숫자는 pets.json passiveV2.
      if (pet != null && pet.passiveV2.enabled)
        _Section(
          icon: Icons.pets_rounded,
          title: l.guidePassiveTitle,
          children: [
            _p(
              l.guidePassiveBody(
                _rangePct(pet.passiveV2.gradeFactor),
                _rangePct(pet.passiveV2.rarityFactor.values),
                _pct(pet.passiveV2.rollMin),
              ),
            ),
            _p(
              // 정수 흡수(2026-11-09) 뒤엔 등급 양분으로 낸다(옛 정수 먼저).
              pet.individualGrade.enabled && pet.bugRarity.worthOn
                  ? l.guidePassiveRerollFeed(
                      '${pet.passiveV2.rerollEssence}',
                      '${pet.passiveV2.rerollJelly}',
                    )
                  : l.guidePassiveReroll(
                      '${pet.passiveV2.rerollEssence}',
                      '${pet.passiveV2.rerollJelly}',
                    ),
            ),
            if (pet.passiveV2.legacyFreeRerolls > 0)
              _p(l.passiveRerollFreeHint('${pet.passiveV2.legacyFreeRerolls}')),
          ],
        ),
      _Section(
        icon: Icons.auto_awesome_rounded,
        title: l.guideTraitTitle,
        children: [
          _p(l.guideTraitBody),
          for (final t in const [
            BugTrait.fierce,
            BugTrait.sturdy,
            BugTrait.vital,
            BugTrait.noble,
          ])
            _item(
              traitLabel(l, t),
              l.guideTraitEffect(
                pct(pet?.traitAttackBonus[t] ?? 0),
                pct(pet?.traitHpBonus[t] ?? 0),
              ),
              mods(train.slotTraitMods[t]),
              l,
              color: traitColor(t),
            ),
        ],
      ),
      _Section(
        icon: Icons.favorite_rounded,
        title: l.guideBreedTitle,
        children: [
          _p(
            l.guideBreedBody(
              pct(pet?.breedingElementInherit ?? 0),
              pct(pet?.breedingTemperamentInherit ?? 0),
              pct(pet?.breedingTraitInherit ?? 0),
            ),
          ),
        ],
      ),
      _Section(
        icon: Icons.palette_rounded,
        title: l.guideVariantTitle,
        children: [
          _p(
            l.guideVariantBody(
              odds(pet?.variantWildChance ?? 0),
              odds(pet?.variantBreedChance ?? 0),
              odds(pet?.variantBreedParentChance ?? 0),
              odds(pet?.gachaVariantChance ?? 0),
              pct(pet?.variantAttackBonus ?? 0),
              pct(
                (pet?.variantAttackBonus ?? 0) * (pet?.variantBattleScale ?? 0),
              ),
            ),
          ),
        ],
      ),
      _Section(
        icon: Icons.egg_rounded,
        title: l.guideLifeTitle,
        children: [_p(l.guideLifeBody)],
      ),
      _Section(
        icon: Icons.stadium_rounded,
        title: l.guideDuelTitle,
        children: [
          _p(
            l.guideDuelBody(
              duel.roundSeconds.round(),
              duel.weakMult.toStringAsFixed(1),
            ),
          ),
          // 실전 전투력(2026-10-10) — 전투력 비 = 이길 확률 비.
          _p(l.guideDuelPower),
          // 리그 승강·순위 보상(2026-10-11 경쟁 인원 보정 · 승급 문턱 · 소수 리그 합류).
          _p(
            l.guideDuelLeague(
              battle.leaguePromoteMinPeople,
              (battle.leaguePromotePct * 100).round(),
              (battle.leagueDemotePct * 100).round(),
              battle.rankRewardMinPeople,
              battle.rankRewardFullPeople,
            ),
          ),
        ],
      ),
      // 팀 역할 오라 · 지휘(1.0.21) — 숫자는 battle.json duel.teamAura · training.slots.command.
      if (battle.teamAura.enabled)
        _Section(
          icon: Icons.campaign_rounded,
          title: l.guideAuraTitle,
          children: [
            _p(l.guideAuraBody),
            for (final (r, sl) in const [
              (DuelRole.attack, TrainSlot.attack),
              (DuelRole.defense, TrainSlot.defense),
              (DuelRole.hp, TrainSlot.hp),
            ])
              _line(
                '${duelRoleLabel(l, r)} → '
                '${l.duelTeamAuraHelpRole(trainSlotLabel(l, sl))}',
              ),
            const SizedBox(height: 6),
            _p(
              l.guideAuraSize(
                _rangePct(battle.teamAura.baseByGrade),
                '${_pct(train.slotEffect[TrainSlot.command] ?? 0)}p',
                _pct(battle.teamAura.capPerStat),
              ),
            ),
          ],
        ),
      _Section(
        icon: Icons.fitness_center_rounded,
        title: l.guideTrainTitle,
        children: [
          _p(
            gradeOn
                ? l.guideTrainBodyGrade(
                    '${train.pointsPerPotential}',
                    '${train.levelsPerPoint}',
                    train.breakthroughPoints.join('/'),
                  )
                : l.guideTrainBody(
                    '${train.pointsPerPotential}',
                    '${train.levelsPerPoint}',
                    train.breakthroughPoints.join('/'),
                  ),
          ),
          _sub(l.guideTrainSlotsTitle),
          for (final sl in TrainSlot.values)
            _line(
              l.guideTrainSlotLine(
                trainSlotLabel(l, sl),
                slotEffect(sl),
                '${train.slotBaseCap[sl] ?? 0}',
              ),
            ),
          const SizedBox(height: 8),
          _p(l.guideTrainPushNote),
          _p(l.guideTrainCostBody),
          _p(
            l.guideTrainRespecBody(
              '${train.respecBaseMinutes}',
              '${train.respecPerPointMinutes}',
              _num(respecMax),
            ),
          ),
          _p(l.guideTrainPresetBody),
          _p(
            l.guideTrainStoneBody(
              '${train.stones.jelly[DuelStone.element] ?? 0}',
              '${train.stones.jelly[DuelStone.temperament] ?? 0}',
            ),
          ),
          _p(
            l.duelStoneWhere(
              _num((train.stones.eliteChance[DuelStone.element] ?? 0) * 100),
              _num(
                (train.stones.bossRepeatChance[DuelStone.element] ?? 0) * 100,
              ),
              _num(
                (train.stones.bossRepeatChance[DuelStone.temperament] ?? 0) *
                    100,
              ),
              '${train.stones.abyssEvery}',
              '${train.stones.abyssCount[DuelStone.element] ?? 0}',
              '${train.stones.abyssCount[DuelStone.temperament] ?? 0}',
              '${train.stones.jelly[DuelStone.element] ?? 0}',
              '${train.stones.jelly[DuelStone.temperament] ?? 0}',
            ),
          ),
          _p(gradeOn ? l.guideTrainLegacyNoteGrade : l.guideTrainLegacyNote),
        ],
      ),
      _Section(
        icon: Icons.touch_app_rounded,
        title: l.guideClutchTitle,
        children: [
          _p(
            l.guideClutchBody(
              _num(duel.clutchTapSeconds),
              _num(duel.clutchThreshold),
              _pct(duel.clutchHoldHpCost),
              _pct(duel.clutchWakeHp),
              '${duel.clutchUses}',
              '${duel.clutchBonusUseGrit}',
            ),
          ),
        ],
      ),
      // 장비 v2(2026-10-10) — 다듬기 · 별 강화.
      if (items != null && forge != null)
        _Section(
          icon: Icons.construction_rounded,
          title: l.guideGearTitle,
          children: [
            _p(
              l.guideGearPolishBody(
                '${forge.polishFossilPerTier}',
                '${forge.rerollJelly}',
                '${forge.polishKindMult}',
                // 다듬기 v3(2026-10-16) — 같은 줄을 다듬을 때마다 비용 배율 · 몇 번째부터 그대로인지.
                '${forge.polishCostGrowth}',
                // 횟수 n 번을 다듬은 뒤의 n+1 번째부터 그대로(비용 = 성장^min(다듬은 횟수, 상한)).
                '${items.polishMaxStacks + 1}',
              ),
            ),
            _p(
              l.guideGearStarBody(
                items.starNeed.join('/'),
                items.starUpMinutes.map((m) => _num(m / 60)).join('/'),
                _pct(items.starEffectPerStar),
                '${items.starMax}',
              ),
            ),
            if (data.runConfig case final run?)
              _p(
                l.guideGearTranscendBody(
                  '${forge.maxLevel + 1}',
                  _pct(forge.transcendStep),
                  '${forge.transcendMax}',
                  // 합계 상한은 초월해도 그대로다(한 줄 최대치만 오른다).
                  _pct(run.critBudgetGear),
                  _pct(run.evadeBudgetGear),
                  _pct(run.skillCooldownBudgetGear),
                ),
              ),
          ],
        ),
      // 사냥(2026-10-10 적응형 위협 제거) · 미션 교체.
      _Section(
        icon: Icons.landscape_rounded,
        title: l.guideHuntTitle,
        children: [
          _p(l.guideHuntDefenseBody),
          // 미션 보상(2026-10-10): 사냥 N분치 · 젤리 미션은 하루 N번까지.
          if (missions != null && _missionMinutes(missions) > 0)
            _p(
              l.guideMissionRewardBody(
                '${_missionMinutes(missions)}',
                '${_missionJellyPerDay(missions)}',
              ),
            ),
          if (missions != null && missions.swapJelly > 0)
            _p(l.guideMissionSwapBody('${missions.swapJelly}')),
        ],
      ),
      ..._huntSections(l, data),
    ];
  }

  /// 사냥(방치) 쪽 항목 — 사냥터·심연 · 버프 · 스킬 · 도감 · 채집함 · 요정(2026-10-19 사장님 — 공략집에 결투 쪽만 있었다).
  /// 숫자는 전부 JSON 에서 읽는다(§6). 설정이 없으면 그 항목을 뺀다.
  List<Widget> _huntSections(AppLocalizations l, GameData data) {
    final run = data.runConfig;
    final buffs = data.buffConfig;
    final skill = data.skillConfig;
    final dex = data.dexConfig;
    final pet = data.petConfig;
    final fairy = data.fairyConfig;
    final research = data.researchConfig;
    String hours(int sec) => _num(sec / 3600);
    // "30m ~ 16h" — 시간이 딱 떨어지면 h, 아니면 m.
    String dur(Duration d) => l.localeName == 'ko'
        ? formatShortDuration(d, 'ko')
        : d.inMinutes % 60 == 0 && d.inHours > 0
        ? '${d.inHours}h'
        : '${d.inMinutes}m';
    return [
      if (run != null && run.zoneMode)
        _Section(
          icon: Icons.terrain_rounded,
          title: l.guideZoneTitle,
          children: [
            _p(
              l.guideZoneBody(
                '${run.zonesPerTier - 1}',
                '${run.bossUnlockKills}',
                _num(run.chapterClearHours * 60),
              ),
            ),
            _p(l.guideZoneFall),
            _p(
              l.guideZoneTier(
                '${kMaxOfflineAccrual.inHours}',
                _pct(run.onlineGoldBonus),
              ),
            ),
            _p(
              l.guideAbyssBody(
                '${run.abyss.milestoneEvery}',
                '${run.abyss.milestoneFossil}',
                '${run.abyss.rankJelly(1)}',
              ),
            ),
          ],
        ),
      if (buffs != null)
        _Section(
          icon: Icons.bolt_rounded,
          title: l.guideBuffTitle,
          children: [
            for (final k in BuffKind.values)
              _line('${buffLabel(l, k)} — ${buffDesc(l, k)}'),
            const SizedBox(height: 4),
            _p(
              l.guideBuffBody(
                _num(buffs.durationSeconds / 60),
                hours(buffs.maxSeconds),
              ),
            ),
            _p(
              l.guideBuffFree(
                '${buffs.freeWaitSeconds}',
                hours(buffs.freeCooldownSeconds),
                '${buffs.freeDaily}',
                '${buffs.jellyActivate}',
              ),
            ),
          ],
        ),
      if (skill != null)
        _Section(
          icon: Icons.auto_awesome_rounded,
          title: l.guideSkillTitle,
          children: [
            _p(
              l.guideSkillBody(
                '${skill.skills.length}',
                '${skill.slotsByTier.isEmpty ? 0 : skill.slotsByTier.first}',
                '${skill.maxSlots}',
              ),
            ),
            _p(
              l.guideSkillGrow(
                [
                  for (final g in kSkillGrades)
                    '${gradeLabel(l, g)} ${skill.unlockShardsFor(g)}',
                ].join(' · '),
                '${skill.gradeUpRatio}',
              ),
            ),
            _p(
              l.guideSkillGet(
                '${skill.bossFirstKillShards}',
                _pct(skill.bossRepeatChance),
                _pct(skill.eliteShardChance),
                '${skill.gachaFreePerDay}',
                '${skill.gachaJellyCost}',
                '${skill.gachaShards}',
                '${skill.gachaPity}',
                '${skill.sweepFreePerDay}',
              ),
            ),
            _p(l.guideSkillGoal),
            _p(l.guideSkillFork(_num(skill.forkRepickHours))),
            _p(l.guideSkillChain('${skill.chains.length}')),
            _p(l.guideSkillTiming),
          ],
        ),
      if (dex != null)
        _Section(
          icon: Icons.menu_book_rounded,
          title: l.guideDexTitle,
          children: [
            _p(l.guideDexBody('${dex.conquerLevel}')),
            _p(
              l.guideDexReward(
                _pct(dex.attackPerConquer),
                _pct(dex.hpPerConquer),
                _pct(dex.rewardPerDiscover),
                '${run == null ? 0 : run.zonesPerTier * run.zoneTiers.length}',
              ),
            ),
          ],
        ),
      if (pet != null)
        _Section(
          icon: Icons.inventory_2_rounded,
          title: l.guideStorageTitle,
          children: [
            _p(
              l.guideStorageBody(
                '$kDefaultStorageCapacity',
                '${pet.storageExpandAmount}',
                '${pet.storageSlotsMax}',
              ),
            ),
            _p(
              pet.individualGrade.enabled && pet.bugRarity.worthOn
                  ? l.guideStorageFeed
                  : l.guideStorageEssence,
            ),
          ],
        ),
      if (research != null)
        _Section(
          icon: Icons.science_rounded,
          title: l.guideResearchTitle,
          children: [
            _p(l.guideResearchBody),
            _p(l.guideResearchSamples),
            if (research.modes.isNotEmpty)
              _p(
                l.guideResearchModes(
                  '×${fairyNum(research.modeMult(ResearchMode.rush).time)}',
                  '×${fairyNum(research.modeMult(ResearchMode.rush).samples)}',
                  '×${fairyNum(research.modeMult(ResearchMode.careful).time)}',
                  '×${fairyNum(research.modeMult(ResearchMode.careful).samples)}',
                ),
              ),
            if (research.branchBonusLevels.isNotEmpty)
              _p(
                l.guideResearchBonus(
                  _pct(research.themeCut),
                  research.branchBonusLevels.join('·'),
                ),
              ),
            if (research.doctrines.isNotEmpty)
              _p(
                l.guideResearchDoctrine(
                  '${research.doctrines.map((p) => p.requires.level).reduce(math.min)}',
                  fairyNum(research.doctrineRespecSeconds / 3600),
                ),
              ),
            if (research.keystoneLevel > 0)
              _p(
                l.guideResearchKeystone(
                  '${research.resonanceLevel}',
                  '${research.keystoneLevel}',
                ),
              ),
          ],
        ),
      if (fairy != null)
        _Section(
          icon: Icons.flutter_dash_rounded,
          title: l.guideFairyTitle,
          children: [
            _p(l.guideFairyBody),
            _p(
              l.guideFairyEgg(
                '${dur(fairy.hatchDuration(FairyGrade.common))} ~ '
                    '${dur(fairy.hatchDuration(FairyGrade.legendary))}',
                _pct(fairy.drops.eliteEggChance),
                '${fairy.gachaJelly}',
                '${fairy.gachaPity}',
              ),
            ),
            _p(
              l.guideFairyStone(
                _pct(fairy.stoneChance),
                '${fairy.rerollJelly}',
                '${fairy.rerollDailyCap}',
              ),
            ),
            _p(
              // 먹이기(2026-11-09)가 켜졌으면 새 설명 — 숫자는 fairies.json `feed`·`gaugeAt`.
              fairy.gaugeOn
                  ? l.guideFairyFeed(
                      '${fairy.feedOf(FairyGrade.common)}',
                      '${fairy.feedOf(FairyGrade.epic)}',
                      '${fairy.gaugeAtOf(FairyGrade.mythic)}',
                      _pct(fairy.levelStatPerLevel),
                      [
                        for (final g in FairyGrade.values)
                          '${fairy.maxLevelOf(g)}',
                      ].join('/'),
                    )
                  : l.guideFairyMerge(
                      '${fairy.mergeCount}',
                      '${fairy.mergeCountOf(FairyGrade.epic)}',
                      _pct(fairy.levelStatPerLevel),
                      [
                        for (final g in FairyGrade.values)
                          '${fairy.maxLevelOf(g)}',
                      ].join('/'),
                      _pct(fairy.mergeDustRefund),
                    ),
            ),
            _p(
              l.guideFairyFun(
                fairyNum(fairy.tapMult),
                '${fairy.errandTeam}',
                tierName(l, fairy.helperFromTier),
                '${(fairy.helperSkillMult * 100).round()}',
                '${(fairy.wishChance * 100).round()}',
              ),
            ),
            _p(
              l.guideFairyBox(
                '${fairy.boxCap}',
                '${fairy.boxExpandAmount}',
                '${fairy.boxMax}',
                '${fairy.dexMilestones.isEmpty ? 0 : fairy.dexMilestones.last.count}',
              ),
            ),
          ],
        ),
    ];
  }

  /// 0.015 → "1.5%"(소수 첫째 자리까지, 0 은 지운다).
  static String _pct(double v) {
    final p = (v * 1000).round() / 10;
    return p == p.roundToDouble()
        ? '${p.round()}%'
        : '${p.toStringAsFixed(1)}%';
  }

  /// 값 목록의 최소~최대("30~100%") — 하나뿐이면 그 값.
  static String _rangePct(Iterable<double> vs) {
    if (vs.isEmpty) return '-';
    var lo = vs.first, hi = vs.first;
    for (final v in vs) {
      if (v < lo) lo = v;
      if (v > hi) hi = v;
    }
    if (lo == hi) return _pct(lo);
    final a = _pct(lo);
    return '${a.substring(0, a.length - 1)}~${_pct(hi)}';
  }

  static String _signed(double v) => v < 0 ? '−${_pct(-v)}' : '+${_pct(v)}';

  /// 1.2 → "1.2", 8.0 → "8", 0.55 → "0.55"(소수 셋째 자리까지, 끝의 0 은 지운다).
  static String _num(double v) {
    var t = v.toStringAsFixed(3);
    if (t.contains('.')) {
      t = t.replaceFirst(RegExp(r'0+$'), '');
      if (t.endsWith('.')) t = t.substring(0, t.length - 1);
    }
    return t;
  }

  /// 항목 안의 작은 제목.
  static Widget _sub(String t) => Padding(
    padding: const EdgeInsets.only(top: 4, bottom: 4),
    child: Text(
      t,
      style: const TextStyle(
        color: _honey,
        fontSize: 12.5,
        fontWeight: FontWeight.w900,
      ),
    ),
  );

  /// [e] 가 이기는(상극) 오행.
  static cm.Element _beats(cm.Element e) {
    for (final o in cm.Element.values) {
      if (e.restrains(o)) return o;
    }
    return e;
  }

  static Widget _p(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      t,
      style: const TextStyle(
        color: Color(0xE6FFFFFF),
        fontSize: 13,
        height: 1.45,
      ),
    ),
  );

  static Widget _line(String t) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 3),
    child: Text(
      '· $t',
      style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 12.5),
    ),
  );

  static Widget _item(
    String name,
    String desc,
    String trainMods,
    AppLocalizations l, {
    Color color = _honey,
  }) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(top: 6),
    padding: const EdgeInsets.fromLTRB(10, 7, 10, 8),
    decoration: BoxDecoration(
      color: const Color(0x22000000),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: TextStyle(
            color: color,
            fontSize: 13.5,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          desc,
          style: const TextStyle(
            color: Color(0xE6FFFFFF),
            fontSize: 12.5,
            height: 1.35,
          ),
        ),
        if (trainMods.isNotEmpty) ...[
          const SizedBox(height: 3),
          Text(
            l.guideTrainCapMods(trainMods),
            style: const TextStyle(
              color: Color(0x99FFFFFF),
              fontSize: 11.5,
              height: 1.3,
            ),
          ),
        ],
      ],
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.children,
    this.initiallyExpanded = false,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Material(
      color: const Color(0x22000000),
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        // 펼침 타일의 위아래 구분선을 없앤다(카드 안이라 이중선이 된다).
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          leading: Icon(icon, color: _honey, size: 22),
          title: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 14.5,
            ),
          ),
          iconColor: _honey,
          collapsedIconColor: const Color(0x99FFFFFF),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    ),
  );
}

/// 미션 보상의 사냥 분치(가장 큰 값, 분 — 반올림).
int _missionMinutes(MissionConfig m) {
  var best = 0.0;
  for (final d in m.missions) {
    if (d.huntMinutes > best) best = d.huntMinutes;
  }
  return best.round();
}

/// 젤리 미션의 하루 한도(없으면 0).
int _missionJellyPerDay(MissionConfig m) {
  for (final d in m.missions) {
    if (d.reward == 'jelly') return d.jellyPerDay;
  }
  return 0;
}
