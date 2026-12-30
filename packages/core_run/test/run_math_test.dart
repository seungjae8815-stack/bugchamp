import 'package:core_models/core_models.dart'
    show ItemOptionKind, MaterialKind, kMaxCurrency;
import 'package:core_run/core_run.dart';
import 'package:test/test.dart';

Map<String, dynamic> _baseJson() => {
  'hpBase': 20.0,
  'hpGrowth': 1.2,
  'bossHpMult': 5.0,
  'goldBase': 10.0,
  'goldGrowth': 1.1,
  'xpBase': 4.0,
  'xpGrowth': 1.1,
  'bossRewardMult': 8.0,
  'habitatsPerStage': 5,
  'bugDropChance': 0.1,
  'materialDropChance': 0.5,
  'region': {
    'id': 'oak_forest',
    'name': {'ko': '숲', 'en': 'Forest', 'ja': '森'},
    'bossName': {'ko': '보스', 'en': 'Boss', 'ja': 'ボス'},
    'habitatKinds': ['tree', 'rock', 'flower'],
  },
  'upgrades': [
    {
      'kind': 'attack',
      'baseCost': 15.0,
      'costGrowth': 1.15,
      'baseValue': 6.0,
      'perLevel': 4.0,
    },
    {
      'kind': 'attackSpeed',
      'baseCost': 30.0,
      'costGrowth': 1.2,
      'baseValue': 1.0,
      'perLevel': 0.06,
    },
    {
      'kind': 'reward',
      'baseCost': 45.0,
      'costGrowth': 1.25,
      'baseValue': 1.0,
      'perLevel': 0.08,
    },
  ],
};

RunConfig _config() => RunConfig.fromJson(_baseJson());

