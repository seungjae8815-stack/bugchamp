import 'dart:math' as math;

import 'package:meta/meta.dart';

import 'jelly_cost.dart';

/// 연구소 분야 5개 — ⚠️ 새 분야는 **맨 뒤**에만(설계 §10: 장비·경제 추가)(설계 `docs/superpowers/specs/2026-10-22-research-lab-design.md`).
enum ResearchBranch {
  hunt('hunt'),
  nurture('nurture'),
  duel('duel'),
  gear('gear'),
  economy('economy');

  const ResearchBranch(this.key);
  final String key;

  static ResearchBranch fromKey(String key) => values.firstWhere(
    (e) => e.key == key,
    orElse: () => throw ArgumentError('Unknown ResearchBranch key: $key'),
  );
}

/// 연구가 올리는 효과 29종(설계 §3.1 + §10). ⚠️ 열거 순서 = JSON 키 — 새 항목은 **맨 뒤**에만.
enum ResearchEffect {
  huntAtk('huntAtk'),
  huntHpDef('huntHpDef'),
  find('find'),
  gold('gold'),
  bossDmg('bossDmg'),
  offline('offline'),
  hatchTime('hatchTime'),
  breedTime('breedTime'),
  trainTime('trainTime'),
  researchTime('researchTime'),
  duelAtk('duelAtk'),
  duelDef('duelDef'),
  duelHp('duelHp'),
  injuryTime('injuryTime'),
  // ── 2026-10-22 §10 추가 15종 ──
  huntCritDmg('huntCritDmg'),
  huntRegen('huntRegen'),
  huntEvade('huntEvade'),
  huntExp('huntExp'),
  skillCooldown('skillCooldown'),
  forgeTime('forgeTime'),
  starTime('starTime'),
  polishCost('polishCost'),
  traitChance('traitChance'),
  potionChance('potionChance'),
  salvageMat('salvageMat'),
  exchangeGain('exchangeGain'),
  giftGold('giftGold'),
  duelCrit('duelCrit'),
  duelGrit('duelGrit'),
  // ── 2026-11-12 사장님 확정(연구소 점검) — 약한 연구 교체: 재생 → 처치 회복, 분해 기술 → 펫 교감 ──
  killHeal('killHeal'),
  petShare('petShare'),
  // ── 심연 연구(2026-11-12 사장님 확정, `research.json → abyssLab`) — 심연 안에서만 듣는다(90일 표·결투 밖) ──
  abyssShortcut('abyssShortcut'),
  abyssFastFloor('abyssFastFloor'),
  mutationTame('mutationTame'),
  crystalBonus('crystalBonus'),
  sporeBonus('sporeBonus'),
  abyssIdleGold('abyssIdleGold'),
  // ── 갈림길 교리 · 공명(2026-11-16 사장님 확정, `research.json → doctrine·resonance`) — 연구 레벨이 아니라 고른 교리·두 연구 레벨로 붙는다 ──
  onlineGold('onlineGold'),
  inheritChance('inheritChance'),
  fossilCost('fossilCost'),
  researchCost('researchCost'),
  duelLeadAtk('duelLeadAtk'),
  duelAnchorHp('duelAnchorHp'),
  traitDuelCrit('traitDuelCrit'),
  idleMaterial('idleMaterial'),
  // 시간 학파(2026-11-16 사장님 "시간 학파를 강하게") — 연구 표본 비용 −%. 표본이 병목이라 시간만 줄이면 완료가 안 당겨졌다.
  sampleCost('sampleCost');

  const ResearchEffect(this.key);
  final String key;

  /// 시간·비용 단축 효과(합이 [0, [kResearchTimeCutMax]] 로 잘린다).
  bool get isTimeCut => switch (this) {
    hatchTime ||
    breedTime ||
    trainTime ||
    researchTime ||
    injuryTime ||
    forgeTime ||
    starTime ||
    polishCost ||
    fossilCost ||
    researchCost ||
    sampleCost => true,
    _ => false,
  };

  /// 결투·대회 능력치(2026-11-14) — 가지 구간 보너스([ResearchConfig.branchBonusMult])를 받지 않는다
  /// (`duelCap` 은 JSON 설명뿐이라 곱하면 다 찍은 결투 승률이 바뀐다).
  bool get isDuelStat => switch (this) {
    duelAtk ||
    duelDef ||
    duelHp ||
    duelCrit ||
    duelGrit ||
    duelLeadAtk ||
    duelAnchorHp ||
    traitDuelCrit => true,
    _ => false,
  };

  /// 효과 합의 상한(없으면 null) — 시간·비용 단축 0.5 · 회피·스킬 쿨타임은 **연구 몫** 0.2(설계 §10).
  double? get cap => isTimeCut
      ? kResearchTimeCutMax
      : switch (this) {
          huntEvade => kResearchEvadeMax,
          skillCooldown => kResearchSkillCooldownMax,
          _ => null,
        };

