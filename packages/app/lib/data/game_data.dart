import 'dart:convert';

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart' show SaveGame, abyssWeekId;
import 'package:flutter/services.dart' show rootBundle;

import '../ui/format.dart' show keepWords;

/// assets/data/*.json 을 로드해 만든 **불변 게임 정적 데이터** 테이블.
/// 런타임 밸런스 데이터의 단일 진입점.
class GameData {
  const GameData({
    required this.speciesById,
    required this.trapById,
    required this.fields,
    required this.spawnTable,
    this.runConfig,
    this.buffConfig,
    this.enhanceConfig,
    this.craftConfig,
    this.itemConfig,
    this.forgeConfig,
    this.skillConfig,
    this.fairyConfig,
    this.guildConfig = const GuildConfig(),
    this.researchConfig,
    this.missionConfig,
    this.petConfig,
    this.dailyConfig,
    this.giftConfig,
    this.dexConfig,
    this.eventConfig,
    this.roadmapConfig,
    this.battleConfig,
    this.iapConfig,
    this.chatRules,
  });

  final Map<String, Species> speciesById;
  final Map<String, Trap> trapById;
  final List<Field> fields;
  final SpawnTable spawnTable;

  /// v2 런 밸런스 설정 (에셋 로드 시 채워짐. 일부 테스트에선 null).
  final RunConfig? runConfig;

  /// 광고 버프 설정 (에셋 로드 시 채워짐. 일부 테스트에선 null).
  final BuffConfig? buffConfig;

  /// 부위 강화 설정 (에셋 로드 시 채워짐. 일부 테스트에선 null).
  final EnhanceConfig? enhanceConfig;

  /// 제작 설정 (에셋 로드 시 채워짐. 일부 테스트에선 null).
  final CraftConfig? craftConfig;

  /// 장비(부위 8 × 등급 10)·공방(제련)·스킬. 없으면 해당 기능이 꺼진다 —
  /// 구버전 애셋으로도 앱이 뜨게 한다.
  final ItemConfig? itemConfig;
  final ForgeConfig? forgeConfig;
  final SkillConfig? skillConfig;

  /// 요정(docs/design_fairy.md). 없으면 요정 기능이 꺼진다.
  final FairyConfig? fairyConfig;

  /// 길드 기본 규칙(guild.json) — 화면 안내용. 검사는 서버가 같은 파일로 한다.
  final GuildConfig guildConfig;

  /// 연구소(research.json).
  final ResearchConfig? researchConfig;

  /// 연구소 효과(레벨 → 효과 합). 설정이 없으면 효과 없음.
  ResearchEffects researchFx(
    Map<String, int> levels, [
    Map<String, String> doctrines = const {},
  ]) => researchConfig == null
      ? ResearchEffects.none
      : researchEffects(researchConfig!, levels, doctrines: doctrines);

  /// 이 세이브의 연구 효과 — 레벨 + 켜진 교리(`rsD`) + 공명(2026-11-16). 화면·컨트롤러는 이것을 쓴다.
  ResearchEffects researchFxOf(SaveGame s) =>
      researchFx(s.researchLevels, s.researchDoctrines);

  /// 이번 주 뽑기에서 잘 나오는 종(2026-12-27) — 뽑기·상점 표시·확률 공개가 같은 값을 쓴다. 꺼져 있으면 null.
  Species? gachaPickup(DateTime now) => petConfig?.gachaPickupOf(
    abyssWeekId(now, battleConfig ?? const BattleConfig()),
    [
      for (final sp in allSpecies)
        if (sp.availableAt(now)) sp,
    ],
  );

  /// 미션 설정 (에셋 로드 시 채워짐. 일부 테스트에선 null).
  final MissionConfig? missionConfig;

  /// 애완펫 보너스 설정 (에셋 로드 시 채워짐. 일부 테스트에선 null).
  final PetConfig? petConfig;

  /// 일일 보상 설정 (에셋 로드 시 채워짐. 일부 테스트에선 null).
  final DailyConfig? dailyConfig;

