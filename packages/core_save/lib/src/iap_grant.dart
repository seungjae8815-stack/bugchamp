import 'dart:math' as math;

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';

import 'fairy_progress.dart';
import 'offers.dart';
import 'save_game.dart';
import 'tier_progress.dart';

/// 인앱결제 지급 규칙 — **한 곳**(CLAUDE.md §4, 로직 복제 금지).
///
/// 서버 `GameActions.grantPurchase`(권위 지급)와 앱 `SaveController.applyPurchase`(서버가 없을 때의
/// 로컬 지급)가 같은 함수를 부른다. 한쪽만 고치면 "로컬에선 들어왔는데 서버 세이브엔 없다"가 된다.
///
/// 여기는 **무엇을 주는가**만 정한다. 중복 지급(purchaseId)·계정당 1회 거절(`already_owned`)
/// 판단은 호출부 몫이다 — 서버는 운영 지급 예외를, 앱은 조용한 성공을 다르게 처리한다.

/// 결제 상품의 "이번 주" id — 결투 시즌과 **같은 월요일 09:00(KST) 경계**(`seasonStartAt`).
String iapWeekId(DateTime now, BattleConfig battle) =>
    seasonIdOf(seasonStartAt(now, battle), battle);

/// 주간 묶음을 다시 살 수 있게 되는 시각(다음 주 경계, UTC).
DateTime iapNextWeekAt(DateTime now, BattleConfig battle) =>
    seasonEndAt(now, battle);

/// 상점이 구매 버튼을 막아야 하는 이유.
enum IapBlock {
  /// 살 수 있다.
  none,

  /// 계정당 1회 상품을 이미 샀다(스타터·입문 패키지).
  owned,

  /// 주 1회 상품을 이번 주에 이미 샀다.
  thisWeek,

  /// 곤충 알을 주는 상품인데 채집함에 빈칸이 없다(2026-10-08 — 산 알이 정리에서 잘리지 않게 사기 전에 막는다).
  storageFull,

  /// 지금은 살 수 없다(2026-11-18) — 저금통이 아직 덜 찼거나 출석 패스 시즌 밖.
  notYet,
}

/// [p] 를 지금 살 수 있는가 — **앱이 결제창을 열기 전에** 본다.
///
/// ⚠️ 주간 묶음은 서버가 거절하지 않는다([applyIapGrant] 주석). 그래서 막는 곳은 여기뿐이다.
IapBlock iapPurchaseBlock(
  SaveGame s,
  IapProduct p, {
  required BattleConfig battle,
  required DateTime now,
  IapConfig? iap,
}) {
  final eggs = p.grant.bugEggs.length;
  if (eggs > 0 && s.storageUsed + eggs > s.storageCapacity) {
    return IapBlock.storageFull;
  }
  switch (p.type) {
    case IapType.starter:
      return s.starterBought ? IapBlock.owned : IapBlock.none;
    case IapType.oncePack || IapType.fund:
      return s.boughtOnce.contains(p.id) ? IapBlock.owned : IapBlock.none;
    case IapType.piggy:
      return iap != null && piggyJelly(s, iap, now) >= iap.piggyMin
          ? IapBlock.none
          : IapBlock.notYet;
    case IapType.seasonPass:
      final id = iap == null ? null : seasonPassId(s, iap, now);
      if (id == null) return IapBlock.notYet;
      return seasonPaidOn(s, id) ? IapBlock.owned : IapBlock.none;
    case IapType.weekly:
      return s.weeklyBought[p.id] == iapWeekId(now, battle)
          ? IapBlock.thisWeek
          : IapBlock.none;
    default:
      return IapBlock.none;
  }
}

/// [p] 를 지금 사면 첫 구매 보너스([IapProduct.firstBonusJelly])를 받는가 — 상점 표시와 지급이 같은 판정.
bool iapFirstBonusAvailable(SaveGame s, IapProduct p) =>
    p.firstBonusJelly > 0 && !s.boughtOnce.contains(p.id);

