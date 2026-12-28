import 'package:meta/meta.dart';

/// 요정 등급 5단계(docs/design_fairy.md §1.2).
///
/// 곤충 [Grade] 를 쓰지 않는 이유: 요정에는 **신화**가 있고(합성으로만 닿는다)
/// 곤충의 고급(uncommon)은 없다. 한 enum 에 섞으면 곤충 쪽 분기가 전부 신화를 알아야 한다.
enum FairyGrade {
  common('common'),
  rare('rare'),
  epic('epic'),
  legendary('legendary'),
  mythic('mythic');

  const FairyGrade(this.key);
  final String key;

  /// 한 등급 위. 신화면 null.
  FairyGrade? get next => index + 1 < values.length ? values[index + 1] : null;

  static FairyGrade fromKey(String key) => values.firstWhere(
    (e) => e.key == key,
    orElse: () => throw ArgumentError('Unknown FairyGrade key: $key'),
  );

  /// 모르는 키면 null — **세이브에서 온 키**용(구버전 앱이 새 등급에서 죽지 않게).
  static FairyGrade? fromKeyOrNull(String? key) {
    for (final e in values) {
      if (e.key == key) return e;
    }
    return null;
  }
}

/// 개체값 상한. 0~1 실수 대신 천분율 정수로 저장한다(세이브 크기 · 비교가 정확하다).
const int kFairyRollMax = 1000;

/// 세이브의 숫자 칸 — 숫자가 아니면(깨진·조작 세이브) [fallback]. 던지지 않는다.
int _int(Object? v, int fallback) => v is num ? v.toInt() : fallback;

int _roll(Object? v) => _int(v, 0).clamp(0, kFairyRollMax);

/// 요정 한 마리. 종류([kind])는 데이터(fairies.json) id 라 문자열이다 — 스킬과 같다.
///
/// [sub] = **부가 능력치**(능력치 키 하나). 종류마다 정해진 기본 능력치에 하나가 더 붙는다.
/// 같은 불꽃 요정이라도 부가가 치명 피해인지 보스 피해인지가 달라 **수집할 이유**가 된다
/// (design_fairy.md §1.2). 부가가 기본 능력치와 같으면 그 능력치가 두 겹이다.
///
/// [baseRoll]·[subRoll] = **개체값**(0~[kFairyRollMax]). 등급마다 능력치 범위(최소~최대)가 있고
/// 개체값이 그 안의 자리를 정한다 — 같은 등급·같은 종류라도 개체마다 세기가 다르다(뽑는 재미).
@immutable
class Fairy {
  const Fairy({
    required this.id,
    required this.kind,
    required this.grade,
    required this.sub,
    this.baseRoll = 0,
    this.subRoll = 0,
    this.level = 1,
    this.gauge = 0,
    this.bond = 0,
    this.name = '',
  });

  final String id;
  final String kind;
  final FairyGrade grade;
  final String sub;
  final int baseRoll;
  final int subRoll;
  final int level;

  /// 양분 게이지(2026-11-09 사장님 확정 — 곤충과 같은 먹이기, JSON `gg`) — 지금 등급 위로 **다음 등급까지 모은 양분**.
  /// 같은 종류 요정을 먹이면 찬다(core_run `FairyConfig.feed`, 낮은 등급일수록 적다). 0 이면 싣지 않는다.
  final int gauge;

  /// 유대(2026-12-28 사장님 확정, JSON `bd`) — 같이 사냥한 **분**. 대사·몸짓·이름만 열고 힘은 주지 않는다.
  final int bond;

  /// 끝까지 친해지면 지어 주는 이름(JSON `nm`, 비면 없음). 내 화면에만 보인다.
  final String name;

  /// 개체값 두 개의 평균(0~1) — 화면의 "품질" 표시·정렬용.
  double get quality => (baseRoll + subRoll) / (2 * kFairyRollMax);

