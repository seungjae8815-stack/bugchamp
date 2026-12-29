import 'package:core_models/core_models.dart' show LocalizedText;
import 'package:meta/meta.dart';

/// 인앱결제 상품 종류(스토어 처리 방식).
enum IapKind {
  consumable('consumable'), // 젤리 등 반복 구매
  nonConsumable('nonConsumable'), // 광고제거·스킨·스타터(1회)
  timed('timed'); // 기간제 패스

  const IapKind(this.key);
  final String key;

  static IapKind fromKey(String k) =>
      values.firstWhere((e) => e.key == k, orElse: () => IapKind.consumable);
}

/// 상품이 게임에 주는 효과 종류.
enum IapType {
  jelly('jelly'), // 젤리 지급
  removeAds('removeAds'), // 광고 제거
  buffPass('buffPass'), // 무한 버프 패스(기간제)
  starter('starter'), // 스타터 패키지(1회 묶음)
  pass('pass'), // 기간제 패스
  skin('skin'), // 코스메틱
  // ── 2026-10 요정·스킬 상품(사장님 확정) ──
  oncePack('oncePack'), // 계정당 1회 묶음(요정·스킬 입문) — `SaveGame.boughtOnce`
  growthPass('growthPass'), // 요정·스킬 성장 패스(기간제 · 매일 지급)
  weekly('weekly'), // 주 1회 묶음 — `SaveGame.weeklyBought`
  // ── 2026-10 연구소 ──
  researchPass('researchPass'), // 연구 패스(기간제 · 방치 중 표본 수집)
  allPass('allPass'), // 올인원 패스 — 네 패스를 각자 기간만큼 한 번에
  // ── 2026-11-18 결제 유도(M5·M7·M8) — 맨 뒤에만 더한다 ──
  fund('fund'), // 성장 기금(계정당 1회 · 보스 수집 마일스톤마다 젤리)
  piggy('piggy'), // 젤리 저금통(날마다 차오른 만큼)
  seasonPass('seasonPass'), // 출석 패스 유료 줄(시즌마다)
  guildPass('guildPass'); // 길드 패스(기간제 · 몫은 길드에서 받는다)

  const IapType(this.key);
  final String key;

  static IapType fromKey(String k) =>
      values.firstWhere((e) => e.key == k, orElse: () => IapType.jelly);
}

/// 상품 구매 시 지급되는 재화·편의 묶음.
///
/// 요정·스킬 칸(2026-10)은 **곤충 전투 스탯이 아니다** — 요정은 방치 런에만, 스킬 조각은
/// 무료 경로(보스·뽑기·소탕)로도 닿는 시간 판매다(§2.8 P2W 선). 결투·대회에는 실리지 않는다.
@immutable
class IapGrant {
  const IapGrant({
    this.jelly = 0,
    this.gold = 0,
    this.chitin = 0,
    this.mineral = 0,
    this.sap = 0,
    this.incubatorSlots = 0,
    this.fairyDust = 0,
    this.fairyStones = const {},
    this.fairyAccelerators = const {},
    this.fairyEggs = const {},
    this.skillGradeShards = const {},
    this.bugEggs = const [],
  });

  final int jelly;
  final int gold;
  final int chitin;
  final int mineral;
  final int sap;

  /// 부화기 슬롯 영구 확장 수(편의 — 스탯 아님).
  final int incubatorSlots;

  /// 요정 가루.
  final int fairyDust;

  /// 속성석(부가 능력치 키 → 개수, `fairies.json → subWeight` 키).
  final Map<String, int> fairyStones;

  /// 가속기(가속기 id → 개수, `fairies.json → accelerators[].id`).
  final Map<String, int> fairyAccelerators;

  /// 요정 알(등급 키 → 개수, `FairyGrade.key`). 산 알은 **자동 분해하지 않는다**.
  final Map<String, int> fairyEggs;

  /// 스킬 만능 조각(등급 키 → 개수, `Grade.key` — `SaveGame.skillGradeShards`).
  final Map<String, int> skillGradeShards;

  /// 곤충 알(종 id + 보장 포텐셜) — 스킨 구매 덤(2026-10-08 사장님 확정: 그 계열 대표종 4성 알).
  /// 포텐셜은 야생 공식으로 4성이 3.4% 뿐이라 체감이 크고, 뽑기(5성 8%)·합성으로도 닿는 물건이라 시간 판매다.
  /// 이색은 붙이지 않는다(결투 능력치 +30% — 결제로 이색을 주면 결투 P2W).
  final List<({String species, int potential})> bugEggs;