  static ResearchEffect fromKey(String key) => values.firstWhere(
    (e) => e.key == key,
    orElse: () => throw ArgumentError('Unknown ResearchEffect key: $key'),
  );
}

/// 시간 단축 효과 합의 상한(절반까지만 줄인다) — 기획 확정 규칙값.
const double kResearchTimeCutMax = 0.5;

/// 사냥 회피의 연구 몫 상한(%p) — 전체 회피 상한 40 → 60%(사장님 확정 2026-10-22, 설계 §10).
const double kResearchEvadeMax = 0.2;

/// 스킬·탈피 쿨타임 감소의 연구 몫 상한 — 장비 30% + 연구 20% = 최대 50%(사장님 확정 2026-10-22).
const double kResearchSkillCooldownMax = 0.2;

/// 연구 1종의 정의 (assets/data/research.json).
@immutable
class ResearchDef {
  const ResearchDef({
    required this.id,
    required this.branch,
    required this.effect,
    required this.maxLevel,
    this.requires,
    this.tree,
    this.name = const {},
    this.image,
    this.perLevel = 0,
    this.effectGrowth = 1,
    this.firstSeconds = 0,
    this.timeGrowth = 1,
    this.timeDecay = 1,
    this.samplesFirst = 0,
    this.goldMinutesFirst = 0,
    this.materialMinutesFirst = 0,
    this.fossilFrom = 0,
    this.fossilFirst = 0,
    this.costGrowth = 1,
    this.costDecay = 1,
  });

  final String id;
  final ResearchBranch branch;
  final ResearchEffect effect;
  final int maxLevel;

  /// 선행 연구(없으면 null) — 그 연구가 `level` 이상이어야 시작할 수 있다.
  final ({String id, int level})? requires;

  /// 연구소 화면 트리의 칸(분야마다 따로 — 열 0~2, 행 위→아래, 설계 §11). 없으면 화면이 순서대로 놓는다.
  final ({int col, int row})? tree;
  final Map<String, String> name;

  /// 아이콘 애셋 경로(없으면 화면이 Material 아이콘으로 폴백).
  final String? image;

  // 곡선(JSON): 누적 효과 = Σ perLevel × growth^(i-1).
  // 시간·비용: Lv1 = first, 한 단계 오를 때마다 × (1 + (growth−1)·decay^(i−1)) — decay 1 = 등비.
  // decay < 1 이면 앞 레벨은 가파르게(몇 분 → 몇 시간) 뒤 레벨은 완만하게(하루 남짓) 큰다
  // (등비로는 "Lv1 몇 분 · 마지막 하루 남짓 · 합계 180일"을 함께 맞출 수 없다 — tool/research_table.dart).
  final double perLevel;
  final double effectGrowth;
  final double firstSeconds;
  final double timeGrowth;
  final double timeDecay;
  final double samplesFirst;
  final double goldMinutesFirst;
  final double materialMinutesFirst;
  final int fossilFrom;
  final double fossilFirst;
  final double costGrowth;
  final double costDecay;

  factory ResearchDef.fromJson(Map<String, dynamic> j) {
    Map<String, dynamic> m(String k) =>
        (j[k] as Map?)?.cast<String, dynamic>() ?? const {};
    final eff = m('effect');
    final time = m('time');
    final cost = m('cost');
    final req = (j['requires'] as Map?)?.cast<String, dynamic>();
    final tree = (j['tree'] as Map?)?.cast<String, dynamic>();
    double n(Map<String, dynamic> src, String k, double d) =>
        (src[k] as num?)?.toDouble() ?? d;
    return ResearchDef(
      id: j['id'] as String,
      branch: ResearchBranch.fromKey(j['branch'] as String),
      effect: ResearchEffect.fromKey(j['kind'] as String),
      maxLevel: (j['maxLevel'] as num).toInt(),
      requires: req == null
          ? null
          : (id: req['id'] as String, level: (req['level'] as num).toInt()),
      tree: tree == null
          ? null
          : (
              col: (tree['col'] as num).toInt(),
              row: (tree['row'] as num).toInt(),
            ),
      image: j['image'] as String?,
      name: {
        for (final e in ((j['name'] as Map?) ?? const {}).entries)
          '${e.key}': '${e.value}',
      },
      perLevel: n(eff, 'perLevel', 0),
      effectGrowth: n(eff, 'growth', 1),
      firstSeconds: n(time, 'firstSeconds', 0),
      timeGrowth: n(time, 'growth', 1),
      timeDecay: n(time, 'decay', 1),
      samplesFirst: n(cost, 'samplesFirst', 0),
      goldMinutesFirst: n(cost, 'goldMinutesFirst', 0),
      materialMinutesFirst: n(cost, 'materialMinutesFirst', 0),
      fossilFrom: (cost['fossilFrom'] as num?)?.toInt() ?? 0,
      fossilFirst: n(cost, 'fossilFirst', 0),
      costGrowth: n(cost, 'growth', 1),
      costDecay: n(cost, 'decay', 1),
    );
  }
}

