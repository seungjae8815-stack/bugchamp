import 'dart:math' as math;

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';

import 'iap_grant.dart';
import 'save_game.dart';

/// 결제 유도 상품 3종(2026-11-18 사장님, `docs/_proposal_next_features.md` M5·M7·M8) —
/// **성장 기금 · 젤리 저금통 · 출석 패스**의 규칙 한 곳(서버 지급·서버 행동·앱 화면 공용).
///
/// 기록은 세이브 `offers`(JSON `ofr`, 문자열 맵) 한 칸이고 **서버 소유**다 — 결제([applyIapGrant])와
/// 서버 행동(`/offer/claim` → [claimFund]·[seasonCheckIn])만 바꾼다. 젤리는 모두 결제한 사람만 받는 몫이라
/// 수도꼭지 규칙(§2.6) 밖이다(무료 줄에는 젤리를 넣지 않는다 — 테스트).
const kOfferFundClaimed = 'gfC'; // 성장 기금: 받은 마일스톤 수
const kOfferPiggyAt = 'pgA'; // 저금통: 마지막으로 깬 시각(ISO, UTC)
const kOfferSeasonId = 'sS'; // 출석 패스: 아래 기록이 속한 바퀴 번호(1부터)
const kOfferSeasonDays = 'sN'; // 그 바퀴 출석 횟수
const kOfferSeasonLast = 'sD'; // 마지막으로 출석한 날(기준 시간대 날짜)
const kOfferSeasonPaid = 'sP'; // 유료 줄을 산 바퀴 번호
const kOfferGuildPassUntil = 'gpU'; // 길드 패스: 끝나는 시각(ISO, UTC)
const kOfferGuildPassBuys = 'gpN'; // 길드 패스: 산 횟수(살 때마다 받는 코인의 근거)

int _n(SaveGame s, String k) => int.tryParse(s.offers[k] ?? '') ?? 0;

// ── 길드 패스 ────────────────────────────────────────────────

/// 길드 패스가 끝나는 시각(산 적 없으면 null).
DateTime? guildPassUntil(SaveGame s) =>
    DateTime.tryParse(s.offers[kOfferGuildPassUntil] ?? '')?.toUtc();

int guildPassBuys(SaveGame s) => _n(s, kOfferGuildPassBuys);

/// 길드 패스 구매 — 남은 기간에 이어 붙인다. 코인·매일 몫은 길드에서 받는다(서버 `/guild/gift/claim`).
SaveGame buyGuildPass(SaveGame s, IapConfig iap, DateTime now) {
  final t = now.toUtc();
  final cur = guildPassUntil(s);
  final base = cur != null && cur.isAfter(t) ? cur : t;
  return s.copyWith(
    offers: {
      ...s.offers,
      kOfferGuildPassUntil: base
          .add(Duration(days: iap.guildPassDurationDays))
          .toIso8601String(),
      kOfferGuildPassBuys: '${guildPassBuys(s) + 1}',
    },
  );
}

// ── 성장 기금 ────────────────────────────────────────────────

/// 성장 기금을 샀나(1회 상품 기록 `boughtOnce` — 서버 소유).
bool fundOwned(SaveGame s, IapConfig iap) {
  final p = iap.firstOfType(IapType.fund);
  return p != null && s.boughtOnce.contains(p.id);
}

/// 지금 받을 수 있는 기금 몫 — 모은 보스 수 [bosses] 에 닿았고 아직 안 받은 마일스톤들.
/// 샀는지는 보지 않는다(상점이 "지금 사면 바로 N개"를 같은 값으로 보여 준다).
({int count, int jelly}) fundClaimable(SaveGame s, IapConfig iap, int bosses) {
  var count = 0, jelly = 0;
  final ms = iap.fundMilestones;
  for (var i = _n(s, kOfferFundClaimed); i < ms.length; i++) {
    if (bosses < ms[i].bosses) break;
    count++;
    jelly += ms[i].jelly;
  }
  return (count: count, jelly: jelly);
}