  Fairy copyWith({
    int? level,
    FairyGrade? grade,
    String? sub,
    int? baseRoll,
    int? subRoll,
    int? gauge,
    int? bond,
    String? name,
  }) => Fairy(
    id: id,
    kind: kind,
    grade: grade ?? this.grade,
    sub: sub ?? this.sub,
    baseRoll: baseRoll ?? this.baseRoll,
    subRoll: subRoll ?? this.subRoll,
    level: level ?? this.level,
    gauge: gauge ?? this.gauge,
    bond: bond ?? this.bond,
    name: name ?? this.name,
  );

  /// 세이브 크기 방어선(§2.1) — 키를 한 글자로 둔다.
  Map<String, dynamic> toJson() => {
    'i': id,
    'k': kind,
    'g': grade.key,
    'b': sub,
    'r': baseRoll,
    'u': subRoll,
    'l': level,
    if (gauge > 0) 'gg': gauge,
    if (bond > 0) 'bd': bond,
    if (name.isNotEmpty) 'nm': name,
  };

  /// 모르는 등급·깨진 칸이면 null(건너뛴다 — 던지지 않는다).
  static Fairy? fromJson(Map<String, dynamic> json) {
    final g = FairyGrade.fromKeyOrNull(json['g'] as String?);
    final id = json['i'];
    final kind = json['k'];
    final sub = json['b'];
    if (g == null || id is! String || kind is! String || sub is! String) {
      return null;
    }
    return Fairy(
      id: id,
      kind: kind,
      grade: g,
      sub: sub,
      baseRoll: _roll(json['r']),
      subRoll: _roll(json['u']),
      level: _int(json['l'], 1).clamp(1, 999),
      gauge: _int(json['gg'], 0).clamp(0, 1 << 30),
      bond: _int(json['bd'], 0).clamp(0, 1 << 20),
      name: fairyNameOf(json['nm']),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Fairy &&
      other.id == id &&
      other.kind == kind &&
      other.grade == grade &&
      other.sub == sub &&
      other.baseRoll == baseRoll &&
      other.subRoll == subRoll &&
      other.level == level &&
      other.gauge == gauge &&
      other.bond == bond &&
      other.name == name;

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    grade,
    sub,
    baseRoll,
    subRoll,
    level,
    gauge,
    bond,
    name,
  );
}

/// 요정 이름 최대 글자 수 — 세이브 크기 방어를 겸한다(앱·서버가 읽을 때 같은 함수로 자른다).
const int kFairyNameMax = 10;

/// 이름 정리 — 줄바꿈·앞뒤 빈칸을 빼고 [kFairyNameMax] 글자로 자른다. 글자가 아니면 빈 이름.
String fairyNameOf(Object? raw) {
  if (raw is! String) return '';
  final t = raw.replaceAll(RegExp(r'[\x00-\x1F\x7F]'), ' ').trim();
  return String.fromCharCodes(t.runes.take(kFairyNameMax)).trim();
}

/// 숲으로 심부름을 떠난 요정들(2026-12-28 사장님 확정, JSON `w`). 한 번에 한 팀.
@immutable
class FairyErrand {
  const FairyErrand({
    required this.id,
    required this.fairyIds,
    required this.endsAt,
  });

  /// 심부름 종류(fairies.json → errands 의 id).
  final String id;
  final List<String> fairyIds;
  final DateTime endsAt;

  Map<String, dynamic> toJson() => {
    'i': id,
    'f': fairyIds,
    't': endsAt.toUtc().millisecondsSinceEpoch,
  };