/// 연구 한 단계의 비용. 골드·재료는 "사냥 N분치"(선물과 같은 단위)로 둔다.
@immutable
class ResearchCost {
  const ResearchCost({
    required this.samples,
    required this.goldMinutes,
    required this.materialMinutes,
    required this.fossil,
  });

  final int samples;
  final double goldMinutes;
  final double materialMinutes;
  final int fossil;
}

/// 연구 방법(2026-12-28 사장님 확정, `research.json → modes`) — 시작할 때 고른다. ⚠️ 열거 순서 = 세이브 값(`rsM`) — 새 항목은 맨 뒤에만.
enum ResearchMode {
  normal('normal'),
  rush('rush'),
  careful('careful');

  const ResearchMode(this.key);
  final String key;
}

/// 연구 방법의 시간·샘플 배율(1 = 그대로).
typedef ResearchModeMult = ({double time, double samples});

/// 효과 맵 JSON(`{"bossDmg": 0.15, ...}`) → 효과. 모르는 키는 로딩에서 터진다(오타가 조용히 사라지지 않게).
Map<ResearchEffect, double> _fxMap(Object? raw) => {
  for (final e in ((raw as Map?) ?? const {}).entries)
    ResearchEffect.fromKey('${e.key}'): (e.value as num).toDouble(),
};

Map<String, String> _names(Object? raw) => {
  for (final e in ((raw as Map?) ?? const {}).entries) '${e.key}': '${e.value}',
};

/// 갈림길 교리 하나(2026-11-16 사장님 확정, `research.json → doctrine.pairs[].a/b`) — 짝 중 하나만 켠다. 효과는 고정값.
@immutable
class DoctrineDef {
  const DoctrineDef({
    required this.id,
    required this.effects,
    this.name = const {},
    this.image,
  });

  final String id;
  final Map<ResearchEffect, double> effects;
  final Map<String, String> name;
  final String? image;

  factory DoctrineDef.fromJson(Map<String, dynamic> j) => DoctrineDef(
    id: j['id'] as String,
    effects: _fxMap(j['effects']),
    name: _names(j['name']),
    image: j['image'] as String?,
  );
}

/// 교리 짝 — [requires] 연구가 그 레벨에 닿으면 [a]·[b] 중 하나를 고를 수 있다.
@immutable
class DoctrinePair {
  const DoctrinePair({
    required this.id,
    required this.branch,
    required this.requires,
    required this.a,
    required this.b,
  });

  final String id;
  final ResearchBranch branch;
  final ({String id, int level}) requires;
  final DoctrineDef a;
  final DoctrineDef b;

  DoctrineDef? side(String doctrineId) => doctrineId == a.id
      ? a
      : doctrineId == b.id
      ? b
      : null;

  bool unlocked(Map<String, int> levels) =>
      (levels[requires.id] ?? 0) >= requires.level;

  factory DoctrinePair.fromJson(Map<String, dynamic> j) {
    final req = (j['requires'] as Map).cast<String, dynamic>();
    return DoctrinePair(
      id: j['id'] as String,
      branch: ResearchBranch.fromKey(j['branch'] as String),
      requires: (id: req['id'] as String, level: (req['level'] as num).toInt()),
      a: DoctrineDef.fromJson((j['a'] as Map).cast<String, dynamic>()),
      b: DoctrineDef.fromJson((j['b'] as Map).cast<String, dynamic>()),
    );
  }
}

/// 공명(2026-11-16 사장님 확정, `research.json → resonance`) — 다른 가지 두 연구([needs])가 모두
/// [ResearchConfig.resonanceLevel] 이상이면 저절로 켜진다(고르거나 연구하지 않는다 — 레벨만 보고 정해져 서버도 같다).
@immutable
class ResonanceDef {
  const ResonanceDef({
    required this.id,
    required this.needs,
    required this.effects,
    this.name = const {},
    this.image,
  });

  final String id;
  final List<String> needs;
  final Map<ResearchEffect, double> effects;
  final Map<String, String> name;
  final String? image;

  factory ResonanceDef.fromJson(Map<String, dynamic> j) => ResonanceDef(
    id: j['id'] as String,
    needs: [for (final e in (j['needs'] as List)) '$e'],
    effects: _fxMap(j['effects']),
    name: _names(j['name']),
    image: j['image'] as String?,
  );
}

/// 키스톤(2026-11-16 사장님 확정 — 편의 기능만, `research.json → keystone`) — 가지 안 연구가 **모두**
/// [ResearchConfig.keystoneLevel] 이상이면 열린다. 능력치가 아니라 할 수 있는 일(자동 강화 등)이라 효과 합에 없다.
@immutable
class KeystoneDef {
  const KeystoneDef({
    required this.id,
    required this.branch,
    this.name = const {},
    this.image,
  });

