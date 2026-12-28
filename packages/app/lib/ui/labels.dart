import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:flutter/material.dart' hide Element;

import '../l10n/app_localizations.dart';

/// enum → 현지화 라벨 및 표시 스타일. (UI 문자열 하드코딩 금지 규칙 준수)

String gradeLabel(AppLocalizations l, Grade g) => switch (g) {
  Grade.common => l.gradeCommon,
  Grade.uncommon => l.gradeUncommon,
  Grade.rare => l.gradeRare,
  Grade.epic => l.gradeEpic,
  Grade.legendary => l.gradeLegendary,
};

Color gradeColor(Grade g) => switch (g) {
  Grade.common => const Color(0xFF78909C), // blue grey
  Grade.uncommon => const Color(0xFF43A047), // green
  Grade.rare => const Color(0xFF1E88E5), // blue
  Grade.epic => const Color(0xFF8E24AA), // purple
  Grade.legendary => const Color(0xFFF57C00), // orange
};

String specialtyLabel(AppLocalizations l, Specialty s) => switch (s) {
  Specialty.strike => l.specialtyStrike,
  Specialty.grip => l.specialtyGrip,
  Specialty.toss => l.specialtyToss,
};

String elementLabel(AppLocalizations l, Element e) => switch (e) {
  Element.fire => l.elementFire,
  Element.water => l.elementWater,
  Element.wood => l.elementWood,
  Element.metal => l.elementMetal,
  Element.earth => l.elementEarth,
};

String elementGlyph(Element e) => switch (e) {
  Element.fire => '🔥',
  Element.water => '💧',
  Element.wood => '🌿',
  Element.metal => '⚙️',
  Element.earth => '⛰️',
};

/// 오행 아이콘. 애셋(`assets/images/ui/element/<key>.png`)이 있으면 그림을,
/// 없으면 이모지로 폴백한다 — 아트가 늦게 들어와도 화면이 비지 않는다(§6).
///
/// 이모지는 기기 폰트에 따라 모양·색이 제각각이라, 상극처럼 **한눈에 읽혀야
/// 하는 자리**에서는 그림이 필요하다.
Widget elementIcon(Element e, {double size = 16}) => Image.asset(
  'assets/images/ui/element/${e.name}.png',
  width: size,
  height: size,
  filterQuality: FilterQuality.medium,
  errorBuilder: (_, _, _) =>
      Text(elementGlyph(e), style: TextStyle(fontSize: size * 0.85)),
);

/// 기질 아이콘. 애셋이 없으면 **아무것도 안 그린다** — 기질은 지금까지 글자로만
/// 보여줬으므로, 그림이 없다고 이상한 대체 기호가 끼어들면 안 된다.
Widget temperamentIcon(Temperament t, {double size = 14}) => Image.asset(
  'assets/images/ui/temperament/${t.key}.png',
  width: size,
  height: size,
  filterQuality: FilterQuality.medium,
  errorBuilder: (_, _, _) => const SizedBox.shrink(),
);

/// 혈통 특성 그림. 없으면 이모지로 폴백(§6).
///
/// 특성은 **짝짓기 자식만** 가지는 표식이다(§2.5) — 키운 것과 주운 것을 가르는
/// 유일한 표시라, 남의 이모지를 빌려 쓰면 그 무게가 안 산다.
Widget traitIcon(BugTrait t, {double size = 14}) => t.isNone
    ? const SizedBox.shrink()
    : Image.asset(
        'assets/images/ui/trait/${t.name}.png',
        width: size,
        height: size,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, _, _) =>
            Text(traitGlyph(t), style: TextStyle(fontSize: size * 0.85)),
      );

/// 성별 그림. 없으면 머티리얼 아이콘으로 폴백.
Widget sexArt(Sex s, {double size = 14}) => Image.asset(
  'assets/images/ui/sex/${s.name}.png',
  width: size,
  height: size,
  filterQuality: FilterQuality.medium,
  errorBuilder: (_, _, _) =>
      Icon(sexIcon(s), size: size, color: const Color(0xCCFFFFFF)),
);

/// 리그 뱃지. 없으면 메달 이모지로 폴백.
Widget leagueIcon(String id, {double size = 16}) => Image.asset(
  'assets/images/ui/league/$id.png',
  width: size,
  height: size,
  filterQuality: FilterQuality.medium,
  errorBuilder: (_, _, _) => Text(switch (id) {
    'bronze' => '🥉',
    'silver' => '🥈',
    'gold' => '🥇',
    'platinum' => '💠',
    'diamond' => '💎',
    _ => '🏅',
  }, style: TextStyle(fontSize: size * 0.85)),
);

