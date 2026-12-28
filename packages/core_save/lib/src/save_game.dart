import 'dart:math' as math;
import 'dart:math';

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:meta/meta.dart';

import 'gift_mail.dart';
import 'skill_extras.dart';
import 'train_points.dart';
import 'training_progress.dart';

/// 현재 세이브 스키마 버전. SaveGame.toJson 이 이 값을 기록하고,
/// 로드 시 이 값보다 낮으면 마이그레이션이 실행된다 (see data/save_migrations.dart).
const int kSaveSchemaVersion = 18;

/// 이 세이브를 **쓴 앱이 아는 필드 묶음**의 수준 — `toJson` 이 늘 `feat` 로 적는다.
///
/// 스키마 버전과 다르다: 필드를 더해도 마이그레이션이 필요 없으면 스키마를 올리지 않는데,
/// 그러면 서버가 "구버전 앱이 새 필드를 몰라서 안 보냈다"와 "새 앱이 값을 비웠다"를
/// 구분할 수 없다(기본값이면 키를 생략하므로). 1.0.13 앱이 한 번만 올려도 훈련소 기록·
/// 이번 주 심연 층이 지워졌다(2026-09-30 점검). 서버는 이 값이 낮은 업로드에서
/// 그 뒤에 생긴 필드를 저장본 값으로 지킨다(`GameActions.mergeSave`).
/// 새 필드를 더하면 이 값을 올리고 서버의 목록에 추가한다.
/// 20(2026-10-09): 장비 옵션 `evade`(회피) — 필드가 아니라 **옵션 키**라 서버가 장비 단위로 되돌린다.
/// 21(2026-10-10): 장비 v2 — 장비 `st`(별)·`sx`(별 재료)·`su`(별 강화 끝)·옵션 `p`(정성). 장비 안의 키라 서버가 장비 단위로 되돌린다.
/// 22(2026-10-10): 공방 초월 `forgeTranscend`.
/// 23(2026-10-10): 프로필 그림 `avatar`.
/// 24(2026-10-11): 개체 등급 — `essence`·`potions`·`potionBuyDay`·`potionBuyN`·`gLp`(전설 천장) · 곤충 `rl`(롤)·`gc`(뽑기 출신)·
///    `ng`(켜진 뒤 생김)·`ls`(옛 합성 단계). 1.0.20 출시 전에 더한 키라 같은 수준에 묶는다(24·25 를 쓴 앱이 아직 없다).
/// 25(2026-10-12): 공방 초월 시간 — 진행 중 초월 끝 시각 `ftAt`.
/// 26(2026-10-14): 별 재료 이월 — 장비 `sx` 가 이번 별 몫이 아니라 만렙까지 남은 합까지(구버전은 불러올 때 이번 몫으로 자른다 →
///    서버가 같은 장비·같은 별이면 저장본과 큰 쪽을 지킨다, `_keepStarCarry`).
/// 27(2026-10-16, 1.0.22): 곤충 희귀도 — 곤충 `ry` · 짝짓기 슬롯 `mr`(어미 희귀도, 표시 전용).
///    `ry` 는 버전과 상관없이 서버가 같은 id 면 저장본 값으로 지킨다(`guardGradeBugFields`) · `mr` 은 떨궈도 종 희귀도로 보일 뿐이다.
///    곤충 `lru`(놓친 능력치 굴리기 사용 횟수) — 서버가 줄지 않게(큰 쪽) 지킨다.
/// 29(2026-10-24 §12 암수): 암수 크기 차이 — 세이브 표식 `sxm`(암컷 크기를 암컷 범위로 옮겼다) · 곤충 `sizeMm` 이 성별 범위 안의 값 ·
///    도감 암컷 최대 크기 `sf`. 구버전이 `sxm` 을 떨궈도 서버가 저장본 값을 지킨다(3단계).
/// 30(2026-11-09, 1.0.28): 곤충 양분 게이지 — 곤충 `rw`. 버전과 상관없이 서버가 **총 가치(희귀도 가치 + rw)가 줄면** 저장본 값을
///    지킨다(`guardGradeBugFields` — 구버전이 rw 를 떨구면 가치가 준 것으로 보인다). 오른 몫은 사라진 같은 종 곤충 가치만큼만.
///    같은 1.0.28(출시 전)에 심연 결정 `abC` · 그 주 최고 층 `abWt` · 강화 상한 돌파 `upCap` · 심연 각인 `abI` · 칭호 `ttl` · 심연 포자 `abSp`·심연 연구 `abRL`·`abRS` · 왕중왕전 표본 `rtB`·우승 곤충 `ktC`·최고 성적 `ktB`·반영한 주 `ktW`·참가 주 `ktP`·참가 곤충 `ktE`(모두 서버 소유) · 첫 1회 무료 `ffu` · 신규 부화 횟수 `bgH`(서버가 줄지 않게 합침)(2026-11-10) — 구버전 업로드는 서버가 저장본 값을 지킨다.
/// 31(2026-11-14, 1.0.29): 양분 통 `nut`(종 id → 희귀도 양분) — 곤충을 **추출**하면 양분 통·정수 통(`essence`)에 함께 쌓인다.
///    구버전 업로드는 서버가 저장본 값을 지킨다 · 늘어난 몫은 사라진 같은 종 곤충 가치만큼만(`guardGradeBugFields`).
/// 32(2026-12-26): 받을 보스 알 `bE` · 자동 부화 끄기 `hM` — 구버전(1.0.29) 업로드는 서버가 저장본 값을 지킨다
///    (안 지키면 채집함이 차서 기다리던 보스 알이 사라진다).
///    연구 방법 `rsM` · 찾는 곤충 `wW` · 짝짓기로 낳은 곤충 표식 `bd`(2026-12-28).
const int kSaveFeatureLevel = 32;

/// 프로필 그림 id 형식(2026-10-10) — `assets/data/avatars.json` 의 id 꼴이자 Supabase `profiles.avatar` 의 SQL 검사와 같다.
/// 서버는 이 꼴이 아닌 값을 받지 않는다(긴 문자열이 상대의 결투 후보 응답·세션에 그대로 실려 나갔다 — 2026-10-10 점검).
final RegExp kAvatarIdPattern = RegExp(r'^avatar_[a-z0-9_]{1,24}$');

/// [id] 가 프로필 그림 id 꼴인가.
bool isAvatarId(Object? id) => id is String && kAvatarIdPattern.hasMatch(id);

/// 채집함 기본 칸 수(구조적 기본값 — 확장 비용·상한은 pets.json §6).
///
/// 50 인 이유: `deriveStats` 의 곤충 수 버프가 `min(bugsCollected, 50)` 이라
/// 50마리를 넘겨도 캐릭터 스탯이 더 오르지 않는다. 즉 이 상한은 **밸런스를
/// 깎지 않으면서** 세이브 크기를 묶는다.
///
/// ⚠️ 이 상한이 없으면 세이브가 무한히 커진다(곤충 3만 마리 = 13.6MB 세이브
/// → 서버 업로드마다 수십 MB 트래픽·DB 타임아웃). 절대 제거하지 말 것.
///
/// **스키마 버전을 올리지 않은 이유**: `storageCapacity` 는 없으면 이 기본값으로
/// 읽히므로 구/신 버전이 서로의 세이브를 그대로 읽는다. 버전을 올리면 서버가
/// 새 버전 세이브를 저장하는 순간, 스토어에 이미 배포된 구버전 앱이
/// `migrateToCurrent` 에서 "다운그레이드 불가" 예외로 죽는다. 상한 적용은
/// 버전 게이트가 아니라 **로드·커밋 시 정리**(SaveController)와
/// **업로드 시 서버 강제**(GameActions.enforceStorage)로 처리한다.
const int kDefaultStorageCapacity = 50;

/// 모루 위에 쌓아 둘 수 있는 제련 결과 수.
///
/// ⚠️ 이건 **가방이 아니다.** 자동 제련은 3초에 하나씩 찍어내므로 상한이
/// 없으면 세이브가 무한히 커진다 — 2026-07 의 곤충 3만 마리(13.6MB) 와
/// 같은 사고다. 가득 차면 자동 제련이 멈춘다.
const int kMaxForgeStack = 10;

/// 닉네임 기본값(설정에서 변경 가능).
const String kDefaultNickname = '채집가';

/// 결투 티켓 기본 보유량(신규·구버전 세이브는 만땅에서 시작).
///
/// 실제 상한·충전속도는 `battle.json → tickets`(§6). 여기 값은 필드가 없는
/// 세이브를 읽을 때의 **구조적 기본값**일 뿐이라 밸런스가 아니다.
/// ⚠️ 상한(`tickets.max`)과 같아야 한다(2026-11-09) — 상한이 10 → 5 로 줄 때 이 값이 10 으로 남아
/// 새 계정이 상한을 넘겨 시작했고, 성충이 하나도 없는 신규 유저에게 결투 탭 "가득 참" 점이 떴다.
/// 서버 `ticket_default_test` 가 실제 battle.json 과 맞춰 본다.
const int kDefaultPvpTickets = 5;

/// 하루 시청 상한이 걸린 광고 기능의 키(= [SaveGame.adUseCounts] 의 키).
/// 지금은 결투 티켓 하나뿐 — 다른 보상형 광고는 구조적 상한이 이미 있다
/// (버프=누적 6h, 부화단축=알이 다 부화하면 끝, 일일보상=자체 제한).
const String kAdFeaturePvpTicket = 'pvpTicket';

/// 이벤트 참가권 광고(실물 경품 랭킹 이벤트). 상한은 event.json.
const String kAdFeatureEventTicket = 'eventTicket';

/// 결투 티켓 **젤리 충전** 하루 횟수(2026-10-02). 광고는 아니지만 같은 서버 소유 하루 카운터를 쓴다.
const String kAdFeaturePvpRefill = 'pvpRefill';

/// 설치된 트랩 1개 (레거시 v1 채집 시스템. v2 에서는 미사용이나 세이브 호환 위해 유지).
class TrapInstallation {
  const TrapInstallation({
    required this.slotIndex,
    required this.fieldId,
    required this.trapId,
    required this.installedAt,
  });

  final int slotIndex;
  final String fieldId;
  final String trapId;
  final DateTime installedAt;

  TrapInstallation copyWith({DateTime? installedAt}) => TrapInstallation(
    slotIndex: slotIndex,
    fieldId: fieldId,
    trapId: trapId,
    installedAt: installedAt ?? this.installedAt,
  );

  factory TrapInstallation.fromJson(Map<String, dynamic> json) =>
      TrapInstallation(
        slotIndex: (json['slotIndex'] as num).toInt(),
        fieldId: json['fieldId'] as String,
        trapId: json['trapId'] as String,
        installedAt: DateTime.parse(json['installedAt'] as String).toUtc(),
      );

  Map<String, dynamic> toJson() => {
    'slotIndex': slotIndex,
    'fieldId': fieldId,
    'trapId': trapId,
    'installedAt': installedAt.toUtc().toIso8601String(),
  };
}

/// 브리딩(§2.5) 진행 슬롯 — 산란 완료 시 부모 스냅샷으로 자식(알)을 롤한다.
/// 부모를 잠그지 않고 스냅샷만 저장(부모가 사라져도 알은 영향 없음).
class BreedingSlot {
  const BreedingSlot({
    required this.id,
    required this.speciesId,
    required this.parentAvgSizeMm,
    required this.motherPotential,
    required this.fatherPotential,
    required this.endsAt,
    required this.seed,
    this.motherElement,
    this.fatherElement,
    this.motherTemperament,
    this.fatherTemperament,
    this.motherTrait = BugTrait.none,
    this.fatherTrait = BugTrait.none,
    this.motherVariant = BugVariant.none,
    this.fatherVariant = BugVariant.none,
    this.motherRarity,
  });

  final String id;
  final String speciesId;
  final double parentAvgSizeMm;
  final int motherPotential;
  final int fatherPotential;
  final DateTime endsAt;
  final int seed;

  // ── 부모 스냅샷(2026-08-15) ───────────────────────────────────
  //
  // 오행·기질·특성 상속(§2.5)에 필요하다. 부모를 잠그지 않는 설계라
  // 수령 시점엔 부모가 이미 없을 수 있으므로 **시작할 때 찍어 둔다**.
  //
  // ⚠️ null 이면 상속을 건너뛰고 예전처럼 랜덤이 된다 — 개편 전에 시작해
  // 아직 돌고 있는 슬롯이 수령 시점에 깨지지 않게 하기 위한 폴백이다.
  final Element? motherElement;
  final Element? fatherElement;
  final Temperament? motherTemperament;
  final Temperament? fatherTemperament;
  final BugTrait motherTrait;
  final BugTrait fatherTrait;

  /// 부모 이색 스냅샷 — 부모 중 이색이 있으면 자식의 이색 확률이 크게 오른다
  /// (`PetConfig.variantBreedParentChance`). 계통을 잇는 동기.
  final BugVariant motherVariant;
  final BugVariant fatherVariant;

  /// 어미 희귀도(1.0.22 곤충 희귀도, JSON `mr`) — 산란 시간이 어미 희귀도로 정해져 진행 바 전체 길이를 알려면 필요하다.
  /// **표시 전용**(시간은 시작할 때 [endsAt] 으로 정해졌다). null = 옛 슬롯·구버전 — 종 희귀도로 본다.
  final Grade? motherRarity;

  factory BreedingSlot.fromJson(Map<String, dynamic> json) => BreedingSlot(
    id: json['id'] as String,
    speciesId: json['speciesId'] as String,
    parentAvgSizeMm: (json['parentAvgSizeMm'] as num).toDouble(),
    motherPotential: (json['motherPotential'] as num).toInt(),
    fatherPotential: (json['fatherPotential'] as num).toInt(),
    endsAt: DateTime.parse(json['endsAt'] as String).toUtc(),
    seed: (json['seed'] as num).toInt(),
    motherElement: _element(json['motherElement']),
    fatherElement: _element(json['fatherElement']),
    motherTemperament: _temperament(json['motherTemperament']),
    fatherTemperament: _temperament(json['fatherTemperament']),
    motherTrait: BugTrait.fromKey(json['motherTrait'] as String? ?? 'none'),
    fatherTrait: BugTrait.fromKey(json['fatherTrait'] as String? ?? 'none'),
    motherVariant: BugVariant.fromKey(json['motherVariant'] as String? ?? ''),
    fatherVariant: BugVariant.fromKey(json['fatherVariant'] as String? ?? ''),
    motherRarity: json['mr'] is String
        ? Grade.fromKeyOrNull(json['mr'] as String)
        : null,
  );

  /// 모르는 키는 null 로 — 구버전 앱이 신규 값을 만나도 세이브가 죽지 않는다.
  static Element? _element(Object? raw) {
    if (raw is! String) return null;
    for (final e in Element.values) {
      if (e.key == raw) return e;
    }
    return null;
  }

  static Temperament? _temperament(Object? raw) {
    if (raw is! String) return null;
    for (final t in Temperament.values) {
      if (t.key == raw) return t;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'speciesId': speciesId,
    'parentAvgSizeMm': parentAvgSizeMm,
    'motherPotential': motherPotential,
    'fatherPotential': fatherPotential,
    'endsAt': endsAt.toUtc().toIso8601String(),
    'seed': seed,
    if (motherElement != null) 'motherElement': motherElement!.key,
    if (fatherElement != null) 'fatherElement': fatherElement!.key,
    if (motherTemperament != null) 'motherTemperament': motherTemperament!.key,
    if (fatherTemperament != null) 'fatherTemperament': fatherTemperament!.key,
    if (motherTrait != BugTrait.none) 'motherTrait': motherTrait.key,
    if (fatherTrait != BugTrait.none) 'fatherTrait': fatherTrait.key,
    if (motherVariant != BugVariant.none) 'motherVariant': motherVariant.key,
    if (fatherVariant != BugVariant.none) 'fatherVariant': fatherVariant.key,
    if (motherRarity != null) 'mr': motherRarity!.key,
  };

  /// 부모 스냅샷([mother]/[father])을 그대로 담은 슬롯을 만든다.
  ///
  /// 앱·서버가 각자 필드를 채우면 한쪽만 오행을 안 찍는 사고가 난다
  /// — 그러면 그 유저는 영원히 "상속이 안 되는" 짝짓기를 하게 된다.
  factory BreedingSlot.from({
    required String id,
    required IndividualBug mother,
    required IndividualBug father,
    required DateTime endsAt,
    required int seed,
    Grade? motherRarity,
    // 암수 크기 차이(2026-10-24 §12): 주면 부모 크기를 수컷 범위로 환산해 평균한다. 없으면 원 mm 평균(구버전 호환).
    Species? species,
  }) => BreedingSlot(
    id: id,
    speciesId: mother.speciesId,
    parentAvgSizeMm: species != null
        ? (species.maleEquivalentMm(mother) +
                  species.maleEquivalentMm(father)) /
              2
        : (mother.sizeMm + father.sizeMm) / 2,
    motherPotential: mother.potential,
    fatherPotential: father.potential,
    endsAt: endsAt,
    seed: seed,
    motherElement: mother.element,
    fatherElement: father.element,
    motherTemperament: mother.temperament,
    fatherTemperament: father.temperament,
    motherTrait: mother.trait,
    fatherTrait: father.trait,
    motherVariant: mother.variant,
    fatherVariant: father.variant,
    motherRarity: motherRarity,
  );

  /// 이 슬롯에서 자식(알) 하나를 롤한다.
  ///
  /// **앱과 서버가 같은 함수를 쓴다** — 공식이 두 벌이면 "앱에선 화 속성인데
  /// 서버가 준 건 수 속성"처럼 조용히 갈린다. 결정론: 같은 [seed] → 같은 자식.
  ///
  /// [research] = 연구소 "혈통 연구"(`traitChance`) — 혈통 특성이 **새로 열릴** 확률만 × (1 + v).
  /// 난수 소비 순서는 그대로다(§2.5 — 확률 문턱만 바뀐다). 슬롯은 연구 레벨을 찍어 두지 않으므로
  /// **수령하는 순간의 레벨**로 잰다(앱·서버 같은 세이브 레벨).
  IndividualBug hatch({
    required String id,
    required Species species,
    required PetConfig cfg,
    ResearchEffects research = ResearchEffects.none,
  }) => _breed(id: id, species: species, cfg: cfg, research: research).copyWith(
    // 개체 등급이 켜진 뒤 생긴 곤충 표식(정수 가치 — `IndividualGradeConfig.essenceOf`). rng 와 무관.
    newGen: cfg.individualGrade.enabled,
  );

  IndividualBug _breed({
    required String id,
    required Species species,
    required PetConfig cfg,
    required ResearchEffects research,
  }) => IndividualBug.breed(
    id: id,
    species: species,
    rng: Random(seed),
    parentAvgSizeMm: parentAvgSizeMm,
    motherPotential: motherPotential,
    fatherPotential: fatherPotential,
    sizeVariancePct: cfg.breedingSizeVariancePct,
    mutationChance: cfg.breedingMutationChance,
    mutationBonusPct: cfg.breedingMutationBonusPct,
    potUpChance: cfg.breedingPotUpChance,
    potDownChance: cfg.breedingPotDownChance,
    motherElement: motherElement,
    fatherElement: fatherElement,
    motherTemperament: motherTemperament,
    fatherTemperament: fatherTemperament,
    motherTrait: motherTrait,
    fatherTrait: fatherTrait,
    // 순혈 교리(2026-11-16) — 오행·기질을 물려받을 확률 × (1 + v)(난수 소비 순서는 그대로).
    elementInheritChance: researchScaledChance(
      cfg.breedingElementInherit,
      research,
      ResearchEffect.inheritChance,
    ),
    temperamentInheritChance: researchScaledChance(
      cfg.breedingTemperamentInherit,
      research,
      ResearchEffect.inheritChance,
    ),
    traitInheritChance: cfg.breedingTraitInherit,
    traitNewChance: researchScaledChance(
      cfg.breedingTraitNew,
      research,
      ResearchEffect.traitChance,
    ),
    traitWeights: cfg.traitWeights,
    variantChance:
        (motherVariant != BugVariant.none || fatherVariant != BugVariant.none)
        ? cfg.variantBreedParentChance
        : cfg.variantBreedChance,
    // 개체 등급(2026-10-11): 자식 등급은 주운 알과 같은 확률(부모 등급을 물려주면 정수가 폭증).
    childPotentialWeights:
        cfg.individualGrade.enabled && cfg.individualGrade.breedChildWild
        ? cfg.individualGrade.wildWeights
        : null,
  );
}

/// 도감(§2.1) 한 종의 기록.
///
/// 왜 세이브에 두는가: 곤충은 분해·방생으로 **사라진다**. 보유 곤충만 보면
/// "예전에 100mm 짜리를 잡았다"가 남지 않아, 수집 게임인데 수집한 흔적이
/// 없어진다. 도감은 곤충이 없어져도 남는 **영구 기록**이다.
///
/// 크기: 20종 × 이 레코드라 세이브 부담이 없다(§2.1 의 3만 마리 사고와 다름).
/// 발견하지 않은 종은 아예 저장하지 않는다.
@immutable
class DexEntry {
  const DexEntry({
    this.maxSizeMm = 0,
    this.maxSizeMmF = 0,
    this.maxPotential = 0,
    this.raisedToAdult = false,
    this.variantFound = false,
    this.maxLevel = 0,
    this.legacyConquered = false,
    this.maxRarity,
  });