  final String id;
  final ResearchBranch branch;
  final Map<String, String> name;
  final String? image;

  factory KeystoneDef.fromJson(Map<String, dynamic> j) => KeystoneDef(
    id: j['id'] as String,
    branch: ResearchBranch.fromKey(j['branch'] as String),
    name: _names(j['name']),
    image: j['image'] as String?,
  );
}

/// 연구소 설정 (assets/data/research.json).
@immutable
class ResearchConfig {
  const ResearchConfig({
    this.defs = const [],
    this.slotsByTier = const [1, 1, 1, 2],
    this.abyssSlots = 3,
    this.slotJelly = const [100, 300],
    this.instantJellyPerMinute = 1.0,
    this.instantJellyExponent = 0.58,
    this.eliteDropChance = 0,
    this.eliteDropAmount = 1,
    this.bossFirstDrop = 0,
    this.bossRepeatDrop = 0,
    this.bossRepeatChance = 0,
    this.clockSkewSeconds = 300,
    this.passTimeCut = 0,
    this.abyssLab = const AbyssLabConfig(),
    this.branchBonusLevels = const [],
    this.branchBonusMult = const [],
    this.themeCut = 0,
    this.inspireChance = 0,
    this.inspireCut = 0,
    this.doctrines = const [],
    this.doctrineRespecSeconds = 0,
    this.resonances = const [],
    this.resonanceLevel = 0,
    this.keystones = const [],
    this.keystoneLevel = 0,
    this.modes = const {},
  });

  /// 연구 방법별 배율 — 없는 방법은 고를 수 없다([modeMult] 가 1 배).
  final Map<ResearchMode, ResearchModeMult> modes;

  ResearchModeMult modeMult(ResearchMode m) =>
      modes[m] ?? (time: 1.0, samples: 1.0);

  /// 목표([goal] = 교리 짝 id 또는 분야 key — 그 분야 키스톤)에 필요한 연구 → 레벨(선행 연구 포함). 모르는 목표면 빈 맵.
  Map<String, int> goalTargets(String goal) {
    final out = <String, int>{};
    void need(String id, int level) {
      if ((out[id] ?? 0) >= level) return;
      out[id] = level;
      if (byId(id)?.requires case final r?) need(r.id, r.level);
    }

    if (doctrinePair(goal) case final p?) {
      need(p.requires.id, p.requires.level);
    } else if (keystoneLevel > 0) {
      for (final d in defs) {
        if (d.branch.key == goal && keystoneOf(d.branch) != null) {
          need(d.id, keystoneLevel);
        }
      }
    }
    return out;
  }

  /// 목표까지 남은 연구 레벨 수(0 = 닿았거나 모르는 목표).
  int goalLeft(String goal, Map<String, int> levels) => goalTargets(
    goal,
  ).entries.fold(0, (a, e) => a + math.max(0, e.value - (levels[e.key] ?? 0)));

  /// 갈림길 교리 짝(2026-11-16). 다시 고르기 = 무료 + [doctrineRespecSeconds] 대기(그동안 그 짝은 효과 없음, 젤리로 당김).
  final List<DoctrinePair> doctrines;
  final int doctrineRespecSeconds;

  /// 공명 — 두 연구가 모두 [resonanceLevel] 이상이면 켜진다.
  final List<ResonanceDef> resonances;
  final int resonanceLevel;

  /// 키스톤 — 가지 안 연구가 모두 [keystoneLevel] 이상이면 열린다.
  final List<KeystoneDef> keystones;
  final int keystoneLevel;

  DoctrinePair? doctrinePair(String id) {
    for (final p in doctrines) {
      if (p.id == id) return p;
    }
    return null;
  }

  bool resonanceOn(ResonanceDef r, Map<String, int> levels) =>
      resonanceLevel > 0 &&
      r.needs.every((id) => (levels[id] ?? 0) >= resonanceLevel);

  KeystoneDef? keystoneOf(ResearchBranch b) {
    for (final k in keystones) {
      if (k.branch == b) return k;
    }
    return null;
  }

  /// 키스톤 [id] 가 열렸나(설정에 없거나 레벨 0 이면 false).
  bool keystoneOn(String id, Map<String, int> levels) {
    if (keystoneLevel <= 0) return false;
    for (final k in keystones) {
      if (k.id == id) return branchMinLevel(k.branch, levels) >= keystoneLevel;
    }
    return false;
  }

  /// 주간 연구 주제(2026-11-15 사장님 확정, `research.json → weeklyTheme.cut`) — 결투 시즌 주마다 가지 하나([themeBranchOf])의
  /// 연구 시간 −[themeCut]. 0 = 끔. 심연 변이처럼 모든 유저에게 같다(운영 손 없음).
  final double themeCut;