Color elementColor(Element e) => switch (e) {
  Element.fire => const Color(0xFFFF6B4A),
  Element.water => const Color(0xFF4AA8FF),
  Element.wood => const Color(0xFF6FCF6F),
  Element.metal => const Color(0xFFCBD3DA),
  Element.earth => const Color(0xFFD2A56A),
};

// ── 전투 장소(오행 1:1 매핑) ─────────────────────────────
// 木=숲 · 火=용암굴 · 土=황무지 · 金=폐허도시 · 水=심해.
// 그 장소 오행과 같은 곤충은 데미지 강화(장소 상성).
String biomeName(AppLocalizations l, Element e) => switch (e) {
  Element.wood => l.biomeForest,
  Element.fire => l.biomeVolcano,
  Element.earth => l.biomeBadlands,
  Element.metal => l.biomeCity,
  Element.water => l.biomeDeep,
};

String biomeEmoji(Element e) => switch (e) {
  Element.wood => '🌲',
  Element.fire => '🌋',
  Element.earth => '🏜️',
  Element.metal => '🏙️',
  Element.water => '🌊',
};

/// 장소 배경 이미지(`assets/images/biomes/{오행key}.webp`).
/// 파일이 없으면 [fallback] 로 폴백(보통 그라데이션만 보이게 빈 위젯).
Widget biomeBackground(Element e, {required Widget fallback}) => Image.asset(
  'assets/images/biomes/${e.key}.webp',
  fit: BoxFit.cover,
  errorBuilder: (_, _, _) => fallback,
);

/// 장소 배경 그라데이션(상단→하단). 배경 아트가 없을 때의 폴백.
List<Color> biomeColors(Element e) => switch (e) {
  Element.wood => const [Color(0xFF1E3A1E), Color(0xFF0B1A0B)],
  Element.fire => const [Color(0xFF3E1712), Color(0xFF190807)],
  Element.earth => const [Color(0xFF3A2E15), Color(0xFF19140A)],
  Element.metal => const [Color(0xFF262C34), Color(0xFF0E1218)],
  Element.water => const [Color(0xFF102A44), Color(0xFF071522)],
};

String temperamentLabel(AppLocalizations l, Temperament t) => switch (t) {
  Temperament.aggressive => l.temperamentAggressive,
  Temperament.cautious => l.temperamentCautious,
  Temperament.cunning => l.temperamentCunning,
  Temperament.steadfast => l.temperamentSteadfast,
  Temperament.fickle => l.temperamentFickle,
};

/// 결투석(훈련 v2 §3) 이름.
String duelStoneLabel(AppLocalizations l, DuelStone k) => switch (k) {
  DuelStone.element => l.duelStoneElement,
  DuelStone.temperament => l.duelStoneTemperament,
};

/// 혈통 특성(§2.5) 이름. 짝짓기 자식만 가진다.
String traitLabel(AppLocalizations l, BugTrait t) => switch (t) {
  BugTrait.none => '',
  BugTrait.fierce => l.traitFierce,
  BugTrait.sturdy => l.traitSturdy,
  BugTrait.vital => l.traitVital,
  BugTrait.noble => l.traitNoble,
};

/// 이색 종류 이름(무지개·알비노). 없으면 빈 문자열.
String variantLabel(AppLocalizations l, BugVariant v) => switch (v) {
  BugVariant.none => '',
  BugVariant.rainbow => l.variantRainbow,
  BugVariant.albino => l.variantAlbino,
};

/// 특성 색 — 무엇에 특화됐는지 색으로 먼저 읽히게 한다
/// (공격 계열=붉은색, 방어 계열=푸른색, 양쪽=보라).
Color traitColor(BugTrait t) => switch (t) {
  BugTrait.none => const Color(0x66FFFFFF),
  BugTrait.fierce => const Color(0xFFFF7043),
  BugTrait.sturdy => const Color(0xFF42A5F5),
  BugTrait.vital => const Color(0xFF66BB6A),
  BugTrait.noble => const Color(0xFFBA68C8),
};

String traitGlyph(BugTrait t) => switch (t) {
  BugTrait.none => '',
  BugTrait.fierce => '🔥',
  BugTrait.sturdy => '🛡',
  BugTrait.vital => '🌿',
  BugTrait.noble => '👑',
};

String sexLabel(AppLocalizations l, Sex s) =>
    s == Sex.male ? l.sexMale : l.sexFemale;

