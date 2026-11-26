import 'dart:convert';
import 'dart:io';

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:test/test.dart';

/// 결제 유도 상품 3종(2026-11-18) — 성장 기금 · 젤리 저금통 · 출석 패스. **실제 iap.json** 으로 규칙을 본다.
Map<String, dynamic> _data(String f) =>
    jsonDecode(File('../app/assets/data/$f').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  final iap = IapConfig.fromJson(_data('iap.json'));
  final fairy = FairyConfig.fromJson(_data('fairies.json'));
  final battle = BattleConfig.fromJson(_data('battle.json'));
  // 첫 시즌 첫 주 수요일 12:00 KST.
  final anchor = DateTime.parse('${iap.seasonAnchor}T00:00:00Z');
  final t0 = anchor.add(const Duration(days: 2, hours: 3));
  // 첫 결제 선물은 이미 받은 계정(상품 몫만 잰다).
  final base = SaveGame.initial(
    createdAt: t0.subtract(const Duration(days: 365)),
  ).copyWith(boughtOnce: {kFirstGiftMark});
  int jelly(SaveGame s) => s.materials[MaterialKind.jelly] ?? 0;

  SaveGame buy(SaveGame s, IapType type, {DateTime? at, int bosses = 0}) =>
      applyIapGrant(
        s,
        iap.firstOfType(type)!,
        iap,
        battle: battle,
        now: at ?? t0,
        fairy: fairy,
        purchaseId: '${type.key}-${(at ?? t0).microsecondsSinceEpoch}',
        bosses: bosses,
      );

  test('세 상품이 설정에 있고 세이브 기록이 JSON 을 오간다 · 기본값이면 키를 생략한다', () {
    for (final t in [IapType.fund, IapType.piggy, IapType.seasonPass]) {
      expect(iap.firstOfType(t), isNotNull, reason: t.key);
    }
    expect(base.toJson().containsKey('ofr'), isFalse);
    final s = buy(base, IapType.piggy);
    final back = SaveGame.fromJson(jsonDecode(jsonEncode(s.toJson())));
    expect(back.offers, s.offers);
  });

  group('성장 기금', () {
    final total = iap.fundMilestones.fold(0, (a, m) => a + m.jelly);

    test('마일스톤은 보스 수 오름차순 · 44마리 안 · 젤리는 양수', () {
      var prev = 0;
      for (final m in iap.fundMilestones) {
        expect(m.bosses, greaterThan(prev));
        expect(m.jelly, greaterThan(0));
        prev = m.bosses;
      }
      expect(prev, lessThanOrEqualTo(44), reason: '보스 수집은 44마리가 끝');
    });

    test('안 산 사람은 못 받는다 · 사는 즉시 이미 닿은 몫 · 그 뒤는 닿은 만큼만', () {
      final first = iap.fundMilestones.first;
      expect(claimFund(base, iap, 44), isNull);
      expect(fundClaimable(base, iap, first.bosses).jelly, first.jelly);
      final bought = buy(base, IapType.fund, bosses: first.bosses);
      expect(fundOwned(bought, iap), isTrue);
      expect(jelly(bought) - jelly(base), first.jelly);
      expect(claimFund(bought, iap, first.bosses), isNull, reason: '두 번 못 받는다');
      final all = claimFund(bought, iap, 44)!;
      expect(jelly(all) - jelly(base), total);
      expect(claimFund(all, iap, 44), isNull);
    });

    test('계정당 1회 — 다시 살 수 없다', () {
      final p = iap.firstOfType(IapType.fund)!;
      expect(iapIsOncePerAccount(p), isTrue);
      final bought = buy(base, IapType.fund);
      expect(
        iapPurchaseBlock(bought, p, battle: battle, now: t0, iap: iap),
        IapBlock.owned,
      );
    });
  });

  group('젤리 저금통', () {
    final p = iap.firstOfType(IapType.piggy)!;

    test('날마다 차고 상한에서 멈춘다 · 덜 차면 살 수 없다', () {
      final fresh = SaveGame.initial(createdAt: t0);
      expect(piggyJelly(fresh, iap, t0), 0);
      expect(
        piggyJelly(fresh, iap, t0.add(const Duration(days: 2))),
        iap.piggyPerDay * 2,
      );
      expect(
        iapPurchaseBlock(fresh, p, battle: battle, now: t0, iap: iap),
        IapBlock.notYet,
      );
      expect(piggyJelly(base, iap, t0), iap.piggyCap, reason: '1년 된 계정은 가득');
      expect(
        iapPurchaseBlock(base, p, battle: battle, now: t0, iap: iap),
        IapBlock.none,
      );
    });

    test('깨면 든 만큼 받고 그 시각부터 다시 찬다', () {
      final s = buy(base, IapType.piggy);
      expect(jelly(s) - jelly(base), iap.piggyCap);
      expect(piggyJelly(s, iap, t0), 0);
      final later = t0.add(const Duration(days: 4));
      expect(piggyJelly(s, iap, later), iap.piggyPerDay * 4);
      final again = buy(s, IapType.piggy, at: later);
      expect(jelly(again) - jelly(s), iap.piggyPerDay * 4);
    });

    test('문턱에서 사도 손해가 아니다 — 가장 싼 젤리 팩 정가보다 원당 젤리가 많다(2026-11-25)', () {
      // 문턱 100 이던 첫 값은 사는 순간 1개당 ₩33 — 상점에서 가장 비싼 젤리였고 쌓이던 것도 0 으로 돌아갔다.
      final s = iap.byId('jelly_s')!;
      expect(
        iap.piggyMin / p.priceKrw,
        greaterThan(s.grant.jelly / s.priceKrw),
      );
    });

    test('값어치 — 가득 찬 저금통이 같은 값의 젤리 팩보다 낫지만 5배는 넘지 않는다', () {
      final m = iap.byId('jelly_m')!;
      final perWonPack = m.grant.jelly / m.priceKrw;
      final perWonPiggy = iap.piggyCap / p.priceKrw;
      expect(perWonPiggy, greaterThan(perWonPack));
      expect(perWonPiggy, lessThan(perWonPack * 5));
    });
  });

  group('출석 패스', () {
    test('무료 줄에는 젤리가 없다(매일 도는 무료 통로 — 수도꼭지 규칙)', () {
      expect(iap.seasonFree, isNotEmpty);
      for (final g in iap.seasonFree) {
        expect(g.jelly, 0);
        expect(g.bugEggs, isEmpty);
      }
      expect(iap.seasonFreeDesc.length, iap.seasonFree.length);
      expect(iap.seasonPaidDesc.length, iap.seasonPaid.length);
    });

    test('여는 날 전에는 꺼져 있고, 처음 출석하는 바퀴는 1번 — 마감 시각이 없다', () {
      expect(
        seasonPassId(base, iap, anchor.subtract(const Duration(days: 3))),
        isNull,
      );
      expect(seasonPassId(base, iap, t0), '1');
      // 몇 달이 지나도 출석하지 않은 바퀴는 그대로(사람마다 돈다).
      expect(seasonPassId(base, iap, t0.add(const Duration(days: 200))), '1');
    });

    test('하루 한 번 출석 — 무료 보상만 · 같은 날 두 번은 안 된다', () {
      final a = seasonCheckIn(base, iap, battle, t0, fairy: fairy)!;
      expect(seasonDays(a, '1'), 1);
      expect(jelly(a), jelly(base), reason: '무료 줄에는 젤리 없음');
      expect(a.fairy.dust - base.fairy.dust, iap.seasonFree.first.fairyDust);
      expect(seasonCheckIn(a, iap, battle, t0, fairy: fairy), isNull);
      expect(
        seasonCheckIn(
          a,
          iap,
          battle,
          t0.add(const Duration(hours: 5)),
          fairy: fairy,
        ),
        isNull,
        reason: '같은 KST 날짜',
      );
      final b = seasonCheckIn(
        a,
        iap,
        battle,
        t0.add(const Duration(days: 1)),
        fairy: fairy,
      )!;
      expect(seasonDays(b, '1'), 2);
    });

    test('유료 줄 — 사는 즉시 출석한 날 몫을 받고, 그 뒤 출석은 두 줄 다', () {
      var s = base;
      for (var d = 0; d < 3; d++) {
        s = seasonCheckIn(
          s,
          iap,
          battle,
          t0.add(Duration(days: d)),
          fairy: fairy,
        )!;
      }
      final at = t0.add(const Duration(days: 2, hours: 1));
      final backlog = seasonPaidBacklog(s, iap, '1');
      expect(backlog.length, 3);
      final owed = backlog.fold(0, (a, g) => a + g.jelly);
      expect(owed, greaterThan(0));
      final paid = buy(s, IapType.seasonPass, at: at);
      expect(jelly(paid) - jelly(s), owed);
      expect(seasonPaidOn(paid, '1'), isTrue);
      expect(seasonPaidBacklog(paid, iap, '1'), isEmpty);
      expect(
        iapPurchaseBlock(
          paid,
          iap.firstOfType(IapType.seasonPass)!,
          battle: battle,
          now: at,
          iap: iap,
        ),
        IapBlock.owned,
      );
      final next = seasonCheckIn(
        paid,
        iap,
        battle,
        t0.add(const Duration(days: 3)),
        fairy: fairy,
      )!;
      expect(jelly(next) - jelly(paid), seasonReward(iap.seasonPaid, 4).jelly);
    });

    test('빠진 날은 손해가 아니다 — 며칠 쉬고 와도 다음 번째 보상', () {
      final a = seasonCheckIn(base, iap, battle, t0, fairy: fairy)!;
      final b = seasonCheckIn(
        a,
        iap,
        battle,
        t0.add(const Duration(days: 40)),
        fairy: fairy,
      )!;
      expect(seasonDays(b, '1'), 2);
    });

    test('출석 28번을 채워도 다음 출석 전까지는 그 바퀴 — 다음 출석이 새 바퀴 1번째', () {
      final n = seasonLength(iap);
      var s = buy(base, IapType.seasonPass);
      expect(seasonPaidOn(s, '1'), isTrue);
      for (var d = 0; d < n; d++) {
        s = seasonCheckIn(
          s,
          iap,
          battle,
          t0.add(Duration(days: d)),
          fairy: fairy,
        )!;
      }
      // 다 돈 날: 출석부는 28/28 그대로, 산 패스도 그대로(0/28 로 비지 않는다).
      final last = t0.add(Duration(days: n - 1, hours: 1));
      expect(seasonCheckIn(s, iap, battle, last, fairy: fairy), isNull);
      expect(seasonPassId(s, iap, last), '1');
      expect(seasonDays(s, '1'), n);
      expect(seasonRoundDone(s, iap, '1'), isTrue);
      expect(seasonPaidOn(s, '1'), isTrue);
      // 다음 날 출석 = 새 바퀴 1번째 · 새 바퀴 패스는 안 샀다.
      final next = t0.add(Duration(days: n));
      final c = seasonCheckIn(s, iap, battle, next, fairy: fairy)!;
      expect(seasonPassId(c, iap, next), '2');
      expect(seasonDays(c, '2'), 1);
      expect(seasonPaidOn(c, '2'), isFalse);
      expect(jelly(c), jelly(s), reason: '새 바퀴 유료 줄은 안 샀다');
      expect(
        iapPurchaseBlock(
          c,
          iap.firstOfType(IapType.seasonPass)!,
          battle: battle,
          now: next,
          iap: iap,
        ),
        IapBlock.none,
        reason: '새 바퀴의 패스는 살 수 있다',
      );
    });

    test('패스 없이 28번을 다 채운 뒤 사도 그 바퀴 28번 치를 모두 받는다(2026-11-25 점검)', () {
      final n = seasonLength(iap);
      var s = base;
      for (var d = 0; d < n; d++) {
        s = seasonCheckIn(
          s,
          iap,
          battle,
          t0.add(Duration(days: d)),
          fairy: fairy,
        )!;
      }
      final at = t0.add(Duration(days: n + 3));
      final owed = seasonPaidBacklog(s, iap, '1');
      expect(owed.length, n);
      final total = owed.fold(0, (a, g) => a + g.jelly);
      expect(total, greaterThan(300));
      final paid = buy(s, IapType.seasonPass, at: at);
      expect(jelly(paid) - jelly(s), total);
      expect(seasonPaidOn(paid, '1'), isTrue);
    });

    test('요정 설정이 없으면 출석을 미룬다(알을 잃지 않게)', () {
      expect(seasonCheckIn(base, iap, battle, t0), isNull);
    });
  });
}
