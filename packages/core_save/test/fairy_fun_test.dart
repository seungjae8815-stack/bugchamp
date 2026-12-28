import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:test/test.dart';

/// 요정 재미 요소(2026-12-28) — 이어 깨기 · 첫 동행 · 찾는 요정 · 심부름 · 도우미 · 유대 · 직접 누르기.
void main() {
  final cfg = FairyConfig.fromJson(
    jsonDecode(File('../app/assets/data/fairies.json').readAsStringSync())
        as Map<String, dynamic>,
  );
  final t0 = DateTime.utc(2026, 12, 28, 12);
  Fairy f(String id, {String kind = 'ignis', int bond = 0}) => Fairy(
    id: id,
    kind: kind,
    grade: FairyGrade.common,
    sub: 'hp',
    bond: bond,
  );
  const eggs = [
    FairyEgg(id: 'L', grade: FairyGrade.legendary),
    FairyEgg(id: 'E', grade: FairyGrade.epic),
    FairyEgg(id: 'R', grade: FairyGrade.rare),
  ];
  FairyState auto(FairyState s) =>
      autoPlaceFairyEgg(s, cfg, () => Random(1), now: t0);

  group('이어 깨기', () {
    test('빨리 깨는 알부터 · 전설은 예약해야 들어간다 · 끄면 안 넣는다', () {
      expect(auto(const FairyState(eggs: eggs)).nest!.eggId, 'R');
      final only = FairyState(eggs: [eggs.first]);
      expect(auto(only), same(only));
      final off = const FairyState(eggs: eggs, nestManual: true);
      expect(auto(off), same(off));
      final r = reserveFairyEgg(
        const FairyState(eggs: eggs, stones: {'hp': 1}),
        'L',
        stoneSub: 'hp',
      ).state!;
      final n = auto(r);
      expect(n.nest!.eggId, 'L');
      expect(n.stones, isEmpty);
      expect(n.nextEggId, isNull);
      expect(n.nextStone, isNull);
    });

    test('예약한 속성석이 없어졌으면 돌 없이 넣지 않고 예약만 푼다', () {
      final n = auto(
        const FairyState(eggs: eggs, nextEggId: 'L', nextStone: 'hp'),
      );
      expect(n.nextEggId, isNull);
      expect(n.nest!.eggId, 'R');
      expect(n.eggs.any((e) => e.id == 'L'), isTrue);
    });
  });

  test('첫 요정은 저절로 동행 · 다음부터는 그대로', () {
    var s = auto(const FairyState(eggs: eggs));
    s = collectFairyNest(s, now: s.nest!.endsAt).state!;
    expect(s.companion, isNotNull);
    final first = s.companionId;
    s = auto(s);
    s = collectFairyNest(s, now: s.nest!.endsAt).state!;
    expect(s.companionId, first);
    expect(s.fairies.length, 2);
  });

  test('찾는 요정은 정한 확률로 · 없으면 예전과 같은 난수', () {
    final rng = Random(3);
    var hit = 0;
    for (var i = 0; i < 8000; i++) {
      if (cfg.rollKind(rng, wish: 'lunaris') == 'lunaris') hit++;
    }
    expect(hit / 8000, closeTo(cfg.wishChance, 0.02));
    expect(cfg.wishChance, greaterThan(1 / cfg.kinds.length));
    expect(
      cfg.rollKind(Random(9)),
      cfg.kinds[Random(9).nextInt(cfg.kinds.length)].id,
    );
  });

  group('심부름', () {
    final s = FairyState(
      fairies: [
        f('c'),
        f('a', kind: 'undine'),
        f('b', kind: 'titania'),
        f('d', kind: 'asteria'),
      ],
      companionId: 'c',
    );
    FairyOp send(FairyState x, List<String> ids, [String id = 'dust']) =>
        sendFairyErrand(x, cfg, errandId: id, fairyIds: ids, now: t0);

    test('쉬는 요정 셋만 · 떠난 동안 먹이·분해·동행이 안 된다 · 시간이 돼야 받는다', () {
      expect(send(s, ['a', 'b']).error, 'bad_count');
      expect(send(s, ['a', 'b', 'c']).error, 'companion');
      final out = send(s, ['a', 'b', 'd']).state!;
      expect(out.fairies.where((x) => fairyIsFodder(out, x)), isEmpty);
      expect(releaseFairy(out, cfg, 'a').error, 'companion');
      expect(releaseFairiesBulk(out, cfg, fairyIds: ['a']).isOk, isFalse);
      expect(setFairyCompanion(out, 'a').error, 'errand');
      expect(claimFairyErrand(out, cfg, now: t0).error, 'not_ready');
      final got = claimFairyErrand(out, cfg, now: out.errand!.endsAt);
      final want = cfg.errandReward(cfg.errandById('dust')!, [
        for (final id in ['a', 'b', 'd']) s.fairyById(id)!,
      ]);
      expect(got.state!.dust, want.dust);
      expect(got.state!.errand, isNull);
    });

    test('속성석은 받기 전에 정해져 있다 · 보상은 서버 업로드 여유의 절반 안', () {
      final out = send(s, ['a', 'b', 'd'], 'stone').state!;
      final end = out.errand!.endsAt;
      expect(
        claimFairyErrand(out, cfg, now: end).state!.stones,
        claimFairyErrand(
          out,
          cfg,
          now: end.add(const Duration(days: 1)),
        ).state!.stones,
      );
      for (final d in cfg.errands) {
        final best = cfg.errandReward(d, [
          for (var i = 0; i < cfg.errandTeam; i++)
            Fairy(
              id: '$i',
              kind: d.good.first,
              grade: FairyGrade.mythic,
              sub: 'hp',
            ),
        ]);
        expect(best.dust, lessThanOrEqualTo(250), reason: d.id);
        expect(best.stones + best.accels, lessThanOrEqualTo(5), reason: d.id);
        expect(d.good.every((k) => cfg.byId(k) != null), isTrue);
        if (d.accelId != null) expect(cfg.accelById(d.accelId!), isNotNull);
      }
      // 모든 종류가 잘하는 일이 하나는 있다.
      for (final k in cfg.kinds) {
        expect(cfg.errands.any((d) => d.good.contains(k.id)), isTrue);
      }
    });
  });

  test('도우미 — 보통 난이도부터 · 동행과는 자리를 바꾼다', () {
    final s = FairyState(fairies: [f('a'), f('b')], companionId: 'a');
    expect(setFairyHelper(s, cfg, 'b', topTier: 0).error, 'locked');
    final h = setFairyHelper(s, cfg, 'b', topTier: 1).state!;
    expect(h.helper!.id, 'b');
    expect(fairyCompanionBonus(h, cfg), cfg.statBonus(s.companion!));
    final sw = setFairyCompanion(h, 'b').state!;
    expect((sw.companionId, sw.helperId), ('b', 'a'));
    final sw2 = setFairyHelper(sw, cfg, 'b', topTier: 1).state!;
    expect((sw2.companionId, sw2.helperId), ('a', 'b'));
  });

  test('유대 — 같이 있는 요정만 · 끝에서 멈춘다 · 다 차야 이름 · 정든 요정은 재료가 아니다', () {
    final max = cfg.bondMinutes.last;
    final s = FairyState(
      fairies: [
        f('a', bond: max - 1),
        f('b'),
      ],
      companionId: 'a',
    );
    expect(nameFairy(s, cfg, 'a', '초롱이').error, 'locked');
    var n = addFairyBond(s, cfg);
    expect(n.fairyById('a')!.bond, max);
    expect(n.fairyById('b')!.bond, 0);
    expect(addFairyBond(n, cfg), same(n));
    n = nameFairy(n, cfg, 'a', '  아주아주아주긴이름입니다\n').state!;
    expect(n.fairyById('a')!.name.length, lessThanOrEqualTo(kFairyNameMax));
    expect(n.fairyById('a')!.name, isNot(contains('\n')));
    final free = n.copyWith(clearCompanion: true);
    expect(fairyIsFodder(free, free.fairyById('a')!), isFalse);
    for (final k in cfg.kinds) {
      expect(k.lines, isNotEmpty, reason: k.id);
    }
  });

  test('재굴림을 받아도 모은 양분·유대·이름이 남는다', () {
    final s = FairyState(
      fairies: [f('a', bond: 50).copyWith(gauge: 5, name: '별')],
      reroll: const FairyReroll(
        fairyId: 'a',
        sub: 'attack',
        baseRoll: 900,
        subRoll: 800,
      ),
    );
    final a = chooseFairyReroll(s, accept: true).state!.fairyById('a')!;
    expect((a.sub, a.baseRoll), ('attack', 900));
    expect((a.gauge, a.bond, a.name), (5, 50, '별'));
  });

  test('세이브 왕복 · 기본값은 싣지 않는다 · 깨진 값에 던지지 않는다', () {
    final s = FairyState(
      fairies: [f('a', bond: 7), f('b')],
      companionId: 'a',
      helperId: 'b',
      errand: FairyErrand(id: 'dust', fairyIds: const ['x'], endsAt: t0),
      wishKind: 'undine',
      nextEggId: 'e1',
      nextStone: 'hp',
      nestManual: true,
      castManual: true,
    );
    final j = jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>;
    expect(FairyState.fromJson(j), s);
    expect(FairyState.empty.toJson(), isEmpty);
    expect(
      FairyState.fromJson(const {'w': 3, 'h': 1, 'wk': 2, 'mn': 'x'}),
      FairyState.empty,
    );
  });

  test('직접 누르는 순간 — 모든 종류에 조건이 있고 키가 유효하다', () {
    for (final k in cfg.kinds) {
      expect(k.skill.timing, isNotEmpty, reason: k.id);
      expect(kFairyTimingKeys.containsAll(k.skill.timing.keys), isTrue);
    }
    const m = (
      boss: true,
      elite: false,
      hpFraction: 0.4,
      sinceSpawn: 9.0,
      timeToBite: 2.0,
      petsUp: 0,
      petsEquipped: 0,
    );
    bool now(String kind, {double hp = 1, bool boost = false}) =>
        fairyTimingNow(
          cfg.byId(kind)!.skill.timing,
          m,
          hpRatio: hp,
          boosting: boost,
        );
    expect(now('lunaris'), isTrue);
    expect(now('undine'), isFalse);
    expect(now('undine', hp: 0.2), isTrue);
    expect(now('voltea'), isFalse);
    expect(now('voltea', boost: true), isTrue);
    expect(now('ignis'), isFalse);
  });
}