  /// 이 종으로 얻은 **역대 최고 희귀도**(1.0.22 곤충 희귀도, JSON `r`, 2026-10-16 사장님 확정 — 표시·기록만).
  /// "전설 장수풍뎅이 모으기" 같은 수집 목표. null = 아직 기록 없음(옛 기록·꺼진 상태).
  final Grade? maxRarity;

  /// 이 종으로 잡은 **역대 최대 크기**(mm). 곤충 게임의 원초적 자랑거리다.
  final double maxSizeMm;

  /// 암컷으로 잡은 역대 최대 크기(mm, JSON `sf`, 2026-10-24 §12 암수) — 수컷 기록과 따로 센다.
  final double maxSizeMmF;

  /// 역대 최고 포텐셜.
  final int maxPotential;

  /// 성충까지 키운 적이 있는가(= '정복'). 도감 보상의 기준.
  final bool raisedToAdult;

  /// 이 종으로 도달한 **최고 수련 레벨**. 정복 판정의 기준(2026-08-31).
  ///
  /// 예전 기준(성충까지 키움)은 부화만 시키면 자동으로 달성돼서, 도감이
  /// "알 20개를 부화했다"의 다른 이름이었다. 수련은 골드가 실제로 드는
  /// 행동이라 여기가 걸려야 도감이 목표가 된다.
  final int maxLevel;

  /// 기준을 올리기 **전에** 이미 정복해 둔 종인가.
  ///
  /// ⚠️ 이게 없으면 업데이트하는 순간 기존 유저의 정복이 전부 0 이 되고,
  /// 도감 영구 보너스가 같이 사라져 **"내 공격력이 줄었다"** 가 된다.
  /// 세이브 스키마를 올리지 않고(구버전 앱이 새 세이브를 못 읽는다) 파싱에서
  /// 유도한다 — `a:true` 인데 `lv` 키가 아예 없으면 옛 기록이다.
  final bool legacyConquered;

  /// 이색(무지개·알비노)을 얻은 적이 있는가 — 곤충이 사라져도 남는 기록.
  /// 이게 없으면 이색을 분해한 순간 흔적이 사라져, 제일 긴 수집 목표가
  /// 보상되지 않는다(도감을 만든 이유 §2.1 그대로).
  final bool variantFound;

  /// 이 기록을 [other] 로 갱신한 결과(각 항목의 최대치만 남긴다).
  DexEntry merge({
    double sizeMm = 0,
    int potential = 0,
    bool adult = false,
    bool variant = false,
    int level = 0,
    Grade? rarity,
    Sex sex = Sex.male,
  }) => DexEntry(
    maxSizeMm: sex == Sex.male && sizeMm > maxSizeMm ? sizeMm : maxSizeMm,
    maxSizeMmF: sex == Sex.female && sizeMm > maxSizeMmF ? sizeMm : maxSizeMmF,
    maxPotential: potential > maxPotential ? potential : maxPotential,
    raisedToAdult: raisedToAdult || adult,
    variantFound: variantFound || variant,
    maxLevel: level > maxLevel ? level : maxLevel,
    legacyConquered: legacyConquered,
    maxRarity:
        rarity != null && (maxRarity == null || rarity.index > maxRarity!.index)
        ? rarity
        : maxRarity,
  );

  /// 정복 판정 — [needLevel] 이상 키웠거나, 기준을 올리기 전에 이미 정복했거나.
  bool conquered(int needLevel) =>
      legacyConquered || (raisedToAdult && maxLevel >= needLevel);

  factory DexEntry.fromJson(Map<String, dynamic> json) => DexEntry(
    maxSizeMm: (json['s'] as num?)?.toDouble() ?? 0,
    maxSizeMmF: (json['sf'] as num?)?.toDouble() ?? 0,
    maxPotential: (json['p'] as num?)?.toInt() ?? 0,
    raisedToAdult: json['a'] as bool? ?? false,
    variantFound: json['v'] as bool? ?? false,
    maxLevel: (json['lv'] as num?)?.toInt() ?? 0,
    // `lv` 키가 아예 없는 정복 기록 = 기준을 올리기 전의 것 → 인정한다.
    // (한 번 저장되면 `g:true` 로 굳는다 — `lv` 는 이제 항상 쓰기 때문에
    //  새로 만든 기록이 여기에 잘못 걸리는 일은 없다.)
    legacyConquered:
        json['g'] as bool? ?? (json['a'] == true && !json.containsKey('lv')),
    maxRarity: json['r'] is String
        ? Grade.fromKeyOrNull(json['r'] as String)
        : null,
  );

  /// 키를 한 글자로 줄인다 — 20종 × 3필드라 작지만, 세이브는 60초마다
  /// 통째로 업로드되므로 습관적으로 아낀다(§3).
  Map<String, dynamic> toJson() => {
    if (maxSizeMm > 0) 's': maxSizeMm,
    if (maxSizeMmF > 0) 'sf': maxSizeMmF,
    if (maxPotential > 0) 'p': maxPotential,
    if (raisedToAdult) 'a': true,
    if (variantFound) 'v': true,
    // ⚠️ `lv` 는 0 이어도 **항상 쓴다.** 생략하면 다시 읽을 때 "옛 기록"으로
    // 오해돼(위 legacyConquered) 정복이 공짜로 인정된다.
    'lv': maxLevel,
    if (legacyConquered) 'g': true,
    if (maxRarity != null) 'r': maxRarity!.key,
  };
}

/// 보유 곤충 전체를 훑어 도감을 갱신한 결과. 바뀐 게 없으면 [current] 를 **그대로**
/// 돌려준다(같은 인스턴스) — 호출부가 `identical` 로 불필요한 저장·업로드를 건너뛴다.
///
/// [stageOf] 는 개체의 **실제 도달 단계**를 주는 콜백이다. 단계 계산은 경과시간
/// 기반이라 `core_run`(PetConfig) 이 필요한데, core_save 는 그 시각·설정을
/// 갖고 있지 않으므로 호출부가 넘긴다.
Map<String, DexEntry> updatedDex({
  required Map<String, DexEntry> current,
  required Iterable<IndividualBug> bugs,
  required LifeStage Function(IndividualBug) stageOf,
  // 곤충 희귀도(1.0.22) — 주면 종마다 최고 희귀도를 기록한다. 없으면(꺼짐) 기록하지 않는다.
  Grade Function(IndividualBug)? rarityOf,
}) {
  Map<String, DexEntry>? next;
  for (final b in bugs) {
    final before = (next ?? current)[b.speciesId] ?? const DexEntry();
    final stage = stageOf(b);
    final after = before.merge(
      // 알은 크기를 기록하지 않는다(2026-10-14 사장님 확정 — 알 능력치는 부화 뒤에 공개).
      // 알을 줍자마자 도감 최대 크기가 바뀌면 크기 롤이 새어 나간다. 발견·등급·이색은 그대로 남긴다.
      sizeMm: stage == LifeStage.egg ? 0 : b.sizeMm,
      potential: b.potential,
      adult: stage == LifeStage.adult,
      variant: b.variant != BugVariant.none,
      level: b.level,
      rarity: rarityOf?.call(b),
      sex: b.sex,
    );
    if (after.maxSizeMm == before.maxSizeMm &&
        after.maxSizeMmF == before.maxSizeMmF &&
        after.maxPotential == before.maxPotential &&
        after.raisedToAdult == before.raisedToAdult &&
        after.variantFound == before.variantFound &&
        after.maxLevel == before.maxLevel &&
        after.maxRarity == before.maxRarity &&
        current.containsKey(b.speciesId)) {
      continue; // 이미 기록된 것보다 나을 게 없다
    }
    next ??= Map<String, DexEntry>.from(current);
    next[b.speciesId] = after;
  }
  return next ?? current;
}

/// 이 개체를 **소멸 후보에서 빼야 하는가**(합성 재료·자동 분해·상한 정리 공용).
///
/// 빼는 것: 이색 · 투자한 개체(수련 2↑ · 돌파 1↑ · 부위 강화 1↑).
/// 장착 중·부화 중은 호출부가 세이브를 보고 따로 거른다([SaveGame.pinnedBugIds]).
///
/// ⚠️ 수동 합성은 오랫동안 이 검사가 **없었다** — 같은 종을 저장 순서대로 3마리
/// 지워서, 갓 부화한 이색 5성이 경고 없이 재료로 사라졌다(2026-09-25 제보).
/// 규칙을 한 곳에 두어 수동·자동이 갈리지 않게 한다.
bool isPreciousBug(IndividualBug b) =>
    b.variant != BugVariant.none ||
    b.level > 1 ||
    b.breakthroughTier > 0 ||
    b.enhancement.total > 0 ||
    // 개체 등급을 올린 곤충(롤 저장) — 물약·정수를 쏟았다. 일괄 정수 변환·자동 분해가 조용히 지우지 않게.
    b.rolls != null;

/// 재료로 쓸 때 **덜 아까운 것부터**의 순서(작을수록 먼저 쓴다).
/// 상한 정리([keepBugIds])와 같은 축을 반대 방향으로 본다.
int bugFodderRank(IndividualBug b) =>
    (b.variant != BugVariant.none ? 1 << 40 : 0) +
    b.level * 100000000 +
    b.breakthroughTier * 1000000 +
    b.enhancement.total * 10000 +
    b.potential * 100 +
    b.sizeMm.round();

/// 채집함 상한 정리에 필요한 곤충 1마리의 최소 정보.
typedef BugTrimEntry = ({
  String id,
  int level,
  int tier,
  int potential,
  double size,

  /// 이색(무지개·알비노)인가. **가장 먼저 지키는 축**이다 — §2.1.
  bool variant,
});

/// 채집함 상한([capacity])을 넘겼을 때 **남길 곤충 id** 집합.
///
/// [pinned](장착·부화 중)은 무조건 남긴다. 나머지는 **이색 > 플레이어가 투자한 순서**로
/// 남긴다 — 이색 > 수련 레벨 > 돌파 티어 > 포텐셜 > 사이즈. 골드·재료를 쏟은 개체가
/// 먼저 사라지면 그게 곧 클레임이 된다.
///
/// ⚠️ 이색이 맨 앞인 이유: 수련·돌파는 골드로 되찾을 수 있지만 이색은 야생 1/300 ·
/// 짝짓기 1/60 이라 **다시 만들 수 없다**(2026-09-25, 이색이 조용히 사라졌다는 제보).
///
/// 앱(마이그레이션)과 서버(업로드 강제)가 **같은 결과**를 내야 하므로 정리
/// 기준은 이 함수 하나로만 정의한다.
Set<String> keepBugIds(
  List<BugTrimEntry> entries, {
  required int capacity,
  Set<String> pinned = const {},

  /// **칸이 남는 만큼만** 먼저 남기는 곤충(훈련한 곤충, 2026-09-30). [pinned] 처럼 무조건
  /// 남기면 훈련 기록을 수백 마리에 붙여 올려 상한을 통째로 우회할 수 있었다(600마리 재현).
  Set<String> preferred = const {},
}) {
  if (entries.length <= capacity) return {for (final e in entries) e.id};

  final pinnedHere = <String>{};
  final preferredHere = <BugTrimEntry>[];
  final rest = <BugTrimEntry>[];
  for (final e in entries) {
    if (pinned.contains(e.id)) {
      pinnedHere.add(e.id);
    } else if (preferred.contains(e.id)) {
      preferredHere.add(e);
    } else {
      rest.add(e);
    }
  }
  // 장착·부화 중만으로 상한을 넘는 극단 케이스(상한을 낮췄을 때) — 보호분만 남긴다.
  final room = capacity - pinnedHere.length;
  if (room <= 0) return pinnedHere;

  int rank(BugTrimEntry a, BugTrimEntry b) {
    var c = (b.variant ? 1 : 0).compareTo(a.variant ? 1 : 0);
    if (c != 0) return c;
    c = b.level.compareTo(a.level);
    if (c != 0) return c;
    c = b.tier.compareTo(a.tier);
    if (c != 0) return c;
    c = b.potential.compareTo(a.potential);
    if (c != 0) return c;
    c = b.size.compareTo(a.size);
    if (c != 0) return c;
    return a.id.compareTo(b.id); // 완전 동률이어도 결정론적으로.
  }

  preferredHere.sort(rank);
  final keptPreferred = preferredHere.take(room).toList();
  rest.sort(rank);
  return {
    ...pinnedHere,
    for (final e in keptPreferred) e.id,
    for (final e in rest.take(room - keptPreferred.length)) e.id,
  };
}

/// 진행 중인 연구 한 칸(연구소, 2026-10-22). JSON `{i,l,e}` — 레벨 [level] 을 [endsAt] 에 마친다.
@immutable
class ResearchSlot {
  const ResearchSlot({
    required this.id,
    required this.level,
    required this.endsAt,
  });

  final String id;
  final int level;
  final DateTime endsAt;

  factory ResearchSlot.fromJson(Map<String, dynamic> j) => ResearchSlot(
    id: j['i'] as String,
    level: (j['l'] as num).toInt(),
    endsAt: DateTime.parse(j['e'] as String).toUtc(),
  );

  Map<String, dynamic> toJson() => {
    'i': id,
    'l': level,
    'e': endsAt.toUtc().toIso8601String(),
  };
}

/// 저장 루트 (버전드 JSON 스냅샷). v2: 횡스크롤 런 진행 상태 포함.
class SaveGame {
  const SaveGame({
    required this.schemaVersion,
    required this.bugs,
    required this.materials,
    required this.installations,
    required this.unlockedFieldIds,
    required this.createdAt,
    required this.lastSeen,
    this.saveRev = 0,
    this.capTier = 0,
    this.capStage = 0,
    required this.gold,
    required this.xp,
    required this.level,
    required this.upgradeLevels,
    required this.stageNumber,
    this.bestStage = 0,
    required this.nickname,
    required this.buffExpiry,
    required this.missionProgress,
    required this.missionClaims,
    required this.equippedBugIds,
    required this.dailyClaims,
    required this.gifts,
    required this.clearedChapters,
    this.dex = const {},
    this.claimedDex = const {},
    this.bossDex = const {},
    required this.incubatorCapacity,
    required this.incubating,
    this.breedCooldowns = const {},
    this.eventTickets = 0,
    this.eventTicketsAt,
    this.eventFatigue = const {},
    this.eventRoundId,
    this.eventBestWave = 0,
    this.eventBestScore = 0,
    required this.pvpTrophies,
    required this.injured,
    required this.claimedLeagues,
    this.nextGiftAt,
    this.seasonStartedAt,
    this.seasonPeakTrophies = 0,
    this.breeding = const [],
    this.breedingCapacity = 1,
    this.storageCapacity = kDefaultStorageCapacity,
    this.pvpTickets = kDefaultPvpTickets,
    this.ticketsAt,
    this.adUseCounts = const {},
    this.adUseDate,
    this.giftDoubleDate,
    this.giftDoubleCount = 0,
    this.lastReadNoticeId = 0,
    this.reviewAsked = false,
    this.reviewPromptTier = -1,
    this.reviewOpened = false,
    this.sexSizeMigrated = false,
    this.adsRemoved = false,
    this.buffPassExpiresAt,
    this.starterBought = false,
    this.boughtOnce = const {},
    this.growthPassExpiresAt,
    this.weeklyBought = const {},
    this.offers = const {},
    this.ownedSkins = const {},
    this.passExpiresAt,
    this.redeemedPurchases = const {},
    this.equippedItems = const {},
    this.forgeStack = const [],
    this.skillLevels = const {},
    this.equippedSkills = const [],
    this.skillShards = const {},
    this.researchLevels = const {},
    this.researchDoctrines = const {},
    this.researchDoctrinePending = const {},
    this.researchModes = const {},
    this.wildWish,
    this.researchDoctrineAt = const {},
    this.duelPresets = const [],
    this.autoUpgradeOn = false,
    this.autoStarOn = false,
    this.autoDailyOn = false,
    this.researchSlots = const [],
    this.researchSamples = 0,
    this.researchSlotsBought = 0,
    this.researchPassExpiresAt,
    this.skillGradeShards = const {},
    this.essence = const {},
    this.nutrients = const {},
    this.growthPotions = 0,
    this.potionBuyDay,
    this.potionBuyCount = 0,
    this.gachaLegendPity = 0,
    this.potionSrvDay,
    this.potionSrvBought = 0,
    this.potionSrvDrops = 0,
    this.skillTrainingId,
    this.skillTrainingEndsAt,
    this.skillGachaPity = 0,
    this.skillDayKey,
    this.skillFreeDrawsUsed = 0,
    this.skillSweepsUsed = 0,
    this.skillAutoCast = true,
    this.skillExtras = const SkillExtras(),
    this.fairy = FairyState.empty,
    this.forgeLevel = 0,
    this.forgeTranscend = 0,
    this.forgeTranscendAt,
    this.forgeSteps = 0,
    this.forgeUpAt,
    this.autoForgeOptions = const {},
    this.autoForgeMinTier = 0,
    this.autoForgeStrikes = 0,
    this.forgeStackBought = 0,
    this.forgeRushUntil,
    this.autoForgeStopOnHit = true,
    this.blockedUserIds = const {},
    this.bugFilterMinGrade = Grade.common,
    this.nicknameSet = false,
    this.avatar,
    this.title,
    this.retiredBugs = const {},
    this.kotkChampBugs = const {},
    this.specimenRecords = const {},
    this.kotkBest = 0,
    this.kotkDoneWeek,
    this.kotkEntryWeek,
    this.kotkEntryBug,
    this.firstFreeUsed = const {},
    this.beginnerHatches = 0,
    this.hatchFirst = const {},
    this.hatchRare = false,
    this.hatchNew = const [],
    this.hatchTidyAuto = false,
    this.hatchManual = false,
    this.bossEggs = 0,
    this.eventRewardRound,
    this.pvpScoreSeason,
    this.pvpRankRewardSeason,
    this.pvpDefenseIds = const [],
    this.pvpLeague = -1,
    this.duelTraining = const {},
    this.lockedBugIds = const {},
    this.trainingJob,
    this.trainPoints = const {},
    this.trainPointJob,
    this.duelStones = const {},
    this.abyssUnlocked = false,
    this.inAbyss = false,
    this.abyssFloor = 1,
    this.abyssWeek,
    this.abyssBest = 0,
    this.abyssBossBest = 0,
    this.abyssCrystals = 0,
    this.abyssWeekTop = 0,
    this.abyssSpores = 0,
    this.abyssLabLevels = const {},
    this.abyssLabSlot,
    this.abyssImprint = const {},
    this.abyssBlessings = const {},
    this.upgradeForks = const {},
    this.upgradeForkReadyAt = const {},
    this.upgradeCapUps = const {},
    this.abyssScoreWeek,
    this.abyssRankMark,
    this.abyssFloorAt,
    this.jellySlackAt,
    this.researchDropSlackAt,
    this.salvageJellyDay,
    this.salvageJellyCount = 0,
    this.topTierAt,
    this.goldCarry = 0,
    this.goldCarryUntil,
    this.passiveRerollBug,
    this.passiveRerollRoll,
    this.abyssRewardWeek,
    this.eventBadges = const {},
    this.difficultyTier = 0,
    this.maxTierReached = 0,
    this.zoneKills = 0,
    this.zoneEpoch = 0,
    this.rarePity = 0,
    this.renameRequired = false,
    this.activeSession = '',
    this.gachaPity = 0,
    this.unknownMaterials = const {},
    this.unknownUpgrades = const {},
  });

  final int schemaVersion;

  /// 보관함(수집 개체).
  final List<IndividualBug> bugs;

  /// 재료 인벤토리.
  final Map<MaterialKind, int> materials;

  /// **이 버전이 모르는** 재료 키 → 수량. 신버전이 재료를 추가한 세이브를
  /// 구버전 앱이 읽었을 때 그 수량을 잃지 않기 위한 통이다.
  ///
  /// ⚠️ 그냥 건너뛰면 크래시는 막지만, 60초 뒤 전체 업로드(`ServerSaveUploader`)가
  /// **없는 상태를 서버에 덮어써** 재료가 영구 소실된다. 읽어서 그대로 다시 쓴다.
  /// 게임 로직은 이 통을 보지 않는다 — 오직 보존용이다.
  final Map<String, int> unknownMaterials;

  /// **이 버전이 모르는** 업그레이드 키 → 레벨. 이유는 [unknownMaterials] 와 같다.
  final Map<String, int> unknownUpgrades;

  /// (레거시 v1) 설치된 트랩.
  final List<TrapInstallation> installations;

  /// 해금된 필드/지역 id.
  final Set<String> unlockedFieldIds;

  final DateTime createdAt;

  /// 마지막 활동(저장) 시각. 오프라인 정산 기준.
  final DateTime lastSeen;