/// 첫 결제 선물을 받았다는 표식 — 서버 소유 `boughtOnce` 에 상품 id 와 함께 적는다(새 필드 없이).
const kFirstGiftMark = '_firstGift';

/// 다음 결제에 첫 결제 선물([IapConfig.firstGift])이 얹히는가 — 홈 아이콘·상점 표시와 지급이 같은 판정.
bool iapFirstGiftAvailable(SaveGame s, IapConfig iap) =>
    !iap.firstGift.isEmpty && !s.boughtOnce.contains(kFirstGiftMark);

/// 난이도 진입 기념 보너스가 끝나는 시각(UTC). 꺼져 있거나 쉬움이거나 기록이 없으면 null.
/// `topTierAt` 은 서버가 적는 값(`tTA`)이라 진짜 기한이다.
DateTime? iapTierBonusEndsAt(SaveGame s, IapConfig iap) {
  final at = s.topTierAt;
  if (iap.tierBonusHours <= 0 || iap.tierBonusJellyPct <= 0) return null;
  if (at == null || s.topTier < 1) return null;
  return at.add(Duration(hours: iap.tierBonusHours));
}

/// [p] 를 [now] 에 사면 난이도 진입 기념으로 더 받는 젤리(없으면 0). 첫 구매 2배가 남은 팩은 2배만(큰 쪽 하나).
/// [grace] = 결제창을 연 뒤 지급까지 걸리는 시간 여유(지급 쪽만 준다 — 화면은 0).
int iapTierBonusJelly(
  SaveGame s,
  IapProduct p,
  IapConfig iap,
  DateTime now, {
  Duration grace = Duration.zero,
}) {
  if (p.type != IapType.jelly || iapFirstBonusAvailable(s, p)) return 0;
  final end = iapTierBonusEndsAt(s, iap);
  if (end == null || now.toUtc().isAfter(end.add(grace))) return 0;
  return p.grant.jelly * iap.tierBonusJellyPct ~/ 100;
}

/// 계정당 1회 상품인가(두 번째 영수증을 거절하는 대상).
bool iapIsOncePerAccount(IapProduct p) =>
    p.type == IapType.starter ||
    p.type == IapType.oncePack ||
    p.type == IapType.fund;

/// [p] 의 지급 내용에 요정 설정이 필요한데 없는가 — 호출부는 지급을 **보류**한다(실패가 아니라 재시도).
/// 알은 요정함 상한·넘침 가루를 설정에서 읽는다.
/// 출석 패스 유료 줄은 밀린 보상에 요정 물건이 들 수 있어 늘 필요한 것으로 본다.
bool iapNeedsFairyConfig(IapProduct p) =>
    p.grant.hasFairy || p.type == IapType.seasonPass;