  /// 영감(2026-11-15 사장님 확정, `research.json → inspiration`) — 연구 한 레벨을 끝낼 때 [inspireChance] 확률로
  /// **다음 레벨** 시간 −[inspireCut]. 계정·연구·레벨마다 정해진 값([inspiredAt] — 강화 대성공과 같다, 다시 굴릴 수 없다).
  final double inspireChance;
  final double inspireCut;

  /// 주 [weekId](결투 시즌 시작 날짜 `yyyy-mm-dd`)의 주제 가지 — 꺼졌거나 날짜를 못 읽으면 null. 가지 순서대로 돈다.
  ResearchBranch? themeBranchOf(String? weekId) {
    final day = weekId == null
        ? null
        : DateTime.tryParse('${weekId}T00:00:00Z');
    if (themeCut <= 0 || day == null) return null;
    final week = day.millisecondsSinceEpoch ~/ (7 * 86400000);
    const all = ResearchBranch.values;
    return all[week % all.length];
  }

  /// 연구 [id] 의 Lv [level] 이 영감으로 짧아지나 — Lv2 부터(앞 레벨을 끝낼 때 터진 영감). [seed] 는 계정(세이브 생성 시각 초).
  bool inspiredAt({required int seed, required String id, required int level}) {
    if (inspireChance <= 0 || inspireCut <= 0 || level < 2) return false;
    // String.hashCode 는 플랫폼마다 다를 수 있다 — 앱·서버가 같아야 해서 직접 섞는다.
    var h = seed & 0x7fffffff;
    for (final c in id.codeUnits) {
      h = (h * 31 + c) & 0x7fffffff;
    }
    h = (h * 1000003 + level * 7919) & 0x7fffffff;
    return math.Random(h).nextDouble() < inspireChance;
  }

  /// Lv [level] 시간 배율(주제 × 영감, 1 = 그대로). [weekId] 는 연구를 **시작하는** 주.
  double timeMultOf(
    ResearchDef d,
    int level, {
    required int seed,
    String? weekId,
  }) =>
      (themeBranchOf(weekId) == d.branch ? 1 - themeCut : 1) *
      (inspiredAt(seed: seed, id: d.id, level: level) ? 1 - inspireCut : 1);

  /// 가지 구간 보너스(2026-11-14 사장님 확정, `research.json → branchBonus`) — 한 가지 안의 연구가 **모두**
  /// [branchBonusLevels][i] 이상이면 그 가지 연구 효과 × (1 + [branchBonusMult][i])(가장 높은 구간 하나). 결투 능력치는 빼고
  /// ([ResearchEffect.isDuelStat]) 상한 있는 효과는 그대로 잘린다. 가지를 고르게 키울 이유(설계 제안 3).
  final List<int> branchBonusLevels;
  final List<double> branchBonusMult;

  final List<ResearchDef> defs;

  /// 처음 가 본 난이도(0 쉬움~3 극한)별 연구 칸 수.
  final List<int> slotsByTier;

  /// 심연이 열리면(극한 최종 보스 처치, `SaveGame.abyssUnlocked`) 진행도로 열리는 칸 수
  /// (2026-10-25 사장님 — 극한 2칸 · 심연 3칸).
  final int abyssSlots;

  /// 2·3번째 칸을 젤리로 사는 가격.
  final List<int> slotJelly;
  final double instantJellyPerMinute;
  final double instantJellyExponent;
  final double eliteDropChance;
  final int eliteDropAmount;
  final int bossFirstDrop;
  final int bossRepeatDrop;
  final double bossRepeatChance;

  /// 서버 업로드 검사 — 연구 한 단계에 봐 주는 기기 시계 어긋남 합계(초). 칸의 끝 시각은 앱(기기) 시계로 적힌다 —
  /// 시작 때 새 칸과 끝날 때 저장본 칸에 반씩 나눠 쓴다.
  final int clockSkewSeconds;

  /// 연구 패스가 켜져 있는 동안 연구 시간 단축(2026-10-25 사장님, research.json `pass.timeCut`) —
  /// 연구 효율 연구와 **더해** [kResearchTimeCutMax] 로 자른다([researchTimeCut]).
  final double passTimeCut;

  /// 심연 연구소(2026-11-12) — 심연 포자로만 하는 연구. 일반 연구와 칸·레벨이 따로다.
  final AbyssLabConfig abyssLab;

  /// 칸 수 최대(코드 상수 — 기획 확정 규칙값).
  static const int maxSlots = 3;

  ResearchDef? byId(String id) {
    for (final d in defs) {
      if (d.id == id) return d;
    }
    return null;
  }

  /// 가지 [b] 안 연구 중 가장 낮은 레벨(가지에 연구가 없으면 0).
  int branchMinLevel(ResearchBranch b, Map<String, int> levels) {
    int? low;
    for (final d in defs) {
      if (d.branch != b) continue;
      final lv = levels[d.id] ?? 0;
      if (low == null || lv < low) low = lv;
    }
    return low ?? 0;
  }