/// 닿은 기금 마일스톤을 모두 받는다. 안 샀거나 받을 것이 없으면 null.
SaveGame? claimFund(SaveGame s, IapConfig iap, int bosses) {
  if (!fundOwned(s, iap)) return null;
  final c = fundClaimable(s, iap, bosses);
  if (c.count <= 0) return null;
  return _addJelly(s, c.jelly).copyWith(
    offers: {
      ...s.offers,
      kOfferFundClaimed: '${_n(s, kOfferFundClaimed) + c.count}',
    },
  );
}

// ── 젤리 저금통 ──────────────────────────────────────────────

/// 저금통에 지금 든 젤리 — 마지막으로 깬 때(없으면 계정을 만든 때)부터 하루 `piggyPerDay` 씩, `piggyCap` 까지.
/// 시각은 서버가 적으므로(`pgA`) 기기 시계로 늘릴 수 없다.
int piggyJelly(SaveGame s, IapConfig iap, DateTime now) {
  if (iap.piggyPerDay <= 0 || iap.piggyCap <= 0) return 0;
  final since =
      DateTime.tryParse(s.offers[kOfferPiggyAt] ?? '')?.toUtc() ?? s.createdAt;
  final hours = now.toUtc().difference(since.toUtc()).inHours;
  if (hours <= 0) return 0;
  return math.min(iap.piggyCap, hours * iap.piggyPerDay ~/ 24);
}

/// 저금통을 깬다(결제 지급) — 든 만큼 받고 그 시각부터 다시 찬다.
SaveGame breakPiggy(SaveGame s, IapConfig iap, DateTime now) => _addJelly(
  s,
  piggyJelly(s, iap, now),
).copyWith(offers: {...s.offers, kOfferPiggyAt: now.toUtc().toIso8601String()});

// ── 출석 패스 ────────────────────────────────────────────────
//
// **사람마다 도는 한 바퀴**(2026-11-24 사장님 — 모두 같은 4주 시즌이던 첫 안은 늦게 시작하거나 며칠 빠진 사람이
// 끝 보상에 못 닿았다). 하루 한 번 출석, 출석 [seasonLength] 번이 한 바퀴 — 마감이 없어 빠진 날은 손해가 아니다.
// 한 바퀴를 다 돌면 **다음 출석을 누를 때** 새 바퀴의 1번째가 된다(2026-11-25 출시 전 점검 — 28번째 직후 바로
// 넘기던 첫 구현은 출석부가 0/28 로 비고, 패스 없이 다 채운 사람이 그 바퀴 유료 몫을 살 기회를 잃었다).
// 그때까지는 다 돈 바퀴가 "지금 바퀴"라, 패스를 사면 그 바퀴에 붙어 밀린 몫을 모두 받는다.
// 유료 줄(출석 패스)은 **지금 바퀴**에 붙는다.
// 함수 이름의 "season" 은 첫 안의 이름이 남은 것 = 바퀴. 기록 `sS` = 바퀴 번호(1부터).

/// 한 바퀴의 출석 횟수(`iap.json seasonPass.weeks` × 7).
int seasonLength(IapConfig iap) => 7 * iap.seasonWeeks;

/// 출석 패스가 켜져 있나(설정에 무료 줄이 있고 여는 날 `anchor` 가 지났다).
bool seasonPassOn(IapConfig iap, DateTime now) {
  if (iap.seasonFree.isEmpty) return false;
  final anchor = DateTime.tryParse('${iap.seasonAnchor}T00:00:00Z');
  return anchor == null || !now.toUtc().isBefore(anchor);
}

/// 지금 바퀴 번호(다 돈 바퀴도 다음 출석 전까지는 지금 바퀴). 꺼져 있으면 null.
String? seasonPassId(SaveGame s, IapConfig iap, DateTime now) {
  if (!seasonPassOn(iap, now)) return null;
  // 바퀴 번호가 아니면(첫 안의 주 id) 처음 바퀴로 본다.
  return '${int.tryParse(s.offers[kOfferSeasonId] ?? '') ?? 1}';
}

/// 지금 바퀴를 다 돌았나 — 다음 출석이 새 바퀴의 1번째가 된다.
bool seasonRoundDone(SaveGame s, IapConfig iap, String seasonId) =>
    seasonDays(s, seasonId) >= seasonLength(iap);

/// 출석 날짜 키 — 결투 시즌과 같은 기준 시간대(KST)의 달력 날짜.
String seasonDayKey(BattleConfig battle, DateTime now) => dailyDateKey(
  now.toUtc().add(Duration(minutes: battle.seasonTzOffsetMinutes)),
);

