import 'package:core_models/core_models.dart';
import 'package:core_save/core_save.dart';
import 'package:server/src/actions.dart';
import 'package:server/src/game_config.dart';
import 'package:test/test.dart';

/// 보스 알 · 첫 뽑기 무료(2026-12-26) — 젤리를 안 쓴 뽑기 알 표식(`gc`)은 근거만큼만.
void main() {
  final t0 = DateTime.utc(2026, 12, 26, 12);
  late GameActions actions;
  setUpAll(() async {
    final cfg = await GameConfig.load(dir: '../app/assets/data');
    actions = GameActions(config: cfg, now: () => t0);
  });
  IndividualBug egg(String id) => IndividualBug(
    id: id,
    speciesId: 'stag_saw',
    sizeMm: 40,
    potential: 3,
    temperament: Temperament.steadfast,
    sex: Sex.male,
    stage: LifeStage.egg,
    fromGacha: true,
    newGen: true,
  );
  final base = SaveGame.initial(
    createdAt: t0,
  ).copyWith(lastSeen: t0.subtract(const Duration(seconds: 60)));
  final eggs = [for (var i = 0; i < 12; i++) egg('g$i')];
  const slack = GameActions.kGachaSlackPerUpload;
  int gc(SaveGame stored, SaveGame client) => actions
      .mergeSave(stored, client.toJson())
      .save!
      .bugs
      .where((b) => b.fromGacha)
      .length;

  test('받을 알이 줄어든 만큼 · 새 보스만큼 · 첫 뽑기 1개만 표식을 인정한다', () {
    expect(gc(base, base.copyWith(bugs: eggs)), slack);
    expect(
      gc(base.copyWith(bossEggs: 3), base.copyWith(bugs: eggs)),
      slack + 3,
    );
    final boss = actions.config.run.bossArtId(0, 1);
    expect(gc(base, base.copyWith(bugs: eggs, bossDex: {boss})), slack + 1);
    expect(
      gc(base, base.copyWith(bugs: eggs, firstFreeUsed: {'gacha'})),
      slack + 1,
    );
    // 이미 쓴 무료는 다시 세지 않는다.
    final used = base.copyWith(firstFreeUsed: {'gacha'});
    expect(gc(used, used.copyWith(bugs: eggs)), slack);
  });

  test('받을 알을 부풀려 올리면 저장본 + 새 보스까지만', () {
    final boss = actions.config.run.bossArtId(0, 1);
    SaveGame up(SaveGame c) => actions.mergeSave(base, c.toJson()).save!;
    expect(up(base.copyWith(bossEggs: 40)).bossEggs, 0);
    expect(up(base.copyWith(bossEggs: 40, bossDex: {boss})).bossEggs, 1);
  });

  test('구버전(feat 31) 업로드는 받을 알과 자동 부화 끄기를 지우지 못한다', () {
    final s = base.copyWith(bossEggs: 3, hatchManual: true);
    final j = s.toJson()
      ..['feat'] = 31
      ..remove('bE')
      ..remove('hM');
    final out = actions.mergeSave(s, j).save!;
    expect((out.bossEggs, out.hatchManual), (3, true));
  });

  test('보스를 한꺼번에 위조해도 가 본 난이도 +1 까지만 알로 센다', () {
    final all = {for (final x in bossDexSlots(actions.config.run)) x.id};
    final zones = actions.config.run.zonesPerTier;
    final many = [for (var i = 0; i < 60; i++) egg('m$i')];
    expect(
      gc(base, base.copyWith(bugs: many, bossDex: all, storageCapacity: 100)),
      lessThanOrEqualTo(zones * 2 + slack),
    );
  });

  test('모르는 보스 id · 복제한 곤충 · 부풀린 부화 목록은 걸러진다', () {
    final boss = actions.config.run.bossArtId(0, 1);
    final j = base.copyWith(bugs: [egg('a')]).toJson();
    j['bossDex'] = [boss, for (var i = 0; i < 500; i++) 'fake$i'];
    j['bugs'] = [for (var i = 0; i < 40; i++) (j['bugs'] as List).first];
    j['hF'] = ['a', for (var i = 0; i < 500; i++) 'x$i'];
    j['hN'] = ['a', for (var i = 0; i < 500; i++) 'x$i'];
    final out = actions.mergeSave(base, j).save!;
    expect(out.bossDex, {boss});
    expect(out.bugs.length, 1);
    expect(out.hatchFirst, {'a'});
    expect(out.hatchNew, ['a']);
  });

  group('새 야생 곤충은 태생 1성', () {
    IndividualBug wild(String id, int pot, {int su = 0, bool ng = true}) =>
        IndividualBug(
          id: id,
          speciesId: 'stag_saw',
          sizeMm: 40,
          potential: pot,
          temperament: Temperament.steadfast,
          sex: Sex.male,
          stage: LifeStage.larva,
          synthUps: su,
          newGen: ng,
        );
    final used = base.copyWith(bugs: [wild('old', 4, ng: false)]);
    IndividualBug up(SaveGame stored, IndividualBug b) => actions
        .mergeSave(stored, stored.copyWith(bugs: [...stored.bugs, b]).toJson())
        .save!
        .bugs
        .firstWhere((x) => x.id == b.id);

    test('5성으로 적어 올리면 1성 · 표식을 떼도 1성 · 이미 있던 곤충은 그대로', () {
      expect(up(used, wild('n', 5)).potential, 1);
      final noMark = up(used, wild('n', 5, ng: false));
      expect((noMark.potential, noMark.newGen), (1, true));
      final kept = actions.mergeSave(used, used.toJson()).save!.bugs.single;
      expect((kept.potential, kept.newGen), (4, false));
    });

    test('부화하자마자 올린 등급·뽑기 알은 깎이지 않는다', () {
      // 1 → 3 등급에 낼 정수가 저장본에 있었다(내지 않은 올리기는 되돌린다).
      final g = actions.config.pet.individualGrade;
      final paid = used.copyWith(
        essence: {wild('n', 1).speciesId: g.upgradeCost(1) + g.upgradeCost(2)},
      );
      final got = actions
          .mergeSave(
            paid,
            paid
                .copyWith(
                  bugs: [...paid.bugs, wild('n', 3, su: 2)],
                  essence: const {},
                )
                .toJson(),
          )
          .save!
          .bugs
          .firstWhere((b) => b.id == 'n');
      expect(got.potential, 3);
      expect(up(used, egg('g')).potential, 3);
    });

    test('처음 올리는 계정의 옛 곤충은 그대로 받는다', () {
      expect(up(base, wild('n', 4, ng: false)).potential, 4);
      expect(up(base, wild('n', 4)).potential, 1);
    });
  });

  group('숲 축제(2026-12-27)', () {
    late GameActions fest;
    late DateTime t1;
    setUpAll(() {
      // 1회차 첫날 정오(KST).
      t1 = DateTime.parse('${actions.config.mission!.festival.from}T03:00:00Z');
      fest = GameActions(config: actions.config, now: () => t1);
    });

    test('오늘 미션은 업로드 전 저장본부터 세고, 받은 도토리로만 교환한다', () {
      final stored = base.copyWith(
        lastSeen: t1.subtract(const Duration(seconds: 60)),
        missionClaims: {'hunt': 5},
      );
      var s = fest
          .mergeSave(
            stored,
            stored
                .copyWith(
                  missionClaims: {'hunt': 7},
                  offers: {
                    kOfferFestRound: '1',
                    kOfferFestPoints: '99999',
                    kOfferFestBase: '-100',
                  },
                )
                .toJson(),
          )
          .save!;
      expect(festivalPoints(s), 0, reason: '앱이 적은 도토리는 버린다');
      s = fest.offerClaim(s, kind: 'festival').save!;
      expect(festivalPoints(s), 20, reason: '접속 10 + 미션 2개 10');
      expect(fest.offerClaim(s, kind: 'festival').isOk, isFalse);
      expect(fest.offerClaim(s, kind: 'festival:potion').isOk, isFalse);
      final rich = s.copyWith(offers: {...s.offers, kOfferFestPoints: '80'});
      final got = fest.offerClaim(rich, kind: 'festival:potion').save!;
      expect(got.growthPotions, rich.growthPotions + 1);
      expect(festivalPoints(got), 0);
      // 다음 업로드에서도 물약이 깎이지 않는다.
      expect(
        fest.mergeSave(got, got.toJson()).save!.growthPotions,
        got.growthPotions,
      );
    });
  });

  group('복귀 선물', () {
    SaveGame away(Duration d, {Map<String, String> offers = const {}}) =>
        base.copyWith(lastSeen: t0.subtract(d), offers: offers);
    SaveGame up(SaveGame stored, {SaveGame? client}) =>
        actions.mergeSave(stored, (client ?? stored).toJson()).save!;

    test('3일·7일 쉬면 서버가 표시하고, 한 번만 받는다 · 젤리 없음', () {
      expect(
        up(away(const Duration(days: 2))).offers.containsKey(kOfferComeback),
        isFalse,
      );
      for (final (d, eggs) in [(3, 1), (6, 1), (30, 2)]) {
        final s = up(away(Duration(days: d)));
        final got = actions.offerClaim(s, kind: 'comeback').save!;
        expect(got.bossEggs, eggs);
        expect(got.skillGradeShards['rare'], eggs * 10);
        expect(got.materials, s.materials);
        expect(actions.offerClaim(got, kind: 'comeback').isOk, isFalse);
        // 받은 알은 다음 업로드에서도 인정된다(표식 상한 = 저장본).
        expect(up(got).bossEggs, eggs);
      }
    });

    test('앱이 적어 올린 표시는 무시 · 받은 지 14일 안에는 다시 안 나온다', () {
      final forged = base.copyWith(offers: {kOfferComeback: '7'});
      expect(
        up(base, client: forged).offers.containsKey(kOfferComeback),
        isFalse,
      );
      String at(int days) =>
          t0.subtract(Duration(days: days)).toIso8601String();
      final recent = away(
        const Duration(days: 5),
        offers: {kOfferComebackAt: at(10)},
      );
      expect(up(recent).offers.containsKey(kOfferComeback), isFalse);
      final old = away(
        const Duration(days: 5),
        offers: {kOfferComebackAt: at(14)},
      );
      expect(up(old).offers[kOfferComeback], '3');
    });
  });
}