/// 구매 1건을 세이브에 반영한 사본. [purchaseId] 가 있으면 지급 기록에 더한다.
///
/// - 재화·재료·부화기 슬롯·요정(가루·속성석·가속기·알)·스킬 만능 조각은 `grant` 대로.
///   산 알은 **자동 분해하지 않는다**(`autoRelease: false`). 요정함이 차 있어도 여유 칸(`boxPurchaseSlack`)만큼 더 들어간다.
/// - 기간제(곤충학자·무한 버프·성장 패스)는 남은 기간에 **이어 붙인다**.
/// - 계정당 1회(스타터·입문 패키지)는 표식을 남긴다.
/// - 주간 묶음은 이번 주 id 를 적는다.
///
/// ⚠️ **주간 묶음의 같은 주 두 번째 영수증도 지급한다**(거절하지 않는다). 결제가 이미 끝난 영수증을
/// 서버가 거절하면 앱이 스토어에 완료 통보를 못 하고, 승인되지 않은 주문을 구글이 3일 뒤 자동
/// 환불한다 — 물건은 안 나갔는데 결제 기록만 꼬인다(2026-09-11 스타터 사고와 같은 구조).
/// 소모성이라 Play 가 "이미 보유"로 막아 주지도 않는다. 두 번째 영수증이 오는 길은 앱의 구매 전 차단을
/// 뚫은 경우(옛 세이브로 연 상점·두 기기 동시 구매)뿐이고, 그 사람은 **돈을 한 번 더 냈다** — 물건을 주는
/// 쪽이 맞다. 중복 지급은 purchaseId 로 막는다(같은 영수증 재전달은 한 번만).
SaveGame applyIapGrant(
  SaveGame s,
  IapProduct p,
  IapConfig iap, {
  required BattleConfig battle,
  required DateTime now,
  FairyConfig? fairy,
  String? purchaseId,
  Species? Function(String speciesId)? speciesOf,
  bool newGen = false,
  int bosses = 0,
}) {
  final t = now.toUtc();
  var out = applyGrantGoods(s, p.grant, fairy);
  out = _grantBugEggs(out, p.grant, t, purchaseId, speciesOf, newGen);
  // 첫 구매 보너스(2026-11-09) — 이 계정이 이 상품을 처음 사면 한 번 더 준다. 판정은 지급 **전** 세이브로.
  // 운영 지급(`admin:상품:사유`, 서버 /admin/grant)은 결제가 아니라 뺀다 — 붙이면 보상 팩이 2배로 나가고
  // 그 유저는 진짜 첫 결제 때 보너스를 못 받는다.
  final firstBonus =
      !(purchaseId?.startsWith('admin:') ?? false) &&
      iapFirstBonusAvailable(s, p);
  final real = !(purchaseId?.startsWith('admin:') ?? false);
  // 난이도 진입 기념(2026-11-18) — 결제창을 연 뒤 지급까지의 시간은 10분 봐준다. 판정은 지급 전 세이브로.
  final extraJelly =
      (firstBonus ? p.firstBonusJelly : 0) +
      (real
          ? iapTierBonusJelly(s, p, iap, t, grace: const Duration(minutes: 10))
          : 0);
  if (extraJelly > 0) {
    out = out.copyWith(
      materials: {
        ...out.materials,
        MaterialKind.jelly:
            (out.materials[MaterialKind.jelly] ?? 0) + extraJelly,
      },
    );
  }
  // 첫 결제 선물(2026-11-18) — 어떤 상품이든 계정의 첫 결제에 한 번. 요정 설정이 없으면 다음 결제로 미룬다(알을 잃지 않게).
  final gift =
      real &&
      iapFirstGiftAvailable(s, iap) &&
      !(iap.firstGift.hasFairy && fairy == null);
  if (gift) out = applyGrantGoods(out, iap.firstGift, fairy);

  DateTime? extend(DateTime? cur, int days) {
    final base = (cur != null && cur.isAfter(t)) ? cur : t;
    return base.add(Duration(days: days));
  }

  final done = out.copyWith(
    adsRemoved: out.adsRemoved || p.type == IapType.removeAds,
    starterBought: out.starterBought || p.type == IapType.starter,
    // 첫 구매 보너스를 받은 상품도 적는다 — 이 집합은 1회 상품(oncePack)만 구매를 막으므로
    // 젤리 팩 재구매에는 영향이 없다([iapPurchaseBlock]).
    boughtOnce: {
      ...out.boughtOnce,
      if (p.type == IapType.oncePack || p.type == IapType.fund || firstBonus)
        p.id,
      if (gift) kFirstGiftMark,
    },
    weeklyBought: p.type == IapType.weekly
        ? {...out.weeklyBought, p.id: iapWeekId(t, battle)}
        : out.weeklyBought,
    ownedSkins: p.skinId == null
        ? out.ownedSkins
        : {...out.ownedSkins, p.skinId!},
    passExpiresAt: (p.type == IapType.pass || p.type == IapType.allPass)
        ? extend(out.passExpiresAt, iap.passDurationDays)
        : out.passExpiresAt,
    buffPassExpiresAt: (p.type == IapType.buffPass || p.type == IapType.allPass)
        ? extend(out.buffPassExpiresAt, iap.buffPassDurationDays)
        : out.buffPassExpiresAt,
    growthPassExpiresAt:
        (p.type == IapType.growthPass || p.type == IapType.allPass)
        ? extend(out.growthPassExpiresAt, iap.growthPassDurationDays)
        : out.growthPassExpiresAt,
    researchPassExpiresAt:
        (p.type == IapType.researchPass || p.type == IapType.allPass)
        ? extend(out.researchPassExpiresAt, iap.researchPassDurationDays)
        : out.researchPassExpiresAt,
    redeemedPurchases: purchaseId == null
        ? out.redeemedPurchases
        : {...out.redeemedPurchases, purchaseId},
  );
  // 결제 유도 상품 3종(2026-11-18, `offers.dart`) — 기금은 이미 닿은 마일스톤([bosses] = 모은 보스 수)을 사는 즉시,
  // 저금통은 든 만큼, 출석 패스는 이번 시즌에 이미 출석한 날의 유료 보상을 한꺼번에.
  return switch (p.type) {
    IapType.fund => claimFund(done, iap, bosses) ?? done,
    IapType.piggy => breakPiggy(done, iap, t),
    IapType.guildPass => buyGuildPass(done, iap, t),
    IapType.seasonPass => buySeasonPass(done, iap, battle, t, fairy: fairy),
    _ => done,
  };
}