  /// 요정 칸이 하나라도 있는가(요정 설정이 있어야 지급할 수 있다 — 알은 요정함 상한을 본다).
  bool get hasFairy =>
      fairyDust > 0 ||
      fairyStones.values.any((v) => v > 0) ||
      fairyAccelerators.values.any((v) => v > 0) ||
      fairyEggs.values.any((v) => v > 0);

  bool get isEmpty =>
      jelly == 0 &&
      gold == 0 &&
      chitin == 0 &&
      mineral == 0 &&
      sap == 0 &&
      incubatorSlots == 0 &&
      !hasFairy &&
      bugEggs.isEmpty &&
      !skillGradeShards.values.any((v) => v > 0);

  static Map<String, int> _intMap(Object? v) => {
    if (v is Map)
      for (final e in v.entries)
        if (e.value is num && (e.value as num).toInt() > 0)
          '${e.key}': (e.value as num).toInt(),
  };

  factory IapGrant.fromJson(Map<String, dynamic> json) => IapGrant(
    jelly: (json['jelly'] as num?)?.toInt() ?? 0,
    gold: (json['gold'] as num?)?.toInt() ?? 0,
    chitin: (json['chitin'] as num?)?.toInt() ?? 0,
    mineral: (json['mineral'] as num?)?.toInt() ?? 0,
    sap: (json['sap'] as num?)?.toInt() ?? 0,
    incubatorSlots: (json['incubatorSlots'] as num?)?.toInt() ?? 0,
    fairyDust: (json['fairyDust'] as num?)?.toInt() ?? 0,
    fairyStones: _intMap(json['fairyStones']),
    fairyAccelerators: _intMap(json['fairyAccelerators']),
    fairyEggs: _intMap(json['fairyEggs']),
    skillGradeShards: _intMap(json['skillGradeShards']),
    bugEggs: [
      for (final e in (json['bugEggs'] as List? ?? const []))
        if (e is Map && e['species'] is String)
          (
            species: e['species'] as String,
            potential: ((e['potential'] as num?)?.toInt() ?? 1).clamp(1, 5),
          ),
    ],
  );
}

/// 상품 1개 정의 (assets/data/iap.json).
@immutable
class IapProduct {
  const IapProduct({
    required this.id,
    required this.kind,
    required this.type,
    required this.priceKrw,
    this.name,
    this.desc,
    this.sort = 0,
    this.bonusPct = 0,
    this.discountPct = 0,
    this.firstBonusJelly = 0,
    this.skinId,
    this.grant = const IapGrant(),
    this.image,
    this.iosId,
    this.hidden = false,
  });

  /// 스토어 상품 ID(구글 플레이 콘솔에 동일하게 등록).
  final String id;

  /// 표시용 다국어 이름·설명(JSON `{ko,en,ja}`). 없으면 UI 가 id 로 대체.
  final LocalizedText? name;
  final LocalizedText? desc;
  final IapKind kind;
  final IapType type;
  final int priceKrw;
  final int sort;

  /// 상점에서 감춘다(판매 중단). 상품 정의는 남긴다 — **이미 산 사람의 혜택
  /// 지급 로직이 상품 정의를 참조**하므로, 지우면 보유자 혜택까지 사라진다.
  /// (광고 제거 패스: 광고 없는 운영 전환으로 핵심 가치가 소멸 → 판매 중단.)
  final bool hidden;

  /// iOS(App Store) 전용 제품 ID. null 이면 [id] 그대로.
  ///
  /// ⚠️ idle_pass 가 ASC 에 **비소모품으로 잘못 생성**돼 있었다(2026-08-20
  /// 발견). iOS 는 재구매 가능 여부를 ASC 유형이 정하는데 유형은 생성 후
  /// 변경 불가, 제품 ID 는 재사용 불가 — 그래서 iOS 만 새 ID(소모품)를 쓴다.
  /// Play 는 기존 ID 그대로다(consume 방식이라 유형 문제가 없다).
  /// 서버·앱의 상품 해석은 [IapConfig.byId] 가 별칭까지 매칭한다.
  final String? iosId;

  /// 상품 그림 파일명(확장자 없이). `assets/images/shop/{image}.webp`.
  ///
  /// 코드에 경로를 박지 않는다(§6) — 상품을 늘릴 때 JSON 만 고치면 된다.
  /// 파일이 없으면 UI 가 타입별 아이콘으로 떨어지므로 화면은 깨지지 않는다.
  final String? image;