  /// 저장 횟수(기기가 `_commit` 마다 +1, 서버 세이브를 채택하면 그 값을 이어 센다).
  ///
  /// 앱을 켤 때 기기·서버 세이브의 진행도가 **같으면** 이 값이 큰 쪽을 남긴다(2026-10-05).
  /// 진행도(스테이지·레벨·곤충 수…)를 안 바꾸는 변경 — 훈련 시작·부위 강화·합성 — 직후 업로드가
  /// 닿기 전에 앱이 꺼지면, 동점이라 서버의 옛 세이브가 채택돼 그 변경이 사라졌다("훈련이 취소된다" 제보).
  /// 시계가 아니라 횟수라 기기 시간대와 무관하다.
  final int saveRev;

  /// **올라갈 수 있는 한계**(2026-10-05 사장님 확정) — 일반 몬스터에게 쓰러지면 한 칸 아래로 내려가고
  /// 한계도 그 칸이 된다. 로드맵은 한계 위로 못 가고, 보스를 잡으면 한 칸씩 다시 오른다.
  /// [capStage] = 한계 사냥터의 **시작 스테이지**(0 = 한계 없음, 가 본 곳 어디든). 진행도 랭킹도 한계로 매긴다(`rankProgress`).
  /// ⚠️ `maxTierReached`·`bestStage` 는 건드리지 않는다 — 처음 가는 난이도의 성장 초기화·스킬 칸·
  /// 서버 허용치가 그 값을 본다. 내리면 다시 올라갈 때 성장이 초기화된다. 규칙은 `zone_fall.dart`.
  final int capTier;
  final int capStage;

  // --- v2 런 진행 ---
  /// 골드 (업그레이드 재화).
  final int gold;

  /// 현재 레벨 진행 경험치.
  final int xp;

  /// 캐릭터 레벨.
  final int level;

  /// 능력치 업그레이드 레벨.
  final Map<UpgradeKind, int> upgradeLevels;

  /// 현재 도달 스테이지 (지역1 기준 1-based).
  final int stageNumber;

  /// **역대 최고 도달 스테이지**. 내려가도 줄지 않는다.
  ///
  /// 랭킹·로드맵 해금이 보는 값이다(2026-09-14). 예전엔 [stageNumber] 하나로
  /// 둘 다 했는데, 로드맵에서 아래 사냥터로 내려가면 그 값이 함께 내려가
  /// **랭킹 진행도까지 같이 떨어졌다**. 사냥은 지금 있는 곳에서 하고,
  /// 기록은 가장 멀리 간 곳에 남아야 한다.
  ///
  /// 0 이면 옛 세이브다 — 읽을 때 [stageNumber] 로 채운다.
  final int bestStage;

  /// 플레이어 표시 이름.
  final String nickname;

  /// 닉네임을 (기본값에서) 실제로 한 번 이상 확정했는지.
  /// 첫 설정은 무료, 이후 변경은 유료(젤리) — see SaveController.renamePlayer.
  final bool nicknameSet;

  /// 프로필 그림 id(2026-10-10 사장님 확정, 1.0.19 — `assets/data/avatars.json`). null = 고르지 않음 = 기본 프로필.
  /// 모두 무료라 서버는 검사하지 않는다(채팅·순위의 그림은 `profiles.avatar` 에서 온다 — 앱이 고를 때 올린다).
  /// 구버전 앱(feat 23 미만) 업로드는 서버가 저장본 값을 지킨다.
  final String? avatar;

  /// 고른 칭호(업적 id, JSON `ttl`, 2026-11-10) — 달성한 업적만(서버가 지운다, core_save `achievementDone`).
  final String? title;

  /// 왕중왕전에서 져 **표본**이 된 곤충 id(JSON `rtB`, 2026-11-10 사장님 확정) — **서버 소유**.
  /// 결투·대회·짝짓기·먹이 재료로 못 쓰고, 펫 장착은 된다. 채집함 칸을 차지하지 않는다([storageUsed]).
  final Set<String> retiredBugs;

  /// 왕중왕전에서 **우승한** 곤충 id(JSON `ktC`, 2026-11-12 사장님 확정) — **서버 소유**. 채집함·상세에 황금 왕관이 붙고,
  /// 채집함 정리에서 지킨다.
  final Set<String> kotkChampBugs;

  /// 표본이 된 왕중왕전 기록(JSON `rtI`, 2026-11-12) — 곤충 id → `회차:순위`(`3:16`). **서버 소유**.
  /// 표본함 카드에 "제3회 16강"을 적고, 16강 이상은 금테 진열장으로 보인다.
  final Map<String, String> specimenRecords;

  /// 왕중왕전 최고 성적(JSON `ktB`) — 1 우승 · 2 준우승 · 4 4강 · 8 8강 · 16 16강 · 32 32강, 0 없음. **서버 소유**.
  final int kotkBest;

  /// 왕중왕전 결과를 마지막으로 반영한 주(JSON `ktW`). **서버 소유**.
  final String? kotkDoneWeek;

  /// 지금 왕중왕전에 참가 중인 주와 곤충(JSON `ktP`·`ktE`) — **서버 소유**. 결과가 반영되면 비운다.
  /// 참가 곤충은 결과가 나올 때까지 먹이·방생·짝짓기 재료로 못 쓴다(앱이 막는다).
  final String? kotkEntryWeek;
  final String? kotkEntryBug;

  /// 처음 써 본 기능의 **즉시 완료 1회 무료**를 쓴 기능 키(JSON `ffu`, 2026-11-12) — [kFirstFreeKeys].
  /// 서버는 저장본과 합친다(지워 올려 다시 무료를 받지 못하게).
  final Set<String> firstFreeUsed;

  /// 신규 부화 단축을 받은 부화 횟수(JSON `bgH`, 2026-11-12) — `PetConfig.beginnerHatchCount` 까지. 서버는 줄지 않게 합친다.
  final int beginnerHatches;

  /// 자동 부화(2026-12-26) — "먼저 부화"로 고른 알 id(JSON `hF`). 순서 취향일 뿐이라 서버가 지키지 않는다.
  final Set<String> hatchFirst;

  /// 자동 부화 순서를 "귀한 순"으로(JSON `hR`, 기본 = 빠른 순).
  final bool hatchRare;

  /// 자동으로 부화했지만 아직 결과 창에서 보지 않은 곤충 id(JSON `hN`, 최대 [kHatchNewMax]).
  final List<String> hatchNew;

  /// 부화하면 스스로 정리(`hatchTidy`)할지(JSON `hT`, 기본 꺼짐) — 곤충학자 패스가 켜져 있을 때만 돈다.
  final bool hatchTidyAuto;

  /// 자동 부화를 끄고 손으로 넣고 꺼낸다(JSON `hM`, 기본 = 자동) — 부화할 알을 직접 고르고 싶은 유저용.
  final bool hatchManual;

  /// 받을 보스 알 수(JSON `bE`) — 채집함에 자리가 나면 들어온다(`dropBossEggs`).
  final int bossEggs;

  /// 표본이거나 왕중왕전 참가 중이라 재료로 쓰면 안 되는 곤충 id.
  Set<String> get kotkLockedBugIds => {...retiredBugs, ?kotkEntryBug};

  /// 표본 수(지금 들고 있는 것만).
  int get specimenCount => retiredBugs.isEmpty
      ? 0
      : bugs.where((b) => retiredBugs.contains(b.id)).length;

  /// 채집함 칸을 차지하는 곤충 수 — 표본은 표본함에 있어 빼고 센다.
  int get storageUsed => bugs.length - specimenCount;

  /// 활성 버프별 만료 UTC 시각. now 이후면 활성으로 취급.
  final Map<BuffKind, DateTime> buffExpiry;

  /// 미션 id별 진행 카운터(카운터형 미션. reachStage 는 stageNumber 파생이라 미저장).
  final Map<String, int> missionProgress;

  /// 미션 id별 수집(클레임) 횟수 = 현재 티어.
  final Map<String, int> missionClaims;

  /// 장착한 애완펫(곤충) id 목록 (최대 3). 캐릭터 스탯 보너스.
  final List<String> equippedBugIds;

  bool isEquipped(String bugId) => equippedBugIds.contains(bugId);

  /// 일일보상 슬롯별 마지막 수령 로컬 날짜('yyyy-MM-dd').
  final Map<String, String> dailyClaims;

  String? dailyClaimedDate(String slotId) => dailyClaims[slotId];

  /// 편지함에 쌓인 깜짝 선물(만료 전).
  final List<GiftMail> gifts;

  /// 다음 깜짝 선물 예정 UTC 시각(온라인 중 도달 시 지급).
  final DateTime? nextGiftAt;

  /// 첫 클리어 보상을 이미 받은 로드맵 챕터 id 집합.
  final Set<String> clearedChapters;

  /// 도감(§2.1) — 종 id → 역대 기록. **발견한 종만** 들어 있다.
  ///
  /// 보유 곤충에서 파생되는 집계라 별도 갱신 지점이 없다 —
  /// `SaveController._commit` 이 저장할 때마다 훑어서 채운다. 그래서
  /// 획득 경로(실시간 처치·오프라인 정산·짝짓기·서버 세이브 채택)를
  /// 하나도 빠뜨리지 않는다.
  final Map<String, DexEntry> dex;

  /// 이미 받은 도감 마일스톤 id 집합(`DexMilestone.id`). 중복 수령 방지.
  final Set<String> claimedDex;

  /// 도감 **보스 수집** 기록 — 잡아 본 사냥터 보스의 아트 id(`e01`·`n_final`).
  /// 난이도마다 따로 센다(2026-09-15 사장님 확정). 클리어 보상 기록
  /// (`clearedChapters`)과 따로 두는 이유: 아래 난이도로 내려가 잡으면 클리어
  /// 보상은 없지만 수집은 된다. 옛 클리어 기록은 `collectedBosses` 가 합쳐 읽는다.
  final Set<String> bossDex;

  /// 도감에 등록된(=한 번이라도 보유한) 종 수.
  int get dexDiscovered => dex.length;

  /// **도감 통달**(`UpgradeKind.bugBuff`)이 세는 수 = 보유 곤충 + 발견한 종(2026-10-14 사장님 확정). 상한 50 은
  /// `deriveStats` 가 자른다 — 예전엔 보유 곤충만 세서 곤충을 정수로 바꾸면 골드가 줄었다(1.0.21 핵심 반복과 충돌).
  /// 상한이 그대로라 50마리를 채운 계정·밸런스 시뮬(50 가정)·서버 골드 상한은 달라지지 않는다. 앱·서버 공용.
  int get bugBuffCount => bugs.length + dexDiscovered;

  /// 정복한 종 수. [needLevel] 은 `dex.json → conquerLevel`(설정을 모르므로
  /// 호출부가 넘긴다). 기준을 올리기 전 기록은 그대로 인정된다.
  int dexConqueredWith(int needLevel) =>
      dex.values.where((e) => e.conquered(needLevel)).length;

  /// 이색을 얻어 본 종 수. 수집 게임의 **제일 긴 목표**라 도감 머리에 띄운다.
  int get dexVariants => dex.values.where((e) => e.variantFound).length;

  /// 도감 전체에서의 **역대 최대 크기**(mm). 사이즈 랭킹의 근거.
  double get dexBestSizeMm {
    var best = 0.0;
    for (final e in dex.values) {
      if (e.maxSizeMm > best) best = e.maxSizeMm;
    }
    return best;
  }

  /// 부화기 슬롯 개수(젤리로 확장).
  final int incubatorCapacity;

  /// 부화기에서 부화 중인 알: bugId → 부화 완료 UTC 시각.
  final Map<String, DateTime> incubating;

  /// 짝짓기에 쓴 부모의 **재사용 가능 시각**: bugId → UTC.
  ///
  /// 부모는 짝짓기 중에도 잠기지 않으므로(스냅샷 저장), 텀이 없으면 잘 뽑힌
  /// 한 쌍만 만들어 두고 같은 급 자식을 슬롯이 도는 속도만큼 계속 찍어낼 수
  /// 있다. 스탯이 무한히 오르진 않지만(사이즈는 종 상한, 포텐셜은 5성 천장)
  /// 천장 개체가 소모품이 되어 **희소성이 사라진다**.
  ///
  /// 기본값 `{}` 인 **호환 필드**라 스키마 버전을 올리지 않는다 — 구버전 앱은
  /// 이 값을 모른 채 그대로 보존한다.
  final Map<String, DateTime> breedCooldowns;

  // ── 실물 경품 랭킹 이벤트(웨이브 방어전) ──────────────────────
  //
  // ⚠️ 아래 6개는 전부 **서버 소유 필드**다(`GameActions._serverOwnedKeys`).
  // 순위가 그대로 실물 상품이 되므로, 세이브를 고쳐 참가권을 채우거나 피로를
  // 지우면 이벤트가 통째로 무의미해진다 — 결투 티켓과 같은 이유(§2.7).
  // 앱에 있는 값은 **화면에 보여주기 위한 사본**이고, 어긋나면 서버가 옳다.

  /// 남은 대회 참가권.
  final int eventTickets;

  /// 마지막으로 일일 참가권을 지급받은 시각(UTC).
  final DateTime? eventTicketsAt;

  /// 출전 피로: bugId → **재출전 가능 시각**(UTC).
  final Map<String, DateTime> eventFatigue;

  /// 지금 기록이 속한 회차 키(`2026-W34`). 회차가 바뀌면 기록을 0 으로 본다.
  final String? eventRoundId;

  /// 이번 회차 최고 도달 웨이브 / 최고 점수(표시용 사본).
  final int eventBestWave;
  final int eventBestScore;

  /// **회차 종료 보상을 받은** 회차 id. 같은 회차를 두 번 받지 못하게 한다.
  ///
  /// 회차마다 하나씩만 기억하면 되는 이유: 지난 회차 보상은 **다음 회차가 열리기
  /// 전에** 받게 되어 있고(접속하면 바로 판정), 그보다 더 오래 안 켠 사람은
  /// 그 사이 회차가 이미 지나가 순위 조회 대상이 아니다.
  ///
  /// ⚠️ **서버 소유 필드**여야 한다 — 세이브를 고쳐 지우면 같은 회차 보상을
  /// 반복해서 받을 수 있다(`GameActions._serverOwnedKeys`).
  final String? eventRewardRound;

  /// 결투 **시즌 점수를 마지막으로 낸 시즌**(`seasonIdOf`, 예: `2026-09-28`).
  /// 서버가 결투 결과를 확정할 때 적는다(`pvp_season_scores` 에 기록한 시즌).
  /// 시즌이 끝난 뒤 이 값이 있으면 그 시즌 순위를 조회해 보상한다 — 결투를
  /// 안 한 유저에게 매주 순위 조회를 돌리지 않으려고 둔다. **서버 소유 필드.**
  final String? pvpScoreSeason;

  /// 결투 **시즌 순위 보상을 받은 시즌**. 같은 시즌을 두 번 받지 않게 한다.
  /// ⚠️ **서버 소유 필드** — 세이브를 고쳐 지우면 같은 보상을 반복해 받는다.
  final String? pvpRankRewardSeason;

  /// 결투 **방어 순서**(곤충 id 3개, 1·2·3번 순). 다른 유저가 나에게 도전하면 서버가
  /// **이 세이브에서** 스탯을 계산한다(2026-09-28 결투 개편).
  ///
  /// 예전엔 앱이 계산한 방어 스탯을 `defenders` 테이블에 직접 올렸고 서버가 그대로 믿었다 —
  /// 방어 스탯 위조 구멍. 이제 id 만 받고 편성 검증(`validateTeam`)과 같은 기준으로 서버가 만든다.
  /// 내 선택일 뿐이라 기기 소유(서버 소유 아님). 비어 있거나 무효하면 서버가 옛 방식으로 떨어진다.
  final List<String> pvpDefenseIds;

  /// 결투 **리그 순번**(0 = 브론즈 … 4 = 다이아). -1 = 아직 정해지지 않음(개편 전 세이브) —
  /// 그때는 트로피로 옛 등급을 유도한다([pvpLeagueOf]). 주간 결산에서 상위 20% 승급 · 하위 20% 강등
  /// (2026-09-29 사장님 확정). ⚠️ **서버 소유 필드** — 세이브를 고쳐 다이아로 올리면 순위 보상이 커진다.
  final int pvpLeague;

  /// 훈련소 — 곤충 id → 결투 능력치 단계(2026-09-29). 곤충이 사라지면 [_commit] 이 정리한다.
  final Map<String, Map<TrainStat, int>> duelTraining;

  /// 유저가 잠근 곤충(2026-10-02 — "장착 안 한 좋은 성충이 합성 재료로 사라진다" 문의).
  /// 합성·분해·자동 합성·자동 분해 재료에서 빠진다([pinnedBugIds]). 채집함 상한 정리에서는
  /// **약한 보호**(칸이 남는 만큼만 먼저 남긴다) — 무조건 지키면 잠금으로 상한을 우회한다(훈련과 같은 이유).
  /// 없는 곤충 id 는 [trimmedToStorage] 가 치운다.
  final Set<String> lockedBugIds;

  /// 훈련소 1칸에서 진행 중인 훈련(없으면 null).
  final TrainingJob? trainingJob;

  // ── 훈련 v2(2026-10-08, docs/design_training_v2.md) ─────────────────
  // 옛 [duelTraining]·[trainingJob]·곤충의 부위 강화는 **이전 원본으로 남는다**(구버전 호환·서버가 이전
  // 상한을 다시 계산하는 근거). 결투·펫 계산은 이 필드만 본다(train_points.dart).

  /// 곤충 id → 훈련 포인트 배분 기록([BugTrain]). 기록이 있으면 이전이 끝난 곤충이다.
  final Map<String, BugTrain> trainPoints;

  /// 훈련소 1칸 — 재료를 낸 포인트 찍기(없으면 null).
  final TrainPointJob? trainPointJob;

  /// 결투석 보유 수(오행석·기질석). ⚠️ `MaterialKind` 가 아니라 별도 맵이다(구버전 앱 크래시 방지).
  final Map<DuelStone, int> duelStones;

  int duelStoneCount(DuelStone k) => duelStones[k] ?? 0;

  // ── 심연(극한 이후 무한 층, 2026-09-28) ─────────────────────────────
  // 심연에 있는 동안 난이도는 극한, 스테이지는 극한 최종 사냥터로 고정된다(몬스터·보상은
  // 그 기준값 × 층 배율). 진행은 기기 권위 — 서버는 업로드마다 층 증가 상한을 건다.

  /// 극한 최종 보스를 잡아 심연이 열렸나. 줄어들지 않는 기록(서버가 저장본과 OR 로 합친다).
  final bool abyssUnlocked;

  /// 지금 심연에 있나(로드맵에서 극한 ↔ 심연을 오간다).
  final bool inAbyss;

  /// 이번 주 현재 층(1부터). 주가 바뀌면 1층으로(매주 새 경쟁 — 사장님 확정 A안).
  final int abyssFloor;

  /// [abyssFloor] 가 속한 주(`seasonIdOf` — 결투 시즌과 같은 일요일 24시 경계).
  final String? abyssWeek;

  /// 역대 최고 층 — 마일스톤(10층마다 첫 도달)과 프로필 표시. 줄어들지 않는다.
  final int abyssBest;

  /// 이번 주 **막힌 층 보스**에게 넣은 최대 피해(천분율 0~999). 층을 깨거나 주가 바뀌면 0.
  /// 주간 순위의 동률 판정 — 같은 층이면 벽 보스를 더 깎은 쪽이 위다(2026-09-29 사장님 확정).
  /// 오래 한 유저는 성장이 상한에 닿아 같은 층에 몰리는데, 그때 "먼저 도착"으로 가르면
  /// 월요일 자정에 달려야 이긴다 — 이 값이 도착 시간 대신 **전력**으로 가르게 한다.
  final int abyssBossBest;

  /// 심연 결정(2026-11-10, JSON `abC`) — 그 주에 10층 배수를 깰 때마다 받는다(`AbyssConfig.crystalsAt`).
  /// 강화 상한 돌파([upgradeCapUps])에만 쓴다. 기기가 들고, 서버가 깬 층만큼만 늘게 자른다.
  final int abyssCrystals;

  /// 이번 주에 깬 가장 높은 층(JSON `abWt`) — 결정은 이보다 높은 층을 깰 때만 받는다(쓰러져 내려갔다
  /// 같은 10층을 다시 깨며 결정을 또 받지 못하게). 주가 바뀌면 0.
  final int abyssWeekTop;

  /// 심연 포자(2026-11-12, JSON `abSp`) — 그 주에 처음 깬 층 보스·10층 역대 첫 도달(`AbyssLabConfig`). 심연 연구에만 쓴다.
  final int abyssSpores;

  /// 심연 연구 레벨(JSON `abRL`) — 일반 연구(`rsL`)와 따로(구버전이 모르는 연구 id 를 만나지 않게).
  final Map<String, int> abyssLabLevels;

  /// 진행 중인 심연 연구(JSON `abRS`) — 심연이 열리면 생기는 전용 1칸.
  final ResearchSlot? abyssLabSlot;

  /// 심연 각인 레벨(JSON `abI`, 2026-11-10) — 키 `attack`·`maxHp`·`defense`·`bossDamage` → 레벨. 결정으로 산다. 줄지 않는다(서버).
  final Map<String, int> abyssImprint;

