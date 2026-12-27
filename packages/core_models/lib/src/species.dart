import 'package:meta/meta.dart';

import 'enums.dart';
import 'individual_bug.dart';
import 'localized_text.dart';
import 'stats.dart';

/// 종 고유 패시브 (§2.1) — **그 종을 애완펫으로 장착했을 때** 캐릭터 능력치에 붙는다.
///
/// 왜 필요한가: 20종이 등급·기본스탯·주특기 말고는 구분이 없어서, 플레이어의
/// 목표가 "장수풍뎅이를 갖고 싶다"가 아니라 "전설을 갖고 싶다"가 됐다.
/// 종 20개가 사실상 **등급 5개**로 압축돼 있던 셈이다.
///
/// [statKey] 는 `UpgradeKind.key`(예: 'bossDamage')다. **문자열인 이유**:
/// `UpgradeKind` 는 core_run 에 있고 core_models 는 그걸 모른다(의존 방향).
/// 오타는 로딩이 아니라 테스트(`species.json 패시브 키 유효성`)에서 잡는다.
@immutable
class SpeciesPassive {
  const SpeciesPassive({required this.statKey, required this.value});

  /// 붙일 능력치(`UpgradeKind.key`).
  final String statKey;

  /// 가산치. 배율 스탯이면 0.15 = +15%, 확률 스탯이면 0.05 = +5%p.
  final double value;

  factory SpeciesPassive.fromJson(Map<String, dynamic> json) => SpeciesPassive(
    statKey: json['stat'] as String,
    value: (json['value'] as num).toDouble(),
  );

  Map<String, dynamic> toJson() => {'stat': statKey, 'value': value};
}

/// 변태 방식(2026-10-12 사장님 확정). 불완전변태(사마귀·메뚜기류·물장군)는 번데기 없이 탈피로 자라서
/// 단계 이름만 **알 → 약충 → 탈피 중 → 성충** 으로 보여 준다(생애주기 규칙·시간은 같다).
enum Metamorphosis {
  complete('complete'),
  incomplete('incomplete');

  const Metamorphosis(this.key);
  final String key;

  /// 모르는 값·없음은 완전변태.
  static Metamorphosis fromKey(String? key) =>
      key == 'incomplete' ? incomplete : complete;
}

/// 종(Species) 정의. **밸런스 데이터**이므로 실제 값은 assets/data/species.json 에서 로드한다.
/// 이 클래스는 그 JSON 한 항목을 담는 불변 모델이다 (§2.1).
@immutable
class Species {
  const Species({
    required this.id,
    required this.name,
    required this.grade,
    required this.specialty,
    required this.baseStats,
    required this.sizeMinMm,
    required this.sizeMaxMm,
    this.femaleSizeMinMm,
    this.femaleSizeMaxMm,
    this.imageAsset,
    this.desc,
    this.passive,
    this.availableFrom,
    this.availableUntil,
    this.gradeScale = 1,
    this.wildFromTier = 0,
    this.metamorphosis = Metamorphosis.complete,
    this.duelRole,
  });

  /// 안정적 식별자 (예: 'stag_beetle_common').
  final String id;

  /// 다국어 종 이름.
  final LocalizedText name;

  /// 등급 (일반~전설).
  final Grade grade;

  /// 주특기 (치기/집기/던지기).
  final Specialty specialty;

  /// 기준 스탯 (사이즈 배율 1.0 기준).
  final Stats baseStats;

  /// 사이즈 범위(mm).
  final double sizeMinMm;
  final double sizeMaxMm;

  /// 암컷 사이즈 범위(mm, 2026-10-24 §12 암수). 둘 다 있어야 유효 — 없으면 암컷도 수컷 범위를 쓴다.
  final double? femaleSizeMinMm;
  final double? femaleSizeMaxMm;

  /// 성별에 맞는 사이즈 범위. 암컷이고 암컷 범위가 있으면 그것, 아니면 수컷 범위.
  ({double min, double max}) sizeRangeFor(Sex sex) =>
      sex == Sex.female && femaleSizeMinMm != null && femaleSizeMaxMm != null
      ? (min: femaleSizeMinMm!, max: femaleSizeMaxMm!)
      : (min: sizeMinMm, max: sizeMaxMm);

  /// 같은 성별 범위 안의 위치(0~1). 퇴화 범위(max ≤ min)면 0.5.
  double sizeFracOf(IndividualBug bug) {
    final r = sizeRangeFor(bug.sex);
    if (r.max <= r.min) return 0.5;
    return ((bug.sizeMm - r.min) / (r.max - r.min)).clamp(0.0, 1.0).toDouble();
  }

  /// 성별 범위 안 위치 [frac] 에 해당하는 크기(mm).
  double sizeForFrac(Sex sex, double frac) {
    final r = sizeRangeFor(sex);
    return r.min + frac.clamp(0.0, 1.0) * (r.max - r.min);
  }

  /// 수컷 범위로 환산한 크기 — 결투 무게·짝짓기 평균이 쓴다.
  double maleEquivalentMm(IndividualBug bug) =>
      sizeForFrac(Sex.male, sizeFracOf(bug));

  /// 수컷 범위로 굴린 크기를 [sex] 의 범위로 옮긴다(난수 없음 — 롤 순서 불변).
  double remapFromMale(double maleMm, Sex sex) {
    if (sex == Sex.male) return maleMm;
    if (sizeMaxMm <= sizeMinMm) return sizeForFrac(sex, 0.5);
    return sizeForFrac(sex, (maleMm - sizeMinMm) / (sizeMaxMm - sizeMinMm));
  }

