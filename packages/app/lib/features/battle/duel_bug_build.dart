import 'package:core_battle/core_battle.dart';
import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/game_data.dart';
import '../../domain/providers.dart';
import '../../domain/save_controller.dart';

/// 훈련 v2 보너스(배분을 예산·칸 상한으로 자름 · 수련 레벨 보너스 포함). 서버 `validateTeam` 과 같은 계산.
({
  double atkMult,
  double defMult,
  double hpMult,
  double spdMult,
  double evade,
  double crit,
  double recovery,
  double massMult,
  double pushMult,
  double tech,
  int grit,
  double aura,
})
_trainOf(IndividualBug bug, GameData data, SaveGame save) => trainingBonusOf(
  save,
  bug,
  data.species(bug.speciesId),
  (data.battleConfig ?? const BattleConfig()).training,
  levelCap: data.petConfig?.levelCap(bug.breakthroughTier),
  enhance: data.enhanceConfig,
);

/// 개체 → 전투 유닛(훈련 v2 배분·혈통 특성·이색). 서버 `GameActions.validateTeam` 과 **같은 값**이어야
/// 승패가 안 갈린다. 부위 강화는 훈련 포인트로 이전돼 더 이상 따로 붙지 않는다.
BattleBug battleBugFor(
  IndividualBug bug,
  GameData data,
  SaveGame save,
  String locale,
) {
  final pet = data.petConfig;
  final t = _trainOf(bug, data, save);
  return buildBattleBug(
    bug: bug,
    species: data.species(bug.speciesId),
    locale: locale,
    trainAtkMult: t.atkMult,
    trainDefMult: t.defMult,
    trainHpMult: t.hpMult,
    trainSpdMult: t.spdMult,
    // 혈통 특성(§2.5)은 전투에도 실린다. 배율은 `traitBattleScale` —
    // 서버(`GameActions.validateTeam`)와 **같은 값**이어야 승패가 안 갈린다.
    traitAtkBonus: pet?.traitBattleAtk(bug.trait) ?? 0,
    variantAtkBonus: pet?.variantBattleAtk(bug.variant) ?? 0,
    variantHpBonus: pet?.variantBattleHp(bug.variant) ?? 0,
    traitHpBonus: pet?.traitBattleHp(bug.trait) ?? 0,
  );
}

/// 결투 수치(`battle.json → duel`) — 재생·실전 전투력이 같은 값을 본다. 설정 객체가 같으면 다시 만들지 않는다.
DuelParams duelParamsOf(GameData? data) {
  final cfg = data?.battleConfig;
  if (cfg == null) return const DuelParams();
  if (!identical(cfg, _paramsCfg) || _params == null) {
    _paramsCfg = cfg;
    _params = DuelParams.fromJson(cfg.duelJson);
  }
  return _params!;
}

BattleConfig? _paramsCfg;
DuelParams? _params;

/// 곤충 한 마리 **실전 전투력**(서버 `_duelPower` 와 같은 [DuelBug.powerIn], 2026-10-10).
double duelPowerOf(DuelBug d, GameData? data) => d.powerIn(duelParamsOf(data));

/// 개체 → 결투 유닛(결투·왕충 선발대회 공용). 서버 `validateDuelTeam` 과 **같은 계산**이다 —
/// 결투 곤충의 화면 크기(mm) — `DuelBug.sizeMm` 은 수컷 환산이라 암컷은 암컷 범위로 되돌려 보인다(2026-10-24 §12 암수).
double duelDisplayMm(DuelBug d, Species sp) =>
    d.sex == Sex.female ? sp.remapFromMale(d.sizeMm, Sex.female) : d.sizeMm;