  /// 이번 주 심연 축복(JSON `abBl`, 2026-12-28) — 층(10의 배수) → 카드 id. 주가 바뀌면 비운다([applyAbyssWeek]).
  final Map<String, String> abyssBlessings;

  /// 강화 갈림길 선택(JSON `upF` · `강화키@레벨` → 0·1)과 다시 고른 것이 켜지는 시각(`upFA`, UTC 초). 2026-12-28.
  final Map<String, int> upgradeForks;
  final Map<String, int> upgradeForkReadyAt;

  /// 강화 종류별 상한 돌파 단계(JSON `upCap`) — 한 단계 = 상한 +`capBreak.step` 레벨. 줄지 않는다(서버).
  final Map<UpgradeKind, int> upgradeCapUps;

  /// 주간 순위 점수를 마지막으로 기록한 주. **서버 소유**(조회를 점수 낸 사람만 돌리려고).
  final String? abyssScoreWeek;

  /// 진행도 랭킹에 마지막으로 적은 심연 값(`"주:층"`). **서버 소유**(2026-10-05) — 랭킹이 지금 층을 따르게 된 뒤
  /// 내려간 것도 적어야 하는데, 프로필을 매 업로드 쓰지 않으려고 바뀔 때만 쓴다.
  final String? abyssRankMark;

  /// 심연 층 **시간 예산의 기준 시각**(서버 소유). 층 하나 = `minSecondsPerFloor` 이고, 서버가 층을
  /// 인정할 때마다 그만큼 앞으로 민다. 업로드마다 경과 시간을 올림으로 재던 시절엔 1초마다 올리면
  /// 매번 한 층씩 늘어 300번에 305층이 됐다(2026-09-30 점검).
  final DateTime? abyssFloorAt;

  /// 젤리 업로드 **근거 없는 여유의 기준 시각**(서버 소유, 2026-10-23). 여유는 시간당 일정량만 차오르고
  /// 서버가 쓴 만큼 앞으로 민다([abyssFloorAt] 과 같은 결) — 업로드마다 정액(300)을 주던 시절엔 60초마다
  /// 올리는 세이브 편집이 하루 수십만 젤리가 됐다. null = 아직 쓴 적 없음(여유가 가득).
  final DateTime? jellySlackAt;

  /// 연구 표본 업로드 **드롭 여유의 기준 시각**(서버 소유, 2026-10-28) — [jellySlackAt] 과 같은 결.
  /// 여유(가장 큰 드롭 한 번)가 직전 업로드부터 1분에 걸쳐 차오르던 시절, 10초 만에 다시 올린 업로드의 정예 표본 1개가
  /// 잘렸다(운영 요약 `research … 표본 88 → 89 → 88`). 이제 이 시각부터 시간으로만 차오르고 쓴 만큼 민다. null = 가득.
  final DateTime? researchDropSlackAt;

  /// 분해 젤리 업로드 근거의 **서버 하루 기록**(서버 소유, 2026-10-23) — 날짜(`jSD`)와 그날 인정한 젤리(`jSN`).
  /// 하루 상한을 넘는 분해 근거는 세지 않는다(새 곤충을 넣었다 지우는 반복을 하루 몫으로 묶는다).
  final String? salvageJellyDay;
  final int salvageJellyCount;

  /// 가 본 최고 난이도(`topTier`)에 **처음 들어선 시각**(서버 소유, 2026-10-23). 서버가 다음 난이도를
  /// 인정할 때 적고, 그 난이도를 깨는 데 걸리는 최소 시간을 이 시각부터 잰다. null = 기록 전(옛 세이브).
  final DateTime? topTierAt;

  /// 업로드 골드 허용치 이월(서버 소유, 2026-10-13). 오래 쉬었다 돌아온 업로드가 방치 허용치를 다 쓰지
  /// 않으면 남은 몫을 [goldCarryUntil] 까지 다음 업로드로 넘긴다 — 앱 복귀 때 연결 확인 업로드가 방치
  /// 보상보다 먼저 서버에 닿으면, 몇 초 뒤 올라온 방치 보상 골드가 "0초 만에 번 돈"으로 잘렸다.
  final int goldCarry;
  final DateTime? goldCarryUntil;

  /// 펫 패시브 크기 재굴림의 **고르지 않은 결과**(2026-10-14 사장님 확정, JSON `pRr` = {b, r}) — 비용을 낸 뒤
  /// 새 값/지금 값을 고르기 전에 앱이 꺼져도 남는다(요정 재굴림과 같은 문법). 있으면 새로 굴리기 전에 먼저 고른다.
  final String? passiveRerollBug;
  final int? passiveRerollRoll;

  /// 주간 순위 보상을 판정한 주. **서버 소유** — 지우면 같은 주 보상을 반복해 받는다.
  final String? abyssRewardWeek;

  /// 대회 회차 뱃지(`champion:1`). 순위표에서 닉네임 옆에 붙는 표식이다.
  ///
  /// **실물을 받을 수 없는 해외 이용자에게 등가를 맞추는 축**이라, 세이브에만
  /// 있으면 의미가 없다 — 남이 봐야 자랑거리다. 서버가 지급하면서 `profiles`
  /// 에도 대표 뱃지를 써 순위표에 실린다.
  ///
  /// ⚠️ **서버 소유 필드**다. 세이브를 고쳐 챔피언 뱃지를 달 수 있으면
  /// 표식의 값어치가 통째로 사라진다.
  final Set<String> eventBadges;

  /// 난이도 회차. **0 = 쉬움**, 1 = 보통, 2 = 어려움, 3 = 극한.
  ///
  /// 스테이지 1000 을 깨면 스테이지만 1 로 돌아가고 이 값이 1 오른다
  /// (`docs/design_difficulty_loop.md`). 업그레이드·장비·곤충·재화는 그대로
  /// 이어진다 — 초기화하면 회차 전환이 손실로 느껴져 아무도 안 넘어간다.
  ///
  /// ⚠️ 기본값이 있는 **호환 필드**라 스키마 버전을 올리지 않는다(§4).
  /// 구버전 앱이 이 세이브를 읽으면 0(쉬움)으로 보고 스테이지만 이어간다 —
  /// 진행이 깨지지는 않는다.
  final int difficultyTier;

  /// **가 본 가장 높은 난이도**(2026-09-15). 지금 난이도([difficultyTier])는 이보다
  /// 낮을 수 있다 — 로드맵에서 아래 난이도로 내려갈 수 있다. 성장 축 초기화는
  /// 이 값을 **넘어서는** 난이도에 처음 들어설 때만 한다(`tier_progress.dart`).
  /// 읽을 때 [difficultyTier] 보다 작으면 그 값으로 올린다(옛 세이브).
  final int maxTierReached;

  /// 지금 사냥터에 들어온 뒤 잡은 몬스터 수 — 보스 도전 게이지(2026-09-14).
  /// 보스를 깨고 다음 사냥터로 가면 0 으로. 호환 필드(없으면 0).
  final int zoneKills;

  /// 사냥터 구조 세대. [kZoneEpoch] 보다 낮으면 로드 시 진행도를 처음으로
  /// 되돌린다(사장님 확정: 기존 유저도 사냥터 1 부터. 강화·장비는 남으니
  /// 빠르게 뚫고 올라간다). 스키마 버전을 올리지 않는 이유는 구버전 앱이
  /// 서버 세이브를 못 읽고 죽지 않게 하기 위해서다(§4 호환 필드 규칙).
  final int zoneEpoch;

  /// 운영자가 **닉네임 변경을 요구**했는가(2026-09-02).
  ///
  /// 부적절한 닉네임은 등록을 막기 **전에** 만들어진 것이 남아 있고, 화면에서
  /// 가려도(`ChatRules.maskNickname` → "이용자") 그 유저 자신은 계속 쓴다.
  /// 이 플래그가 서면 앱이 **닫을 수 없는 변경 창**을 띄우고, 변경은 무료다.
  ///
  /// ⚠️ **서버 소유 필드**(`GameActions._serverOwnedKeys`)여야 한다 — 닉네임
  /// 자체는 서버 소유가 아니라서, 서버가 지워 봐야 앱이 다음 업로드에 옛
  /// 이름을 다시 올린다. 플래그를 서버가 쥐고 있어야 요구가 유지된다.
  /// 새 이름이 규칙을 통과해 올라오면 서버가 플래그를 내린다.
  final bool renameRequired;

  /// 지금 이 계정을 쥐고 있는 기기의 접속 표식(2026-10-03, 1.0.16 — 한 기기만 접속).
  ///
  /// 앱은 켤 때 `/session/claim` 으로 새 표식을 받고, 주기 업로드(`/save`)에 실어 보낸다.
  /// 서버는 표식이 다른 업로드를 거절한다(409 `session_taken`) — 두 기기를 같이 켜 두면
  /// 나중에 올린 쪽이 다른 기기의 진행을 통째로 덮고, 골드가 상한에 잘려 줄었다
  /// (2026-10-03 운영 요약 `골드 ×2`). 빈 문자열 = 아직 아무도 쥐지 않음(통과).
  ///
  /// ⚠️ **서버 소유 필드**(`GameActions._serverOwnedKeys`) — 앱이 올린 값은 무시된다.
  final String activeSession;

  /// 희귀 천장(§2.1, 2026-08-31) — 희귀 이상을 얻지 못한 채 처치한 몬스터 수.
  /// `RunConfig.rarePityKills` 에 닿으면 다음 드롭이 희귀 이상으로 보장된다.
  /// 순수 RNG 만 두면 운 나쁜 유저는 전설을 영영 못 본다(수집 게임의 최악).
  final int rarePity;

  /// 알 뽑기 천장 — 영웅+ 없이 뽑은 횟수(`PetConfig.gachaEpicPity`).
  final int gachaPity;

  /// [bugId] 가 [now] 기준으로 아직 출전 피로 중인가.
  bool eventOnFatigue(String bugId, DateTime now) {
    final until = eventFatigue[bugId];
    return until != null && now.isBefore(until);
  }

  /// 만료된 피로를 걷어낸 맵 — 세이브가 무한히 커지지 않게 한다.
  Map<String, DateTime> prunedEventFatigue(DateTime now) => {
    for (final e in eventFatigue.entries)
      if (now.isBefore(e.value)) e.key: e.value,
  };

  /// [roundId] 기준 최고 기록(회차가 다르면 0 — 지난 회차 기록을 끌고 오지 않는다).
  int eventBestScoreIn(String roundId) =>
      eventRoundId == roundId ? eventBestScore : 0;

  /// [bugId] 가 [now] 기준으로 아직 짝짓기 쿨다운 중인가.
  bool breedOnCooldown(String bugId, DateTime now) {
    final until = breedCooldowns[bugId];
    return until != null && now.isBefore(until);
  }

  /// 만료된 쿨다운을 걷어낸 맵 — 세이브가 무한히 커지지 않게 한다.
  Map<String, DateTime> prunedBreedCooldowns(DateTime now) => {
    for (final e in breedCooldowns.entries)
      if (now.isBefore(e.value)) e.key: e.value,
  };

  /// 비동기 PvP(곤충 결투) 트로피 점수.
  final int pvpTrophies;

  /// 결투에서 KO된 곤충: bugId → 회복 완료 UTC 시각. 회복 전엔 결투 편성 불가.
  final Map<String, DateTime> injured;

  /// 승급 보상을 이미 받은 리그 id 집합(리그당 1회).
  final Set<String> claimedLeagues;

  /// 현재 시즌 시작 UTC 시각. null이면 로드 시 now로 초기화.
  final DateTime? seasonStartedAt;

  /// 이번 시즌 최고 도달 트로피(시즌 보상 산정 기준).
  final int seasonPeakTrophies;

  /// 진행 중인 브리딩 슬롯(산란 타이머).
  final List<BreedingSlot> breeding;

  /// 브리딩 슬롯 개수(젤리로 확장).
  final int breedingCapacity;

  /// 채집함 칸 수 = 보유 가능한 곤충 최대 마리 수(젤리로 확장, pets.json 상한).
  ///
  /// 가득 차면 새 곤충은 **획득되지 않는다**(드롭 스킵). 이 상한이 세이브
  /// 크기의 유일한 방어선이다 — §2.1, [kDefaultStorageCapacity] 주석 참조.
  final int storageCapacity;

  /// 보유 곤충이 칸 수를 채웠는지(= 새 곤충을 받을 수 없음).
  bool get storageFull => storageUsed >= storageCapacity;

  /// 남은 채집함 칸 수(0 이상).
  int get storageFree {
    final free = storageCapacity - storageUsed;
    return free < 0 ? 0 : free;
  }

  /// 채집함에 **받을 최소 등급**. [Grade.common] 이면 전부 받는다(기본).
  ///
  /// 미달 등급은 채집함에 들어오지 않고 **자동 방생**되어 재료로 환산된다
  /// (§2.1). 칸이 50~100개뿐이라, 필터가 없으면 후반에 일반 곤충이 칸을
  /// 채워 정작 쓸 개체가 안 들어온다 — 그때마다 손으로 분해해야 했다.
  ///
  /// ⚠️ 보상을 **젤리로 주지 않는다.** 젤리는 프리미엄 재화(§2.6)라, 자동으로
  /// 찍히면 방치만 해도 젤리가 쌓여 IAP 가 무의미해진다. 손으로 하는 분해
  /// (`disassembleBug`)는 젤리 그대로 — 그쪽은 사람의 손이 병목이라 안전하다.
  final Grade bugFilterMinGrade;

  /// 이 등급의 곤충을 채집함에 넣을지. false 면 자동 방생 대상.
  bool acceptsGrade(Grade g) => g.index >= bugFilterMinGrade.index;

  /// 도감 JSON → 맵. 모양이 어긋난 항목은 조용히 버린다 — 도감은 **파생
  /// 집계**라 잘못 저장돼도 다음 커밋에 다시 채워진다. 세이브가 안 열리는
  /// 것보다 낫다([[bugchamp-save-parser-hardening]] 과 같은 원칙).
  static Map<String, DexEntry> _dexFromJson(Object? raw) {
    if (raw is! Map) return const {};
    final out = <String, DexEntry>{};
    for (final e in raw.entries) {
      final k = e.key;
      final v = e.value;
      if (k is! String || v is! Map) continue;
      out[k] = DexEntry.fromJson(Map<String, dynamic>.from(v));
    }
    return out;
  }

  /// 등급 키 → [Grade]. 모르는 값이면 [Grade.common](= 필터 없음).
  static Grade _gradeOrCommon(Object? raw) {
    if (raw is! String) return Grade.common;
    for (final g in Grade.values) {
      if (g.key == raw) return g;
    }
    return Grade.common;
  }

  /// 장착 중이거나 부화기에 들어 있어 **상한 정리에서 보호되는** 곤충 id.
  /// 소멸 후보에서 빼는 곤충 — 장착 중 · 부화 중 · **훈련한 곤충 · 훈련 중인 곤충**(2026-09-29).
  /// 재료·시간을 들인 곤충이 합성·방생으로 조용히 사라지면 그게 곧 클레임이다.
  Set<String> get pinnedBugIds => {
    ...equippedBugIds,
    ...incubating.keys,
    ...duelTraining.keys,
    ?trainingJob?.bugId,
    // 훈련 v2 — 찍은 포인트 1↑ · 찍는 중 · 다시 찍기 대기(design_training_v2.md §5).
    for (final e in trainPoints.entries)
      if (e.value.allocated > 0 || e.value.paid > 0 || e.value.pending != null)
        e.key,
    ?trainPointJob?.bugId,
    ...lockedBugIds,
    // 왕중왕전 표본·참가 중인 곤충(2026-11-10) — 재료·방생에서 뺀다.
    ...kotkLockedBugIds,
    // 왕관 우승 곤충(2026-11-16 점검 — 키우지 않은 우승 곤충이 추출·먹이 재료로 사라질 수 있었다).
    ...kotkChampBugs,
  };

  /// 곤충 목록을 [storageCapacity] 이하로 줄인 세이브(초과분 폐기).
  ///
  /// 상한 내면 자기 자신을 그대로 돌려준다. 구버전 앱·조작된 업로드가 상한을
  /// 넘긴 세이브를 올려도 서버가 이걸로 잘라 세이브 비대화를 원천 차단한다.
  SaveGame trimmedToStorage() {
    if (storageUsed <= storageCapacity) {
      // 잠금 목록에 없는 곤충 id 가 남아 있으면 치운다(세이브 크기·조작 업로드 방어).
      if (lockedBugIds.isEmpty) return this;
      final ids = {for (final b in bugs) b.id};
      return lockedBugIds.every(ids.contains)
          ? this
          : copyWith(lockedBugIds: lockedBugIds.intersection(ids));
    }
    final keep = keepBugIds(
      [
        for (final b in bugs)
          (
            id: b.id,
            level: b.level,
            tier: b.breakthroughTier,
            potential: b.potential,
            size: b.sizeMm,
            variant: b.variant != BugVariant.none,
          ),
      ],
      // 표본은 칸 밖이다 — 상한에 표본 수를 더하고 늘 남긴다.
      capacity: storageCapacity + specimenCount,
      // 훈련 기록·잠금은 약한 보호 — [keepBugIds] 의 `preferred` 참조.
      pinned: {
        ...retiredBugs,
        ...kotkChampBugs,
        ...equippedBugIds,
        ...incubating.keys,
        ?trainingJob?.bugId,
        ?trainPointJob?.bugId,
      },
      preferred: {...duelTraining.keys, ...trainPoints.keys, ...lockedBugIds},
    );
    return copyWith(
      bugs: [
        for (final b in bugs)
          if (keep.contains(b.id)) b,
      ],
      // 사라진 곤충의 훈련 기록도 치운다 — 남겨 두면 세이브만 커진다.
      duelTraining: {
        for (final e in duelTraining.entries)
          if (keep.contains(e.key)) e.key: e.value,
      },
      trainPoints: {
        for (final e in trainPoints.entries)
          if (keep.contains(e.key)) e.key: e.value,
      },
      lockedBugIds: lockedBugIds.intersection(keep),
    );
  }

  // ── 결투 티켓(2026-08) ──
  //
  // **스키마 버전을 올리지 않았다** — `storageCapacity` 와 같은 이유다.
  // 없으면 기본값으로 읽히는 호환 필드라 구/신 버전이 서로의 세이브를 그대로
  // 읽는다. 버전을 올리면 서버가 새 세이브를 저장하는 순간 스토어의 구버전
  // 앱이 "다운그레이드 불가"로 죽는다(kDefaultStorageCapacity 주석 참조).

  /// 남은 결투 티켓. **화면에 쓸 값은 이 필드가 아니라** `regenTickets(...)` 의
  /// 결과다 — 저장된 값은 [ticketsAt] 이후 충전분이 반영되지 않은 원본이다.
  ///
  /// 서버 소유 필드(`GameActions._serverOwnedKeys`) — 세이브를 편집해 판수를
  /// 늘리면 티켓 제한 자체가 무의미해지므로 업로드 때 서버 값으로 덮는다.
  final int pvpTickets;

  /// 자연 충전 기준시각(UTC). null이면 "지금부터" 로 취급한다.
  final DateTime? ticketsAt;

  // ── 장비 · 공방 · 스킬 (2026-08) ─────────────────────────────
  //
  // **스키마 버전을 올리지 않는다.** 없으면 기본값으로 읽히는 호환 필드다 —
  // 올리면 서버가 새 세이브를 저장하는 순간 스토어의 구버전 앱이
  // "다운그레이드 불가"로 죽는다.

  /// 부위별로 **낀 것 1개**. 가방이 없으므로 세이브에 남는 장비는 최대 8개다
  /// — 제련은 초당 수십 개를 찍어낼 수 있어, 다 저장했다면 2026-07 의
  /// 세이브 비대화(곤충 3만 마리 = 13.6MB)가 그대로 재현됐을 것이다.
  final Map<EquipSlot, EquipItem> equippedItems;

  /// 모루 위에 쌓인 **아직 안 본** 제련 결과. 최대 [kMaxForgeStack] 개.
  final List<EquipItem> forgeStack;

  /// 보유한 스킬의 레벨(`skillId` → 레벨). 없으면 미보유.
  final Map<String, int> skillLevels;

  /// 장착한 스킬 id. **액티브·패시브 공용** — 칸을 나누면 선택이 사라진다.
  /// 칸 수는 처음 가 본 최고 난이도로 열린다(`SkillConfig.slotsFor`).
  final List<String> equippedSkills;

  /// 스킬 조각(`skillId` → 개수) — 해금·수련 재료(CLAUDE.md §2.8).
  ///
  /// ⚠️ 새 `MaterialKind` 로 만들지 않는다. 구버전 앱이 모르는 재료 키에서
  /// 크래시가 났다 — 별도 필드면 구버전은 필드째 무시한다.
  final Map<String, int> skillShards;

  /// 연구소(2026-10-22) — 연구 id → 완료 레벨. 새 `MaterialKind` 가 아니라 별도 필드(구버전 크래시 방지).
  final Map<String, int> researchLevels;

