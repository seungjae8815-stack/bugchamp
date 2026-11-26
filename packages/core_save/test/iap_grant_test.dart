import 'dart:convert';
import 'dart:io';

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:test/test.dart';

Map<String, dynamic> _data(String f) =>
    jsonDecode(File('../app/assets/data/$f').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  final iap = IapConfig.fromJson(_data('iap.json'));
  final fairy = FairyConfig.fromJson(_data('fairies.json'));
  const battle = BattleConfig();
  final t0 = DateTime.utc(2026, 10, 7, 12);
  final base = SaveGame.initial(createdAt: t0);
  // 첫 결제 선물을 이미 받은 계정 — 상품 내용만 재는 테스트용(선물이 섞이지 않게).
  final paid = base.copyWith(boughtOnce: {kFirstGiftMark});

  SaveGame grant(SaveGame s, String id, {String? pid, DateTime? at}) =>
      applyIapGrant(
        s,
        iap.byId(id)!,
        iap,
        battle: battle,
        now: at ?? t0,
        fairy: fairy,
        purchaseId: pid,
      );

  group('세이브 왕복', () {
    test('결제 기록 3칸이 JSON 을 오가도 같다', () {
      var s = grant(base, 'fairy_starter', pid: 'A');
      s = grant(s, 'growth_pass', pid: 'B');
      s = grant(s, 'weekly_bundle', pid: 'C');
      final back = SaveGame.fromJson(jsonDecode(jsonEncode(s.toJson())));
      expect(back.boughtOnce, {'fairy_starter', kFirstGiftMark});
      expect(back.growthPassExpiresAt, s.growthPassExpiresAt);
      expect(back.weeklyBought, {'weekly_bundle': '2026-10-05'});
    });

    test('기본값이면 키를 생략한다(세이브 크기)', () {
      final j = base.toJson();
      expect(j.containsKey('boughtOnce'), isFalse);
      expect(j.containsKey('growthPassExpiresAt'), isFalse);
      expect(j.containsKey('weeklyBought'), isFalse);
    });

    test('모양이 틀린 값은 던지지 않고 버린다', () {
      final j = base.toJson()
        ..['boughtOnce'] = ['ok', 3]
        ..['growthPassExpiresAt'] = 'not-a-date'
        ..['weeklyBought'] = {'w': 7, 'x': '2026-10-05'};
      final s = SaveGame.fromJson(j);
      expect(s.boughtOnce, {'ok'});
      expect(s.growthPassExpiresAt, isNull);
      expect(s.weeklyBought, {'x': '2026-10-05'});
    });
  });

  group('지급 규칙', () {
    test('산 알도 여유 칸까지 차면 넘친 알은 가루 — 높은 등급이 먼저 들어간다', () {
      final full = paid.copyWith(
        fairy: base.fairy.copyWith(
          eggs: [
            for (var i = 0; i < fairy.boxCap + fairy.boxPurchaseSlack - 1; i++)
              FairyEgg(id: 'x$i', grade: FairyGrade.common),
          ],
          seq: 100,
        ),
      );
      final s = grant(full, 'fairy_starter');
      final kept = s.fairy.eggs.where((e) => !e.id.startsWith('x')).toList();
      expect(kept.single.grade, FairyGrade.epic);
      expect(s.fairy.dust, 300 + 3 * (fairy.releaseDust[FairyGrade.rare] ?? 0));
    });

    test('기존 상품(스타터·패스)이 지급된다', () {
      final s = grant(paid, 'starter_pack', pid: 'P1');
      expect(s.starterBought, isTrue);
      // 2026-10-08 구성 변경: 젤리 400 · 부화기 +1 · 2시간 가속기 3(골드·재료 뺌).
      expect(s.materialCount(MaterialKind.jelly), 400);
      expect(s.gold, base.gold);
      expect(s.fairy.accelerators['acc2h'], 3);
      expect(s.incubatorCapacity, base.incubatorCapacity + 1);
      expect(s.redeemedPurchases, {'P1'});
      final p = grant(grant(base, 'idle_pass'), 'idle_pass');
      expect(p.passExpiresAt, t0.add(const Duration(days: 60)));
      final b = grant(base, 'buff_pass');
      expect(b.buffPassExpiresAt, t0.add(const Duration(days: 30)));
    });

    test('1회 상품 차단', () {
      final p = iap.byId('skill_starter')!;
      expect(iapIsOncePerAccount(p), isTrue);
      expect(iapPurchaseBlock(base, p, battle: battle, now: t0), IapBlock.none);
      final s = grant(base, 'skill_starter');
      expect(iapPurchaseBlock(s, p, battle: battle, now: t0), IapBlock.owned);
      expect(iapIsOncePerAccount(iap.byId('weekly_bundle')!), isFalse);
    });
  });

  group('성장 패스 매일 몫', () {
    test('패스가 있을 때 하루 한 번 · 밀린 날을 몰아주지 않는다 · 만료 뒤 없음', () {
      expect(
        claimGrowthPassDaily(
          base,
          iap,
          now: t0,
          today: '2026-10-07',
          fairy: fairy,
        ),
        isNull,
        reason: '패스 없음',
      );
      final s = grant(base, 'growth_pass');
      final d1 = claimGrowthPassDaily(
        s,
        iap,
        now: t0,
        today: '2026-10-07',
        fairy: fairy,
      )!;
      expect(d1.dailyClaims[kGrowthPassDailyKey], '2026-10-07');
      // 사흘 뒤 켜도 한 번분.
      final d4 = claimGrowthPassDaily(
        d1,
        iap,
        now: t0.add(const Duration(days: 3)),
        today: '2026-10-10',
        fairy: fairy,
      )!;
      expect(d4.fairy.dust, 2 * iap.growthPassDaily.fairyDust);
      expect(
        claimGrowthPassDaily(
          d4,
          iap,
          now: t0.add(const Duration(days: 31)),
          today: '2026-11-07',
          fairy: fairy,
        ),
        isNull,
        reason: '만료',
      );
    });
  });

  group('스킨 구매 덤(2026-10-08)', () {
    final species = {
      for (final j in (_data('species.json')['species'] as List))
        (j as Map<String, dynamic>)['id'] as String: Species.fromJson(j),
    };
    SaveGame buy(SaveGame s, String id, String pid) => applyIapGrant(
      s,
      iap.byId(id)!,
      iap,
      battle: battle,
      now: t0,
      fairy: fairy,
      purchaseId: pid,
      speciesOf: (x) => species[x],
    );

    test('젤리 100 + 그 계열 대표종 4성 알(이색 없음) · 같은 영수증이면 같은 알', () {
      final a = buy(base, 'skin_gold_rhino', 'R1');
      expect(a.materialCount(MaterialKind.jelly), 100);
      final egg = a.bugs.single;
      expect(egg.speciesId, 'rhino_japanese');
      expect(egg.potential, 4);
      expect(egg.stage, LifeStage.egg);
      expect(egg.variant, BugVariant.none);
      expect(buy(base, 'skin_gold_rhino', 'R1').bugs.single.sizeMm, egg.sizeMm);
      expect(
        buy(base, 'skin_albino_stag', 'A1').bugs.single.speciesId,
        'stag_miyama',
      );
    });

    test('채집함이 가득 차면 사기 전에 막는다', () {
      final full = base.copyWith(
        bugs: [
          for (var i = 0; i < base.storageCapacity; i++)
            buy(base, 'skin_gold_rhino', 'F$i').bugs.single,
        ],
      );
      expect(
        iapPurchaseBlock(
          full,
          iap.byId('skin_gold_rhino')!,
          battle: battle,
          now: t0,
        ),
        IapBlock.storageFull,
      );
      expect(
        iapPurchaseBlock(
          base,
          iap.byId('skin_gold_rhino')!,
          battle: battle,
          now: t0,
        ),
        IapBlock.none,
      );
    });

    test('스킨 편의 보너스 — 재료 +30% · 부화 −25% · 짝짓기 −25%', () {
      const owned = {'gold_rhino'};
      expect(iap.skinnedReleaseMaterial(100, owned, 'rhino_japanese'), 130);
      expect(iap.skinnedIncubateSeconds(1000, owned, 'rhino_japanese'), 750);
      expect(iap.skinnedBreedSeconds(1000, owned, 'rhino_japanese'), 750);
      expect(iap.skinnedBreedSeconds(1000, owned, 'stag_giant'), 1000);
    });
  });

  group('연구 패스 · 올인원 패스', () {
    test('연구 패스는 연구 만료일만 30일 잇는다', () {
      var s = grant(base, 'research_pass', pid: 'R1');
      expect(s.researchPassExpiresAt, t0.add(const Duration(days: 30)));
      expect(s.passExpiresAt, isNull);
      expect(s.growthPassExpiresAt, isNull);
      s = grant(
        s,
        'research_pass',
        pid: 'R2',
        at: t0.add(const Duration(days: 10)),
      );
      expect(s.researchPassExpiresAt, t0.add(const Duration(days: 60)));
    });

    test('올인원은 네 만료일을 모두 남은 기간 위에 30일 잇는다', () {
      var s = grant(base, 'growth_pass', pid: 'G1');
      s = grant(s, 'all_pass', pid: 'A1', at: t0.add(const Duration(days: 10)));
      expect(s.growthPassExpiresAt, t0.add(const Duration(days: 60)));
      final fresh = t0.add(const Duration(days: 10, hours: 0));
      expect(s.passExpiresAt, fresh.add(const Duration(days: 30)));
      expect(s.buffPassExpiresAt, fresh.add(const Duration(days: 30)));
      expect(s.researchPassExpiresAt, fresh.add(const Duration(days: 30)));
    });
  });

  // 첫 구매 보너스(2026-11-09) — 젤리 팩마다 계정에서 처음 살 때만 2배. 기록은 서버 소유 boughtOnce.
  group('첫 구매 보너스', () {
    int jelly(SaveGame s) => s.materials[MaterialKind.jelly] ?? 0;

    test('처음엔 2배 · 두 번째부터는 원래 양 · 다른 팩은 따로', () {
      final p = iap.byId('jelly_m')!;
      expect(p.firstBonusJelly, p.grant.jelly);
      expect(iapFirstBonusAvailable(base, p), isTrue);
      final once = grant(base, 'jelly_m', pid: 'A');
      expect(jelly(once) - jelly(base), p.grant.jelly * 2);
      expect(once.boughtOnce, contains('jelly_m'));
      expect(iapFirstBonusAvailable(once, p), isFalse);
      final twice = grant(once, 'jelly_m', pid: 'B');
      expect(jelly(twice) - jelly(once), p.grant.jelly);
      final other = grant(twice, 'jelly_s', pid: 'C');
      expect(jelly(other) - jelly(twice), iap.byId('jelly_s')!.grant.jelly * 2);
    });

    test('보너스를 받은 젤리 팩도 다시 살 수 있다(1회 상품 차단에 걸리지 않는다)', () {
      final once = grant(base, 'jelly_m', pid: 'A');
      expect(
        iapPurchaseBlock(once, iap.byId('jelly_m')!, battle: battle, now: t0),
        IapBlock.none,
      );
    });

    test('운영 지급(admin:)은 보너스도 기록도 없다 — 진짜 첫 결제 몫을 남긴다', () {
      final p = iap.byId('jelly_m')!;
      final s = grant(base, 'jelly_m', pid: 'admin:jelly_m:보상');
      expect(jelly(s) - jelly(base), p.grant.jelly);
      expect(iapFirstBonusAvailable(s, p), isTrue);
    });

    test('보너스가 없는 상품은 상품 기록을 남기지 않는다(첫 결제 선물 표식만)', () {
      final s = grant(base, 'growth_pass', pid: 'A');
      expect(s.boughtOnce, {kFirstGiftMark});
    });
  });

  group('결제 유도(2026-11-18) — 첫 결제 선물 · 난이도 진입 기념 · 상점 매일 무료', () {
    int jelly(SaveGame s) => s.materials[MaterialKind.jelly] ?? 0;

    test('첫 결제 선물은 어떤 상품이든 계정의 첫 결제에 한 번만', () {
      expect(iap.firstGift.isEmpty, isFalse);
      expect(iapFirstGiftAvailable(base, iap), isTrue);
      final once = grant(base, 'jelly_s', pid: 'A');
      expect(once.boughtOnce, contains(kFirstGiftMark));
      expect(iapFirstGiftAvailable(once, iap), isFalse);
      for (final e in iap.firstGift.fairyAccelerators.entries) {
        expect(once.fairy.accelerators[e.key], e.value);
      }
      for (final e in iap.firstGift.skillGradeShards.entries) {
        expect(once.skillGradeShards[e.key], e.value);
      }
      final twice = grant(once, 'buff_pass', pid: 'B');
      expect(twice.fairy.accelerators, once.fairy.accelerators);
      expect(twice.skillGradeShards, once.skillGradeShards);
    });

    test('운영 지급(admin:)에는 선물이 붙지 않는다 — 진짜 첫 결제 몫을 남긴다', () {
      final s = grant(base, 'jelly_s', pid: 'admin:jelly_s:보상');
      expect(iapFirstGiftAvailable(s, iap), isTrue);
      expect(s.fairy.accelerators, isEmpty);
    });

    test('첫 결제 선물은 젤리·곤충 알을 주지 않는다(장부 밖 · 채집함이 가득이어도 받게)', () {
      expect(iap.firstGift.jelly, 0);
      expect(iap.firstGift.bugEggs, isEmpty);
    });

    test('난이도 진입 기념 — 기한 안에만 · 첫 구매 2배가 남은 팩은 2배만', () {
      expect(iap.tierBonusHours, greaterThan(0));
      final m = iap.byId('jelly_m')!;
      // 보통에 1시간 전에 들어섰고, 젤리 중은 이미 한 번 샀다.
      final s = grant(base, 'jelly_m', pid: 'A').copyWith(
        maxTierReached: 1,
        topTierAt: t0.subtract(const Duration(hours: 1)),
      );
      final extra = m.grant.jelly * iap.tierBonusJellyPct ~/ 100;
      expect(iapTierBonusJelly(s, m, iap, t0), extra);
      expect(
        jelly(grant(s, 'jelly_m', pid: 'B')) - jelly(s),
        m.grant.jelly + extra,
      );
      // 아직 안 산 팩은 첫 구매 2배만(큰 쪽 하나).
      final sm = iap.byId('jelly_s')!;
      expect(iapTierBonusJelly(s, sm, iap, t0), 0);
      expect(
        jelly(grant(s, 'jelly_s', pid: 'C')) - jelly(s),
        sm.grant.jelly * 2,
      );
      // 젤리 팩이 아닌 상품에는 없다.
      expect(iapTierBonusJelly(s, iap.byId('buff_pass')!, iap, t0), 0);
      // 기한이 지나면 없다 — 지급은 10분까지 봐준다(결제창을 연 뒤 지급까지).
      final end = iapTierBonusEndsAt(s, iap)!;
      final late5 = end.add(const Duration(minutes: 5));
      expect(iapTierBonusJelly(s, m, iap, late5), 0, reason: '화면은 여유 없음');
      expect(
        jelly(grant(s, 'jelly_m', pid: 'D', at: late5)) - jelly(s),
        m.grant.jelly + extra,
      );
      expect(
        jelly(
              grant(
                s,
                'jelly_m',
                pid: 'E',
                at: end.add(const Duration(minutes: 11)),
              ),
            ) -
            jelly(s),
        m.grant.jelly,
      );
    });

    test('난이도 진입 기념 — 쉬움이거나 들어선 시각 기록이 없으면 없다 · 운영 지급 제외', () {
      final m = iap.byId('jelly_m')!;
      final bought = grant(base, 'jelly_m', pid: 'A');
      expect(iapTierBonusEndsAt(bought.copyWith(topTierAt: t0), iap), isNull);
      expect(
        iapTierBonusEndsAt(bought.copyWith(maxTierReached: 1), iap),
        isNull,
      );
      final s = bought.copyWith(maxTierReached: 1, topTierAt: t0);
      expect(
        jelly(grant(s, 'jelly_m', pid: 'admin:jelly_m:보상')) - jelly(s),
        m.grant.jelly,
      );
    });

    test('상점 매일 무료 — 하루 한 번 · 젤리 없음 · 서버 업로드 여유보다 한참 작다', () {
      final g = iap.shopDailyFree;
      expect(g.isEmpty, isFalse);
      expect(g.jelly, 0, reason: '매일 도는 통로 — 수도꼭지 규칙');
      expect(g.bugEggs, isEmpty);
      expect(g.fairyDust, lessThanOrEqualTo(100), reason: '서버 여유 500');
      final items =
          g.fairyStones.values.fold(0, (a, b) => a + b) +
          g.fairyAccelerators.values.fold(0, (a, b) => a + b);
      expect(items, lessThanOrEqualTo(3), reason: '서버 여유 10');
      final once = claimShopDailyFree(
        base,
        iap,
        today: '2026-11-18',
        fairy: fairy,
      )!;
      expect(once.fairy.dust - base.fairy.dust, g.fairyDust);
      expect(
        claimShopDailyFree(once, iap, today: '2026-11-18', fairy: fairy),
        isNull,
      );
      expect(
        claimShopDailyFree(once, iap, today: '2026-11-19', fairy: fairy),
        isNotNull,
      );
    });
  });
}