/// 훈련 v2 배분(예산·칸 상한으로 자름)·수련 레벨·체급·밀어내기 힘·주특기 기술·근성까지.
DuelBug duelBugFor(
  IndividualBug bug,
  GameData data,
  SaveGame save,
  String locale,
) {
  final sp = data.species(bug.speciesId);
  final t = _trainOf(bug, data, save);
  // 연구소 결투 분야(설계 §9) — 서버 `_buildDuelTeam` 과 같은 자리(등급 보정 뒤 · 오라 앞)에서 곱한다.
  // 끝났지만 아직 안 받은 연구도 센다(2026-11-12 점검) — 서버 `duelResearchLevels` 가 그렇게 판정해서, 받기 전엔
  // 화면 전투력·후보 색이 실제 판보다 약하게 보였다.
  final rc = data.researchConfig;
  final fx = data.researchFx(
    rc == null
        ? save.researchLevels
        : claimResearch(save, rc, DateTime.now().toUtc()).researchLevels,
    save.researchDoctrines,
  );
  return DuelBug.fromBattleBug(
        battleBugFor(bug, data, save, locale),
        speciesId: bug.speciesId,
        // 무게는 수컷 환산 크기(2026-10-24 §12 암수) — 서버 `validateDuelTeam` 과 같은 값.
        sizeMm: sp.maleEquivalentMm(bug),
        sex: bug.sex,
        specialty: sp.specialty,
        // 크기는 결투에서 무게로만(2026-10-08 사장님 확정) — 엔진이 스탯에 구워진 사이즈 배율을 덜어낸다.
        // 서버 `validateDuelTeam` 과 같은 값이어야 재생·체험이 서버 판과 같다.
        sizeStatMult: bug.statMultiplier(sp),
        // 개체 등급 — 화면 표시 전용(상대 곤충 창, 2026-10-15). 판정에는 안 쓴다.
        potential: bug.potential,
        // 곤충 희귀도 — 화면 표시 전용(1.0.22). 서버 `validateDuelTeam` 과 같은 값.
        rarity: data.petConfig?.rarityOf(bug, sp),
      )
      .withTraining(
        evade: t.evade,
        crit: t.crit,
        recovery: t.recovery,
        massMult: t.massMult,
        pushMult: t.pushMult,
        tech: t.tech,
        grit: t.grit,
      )
      .withGradeMods(data.petConfig, bug, sp)
      .withTraining(
        atkMult: 1 + fx.of(ResearchEffect.duelAtk),
        defMult: 1 + fx.of(ResearchEffect.duelDef),
        hpMult: 1 + fx.of(ResearchEffect.duelHp),
        // 급소 공략(치명 %p, 엔진 critMax 그대로) · 근성 단련(탭 반격 문턱 낮춤).
        // 피의 일격 공명(2026-11-16) — 혈통 특성이 있는 곤충만 치명 더(서버 `_buildDuelTeam` 과 같다).
        crit:
            fx.of(ResearchEffect.duelCrit) +
            (bug.trait != BugTrait.none &&
                    (data.petConfig?.traitBattleScale ?? 0) > 0
                ? fx.of(ResearchEffect.traitDuelCrit)
                : 0),
        clutchEase: fx.of(ResearchEffect.duelGrit),
      )
      .withAuraOf(bug, sp, data, save);
}

/// 출전 팀 → 결투 유닛 + **팀 역할 오라**(1.0.21 D3). 서버 `validateDuelTeam`(3마리 경로)과 같은
/// [applyTeamAura] — 재생 체력 막대·팀 전투력이 서버 판과 같다. 왕충 선발대회(1마리)는 [duelBugFor] 를 그대로 쓴다.
List<DuelBug> duelTeamFor(
  Iterable<IndividualBug> bugs,
  GameData data,
  SaveGame save,
  String locale,
) {
  var team = [for (final b in bugs) duelBugFor(b, data, save, locale)];
  // 선봉(첫 곤충 공격)·후위(마지막 곤충 체력) 교리(2026-11-16) — 서버 `_buildDuelTeam` 3마리 경로와 같은 자리(오라 앞).
  if (team.length > 1) {
    final fx = data.researchFxOf(save);
    final lead = fx.of(ResearchEffect.duelLeadAtk);
    final anchor = fx.of(ResearchEffect.duelAnchorHp);
    team = [
      for (var i = 0; i < team.length; i++)
        team[i].withTraining(
          atkMult: i == 0 ? 1 + lead : 1,
          hpMult: i == team.length - 1 ? 1 + anchor : 1,
        ),
    ];
  }
  final aura = (data.battleConfig ?? const BattleConfig()).teamAura;
  if (!aura.enabled) return team;
  return applyTeamAura(team, capPerStat: aura.capPerStat);
}