  /// 젤리 팩 보너스 표기(%). 0이면 미표기.
  final int bonusPct;

  /// 묶음 할인 표기(%) — 묶인 상품을 따로 살 때보다 싼 만큼(올인원 패스 40%, 2026-10-25). 0이면 미표기.
  /// ⚠️ 실제 가격에서 계산한 사실만 적는다(`iap_products_test` 가 묶음 합과 대조).
  final int discountPct;

  /// 이 상품을 **계정에서 처음** 살 때 더 주는 젤리(2026-11-09 사장님 확정 — 젤리 팩 첫 구매 2배). 0 이면 없음.
  /// 기록은 서버 소유 `boughtOnce` 에 상품 id 로 남긴다([applyIapGrant]) — 구버전 앱·세이브 편집으로 다시 못 받는다.
  /// 결제로만 받는 1회분이라 젤리 수도꼭지 규칙(무한 통로 금지)과 무관하다.
  final int firstBonusJelly;

  /// 스킨 상품이면 적용 스킨 id.
  final String? skinId;

  final IapGrant grant;

  factory IapProduct.fromJson(Map<String, dynamic> json) => IapProduct(
    id: json['id'] as String,
    name: json['name'] == null
        ? null
        : LocalizedText.fromJson(json['name'] as Map<String, dynamic>),
    desc: json['desc'] == null
        ? null
        : LocalizedText.fromJson(json['desc'] as Map<String, dynamic>),
    kind: IapKind.fromKey(json['kind'] as String? ?? 'consumable'),
    type: IapType.fromKey(json['type'] as String? ?? 'jelly'),
    priceKrw: (json['priceKrw'] as num?)?.toInt() ?? 0,
    sort: (json['sort'] as num?)?.toInt() ?? 0,
    hidden: json['hidden'] == true,
    bonusPct: (json['bonusPct'] as num?)?.toInt() ?? 0,
    discountPct: (json['discountPct'] as num?)?.toInt() ?? 0,
    firstBonusJelly: (json['firstBonusJelly'] as num?)?.toInt() ?? 0,
    skinId: json['skinId'] as String?,
    image: json['image'] as String?,
    iosId: json['iosId'] as String?,
    grant: json['grant'] == null
        ? const IapGrant()
        : IapGrant.fromJson(json['grant'] as Map<String, dynamic>),
  );
}

/// 스킨 1종의 적용 규칙 (코스메틱 — 스탯 영향 없음).
///
/// [speciesPrefix] 로 시작하는 종의 **내 곤충**에 [effect] 색 처리를 입힌다.
/// prefix 가 없으면 곤충이 아닌 곳(예: 아레나 테마)에 쓰는 스킨.
@immutable
class SkinDef {
  const SkinDef({
    required this.id,
    required this.effect,
    this.speciesPrefix,
    this.releaseBonusPct = 0,
    this.incubateSpeedPct = 0,
    this.breedSpeedPct = 0,
    this.artSpecies = const {},
  });

  final String id;

  /// 색 처리 종류: 'gold' | 'albino' | 'arenaTheme'.
  final String effect;

  /// 적용 대상 종 접두사(예: 'rhino_' = 장수풍뎅이 계열).
  final String? speciesPrefix;

  /// 이 계열을 분해·방생할 때 재료 +N%.
  ///
  /// ⚠️ **전투 스탯은 절대 붙이지 않는다**(§2.6 스탯 직접 판매 금지).
  /// 대회 경품이 실물이라 결제로 순위가 바뀌면 도박성 시비가 된다.
  /// 시간·재료는 편의지 전력이 아니라 트로피·대회 순위에 영향이 없다.
  final int releaseBonusPct;

  /// 이 계열 알의 부화 시간 −N%.
  final int incubateSpeedPct;

  /// 이 계열 짝짓기(산란) 시간 −N%(2026-10-08 사장님 확정 — 스킨 메리트 강화). 편의·시간이라 전력이 아니다.
  final int breedSpeedPct;

  /// **전용 그림이 있는 종**. 여기 있는 종은 `{종}_adult_{n}_{effect}.webp` 를
  /// 쓰고 색 필터를 입히지 않는다 — 그림이 이미 그 색이라 두 번 물들면 뭉갠다.
  final Set<String> artSpecies;