  /// 갈림길 교리(2026-11-16, JSON `rsD`) — 켜진 교리(짝 id → 교리 id). **서버 소유**(`/research/doctrine` 만 바꾼다).
  final Map<String, String> researchDoctrines;

  /// 바꾸는 중인 교리(JSON `rsDP` 짝 id → 교리 id · `rsDT` 짝 id → 켜지는 시각 ms). 그동안 그 짝은 효과가 없다.
  /// 시각이 지나면 [settleDoctrines] 가 [researchDoctrines] 로 옮긴다(앱·서버 같은 함수). 서버 소유.
  final Map<String, String> researchDoctrinePending;

  /// 최근에 시작한 연구의 방법(`연구:레벨` → [ResearchMode] 번호, JSON `rsM`, 2026-12-28) — 보통은 안 적는다.
  final Map<String, int> researchModes;

  /// 찾는 곤충(종 id, JSON `wW`, 2026-12-28 사장님 확정) — 야생 알에서 이 종이 더 자주 나온다(`run_config.json → wildWishChance`).
  final String? wildWish;
  final Map<String, int> researchDoctrineAt;

  /// 키스톤 "출정 프리셋"(2026-11-16, JSON `dPs`) — 저장해 둔 출정 명단(최대 3벌, 곤충 id 3개씩). 기기 설정.
  final List<List<String>> duelPresets;

  /// 키스톤 켜기(2026-11-16) — 자동 강화(`kAU`) · 별 강화 자동 시작(`kAS`) · 매일 무료 자동 받기(`kAD`). 기기 설정.
  final bool autoUpgradeOn;
  final bool autoStarOn;
  final bool autoDailyOn;

  /// 진행 중인 연구 칸들.
  final List<ResearchSlot> researchSlots;

  /// 연구 표본(연구 재료).
  final int researchSamples;

  /// 젤리로 산 연구 칸 수.
  final int researchSlotsBought;

  /// 연구 패스 만료 시각.
  final DateTime? researchPassExpiresAt;

  /// [now] 에 연구 패스가 켜져 있는가.
  bool researchPassActive(DateTime now) =>
      researchPassExpiresAt != null && now.isBefore(researchPassExpiresAt!);

  /// 곤충 정수(종 id → 개수) — 개체 등급 올리기 재료(2026-10-11, docs/design_individual_grade.md).
  /// 애벌레 이상 곤충을 정수로 바꿔 모은다. ⚠️ 새 `MaterialKind` 가 아니다(구버전 크래시, skillShards 와 같은 이유).
  final Map<String, int> essence;

  /// 양분 통(종 id → 희귀도 양분, 2026-11-14 사장님 확정, 1.0.29) — 곤충을 추출하면 쌓이고, 같은 종 곤충의 희귀도 올리기에 넣는다.
  /// 단위는 곤충 양분 게이지(`rw`)와 같다(추출한 곤충의 "먹이면 채우는 양" — `bugFeedValue`). 등급용은 [essence] 가 받는다.
  final Map<String, int> nutrients;

  /// 성장물약 개수 — 등급 올리기에 넣으면 새 롤에 1개당 +3점(`potionRollBonus`).
  final int growthPotions;

  /// 성장물약 젤리 구매 하루 기록(기기 날짜 키 · 그날 산 개수) — 하루 상한(`potionDailyBuy`).
  final String? potionBuyDay;
  final int potionBuyCount;

  /// 알 뽑기 **전설 천장** — 전설(포텐셜 5) 없이 뽑은 횟수(`IndividualGradeConfig.gachaLegendPity`, 2026-10-12).
  /// 개체 등급이 켜져 있을 때만 센다. JSON `gLp`.
  final int gachaLegendPity;

  /// 성장물약 업로드 검사의 **서버 하루 기록**(서버 소유 — `GameActions._serverOwnedKeys`, 2026-10-12).
  /// 서버 날짜 · 그날 인정한 젤리 구매 수 · 그날 인정한 확률 드롭 수. 기기는 쓰지 않는다.
  final String? potionSrvDay;
  final int potionSrvBought;
  final int potionSrvDrops;

  /// 등급 만능 조각(`Grade.key` → 개수) — 같은 등급 조각 10개를 올려 만든 한 단계
  /// 위 등급의 조각. 그 등급 스킬 아무 데나 1:1 로 쓴다(§2.8).
  final Map<String, int> skillGradeShards;

  /// [g] 등급 만능 조각 수.
  int gradeShards(Grade g) => skillGradeShards[g.key] ?? 0;

  /// 수련 중인 스킬(한 번에 하나). 끝나는 시각과 한 쌍이다.
  final String? skillTrainingId;
  final DateTime? skillTrainingEndsAt;

  /// 스킬 뽑기 천장 카운터 — 천장 등급이 나오면 0.
  final int skillGachaPity;

  /// 하루 사용 기록(무료 뽑기·소탕)의 날짜 키. 날짜가 바뀌면 둘 다 0 으로 본다.
  final String? skillDayKey;
  final int skillFreeDrawsUsed;
  final int skillSweepsUsed;

  /// 홈 스킬 바 자동발동(기본 켜짐). 효율 벌칙은 없다(§2.8).
  final bool skillAutoCast;

  /// 스킬 재미 요소(목표·보스 세트·갈림길·연계·효과 색 — JSON `skX`, 2026-12-28).
  final SkillExtras skillExtras;

  /// 요정 시스템 전체(docs/design_fairy.md) — 필드 하나로 둔다(구버전 호환 목록이 한 줄이 되게).
  /// 규칙은 `fairy_progress.dart`. feat 15 부터.
  final FairyState fairy;

  /// 공방 등급(0부터). 등급 확률 창의 위치를 정한다.
  final int forgeLevel;

  /// 공방 초월 단계(0~5, 2026-10-10 사장님 확정). 공방 최대 레벨에서 초월하면 장비가 전부 사라지고 공방 레벨이
  /// 0(풀잎)부터 다시 — 등급 확률은 평소처럼 공방 레벨을 따른다. 대신 모든 등급의 옵션 최대치가 단계마다 오른다
  /// (`ForgeConfig.transcendMaxMult`). 기기 권위 — 구버전 업로드는 서버가 저장본 값을 지킨다(feat 22).
  final int forgeTranscend;

  /// 진행 중인 공방 초월이 끝나는 시각(UTC, 2026-10-12 사장님 확정). null 이면 진행 중이 아니다.
  /// 초월을 누르면 화석·장비·모루·공방 레벨은 바로 정리되고, [forgeTranscend] 는 이 시각이 지나 수령할 때 +1 이다
  /// (`forge_transcend.dart`). JSON `ftAt` — 기기 권위, 구버전 업로드는 서버가 저장본 값을 지킨다(feat 25).
  final DateTime? forgeTranscendAt;

  /// 다음 등급업에 부어둔 골드 **칸 수**(0~`levelUpSteps`).
  /// 한 번에 다 못 내도 조금씩 부어둘 수 있게 나눠 받는다.
  final int forgeSteps;

  /// 칸을 다 채운 뒤 등급업이 끝나는 시각(UTC). null 이면 진행 중이 아니다.
  final DateTime? forgeUpAt;

  /// 자동 제련이 노리는 옵션. 비어 있으면 전투력 비교만 한다.
  final Set<ItemOptionKind> autoForgeOptions;

  /// 제련 필터 — **받을 최소 등급**(0=전부). 미만은 모루에 쌓지 않고 버린다.
  ///
  /// 능력치 필터만 있던 시절엔 원하는 옵션이 붙은 **풀잎**이 10칸을 채웠다.
  /// 옵션은 맞는데 수치가 배율(x1.0)에 눌려 쓸모가 없다 — 거를 축이 없었다.
  final int autoForgeMinTier;

  /// 망치질 한 번에 뽑을 개수 — 유저가 고른 값. **0 = 해금된 최대**.
  ///
  /// 실제 개수는 `min(이 값, ForgeConfig.autoStrikes(...))` 다. 상한은 챕터로
  /// 열리므로 여기에 큰 값을 적어 두어도 해금 전에는 늘지 않는다 —
  /// 세이브를 손으로 고쳐도 챕터를 건너뛸 수 없다.
  ///
  /// 기본이 0(=상한)인 이유: 고른 적 없는 기존 유저의 체감이 바뀌면 안 된다.
  final int autoForgeStrikes;

  /// 모루 칸을 젤리로 몇 번 넓혔나(0 = 기본 10칸).
  ///
  /// ⚠️ 모루는 **가방이 아니다** — 넓힐수록 세이브가 커진다(장비 1개 ≈ 옵션 2개).
  /// `ForgeConfig.stackExpandMax` 가 방어선이고, 앱·서버 양쪽이 그걸 본다.
  final int forgeStackBought;

  /// 망치질 가속이 끝나는 시각(없으면 가속 중이 아님).
  final DateTime? forgeRushUntil;

  /// 목표를 찾으면 멈춘다. **기본값 true** — 아니면 원하는 걸 뽑고도
  /// 화석 조각을 계속 태운다.
  final bool autoForgeStopOnHit;

  /// 하루 상한이 걸린 광고의 기능별 오늘 시청 횟수([kAdFeaturePvpTicket] 등).
  /// [adUseDate] 가 오늘이 아니면 전부 0으로 본다(날짜가 바뀌면 자동 리셋).
  final Map<String, int> adUseCounts;

  /// [adUseCounts] 가 기록된 날짜('yyyy-MM-dd', 로컬 기준 `dailyDateKey`).
  final String? adUseDate;

  /// 깜짝선물 **무료 2배**를 오늘 몇 번 썼는지 — [giftDoubleDate] 기준.
  ///
  /// ⚠️ [adUseCounts] 에 넣으면 안 된다. 그 맵은 **서버 소유 필드**라(티켓 광고
  /// 위조 방지) 업로드 병합 때 서버 값으로 통째로 덮이는데, 선물 수령은 서버를
  /// 거치지 않아 서버가 이 카운트를 모른다 — 매 업로드마다 리셋되어 하루 상한이
  /// 무력해진다(출시 전 감사에서 발견 2026-08-20).
  final String? giftDoubleDate;
  final int giftDoubleCount;

  /// 오늘 무료 2배를 몇 번 썼는가(날짜가 다르면 0).
  int giftDoublesUsed(String today) =>
      giftDoubleDate == today ? giftDoubleCount : 0;

  /// [today] 기준 [feature] 광고를 오늘 몇 번 봤는지(날짜가 다르면 0).
  int adUseCount(String feature, String today) =>
      adUseDate == today ? (adUseCounts[feature] ?? 0) : 0;

  // ── 공지 · 리뷰(2026-08-07) ──

  /// 마지막으로 읽은 공지 id. 이 값보다 큰 id 가 있으면 "새 공지"다.
  ///
  /// 읽은 id 집합이 아니라 **최댓값 하나만** 쓴다 — 공지 id 는 증가하는
  /// 일련번호라 이걸로 충분하고, 집합은 해가 갈수록 세이브에 계속 쌓인다.
  final int lastReadNoticeId;

  /// 스토어 리뷰를 이미 한 번 요청했는지(중복 요청 방지).
  ///
  /// ⚠️ **리뷰 작성 여부가 아니다.** 스토어 API 는 유저가 실제로 썼는지,
  /// 별점이 몇 개인지 앱에 알려주지 않는다. 그래서 리뷰에 보상을 걸 수 없고
  /// (걸어도 검증 불가), 플레이·앱스토어 정책도 이를 금지한다.
  final bool reviewAsked;

  /// 게임 안 리뷰 창을 **마지막으로 띄운 난이도**(-1 = 아직, 2026-10-02 사장님 — 난이도마다 다시 묻는다).
  /// 첫 사냥터 보스를 깨면, 이 값보다 높은 난이도에서 처음 깼을 때만 묻는다(같은 난이도에서 반복 안 함).
  final int reviewPromptTier;

  /// 리뷰 창에서 "게임 평가하기"를 눌러 스토어를 연 적이 있나 — 열었으면 더 묻지 않는다.
  /// (스토어는 작성 여부를 알려주지 않는다. 연 것을 쓴 것으로 본다.)
  final bool reviewOpened;

  /// 암컷 곤충 크기를 암컷 범위로 옮겼는가(JSON `sxm`, 2026-10-24 §12 암수) — 한 번만 옮긴다(`migrateFemaleSizes`).
  final bool sexSizeMigrated;

  /// [noticeId] 가 아직 안 읽은 새 공지인지.
  bool isNewNotice(int noticeId) => noticeId > lastReadNoticeId;

  // ── 인앱결제 상태(v16) ──
  /// 광고 제거 구매 여부(강제 광고만 제거, 보상형 광고는 유지).
  final bool adsRemoved;

  /// 무한 버프 패스 만료 시각(UTC). null/과거면 없음.
  ///
  /// 곤충학자 패스(`passExpiresAt`)와 **별도 상품**이라 칸을 나눈다 — 하나로
  /// 합치면 한쪽만 산 사람에게 다른 쪽 혜택이 딸려간다.
  final DateTime? buffPassExpiresAt;

  /// 스타터 패키지 구매 여부(계정당 1회).
  final bool starterBought;

  /// 산 **계정당 1회 묶음**(`IapType.oncePack`) 상품 id(2026-10, 요정·스킬 입문 패키지).
  ///
  /// ⚠️ **서버 소유 필드**(`GameActions._serverOwnedKeys`) — 지우면 다시 살 수 있다.
  /// 스타터는 옛 칸([starterBought])을 그대로 쓴다(옮기면 기존 구매자 기록이 갈린다).
  final Set<String> boughtOnce;

  /// 요정·스킬 성장 패스 만료 시각(UTC). null/과거면 없음. **서버 소유 필드**.
  final DateTime? growthPassExpiresAt;

  /// 주 1회 묶음(`IapType.weekly`)을 마지막으로 산 주(상품 id → 주 id, 결투 시즌과 같은
  /// 월 09시 경계 — `iapWeekId`). **서버 소유 필드**. 앱이 구매 **전에** 이 값으로 버튼을 막는다.
  final Map<String, String> weeklyBought;

  /// 결제 유도 상품 3종(성장 기금 · 젤리 저금통 · 출석 패스, 2026-11-18)의 기록 — JSON `ofr`.
  /// 키·읽는 법은 `offers.dart`. **서버 소유 필드**(결제·서버 행동 `/offer/claim` 만 바꾼다).
  final Map<String, String> offers;

  /// 성장 패스가 살아 있는가.
  bool growthPassActive(DateTime now) =>
      growthPassExpiresAt != null && growthPassExpiresAt!.isAfter(now);

  /// 보유 스킨 id 집합(코스메틱 — 스탯 영향 없음).
  final Set<String> ownedSkins;

  /// 곤충학자 패스 만료 시각(UTC). null/과거면 미보유.
  final DateTime? passExpiresAt;

  /// 이미 지급 처리한 스토어 구매 식별자들(중복 지급 방지).
  ///
  /// 스토어 구매는 **스트림으로 여러 번 전달될 수 있다**(앱 재시작 시 미완료
  /// 구매 재전달, `restorePurchases()` 재전달 등). 지급 전에 여기 있는지
  /// 확인하고, 지급 후 추가한다. 소모성(젤리)도 구매마다 식별자가 달라
  /// 재구매는 정상 동작한다.
  final Set<String> redeemedPurchases;

  /// 채팅에서 차단한 사용자 id 집합.
  ///
  /// 차단은 **기기 로컬**로 처리한다 — 차단당한 쪽이 알 수 없고(보복 방지),
  /// 서버 왕복 없이 즉시 반영된다. 구글 플레이 UGC 정책의 '차단 수단' 요건.
  /// 닉네임이 아니라 계정 id 기준(닉네임은 바꿀 수 있으므로).
  final Set<String> blockedUserIds;

  /// [userId] 의 메시지를 숨겨야 하는지.
  bool isBlocked(String userId) => blockedUserIds.contains(userId);

  /// [now] 기준 패스가 유효한지.
  bool passActive(DateTime now) =>
      passExpiresAt != null && now.isBefore(passExpiresAt!);

  /// 강제 광고를 숨겨야 하는지(광고제거 구매 또는 패스 보유).
  bool adsHidden(DateTime now) => adsRemoved || passActive(now);

  /// 무한 버프 패스가 살아 있는가.
  bool buffPassActive(DateTime now) =>
      buffPassExpiresAt != null && buffPassExpiresAt!.isAfter(now);

  /// 패스(곤충학자 또는 무한버프) 보유자인가.
  ///
  /// 깜짝선물 **자동수령 + 2배 무제한**의 기준이다. 둘 중 아무거나 있으면
  /// 적용한다 — 하나만 산 사람이 "왜 나는 안 되지"를 겪지 않게.
  bool anyPassActive(DateTime now) => passActive(now) || buffPassActive(now);

  int missionClaimCount(String id) => missionClaims[id] ?? 0;
  int missionProgressCount(String id) => missionProgress[id] ?? 0;

  /// [bugId] 의 회복 완료 시각(부상 중이 아니면 null).
  DateTime? injuredUntil(String bugId) => injured[bugId];

  /// [now] 기준 [bugId] 가 아직 회복 중인지.
  bool isInjured(String bugId, DateTime now) {
    final until = injured[bugId];
    return until != null && now.isBefore(until);
  }

  factory SaveGame.initial({DateTime? createdAt}) => SaveGame(
    schemaVersion: kSaveSchemaVersion,
    // 새 세이브는 암컷 크기 새 규칙으로 태어난다(2026-10-24 §12 암수).
    sexSizeMigrated: true,
    bugs: const [],
    materials: const {},
    installations: const [],
    unlockedFieldIds: const {'oak_forest'},
    createdAt: (createdAt ?? DateTime.now()).toUtc(),
    lastSeen: (createdAt ?? DateTime.now()).toUtc(),
    gold: 0,
    xp: 0,
    level: 1,
    upgradeLevels: const {},
    stageNumber: 1,
    nickname: kDefaultNickname,
    buffExpiry: const {},
    missionProgress: const {},
    missionClaims: const {},
    equippedBugIds: const [],
    dailyClaims: const {},
    gifts: const [],
    clearedChapters: const {},
    dex: const {},
    claimedDex: const {},
    bossDex: const {},
    incubatorCapacity: 1,
    incubating: const {},
    breedCooldowns: const {},
    eventTickets: 0,
    eventFatigue: const {},
    pvpTrophies: 0,
    injured: const {},
    claimedLeagues: const {},
    seasonStartedAt: (createdAt ?? DateTime.now()).toUtc(),
    seasonPeakTrophies: 0,
    breeding: const [],
    breedingCapacity: 1,
    storageCapacity: kDefaultStorageCapacity,
    pvpTickets: kDefaultPvpTickets,
    ticketsAt: (createdAt ?? DateTime.now()).toUtc(),
    adUseCounts: const {},
    giftDoubleCount: 0,
    equippedItems: const {},
    forgeStack: const [],
    skillLevels: const {},
    equippedSkills: const [],
    forgeLevel: 0,
    forgeTranscend: 0,
    forgeSteps: 0,
    autoForgeOptions: const {},
    autoForgeMinTier: 0,
    autoForgeStrikes: 0,
    forgeStackBought: 0,
    autoForgeStopOnHit: true,
    adsRemoved: false,
    buffPassExpiresAt: null,
    starterBought: false,
    ownedSkins: const {},
    redeemedPurchases: const {},
    blockedUserIds: const {},
    bugFilterMinGrade: Grade.common,
  );