  /// 가지 [b] 가 닿은 구간 보너스 배율(0 = 없음) · 구간 번호(0 = 없음, 1부터).
  ({double mult, int step}) branchBonusOf(
    ResearchBranch b,
    Map<String, int> levels,
  ) {
    final low = branchMinLevel(b, levels);
    var out = (mult: 0.0, step: 0);
    for (var i = 0; i < branchBonusLevels.length; i++) {
      if (i < branchBonusMult.length && low >= branchBonusLevels[i]) {
        out = (mult: branchBonusMult[i], step: i + 1);
      }
    }
    return out;
  }

  /// 레벨 [level] 까지의 누적 효과(0 레벨 = 0).
  double effectAt(ResearchDef d, int level) {
    final lv = math.min(level, d.maxLevel);
    var sum = 0.0;
    for (var i = 1; i <= lv; i++) {
      sum += d.perLevel * math.pow(d.effectGrowth, i - 1);
    }
    return sum;
  }

  /// Lv1 → Lv [level] 까지의 배율 = Π_{i=1}^{level−1} (1 + (growth−1)·decay^(i−1)).
  static double _scale(double growth, double decay, int level) {
    var m = 1.0;
    for (var i = 1; i < level; i++) {
      m *= 1 + (growth - 1) * math.pow(decay, i - 1);
    }
    return m;
  }

  /// Lv [level] **하나**에 걸리는 시간.
  Duration timeAt(ResearchDef d, int level) => Duration(
    seconds: (d.firstSeconds * _scale(d.timeGrowth, d.timeDecay, level))
        .round(),
  );

  /// Lv [level] 하나의 비용. 화석은 [ResearchDef.fossilFrom] 레벨이 fossilFirst 이고 그 뒤 같은 배율.
  ResearchCost costAt(ResearchDef d, int level) {
    final g = _scale(d.costGrowth, d.costDecay, level);
    return ResearchCost(
      samples: (d.samplesFirst * g).round(),
      goldMinutes: d.goldMinutesFirst * g,
      materialMinutes: d.materialMinutesFirst * g,
      fossil: d.fossilFrom > 0 && level >= d.fossilFrom
          ? (d.fossilFirst *
                    g /
                    _scale(d.costGrowth, d.costDecay, d.fossilFrom))
                .round()
          : 0,
    );
  }

  /// Lv [level] 의 표본 값 — 표본 비용 효과([ResearchEffect.sampleCost], 시간 학파)를 뺀 값. 앱 시작·화면·서버 판정·시뮬 공용.
  /// 1 이상이던 값은 1 아래로 내려가지 않는다(상한 0.5 · 반올림).
  int samplesAt(
    ResearchDef d,
    int level,
    ResearchEffects fx, {
    ResearchMode mode = ResearchMode.normal,
  }) {
    final n = costAt(d, level).samples;
    final cut = fx
        .of(ResearchEffect.sampleCost)
        .clamp(0.0, kResearchTimeCutMax);
    return n <= 0
        ? 0
        : math.max(1, (n * (1 - cut) * modeMult(mode).samples).round());
  }

  /// 남은 [remaining] 을 젤리로 즉시 끝내는 값(5·10 단위).
  int instantJelly(Duration remaining) {
    if (remaining <= Duration.zero) return 0;
    final minutes = remaining.inSeconds / 60;
    return roundJellyCost(
      instantJellyPerMinute * math.pow(minutes, instantJellyExponent),
    );
  }

  /// 연구 칸 수 = max(진행도 칸, 1 + 산 칸) 을 [maxSlots] 로 자른다. 진행도 칸 = 난이도 칸,
  /// 심연이 열렸으면([abyss]) [abyssSlots] 와 큰 쪽.
  int slotsFor(int topTier, int bought, {bool abyss = false}) {
    var byTier = slotsByTier.isEmpty
        ? 1
        : slotsByTier[topTier.clamp(0, slotsByTier.length - 1)];
    if (abyss) byTier = math.max(byTier, abyssSlots);
    return math.min(maxSlots, math.max(byTier, 1 + bought));
  }