/// 성장 패스 매일 지급 기록 키(`dailyClaims` 재사용 — 곤충학자 패스 매일 젤리 `_iapDaily` 와 같은 방식).
const kGrowthPassDailyKey = '_growthDaily';

/// 성장 패스 **오늘 몫**을 준다. 패스가 없거나 오늘([today], 기기 날짜 키) 이미 받았으면 null.
///
/// 처리는 기기에서 한다(곤충학자 패스 매일 젤리와 같다). 서버는 업로드 검사 여유(가루 500 ·
/// 속성석·가속기 10 · 조각 급증 여유) 안에서 통과시킨다 — 하루 지급량이 그보다 한참 작아야 한다.
/// 밀린 날을 몰아 주지 않는다(하루 한 번, 켠 날만).
SaveGame? claimGrowthPassDaily(
  SaveGame s,
  IapConfig iap, {
  required DateTime now,
  required String today,
  FairyConfig? fairy,
}) {
  if (!s.growthPassActive(now.toUtc())) return null;
  if (s.dailyClaims[kGrowthPassDailyKey] == today) return null;
  final g = iap.growthPassDaily;
  if (g.isEmpty) return null;
  if (g.hasFairy && fairy == null) return null;
  final out = applyGrantGoods(s, g, fairy);
  return out.copyWith(
    dailyClaims: {...out.dailyClaims, kGrowthPassDailyKey: today},
  );
}

/// 상점 매일 무료 기록 키(`dailyClaims` — 성장 패스 하루 몫과 같은 방식).
const kShopFreeDailyKey = '_shopFree';

/// 상점 **오늘의 무료 선물**([IapConfig.shopDailyFree])을 준다. 없거나 오늘([today], 기기 날짜 키) 이미 받았으면 null.
/// 기기에서 처리한다 — 서버는 업로드 검사 여유 안에서 통과시킨다(하루 지급량이 그보다 한참 작아야 한다).
SaveGame? claimShopDailyFree(
  SaveGame s,
  IapConfig iap, {
  required String today,
  FairyConfig? fairy,
}) {
  final g = iap.shopDailyFree;
  if (g.isEmpty || s.dailyClaims[kShopFreeDailyKey] == today) return null;
  if (g.hasFairy && fairy == null) return null;
  final out = applyGrantGoods(s, g, fairy);
  return out.copyWith(
    dailyClaims: {...out.dailyClaims, kShopFreeDailyKey: today},
  );
}