  SaveGame copyWith({
    DateTime? createdAt,
    List<IndividualBug>? bugs,
    Map<MaterialKind, int>? materials,
    List<TrapInstallation>? installations,
    Set<String>? unlockedFieldIds,
    DateTime? lastSeen,
    int? saveRev,
    int? capTier,
    int? capStage,
    bool clearClimbCap = false,
    int? gold,
    int? xp,
    int? level,
    Map<UpgradeKind, int>? upgradeLevels,
    int? stageNumber,
    int? bestStage,
    String? nickname,
    bool? nicknameSet,
    String? avatar,
    String? title,
    bool clearTitle = false,
    Set<String>? retiredBugs,
    Set<String>? kotkChampBugs,
    Map<String, String>? specimenRecords,
    int? kotkBest,
    String? kotkDoneWeek,
    String? kotkEntryWeek,
    String? kotkEntryBug,
    bool clearKotkEntry = false,
    Set<String>? firstFreeUsed,
    int? beginnerHatches,
    Set<String>? hatchFirst,
    bool? hatchRare,
    List<String>? hatchNew,
    bool? hatchTidyAuto,
    bool? hatchManual,
    int? bossEggs,
    Map<BuffKind, DateTime>? buffExpiry,
    Map<String, int>? missionProgress,
    Map<String, int>? missionClaims,
    List<String>? equippedBugIds,
    Map<String, String>? dailyClaims,
    List<GiftMail>? gifts,
    DateTime? nextGiftAt,
    Set<String>? clearedChapters,
    Map<String, DexEntry>? dex,
    Set<String>? claimedDex,
    Set<String>? bossDex,
    int? incubatorCapacity,
    Map<String, DateTime>? incubating,
    Map<String, DateTime>? breedCooldowns,
    int? eventTickets,
    DateTime? eventTicketsAt,
    Map<String, DateTime>? eventFatigue,
    String? eventRoundId,
    int? eventBestWave,
    int? eventBestScore,
    String? eventRewardRound,
    String? pvpScoreSeason,
    String? pvpRankRewardSeason,
    List<String>? pvpDefenseIds,
    int? pvpLeague,
    Map<String, Map<TrainStat, int>>? duelTraining,
    Set<String>? lockedBugIds,
    TrainingJob? trainingJob,
    bool clearTrainingJob = false,
    Map<String, BugTrain>? trainPoints,
    TrainPointJob? trainPointJob,
    bool clearTrainPointJob = false,
    Map<DuelStone, int>? duelStones,
    bool? abyssUnlocked,
    bool? inAbyss,
    int? abyssFloor,
    String? abyssWeek,
    int? abyssBest,
    int? abyssBossBest,
    int? abyssCrystals,
    int? abyssWeekTop,
    int? abyssSpores,
    Map<String, int>? abyssLabLevels,
    ResearchSlot? abyssLabSlot,
    bool clearAbyssLabSlot = false,
    Map<String, int>? abyssImprint,
    Map<String, String>? abyssBlessings,
    Map<String, int>? upgradeForks,
    Map<String, int>? upgradeForkReadyAt,
    Map<UpgradeKind, int>? upgradeCapUps,
    String? abyssScoreWeek,
    String? abyssRankMark,
    DateTime? abyssFloorAt,
    DateTime? jellySlackAt,
    DateTime? researchDropSlackAt,
    String? salvageJellyDay,
    int? salvageJellyCount,
    DateTime? topTierAt,
    int? goldCarry,
    DateTime? goldCarryUntil,
    String? passiveRerollBug,
    int? passiveRerollRoll,
    bool clearPassiveReroll = false,
    String? abyssRewardWeek,
    Set<String>? eventBadges,
    int? difficultyTier,
    int? maxTierReached,
    int? zoneKills,
    int? zoneEpoch,
    int? rarePity,
    bool? renameRequired,
    String? activeSession,
    int? gachaPity,
    int? pvpTrophies,
    Map<String, DateTime>? injured,
    Set<String>? claimedLeagues,
    DateTime? seasonStartedAt,
    int? seasonPeakTrophies,
    List<BreedingSlot>? breeding,
    int? breedingCapacity,
    int? storageCapacity,
    int? pvpTickets,
    DateTime? ticketsAt,
    Map<String, int>? adUseCounts,
    String? giftDoubleDate,
    int? giftDoubleCount,
    String? adUseDate,
    Map<EquipSlot, EquipItem>? equippedItems,
    List<EquipItem>? forgeStack,
    Map<String, int>? skillLevels,
    List<String>? equippedSkills,
    Map<String, int>? skillShards,
    Map<String, int>? researchLevels,
    Map<String, String>? researchDoctrines,
    Map<String, String>? researchDoctrinePending,
    Map<String, int>? researchModes,
    // 빈 글자 = 지움.
    String? wildWish,
    Map<String, int>? researchDoctrineAt,
    List<List<String>>? duelPresets,
    bool? autoUpgradeOn,
    bool? autoStarOn,
    bool? autoDailyOn,
    List<ResearchSlot>? researchSlots,
    int? researchSamples,
    int? researchSlotsBought,
    DateTime? researchPassExpiresAt,
    Map<String, int>? skillGradeShards,
    Map<String, int>? essence,
    Map<String, int>? nutrients,
    int? growthPotions,
    String? potionBuyDay,
    int? potionBuyCount,
    int? gachaLegendPity,
    String? potionSrvDay,
    int? potionSrvBought,
    int? potionSrvDrops,
    String? skillTrainingId,
    DateTime? skillTrainingEndsAt,
    bool clearSkillTraining = false,
    int? skillGachaPity,
    String? skillDayKey,
    int? skillFreeDrawsUsed,
    int? skillSweepsUsed,
    bool? skillAutoCast,
    SkillExtras? skillExtras,
    FairyState? fairy,
    int? forgeLevel,
    int? forgeTranscend,
    DateTime? forgeTranscendAt,
    bool clearForgeTranscendAt = false,
    int? forgeSteps,
    DateTime? forgeUpAt,
    bool clearForgeUpAt = false,
    Set<ItemOptionKind>? autoForgeOptions,
    int? autoForgeMinTier,
    int? autoForgeStrikes,
    int? forgeStackBought,
    DateTime? forgeRushUntil,
    bool clearForgeRush = false,
    bool? autoForgeStopOnHit,
    int? lastReadNoticeId,
    bool? reviewAsked,
    int? reviewPromptTier,
    bool? reviewOpened,
    bool? sexSizeMigrated,
    bool? adsRemoved,
    DateTime? buffPassExpiresAt,
    bool? starterBought,
    Set<String>? boughtOnce,
    DateTime? growthPassExpiresAt,
    Map<String, String>? weeklyBought,
    Map<String, String>? offers,
    Set<String>? ownedSkins,
    DateTime? passExpiresAt,
    Set<String>? redeemedPurchases,
    Set<String>? blockedUserIds,
    Grade? bugFilterMinGrade,
    Map<String, int>? unknownMaterials,
    Map<String, int>? unknownUpgrades,
  }) => SaveGame(
    schemaVersion: schemaVersion,
    bugs: bugs ?? this.bugs,
    materials: materials ?? this.materials,
    installations: installations ?? this.installations,
    unlockedFieldIds: unlockedFieldIds ?? this.unlockedFieldIds,
    createdAt: createdAt ?? this.createdAt,
    lastSeen: lastSeen ?? this.lastSeen,
    saveRev: saveRev ?? this.saveRev,
    capTier: clearClimbCap ? 0 : (capTier ?? this.capTier),
    capStage: clearClimbCap ? 0 : (capStage ?? this.capStage),
    gold: gold ?? this.gold,
    xp: xp ?? this.xp,
    level: level ?? this.level,
    upgradeLevels: upgradeLevels ?? this.upgradeLevels,
    stageNumber: stageNumber ?? this.stageNumber,
    bestStage: bestStage ?? this.bestStage,
    nickname: nickname ?? this.nickname,
    nicknameSet: nicknameSet ?? this.nicknameSet,
    avatar: avatar ?? this.avatar,
    title: clearTitle ? null : (title ?? this.title),
    retiredBugs: retiredBugs ?? this.retiredBugs,
    kotkChampBugs: kotkChampBugs ?? this.kotkChampBugs,
    specimenRecords: specimenRecords ?? this.specimenRecords,
    kotkBest: kotkBest ?? this.kotkBest,
    kotkDoneWeek: kotkDoneWeek ?? this.kotkDoneWeek,
    kotkEntryWeek: clearKotkEntry
        ? null
        : (kotkEntryWeek ?? this.kotkEntryWeek),
    kotkEntryBug: clearKotkEntry ? null : (kotkEntryBug ?? this.kotkEntryBug),
    firstFreeUsed: firstFreeUsed ?? this.firstFreeUsed,
    beginnerHatches: beginnerHatches ?? this.beginnerHatches,
    hatchFirst: hatchFirst ?? this.hatchFirst,
    hatchRare: hatchRare ?? this.hatchRare,
    hatchNew: hatchNew ?? this.hatchNew,
    hatchTidyAuto: hatchTidyAuto ?? this.hatchTidyAuto,
    hatchManual: hatchManual ?? this.hatchManual,
    bossEggs: bossEggs ?? this.bossEggs,
    buffExpiry: buffExpiry ?? this.buffExpiry,
    missionProgress: missionProgress ?? this.missionProgress,
    missionClaims: missionClaims ?? this.missionClaims,
    equippedBugIds: equippedBugIds ?? this.equippedBugIds,
    dailyClaims: dailyClaims ?? this.dailyClaims,
    gifts: gifts ?? this.gifts,
    nextGiftAt: nextGiftAt ?? this.nextGiftAt,
    clearedChapters: clearedChapters ?? this.clearedChapters,
    dex: dex ?? this.dex,
    claimedDex: claimedDex ?? this.claimedDex,
    bossDex: bossDex ?? this.bossDex,
    incubatorCapacity: incubatorCapacity ?? this.incubatorCapacity,
    incubating: incubating ?? this.incubating,
    breedCooldowns: breedCooldowns ?? this.breedCooldowns,
    eventTickets: eventTickets ?? this.eventTickets,
    eventTicketsAt: eventTicketsAt ?? this.eventTicketsAt,
    eventFatigue: eventFatigue ?? this.eventFatigue,
    eventRoundId: eventRoundId ?? this.eventRoundId,
    eventBestWave: eventBestWave ?? this.eventBestWave,
    eventBestScore: eventBestScore ?? this.eventBestScore,
    eventRewardRound: eventRewardRound ?? this.eventRewardRound,
    pvpScoreSeason: pvpScoreSeason ?? this.pvpScoreSeason,
    pvpRankRewardSeason: pvpRankRewardSeason ?? this.pvpRankRewardSeason,
    pvpDefenseIds: pvpDefenseIds ?? this.pvpDefenseIds,
    pvpLeague: pvpLeague ?? this.pvpLeague,
    duelTraining: duelTraining ?? this.duelTraining,
    lockedBugIds: lockedBugIds ?? this.lockedBugIds,
    trainingJob: clearTrainingJob ? null : (trainingJob ?? this.trainingJob),
    trainPoints: trainPoints ?? this.trainPoints,
    trainPointJob: clearTrainPointJob
        ? null
        : (trainPointJob ?? this.trainPointJob),
    duelStones: duelStones ?? this.duelStones,
    abyssUnlocked: abyssUnlocked ?? this.abyssUnlocked,
    inAbyss: inAbyss ?? this.inAbyss,
    abyssFloor: abyssFloor ?? this.abyssFloor,
    abyssWeek: abyssWeek ?? this.abyssWeek,
    abyssBest: abyssBest ?? this.abyssBest,
    abyssBossBest: abyssBossBest ?? this.abyssBossBest,
    abyssCrystals: abyssCrystals ?? this.abyssCrystals,
    abyssWeekTop: abyssWeekTop ?? this.abyssWeekTop,
    abyssSpores: abyssSpores ?? this.abyssSpores,
    abyssLabLevels: abyssLabLevels ?? this.abyssLabLevels,
    abyssLabSlot: clearAbyssLabSlot
        ? null
        : (abyssLabSlot ?? this.abyssLabSlot),
    abyssImprint: abyssImprint ?? this.abyssImprint,
    abyssBlessings: abyssBlessings ?? this.abyssBlessings,
    upgradeForks: upgradeForks ?? this.upgradeForks,
    upgradeForkReadyAt: upgradeForkReadyAt ?? this.upgradeForkReadyAt,
    upgradeCapUps: upgradeCapUps ?? this.upgradeCapUps,
    abyssScoreWeek: abyssScoreWeek ?? this.abyssScoreWeek,
    abyssRankMark: abyssRankMark ?? this.abyssRankMark,
    abyssFloorAt: abyssFloorAt ?? this.abyssFloorAt,
    jellySlackAt: jellySlackAt ?? this.jellySlackAt,
    researchDropSlackAt: researchDropSlackAt ?? this.researchDropSlackAt,
    salvageJellyDay: salvageJellyDay ?? this.salvageJellyDay,
    salvageJellyCount: salvageJellyCount ?? this.salvageJellyCount,
    topTierAt: topTierAt ?? this.topTierAt,
    goldCarry: goldCarry ?? this.goldCarry,
    goldCarryUntil: goldCarryUntil ?? this.goldCarryUntil,
    passiveRerollBug: clearPassiveReroll
        ? null
        : (passiveRerollBug ?? this.passiveRerollBug),
    passiveRerollRoll: clearPassiveReroll
        ? null
        : (passiveRerollRoll ?? this.passiveRerollRoll),
    abyssRewardWeek: abyssRewardWeek ?? this.abyssRewardWeek,
    eventBadges: eventBadges ?? this.eventBadges,
    difficultyTier: difficultyTier ?? this.difficultyTier,
    maxTierReached: maxTierReached ?? this.maxTierReached,
    zoneKills: zoneKills ?? this.zoneKills,
    zoneEpoch: zoneEpoch ?? this.zoneEpoch,
    rarePity: rarePity ?? this.rarePity,
    renameRequired: renameRequired ?? this.renameRequired,
    activeSession: activeSession ?? this.activeSession,
    gachaPity: gachaPity ?? this.gachaPity,
    pvpTrophies: pvpTrophies ?? this.pvpTrophies,
    injured: injured ?? this.injured,
    claimedLeagues: claimedLeagues ?? this.claimedLeagues,
    seasonStartedAt: seasonStartedAt ?? this.seasonStartedAt,
    seasonPeakTrophies: seasonPeakTrophies ?? this.seasonPeakTrophies,
    breeding: breeding ?? this.breeding,
    breedingCapacity: breedingCapacity ?? this.breedingCapacity,
    storageCapacity: storageCapacity ?? this.storageCapacity,
    pvpTickets: pvpTickets ?? this.pvpTickets,
    ticketsAt: ticketsAt ?? this.ticketsAt,
    adUseCounts: adUseCounts ?? this.adUseCounts,
    giftDoubleDate: giftDoubleDate ?? this.giftDoubleDate,
    giftDoubleCount: giftDoubleCount ?? this.giftDoubleCount,
    adUseDate: adUseDate ?? this.adUseDate,
    equippedItems: equippedItems ?? this.equippedItems,
    forgeStack: forgeStack ?? this.forgeStack,
    skillLevels: skillLevels ?? this.skillLevels,
    equippedSkills: equippedSkills ?? this.equippedSkills,
    skillShards: skillShards ?? this.skillShards,
    researchLevels: researchLevels ?? this.researchLevels,
    researchDoctrines: researchDoctrines ?? this.researchDoctrines,
    researchDoctrinePending:
        researchDoctrinePending ?? this.researchDoctrinePending,
    researchModes: researchModes ?? this.researchModes,
    wildWish: wildWish == null
        ? this.wildWish
        : wildWish.isEmpty
        ? null
        : wildWish,
    researchDoctrineAt: researchDoctrineAt ?? this.researchDoctrineAt,
    duelPresets: duelPresets ?? this.duelPresets,
    autoUpgradeOn: autoUpgradeOn ?? this.autoUpgradeOn,
    autoStarOn: autoStarOn ?? this.autoStarOn,
    autoDailyOn: autoDailyOn ?? this.autoDailyOn,
    researchSlots: researchSlots ?? this.researchSlots,
    researchSamples: researchSamples ?? this.researchSamples,
    researchSlotsBought: researchSlotsBought ?? this.researchSlotsBought,
    researchPassExpiresAt: researchPassExpiresAt ?? this.researchPassExpiresAt,
    skillGradeShards: skillGradeShards ?? this.skillGradeShards,
    essence: essence ?? this.essence,
    nutrients: nutrients ?? this.nutrients,
    growthPotions: growthPotions ?? this.growthPotions,
    potionBuyDay: potionBuyDay ?? this.potionBuyDay,
    potionBuyCount: potionBuyCount ?? this.potionBuyCount,
    gachaLegendPity: gachaLegendPity ?? this.gachaLegendPity,
    potionSrvDay: potionSrvDay ?? this.potionSrvDay,
    potionSrvBought: potionSrvBought ?? this.potionSrvBought,
    potionSrvDrops: potionSrvDrops ?? this.potionSrvDrops,
    // 수련이 끝나면 **null 로 지워야** 한다 — `??` 만으로는 못 지운다.
    skillTrainingId: clearSkillTraining
        ? null
        : (skillTrainingId ?? this.skillTrainingId),
    skillTrainingEndsAt: clearSkillTraining
        ? null
        : (skillTrainingEndsAt ?? this.skillTrainingEndsAt),
    skillGachaPity: skillGachaPity ?? this.skillGachaPity,
    skillDayKey: skillDayKey ?? this.skillDayKey,
    skillFreeDrawsUsed: skillFreeDrawsUsed ?? this.skillFreeDrawsUsed,
    skillSweepsUsed: skillSweepsUsed ?? this.skillSweepsUsed,
    skillAutoCast: skillAutoCast ?? this.skillAutoCast,
    skillExtras: skillExtras ?? this.skillExtras,
    fairy: fairy ?? this.fairy,
    forgeLevel: forgeLevel ?? this.forgeLevel,
    forgeTranscend: forgeTranscend ?? this.forgeTranscend,
    forgeTranscendAt: clearForgeTranscendAt
        ? null
        : (forgeTranscendAt ?? this.forgeTranscendAt),
    forgeSteps: forgeSteps ?? this.forgeSteps,
    // 등급업이 끝나면 **null 로 지워야** 한다 — `??` 만으로는 못 지운다.
    forgeUpAt: clearForgeUpAt ? null : (forgeUpAt ?? this.forgeUpAt),
    autoForgeOptions: autoForgeOptions ?? this.autoForgeOptions,
    autoForgeMinTier: autoForgeMinTier ?? this.autoForgeMinTier,
    autoForgeStrikes: autoForgeStrikes ?? this.autoForgeStrikes,
    forgeStackBought: forgeStackBought ?? this.forgeStackBought,
    // 가속은 **끝나면 지워야** 한다 — null 을 "안 바꿈"으로 읽는 copyWith 에서
    // 지우려면 별도 플래그가 필요하다(다른 타이머 필드와 같은 방식).
    forgeRushUntil: clearForgeRush
        ? null
        : (forgeRushUntil ?? this.forgeRushUntil),
    autoForgeStopOnHit: autoForgeStopOnHit ?? this.autoForgeStopOnHit,
    lastReadNoticeId: lastReadNoticeId ?? this.lastReadNoticeId,
    reviewAsked: reviewAsked ?? this.reviewAsked,
    reviewPromptTier: reviewPromptTier ?? this.reviewPromptTier,
    reviewOpened: reviewOpened ?? this.reviewOpened,
    sexSizeMigrated: sexSizeMigrated ?? this.sexSizeMigrated,
    adsRemoved: adsRemoved ?? this.adsRemoved,
    buffPassExpiresAt: buffPassExpiresAt ?? this.buffPassExpiresAt,
    starterBought: starterBought ?? this.starterBought,
    boughtOnce: boughtOnce ?? this.boughtOnce,
    growthPassExpiresAt: growthPassExpiresAt ?? this.growthPassExpiresAt,
    weeklyBought: weeklyBought ?? this.weeklyBought,
    offers: offers ?? this.offers,
    ownedSkins: ownedSkins ?? this.ownedSkins,
    passExpiresAt: passExpiresAt ?? this.passExpiresAt,
    redeemedPurchases: redeemedPurchases ?? this.redeemedPurchases,
    blockedUserIds: blockedUserIds ?? this.blockedUserIds,
    bugFilterMinGrade: bugFilterMinGrade ?? this.bugFilterMinGrade,
    unknownMaterials: unknownMaterials ?? this.unknownMaterials,
    unknownUpgrades: unknownUpgrades ?? this.unknownUpgrades,
  );

  int materialCount(MaterialKind kind) => materials[kind] ?? 0;

  int upgradeLevel(UpgradeKind kind) => upgradeLevels[kind] ?? 0;

  /// [now] 기준 활성(만료 전) 버프 종류들.
  ///
  /// **무한 버프 패스 보유 중이면 전부 활성**이다. 버프 효과를 읽는 곳이
  /// 여기 하나뿐이라(§ 화면·방치 계산 모두 이걸 본다), 여기서 한 번에 처리하면
  /// 지급 경로가 갈리지 않는다.
  Set<BuffKind> activeBuffs(DateTime now) => buffPassActive(now)
      ? BuffKind.values.toSet()
      : {
          for (final e in buffExpiry.entries)
            if (e.value.isAfter(now)) e.key,
        };

  /// [kind] 버프의 남은 시간([now] 기준). 비활성이면 null.
  ///
  /// 무한 패스 중에는 **패스 남은 기간**을 돌려준다 — 화면이 "무한"을 표현할
  /// 방법이 없으면 30분짜리처럼 보여서 계속 눌러 켜려 하게 된다.
  Duration? buffRemaining(BuffKind kind, DateTime now) {
    if (buffPassActive(now)) return buffPassExpiresAt!.difference(now);
    final exp = buffExpiry[kind];
    if (exp == null || !exp.isAfter(now)) return null;
    return exp.difference(now);
  }

  TrapInstallation? installationAt(int slotIndex) {
    for (final i in installations) {
      if (i.slotIndex == slotIndex) return i;
    }
    return null;
  }