  factory SkinDef.fromJson(Map<String, dynamic> json) => SkinDef(
    id: json['id'] as String,
    effect: json['effect'] as String? ?? 'gold',
    speciesPrefix: json['speciesPrefix'] as String?,
    releaseBonusPct: (json['releaseBonusPct'] as num?)?.toInt() ?? 0,
    incubateSpeedPct: (json['incubateSpeedPct'] as num?)?.toInt() ?? 0,
    breedSpeedPct: (json['breedSpeedPct'] as num?)?.toInt() ?? 0,
    artSpecies: {
      for (final x in (json['artSpecies'] as List? ?? const [])) '$x',
    },
  );
}

/// 인앱결제 카탈로그 + 패스/광고제거 효과 수치 (assets/data/iap.json, §6).
@immutable
class IapConfig {
  const IapConfig({
    required this.products,
    this.skins = const [],
    this.currency = 'KRW',
    this.passDurationDays = 30,
    this.passDailyJelly = 30,
    this.passOfflineCapHours = 12,
    this.passIdleGoldMult = 1.2,
    this.buffPassDurationDays = 30,
    this.growthPassDurationDays = 30,
    this.researchPassDurationDays = 30,
    this.guildPassDurationDays = 30,
    this.growthPassDaily = const IapGrant(),
    this.shopDailyFree = const IapGrant(),
    this.shopDailyFreeDesc,
    this.firstGift = const IapGrant(),
    this.firstGiftDesc,
    this.tierBonusHours = 0,
    this.tierBonusJellyPct = 0,
    this.fundMilestones = const [],
    this.piggyPerDay = 0,
    this.piggyCap = 0,
    this.piggyMin = 0,
    this.seasonAnchor = '',
    this.seasonWeeks = 4,
    this.seasonFree = const [],
    this.seasonPaid = const [],
    this.seasonFreeDesc = const [],
    this.seasonPaidDesc = const [],
  });

  /// 출석 보상 설명(목록과 같은 순서 · 화면 표시용).
  final List<LocalizedText?> seasonFreeDesc;
  final List<LocalizedText?> seasonPaidDesc;

  /// 성장 기금(2026-11-18) — 모은 보스 수 [bosses] 에 닿을 때마다 [jelly]. 오름차순.
  final List<({int bosses, int jelly})> fundMilestones;

  /// 젤리 저금통 — 하루 [piggyPerDay] 씩 [piggyCap] 까지 차고, [piggyMin] 이상이어야 깰 수 있다(0 = 끔).
  final int piggyPerDay;
  final int piggyCap;
  final int piggyMin;

  /// 출석 패스 — 첫 시즌이 시작하는 주(`yyyy-MM-dd`, 결투 시즌 주 id) · 시즌 길이(주).
  /// 출석 d일째 보상 = 목록의 (d−1) % 길이 번째(무료 줄 · 유료 줄). 비어 있으면 끔.
  final String seasonAnchor;
  final int seasonWeeks;
  final List<IapGrant> seasonFree;
  final List<IapGrant> seasonPaid;

  /// 종류가 [type] 인 첫 상품(기금·저금통·출석 패스는 하나씩).
  IapProduct? firstOfType(IapType type) =>
      products.where((p) => p.type == type).firstOrNull;

  /// 상점 **매일 무료 1개**(2026-11-18). ⚠️ 젤리를 넣지 않는다(매일 도는 통로) · 서버 업로드 검사 여유보다 한참 작게.
  final IapGrant shopDailyFree;
  final LocalizedText? shopDailyFreeDesc;

  /// 계정의 **첫 결제**에 한 번 얹는 선물(2026-11-18) — 표식은 `boughtOnce` 의 `kFirstGiftMark`(core_save).
  final IapGrant firstGift;
  final LocalizedText? firstGiftDesc;

  /// 새 최고 난이도에 들어선 뒤 [tierBonusHours] 시간 동안 젤리 팩 지급량 +[tierBonusJellyPct]%(0 = 끔).
  final int tierBonusHours;
  final int tierBonusJellyPct;

  final List<IapProduct> products;

  /// 스킨 적용 규칙(구매한 스킨이 실제로 보이게 하는 정의).
  final List<SkinDef> skins;

  final String currency;

  /// [speciesId] 에 적용될 스킨 효과. [owned] 에 없는 스킨은 무시.
  /// 없으면 null(기본 외형).
  String? skinEffectFor(Set<String> owned, String speciesId) {
    for (final s in skins) {
      final p = s.speciesPrefix;
      if (p == null || !owned.contains(s.id)) continue;
      if (speciesId.startsWith(p)) return s.effect;
    }
    return null;
  }