/// 곤충 알(스킨 구매 덤) — 종·포텐셜 고정, 나머지(크기·기질·오행·성별)는 굴린다. 이색 없음.
///
/// 굴림 seed 는 **영수증 id 해시** — 같은 영수증이 다시 와도(중복 지급은 purchaseId 가 막는다) 같은 알이고,
/// 서버·앱이 같은 결과를 낸다. 종 정보가 없으면(호출부가 [speciesOf] 를 못 줌) 건너뛴다.
SaveGame _grantBugEggs(
  SaveGame s,
  IapGrant g,
  DateTime t,
  String? purchaseId,
  Species? Function(String speciesId)? speciesOf,
  bool newGen,
) {
  if (g.bugEggs.isEmpty || speciesOf == null) return s;
  final key = purchaseId ?? '${t.microsecondsSinceEpoch}';
  var h = 0x811c9dc5;
  for (final c in key.codeUnits) {
    h = (h ^ c) * 0x01000193 & 0x7fffffff;
  }
  final rng = math.Random(h);
  final bugs = [...s.bugs];
  for (var i = 0; i < g.bugEggs.length; i++) {
    final e = g.bugEggs[i];
    final sp = speciesOf(e.species);
    if (sp == null) continue;
    bugs.add(
      IndividualBug.roll(
        id: 'iap-${h.toRadixString(36)}-$i',
        species: sp,
        rng: rng,
        potential: e.potential,
        // 결제 알은 뽑기 출신처럼 종 희귀도 가치를 받지 않는다(2026-10-12 — 산 4성 전설 종이 정수 6,048 이 되지 않게).
        // [newGen] = 개체 등급이 켜진 뒤 생긴 곤충 표식(호출부가 설정의 enabled 를 넘긴다).
      ).copyWith(
        stage: LifeStage.egg,
        stageSince: t,
        fromGacha: true,
        newGen: newGen,
      ),
    );
  }
  return s.copyWith(bugs: bugs);
}

/// 묶음의 **물건**만 넣는다(재화·재료·슬롯·요정·스킬 조각). 상품 표식·기간은 [applyIapGrant] 몫.
SaveGame applyGrantGoods(SaveGame s, IapGrant g, FairyConfig? fairy) {
  final mats = Map<MaterialKind, int>.from(s.materials);
  void add(MaterialKind k, int n) {
    if (n > 0) mats[k] = (mats[k] ?? 0) + n;
  }

  add(MaterialKind.jelly, g.jelly);
  add(MaterialKind.chitin, g.chitin);
  add(MaterialKind.mineral, g.mineral);
  add(MaterialKind.sap, g.sap);

  var f = s.fairy;
  if (g.hasFairy) {
    f = grantFairyItems(
      f,
      stones: g.fairyStones,
      accelerators: g.fairyAccelerators,
      dust: g.fairyDust,
    );
    if (fairy != null) {
      // 높은 등급부터 넣는다 — 요정함이 차서 넘치면 낮은 등급이 가루가 되게.
      final eggs = <FairyGrade>[
        for (final e in g.fairyEggs.entries)
          if (FairyGrade.fromKeyOrNull(e.key) case final grade?)
            for (var i = 0; i < e.value; i++) grade,
      ]..sort((a, b) => b.index.compareTo(a.index));
      final op = grantFairyEggs(
        f,
        fairy,
        eggs,
        autoRelease: false,
        purchased: true,
      );
      if (op.state != null) f = op.state!;
    }
  }

  var shards = s.skillGradeShards;
  if (g.skillGradeShards.values.any((v) => v > 0)) {
    shards = Map<String, int>.from(shards);
    for (final e in g.skillGradeShards.entries) {
      if (e.value > 0) shards[e.key] = (shards[e.key] ?? 0) + e.value;
    }
  }

  return s.copyWith(
    gold: addCurrency(s.gold, g.gold),
    materials: mats,
    incubatorCapacity: s.incubatorCapacity + g.incubatorSlots,
    fairy: f,
    skillGradeShards: shards,
  );
}