/// 이 바퀴에서 출석한 횟수(다른 바퀴 기록이면 0).
int seasonDays(SaveGame s, String seasonId) =>
    s.offers[kOfferSeasonId] == seasonId ? _n(s, kOfferSeasonDays) : 0;

/// 이 바퀴의 유료 줄(출석 패스)을 샀나.
bool seasonPaidOn(SaveGame s, String seasonId) =>
    s.offers[kOfferSeasonPaid] == seasonId;

/// 오늘 출석할 수 있나 — 켜져 있고 오늘(KST 날짜) 아직 안 했다. 바퀴를 다 돌았으면 다음 날 출석이 새 바퀴를 연다.
bool seasonCanCheckIn(
  SaveGame s,
  IapConfig iap,
  BattleConfig battle,
  DateTime now,
) =>
    seasonPassId(s, iap, now) != null &&
    s.offers[kOfferSeasonLast] != seasonDayKey(battle, now);

/// 출석 [day]일째(1부터) 보상 — 목록을 돌려 쓴다.
IapGrant seasonReward(List<IapGrant> track, int day) =>
    track.isEmpty ? const IapGrant() : track[(day - 1) % track.length];

/// 오늘 출석 — 무료 줄 보상을 주고, 유료 줄을 샀으면 그 몫도. 못 하면 null.
/// 요정 물건이 든 보상인데 요정 설정이 없으면 미룬다(null — 알을 잃지 않게).
SaveGame? seasonCheckIn(
  SaveGame s,
  IapConfig iap,
  BattleConfig battle,
  DateTime now, {
  FairyConfig? fairy,
}) {
  if (!seasonCanCheckIn(s, iap, battle, now)) return null;
  final cur = seasonPassId(s, iap, now)!;
  // 다 돈 바퀴에서 출석하면 새 바퀴의 1번째(패스는 바퀴마다 — 새 바퀴는 아직 안 샀다).
  final done = seasonRoundDone(s, iap, cur);
  final id = done ? '${int.parse(cur) + 1}' : cur;
  final day = done ? 1 : seasonDays(s, cur) + 1;
  final paid = seasonPaidOn(s, id);
  final grants = [
    seasonReward(iap.seasonFree, day),
    if (paid) seasonReward(iap.seasonPaid, day),
  ];
  if (fairy == null && grants.any((g) => g.hasFairy)) return null;
  var out = s;
  for (final g in grants) {
    out = applyGrantGoods(out, g, fairy);
  }
  return out.copyWith(
    offers: {
      ...out.offers,
      kOfferSeasonId: id,
      kOfferSeasonDays: '$day',
      kOfferSeasonLast: seasonDayKey(battle, now),
    },
  );
}

/// 유료 줄에 이미 쌓인 몫 — 이 바퀴에서 출석한 날들의 유료 보상 합(지금 사면 바로 받는 것).
List<IapGrant> seasonPaidBacklog(SaveGame s, IapConfig iap, String seasonId) =>
    [
      if (!seasonPaidOn(s, seasonId))
        for (var d = 1; d <= seasonDays(s, seasonId); d++)
          seasonReward(iap.seasonPaid, d),
    ];

/// 유료 줄 구매(결제 지급) — 지금 바퀴에 표식을 남기고 이미 출석한 날의 유료 보상을 한꺼번에 준다.
/// 꺼져 있으면 그대로 돌려준다(상점이 그때는 팔지 않는다).
SaveGame buySeasonPass(
  SaveGame s,
  IapConfig iap,
  BattleConfig battle,
  DateTime now, {
  FairyConfig? fairy,
}) {
  final id = seasonPassId(s, iap, now);
  if (id == null) return s;
  var out = s;
  for (final g in seasonPaidBacklog(s, iap, id)) {
    out = applyGrantGoods(out, g, fairy);
  }
  return out.copyWith(offers: {...out.offers, kOfferSeasonPaid: id});
}

SaveGame _addJelly(SaveGame s, int n) => n <= 0
    ? s
    : s.copyWith(
        materials: {
          ...s.materials,
          MaterialKind.jelly: (s.materials[MaterialKind.jelly] ?? 0) + n,
        },
      );