  /// [speciesId] 에 **전용 스킨 그림**이 있는가(= 색 필터를 입히면 안 되는가).
  bool skinHasArt(String effect, String speciesId) {
    for (final s in skins) {
      if (s.effect == effect) return s.artSpecies.contains(speciesId);
    }
    return false;
  }

  /// [speciesId] 에 걸린 스킨의 **계열 편의 보너스**. 미보유면 0.
  ///
  /// ⚠️ 근거는 세이브의 `ownedSkins` — **서버 소유 필드**라 위조할 수 없다.
  /// 방어팀 행에 실어 보내는 `skin` 값(그림용)과 혼동하지 말 것. 그쪽은
  /// 클라가 주장하는 값이고, 이 보너스와 아무 상관이 없다.
  ({int releaseBonusPct, int incubateSpeedPct, int breedSpeedPct}) skinPerkFor(
    Set<String> owned,
    String speciesId,
  ) {
    for (final s in skins) {
      final p = s.speciesPrefix;
      if (p == null || !owned.contains(s.id)) continue;
      if (speciesId.startsWith(p)) {
        return (
          releaseBonusPct: s.releaseBonusPct,
          incubateSpeedPct: s.incubateSpeedPct,
          breedSpeedPct: s.breedSpeedPct,
        );
      }
    }
    return (releaseBonusPct: 0, incubateSpeedPct: 0, breedSpeedPct: 0);
  }

  /// 계열 보너스를 적용한 분해·방생 재료량.
  int skinnedReleaseMaterial(int base, Set<String> owned, String speciesId) {
    final pct = skinPerkFor(owned, speciesId).releaseBonusPct;
    return pct <= 0 ? base : (base * (100 + pct) / 100).round();
  }

  /// 계열 보너스를 적용한 부화 시간(초). **1초 밑으로는 안 내려간다.**
  int skinnedIncubateSeconds(int base, Set<String> owned, String speciesId) {
    final pct = skinPerkFor(owned, speciesId).incubateSpeedPct;
    if (pct <= 0) return base;
    final v = (base * (100 - pct) / 100).round();
    return v < 1 ? 1 : v;
  }

  /// 계열 보너스를 적용한 짝짓기(산란) 시간(초). **1초 밑으로는 안 내려간다.**
  int skinnedBreedSeconds(int base, Set<String> owned, String speciesId) {
    final pct = skinPerkFor(owned, speciesId).breedSpeedPct;
    if (pct <= 0) return base;
    final v = (base * (100 - pct) / 100).round();
    return v < 1 ? 1 : v;
  }

  /// 보유한 스킨 중 곤충이 아닌 대상(아레나 테마 등)의 효과들.
  bool ownsEffect(Set<String> owned, String effect) => skins.any(
    (s) =>
        s.effect == effect && s.speciesPrefix == null && owned.contains(s.id),
  );

  /// 패스 기간(일)·매일 젤리·오프라인 상한(시간)·방치 골드 배율.
  final int passDurationDays;
  final int passDailyJelly;
  final int passOfflineCapHours;
  final double passIdleGoldMult;

  /// 무한 버프 패스 기간(일).
  final int buffPassDurationDays;

  /// 요정·스킬 성장 패스 기간(일).
  final int growthPassDurationDays;

  /// 연구 패스 기간(일).
  final int researchPassDurationDays;

  /// 길드 패스 기간(일).
  final int guildPassDurationDays;

  /// 성장 패스 **매일** 지급 묶음(요정 가루·만능 조각·가속기). ⚠️ 젤리를 넣지 않는다 —
  /// 매일 도는 통로라 젤리 수도꼭지 규칙(§2.6)에 걸린다. 서버 업로드 검사 여유
  /// (가루 500 · 아이템 10 · 조각 급증)보다 한참 작아야 한다(`iap_grant_test`).
  final IapGrant growthPassDaily;

  /// 정렬된 상품 목록(sort 오름차순).
  /// 상점 표시용 — 판매 중단(hidden) 상품은 뺀다.
  List<IapProduct> get sorted =>
      [...products.where((p) => !p.hidden)]
        ..sort((a, b) => a.sort.compareTo(b.sort));

  /// [type] 에 해당하는 상품들(정렬 유지).
  List<IapProduct> byType(IapType type) =>
      sorted.where((p) => p.type == type).toList();