String missionLabel(AppLocalizations l, MissionType t) => switch (t) {
  MissionType.killMonsters => l.missionKillMonsters,
  MissionType.killBosses => l.missionKillBosses,
  MissionType.buyUpgrades => l.missionBuyUpgrades,
  MissionType.forgeItems => l.missionForgeItems,
  MissionType.reachStage => l.missionReachStage,
};

IconData missionIcon(MissionType t) => switch (t) {
  MissionType.killMonsters => Icons.pest_control,
  MissionType.killBosses => Icons.local_fire_department,
  MissionType.buyUpgrades => Icons.upgrade,
  MissionType.forgeItems => Icons.hardware_rounded,
  MissionType.reachStage => Icons.flag_rounded,
};

String buffLabel(AppLocalizations l, BuffKind k) => switch (k) {
  BuffKind.goldRush => l.buffGoldRush,
  BuffKind.xpBoost => l.buffXpBoost,
  BuffKind.frenzy => l.buffFrenzy,
  BuffKind.gatherer => l.buffGatherer,
  BuffKind.luckyWind => l.buffLuckyWind,
};

String buffDesc(AppLocalizations l, BuffKind k) => switch (k) {
  BuffKind.goldRush => l.buffGoldRushDesc,
  BuffKind.xpBoost => l.buffXpBoostDesc,
  BuffKind.frenzy => l.buffFrenzyDesc,
  BuffKind.gatherer => l.buffGathererDesc,
  BuffKind.luckyWind => l.buffLuckyWindDesc,
};

/// 버프 이모지 글리프(아트 애셋 없을 때 폴백).
String buffGlyph(BuffKind k) => switch (k) {
  BuffKind.goldRush => '💰',
  BuffKind.xpBoost => '📖',
  BuffKind.frenzy => '⚔️',
  BuffKind.gatherer => '🧪',
  BuffKind.luckyWind => '🍀',
};

String partLabel(AppLocalizations l, BugPart p) => switch (p) {
  BugPart.hornJaw => l.partHornJaw,
  BugPart.cuticle => l.partCuticle,
  BugPart.wing => l.partWing,
  BugPart.build => l.partBuild,
};

IconData partIcon(BugPart p) => switch (p) {
  BugPart.hornJaw => Icons.bolt, // ATK
  BugPart.cuticle => Icons.shield, // DEF
  BugPart.wing => Icons.air, // SPD·회피
  BugPart.build => Icons.favorite, // HP
};

Color buffColor(BuffKind k) => switch (k) {
  BuffKind.goldRush => const Color(0xFFE0A32E),
  BuffKind.xpBoost => const Color(0xFF3E7D4F),
  BuffKind.frenzy => const Color(0xFFB5432E),
  BuffKind.gatherer => const Color(0xFF2E6DA4),
  BuffKind.luckyWind => const Color(0xFF7E57C2),
};

IconData sexIcon(Sex s) => s == Sex.male ? Icons.male : Icons.female;

String materialLabel(AppLocalizations l, MaterialKind k) => switch (k) {
  MaterialKind.chitin => l.materialChitin,
  MaterialKind.mineral => l.materialMineral,
  MaterialKind.sap => l.materialSap,
  MaterialKind.jelly => l.materialJelly,
  MaterialKind.fossil => l.materialFossil,
};

/// 생애주기 단계 이름. 불완전변태 종(사마귀·메뚜기류·물장군 — `species.json → metamorphosis`)은
/// 번데기가 없어 **알 → 약충 → 탈피 중 → 성충** 으로 보여 준다(2026-10-12 사장님 확정, 규칙은 같다).
/// [species] 를 모르면(null) 완전변태 이름.
String stageLabel(AppLocalizations l, LifeStage s, Species? species) {
  final incomplete = species?.isIncompleteMetamorphosis ?? false;
  return switch (s) {
    LifeStage.egg => l.stageEgg,
    LifeStage.larva => incomplete ? l.stageNymph : l.stageLarva,
    LifeStage.pupa => incomplete ? l.stageMolting : l.stagePupa,
    LifeStage.adult => l.stageAdult,
  };
}

String materialDesc(AppLocalizations l, MaterialKind k) => switch (k) {
  MaterialKind.chitin => l.materialChitinDesc,
  MaterialKind.mineral => l.materialMineralDesc,
  MaterialKind.sap => l.materialSapDesc,
  MaterialKind.jelly => l.materialJellyDesc,
  MaterialKind.fossil => l.materialFossilDesc,
};