  /// 깜짝 선물 설정 (에셋 로드 시 채워짐. 일부 테스트에선 null).
  final GiftConfig? giftConfig;

  /// 도감 보상 설정 (에셋 로드 시 채워짐. 일부 테스트에선 null).
  final DexConfig? dexConfig;

  /// 실물 경품 랭킹 이벤트 설정. **점수는 서버가 확정**하고, 앱은 이 값으로
  /// 서버가 준 seed 를 재생만 한다(docs/event_ranking_prize.md).
  /// 이벤트가 닫혀 있으면 null.
  final EventConfig? eventConfig;

  /// 로드맵(난이도 챕터) 설정 (에셋 로드 시 채워짐. 일부 테스트에선 null).
  final RoadmapConfig? roadmapConfig;

  /// PvP 보상·스카우트 설정 (에셋 로드 시 채워짐. null이면 기본값 사용).
  final BattleConfig? battleConfig;

  /// 인앱결제 카탈로그 (에셋 로드 시 채워짐. 일부 테스트에선 null).
  final IapConfig? iapConfig;

  /// 전체 채팅 규칙·금칙어 (chat.json). 없으면 채팅 비활성.
  final ChatRules? chatRules;

  /// speciesId → Species (accrue 의 resolveSpecies 로 그대로 넘길 수 있음).
  Species species(String id) {
    final s = speciesById[id];
    if (s == null) throw StateError('Unknown speciesId: $id');
    return s;
  }

  Trap trap(String id) {
    final t = trapById[id];
    if (t == null) throw StateError('Unknown trapId: $id');
    return t;
  }

  List<Species> get allSpecies => speciesById.values.toList();

  /// 디코드된 JSON 맵들로부터 구성 (테스트/런타임 공용).
  factory GameData.fromDecoded({
    required Map<String, dynamic> species,
    required Map<String, dynamic> traps,
    required Map<String, dynamic> fields,
    required Map<String, dynamic> spawns,
    Map<String, dynamic>? runConfig,
    Map<String, dynamic>? buffConfig,
    Map<String, dynamic>? enhanceConfig,
    Map<String, dynamic>? craftConfig,
    Map<String, dynamic>? itemConfig,
    Map<String, dynamic>? forgeConfig,
    Map<String, dynamic>? skillConfig,
    Map<String, dynamic>? fairyConfig,
    Map<String, dynamic>? guildConfig,
    Map<String, dynamic>? researchConfig,
    Map<String, dynamic>? missionConfig,
    Map<String, dynamic>? petConfig,
    Map<String, dynamic>? dailyConfig,
    Map<String, dynamic>? giftConfig,
    Map<String, dynamic>? dexConfig,
    Map<String, dynamic>? eventConfig,
    Map<String, dynamic>? roadmapConfig,
    Map<String, dynamic>? battleConfig,
    Map<String, dynamic>? iapConfig,
    Map<String, dynamic>? chatRules,
  }) {
    final speciesList = (species['species'] as List)
        .cast<Map<String, dynamic>>()
        .map(Species.fromJson);
    final trapList = (traps['traps'] as List).cast<Map<String, dynamic>>().map(
      Trap.fromJson,
    );
    final fieldList =
        (fields['fields'] as List)
            .cast<Map<String, dynamic>>()
            .map(Field.fromJson)
            .toList()
          ..sort((a, b) => a.unlockOrder.compareTo(b.unlockOrder));
    return GameData(
      speciesById: {for (final s in speciesList) s.id: s},
      trapById: {for (final t in trapList) t.id: t},
      fields: fieldList,
      spawnTable: SpawnTable.fromJson(spawns),
      runConfig: runConfig == null ? null : RunConfig.fromJson(runConfig),
      buffConfig: buffConfig == null ? null : BuffConfig.fromJson(buffConfig),
      enhanceConfig: enhanceConfig == null
          ? null
          : EnhanceConfig.fromJson(enhanceConfig),
      craftConfig: craftConfig == null
          ? null
          : CraftConfig.fromJson(craftConfig),
      itemConfig: itemConfig == null ? null : ItemConfig.fromJson(itemConfig),
      forgeConfig: forgeConfig == null
          ? null
          : ForgeConfig.fromJson(forgeConfig),
      skillConfig: skillConfig == null
          ? null
          : SkillConfig.fromJson(skillConfig),
      fairyConfig: fairyConfig == null
          ? null
          : FairyConfig.fromJson(fairyConfig),
      guildConfig: GuildConfig.fromJson(guildConfig),
      researchConfig: researchConfig == null
          ? null
          : ResearchConfig.fromJson(researchConfig),
      missionConfig: missionConfig == null
          ? null
          : MissionConfig.fromJson(missionConfig),
      petConfig: petConfig == null ? null : PetConfig.fromJson(petConfig),
      dailyConfig: dailyConfig == null
          ? null
          : DailyConfig.fromJson(dailyConfig),
      giftConfig: giftConfig == null ? null : GiftConfig.fromJson(giftConfig),
      dexConfig: dexConfig == null ? null : DexConfig.fromJson(dexConfig),
      eventConfig: eventConfig == null
          ? null
          : EventConfig.fromJson(eventConfig),
      roadmapConfig: roadmapConfig == null
          ? null
          : RoadmapConfig.fromJson(roadmapConfig),
      battleConfig: battleConfig == null
          ? null
          : BattleConfig.fromJson(battleConfig),
      iapConfig: iapConfig == null ? null : IapConfig.fromJson(iapConfig),
      chatRules: chatRules == null ? null : ChatRules.fromJson(chatRules),
    );
  }