  static FairyErrand? fromJson(Map<String, dynamic> json) {
    final id = json['i'];
    final f = json['f'];
    final t = json['t'];
    if (id is! String || f is! List || t is! num) return null;
    return FairyErrand(
      id: id,
      fairyIds: [
        for (final x in f.take(10))
          if (x is String) x,
      ],
      endsAt: DateTime.fromMillisecondsSinceEpoch(t.toInt(), isUtc: true),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FairyErrand &&
      other.id == id &&
      other.endsAt == endsAt &&
      _listEq(other.fairyIds, fairyIds);

  @override
  int get hashCode => Object.hash(id, endsAt, Object.hashAll(fairyIds));
}

/// 요정 알. **등급은 얻을 때 정해져 있고, 종류·부가 능력치는 둥지에 넣을 때** 정해진다
/// (속성석으로 원하는 부가 능력치의 확률을 올린다 — design_fairy.md §1.5).
@immutable
class FairyEgg {
  const FairyEgg({required this.id, required this.grade});

  final String id;
  final FairyGrade grade;

  Map<String, dynamic> toJson() => {'i': id, 'g': grade.key};

  static FairyEgg? fromJson(Map<String, dynamic> json) {
    final g = FairyGrade.fromKeyOrNull(json['g'] as String?);
    final id = json['i'];
    if (g == null || id is! String) return null;
    return FairyEgg(id: id, grade: g);
  }

  @override
  bool operator ==(Object other) =>
      other is FairyEgg && other.id == id && other.grade == grade;

  @override
  int get hashCode => Object.hash(id, grade);
}

/// 둥지에서 부화 중인 알 한 개(둥지는 1칸).
///
/// 종류·부가 능력치는 **넣는 순간 굴려서 적어 둔다**. 꺼낼 때 굴리면 앱을 껐다 켜며
/// 원하는 결과가 나올 때까지 다시 굴릴 수 있다.
@immutable
class FairyNest {
  const FairyNest({
    required this.eggId,
    required this.grade,
    required this.kind,
    required this.sub,
    required this.baseRoll,
    required this.subRoll,
    required this.endsAt,
  });

  final String eggId;
  final FairyGrade grade;
  final String kind;
  final String sub;
  final int baseRoll;
  final int subRoll;
  final DateTime endsAt;

  FairyNest copyWith({DateTime? endsAt}) => FairyNest(
    eggId: eggId,
    grade: grade,
    kind: kind,
    sub: sub,
    baseRoll: baseRoll,
    subRoll: subRoll,
    endsAt: endsAt ?? this.endsAt,
  );

  Map<String, dynamic> toJson() => {
    'i': eggId,
    'g': grade.key,
    'k': kind,
    'b': sub,
    'r': baseRoll,
    'u': subRoll,
    't': endsAt.toUtc().millisecondsSinceEpoch,
  };

  static FairyNest? fromJson(Map<String, dynamic> json) {
    final g = FairyGrade.fromKeyOrNull(json['g'] as String?);
    final id = json['i'];
    final kind = json['k'];
    final sub = json['b'];
    final t = json['t'];
    if (g == null ||
        id is! String ||
        kind is! String ||
        sub is! String ||
        t is! num) {
      return null;
    }
    return FairyNest(
      eggId: id,
      grade: g,
      kind: kind,
      sub: sub,
      baseRoll: _roll(json['r']),
      subRoll: _roll(json['u']),
      endsAt: DateTime.fromMillisecondsSinceEpoch(t.toInt(), isUtc: true),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FairyNest &&
      other.eggId == eggId &&
      other.grade == grade &&
      other.kind == kind &&
      other.sub == sub &&
      other.baseRoll == baseRoll &&
      other.subRoll == subRoll &&
      other.endsAt == endsAt;

  @override
  int get hashCode =>
      Object.hash(eggId, grade, kind, sub, baseRoll, subRoll, endsAt);
}

/// 요정 시스템 전체 상태. 세이브에는 **이 객체 하나**로 들어간다 —
/// 필드를 SaveGame 에 흩어 놓으면 구버전 호환 목록(`_fieldsSinceFeat`)이 여러 줄이 된다.
@immutable
/// 재굴림 대기 결과(2026-10-04, 1.0.16 — design_fairy.md 조정안 C).
///
/// 서버가 굴려 여기 적어 두고, 유저가 **새 값을 쓸지 원래 값을 지킬지** 고르면 지운다. 결과를 세이브에
/// 먼저 적는 이유 = 고르기 전에 앱을 껐다 켜서 공짜로 다시 굴리지 못하게.
@immutable
class FairyReroll {
  const FairyReroll({
    required this.fairyId,
    required this.sub,
    required this.baseRoll,
    required this.subRoll,
  });

  final String fairyId;
  final String sub;
  final int baseRoll;
  final int subRoll;

  /// 개체값 두 개의 평균(0~1) — [Fairy.quality] 와 같은 식.
  double get quality => (baseRoll + subRoll) / (2 * kFairyRollMax);

  Map<String, dynamic> toJson() => {
    'i': fairyId,
    'b': sub,
    'r': baseRoll,
    'u': subRoll,
  };

  static FairyReroll? fromJson(Map<String, dynamic> json) {
    final id = json['i'];
    final sub = json['b'];
    if (id is! String || sub is! String) return null;
    return FairyReroll(
      fairyId: id,
      sub: sub,
      baseRoll: _roll(json['r']),
      subRoll: _roll(json['u']),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FairyReroll &&
      other.fairyId == fairyId &&
      other.sub == sub &&
      other.baseRoll == baseRoll &&
      other.subRoll == subRoll;

  @override
  int get hashCode => Object.hash(fairyId, sub, baseRoll, subRoll);
}

class FairyState {
  const FairyState({
    this.fairies = const [],
    this.eggs = const [],
    this.nest,
    this.companionId,
    this.dust = 0,
    this.stones = const {},
    this.accelerators = const {},
    this.dex = const {},
    this.gachaPity = 0,
    this.seq = 0,
    this.dexClaimed = 0,
    this.exchangeDay = '',
    this.exchangedDust = 0,
    this.reroll,
    this.rerollDay = '',
    this.rerollCount = 0,
    this.autoReleaseUpTo,
    this.boxExtra = 0,
    this.helperId,
    this.errand,
    this.wishKind,
    this.nextEggId,
    this.nextStone,
    this.nestManual = false,
    this.castManual = false,
  });

  static const FairyState empty = FairyState();

  /// 재굴림 대기 결과(고르기 전). ⚠️ 서버만 쓴다 — 업로드는 저장본 값으로 덮인다.
  final FairyReroll? reroll;

  /// 재굴림 하루 상한용 — 날짜 키(KST)와 그날 쓴 횟수. 서버가 세고, 업로드로 줄일 수 없다.
  final String rerollDay;
  final int rerollCount;

  /// 알 자동 분해(2026-10-06 사장님) — 새로 얻는 알 중 **이 등급 이하**는 요정함에 넣지 않고 바로 가루로.
  /// null = 끔. 영웅까지만 고를 수 있다([kFairyAutoReleaseMax]) — 전설 알이 조용히 사라지면 클레임이다.
  final FairyGrade? autoReleaseUpTo;

  /// 젤리로 늘린 요정함 칸(2026-10-08 사장님 확정 — 채집함 확장과 같은 규칙). 기기가 들고, 상한은
  /// 앱 로드·서버 업로드의 정리(`enforceFairyRules`)가 설정 최대치로 자른다.
  final int boxExtra;

  // ── 2026-12-28(feat 32) — 구버전 앱이 모르고 떨구면 서버가 저장본으로 되돌린다(`kFairyKeysSinceFeat32`).

  /// 도우미 요정(JSON `h`) — 능력치 없이 스킬만 약하게 쓰는 둘째 자리.
  final String? helperId;

  /// 심부름 중인 팀(JSON `w`). 없으면 null.
  final FairyErrand? errand;

  /// 찾는 요정 종류(JSON `wk`) — 둥지에 알을 넣을 때 이 종류가 더 자주 정해진다.
  final String? wishKind;

  /// 다음에 넣을 알·속성석 예약(JSON `nx`·`ns`).
  final String? nextEggId;
  final String? nextStone;

  /// 다음 알 이어 깨기를 껐나(JSON `mn`) · 스킬을 직접 눌러서만 쓰나(JSON `mc`).
  final bool nestManual;
  final bool castManual;

  final List<Fairy> fairies;
  final List<FairyEgg> eggs;

  /// 둥지(1칸). 비었으면 null.
  final FairyNest? nest;

  /// 캐릭터 옆을 나는 동행 요정 id.
  final String? companionId;

  /// 요정 가루 — 레벨업 재료. `MaterialKind` 가 아니다(구버전 앱이 모르는 재료 키에서 죽었다).
  final int dust;

  /// 속성석 — 부가 능력치 키 → 개수.
  final Map<String, int> stones;

  /// 가속기 — 가속기 id → 개수.
  final Map<String, int> accelerators;

  /// 도감 — [dexKey](`종류:등급`)와 [dexSubKey](`종류+부가`) 두 모양의 키.
  final Set<String> dex;

  /// 뽑기 천장 카운터.
  final int gachaPity;

  /// 받은 도감 마일스톤 수(앞에서부터 차례로 받는다 — `FairyConfig.dexMilestones`).
  final int dexClaimed;

  /// 상점 교환소(젤리 → 가루) 하루 상한용 — 마지막으로 교환한 날(기기 날짜 키)과 그날 받은 가루.
  /// 알 뽑기·스킬 소탕과 같은 수준의 기기 날짜다(시계 조작에 약하다 — 서버는 업로드당 상한으로 덮는다).
  final String exchangeDay;
  final int exchangedDust;

  /// 새 요정·알 id 를 만드는 순번. 무작위 id 는 결정론(§5)을 깨고, 시각은 겹친다.
  final int seq;

  /// 요정함 사용 칸 = 요정 + 알 + 둥지 속 알.
  int get boxUsed => fairies.length + eggs.length + (nest == null ? 0 : 1);

  Fairy? fairyById(String id) {
    for (final f in fairies) {
      if (f.id == id) return f;
    }
    return null;
  }

  Fairy? get companion => companionId == null ? null : fairyById(companionId!);
  Fairy? get helper => helperId == null ? null : fairyById(helperId!);

  /// 맡은 일이 있는 요정(동행·도우미·심부름) — 먹이·분해·정리에서 사라지면 안 된다.
  bool isBusy(String id) =>
      id == companionId ||
      id == helperId ||
      (errand?.fairyIds.contains(id) ?? false);

  static String dexKey(String kind, FairyGrade grade) => '$kind:${grade.key}';

  /// 도감의 **부가 능력치 축** — 종류마다 어떤 부가를 모아 봤나.
  static String dexSubKey(String kind, String sub) => '$kind+$sub';

  FairyState copyWith({
    List<Fairy>? fairies,
    List<FairyEgg>? eggs,
    FairyNest? nest,
    bool clearNest = false,
    String? companionId,
    bool clearCompanion = false,
    int? dust,
    Map<String, int>? stones,
    Map<String, int>? accelerators,
    Set<String>? dex,
    int? gachaPity,
    int? seq,
    int? dexClaimed,
    String? exchangeDay,
    int? exchangedDust,
    FairyReroll? reroll,
    bool clearReroll = false,
    String? rerollDay,
    int? rerollCount,
    FairyGrade? autoReleaseUpTo,
    bool clearAutoRelease = false,
    int? boxExtra,
    String? helperId,
    bool clearHelper = false,
    FairyErrand? errand,
    bool clearErrand = false,
    String? wishKind,
    bool clearWish = false,
    String? nextEggId,
    String? nextStone,
    bool clearNext = false,
    bool? nestManual,
    bool? castManual,
  }) => FairyState(
    fairies: fairies ?? this.fairies,
    eggs: eggs ?? this.eggs,
    nest: clearNest ? null : (nest ?? this.nest),
    companionId: clearCompanion ? null : (companionId ?? this.companionId),
    dust: dust ?? this.dust,
    stones: stones ?? this.stones,
    accelerators: accelerators ?? this.accelerators,
    dex: dex ?? this.dex,
    gachaPity: gachaPity ?? this.gachaPity,
    seq: seq ?? this.seq,
    dexClaimed: dexClaimed ?? this.dexClaimed,
    exchangeDay: exchangeDay ?? this.exchangeDay,
    exchangedDust: exchangedDust ?? this.exchangedDust,
    reroll: clearReroll ? null : (reroll ?? this.reroll),
    rerollDay: rerollDay ?? this.rerollDay,
    rerollCount: rerollCount ?? this.rerollCount,
    autoReleaseUpTo: clearAutoRelease
        ? null
        : (autoReleaseUpTo ?? this.autoReleaseUpTo),
    boxExtra: boxExtra ?? this.boxExtra,
    helperId: clearHelper ? null : (helperId ?? this.helperId),
    errand: clearErrand ? null : (errand ?? this.errand),
    wishKind: clearWish ? null : (wishKind ?? this.wishKind),
    nextEggId: clearNext ? null : (nextEggId ?? this.nextEggId),
    nextStone: clearNext ? null : (nextStone ?? this.nextStone),
    nestManual: nestManual ?? this.nestManual,
    castManual: castManual ?? this.castManual,
  );

  /// 기본값인 칸은 적지 않는다(세이브 크기).
  Map<String, dynamic> toJson() => {
    if (fairies.isNotEmpty) 'f': [for (final f in fairies) f.toJson()],
    if (eggs.isNotEmpty) 'e': [for (final e in eggs) e.toJson()],
    if (nest != null) 'n': nest!.toJson(),
    if (companionId != null) 'c': companionId,
    if (dust != 0) 'd': dust,
    if (stones.isNotEmpty) 's': stones,
    if (accelerators.isNotEmpty) 'a': accelerators,
    if (dex.isNotEmpty) 'x': dex.toList()..sort(),
    if (gachaPity != 0) 'p': gachaPity,
    if (seq != 0) 'q': seq,
    if (dexClaimed != 0) 'm': dexClaimed,
    if (exchangeDay.isNotEmpty) 'xd': exchangeDay,
    if (exchangedDust != 0) 'xn': exchangedDust,
    if (reroll != null) 'rp': reroll!.toJson(),
    if (rerollDay.isNotEmpty) 'rd': rerollDay,
    if (rerollCount != 0) 'rn': rerollCount,
    if (autoReleaseUpTo != null) 'ar': autoReleaseUpTo!.key,
    if (boxExtra != 0) 'bx': boxExtra,
    if (helperId != null) 'h': helperId,
    if (errand != null) 'w': errand!.toJson(),
    if (wishKind != null) 'wk': wishKind,
    if (nextEggId != null) 'nx': nextEggId,
    if (nextStone != null) 'ns': nextStone,
    if (nestManual) 'mn': true,
    if (castManual) 'mc': true,
  };

  /// 깨진 칸은 건너뛴다 — 세이브 파서는 던지지 않는다(구버전·조작 세이브 방어).
  factory FairyState.fromJson(Map<String, dynamic>? json) {
    if (json == null) return empty;
    List<T> list<T>(Object? raw, T? Function(Map<String, dynamic>) parse) => [
      if (raw is List)
        for (final e in raw)
          if (e is Map) ?parse(Map<String, dynamic>.from(e)),
    ];
    Map<String, int> counts(Object? raw) => {
      if (raw is Map)
        for (final e in raw.entries)
          if (e.key is String && e.value is num && (e.value as num) > 0)
            e.key as String: (e.value as num).toInt(),
    };
    final fairies = list(json['f'], Fairy.fromJson);
    final nestRaw = json['n'];
    final companion = json['c'] is String ? json['c'] as String : null;
    String? str(String k) => json[k] is String ? json[k] as String : null;
    final helper = str('h');
    return FairyState(
      fairies: fairies,
      eggs: list(json['e'], FairyEgg.fromJson),
      nest: nestRaw is Map
          ? FairyNest.fromJson(Map<String, dynamic>.from(nestRaw))
          : null,
      // 없는 요정을 가리키는 동행은 버린다.
      companionId: fairies.any((f) => f.id == companion) ? companion : null,
      dust: _int(json['d'], 0).clamp(0, 1 << 52),
      stones: counts(json['s']),
      accelerators: counts(json['a']),
      dex: {
        if (json['x'] is List)
          for (final k in json['x'] as List)
            if (k is String) k,
      },
      gachaPity: _int(json['p'], 0).clamp(0, 1 << 20),
      seq: _int(json['q'], 0).clamp(0, 1 << 52),
      dexClaimed: _int(json['m'], 0).clamp(0, 1000),
      exchangeDay: json['xd'] is String ? json['xd'] as String : '',
      exchangedDust: _int(json['xn'], 0).clamp(0, 1 << 30),
      reroll: json['rp'] is Map
          ? FairyReroll.fromJson(Map<String, dynamic>.from(json['rp'] as Map))
          : null,
      rerollDay: json['rd'] is String ? json['rd'] as String : '',
      rerollCount: _int(json['rn'], 0).clamp(0, 1000),
      autoReleaseUpTo: _autoReleaseGrade(json['ar']),
      boxExtra: json['bx'] is num && (json['bx'] as num) > 0
          ? (json['bx'] as num).toInt()
          : 0,
      helperId: helper != companion && fairies.any((f) => f.id == helper)
          ? helper
          : null,
      errand: json['w'] is Map
          ? FairyErrand.fromJson(Map<String, dynamic>.from(json['w'] as Map))
          : null,
      wishKind: str('wk'),
      nextEggId: str('nx'),
      nextStone: str('ns'),
      nestManual: json['mn'] == true,
      castManual: json['mc'] == true,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FairyState &&
      _listEq(other.fairies, fairies) &&
      _listEq(other.eggs, eggs) &&
      other.nest == nest &&
      other.companionId == companionId &&
      other.dust == dust &&
      _mapEq(other.stones, stones) &&
      _mapEq(other.accelerators, accelerators) &&
      other.dex.length == dex.length &&
      other.dex.containsAll(dex) &&
      other.gachaPity == gachaPity &&
      other.seq == seq &&
      other.dexClaimed == dexClaimed &&
      other.exchangeDay == exchangeDay &&
      other.exchangedDust == exchangedDust &&
      other.reroll == reroll &&
      other.rerollDay == rerollDay &&
      other.rerollCount == rerollCount &&
      other.autoReleaseUpTo == autoReleaseUpTo &&
      other.boxExtra == boxExtra &&
      other.helperId == helperId &&
      other.errand == errand &&
      other.wishKind == wishKind &&
      other.nextEggId == nextEggId &&
      other.nextStone == nextStone &&
      other.nestManual == nestManual &&
      other.castManual == castManual;

  @override
  int get hashCode => Object.hashAll([
    Object.hashAll(fairies),
    Object.hashAll(eggs),
    nest,
    companionId,
    dust,
    gachaPity,
    seq,
    dexClaimed,
    exchangeDay,
    exchangedDust,
    reroll,
    rerollDay,
    rerollCount,
    autoReleaseUpTo,
    boxExtra,
    helperId,
    errand,
    wishKind,
    nextEggId,
    nextStone,
    nestManual,
    castManual,
  ]);
}

/// feat 32(2026-12-28)에 생긴 요정 상태 칸 · 요정마다의 칸 — 모르는 앱이 떨구면 서버가 저장본 값으로 되돌린다.
const kFairyKeysSinceFeat32 = ['h', 'w', 'wk', 'nx', 'ns', 'mn', 'mc'];
const kFairyUnitKeysSinceFeat32 = ['bd', 'nm'];

/// 알 자동 분해로 고를 수 있는 가장 높은 등급.
const FairyGrade kFairyAutoReleaseMax = FairyGrade.epic;

/// 세이브의 자동 분해 등급 — 모르는 키·상한 위(조작)는 끔으로 읽는다.
FairyGrade? _autoReleaseGrade(Object? raw) {
  final g = FairyGrade.fromKeyOrNull(raw is String ? raw : null);
  return g == null || g.index > kFairyAutoReleaseMax.index ? null : g;
}

bool _listEq<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

bool _mapEq(Map<String, int> a, Map<String, int> b) {
  if (a.length != b.length) return false;
  for (final e in a.entries) {
    if (b[e.key] != e.value) return false;
  }
  return true;
}