/// 재화 분류 태그(일반 재료 / 프리미엄).
String materialTag(AppLocalizations l, MaterialKind k) =>
    k == MaterialKind.jelly ? l.tagPremium : l.tagCommonMaterial;

IconData materialIcon(MaterialKind k) => switch (k) {
  MaterialKind.chitin => Icons.shield_outlined,
  MaterialKind.mineral => Icons.diamond_outlined,
  MaterialKind.sap => Icons.water_drop_outlined,
  MaterialKind.jelly => Icons.bubble_chart_outlined,
  MaterialKind.fossil => Icons.hardware_outlined,
};

/// 능력치(업그레이드) 이름. 강화 패널·도감의 종 패시브가 **같은 이름**을
/// 써야 "이 패시브가 무슨 능력치를 올리는지"가 바로 연결된다.
String upgradeLabel(AppLocalizations l, UpgradeKind k) => switch (k) {
  UpgradeKind.attack => l.upAttack,
  UpgradeKind.attackSpeed => l.upAttackSpeed,
  UpgradeKind.crit => l.upCrit,
  UpgradeKind.critDamage => l.upCritDamage,
  UpgradeKind.bossDamage => l.upBossDamage,
  UpgradeKind.maxHp => l.upMaxHp,
  UpgradeKind.defense => l.upDefense,
  UpgradeKind.regen => l.upRegen,
  UpgradeKind.reward => l.upReward,
  UpgradeKind.xp => l.upXp,
  UpgradeKind.bugFind => l.upBugFind,
  UpgradeKind.materialFind => l.upMaterialFind,
  UpgradeKind.evade => l.upEvade,
  UpgradeKind.boost => l.upBoost,
  UpgradeKind.bugBuff => l.upBugBuff,
};

/// 강화 이름(투지·맷집·판매 수완)만으로는 무엇이 오르는지 몰랐다 — 강화 줄 밖에서는 능력치 이름으로.
String _statLabel(AppLocalizations l, UpgradeKind k) => switch (k) {
  UpgradeKind.attack => l.optAttack,
  UpgradeKind.attackSpeed => l.optAttackSpeed,
  UpgradeKind.crit => l.optCritChance,
  UpgradeKind.critDamage => l.optCritDamage,
  UpgradeKind.bossDamage => l.optBossDamage,
  UpgradeKind.maxHp => l.optMaxHp,
  UpgradeKind.defense => l.optDefense,
  UpgradeKind.reward => l.optGold,
  UpgradeKind.xp => l.offlineXpLabel,
  UpgradeKind.bugFind => l.optBugFind,
  UpgradeKind.materialFind => l.optMaterial,
  UpgradeKind.evade => l.optEvade,
  _ => upgradeLabel(l, k),
};

/// 종 패시브(§2.1) 한 줄 — "보스 피해 +25%" 처럼 읽히게 만든다.
///
/// 치명타 확률·회피는 **%p** 다(0.04 = +4%p). 배율 스탯과 같은 '%' 로 쓰면
/// "치명타 +4%" 가 상대 증가로 읽혀 실제보다 작아 보인다.
String passiveText(AppLocalizations l, SpeciesPassive p) {
  final kind = UpgradeKind.fromKeyOrNull(p.statKey);
  if (kind == null) return '';
  return '${_statLabel(l, kind)} ${passiveValueText(p)}';
}

/// 패시브 **크기만**("+4.5%" · 확률 종류는 "%p") — 재굴림 범위 안내가 같은 모양을 쓴다.
String passiveValueText(SpeciesPassive p) {
  final kind = UpgradeKind.fromKeyOrNull(p.statKey);
  if (kind == null) return '';
  final pct = (p.value * 100);
  final num = pct == pct.roundToDouble()
      ? pct.toStringAsFixed(0)
      : pct.toStringAsFixed(1);
  final unit = (kind == UpgradeKind.crit || kind == UpgradeKind.evade)
      ? '%p'
      : '%';
  return '+$num$unit';
}

/// 패시브 **종류만**(크기 없이) — 알(크기는 부화 뒤 공개)·도감의 옛 곤충 안내.
String passiveKindLabel(AppLocalizations l, String statKey) {
  final kind = UpgradeKind.fromKeyOrNull(statKey);
  return kind == null ? '' : _statLabel(l, kind);
}

