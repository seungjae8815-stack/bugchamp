import 'dart:convert';
import 'dart:io';

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:test/test.dart';

/// 숲 축제(2026-12-27) — 실제 missions.json 으로 본다.
void main() {
  Map<String, dynamic> read(String f) =>
      jsonDecode(File('../app/assets/data/$f').readAsStringSync())
          as Map<String, dynamic>;
  final cfg = MissionConfig.fromJson(read('missions.json')).festival;
  final battle = BattleConfig.fromJson(read('battle.json'));
  final fairy = FairyConfig.fromJson(read('fairies.json'));
  // 1회차 첫날 정오(KST).
  final t0 = DateTime.parse('${cfg.from}T03:00:00Z');
  DateTime day(int n) => t0.add(Duration(days: n));
  SaveGame note(SaveGame s, DateTime t, {SaveGame? before}) =>
      noteFestivalDay(s, cfg, battle, t, before: before);
  SaveGame withPoints(SaveGame s, int n) =>
      s.copyWith(offers: {...s.offers, kOfferFestPoints: '$n'});

  test('일정 — 시작 전 없음 · 할 일 14일 · 교환만 3일 · 쉬었다가 다음 회차', () {
    expect(festivalAt(cfg, battle, day(-1)), isNull);
    expect(festivalAt(cfg, battle, day(0)), (
      round: 1,
      open: true,
      daysLeft: cfg.days,
    ));
    expect(festivalAt(cfg, battle, day(cfg.days - 1))!.daysLeft, 1);
    expect(festivalAt(cfg, battle, day(cfg.days)), (
      round: 1,
      open: false,
      daysLeft: cfg.shopDays,
    ));
    expect(festivalAt(cfg, battle, day(cfg.days + cfg.shopDays)), isNull);
    expect(festivalAt(cfg, battle, day(cfg.everyDays))!.round, 2);
  });

  test('할 일 — 한 것만 하루 한 번 · 오늘 처음 받은 미션도 센다 · 날이 바뀌면 다시', () {
    final before = SaveGame.initial(
      createdAt: t0,
    ).copyWith(missionClaims: {'hunt': 40, kMissionSwapKey: 3});
    var s = note(
      before.copyWith(missionClaims: {'hunt': 41, kMissionSwapKey: 9}),
      t0,
      before: before,
    );
    s = claimFestival(s, cfg, battle, t0)!;
    final login = cfg.tasks.firstWhere((t) => t.kind == 'login');
    expect(festivalPoints(s), login.points);
    expect(claimFestival(s, cfg, battle, t0), isNull);
    // 두 번째 미션 — 첫 번째(기준을 잡은 그 저장)도 세어 2개다.
    s = note(s.copyWith(missionClaims: {'hunt': 42, kMissionSwapKey: 9}), t0);
    s = claimFestival(s, cfg, battle, t0)!;
    final m2 = cfg.tasks.firstWhere((t) => t.id == 'm2');
    expect(festivalPoints(s), login.points + m2.points);
    s = noteDuelDone(s, battle, t0);
    s = claimFestival(s, cfg, battle, t0)!;
    final d1 = cfg.tasks.firstWhere((t) => t.kind == 'duels');
    final sum = login.points + m2.points + d1.points;
    expect(festivalPoints(s), sum);
    // 다음 날 — 접속만 다시.
    expect(
      festivalPoints(claimFestival(s, cfg, battle, day(1))!),
      sum + login.points,
    );
    // 교환 기간엔 할 일이 없다.
    expect(claimFestival(s, cfg, battle, day(cfg.days)), isNull);
  });

  test('교환 — 도토리를 내고 한도까지만 · 교환 기간에도 되고 · 다음 회차엔 비워진다', () {
    final s0 = note(SaveGame.initial(createdAt: t0), t0);
    SaveGame? buy(SaveGame s, String id, DateTime t) =>
        buyFestival(s, cfg, battle, t, id, fairy: fairy);
    for (final e in cfg.shop) {
      expect(buy(withPoints(s0, e.price - 1), e.id, t0), isNull);
      var s = withPoints(s0, e.price * (e.limit + 1));
      for (var i = 0; i < e.limit; i++) {
        s = buy(s, e.id, day(cfg.days))!;
      }
      expect(buy(s, e.id, day(cfg.days)), isNull, reason: '한도');
      expect(festivalPoints(s), e.price);
      expect(s.bossEggs - s0.bossEggs, e.bossEggs * e.limit);
      expect(s.growthPotions - s0.growthPotions, e.potions * e.limit);
      expect(
        s.materialCount(MaterialKind.fossil) -
            s0.materialCount(MaterialKind.fossil),
        e.fossil * e.limit,
      );
      expect(buy(s, e.id, day(cfg.days + cfg.shopDays)), isNull);
      final next = note(s, day(cfg.everyDays));
      expect(festivalPoints(next), 0);
      expect(festivalBought(next, e.id), 0);
    }
    expect(buy(withPoints(s0, 9999), 'nope', t0), isNull);
  });

  test('되풀이되는 통로 — 젤리 없음 · 물건마다 한 가지 · 다 모아도 다 못 산다', () {
    for (final e in cfg.shop) {
      expect(e.grant.jelly, 0, reason: e.id);
      final kinds = [
        e.bossEggs > 0,
        e.potions > 0,
        e.fossil > 0,
        !e.grant.isEmpty,
      ].where((x) => x).length;
      expect(kinds, 1, reason: e.id);
    }
    for (final t in cfg.tasks) {
      expect(FestivalTask.kinds, contains(t.kind));
    }
    final max = cfg.tasks.fold(0, (a, t) => a + t.points) * cfg.days;
    final all = cfg.shop.fold(0, (a, e) => a + e.price * e.limit);
    expect(all, greaterThan(max));
    expect(max, 700);
  });
}