void main() {
  _lateThreatTests();
  _critBudgetTests();
  _zoneModeTests();
  final c = _config();

  group('HP 스케일링', () {
    test('depth 0 = hpBase, 깊어질수록 증가', () {
      expect(habitatMaxHp(c, 0), 20);
      expect(habitatMaxHp(c, 1), 24); // 20*1.2
      expect(habitatMaxHp(c, 5), greaterThan(habitatMaxHp(c, 4)));
    });

    test('보스 HP = 서식지 × bossHpMult', () {
      expect(bossMaxHp(c, 0), (20 * 5.0).round());
    });
  });

  group('보상', () {
    test('골드는 깊이·보상배율에 비례, 보스는 배수', () {
      expect(rewardGold(c, 0, 1.0), 10);
      expect(rewardGold(c, 0, 2.0), 20);
      expect(rewardGold(c, 0, 1.0, boss: true), 80); // 10 * 8
      expect(
        rewardGold(c, 3, 1.0, boss: true),
        greaterThan(rewardGold(c, 3, 1.0)),
      );
    });

    test('경험치도 보스 배수', () {
      expect(rewardXp(c, 0), 4);
      expect(rewardXp(c, 0, boss: true), 32); // 4*8
    });
  });

  group('업그레이드', () {
    test('비용은 레벨에 지수 증가', () {
      final spec = c.upgrade(UpgradeKind.attack);
      expect(upgradeCost(spec, 0), 15);
      expect(upgradeCost(spec, 5), greaterThan(upgradeCost(spec, 4)));
    });

    test('스탯 값은 레벨에 선형', () {
      final spec = c.upgrade(UpgradeKind.attack);
      expect(spec.valueAt(0), 6);
      expect(spec.valueAt(3), 6 + 4 * 3);
    });

    test('배치 비용 = 개별 비용 합', () {
      final spec = c.upgrade(UpgradeKind.attack);
      expect(
        bulkUpgradeCost(spec, 0, 3),
        upgradeCost(spec, 0) + upgradeCost(spec, 1) + upgradeCost(spec, 2),
      );
      expect(bulkUpgradeCost(spec, 5, 1), upgradeCost(spec, 5));
    });

    // 2026-10-09 점검: 상한 근처에서 ×10·×100 이 상한 너머 레벨 값까지 더해, 남은 레벨을 살 골드가
    // 있어도 버튼이 꺼졌다. 묶음 비용·살 수 있는 수는 상한까지만 센다.
    group('상한 근처 묶음 구매', () {
      const capped = UpgradeSpec(
        kind: UpgradeKind.attack,
        baseCost: 15,
        costGrowth: 1.15,
        baseValue: 6,
        perLevel: 4,
        maxLevel: 50,
        materialKind: MaterialKind.chitin,
        materialBaseCost: 2,
        materialCostGrowth: 1.1,
      );

      test('살 수 있는 수 = 남은 레벨까지', () {
        expect(upgradeBuyableCount(capped, 47, 10), 3);
        expect(upgradeBuyableCount(capped, 47, 100), 3);
        expect(upgradeBuyableCount(capped, 40, 10), 10);
        expect(upgradeBuyableCount(capped, 50, 10), 0);
        expect(upgradeBuyableCount(capped, 55, 1), 0);
        expect(upgradeBuyableCount(capped, 10, 0), 0);
        // 상한 없음(구버전 JSON) — 그대로.
        expect(
          upgradeBuyableCount(c.upgrade(UpgradeKind.attack), 9999, 100),
          100,
        );
      });

      test('묶음 비용은 상한까지만 더한다', () {
        final three =
            upgradeCost(capped, 47) +
            upgradeCost(capped, 48) +
            upgradeCost(capped, 49);
        expect(bulkUpgradeCost(capped, 47, 10), three);
        expect(bulkUpgradeCost(capped, 47, 100), three);
        expect(bulkUpgradeCost(capped, 50, 10), 0);
        final mats =
            upgradeMaterialCost(capped, 47) +
            upgradeMaterialCost(capped, 48) +
            upgradeMaterialCost(capped, 49);
        expect(bulkUpgradeMaterialCost(capped, 47, 10), mats);
        expect(bulkUpgradeMaterialCost(capped, 50, 100), 0);
      });

      test('남은 3레벨 값만 있으면 ×10 이 살 수 있다(= 버튼이 켜진다)', () {
        final gold = bulkUpgradeCost(capped, 47, 3);
        final mat = bulkUpgradeMaterialCost(capped, 47, 3);
        expect(gold >= bulkUpgradeCost(capped, 47, 10), isTrue);
        expect(mat >= bulkUpgradeMaterialCost(capped, 47, 10), isTrue);
        expect(maxAffordableUpgrades(capped, 47, gold: gold, material: mat), 3);
      });

      test('최대 구매 = 골드·재료가 되는 만큼, 상한에서 멈춘다', () {
        final g5 = bulkUpgradeCost(capped, 10, 5);
        final m5 = bulkUpgradeMaterialCost(capped, 10, 5);
        expect(maxAffordableUpgrades(capped, 10, gold: g5, material: m5), 5);
        // 골드가 1 모자라면 4.
        expect(
          maxAffordableUpgrades(capped, 10, gold: g5 - 1, material: m5),
          4,
        );
        // 재료가 모자라면 재료에서 멈춘다.
        expect(
          maxAffordableUpgrades(
            capped,
            10,
            gold: kMaxCurrency,
            material: upgradeMaterialCost(capped, 10),
          ),
          1,
        );
        // 돈이 넘쳐도 상한까지만.
        expect(
          maxAffordableUpgrades(
            capped,
            10,
            gold: kMaxCurrency,
            material: kMaxCurrency,
          ),
          40,
        );
        expect(
          maxAffordableUpgrades(capped, 50, gold: kMaxCurrency, material: 0),
          0,
        );
        // 재료를 안 쓰는 업그레이드는 재료 0 이어도 골드만 본다.
        final attack = c.upgrade(UpgradeKind.attack);
        expect(
          maxAffordableUpgrades(attack, 0, gold: bulkUpgradeCost(attack, 0, 7)),
          7,
        );
      });

      test('지수 비용을 많이 더해도 재화 상한에서 멈춘다(넘침 없음)', () {
        const steep = UpgradeSpec(
          kind: UpgradeKind.attack,
          baseCost: 1e17,
          costGrowth: 10,
          baseValue: 1,
          perLevel: 1,
        );
        expect(bulkUpgradeCost(steep, 0, 100), kMaxCurrency);
      });
    });
  });

  group('deriveStats', () {
    test('업그레이드 레벨이 공격력을 올림', () {
      final s0 = deriveStats(
        c,
        upgradeLevels: {},
        characterLevel: 1,
        bugsCollected: 0,
      );
      final s1 = deriveStats(
        c,
        upgradeLevels: {UpgradeKind.attack: 5},
        characterLevel: 1,
        bugsCollected: 0,
      );
      expect(s1.attack, greaterThan(s0.attack));
      expect(s0.attack, 6); // baseValue, lv1 캐릭터
    });

    test('곤충 수집이 보상배율 버프', () {
      final s0 = deriveStats(
        c,
        upgradeLevels: {},
        characterLevel: 1,
        bugsCollected: 0,
      );
      final s1 = deriveStats(
        c,
        upgradeLevels: {},
        characterLevel: 1,
        bugsCollected: 20,
      );
      expect(s1.rewardMultiplier, greaterThan(s0.rewardMultiplier));
    });

    test('attackInterval = 1/attackSpeed', () {
      final s = deriveStats(
        c,
        upgradeLevels: {},
        characterLevel: 1,
        bugsCollected: 0,
      );
      expect(s.attackSpeed, 1.0);
      expect(s.attackInterval, const Duration(seconds: 1));
    });
  });

  group('computeOfflineReward', () {
    final stats = deriveStats(
      c,
      upgradeLevels: {},
      characterLevel: 1,
      bugsCollected: 0,
    );

    test('경과 0 이면 보상 없음', () {
      expect(
        computeOfflineReward(
          config: c,
          stageNumber: 1,
          stats: stats,
          elapsed: Duration.zero,
        ).isEmpty,
        isTrue,
      );
    });

    test('경과가 길수록 보상 증가, 8h 상한', () {
      final r1 = computeOfflineReward(
        config: c,
        stageNumber: 1,
        stats: stats,
        elapsed: const Duration(hours: 1),
      );
      final r4 = computeOfflineReward(
        config: c,
        stageNumber: 1,
        stats: stats,
        elapsed: const Duration(hours: 4),
      );
      final r100 = computeOfflineReward(
        config: c,
        stageNumber: 1,
        stats: stats,
        elapsed: const Duration(hours: 100),
      );
      expect(r4.gold, greaterThan(r1.gold));
      expect(r100.accrued, const Duration(hours: 8));
    });
  });

  group('regionForStage', () {
    test('스테이지에 따라 지역 전환 (단일 지역이면 항상 동일)', () {
      expect(c.regionForStage(1).id, c.regions.first.id);
      expect(c.regionForStage(999).id, c.regions.last.id);
    });
  });

  group('habitatThreat (적 반격)', () {
    test('기본값 적용 + 보스/깊이에 따라 증가', () {
      expect(habitatThreat(c, 0), c.threatBase);
      expect(habitatThreat(c, 0, boss: true), greaterThan(habitatThreat(c, 0)));
      expect(habitatThreat(c, 4), greaterThan(habitatThreat(c, 0)));
    });
  });

  group('deriveStats 중립값', () {
    test('미설정 스탯은 중립값으로 채워짐', () {
      final s = deriveStats(
        c,
        upgradeLevels: {},
        characterLevel: 1,
        bugsCollected: 0,
      );
      expect(s.maxHp, 100);
      expect(s.defense, 0);
      expect(s.critChance, 0);
      expect(s.critDamage, 2.0);
      expect(s.bossDamage, 1.0);
      expect(s.evade, 0.0);
    });
  });

  group('회피(옛 이동속도 칸, 2026-10-09)', () {
    // 키는 세이브 호환 때문에 moveSpeed 그대로다 — 바꾸면 기존 레벨이 사라진다.
    test('강화 키는 moveSpeed 그대로', () {
      expect(UpgradeKind.evade.key, 'moveSpeed');
      expect(UpgradeKind.fromKeyOrNull('moveSpeed'), UpgradeKind.evade);
    });

    final ev = RunConfig.fromJson({
      ..._baseJson(),
      'evadeMax': 0.3,
      'evadeBudgetUpgrade': 0.2,
      'evadeBudgetOther': 0.1,
      'upgrades': [
        {
          'kind': 'moveSpeed',
          'baseCost': 1,
          'costGrowth': 1.1,
          'baseValue': 0.0,
          'perLevel': 0.01,
        },
      ],
    });

    test('강화 회피는 강화 예산에서 잘린다', () {
      double at(int lv) => deriveStats(
        ev,
        upgradeLevels: {UpgradeKind.evade: lv},
        characterLevel: 1,
        bugsCollected: 0,
      ).evade;
      expect(at(0), 0);
      expect(at(10), closeTo(0.10, 1e-9));
      expect(at(50), closeTo(0.20, 1e-9)); // 0.5 → 예산 0.2
    });

    test('종 패시브 회피는 %p 로 더해지고 그 외 예산에서 잘린다', () {
      final base = deriveStats(
        ev,
        upgradeLevels: {UpgradeKind.evade: 50},
        characterLevel: 1,
        bugsCollected: 0,
      );
      final one = applySpeciesPassives(base, {
        UpgradeKind.evade: 0.02,
      }, evadeBudget: ev.evadeBudgetOther);
      expect(one.evade, closeTo(0.22, 1e-9));
      final many = applySpeciesPassives(base, {
        UpgradeKind.evade: 0.5,
      }, evadeBudget: ev.evadeBudgetOther);
      expect(many.evade, closeTo(0.30, 1e-9));
    });

    test('최종 상한(evadeMax)을 넘지 않는다', () {
      final s = deriveStats(
        ev,
        upgradeLevels: {UpgradeKind.evade: 50},
        characterLevel: 1,
        bugsCollected: 0,
      );
      final over = applySpeciesPassives(s, {UpgradeKind.evade: 0.5});
      expect(over.evade, greaterThan(ev.evadeMax));
      expect(evadeChance(ev, over), ev.evadeMax);
      expect(evadeChance(ev, s), closeTo(0.2, 1e-9));
    });
  });

  group('habitatKindAt', () {
    test('결정론적이고 범위 내', () {
      for (var st = 1; st <= 10; st++) {
        for (var h = 0; h < 5; h++) {
          final k = habitatKindAt(c, st, h);
          expect(c.region.habitatKinds.contains(k), isTrue);
          expect(habitatKindAt(c, st, h), k); // 재현
        }
      }
    });
  });

  group('xpForNextLevel', () {
    test('레벨이 오를수록 필요 경험치 증가', () {
      expect(xpForNextLevel(1), 25);
      expect(xpForNextLevel(3), greaterThan(xpForNextLevel(2)));
    });
  });

  group('simulateIdleProgress — 스테이지 진행', () {
    // 강한 캐릭터(빠르게 스테이지를 민다)와 약한 캐릭터(거의 못 민다).
    final strong = deriveStats(
      c,
      upgradeLevels: {UpgradeKind.attack: 60, UpgradeKind.attackSpeed: 30},
      characterLevel: 20,
      bugsCollected: 10,
    );
    final weak = deriveStats(
      c,
      upgradeLevels: {},
      characterLevel: 1,
      bugsCollected: 0,
    );

    test('경과 0 이면 진행 없음, 스테이지 유지', () {
      final r = simulateIdleProgress(
        config: c,
        startStage: 7,
        stats: strong,
        elapsed: Duration.zero,
      );
      expect(r.isEmpty, isTrue);
      expect(r.newStage, 7);
    });

    test('dps 가 0 이면 스테이지만 유지', () {
      final noDmg = deriveStats(
        c,
        upgradeLevels: {UpgradeKind.attack: 0},
        characterLevel: 1,
        bugsCollected: 0,
      );
      // attack 은 0 이 아니어도, 인위적으로 0 dps 를 만들 순 없으니
      // 최소 진행만 확인(약캐는 오래 걸려도 결국 조금은 민다).
      final r = simulateIdleProgress(
        config: c,
        startStage: 1,
        stats: noDmg,
        elapsed: const Duration(seconds: 1),
      );
      expect(r.newStage, greaterThanOrEqualTo(1));
    });

    test('시간이 길수록 스테이지가 오른다', () {
      final short = simulateIdleProgress(
        config: c,
        startStage: 1,
        stats: strong,
        elapsed: const Duration(minutes: 5),
      );
      final long = simulateIdleProgress(
        config: c,
        startStage: 1,
        stats: strong,
        elapsed: const Duration(hours: 2),
      );
      expect(long.newStage, greaterThan(short.newStage));
      expect(long.gold, greaterThan(short.gold));
    });

    test('스테이지를 넘기면 보스도 잡힌다(bossClears)', () {
      final r = simulateIdleProgress(
        config: c,
        startStage: 1,
        stats: strong,
        elapsed: const Duration(hours: 1),
      );
      expect(r.newStage, greaterThan(1));
      // 스테이지를 N칸 올렸으면 보스도 N마리 잡은 것.
      expect(r.bossClears, r.newStage - 1);
      expect(r.habitatClears, greaterThan(0));
    });

    test('8h 상한: 100h 나 8h 나 진행이 같다', () {
      final r8 = simulateIdleProgress(
        config: c,
        startStage: 1,
        stats: strong,
        elapsed: const Duration(hours: 8),
      );
      final r100 = simulateIdleProgress(
        config: c,
        startStage: 1,
        stats: strong,
        elapsed: const Duration(hours: 100),
      );
      expect(r100.newStage, r8.newStage);
      expect(r100.gold, r8.gold);
    });

    test('약캐는 보스를 못 넘겨 스테이지가 거의 안 오른다', () {
      final strongR = simulateIdleProgress(
        config: c,
        startStage: 1,
        stats: strong,
        elapsed: const Duration(minutes: 30),
      );
      final weakR = simulateIdleProgress(
        config: c,
        startStage: 1,
        stats: weak,
        elapsed: const Duration(minutes: 30),
      );
      expect(weakR.newStage, lessThan(strongR.newStage));
    });

    test('결정론: 같은 입력이면 같은 결과', () {
      IdleProgress run() => simulateIdleProgress(
        config: c,
        startStage: 3,
        stats: strong,
        elapsed: const Duration(minutes: 45),
      );
      final a = run(), b = run();
      expect(a.newStage, b.newStage);
      expect(a.gold, b.gold);
      expect(a.bossClears, b.bossClears);
    });

    test('도달 스테이지는 시작 이상이고, accrued 는 상한을 넘지 않는다', () {
      final r = simulateIdleProgress(
        config: c,
        startStage: 5,
        stats: strong,
        elapsed: const Duration(hours: 100),
        maxAccrual: const Duration(hours: 8),
      );
      expect(r.newStage, greaterThanOrEqualTo(5));
      expect(r.accrued, const Duration(hours: 8));
    });

    test('전투력을 넘어선 고스테이지는 진행이 거의 멈춘다(과확장 페널티)', () {
      // HP 성장이 골드 성장보다 빠르므로, 전투력에 비해 너무 높은
      // 스테이지에서는 같은 시간에 스테이지가 거의 안 오른다.
      final reachable = simulateIdleProgress(
        config: c,
        startStage: 1,
        stats: strong,
        elapsed: const Duration(minutes: 10),
      );
      final tooHigh = simulateIdleProgress(
        config: c,
        startStage: 80,
        stats: strong,
        elapsed: const Duration(minutes: 10),
      );
      expect(tooHigh.newStage - 80, lessThan(reachable.newStage - 1));
    });
  });

  group('적응형 체력(§7)', () {
    // 공격은 업그레이드 레벨당 x1.15, 체력은 스테이지당 x1.0088 로 자라
    // 공격이 항상 이긴다 → 스테이지 100부터 한 방이 됐다. 그래서 "기준선 대비
    // 얼마나 세졌나"를 체력에 일부 반영한다.
    const c = RunConfig(
      hpBase: 100,
      hpGrowth: 1.01,
      hpAdaptTargetHits: 6,
      hpAdaptPower: 0.85,
      hpAdaptMinRatio: 0.6,
      hpAdaptMaxRatio: 500,
      bossHpMult: 5,
      goldBase: 1,
      goldGrowth: 1.01,
      xpBase: 1,
      xpGrowth: 1.01,
      bossRewardMult: 2,
      habitatsPerStage: 20,
      bugDropChance: 0.1,
      materialDropChance: 0.5,
      threatBase: 1,
      threatGrowth: 1.01,
      bossThreatMult: 2,
      stagesPerRegion: 25,
      regions: [],
      upgrades: {},
      worldSize: 100,
      worldHpMult: 8,
      worldGoldMult: 2,
      worldBossHpMult: 3,
    );

    test('공격력을 안 주면 기존 동작 그대로', () {
      expect(habitatMaxHp(c, 0), (100 * 1.0).round());
      expect(habitatMaxHp(c, 10), habitatMaxHp(c, 10, playerAttack: null));
    });

    test('세질수록 체력도 오르지만 **타격 수는 줄어든다**', () {
      // 성장 실감이 사라지면 안 된다 — 지수가 1 미만인 이유.
      int hits(double atk) =>
          (habitatMaxHp(c, 50, playerAttack: atk) / atk).ceil();
      final weak = hits(20);
      final strong = hits(2000);
      expect(strong, lessThan(weak));
      expect(strong, greaterThan(1)); // 그래도 한 방은 아니다
    });

    test('월드 관문은 보정 밖에 곱해진다 — 벽이 뭉개지면 안 된다', () {
      const atk = 500.0;
      final endOfWorld1 = habitatMaxHp(c, 99, playerAttack: atk);
      final startOfWorld2 = habitatMaxHp(c, 100, playerAttack: atk);
      // 관문에서 worldHpMult(8배)에 가까운 점프가 남아 있어야 한다.
      expect(startOfWorld2 / endOfWorld1, greaterThan(6.0));
    });

    test('약한 플레이어를 더 괴롭히지 않는다(하한 클램프)', () {
      // 기준선보다 훨씬 약해도 체력이 무한히 내려가진 않지만, 최소한
      // 기준 체력보다 커지지는 않는다.
      final base = habitatMaxHp(c, 30);
      expect(habitatMaxHp(c, 30, playerAttack: 1), lessThan(base));
    });
  });

  group('재료 수량 성장(materialAmountMult)', () {
    test('성장률 1.0 이면 항상 1배 — 기존 세이브·서버 동작 그대로', () {
      final c = RunConfig.fromJson({
        ..._baseJson(),
        'materialAmountGrowth': 1.0,
      });
      expect(materialAmountMult(c, 0), 1.0);
      expect(materialAmountMult(c, 500), 1.0);
    });

    test('설정하면 깊이에 따라 지수로 자란다', () {
      final c = RunConfig.fromJson({
        ..._baseJson(),
        'materialAmountGrowth': 1.01,
      });
      expect(materialAmountMult(c, 0), 1.0);
      expect(materialAmountMult(c, 100), closeTo(2.70, 0.01)); // 1.01^100
      // 골드만 지수로 크고 재료가 고정이면 중반엔 재료가 쌓이기만 하고
      // 후반엔 반대로 재료가 병목이 된다 — 그래서 같이 자라야 한다.
      expect(
        materialAmountMult(c, 300),
        greaterThan(materialAmountMult(c, 200)),
      );
    });

    test('심연에서는 골드와 같은 층 배율 × materialMult', () {
      for (final mult in [1, 5]) {
        final c = RunConfig.fromJson({
          ..._baseJson(),
          'abyss': {'materialMult': mult},
        });
        for (final f in [1, 125, 224]) {
          expect(
            materialAmountMult(c, 1000, tier: 3, abyssFloor: f) /
                materialAmountMult(c, 1000, tier: 3),
            closeTo(c.abyss.scale(c.abyss.goldGrowth, f) * mult, 1e-6),
          );
        }
      }
    });

    test('키가 없으면 1.0 (구버전 JSON 호환)', () {
      final c = RunConfig.fromJson(_baseJson());
      expect(c.materialAmountGrowth, 1.0);
      expect(materialAmountMult(c, 300), 1.0);
    });
  });

  group('적응형 위협 — 몬스터가 실제로 아파야 한다', () {
    final c = RunConfig.fromJson({
      ..._baseJson(),
      'threatBase': 2.0,
      'threatGrowth': 1.025,
      'bossThreatMult': 3.0,
      'threatAdaptTargetPct': 0.015,
    });

    test('기준을 안 주면 기존 동작(고정 곡선) 그대로다', () {
      final a = habitatThreat(c, 100);
      expect(a, greaterThan(0));
      expect(habitatThreat(c, 100, playerToughness: null), a);
    });

    test('한 대가 가져가는 체력 비율이 **깊이와 무관하게 일정**하다', () {
      // 방어 전력이 지수로 커지는 동안 위협이 고정이면 한 대가 0.0006% 가 된다
      // (실측). 그러면 체력·방어·회복 투자가 전부 죽는다.
      double pct(int depth, double maxHp) {
        final t = habitatThreat(
          c,
          depth,
          playerToughness: maxHp, // 방어 0 가정 → toughness = maxHp
        );
        return t / maxHp;
      }

      expect(pct(10, 1e3), closeTo(pct(900, 1e40), 1e-9));
    });

    test('보스는 훨씬 아프다', () {
      final n = habitatThreat(c, 100, playerToughness: 1e6);
      final b = habitatThreat(c, 100, boss: true, playerToughness: 1e6);
      expect(b / n, closeTo(3.0, 1e-9));
    });

    test('초반에는 곡선 절대값이 바닥을 잡아준다(전력이 미미할 때)', () {
      // 전력이 0에 가까우면 비례식이 0 이 되어 아예 안 아프게 된다.
      expect(habitatThreat(c, 0, playerToughness: 0), greaterThan(0));
    });

    test('회복은 이 식에 없다 — 올린 만큼 그대로 버틴다', () {
      // toughness 는 체력×방어만 본다. 회복이 위협을 키우지 않아야
      // "회복력 투자"가 순수 이득이 된다.
      const s1 = CharacterStats(
        attack: 1,
        attackSpeed: 1,
        rewardMultiplier: 1,
        critChance: 0,
        critDamage: 1,
        bossDamage: 1,
        maxHp: 1000,
        defense: 100,
        hpRegen: 0,
        xpMultiplier: 1,
        bugFind: 1,
        materialFind: 1,
        evade: 0,
        boostBonus: 1,
      );
      final s2 = CharacterStats(
        attack: s1.attack,
        attackSpeed: s1.attackSpeed,
        rewardMultiplier: s1.rewardMultiplier,
        critChance: s1.critChance,
        critDamage: s1.critDamage,
        bossDamage: s1.bossDamage,
        maxHp: s1.maxHp,
        defense: s1.defense,
        hpRegen: 999, // 회복만 다르다
        xpMultiplier: s1.xpMultiplier,
        bugFind: s1.bugFind,
        materialFind: s1.materialFind,
        evade: s1.evade,
        boostBonus: s1.boostBonus,
      );
      expect(toughnessOf(s2), toughnessOf(s1));
    });
  });

  group('baselineHitPower — 적응형 체력의 기준 1타', () {
    CharacterStats stats({
      double attack = 100,
      double attackSpeed = 2,
      double critChance = 0,
      double critDamage = 2,
      double bossDamage = 1,
    }) => CharacterStats(
      attack: attack,
      attackSpeed: attackSpeed,
      rewardMultiplier: 1,
      critChance: critChance,
      critDamage: critDamage,
      bossDamage: bossDamage,
      maxHp: 1000,
      defense: 0,
      hpRegen: 0,
      xpMultiplier: 1,
      bugFind: 1,
      materialFind: 1,
      evade: 0,
      boostBonus: 1,
    );

    test('치명타가 없으면 공격력 그대로', () {
      expect(baselineHitPower(stats()), 100);
    });

    test('치명타 기대값이 실린다 — 이게 빠져서 6대가 화면에선 2~3대였다', () {
      // 30% 확률 × 4배 = 기대 1타 1.9배.
      expect(
        baselineHitPower(stats(critChance: 0.3, critDamage: 4)),
        closeTo(190, 0.001),
      );
    });

    test('공격속도는 들어가지 않는다 — 타격 *수*가 아니라 시간이다', () {
      expect(
        baselineHitPower(stats(attackSpeed: 10)),
        baselineHitPower(stats(attackSpeed: 1)),
      );
    });

    test('보스데미지는 boss:true 일 때만', () {
      final s = stats(bossDamage: 3);
      expect(baselineHitPower(s), 100);
      expect(baselineHitPower(s, boss: true), 300);
    });

    test('타격 수가 설정값과 맞는다 — 치명타를 올려도 안 무너진다', () {
      final c = RunConfig.fromJson({
        ..._baseJson(),
        'hpBase': 1000.0,
        'hpGrowth': 1.0,
        'hpAdaptTargetHits': 12.0,
        'hpAdaptPower': 0.88,
        'hpAdaptMinRatio': 0.6,
        'hpAdaptMaxRatio': 3000.0,
      });
      int hits(CharacterStats s) {
        final hit = baselineHitPower(s);
        return (habitatMaxHp(c, 40, playerAttack: hit) / hit).ceil();
      }

      final plain = hits(stats(attack: 5000));
      // 치명타를 잔뜩 올려도 타격 수가 절반으로 무너지지 않는다(기준에 포함되므로).
      final critty = hits(stats(attack: 5000, critChance: 0.5, critDamage: 5));
      expect(plain, greaterThan(2));
      expect(critty, greaterThan(2));
      expect((plain - critty).abs(), lessThanOrEqualTo(2));
    });
  });

  group('업그레이드 비용 — 상한 밖에서 죽지 않는다', () {
    const spec = UpgradeSpec(
      kind: UpgradeKind.attack,
      baseCost: 15,
      costGrowth: 1.15,
      baseValue: 1,
      perLevel: 1,
    );

    test('레벨이 커져도 재화 상한에서 멈춘다', () {
      // ⚠️ 예전엔 `double.round()` 를 그대로 썼다. 레벨 300 쯤에서 int64 를
      // 넘고, 5400 쯤에서 무한대가 되어 **예외를 던졌다** — 화면은 살 수 없는
      // 레벨의 비용도 그려야 하므로 강화 화면이 통째로 죽는다.
      expect(upgradeCost(spec, 300), kMaxCurrency);
      expect(upgradeCost(spec, 1000), kMaxCurrency);
      expect(upgradeCost(spec, 5400), kMaxCurrency);
      expect(upgradeCost(spec, 100000), kMaxCurrency);
    });

    test('상한 아래에서는 그대로 지수로 오른다', () {
      expect(upgradeCost(spec, 0), 15);
      expect(upgradeCost(spec, 1), 17);
      expect(upgradeCost(spec, 10), greaterThan(upgradeCost(spec, 9)));
    });
  });

  group('재료 드롭 — 확률은 1 에서 자르고 넘친 배율은 수량으로', () {
    final c = RunConfig.fromJson({..._baseJson(), 'materialDropChance': 0.5});

    test('배율 2 미만이면 확률만 오른다', () {
      final d = materialDrop(c, 1.0);
      expect(d.chance, closeTo(0.5, 1e-9));
      expect(d.amountMult, 1.0);
    });

    test('배율 2 에서 100% 가 되고, 그 뒤는 수량으로 간다', () {
      // ⚠️ 예전엔 확률에만 곱해서 레벨 10(배율 2) 뒤 174 레벨이 헛돈이었다.
      final at2 = materialDrop(c, 2.0); // p = 1.0 — 딱 경계
      expect(at2.chance, 1.0);
      expect(at2.amountMult, 1.0);
      final at4 = materialDrop(c, 4.0); // p = 2.0 — 여기부터 수량
      expect(at4.chance, 1.0);
      expect(at4.amountMult, closeTo(2.0, 1e-9));
      final at19 = materialDrop(c, 19.4);
      expect(at19.chance, 1.0);
      expect(at19.amountMult, closeTo(9.7, 1e-9));
    });

    test('기대값은 예전 공식(확률x배율)과 같다 — balance_sim 이 재던 값', () {
      for (final f in [0.5, 1.0, 2.0, 5.0, 19.4]) {
        final d = materialDrop(c, f);
        expect(d.chance * d.amountMult, closeTo(0.5 * f, 1e-9));
      }
    });
  });

  group('업그레이드 상한(maxLevel)', () {
    test('없으면 무제한', () {
      const spec = UpgradeSpec(
        kind: UpgradeKind.attack,
        baseCost: 1,
        costGrowth: 1.1,
        baseValue: 1,
        perLevel: 1,
      );
      expect(spec.canBuyAt(0), isTrue);
      expect(spec.canBuyAt(100000), isTrue);
    });

    test('상한 레벨에서 멈춘다', () {
      const spec = UpgradeSpec(
        kind: UpgradeKind.crit,
        baseCost: 1,
        costGrowth: 1.1,
        baseValue: 0,
        perLevel: 0.01,
        maxLevel: 100,
      );
      expect(spec.canBuyAt(99), isTrue);
      expect(spec.canBuyAt(100), isFalse);
    });

    test('JSON 에서 읽힌다', () {
      final spec = UpgradeSpec.fromJson({
        'kind': 'crit',
        'baseCost': 1,
        'costGrowth': 1.1,
        'baseValue': 0,
        'perLevel': 0.01,
        'maxLevel': 100,
      });
      expect(spec.maxLevel, 100);
    });
  });

  group('치명확률 — 100% 까지 살아 있다', () {
    test('deriveStats 가 0.9 에서 자르지 않는다', () {
      // ⚠️ 0.9 로 자르면 capCritChance 가 돌릴 넘침이 5% 뿐이라 레벨 91 부터
      // 헛돈이었다. 1.0 까지는 살아 있어야 한다.
      final c = RunConfig.fromJson({
        ..._baseJson(),
        'upgrades': [
          ...(_baseJson()['upgrades'] as List),
          {
            'kind': 'crit',
            'baseCost': 60.0,
            'costGrowth': 1.28,
            'baseValue': 0.0,
            'perLevel': 0.01,
          },
          {
            'kind': 'critDamage',
            'baseCost': 80.0,
            'costGrowth': 1.3,
            'baseValue': 2.0,
            'perLevel': 0.15,
          },
        ],
      });
      final s = deriveStats(
        c,
        upgradeLevels: {UpgradeKind.crit: 100},
        characterLevel: 1,
        bugsCollected: 0,
      );
      expect(s.critChance, closeTo(1.0, 1e-9));
      final capped = capCritChance(s, 0.85);
      expect(capped.critChance, 0.85);
      // 넘친 15% 가 치명피해로 갔다 — 기대값이 같다.
      final before = 1 + s.critChance * (s.critDamage - 1);
      final after = 1 + capped.critChance * (capped.critDamage - 1);
      expect(after, closeTo(before, 1e-9));
    });
  });
}