  factory ResearchConfig.fromJson(Map<String, dynamic>? j) {
    if (j == null) return const ResearchConfig();
    const d = ResearchConfig();
    List<int> ints(Object? raw, List<int> def) =>
        raw is List ? [for (final e in raw) (e as num).toInt()] : def;
    return ResearchConfig(
      defs: [
        for (final e in (j['research'] as List? ?? const []))
          ResearchDef.fromJson((e as Map).cast<String, dynamic>()),
      ],
      slotsByTier: ints(j['slotsByTier'], d.slotsByTier),
      abyssSlots: (j['abyssSlots'] as num?)?.toInt() ?? d.abyssSlots,
      slotJelly: ints(j['slotJelly'], d.slotJelly),
      instantJellyPerMinute:
          (j['instantJellyPerMinute'] as num?)?.toDouble() ??
          d.instantJellyPerMinute,
      instantJellyExponent:
          (j['instantJellyExponent'] as num?)?.toDouble() ??
          d.instantJellyExponent,
      eliteDropChance:
          (j['eliteDropChance'] as num?)?.toDouble() ?? d.eliteDropChance,
      eliteDropAmount:
          (j['eliteDropAmount'] as num?)?.toInt() ?? d.eliteDropAmount,
      bossFirstDrop: (j['bossFirstDrop'] as num?)?.toInt() ?? d.bossFirstDrop,
      bossRepeatDrop:
          (j['bossRepeatDrop'] as num?)?.toInt() ?? d.bossRepeatDrop,
      bossRepeatChance:
          (j['bossRepeatChance'] as num?)?.toDouble() ?? d.bossRepeatChance,
      clockSkewSeconds:
          (j['clockSkewSeconds'] as num?)?.toInt() ?? d.clockSkewSeconds,
      passTimeCut: switch (j['pass']) {
        final Map<String, dynamic> p => (p['timeCut'] as num?)?.toDouble() ?? 0,
        _ => 0,
      },
      abyssLab: j['abyssLab'] is Map
          ? AbyssLabConfig.fromJson(
              (j['abyssLab'] as Map).cast<String, dynamic>(),
            )
          : const AbyssLabConfig(),
      branchBonusLevels: ints((j['branchBonus'] as Map?)?['levels'], const []),
      branchBonusMult: [
        for (final e
            in ((j['branchBonus'] as Map?)?['mult'] as List?) ?? const [])
          (e as num).toDouble(),
      ],
      themeCut: ((j['weeklyTheme'] as Map?)?['cut'] as num?)?.toDouble() ?? 0,
      inspireChance:
          ((j['inspiration'] as Map?)?['chance'] as num?)?.toDouble() ?? 0,
      inspireCut: ((j['inspiration'] as Map?)?['cut'] as num?)?.toDouble() ?? 0,
      doctrines: [
        for (final e
            in ((j['doctrine'] as Map?)?['pairs'] as List?) ?? const [])
          DoctrinePair.fromJson((e as Map).cast<String, dynamic>()),
      ],
      doctrineRespecSeconds:
          ((j['doctrine'] as Map?)?['respecSeconds'] as num?)?.toInt() ?? 0,
      resonances: [
        for (final e
            in ((j['resonance'] as Map?)?['list'] as List?) ?? const [])
          ResonanceDef.fromJson((e as Map).cast<String, dynamic>()),
      ],
      resonanceLevel:
          ((j['resonance'] as Map?)?['level'] as num?)?.toInt() ?? 0,
      keystones: [
        for (final e in ((j['keystone'] as Map?)?['list'] as List?) ?? const [])
          KeystoneDef.fromJson((e as Map).cast<String, dynamic>()),
      ],
      keystoneLevel: ((j['keystone'] as Map?)?['level'] as num?)?.toInt() ?? 0,
      modes: {
        for (final m in ResearchMode.values)
          if ((j['modes'] as Map?)?[m.key] case final Map v)
            m: (
              time: (v['time'] as num?)?.toDouble() ?? 1,
              samples: (v['samples'] as num?)?.toDouble() ?? 1,
            ),
      },
    );
  }
}

/// 심연 연구소(2026-11-12 사장님 확정, `research.json → abyssLab`) — **심연 포자**로만 하는 연구.
///
/// 포자는 그 주에 **처음 깬 층의 보스**가 [sporesPerFloor] 개(주 [sporeFloorCap] 층까지) · 10층 배수 **역대 첫 도달**에 [sporesMilestone] 개.
/// 확정 드롭이라 서버가 정확히 검사한다(방치 정산엔 없다 — 층은 직접 올라야 오른다). 보유는 [sporeCap] 까지.
/// 연구 칸은 심연이 열리면 생기는 **전용 1칸**(진행도로만, 팔지 않는다) · 젤리 즉시 완료 없음(병목은 포자).
/// 효과는 모두 심연 안에서만 — 90일 표(극한까지)·결투·대회에는 안 실린다.
@immutable
class AbyssLabConfig {
  const AbyssLabConfig({
    this.defs = const [],
    this.sporesPerFloor = 0,
    this.sporesMilestone = 0,
    this.sporeFloorCap = 0,
    this.sporeCap = 0,
  });

  /// 심연 연구(비용은 [ResearchDef.samplesFirst] 자리를 **포자**로 읽는다 — 같은 곡선 꼴).
  final List<ResearchDef> defs;
  final int sporesPerFloor;
  final int sporesMilestone;
  final int sporeFloorCap;
  final int sporeCap;

  bool get enabled => defs.isNotEmpty;

