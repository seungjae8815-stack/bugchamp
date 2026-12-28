import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';

import '../data/game_data.dart';
import 'guild_service.dart' show GuildBuffCache, kGuildOpen;

/// 업그레이드·레벨·곤충 수만의 순수 능력치(펫·버프·장비 미포함).
CharacterStats baseStatsOf(SaveGame save, RunConfig config) => deriveStats(
  config,
  upgradeLevels: save.upgradeLevels,
  characterLevel: save.level,
  bugsCollected: save.bugBuffCount,
);

/// 장착 곤충(펫) 보너스까지 반영한 **영구** 능력치 — 버프는 뺀다.
///
/// 홈 상단 전투력과 랭킹 전투력이 **이 함수 하나**를 쓴다. 따로 계산하면
/// "내 화면엔 1.2M 인데 랭킹엔 980K"가 된다.
CharacterStats permanentStatsOf(SaveGame save, GameData data, DateTime now) {
  final base = baseStatsOf(save, data.runConfig!);
  final cfg = data.petConfig;
  if (cfg == null || save.equippedBugIds.isEmpty) return base;
  final pets = <PetStat>[];
  for (final id in save.equippedBugIds) {
    IndividualBug? bug;
    for (final b in save.bugs) {
      if (b.id == id) {
        bug = b;
        break;
      }
    }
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
  return CharacterStats(
    attack: base.attack * pb.attackMult,
    attackSpeed: base.attackSpeed,
    rewardMultiplier: base.rewardMultiplier,
    critChance: base.critChance,
    critDamage: base.critDamage,
    bossDamage: base.bossDamage,
    maxHp: base.maxHp * pb.hpMult,
    defense: base.defense,
    hpRegen: base.hpRegen,
    xpMultiplier: base.xpMultiplier,
    bugFind: base.bugFind,
    materialFind: base.materialFind,
    evade: base.evade,
    boostBonus: base.boostBonus,
  );
}

/// 전투력 **표시용** 능력치 — 영구 능력치 + 장비(2026-10-04 사장님 확정).
///
/// 장비를 빼고 보여 주던 시절, 좋은 장비를 껴도 전투력 숫자가 그대로라 "장비가 차이가 없다"로 읽혔다.
/// 장비는 회차가 바뀌어도 남는 영구 축이라 표시에 넣는다(버프는 여전히 뺀다).
/// ⚠️ **적응형 몬스터 기준에 쓰지 않는다** — 기준은 [permanentStatsOf](장비 밖)다. 여기를 기준에
/// 넣으면 장비를 낄 때 몬스터도 같이 세진다(§2.7).
CharacterStats displayStatsOf(SaveGame save, GameData data, DateTime now) =>
    applyEquipment(
      permanentStatsOf(save, data, now),
      equipmentBonus(save.equippedItems.values, data.itemConfig),
      critBudget: data.runConfig!.critBudgetGear,
      evadeBudget: data.runConfig!.evadeBudgetGear,
    );

/// 화면에 보이는 전투력(홈 상단) — 랭킹 진행도의 동률을 가르는 값이기도 하다.
/// 게임 데이터가 아직 없으면 null(모르는 값을 0 으로 올리면 서버를 덮어쓴다).
double? displayCombatPower(SaveGame save, GameData? data, DateTime now) {
  if (data?.runConfig == null) return null;
  // **사냥 능력치 그대로**(2026-10-14 사장님 확정) — 펫 패시브·스킬 패시브·동행 요정·길드·도감까지. 예전엔 장비(+펫
  // 패시브)만 넣어 스킬·요정·도감을 키워도 숫자가 그대로였다. 버프·지속형 액티브는 뺀다(켜 둘 때만이라).
  return combatPower(
    huntStatsUncapped(
      save,
      data!,
      now,
      guildBonus: kGuildOpen ? GuildBuffCache.bonus : const {},
    ),
  );
}

/// 지금 켜져 있는 스킬 보정 — 갈림길 + (심연 안이면) 이번 주 스킬. 사냥·설명 문구가 모두 이 값을 쓴다.
SkillTuning skillTuneOf(SaveGame save, GameData data, DateTime now) =>
    save.skillExtras.tuning(
      now,
      weekly: save.inAbyss ? abyssWeeklySkillsNow(data, now) : const {},
    );

/// 이번 주 심연에서 강해지는 스킬.
Set<String> abyssWeeklySkillsNow(GameData data, DateTime now) =>
    data.skillConfig?.abyssWeeklySkills(
      abyssWeekId(now.toUtc(), data.battleConfig ?? const BattleConfig()),
    ) ??
    const {};

/// 사냥 능력치 — 플레이 화면의 실제 능력치에서 **버프·지속형 액티브만 뺀** 값(치명 상한 전).
///
/// 펫 → 장비 → 종 패시브 → 스킬 패시브 → 동행 요정 → 길드 → 연구 → 도감 순으로 얹는다. 플레이 화면(`_stats`)이
/// 이 위에 버프·액티브를 얹고 치명 상한을 씌운다 — 층을 두 벌로 들면 교환소가 화면 사냥과 어긋난다.
CharacterStats huntStatsUncapped(
  SaveGame save,
  GameData data,
  DateTime now, {
  required Map<String, double> guildBonus,
}) {
  final config = data.runConfig!;
  var s = displayStatsOf(save, data, now);
  s = applySpeciesPassives(
    s,
    speciesPassivesOf(save, data, now),
    critBudget: config.critBudgetOther,
    evadeBudget: config.evadeBudgetOther,
  );
  final skills = data.skillConfig;
  if (skills != null && save.equippedSkills.isNotEmpty) {
    s = applySkillPassives(
      s,
      skills,
      levels: save.skillLevels,
      equipped: save.equippedSkills,
      tune: skillTuneOf(save, data, now),
      petCount: save.equippedBugIds.length,
      critBudget: config.critBudgetOther,
    );
  }
  final fairy = data.fairyConfig;
  s = applyFairyStats(
    s,
    fairy == null ? const {} : fairyCompanionBonus(save.fairy, fairy),
  );
  s = applyGuildStats(s, guildBonus);
  // 심연 각인(2026-11-10) — 결정으로 산 영구 능력치(극한 뒤에만 생긴다).
  s = applyAbyssImprint(s, config.abyss, save.abyssImprint);
  // 왕중왕전 표본(2026-12-28) — 져서 잃은 곤충이 남기는 작은 영구 보너스.
  s = applySpeciesPassives(
    s,
    (data.battleConfig ?? const BattleConfig()).kotk.specimenBonusOf(
      save.retiredBugs.length,
    ),
  );
  // 연구소 사냥 분야(공격·체력방어·찾기·골드·보스·치명 피해·재생·경험치·회피) — 적응형 기준(permanentStatsOf) 밖.
  final research = data.researchConfig;
  if (research != null && save.researchLevels.isNotEmpty) {
    s = applyResearchStats(
      s,
      researchEffects(
        research,
        save.researchLevels,
        doctrines: save.researchDoctrines,
      ),
      evadeBudget: config.evadeBudgetResearch,
    );
  }
  final dex = data.dexConfig;
  if (dex != null) {
    s = dex.apply(
      s,
      save.dexDiscovered,
      save.dexConqueredWith(dex.conquerLevel),
    );
    if (dex.sets.isNotEmpty) {
      s = applySpeciesPassives(s, dex.setBonus(dexSetStages(save, dex)));
    }
  }
  return s;
}

/// [huntStatsUncapped] 에 치명 상한까지 씌운 값 — 교환소가 쓴다.
CharacterStats huntStatsOf(
  SaveGame save,
  GameData data,
  DateTime now, {
  required Map<String, double> guildBonus,
}) => capCritChance(
  huntStatsUncapped(save, data, now, guildBonus: guildBonus),
  data.runConfig!.critChanceMax,
);

/// 장착 펫들의 **종 고유 패시브** 합산(§2.1). 적응형 기준 밖이라 [permanentStatsOf] 에 넣지 않는다.
Map<UpgradeKind, double> speciesPassivesOf(
  SaveGame save,
  GameData data,
  DateTime now,
) {
  final cfg = data.petConfig;
  if (cfg == null || save.equippedBugIds.isEmpty) return const {};
  final pets = <PetStat>[];
  for (final id in save.equippedBugIds) {
    IndividualBug? bug;
    for (final b in save.bugs) {
      if (b.id == id) {
        bug = b;
        break;
      }
    }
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
  return computePetBonus(pets, cfg).passives;
}