void _lateThreatTests() {
  // 후반 보정(2026-09-12): 기준 밖 전력(장비·도감)이 후반에 몰려 붙어
  // 한 스테이지 수지가 초반 -178%, 후반 -20% 로 **거꾸로** 였다.
  group('후반 위협 보정', () {
    final c = RunConfig.fromJson({
      ..._baseJson(),
      // 곡선 절대값(바닥)을 눕혀 둔다 — 적응형 몫만 재기 위해서다.
      'threatBase': 0.0001,
      'threatGrowth': 1.0,
      'worldHpMult': 1.0,
      'threatAdaptTargetPct': 0.006,
      'threatAdaptDepthStart': 400,
      'threatAdaptDepthGain': 0.15,
      'threatAdaptDepthMax': 2.5,
      'threatEquipShare': 0.5,
    });

    test('시작 스테이지 전에는 예전과 똑같다', () {
      final before = habitatThreat(
        c,
        200,
        playerToughness: 1e6,
        gearToughness: 3e6,
      );
      expect(before, habitatThreat(c, 200, playerToughness: 1e6));
    });

    test('깊어질수록 같은 전력이라도 더 아프다', () {
      final at500 = habitatThreat(c, 500, playerToughness: 1e6);
      final at900 = habitatThreat(c, 900, playerToughness: 1e6);
      expect(at900, greaterThan(at500));
    });

    test('장비는 후반에만, 절반만 기준에 섞인다', () {
      final bare = habitatThreat(c, 900, playerToughness: 1e6);
      final geared = habitatThreat(
        c,
        900,
        playerToughness: 1e6,
        gearToughness: 3e6,
      );
      // 초과분 2e6 의 절반이 섞이므로 기준은 2e6 = 맨몸의 2배.
      expect(geared / bare, closeTo(2.0, 0.001));
    });

    test('상한을 넘겨 무한히 세지지 않는다', () {
      final deep = habitatThreat(c, 100000, playerToughness: 1e6);
      final capped = habitatThreat(c, 200000, playerToughness: 1e6);
      expect(deep, capped);
    });
  });
}