  ResearchDef? byId(String id) {
    for (final d in defs) {
      if (d.id == id) return d;
    }
    return null;
  }

  /// 그 주에 처음 깬 층 [floor] 의 보스가 주는 포자([sporeBonus] = 포자 감각 연구 몫). 주 상한 밖이면 0.
  int sporesForFloor(int floor, {double sporeBonus = 0}) =>
      floor <= 0 || floor > sporeFloorCap
      ? 0
      : (sporesPerFloor * (1 + sporeBonus) + 1e-9).floor();

  factory AbyssLabConfig.fromJson(Map<String, dynamic> j) => AbyssLabConfig(
    defs: [
      for (final e in (j['research'] as List? ?? const []))
        ResearchDef.fromJson((e as Map).cast<String, dynamic>()),
    ],
    sporesPerFloor: (j['sporesPerFloor'] as num?)?.toInt() ?? 0,
    sporesMilestone: (j['sporesMilestone'] as num?)?.toInt() ?? 0,
    sporeFloorCap: (j['sporeFloorCap'] as num?)?.toInt() ?? 0,
    sporeCap: (j['sporeCap'] as num?)?.toInt() ?? 0,
  );
}

/// 심연 연구 레벨 → 효과(상한은 각 연구 Lv 최대가 곧 상한 — 따로 자르지 않는다).
ResearchEffects abyssResearchEffects(
  AbyssLabConfig c,
  Map<String, int> levels,
) {
  final sum = <ResearchEffect, double>{};
  for (final d in c.defs) {
    final lv = math.min(levels[d.id] ?? 0, d.maxLevel);
    if (lv <= 0) continue;
    var v = 0.0;
    for (var i = 1; i <= lv; i++) {
      v += d.perLevel * math.pow(d.effectGrowth, i - 1);
    }
    sum[d.effect] = (sum[d.effect] ?? 0) + v;
  }
  return ResearchEffects(sum);
}

/// 연구 레벨 합산 결과. 상한 있는 효과([ResearchEffect.cap])는 잘려 있다.
@immutable
class ResearchEffects {
  const ResearchEffects(this._v);
  static const ResearchEffects none = ResearchEffects({});
  final Map<ResearchEffect, double> _v;

  double of(ResearchEffect e) => _v[e] ?? 0;
}

/// [levels](연구 id → 완료 레벨)를 효과로 합친다. 같은 효과 여러 연구는 합.
/// 연구 시간 단축 합 — 연구 효율 연구 + (연구 패스면) [ResearchConfig.passTimeCut], [kResearchTimeCutMax] 로 자름.
/// 앱(시작 값·화면)과 서버(시간 예산)가 같은 함수를 쓴다(2026-10-25).
double researchTimeCut(
  ResearchConfig c,
  Map<String, int> levels, {
  bool pass = false,
  Map<String, String> doctrines = const {},
}) {
  final v =
      researchEffects(
        c,
        levels,
        doctrines: doctrines,
      ).of(ResearchEffect.researchTime) +
      (pass ? c.passTimeCut : 0);
  return v.clamp(0.0, kResearchTimeCutMax).toDouble();
}

///
/// [doctrines] = 켜진 교리(짝 id → 교리 id, 세이브 `rsD`) — 짝이 아직 안 열렸거나 모르는 교리는 건너뛴다.
/// 공명은 [levels] 만 보고 붙는다. 교리·공명 몫은 가지 구간 보너스를 받지 않는다.
ResearchEffects researchEffects(
  ResearchConfig c,
  Map<String, int> levels, {
  Map<String, String> doctrines = const {},
}) {
  final sum = <ResearchEffect, double>{};
  // 가지 구간 보너스(2026-11-14) — 가지마다 한 번 잰다.
  final bonus = {
    for (final b in ResearchBranch.values) b: c.branchBonusOf(b, levels).mult,
  };
  for (final d in c.defs) {
    final lv = levels[d.id] ?? 0;
    if (lv <= 0) continue;
    final m = d.effect.isDuelStat ? 0.0 : bonus[d.branch]!;
    sum[d.effect] = (sum[d.effect] ?? 0) + c.effectAt(d, lv) * (1 + m);
  }
  void add(Map<ResearchEffect, double> fx) {
    for (final e in fx.entries) {
      sum[e.key] = (sum[e.key] ?? 0) + e.value;
    }
  }

  for (final e in doctrines.entries) {
    final p = c.doctrinePair(e.key);
    final d = p?.side(e.value);
    if (p != null && d != null && p.unlocked(levels)) add(d.effects);
  }
  for (final r in c.resonances) {
    if (c.resonanceOn(r, levels)) add(r.effects);
  }
  for (final e in sum.keys.toList()) {
    final cap = e.cap;
    if (cap != null) sum[e] = sum[e]!.clamp(0.0, cap).toDouble();
  }
  return ResearchEffects(sum);
}