/// 타이머 남은 시간 라벨(1시간↑ "N시간 M분" / 1분↑ "N분" / 그 미만 "N초").
///
/// 부화기·돌파·부상·짝짓기·공방이 전부 같은 모양으로 보여야 한다 —
/// 화면마다 제 나름대로 포맷하면 같은 "3분"이 어디선 "180초"로 뜬다.
String remainLabel(AppLocalizations l, Duration d) {
  final s = d.inSeconds <= 0 ? 0 : d.inSeconds;
  // 10시간을 넘으면 **분을 뗀다**. 등급별 타이머가 가팔라지면서(전설 산란
  // 36시간) `36시간 0분` 처럼 길어졌는데, 부화기 캡슐은 화면을 5칸으로 나눈
  // 좁은 칸이라 그대로 넘친다(2026-08 부화기 줄바꿈 사고와 같은 자리).
  // 그 길이에서는 분 단위가 정보 가치도 없다.
  if (s >= 36000) return l.durationH(s ~/ 3600);
  if (s >= 3600) return l.durationHm(s ~/ 3600, (s % 3600) ~/ 60);
  if (s >= 60) return l.durationM(s ~/ 60);
  return l.durationS(s);
}

/// 이벤트 강화 카드의 이름·설명. 카드 id 는 `event.json → cards.list` 의 것.
///
/// 모르는 id 면 빈 문자열이 아니라 id 를 그대로 보여준다 — JSON 에 카드를
/// 추가하고 ARB 를 깜빡했을 때 화면이 비어 보이는 대신 눈에 띄게 만든다.
(String, String) cardText(AppLocalizations l, String id) => switch (id) {
  'heal_s' => (l.cardHeal_s, l.cardHeal_sDesc),
  'heal_l' => (l.cardHeal_l, l.cardHeal_lDesc),
  'atk_s' => (l.cardAtk_s, l.cardAtk_sDesc),
  'atk_l' => (l.cardAtk_l, l.cardAtk_lDesc),
  'def_s' => (l.cardDef_s, l.cardDef_sDesc),
  'hp_s' => (l.cardHp_s, l.cardHp_sDesc),
  'revive' => (l.cardRevive, l.cardReviveDesc),
  'skip' => (l.cardSkip, l.cardSkipDesc),
  'agile' => (l.cardAgile, l.cardAgileDesc),
  'vital' => (l.cardVital, l.cardVitalDesc),
  'breath' => (l.cardBreath, l.cardBreathDesc),
  'heft' => (l.cardHeft, l.cardHeftDesc),
  'berserk' => (l.cardBerserk, l.cardBerserkDesc),
  'ironhide' => (l.cardIronhide, l.cardIronhideDesc),
  'last_stand' => (l.cardLastStand, l.cardLastStandDesc),
  _ => (id, ''),
};

/// 카드 아이콘 폴백 글리프(애셋이 없을 때).
String cardGlyph(String kind) => switch (kind) {
  'heal' => '💚',
  'atk' => '⚔️',
  'def' => '🛡️',
  'maxHp' => '❤️',
  'revive' => '✨',
  'skip' => '🌀',
  'evade' => '💨',
  'crit' => '🎯',
  'recover' => '🍃',
  'size' => '🪨',
  'berserk' => '🔥',
  'ironhide' => '⛓️',
  'lastStand' => '🩸',
  _ => '🃏',
};

/// 부상 즉시 회복 실패 안내(`SaveController.healInjuryResult` 코드) — 예전엔 무엇이든 "젤리 부족"이었다(1.0.22 출시 점검).
String injuryHealErrorText(AppLocalizations l, String? e) => switch (e) {
  'no_jelly' => l.notEnoughJelly,
  'not_injured' => l.injuryHealNotInjured,
  'network' || 'store_unavailable' => l.injuryHealNetwork,
  _ => l.guildErrGeneric,
};

/// 좁은 칸의 곤충 이름 — 띄어쓰기가 없는 이름이 "헤라클레스장수풍뎅/이"로 끊기지 않게 줄여 넣는다.
/// 긴 한국어 이름은 "헤라클레스 / 장수풍뎅이"로 나눠 글자가 너무 작아지지 않게 한다.
Widget fitWord(String text, {required int maxLines, TextStyle? style}) {
  if (text.contains(' ')) {
    return Text(
      text,
      maxLines: maxLines,
      textAlign: TextAlign.center,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
  }
  // keepWords 가 글자 사이에 넣은 이음 문자(U+2060)를 걷어 내야 낱말을 찾는다.
  final plain = text.replaceAll('\u2060', '');
  final shown = plain.length < 8
      ? plain
      : plain.replaceFirst(RegExp(r'(?=(장수풍뎅이|사슴벌레)$)'), '\n');
  return FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(shown, textAlign: TextAlign.center, style: style),
  );
}