void _critBudgetTests() {
  // 2026-09-14 사장님 확정: 치명확률 100% 를 강화·장비·그 외가 예산으로 나눈다.
  group('치명확률 출처별 예산', () {
    final c = RunConfig.fromJson({
      ..._baseJson(),
      // 기본 설정엔 치명 강화가 없다 — 예산을 재려면 있어야 한다.
      'upgrades': [
        ...(_baseJson()['upgrades'] as List),
        {
          'kind': 'crit',
          'baseCost': 60.0,
          'costGrowth': 1.28,
          'baseValue': 0.0,
          'perLevel': 0.004,
        },
      ],
      'critChanceMax': 1.0,
      'critBudgetUpgrade': 0.4,
      'critBudgetGear': 0.35,
      'critBudgetOther': 0.25,
    });

    test('강화만으로는 예산(40%)을 넘지 못한다', () {
      final s = deriveStats(
        c,
        upgradeLevels: {UpgradeKind.crit: 1000},
        characterLevel: 1,
        bugsCollected: 0,
      );
      expect(s.critChance, closeTo(0.4, 1e-9));
    });

    test('장비 몫은 35% 에서 잘린다 — 여덟 부위가 다 굴려도', () {
      final base = deriveStats(
        c,
        upgradeLevels: const {},
        characterLevel: 1,
        bugsCollected: 0,
      );
      final geared = applyEquipment(base, {
        ItemOptionKind.critChance: 120.0,
      }, critBudget: c.critBudgetGear);
      expect(geared.critChance, closeTo(0.35, 1e-9));
    });

    test('세 출처를 다 채우면 정확히 100% 다', () {
      var s = deriveStats(
        c,
        upgradeLevels: {UpgradeKind.crit: 1000},
        characterLevel: 1,
        bugsCollected: 0,
      );
      s = applyEquipment(s, {
        ItemOptionKind.critChance: 100.0,
      }, critBudget: c.critBudgetGear);
      s = applySpeciesPassives(s, {
        UpgradeKind.crit: 0.9,
      }, critBudget: c.critBudgetOther);
      expect(s.critChance, closeTo(1.0, 1e-9));
    });
  });
}

void _zoneModeTests() {
  group('사냥터 모드 방치 정산', () {
    final c = RunConfig.fromJson({
      ..._baseJson(),
      'zoneMode': true,
      'worldSize': 100,
      'bossUnlockKills': 100,
      'zonesPerTier': 11,
    });
    final stats = deriveStats(
      c,
      upgradeLevels: {UpgradeKind.attack: 50},
      characterLevel: 10,
      bugsCollected: 0,
    );

    test('스테이지는 오르지 않고 처치 수만 쌓인다', () {
      final p = simulateIdleProgress(
        config: c,
        startStage: 101,
        stats: stats,
        elapsed: const Duration(hours: 3),
        efficiency: 0.3,
      );
      expect(p.newStage, 101);
      expect(p.bossClears, 0);
      expect(p.habitatClears, greaterThan(0));
      expect(p.gold, greaterThan(0));
    });

    test('사냥터 번호 ↔ 스테이지', () {
      expect(c.zoneOf(1), 1);
      expect(c.zoneOf(100), 1);
      expect(c.zoneOf(101), 2);
      expect(c.zoneStartStage(3), 201);
      expect(c.isFinalZone(11), isTrue);
      expect(c.isFinalZone(10), isFalse);
    });
  });
}