  /// Flutter 에셋 번들에서 로드 (런타임).
  static Future<GameData> loadFromBundle() async {
    // 한국어 글(`ko`)은 낱말 가운데서 안 끊기게(2026-11-12 — 설명·이름이 '전/투력'처럼 끊겼다). 서버는 자기 파일을 읽어 영향이 없다.
    Future<Map<String, dynamic>> read(String name) async =>
        _keepKoWords(
              jsonDecode(await rootBundle.loadString('assets/data/$name')),
            )
            as Map<String, dynamic>;
    final results = await Future.wait([
      read('species.json'),
      read('traps.json'),
      read('fields.json'),
      read('spawns.json'),
      read('run_config.json'),
      read('buffs.json'),
      read('enhance.json'),
      read('craft.json'),
      read('missions.json'),
      read('pets.json'),
      read('daily.json'),
      read('gifts.json'),
      read('roadmap.json'),
      read('battle.json'),
      read('iap.json'),
      read('chat.json'),
      read('items.json'),
      read('forge.json'),
      read('skills.json'),
      read('dex.json'),
      read('event.json'),
      read('fairies.json'),
      read('guild.json'),
      read('research.json'),
    ]);
    return GameData.fromDecoded(
      species: results[0],
      traps: results[1],
      fields: results[2],
      spawns: results[3],
      runConfig: results[4],
      buffConfig: results[5],
      enhanceConfig: results[6],
      craftConfig: results[7],
      missionConfig: results[8],
      petConfig: results[9],
      dailyConfig: results[10],
      giftConfig: results[11],
      roadmapConfig: results[12],
      battleConfig: results[13],
      iapConfig: results[14],
      chatRules: results[15],
      itemConfig: results[16],
      forgeConfig: results[17],
      skillConfig: results[18],
      dexConfig: results[19],
      eventConfig: results[20],
      fairyConfig: results[21],
      guildConfig: results[22],
      researchConfig: results[23],
    );
  }
}

/// JSON 안의 모든 `"ko": "글"` 에 [keepWords] 를 입힌다(배열·맵을 따라 내려간다).
Object? _keepKoWords(Object? v) {
  if (v is Map) {
    return <String, dynamic>{
      for (final e in v.entries)
        '${e.key}': e.key == 'ko' && e.value is String
            ? keepWords(e.value as String)
            : _keepKoWords(e.value),
    };
  }
  if (v is List) return <dynamic>[for (final x in v) _keepKoWords(x)];
  return v;
}