  factory SaveGame.fromJson(Map<String, dynamic> json) => SaveGame(
    schemaVersion: (json['schemaVersion'] as num).toInt(),
    bugs: (json['bugs'] as List)
        .cast<Map<String, dynamic>>()
        .map(IndividualBug.fromJson)
        .toList(),
    materials: _materialsFromJson(json['materials'] as Map<String, dynamic>),
    unknownMaterials: _unknownIntsFromJson(
      json['materials'] as Map<String, dynamic>,
      (k) => MaterialKind.fromKeyOrNull(k) != null,
    ),
    installations: (json['installations'] as List)
        .cast<Map<String, dynamic>>()
        .map(TrapInstallation.fromJson)
        .toList(),
    unlockedFieldIds: (json['unlockedFieldIds'] as List).cast<String>().toSet(),
    createdAt: DateTime.parse(json['createdAt'] as String).toUtc(),
    lastSeen: json['lastSeen'] != null
        ? DateTime.parse(json['lastSeen'] as String).toUtc()
        : DateTime.parse(json['createdAt'] as String).toUtc(),
    saveRev: (json['rev'] as num?)?.toInt() ?? 0,
    capTier: (json['capT'] as num?)?.toInt() ?? 0,
    capStage: (json['capS'] as num?)?.toInt() ?? 0,
    // ⚠️ 재화는 읽을 때 **자른다**. int64 가 넘쳐 음수가 된 세이브(2026-08-30
    // 제보)를 그대로 읽으면 화면에 마이너스가 그대로 뜨고, 거기서 또 더하면
    // 계속 음수다. 여기서 0 으로 되돌려야 스스로 회복된다.
    gold: clampCurrency(json['gold'] as num),
    xp: clampCurrency(json['xp'] as num),
    level: (json['level'] as num).toInt(),
    upgradeLevels: _upgradesFromJson(
      json['upgradeLevels'] as Map<String, dynamic>,
    ),
    unknownUpgrades: _unknownIntsFromJson(
      json['upgradeLevels'] as Map<String, dynamic>,
      (k) => UpgradeKind.fromKeyOrNull(k) != null,
    ),
    stageNumber: (json['stageNumber'] as num).toInt(),
    // 옛 세이브엔 없다 — 그때는 stageNumber 가 곧 최고 기록이었다.
    bestStage:
        (json['bestStage'] as num?)?.toInt() ??
        (json['stageNumber'] as num).toInt(),
    nickname: json['nickname'] as String? ?? kDefaultNickname,
    // 신규 필드 — 기존 세이브가 커스텀 닉네임이면 확정으로 간주(재입력 방지).
    nicknameSet:
        json['nicknameSet'] as bool? ??
        (json['nickname'] as String? ?? kDefaultNickname) != kDefaultNickname,
    avatar: json['avatar'] as String?,
    title: json['ttl'] as String?,
    retiredBugs: {for (final x in (json['rtB'] as List? ?? const [])) '$x'},
    kotkChampBugs: {for (final x in (json['ktC'] as List? ?? const [])) '$x'},
    specimenRecords: {
      for (final e in ((json['rtI'] as Map?) ?? const {}).entries)
        '${e.key}': '${e.value}',
    },
    kotkBest: (json['ktB'] as num?)?.toInt() ?? 0,
    kotkDoneWeek: json['ktW'] as String?,
    kotkEntryWeek: json['ktP'] as String?,
    kotkEntryBug: json['ktE'] as String?,
    firstFreeUsed: {for (final x in (json['ffu'] as List? ?? const [])) '$x'},
    beginnerHatches: (json['bgH'] as num?)?.toInt() ?? 0,
    hatchFirst: {for (final x in (json['hF'] as List? ?? const [])) '$x'},
    hatchRare: json['hR'] == true,
    hatchNew: [for (final x in (json['hN'] as List? ?? const [])) '$x'],
    hatchTidyAuto: json['hT'] == true,
    hatchManual: json['hM'] == true,
    bossEggs: ((json['bE'] as num?)?.toInt() ?? 0).clamp(0, 99),
    buffExpiry: _buffsFromJson(
      json['buffExpiry'] as Map<String, dynamic>? ?? const {},
    ),
    missionProgress: _intMapFromJson(
      json['missionProgress'] as Map<String, dynamic>? ?? const {},
    ),
    missionClaims: _intMapFromJson(
      json['missionClaims'] as Map<String, dynamic>? ?? const {},
    ),
    equippedBugIds:
        (json['equippedBugIds'] as List?)?.cast<String>().toList() ?? const [],
    dailyClaims:
        (json['dailyClaims'] as Map<String, dynamic>?)?.map(
          (k, v) => MapEntry(k, v as String),
        ) ??
        const {},
    gifts:
        (json['gifts'] as List?)
            ?.cast<Map<String, dynamic>>()
            .map(GiftMail.fromJson)
            .toList() ??
        const [],
    nextGiftAt: json['nextGiftAt'] == null
        ? null
        : DateTime.parse(json['nextGiftAt'] as String).toUtc(),
    clearedChapters:
        (json['clearedChapters'] as List?)?.cast<String>().toSet() ?? const {},
    dex: _dexFromJson(json['dex']),
    claimedDex:
        (json['claimedDex'] as List?)?.cast<String>().toSet() ?? const {},
    bossDex:
        (json['bossDex'] as List?)?.map((e) => e.toString()).toSet() ??
        const {},
    incubatorCapacity: (json['incubatorCapacity'] as num?)?.toInt() ?? 1,
    incubating:
        (json['incubating'] as Map<String, dynamic>?)?.map(
          (k, v) => MapEntry(k, DateTime.parse(v as String).toUtc()),
        ) ??
        const {},
    breedCooldowns:
        (json['breedCooldowns'] as Map<String, dynamic>?)?.map(
          (k, v) => MapEntry(k, DateTime.parse(v as String).toUtc()),
        ) ??
        const {},
    eventTickets: (json['eventTickets'] as num?)?.toInt() ?? 0,
    eventTicketsAt: json['eventTicketsAt'] == null
        ? null
        : DateTime.parse(json['eventTicketsAt'] as String).toUtc(),
    eventFatigue:
        (json['eventFatigue'] as Map<String, dynamic>?)?.map(
          (k, v) => MapEntry(k, DateTime.parse(v as String).toUtc()),
        ) ??
        const {},
    eventRoundId: json['eventRoundId'] as String?,
    eventBestWave: (json['eventBestWave'] as num?)?.toInt() ?? 0,
    eventBestScore: (json['eventBestScore'] as num?)?.toInt() ?? 0,
    eventRewardRound: json['eventRewardRound'] as String?,
    pvpScoreSeason: json['pvpScoreSeason'] as String?,
    pvpRankRewardSeason: json['pvpRankRewardSeason'] as String?,
    pvpDefenseIds: [
      for (final e in (json['pvpDefenseIds'] as List? ?? const [])) '$e',
    ],
    pvpLeague: (json['pvpLeague'] as num?)?.toInt() ?? -1,
    duelTraining: {
      for (final e in ((json['duelTraining'] as Map?) ?? const {}).entries)
        '${e.key}': {
          for (final x in ((e.value as Map?) ?? const {}).entries)
            if (TrainStat.fromKeyOrNull('${x.key}') != null)
              TrainStat.fromKeyOrNull('${x.key}')!: (x.value as num).toInt(),
        },
    },
    trainingJob: TrainingJob.fromJson(json['trainingJob']),
    trainPoints: {
      for (final e in ((json['trainPoints'] as Map?) ?? const {}).entries)
        if (BugTrain.fromJson(e.value) case final t?) '${e.key}': t,
    },
    trainPointJob: TrainPointJob.fromJson(json['trainPointJob']),
    duelStones: {
      for (final e in ((json['duelStones'] as Map?) ?? const {}).entries)
        if (DuelStone.fromKeyOrNull('${e.key}') case final k?
            when e.value is num && (e.value as num) > 0)
          k: (e.value as num).toInt(),
    },
    lockedBugIds: {
      for (final e in (json['lockedBugs'] as List? ?? const []))
        if (e is String) e,
    },
    abyssUnlocked: json['abyssUnlocked'] as bool? ?? false,
    inAbyss: json['inAbyss'] as bool? ?? false,
    abyssFloor: ((json['abyssFloor'] as num?)?.toInt() ?? 1).clamp(1, 1 << 30),
    abyssWeek: json['abyssWeek'] as String?,
    abyssBest: (json['abyssBest'] as num?)?.toInt() ?? 0,
    abyssBossBest: ((json['abyssBossBest'] as num?)?.toInt() ?? 0).clamp(
      0,
      999,
    ),
    abyssCrystals: math.max(0, (json['abC'] as num?)?.toInt() ?? 0),
    abyssWeekTop: math.max(0, (json['abWt'] as num?)?.toInt() ?? 0),
    abyssSpores: math.max(0, (json['abSp'] as num?)?.toInt() ?? 0),
    abyssLabLevels: {
      for (final e in ((json['abRL'] as Map?) ?? const {}).entries)
        if (e.value is num) '${e.key}': (e.value as num).toInt(),
    },
    abyssLabSlot: json['abRS'] is Map
        ? ResearchSlot.fromJson(Map<String, dynamic>.from(json['abRS'] as Map))
        : null,
    abyssBlessings: _strMapFromJson(json['abBl']),
    upgradeForks: _safeInts(json['upF']),
    upgradeForkReadyAt: _safeInts(json['upFA']),
    abyssImprint: {
      for (final e in ((json['abI'] as Map?) ?? const {}).entries)
        if ((e.value as num).toInt() > 0) '${e.key}': (e.value as num).toInt(),
    },
    upgradeCapUps: {
      for (final e in ((json['upCap'] as Map?) ?? const {}).entries)
        if (UpgradeKind.fromKeyOrNull('${e.key}') case final k?)
          if ((e.value as num).toInt() > 0) k: (e.value as num).toInt(),
    },
    abyssScoreWeek: json['abyssScoreWeek'] as String?,
    abyssRankMark: json['abyRk'] as String?,
    abyssFloorAt: json['abyssFloorAt'] == null
        ? null
        : DateTime.tryParse(json['abyssFloorAt'] as String)?.toUtc(),
    salvageJellyDay: json['jSD'] as String?,
    salvageJellyCount: (json['jSN'] as num?)?.toInt() ?? 0,
    jellySlackAt: json['jSA'] is String
        ? DateTime.tryParse(json['jSA'] as String)?.toUtc()
        : null,
    researchDropSlackAt: json['rDA'] is String
        ? DateTime.tryParse(json['rDA'] as String)?.toUtc()
        : null,
    topTierAt: json['tTA'] is String
        ? DateTime.tryParse(json['tTA'] as String)?.toUtc()
        : null,
    goldCarry: (json['gC'] as num?)?.toInt() ?? 0,
    passiveRerollBug: json['pRr'] is Map
        ? '${(json['pRr'] as Map)['b']}'
        : null,
    passiveRerollRoll: json['pRr'] is Map && (json['pRr'] as Map)['r'] is num
        ? (((json['pRr'] as Map)['r'] as num).toInt()).clamp(0, 100)
        : null,
    goldCarryUntil: json['gCU'] is String
        ? DateTime.tryParse(json['gCU'] as String)?.toUtc()
        : null,
    abyssRewardWeek: json['abyssRewardWeek'] as String?,
    eventBadges:
        (json['eventBadges'] as List?)?.cast<String>().toSet() ?? const {},
    difficultyTier: (json['difficultyTier'] as num?)?.toInt() ?? 0,
    maxTierReached: (json['maxTierReached'] as num?)?.toInt() ?? 0,
    zoneKills: (json['zoneKills'] as num?)?.toInt() ?? 0,
    zoneEpoch: (json['zoneEpoch'] as num?)?.toInt() ?? 0,
    rarePity: (json['rarePity'] as num?)?.toInt() ?? 0,
    renameRequired: json['renameRequired'] as bool? ?? false,
    activeSession: json['activeSession'] as String? ?? '',
    gachaPity: (json['gachaPity'] as num?)?.toInt() ?? 0,
    pvpTrophies: (json['pvpTrophies'] as num?)?.toInt() ?? 0,
    injured:
        (json['injured'] as Map<String, dynamic>?)?.map(
          (k, v) => MapEntry(k, DateTime.parse(v as String).toUtc()),
        ) ??
        const {},
    claimedLeagues:
        (json['claimedLeagues'] as List?)?.cast<String>().toSet() ?? const {},
    seasonStartedAt: json['seasonStartedAt'] == null
        ? null
        : DateTime.parse(json['seasonStartedAt'] as String).toUtc(),
    seasonPeakTrophies: (json['seasonPeakTrophies'] as num?)?.toInt() ?? 0,
    breeding:
        (json['breeding'] as List?)
            ?.cast<Map<String, dynamic>>()
            .map(BreedingSlot.fromJson)
            .toList() ??
        const [],
    breedingCapacity: (json['breedingCapacity'] as num?)?.toInt() ?? 1,
    storageCapacity:
        (json['storageCapacity'] as num?)?.toInt() ?? kDefaultStorageCapacity,
    pvpTickets: (json['pvpTickets'] as num?)?.toInt() ?? kDefaultPvpTickets,
    ticketsAt: json['ticketsAt'] == null
        ? null
        : DateTime.parse(json['ticketsAt'] as String).toUtc(),
    adUseCounts: _intMapFromJson(
      json['adUseCounts'] as Map<String, dynamic>? ?? const {},
    ),
    // 모르는 부위·옵션은 건너뛴다(구버전이 신버전 세이브를 읽어도 안 죽는다).
    equippedItems: {
      for (final e
          in (json['equippedItems'] as Map<String, dynamic>? ?? const {})
              .entries)
        if (EquipSlot.fromKeyOrNull(e.key) case final slot?)
          if (EquipItem.tryFromJson(Map<String, dynamic>.from(e.value as Map))
              case final item?)
            slot: item,
    },
    forgeStack: [
      for (final e in json['forgeStack'] as List<dynamic>? ?? const [])
        ?EquipItem.tryFromJson(Map<String, dynamic>.from(e as Map)),
    ],
    skillLevels: _intMapFromJson(
      json['skillLevels'] as Map<String, dynamic>? ?? const {},
    ),
    equippedSkills: [
      for (final v in (json['equippedSkills'] as List? ?? const []))
        v as String,
    ],
    skillShards: _countsFromJson(
      json['skillShards'] as Map<String, dynamic>? ?? const {},
    ),
    researchLevels: _intMapFromJson(
      json['rsL'] as Map<String, dynamic>? ?? const {},
    ),
    researchDoctrines: _strMapFromJson(json['rsD']),
    researchDoctrinePending: _strMapFromJson(json['rsDP']),
    researchModes: {
      for (final e in ((json['rsM'] as Map?) ?? const {}).entries)
        if (e.value case final num v) '${e.key}': v.toInt(),
    },
    wildWish: json['wW'] is String ? json['wW'] as String : null,
    researchDoctrineAt: json['rsDT'] is Map
        ? _intMapFromJson((json['rsDT'] as Map).cast<String, dynamic>())
        : const {},
    duelPresets: [
      for (final e in (json['dPs'] is List ? json['dPs'] as List : const []))
        if (e is List) [for (final id in e) '$id'],
    ],
    autoUpgradeOn: json['kAU'] == true,
    autoStarOn: json['kAS'] == true,
    autoDailyOn: json['kAD'] == true,
    researchSlots: [
      for (final v in (json['rsS'] as List? ?? const []))
        ResearchSlot.fromJson((v as Map).cast<String, dynamic>()),
    ],
    researchSamples: (json['rsC'] as num?)?.toInt() ?? 0,
    researchSlotsBought: (json['rsB'] as num?)?.toInt() ?? 0,
    researchPassExpiresAt: json['researchPassExpiresAt'] == null
        ? null
        : DateTime.tryParse('${json['researchPassExpiresAt']}')?.toUtc(),
    essence: _countsFromJson(
      json['essence'] as Map<String, dynamic>? ?? const {},
    ),
    nutrients: _intMapFromJson(
      json['nut'] as Map<String, dynamic>? ?? const {},
    ),
    growthPotions: math.max(0, (json['potions'] as num?)?.toInt() ?? 0),
    potionBuyDay: json['potionBuyDay'] as String?,
    potionBuyCount: (json['potionBuyN'] as num?)?.toInt() ?? 0,
    gachaLegendPity: (json['gLp'] as num?)?.toInt() ?? 0,
    potionSrvDay: json['psD'] as String?,
    potionSrvBought: (json['psB'] as num?)?.toInt() ?? 0,
    potionSrvDrops: (json['psR'] as num?)?.toInt() ?? 0,
    skillGradeShards: _countsFromJson(
      json['skillGradeShards'] as Map<String, dynamic>? ?? const {},
    ),
    // 둘 중 하나라도 깨져 있으면 수련 없음으로 읽는다 — 한쪽만 남으면
    // "끝나는 시각 없는 수련"이 영영 안 끝난다.
    skillTrainingId:
        json['skillTrainingId'] is String &&
            DateTime.tryParse('${json['skillTrainingEndsAt']}') != null
        ? json['skillTrainingId'] as String
        : null,
    skillTrainingEndsAt: json['skillTrainingId'] is String
        ? DateTime.tryParse('${json['skillTrainingEndsAt']}')?.toUtc()
        : null,
    skillGachaPity: (json['skillGachaPity'] as num?)?.toInt() ?? 0,
    skillDayKey: json['skillDayKey'] as String?,
    skillFreeDrawsUsed: (json['skillFreeDrawsUsed'] as num?)?.toInt() ?? 0,
    skillSweepsUsed: (json['skillSweepsUsed'] as num?)?.toInt() ?? 0,
    skillAutoCast: json['skillAutoCast'] as bool? ?? true,
    skillExtras: SkillExtras.fromJson(json['skX']),
    fairy: json['fairy'] is Map
        ? FairyState.fromJson(Map<String, dynamic>.from(json['fairy'] as Map))
        : FairyState.empty,
    forgeLevel: (json['forgeLevel'] as num?)?.toInt() ?? 0,
    forgeTranscend: (json['forgeTranscend'] as num?)?.toInt() ?? 0,
    forgeTranscendAt: json['ftAt'] is String
        ? DateTime.tryParse(json['ftAt'] as String)?.toUtc()
        : null,
    forgeSteps: (json['forgeSteps'] as num?)?.toInt() ?? 0,
    forgeUpAt: json['forgeUpAt'] == null
        ? null
        : DateTime.parse(json['forgeUpAt'] as String).toUtc(),
    autoForgeOptions: {
      for (final v in (json['autoForgeOptions'] as List? ?? const []))
        ?ItemOptionKind.fromKeyOrNull(v as String),
    },
    autoForgeMinTier: (json['autoForgeMinTier'] as num?)?.toInt() ?? 0,
    autoForgeStrikes: (json['autoForgeStrikes'] as num?)?.toInt() ?? 0,
    forgeStackBought: (json['forgeStackBought'] as num?)?.toInt() ?? 0,
    forgeRushUntil: json['forgeRushUntil'] == null
        ? null
        : DateTime.parse(json['forgeRushUntil'] as String).toUtc(),
    autoForgeStopOnHit: json['autoForgeStopOnHit'] as bool? ?? true,
    adUseDate: json['adUseDate'] as String?,
    giftDoubleDate: json['giftDoubleDate'] as String?,
    giftDoubleCount: (json['giftDoubleCount'] as num?)?.toInt() ?? 0,
    lastReadNoticeId: (json['lastReadNoticeId'] as num?)?.toInt() ?? 0,
    reviewAsked: json['reviewAsked'] as bool? ?? false,
    reviewPromptTier: (json['reviewTier'] as num?)?.toInt() ?? -1,
    reviewOpened: json['reviewOpened'] as bool? ?? false,
    sexSizeMigrated: json['sxm'] as bool? ?? false,
    adsRemoved: json['adsRemoved'] as bool? ?? false,
    buffPassExpiresAt: json['buffPassExpiresAt'] == null
        ? null
        : DateTime.parse(json['buffPassExpiresAt'] as String).toUtc(),
    starterBought: json['starterBought'] as bool? ?? false,
    // 결제 상품(2026-10) — 서버 소유. 모양이 틀린 값은 던지지 않고 버린다(세이브 파서 방어).
    boughtOnce: {
      for (final v in (json['boughtOnce'] as List? ?? const []))
        if (v is String) v,
    },
    growthPassExpiresAt: json['growthPassExpiresAt'] is String
        ? DateTime.tryParse(json['growthPassExpiresAt'] as String)?.toUtc()
        : null,
    weeklyBought: {
      if (json['weeklyBought'] is Map)
        for (final e in (json['weeklyBought'] as Map).entries)
          if (e.value is String) '${e.key}': e.value as String,
    },
    offers: {
      if (json['ofr'] is Map)
        for (final e in (json['ofr'] as Map).entries)
          if (e.value is String) '${e.key}': e.value as String,
    },
    ownedSkins:
        (json['ownedSkins'] as List?)?.cast<String>().toSet() ?? const {},
    redeemedPurchases:
        (json['redeemedPurchases'] as List?)?.cast<String>().toSet() ??
        const {},
    blockedUserIds:
        (json['blockedUserIds'] as List?)?.cast<String>().toSet() ?? const {},
    // 모르는 등급 키는 common(=필터 없음)으로 — 필터 때문에 세이브가 안 열리는
    // 일이 있어선 안 된다. 최악이라도 '전부 받는' 안전한 쪽으로 떨어진다.
    bugFilterMinGrade: _gradeOrCommon(json['bugFilterMinGrade']),
    passExpiresAt: json['passExpiresAt'] == null
        ? null
        : DateTime.parse(json['passExpiresAt'] as String).toUtc(),
  );