  /// 대표 ID **또는 iOS 전용 ID**로 상품을 찾는다.
  ///
  /// 스토어(영수증·구매 스트림)가 돌려주는 ID 는 플랫폼에 따라 다를 수 있다 —
  /// 서버 지급([grantPurchase])과 앱 지급이 같은 해석을 쓰도록 여기 한 곳에 둔다.
  IapProduct? byId(String id) {
    for (final p in products) {
      if (p.id == id || p.iosId == id) return p;
    }
    return null;
  }

  factory IapConfig.fromJson(Map<String, dynamic> json) => IapConfig(
    products: [
      for (final p in (json['products'] as List? ?? const []))
        IapProduct.fromJson(p as Map<String, dynamic>),
    ],
    skins: [
      for (final s in (json['skins'] as List? ?? const []))
        SkinDef.fromJson(s as Map<String, dynamic>),
    ],
    currency: json['currency'] as String? ?? 'KRW',
    passDurationDays: (json['passDurationDays'] as num?)?.toInt() ?? 30,
    passDailyJelly: (json['passDailyJelly'] as num?)?.toInt() ?? 30,
    passOfflineCapHours: (json['passOfflineCapHours'] as num?)?.toInt() ?? 12,
    passIdleGoldMult: (json['passIdleGoldMult'] as num?)?.toDouble() ?? 1.2,
    buffPassDurationDays: (json['buffPassDurationDays'] as num?)?.toInt() ?? 30,
    growthPassDurationDays:
        (json['growthPassDurationDays'] as num?)?.toInt() ?? 30,
    researchPassDurationDays:
        (json['researchPassDurationDays'] as num?)?.toInt() ?? 30,
    guildPassDurationDays:
        (json['guildPassDurationDays'] as num?)?.toInt() ?? 30,
    growthPassDaily: json['growthPassDaily'] is Map<String, dynamic>
        ? IapGrant.fromJson(json['growthPassDaily'] as Map<String, dynamic>)
        : const IapGrant(),
    shopDailyFree: _offerGrant(json['shopDailyFree']),
    shopDailyFreeDesc: _offerDesc(json['shopDailyFree']),
    firstGift: _offerGrant(json['firstPurchaseGift']),
    firstGiftDesc: _offerDesc(json['firstPurchaseGift']),
    tierBonusHours: switch (json['tierEntryBonus']) {
      {'hours': final num h} => h.toInt(),
      _ => 0,
    },
    tierBonusJellyPct: switch (json['tierEntryBonus']) {
      {'jellyPct': final num v} => v.toInt(),
      _ => 0,
    },
    fundMilestones: [
      if (json['growthFund'] case {'milestones': final List ms})
        for (final m in ms)
          if (m case {'bosses': final num b, 'jelly': final num j})
            (bosses: b.toInt(), jelly: j.toInt()),
    ]..sort((a, b) => a.bosses.compareTo(b.bosses)),
    piggyPerDay: _int(json['piggyBank'], 'perDay'),
    piggyCap: _int(json['piggyBank'], 'cap'),
    piggyMin: _int(json['piggyBank'], 'min'),
    seasonAnchor: switch (json['seasonPass']) {
      {'anchor': final String a} => a,
      _ => '',
    },
    seasonWeeks: switch (_int(json['seasonPass'], 'weeks')) {
      final w when w > 0 => w,
      _ => 4,
    },
    seasonFree: _grants(
      json['seasonPass'] is Map ? (json['seasonPass'] as Map)['free'] : null,
    ),
    seasonPaid: _grants(
      json['seasonPass'] is Map ? (json['seasonPass'] as Map)['paid'] : null,
    ),
    seasonFreeDesc: _descs(
      json['seasonPass'] is Map ? (json['seasonPass'] as Map)['free'] : null,
    ),
    seasonPaidDesc: _descs(
      json['seasonPass'] is Map ? (json['seasonPass'] as Map)['paid'] : null,
    ),
  );

  static int _int(Object? o, String k) =>
      o is Map && o[k] is num ? (o[k] as num).toInt() : 0;

  static List<IapGrant> _grants(Object? o) => [
    if (o is List)
      for (final g in o) _offerGrant(g),
  ];

  static List<LocalizedText?> _descs(Object? o) => [
    if (o is List)
      for (final g in o) _offerDesc(g),
  ];

  static IapGrant _offerGrant(Object? o) => switch (o) {
    {'grant': final Map<String, dynamic> g} => IapGrant.fromJson(g),
    _ => const IapGrant(),
  };

  static LocalizedText? _offerDesc(Object? o) => switch (o) {
    {'desc': final Map<String, dynamic> d} => LocalizedText.fromJson(d),
    _ => null,
  };
}