/// 이 곤충의 팀 오라(역할·크기) — 서버 `validateDuelTeam` 과 같은 [duelAuraOf].
({DuelRole? role, double value}) duelAuraFor(
  IndividualBug bug,
  GameData data,
  SaveGame save,
) {
  final cfg = data.battleConfig ?? const BattleConfig();
  return duelAuraOf(
    save,
    bug,
    data.species(bug.speciesId),
    cfg.training,
    cfg.teamAura,
    levelCap: data.petConfig?.levelCap(bug.breakthroughTier),
    enhance: data.enhanceConfig,
  );
}

/// 개체 등급 보정(2026-10-11) — 서버 `validateDuelTeam` 과 같은 [IndividualGradeConfig.battleMods].
extension on DuelBug {
  DuelBug withAuraOf(
    IndividualBug bug,
    Species sp,
    GameData data,
    SaveGame save,
  ) {
    final a = duelAuraFor(bug, data, save);
    return withAura(a.role, a.value);
  }

  DuelBug withGradeMods(PetConfig? cfg, IndividualBug bug, Species sp) {
    if (cfg == null) return this;
    // 곤충 희귀도 결투 배율(1.0.22) — 서버 `validateDuelTeam` 과 같은 몫.
    final m = cfg.individualGrade.battleMods(
      bug,
      sp,
      rarityMult: cfg.duelRarityMultOf(bug, sp),
    );
    return withTraining(
      hpMult: m.hp,
      atkMult: m.atk,
      defMult: m.def,
      spdMult: m.spd,
      crit: m.crit,
      evade: m.evade,
      recovery: m.recovery,
      pushMult: m.push,
    );
  }
}

/// 곤충별 **결투 전투력**(id → [duelPowerOf]) — 채집함 그리드·상세가 쓴다(2026-10-12 사장님 요청).
/// 결투 탭·순위표와 같은 값이다(새 공식 아님). 단계와 무관하게 다 계산해 두고, 성충만 보여 주는 건 화면 몫이다.
///
/// 그리드가 50~100마리라 같은 입력이면 다시 계산하지 않는다 — 전투력이 보는 세이브 칸(곤충 목록·훈련 포인트·
/// 옛 훈련 단계·연구 레벨)과 게임 데이터가 **같은 객체**면 지난 결과를 그대로 돌려준다(세이브는 불변이라 바뀌면 새 객체다).
Map<String, double> duelPowersOf(SaveGame save, GameData data) {
  final c = _powerCache;
  if (c != null &&
      identical(c.bugs, save.bugs) &&
      identical(c.trainPoints, save.trainPoints) &&
      identical(c.duelTraining, save.duelTraining) &&
      identical(c.researchLevels, save.researchLevels) &&
      identical(c.data, data)) {
    return c.result;
  }
  final result = <String, double>{
    for (final b in save.bugs)
      if (data.speciesById.containsKey(b.speciesId))
        b.id: duelPowerOf(duelBugFor(b, data, save, 'ko'), data),
  };
  _powerCache = (
    bugs: save.bugs,
    trainPoints: save.trainPoints,
    duelTraining: save.duelTraining,
    researchLevels: save.researchLevels,
    data: data,
    result: result,
  );
  return result;
}

({
  Object bugs,
  Object trainPoints,
  Object duelTraining,
  Object researchLevels,
  GameData data,
  Map<String, double> result,
})?
_powerCache;

/// [duelPowersOf] 를 세이브가 바뀔 때만 다시 보는 provider. 결과가 같은 객체면 구독 위젯은 다시 그리지 않는다.
final duelPowerByBugProvider = Provider<Map<String, double>>((ref) {
  final save = ref.watch(saveControllerProvider).value;
  final data = ref.watch(gameDataProvider).value;
  if (save == null || data == null) return const {};
  return duelPowersOf(save, data);
});