  Map<String, dynamic> toJson() => {
    'schemaVersion': schemaVersion,
    'feat': kSaveFeatureLevel,
    'bugs': bugs.map((b) => b.toJson()).toList(),
    // 모르는 키도 그대로 되돌려준다 — 구버전이 신버전 세이브를 덮어써
    // 재료가 사라지는 걸 막는다(§unknownMaterials).
    'materials': {
      for (final e in materials.entries) e.key.key: e.value,
      ...unknownMaterials,
    },
    'installations': installations.map((i) => i.toJson()).toList(),
    'unlockedFieldIds': unlockedFieldIds.toList(),
    'createdAt': createdAt.toUtc().toIso8601String(),
    'lastSeen': lastSeen.toUtc().toIso8601String(),
    if (saveRev > 0) 'rev': saveRev,
    if (capStage > 0) 'capT': capTier,
    if (capStage > 0) 'capS': capStage,
    'gold': gold,
    'xp': xp,
    'level': level,
    'upgradeLevels': {
      for (final e in upgradeLevels.entries) e.key.key: e.value,
      ...unknownUpgrades,
    },
    'stageNumber': stageNumber,
    // 지금 자리보다 멀리 간 적이 있을 때만 적는다 — 같으면 stageNumber 가
    // 곧 최고 기록이라 키를 늘릴 이유가 없다(세이브 크기·왕복 동일성).
    if (bestStage > stageNumber) 'bestStage': bestStage,
    'nickname': nickname,
    'nicknameSet': nicknameSet,
    // 고르지 않았으면(기본 프로필) 키를 안 쓴다 — 구버전 업로드의 "몰라서 안 보냄"과 갈리게 서버가 feat 로 구분한다.
    if (avatar != null) 'avatar': avatar,
    if (title != null) 'ttl': title,
    if (retiredBugs.isNotEmpty) 'rtB': retiredBugs.toList(),
    if (kotkChampBugs.isNotEmpty) 'ktC': kotkChampBugs.toList(),
    if (specimenRecords.isNotEmpty) 'rtI': specimenRecords,
    if (kotkBest > 0) 'ktB': kotkBest,
    if (kotkDoneWeek != null) 'ktW': kotkDoneWeek,
    if (kotkEntryWeek != null) 'ktP': kotkEntryWeek,
    if (kotkEntryBug != null) 'ktE': kotkEntryBug,
    if (firstFreeUsed.isNotEmpty) 'ffu': firstFreeUsed.toList(),
    if (beginnerHatches > 0) 'bgH': beginnerHatches,
    if (hatchFirst.isNotEmpty) 'hF': hatchFirst.toList(),
    if (hatchRare) 'hR': true,
    if (hatchNew.isNotEmpty) 'hN': hatchNew,
    if (hatchTidyAuto) 'hT': true,
    if (hatchManual) 'hM': true,
    if (bossEggs > 0) 'bE': bossEggs,
    'buffExpiry': {
      for (final e in buffExpiry.entries)
        e.key.key: e.value.toUtc().toIso8601String(),
    },
    'missionProgress': missionProgress,
    'missionClaims': missionClaims,
    'equippedBugIds': equippedBugIds,
    'dailyClaims': dailyClaims,
    'gifts': gifts.map((g) => g.toJson()).toList(),
    if (nextGiftAt != null) 'nextGiftAt': nextGiftAt!.toUtc().toIso8601String(),
    'clearedChapters': clearedChapters.toList(),
    // 빈 도감은 키를 싣지 않는다 — 신규 유저 세이브가 괜히 커지지 않게.
    if (dex.isNotEmpty)
      'dex': {for (final e in dex.entries) e.key: e.value.toJson()},
    if (claimedDex.isNotEmpty) 'claimedDex': claimedDex.toList(),
    if (bossDex.isNotEmpty) 'bossDex': bossDex.toList(),
    'incubatorCapacity': incubatorCapacity,
    'incubating': {
      for (final e in incubating.entries)
        e.key: e.value.toUtc().toIso8601String(),
    },
    if (breedCooldowns.isNotEmpty)
      'breedCooldowns': {
        for (final e in breedCooldowns.entries)
          e.key: e.value.toUtc().toIso8601String(),
      },
    // 이벤트 필드는 **참여자만** 싣는다 — 안 하는 유저의 세이브를 키우지 않는다.
    if (eventTickets > 0) 'eventTickets': eventTickets,
    if (eventTicketsAt != null)
      'eventTicketsAt': eventTicketsAt!.toUtc().toIso8601String(),
    if (eventFatigue.isNotEmpty)
      'eventFatigue': {
        for (final e in eventFatigue.entries)
          e.key: e.value.toUtc().toIso8601String(),
      },
    if (eventRoundId != null) 'eventRoundId': eventRoundId,
    if (eventBestWave > 0) 'eventBestWave': eventBestWave,
    if (eventBestScore > 0) 'eventBestScore': eventBestScore,
    if (eventRewardRound != null) 'eventRewardRound': eventRewardRound,
    if (pvpScoreSeason != null) 'pvpScoreSeason': pvpScoreSeason,
    if (pvpRankRewardSeason != null) 'pvpRankRewardSeason': pvpRankRewardSeason,
    if (pvpDefenseIds.isNotEmpty) 'pvpDefenseIds': pvpDefenseIds,
    if (pvpLeague >= 0) 'pvpLeague': pvpLeague,
    if (duelTraining.isNotEmpty)
      'duelTraining': {
        for (final e in duelTraining.entries)
          e.key: {for (final x in e.value.entries) x.key.key: x.value},
      },
    if (trainingJob != null) 'trainingJob': trainingJob!.toJson(),
    if (trainPoints.isNotEmpty)
      'trainPoints': {
        for (final e in trainPoints.entries) e.key: e.value.toJson(),
      },
    if (trainPointJob != null) 'trainPointJob': trainPointJob!.toJson(),
    if (duelStones.values.any((v) => v > 0))
      'duelStones': {
        for (final e in duelStones.entries)
          if (e.value > 0) e.key.key: e.value,
      },
    if (lockedBugIds.isNotEmpty) 'lockedBugs': lockedBugIds.toList()..sort(),
    if (abyssUnlocked) 'abyssUnlocked': true,
    if (inAbyss) 'inAbyss': true,
    if (abyssFloor != 1) 'abyssFloor': abyssFloor,
    if (abyssWeek != null) 'abyssWeek': abyssWeek,
    if (abyssBest > 0) 'abyssBest': abyssBest,
    if (abyssBossBest > 0) 'abyssBossBest': abyssBossBest,
    if (abyssCrystals > 0) 'abC': abyssCrystals,
    if (abyssWeekTop > 0) 'abWt': abyssWeekTop,
    if (abyssSpores > 0) 'abSp': abyssSpores,
    if (abyssLabLevels.isNotEmpty) 'abRL': abyssLabLevels,
    if (abyssLabSlot != null) 'abRS': abyssLabSlot!.toJson(),
    if (abyssImprint.isNotEmpty) 'abI': abyssImprint,
    if (abyssBlessings.isNotEmpty) 'abBl': abyssBlessings,
    if (upgradeForks.isNotEmpty) 'upF': upgradeForks,
    if (upgradeForkReadyAt.isNotEmpty) 'upFA': upgradeForkReadyAt,
    if (upgradeCapUps.isNotEmpty)
      'upCap': {for (final e in upgradeCapUps.entries) e.key.key: e.value},
    if (abyssScoreWeek != null) 'abyssScoreWeek': abyssScoreWeek,
    if (abyssRankMark != null) 'abyRk': abyssRankMark,
    if (abyssFloorAt != null) 'abyssFloorAt': abyssFloorAt!.toIso8601String(),
    if (jellySlackAt != null) 'jSA': jellySlackAt!.toIso8601String(),
    if (researchDropSlackAt != null)
      'rDA': researchDropSlackAt!.toIso8601String(),
    if (salvageJellyDay != null) 'jSD': salvageJellyDay,
    if (salvageJellyCount > 0) 'jSN': salvageJellyCount,
    if (topTierAt != null) 'tTA': topTierAt!.toIso8601String(),
    if (goldCarry > 0) 'gC': goldCarry,
    if (passiveRerollBug != null && passiveRerollRoll != null)
      'pRr': {'b': passiveRerollBug, 'r': passiveRerollRoll},
    if (goldCarry > 0 && goldCarryUntil != null)
      'gCU': goldCarryUntil!.toIso8601String(),
    if (abyssRewardWeek != null) 'abyssRewardWeek': abyssRewardWeek,
    if (eventBadges.isNotEmpty) 'eventBadges': eventBadges.toList(),
    if (difficultyTier > 0) 'difficultyTier': difficultyTier,
    if (maxTierReached > 0) 'maxTierReached': maxTierReached,
    if (zoneKills > 0) 'zoneKills': zoneKills,
    if (zoneEpoch > 0) 'zoneEpoch': zoneEpoch,
    if (rarePity > 0) 'rarePity': rarePity,
    if (renameRequired) 'renameRequired': true,
    if (activeSession.isNotEmpty) 'activeSession': activeSession,
    if (gachaPity > 0) 'gachaPity': gachaPity,
    'pvpTrophies': pvpTrophies,
    'injured': {
      for (final e in injured.entries) e.key: e.value.toUtc().toIso8601String(),
    },
    'claimedLeagues': claimedLeagues.toList(),
    if (seasonStartedAt != null)
      'seasonStartedAt': seasonStartedAt!.toUtc().toIso8601String(),
    'seasonPeakTrophies': seasonPeakTrophies,
    'breeding': breeding.map((b) => b.toJson()).toList(),
    'breedingCapacity': breedingCapacity,
    'storageCapacity': storageCapacity,
    'pvpTickets': pvpTickets,
    if (ticketsAt != null) 'ticketsAt': ticketsAt!.toUtc().toIso8601String(),
    'adUseCounts': adUseCounts,
    // 빈 값은 **아예 안 싣는다** — 60초마다 올리는 세이브라 빈 맵/리스트도
    // 쌓이면 이그레스가 된다(구버전 앱은 어차피 기본값으로 읽는다).
    if (equippedItems.isNotEmpty)
      'equippedItems': {
        for (final e in equippedItems.entries) e.key.key: e.value.toJson(),
      },
    if (forgeStack.isNotEmpty)
      'forgeStack': [for (final i in forgeStack) i.toJson()],
    if (skillLevels.isNotEmpty) 'skillLevels': skillLevels,
    if (equippedSkills.isNotEmpty) 'equippedSkills': equippedSkills,
    if (skillShards.isNotEmpty) 'skillShards': skillShards,
    if (researchLevels.isNotEmpty) 'rsL': researchLevels,
    if (researchDoctrines.isNotEmpty) 'rsD': researchDoctrines,
    if (researchDoctrinePending.isNotEmpty) 'rsDP': researchDoctrinePending,
    if (researchModes.isNotEmpty) 'rsM': researchModes,
    if (wildWish != null) 'wW': wildWish,
    if (researchDoctrineAt.isNotEmpty) 'rsDT': researchDoctrineAt,
    if (duelPresets.isNotEmpty) 'dPs': duelPresets,
    if (autoUpgradeOn) 'kAU': true,
    if (autoStarOn) 'kAS': true,
    if (autoDailyOn) 'kAD': true,
    if (researchSlots.isNotEmpty)
      'rsS': [for (final r in researchSlots) r.toJson()],
    if (researchSamples != 0) 'rsC': researchSamples,
    if (researchSlotsBought != 0) 'rsB': researchSlotsBought,
    if (researchPassExpiresAt != null)
      'researchPassExpiresAt': researchPassExpiresAt!.toUtc().toIso8601String(),
    if (essence.isNotEmpty) 'essence': essence,
    if (nutrients.isNotEmpty) 'nut': nutrients,
    if (growthPotions > 0) 'potions': growthPotions,
    if (potionBuyDay != null) 'potionBuyDay': potionBuyDay,
    if (potionBuyCount > 0) 'potionBuyN': potionBuyCount,
    if (gachaLegendPity > 0) 'gLp': gachaLegendPity,
    if (potionSrvDay != null) 'psD': potionSrvDay,
    if (potionSrvBought > 0) 'psB': potionSrvBought,
    if (potionSrvDrops > 0) 'psR': potionSrvDrops,
    // ⚠️ **비어 있어도 항상 싣는다** — 서버가 "이 앱은 스킬 필드를 안다"를 알아보는
    // 표식이다. 이 키가 없는 업로드(스킬 이전 앱)는 조각·수련을 모르고 올린 것이라
    // 서버가 저장본 값을 지킨다(`GameActions._enforceSkills`).
    'skillGradeShards': skillGradeShards,
    if (skillGachaPity != 0) 'skillGachaPity': skillGachaPity,
    if (skillDayKey != null) 'skillDayKey': skillDayKey,
    if (skillFreeDrawsUsed != 0) 'skillFreeDrawsUsed': skillFreeDrawsUsed,
    if (skillSweepsUsed != 0) 'skillSweepsUsed': skillSweepsUsed,
    if (!skillAutoCast) 'skillAutoCast': false,
    if (!skillExtras.isEmpty) 'skX': skillExtras.toJson(),
    // 비었으면 싣지 않는다(세이브 크기). "몰라서 안 보냄"과 "비움"은 `feat` 로 가른다.
    if (fairy.toJson().isNotEmpty) 'fairy': fairy.toJson(),
    if (skillTrainingId != null && skillTrainingEndsAt != null) ...{
      'skillTrainingId': skillTrainingId,
      'skillTrainingEndsAt': skillTrainingEndsAt!.toUtc().toIso8601String(),
    },
    if (forgeLevel != 0) 'forgeLevel': forgeLevel,
    if (forgeTranscend != 0) 'forgeTranscend': forgeTranscend,
    if (forgeTranscendAt != null)
      'ftAt': forgeTranscendAt!.toUtc().toIso8601String(),
    if (forgeSteps != 0) 'forgeSteps': forgeSteps,
    if (forgeUpAt != null) 'forgeUpAt': forgeUpAt!.toUtc().toIso8601String(),
    if (autoForgeOptions.isNotEmpty)
      'autoForgeOptions': [for (final o in autoForgeOptions) o.key],
    if (autoForgeMinTier > 0) 'autoForgeMinTier': autoForgeMinTier,
    if (autoForgeStrikes > 0) 'autoForgeStrikes': autoForgeStrikes,
    if (forgeStackBought > 0) 'forgeStackBought': forgeStackBought,
    if (forgeRushUntil != null)
      'forgeRushUntil': forgeRushUntil!.toIso8601String(),
    if (!autoForgeStopOnHit) 'autoForgeStopOnHit': false,
    if (adUseDate != null) 'adUseDate': adUseDate,
    if (giftDoubleDate != null) 'giftDoubleDate': giftDoubleDate,
    if (giftDoubleCount != 0) 'giftDoubleCount': giftDoubleCount,
    'lastReadNoticeId': lastReadNoticeId,
    'reviewAsked': reviewAsked,
    if (reviewPromptTier >= 0) 'reviewTier': reviewPromptTier,
    if (reviewOpened) 'reviewOpened': true,
    if (sexSizeMigrated) 'sxm': true,
    'adsRemoved': adsRemoved,
    'buffPassExpiresAt': buffPassExpiresAt?.toIso8601String(),
    'starterBought': starterBought,
    // 기본값이면 키를 생략한다(세이브 크기). 서버 소유라 생략돼도 업로드가 지우지 못한다.
    if (boughtOnce.isNotEmpty) 'boughtOnce': boughtOnce.toList()..sort(),
    if (growthPassExpiresAt != null)
      'growthPassExpiresAt': growthPassExpiresAt!.toIso8601String(),
    if (weeklyBought.isNotEmpty) 'weeklyBought': weeklyBought,
    if (offers.isNotEmpty) 'ofr': offers,
    'ownedSkins': ownedSkins.toList(),
    'redeemedPurchases': redeemedPurchases.toList(),
    'blockedUserIds': blockedUserIds.toList(),
    if (bugFilterMinGrade != Grade.common)
      'bugFilterMinGrade': bugFilterMinGrade.key,
    'passExpiresAt': passExpiresAt?.toIso8601String(),
  };

  /// 모르는 재료 키는 **던지지 않고 건너뛴다** — 신버전이 재료를 하나만 추가해도
  /// 구버전 앱이 그 세이브에서 통째로 죽던 구멍(2026-08-26). 건너뛴 키는
  /// [_unknownIntsFromJson] 이 따로 담아 toJson 이 그대로 되돌려준다.
  static Map<MaterialKind, int> _materialsFromJson(Map<String, dynamic> json) {
    final out = <MaterialKind, int>{};
    for (final e in json.entries) {
      final kind = MaterialKind.fromKeyOrNull(e.key);
      if (kind == null) continue;
      out[kind] = (e.value as num?)?.toInt() ?? 0;
    }
    return out;
  }

  /// 모르는 업그레이드 키도 마찬가지로 건너뛴다.
  static Map<UpgradeKind, int> _upgradesFromJson(Map<String, dynamic> json) {
    final out = <UpgradeKind, int>{};
    for (final e in json.entries) {
      final kind = UpgradeKind.fromKeyOrNull(e.key);
      if (kind == null) continue;
      out[kind] = (e.value as num?)?.toInt() ?? 0;
    }
    return out;
  }

  /// [json] 에서 [isKnown] 이 false 인 항목만 원본 문자열 키 그대로 담는다(보존용).
  static Map<String, int> _unknownIntsFromJson(
    Map<String, dynamic> json,
    bool Function(String key) isKnown,
  ) {
    final out = <String, int>{};
    for (final e in json.entries) {
      if (isKnown(e.key)) continue;
      final v = e.value;
      if (v is num) out[e.key] = v.toInt();
    }
    return out;
  }

  /// 보유량 맵 — 음수는 0(음수를 적으면 서버의 "저장본 − 남은 것" 계산에서 낸 것으로 셌다, 2026-12-27).
  static Map<String, int> _countsFromJson(Map<String, dynamic> json) => {
    for (final e in _intMapFromJson(json).entries)
      e.key: e.value < 0 ? 0 : e.value,
  };

  static Map<String, int> _intMapFromJson(Map<String, dynamic> json) => {
    for (final e in json.entries) e.key: (e.value as num).toInt(),
  };

  /// 꼴이 어긋난 값은 건너뛰는 정수 맵(기기가 올리는 새 필드용).
  static Map<String, int> _safeInts(Object? raw) => {
    if (raw is Map)
      for (final e in raw.entries)
        if (e.value case final num v when v.isFinite) '${e.key}': v.toInt(),
  };

  /// 문자열 맵(교리 등) — 꼴이 틀리면 빈 맵.
  static Map<String, String> _strMapFromJson(Object? raw) => raw is Map
      ? {for (final e in raw.entries) '${e.key}': '${e.value}'}
      : const {};

  /// 알 수 없는 버프 key 는 무시(미래 버전 호환).
  static Map<BuffKind, DateTime> _buffsFromJson(Map<String, dynamic> json) {
    final out = <BuffKind, DateTime>{};
    for (final e in json.entries) {
      final kind = BuffKind.fromKey(e.key);
      if (kind == null) continue;
      out[kind] = DateTime.parse(e.value as String).toUtc();
    }
    return out;
  }
}

/// 사냥터 구조 세대(2026-09-14). 올리면 **모든 유저의 진행도가 그 난이도의
/// 사냥터 1 로** 돌아간다(스테이지·도전 게이지). 난이도·강화·장비·곤충·재화는 그대로.
const int kZoneEpoch = 1;

/// 세대가 낮은 세이브를 지금 구조에 맞춘다. 앱 로드·서버 로드 **양쪽**에서
/// 부른다 — 한쪽만 하면 동기화가 옛 진행도를 되살린다.
///
/// 2026-09-15 사장님 결정(B안): **난이도는 유지**하고 그 난이도의 사냥터 1 부터.
/// 전원 쉬움으로 보내면 보통·어려움까지 갔던 사람이 난이도를 잃고, 다시 올라가며
/// 회차 전환 초기화로 옛 규칙에서 쌓은 강화까지 두 번 잃는다. 어려우면 로드맵에서
/// 아래 난이도로 내려갈 수 있다([selectTierSave]).
SaveGame applyZoneEpoch(SaveGame save) {
  if (save.zoneEpoch >= kZoneEpoch) return save;
  final top = save.maxTierReached > save.difficultyTier
      ? save.maxTierReached
      : save.difficultyTier;
  return save.copyWith(
    stageNumber: 1,
    // 옛 구조의 최고 기록(스테이지 885 등)은 사냥터 구조에서 뜻이 없다.
    bestStage: 0,
    maxTierReached: top,
    zoneKills: 0,
    zoneEpoch: kZoneEpoch,
    // 쓰러져 내려온 한계(zone_fall.dart)도 옛 구조의 스테이지 값이라 비운다.
    clearClimbCap: true,
    // 회차 전환처럼 성장 축을 되돌리지는 않는다 — 강해진 채로 빠르게 뚫는 게
    // 이번 전환의 약속이다.
  );
}
