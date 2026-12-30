import 'dart:math';

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:server/src/actions.dart';
import 'package:server/src/game_config.dart';
import 'package:test/test.dart';

void main() {
  late GameConfig cfg;
  late GameActions actions;
  final t0 = DateTime.utc(2026, 9, 29, 3); // 월요일 12시 KST — 이번 주 = 2026-09-28
  const week = '2026-09-28';

  setUpAll(() async {
    cfg = await GameConfig.load(dir: '../app/assets/data');
    actions = GameActions(config: cfg, now: () => t0);
  });

  String finalBoss() =>
      cfg.run.bossArtId(abyssTier(cfg.run), cfg.run.zonesPerTier);

  /// 극한 끝에 선, 심연이 열린 저장본. 마지막 업로드는 [ago] 전.
  SaveGame stored({
    int floor = 5,
    int best = 4,
    Duration ago = const Duration(seconds: 60),
    bool unlocked = true,
  }) => SaveGame.initial(createdAt: t0).copyWith(
    lastSeen: t0.subtract(ago),
    zoneEpoch: kZoneEpoch,
    difficultyTier: 3,
    maxTierReached: 3,
    stageNumber: abyssStage(cfg.run),
    bossDex: {finalBoss()},
    abyssUnlocked: unlocked,
    inAbyss: unlocked,
    abyssFloor: floor,
    abyssBest: best,
    abyssWeek: week,
  );

  group('업로드 병합 — 층 위조 방어', () {
    test('시간 안에서 오른 층은 그대로 받는다', () {
      final s = stored();
      final client = s.copyWith(abyssFloor: 6, abyssBest: 5);
      final r = actions.mergeSave(s, client.toJson());
      expect(r.save!.abyssFloor, 6);
      expect(r.save!.abyssBest, 5);
      expect(r.extra['clampReasons'] ?? const [], isNot(contains('abyss')));
    });

    // 2026-12-30 — 224층에서 번 골드가 나온 직후 업로드에서 바깥 사냥터 기준으로 잘렸다.
    test('심연에서 번 골드·재료는 나온 뒤에 올려도 잘리지 않는다', () {
      final s = stored(
        floor: 224,
        best: 223,
      ).copyWith(upgradeLevels: {for (final k in UpgradeKind.values) k: 250});
      final b = deriveStats(
        cfg.run,
        upgradeLevels: s.upgradeLevels,
        characterLevel: s.level,
        bugsCollected: 0,
      );
      final earned = huntMinutesReward(
        cfg.run,
        stats: CharacterStats(
          attack: b.attack * 100, // 펫·장비를 갖춘 유저
          attackSpeed: b.attackSpeed,
          rewardMultiplier: b.rewardMultiplier,
          critChance: b.critChance,
          critDamage: b.critDamage,
          bossDamage: b.bossDamage,
          maxHp: b.maxHp,
          defense: b.defense,
          hpRegen: b.hpRegen,
          xpMultiplier: b.xpMultiplier,
          bugFind: b.bugFind,
          materialFind: b.materialFind,
          evade: b.evade,
          boostBonus: b.boostBonus,
        ),
        stage: abyssStage(cfg.run),
        minutes: 1,
        tier: 3,
        abyssFloor: 224,
        efficiency: 10,
      );
      final up = s.copyWith(
        gold: s.gold + earned.gold,
        materials: {...s.materials, MaterialKind.chitin: earned.materialsEach},
      );
      for (final client in [
        up,
        up.copyWith(inAbyss: false),
        up.copyWith(inAbyss: false, difficultyTier: 0, stageNumber: 1),
      ]) {
        final r = actions.mergeSave(s, client.toJson());
        expect(r.save!.gold, up.gold);
        expect(
          r.save!.materialCount(MaterialKind.chitin),
          earned.materialsEach,
        );
      }
      // 심연에 있던 적이 없으면 여유가 생기지 않는다.
      final out = s.copyWith(inAbyss: false);
      final r = actions.mergeSave(out, up.copyWith(inAbyss: false).toJson());
      expect(r.extra['clampReasons'], contains('gold'));
    });

    test('번 골드는 아래 난이도로 옮긴 직후에 올려도 잘리지 않는다', () {
      final s = stored(
        unlocked: false,
      ).copyWith(upgradeLevels: {for (final k in UpgradeKind.values) k: 150});
      final up = s.copyWith(gold: s.gold + 5000000000);
      expect(actions.mergeSave(s, up.toJson()).save!.gold, up.gold);
      for (final tier in [0, 1, 2]) {
        final moved = up.copyWith(difficultyTier: tier, stageNumber: 1);
        expect(actions.mergeSave(s, moved.toJson()).save!.gold, up.gold);
      }
    });

    // 쓰러지면 한 칸 아래로(2026-10-05) — 내려간 층은 예산을 돌려받아, 곧바로 다시 올라도 잘리지 않는다.
    test('쓰러졌다 곧바로 복귀해도 층이 잘리지 않는다', () {
      // 예산을 다 쓴 상태: 기준 시각 = 지금.
      final s = stored(floor: 10, best: 9).copyWith(abyssFloorAt: t0);
      final down = actions.mergeSave(s, s.copyWith(abyssFloor: 9).toJson());
      expect(down.save!.abyssFloor, 9);
      // 몇 초 뒤 아래 보스를 잡고 10층으로 — 이미 인정받은 층이다.
      final again = actions.mergeSave(
        down.save!,
        down.save!.copyWith(abyssFloor: 10).toJson(),
      );
      expect(again.save!.abyssFloor, 10);
      expect(again.extra['clampReasons'] ?? const [], isNot(contains('abyss')));
    });

    test('10층 보스를 깨고 업로드 전에 쓰러져도 최고 층·결정·축복이 남는다', () {
      final s = stored(
        floor: 30,
        best: 29,
        ago: const Duration(minutes: 5),
      ).copyWith(abyssWeekTop: 29);
      final run = cfg.run;
      var c = s.copyWith(
        abyssFloor: 30,
        abyssWeekTop: 30,
        abyssBest: 30,
        abyssCrystals: abyssCrystalsFor(run.abyss, 30, 0),
        abyssBlessings: {'10': run.abyss.blessings.first.id},
      );
      c = pickBlessing(c, run, 30, blessingOfferOf(c, run, 30).first.id)!;
      final r = actions.mergeSave(s, c.toJson()).save!;
      expect(r.abyssBest, 30);
      expect(r.abyssWeekTop, 30);
      expect(r.abyssCrystals, c.abyssCrystals);
      expect(r.abyssBlessings.containsKey('30'), isTrue);
    });

    test('강화 갈림길 — 설정에 없는 키는 버린다 · 옛 앱이 떨군 짝짓기 표식은 되살린다', () {
      final bug = IndividualBug.roll(
        id: 'b1',
        species: cfg.speciesList.first,
        rng: Random(1),
        potential: 1,
      ).copyWith(bred: true);
      final s = stored().copyWith(bugs: [bug]);
      final forged = actions.mergeSave(
        s,
        s.copyWith(upgradeForks: {'attack@50': 1, 'junk@1': 1}).toJson(),
      );
      expect(forged.save!.upgradeForks, {'attack@50': 1});
      final old = s.toJson()..['feat'] = 31;
      ((old['bugs'] as List).first as Map).remove('bd');
      expect(actions.mergeSave(s, old).save!.bugs.single.bred, isTrue);
    });

    test('60초에 999층은 잘린다(층당 최소 시간)', () {
      final s = stored();
      final client = s.copyWith(abyssFloor: 999, abyssBest: 998);
      final r = actions.mergeSave(s, client.toJson());
      final perFloor = cfg.run.abyss.minSecondsPerFloor;
      final cap = 5 + (60 / perFloor).ceil();
      expect(r.save!.abyssFloor, cap);
      expect(r.save!.abyssBest, lessThan(cap));
      expect(r.extra['clampReasons'], contains('abyss'));
    });

    test('역대 최고는 줄지 않는다(구버전 앱이 키 없이 올려도)', () {
      final s = stored(best: 40);
      final json = s.toJson()
        ..remove('abyssBest')
        ..remove('abyssUnlocked');
      final r = actions.mergeSave(s, json);
      expect(r.save!.abyssBest, 40);
      expect(r.save!.abyssUnlocked, isTrue);
    });

    test('극한 최종 보스 없이 심연이 열렸다고 적어도 인정하지 않는다', () {
      final s = stored(unlocked: false).copyWith(bossDex: const {});
      final client = s.copyWith(abyssUnlocked: true, inAbyss: true);
      final r = actions.mergeSave(s, client.toJson());
      expect(r.save!.abyssUnlocked, isFalse);
      expect(r.save!.inAbyss, isFalse);
    });

    test('다음 주로 넘어가면 1층부터 다시 센다', () {
      // 5분이면 층당 최소 90초로 세 층까지 가능하다.
      final s = stored(
        floor: 30,
        ago: const Duration(minutes: 5),
      ).copyWith(abyssWeek: '2026-09-21');
      // 새 주에 들어와 3층까지 올렸다.
      final client = s.copyWith(abyssWeek: week, abyssFloor: 3);
      final r = actions.mergeSave(s, client.toJson());
      expect(r.save!.abyssWeek, week);
      expect(r.save!.abyssFloor, 3);
    });
  });

  group('주간 순위', () {
    test('층이 오르면 이번 주 점수를 찍는다 · 그대로면 다시 안 찍는다', () {
      final s = stored();
      final up = s.copyWith(abyssFloor: 7);
      final r = actions.abyssScoreFor(s, up);
      expect(r, isNotNull);
      expect(r!.week, week);
      expect(r.floor, 7);
      expect(r.save.abyssScoreWeek, week);
      expect(actions.abyssScoreFor(r.save, r.save), isNull);
    });

    // 쓰러지면 아래로(2026-10-05) — 주간 순위도 지금 층.
    test('쓰러져 층이 내려가면 내려간 층으로 다시 기록한다', () {
      final s = stored().copyWith(abyssScoreWeek: week);
      final down = s.copyWith(abyssFloor: 4);
      final r = actions.abyssScoreFor(s, down);
      expect(r, isNotNull);
      expect(r!.floor, 4);
    });

    test('1층까지 내려오면 1층으로 덮는다 · 기록이 없던 1층은 안 적는다', () {
      final s = stored(floor: 2).copyWith(abyssScoreWeek: week);
      final r = actions.abyssScoreFor(s, s.copyWith(abyssFloor: 1));
      expect(r?.floor, 1);
      final fresh = stored(floor: 1);
      expect(actions.abyssScoreFor(fresh, fresh), isNull);
    });

    test('진행도 랭킹 심연 값 — 지금 깬 층, 바뀔 때만 다시 적는다', () {
      final s = stored(); // 이번 주 5층에서 싸우는 중 = 4층까지 깸
      final u = actions.abyssRankUpdate(s);
      expect(u!.floor, 4);
      expect(actions.abyssRankUpdate(u.save), isNull);
      final down = u.save.copyWith(abyssFloor: 3);
      expect(actions.abyssRankUpdate(down)!.floor, 2, reason: '내려가면 랭킹도 내려간다');
      // 지난주 기록만 있으면 0 으로 한 번 적는다.
      final stale = u.save.copyWith(abyssWeek: '2026-09-21');
      expect(actions.abyssRankUpdate(stale)!.floor, 0);
    });

    test('같은 층에서 벽 보스를 더 깎으면 다시 기록한다(동률 판정)', () {
      final s = stored().copyWith(abyssScoreWeek: week, abyssBossBest: 300);
      final better = s.copyWith(abyssBossBest: 450);
      final r = actions.abyssScoreFor(s, better);
      expect(r, isNotNull);
      expect(r!.boss, 450);
      expect(r.floor, 5);
      // 덜 깎았으면 기록하지 않는다.
      expect(actions.abyssScoreFor(s, s.copyWith(abyssBossBest: 200)), isNull);
    });

    test('층이 잘린 업로드의 보스 피해는 버린다 · 범위를 자른다', () {
      final s = stored();
      final forged = s.copyWith(abyssFloor: 999, abyssBossBest: 900);
      expect(actions.mergeSave(s, forged.toJson()).save!.abyssBossBest, 0);
      final json = s.toJson()..['abyssBossBest'] = 5000;
      expect(actions.mergeSave(s, json).save!.abyssBossBest, 999);
    });

    test('심연 축복 — 깬 층의 정해진 후보만, 이미 고른 층은 못 바꾼다', () {
      final s = stored().copyWith(
        abyssFloor: 21,
        abyssBest: 21,
        abyssWeekTop: 20,
      );
      final offer = blessingOfferOf(s, cfg.run, 10);
      final other = cfg.run.abyss.blessings.firstWhere(
        (b) => !offer.contains(b),
      );
      Map<String, String> up(SaveGame from, Map<String, Object> bl) => actions
          .mergeSave(from, from.toJson()..['abBl'] = bl)
          .save!
          .abyssBlessings;
      expect(up(s, {'10': offer[0].id}), {'10': offer[0].id});
      expect(up(s, {'10': other.id}), isEmpty);
      expect(up(s, {'200': offer[0].id, 'x': 3}), isEmpty);
      final had = s.copyWith(abyssBlessings: {'10': offer[0].id});
      expect(up(had, {'10': offer[1].id}), {'10': offer[0].id});
    });

    test('끝난 주만 한 번 판정 · 10위까지 젤리', () {
      final s = stored().copyWith(abyssScoreWeek: '2026-09-21');
      expect(actions.abyssRewardDueWeek(s), '2026-09-21');
      final g = actions.grantAbyssRankReward(
        s,
        '2026-09-21',
        rank: 1,
        floor: 40,
        total: 10,
      );
      final jelly = cfg.run.abyss.rankJelly(1);
      expect(g.save!.materialCount(MaterialKind.jelly), jelly);
      // 인원 보정(2026-12-28) — 결투 리그와 같은 규칙: 5명이면 절반, 2명이면 없다.
      for (final (people, want) in [(5, jelly ~/ 2), (2, 0)]) {
        final r = actions.grantAbyssRankReward(
          s,
          '2026-09-21',
          rank: 1,
          floor: 40,
          total: people,
        );
        expect(r.save!.materialCount(MaterialKind.jelly), want);
      }
      expect(g.save!.abyssRewardWeek, '2026-09-21');
      expect(actions.abyssRewardDueWeek(g.save!), isNull);
      // 순위권 밖 — 젤리 없이 판정 기록만.
      final out = actions.grantAbyssRankReward(
        s,
        '2026-09-21',
        rank: 11,
        floor: 40,
      );
      expect(out.save!.materialCount(MaterialKind.jelly), 0);
      expect(out.save!.abyssRewardWeek, '2026-09-21');
      // 이번 주는 아직 판정하지 않는다.
      expect(
        actions.abyssRewardDueWeek(s.copyWith(abyssScoreWeek: week)),
        isNull,
      );
    });

    test('판정 기록은 서버 소유 — 앱이 지워 올려도 되살아난다', () {
      final s = stored().copyWith(
        abyssScoreWeek: week,
        abyssRewardWeek: '2026-09-21',
      );
      final json = s.toJson()
        ..remove('abyssScoreWeek')
        ..remove('abyssRewardWeek');
      final r = actions.mergeSave(s, json);
      expect(r.save!.abyssScoreWeek, week);
      expect(r.save!.abyssRewardWeek, '2026-09-21');
    });
  });

  test('최종 사냥터 클리어 보상 — 최종 보스 도감이 있으면 허용치에 든다', () {
    final s = SaveGame.initial(createdAt: t0).copyWith(
      lastSeen: t0.subtract(const Duration(seconds: 60)),
      zoneEpoch: kZoneEpoch,
      stageNumber: cfg.run.zoneStartStage(cfg.run.zonesPerTier),
      bestStage: cfg.run.zoneStartStage(cfg.run.zonesPerTier),
    );
    final last = cfg.roadmap!.chapters.last;
    final key = chapterClearKey(last.id, 0);
    final client = s.copyWith(
      bossDex: {cfg.run.bossArtId(0, cfg.run.zonesPerTier)},
      clearedChapters: {key},
      gold: s.gold + chapterClearGold(cfg.run, last, 0),
    );
    final r = actions.mergeSave(s, client.toJson());
    expect(r.extra['clamped'], isFalse);
  });

  test('업로드를 잘게 쪼개도 층 상한이 뚫리지 않는다(1초 × 300번, 2026-09-30 점검)', () {
    var clock = t0;
    final a2 = GameActions(config: cfg, now: () => clock);
    var s = stored(ago: Duration.zero).copyWith(lastSeen: t0);
    final start = s.abyssFloor;
    for (var i = 0; i < 300; i++) {
      clock = clock.add(const Duration(seconds: 1));
      final client = s.copyWith(abyssFloor: s.abyssFloor + 1, lastSeen: clock);
      s = a2.mergeSave(s, client.toJson()).save!.copyWith(lastSeen: clock);
    }
    final perFloor = cfg.run.abyss.minSecondsPerFloor;
    // 300초면 층당 최소 시간으로 (300 ÷ perFloor) 층 + 여유 1층까지.
    expect(
      s.abyssFloor,
      lessThanOrEqualTo(start + (300 / perFloor).floor() + 1),
    );
  });

  group('구버전 앱 업로드 — 1.0.14 필드 보존(2026-09-30 점검)', () {
    SaveGame trained() => stored().copyWith(
      duelTraining: {
        'bug1': {TrainStat.attack: 4, TrainStat.evade: 2},
      },
      trainingJob: TrainingJob(
        bugId: 'bug1',
        stat: TrainStat.defense,
        level: 1,
        until: t0.add(const Duration(minutes: 15)),
      ),
      pvpDefenseIds: const ['bug1'],
    );

    /// 1.0.13 앱이 올리는 모양 — 표식(`feat`)도 1.0.14 필드도 없다.
    Map<String, dynamic> oldAppJson(SaveGame s) {
      final j = s.toJson()..remove('feat');
      for (final k in [
        'duelTraining',
        'trainingJob',
        'pvpDefenseIds',
        'abyssUnlocked',
        'inAbyss',
        'abyssFloor',
        'abyssWeek',
        'abyssBest',
        'abyssBossBest',
      ]) {
        j.remove(k);
      }
      return j;
    }

    test('훈련소 기록·이번 주 심연 층·방어팀이 지워지지 않는다', () {
      final s = trained();
      final r = actions.mergeSave(s, oldAppJson(s));
      expect(r.save!.duelTraining['bug1']?[TrainStat.attack], 4);
      // 구버전 업로드는 서버가 훈련 v2 이전을 하지 않는다(2026-10-09) — 진행 중이던 옛 훈련도 그대로 남고,
      // 1.0.18 앱이 켜질 때 옮긴다(이전 때 끝난 것으로 치고 대기열을 비운다).
      expect(r.save!.trainingJob?.bugId, 'bug1');
      expect(r.save!.pvpDefenseIds, ['bug1']);
      expect(r.save!.abyssFloor, 5);
      expect(r.save!.abyssWeek, week);
      expect(r.save!.inAbyss, isTrue);
    });

    test('새 앱이 비운 값은 그대로 비운다(훈련 초기화·심연 나가기)', () {
      final s = trained();
      final client = s.copyWith(
        duelTraining: const {},
        clearTrainingJob: true,
        inAbyss: false,
      );
      final r = actions.mergeSave(s, client.toJson());
      expect(r.save!.duelTraining, isEmpty);
      expect(r.save!.trainingJob, isNull);
      expect(r.save!.inAbyss, isFalse);
    });

    test('구버전 앱이 떨어뜨린 곤충 합성 단계(su)를 되돌린다', () {
      final bug = IndividualBug(
        id: 'b5',
        speciesId: 'stag_saw',
        sizeMm: 40,
        potential: 5,
        temperament: Temperament.fickle,
        sex: Sex.male,
        synthUps: 2,
      );
      final s = trained().copyWith(bugs: [bug]);
      final j = oldAppJson(s);
      for (final b in j['bugs'] as List) {
        (b as Map).remove('su');
      }
      final r = actions.mergeSave(s, j);
      expect(r.error, isNull);
      expect(r.save!.bugs.single.synthUps, 2);
    });

    test('새 세이브는 늘 표식을 적는다', () {
      expect(
        SaveGame.initial(createdAt: t0).toJson()['feat'],
        kSaveFeatureLevel,
      );
    });
  });
}