  /// 종 일러스트 파일명 (예: 'stag_dorcus.webp'). 없으면 UI 가 플레이스홀더로 폴백.
  final String? imageAsset;

  /// 다국어 종 설명(도감/상세 팝업용). 없으면 null.
  final LocalizedText? desc;

  /// 종 고유 패시브. 장착 시 캐릭터 능력치에 붙는다. 없으면 null.
  final SpeciesPassive? passive;

  /// 한정 출현 기간(§2.1, 2026-08-31) — 라이브옵스용. 없으면 상시.
  ///
  /// 기간이 지나도 **종 정의는 남는다** — 이미 잡은 개체·도감·합성이
  /// 계속 동작해야 한다. 기간은 오직 **드롭 풀**([availableAt])만 거른다.
  final DateTime? availableFrom;
  final DateTime? availableUntil;

  /// 개체 등급 개편(2026-10-11)의 **종 능력치 배율**(체력·공격·방어) — 같은 등급이면 종끼리 비슷하게
  /// 싸우도록 리그전으로 맞춘 값(`server/tool/grade_duel_sim.dart --league --fit`). 개체 등급이 켜졌을 때만 쓴다.
  final double gradeScale;

  /// 가 본 최고 난이도가 이 값 이상이어야 야생에 나온다(0 = 처음부터 · 1 = 보통). 알 뽑기는 상관없다.
  final int wildFromTier;

  /// 결투 팀 역할(1.0.21 D3) — 3마리 결투에서 팀 전체에 주는 오라 능력치. 없거나 모르는 값이면 null(오라 없음).
  final DuelRole? duelRole;

  /// 변태 방식 — 단계 이름 표시에만 쓴다(JSON `metamorphosis`, 없으면 완전변태).
  final Metamorphosis metamorphosis;

  /// 불완전변태(번데기 없음)인가.
  bool get isIncompleteMetamorphosis =>
      metamorphosis == Metamorphosis.incomplete;

  /// 이 시각에 드롭 풀에 들어가는가.
  bool availableAt(DateTime now) =>
      (availableFrom == null || !now.isBefore(availableFrom!)) &&
      (availableUntil == null || now.isBefore(availableUntil!));

  factory Species.fromJson(Map<String, dynamic> json) {
    // 암컷 범위는 둘 다 있어야 유효 — 하나만 있으면 둘 다 없는 것으로 본다.
    final fMin = (json['femaleSizeMinMm'] as num?)?.toDouble();
    final fMax = (json['femaleSizeMaxMm'] as num?)?.toDouble();
    final hasFemale = fMin != null && fMax != null;
    return Species(
      id: json['id'] as String,
      name: LocalizedText.fromJson(json['name'] as Map<String, dynamic>),
      grade: Grade.fromKey(json['grade'] as String),
      specialty: Specialty.fromKey(json['specialty'] as String),
      baseStats: Stats.fromJson(json['baseStats'] as Map<String, dynamic>),
      sizeMinMm: (json['sizeMinMm'] as num).toDouble(),
      sizeMaxMm: (json['sizeMaxMm'] as num).toDouble(),
      femaleSizeMinMm: hasFemale ? fMin : null,
      femaleSizeMaxMm: hasFemale ? fMax : null,
      imageAsset: json['image'] as String?,
      desc: json['desc'] == null
          ? null
          : LocalizedText.fromJson(json['desc'] as Map<String, dynamic>),
      passive: json['passive'] == null
          ? null
          : SpeciesPassive.fromJson(json['passive'] as Map<String, dynamic>),
      availableFrom: json['from'] == null
          ? null
          : DateTime.parse(json['from'] as String).toUtc(),
      availableUntil: json['until'] == null
          ? null
          : DateTime.parse(json['until'] as String).toUtc(),
      gradeScale: (json['gradeScale'] as num?)?.toDouble() ?? 1,
      wildFromTier: (json['wildFromTier'] as num?)?.toInt() ?? 0,
      metamorphosis: Metamorphosis.fromKey(json['metamorphosis'] as String?),
      duelRole: DuelRole.fromKeyOrNull(json['duelRole'] as String?),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name.toJson(),
    'grade': grade.key,
    'specialty': specialty.key,
    'baseStats': baseStats.toJson(),
    'sizeMinMm': sizeMinMm,
    'sizeMaxMm': sizeMaxMm,
    if (femaleSizeMinMm != null && femaleSizeMaxMm != null) ...{
      'femaleSizeMinMm': femaleSizeMinMm,
      'femaleSizeMaxMm': femaleSizeMaxMm,
    },
    if (imageAsset != null) 'image': imageAsset,
    if (desc != null) 'desc': desc!.toJson(),
    if (passive != null) 'passive': passive!.toJson(),
    if (availableFrom != null) 'from': availableFrom!.toIso8601String(),
    if (availableUntil != null) 'until': availableUntil!.toIso8601String(),
    if (metamorphosis != Metamorphosis.complete)
      'metamorphosis': metamorphosis.key,
    if (wildFromTier > 0) 'wildFromTier': wildFromTier,
    if (duelRole != null) 'duelRole': duelRole!.key,
  };

  @override
  bool operator ==(Object other) => other is Species && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Species($id, ${grade.key}, ${specialty.key})';
}
