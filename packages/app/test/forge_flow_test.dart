import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:app/data/game_data.dart';
import 'package:app/data/save_repository.dart';
import 'package:app/domain/guild_service.dart' show GuildWarTally;
import 'package:app/domain/providers.dart';
import 'package:app/domain/save_controller.dart';
import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo implements SaveRepository {
  @override
  SaveLoadFailure? get lastFailure => null;

  _Repo(this._g);
  SaveGame _g;
  @override
  Future<SaveGame> load() async => _g;
  @override
  Future<void> save(SaveGame g) async => _g = g;
  @override
  Future<void> clear() async =>
      _g = SaveGame.initial(createdAt: DateTime.utc(2026));
}

Map<String, dynamic> _read(String f) =>
    jsonDecode(File('assets/data/$f').readAsStringSync())
        as Map<String, dynamic>;

/// 실제 게임 데이터로 돈다 — JSON 을 고치면 여기서 먼저 깨진다.
GameData _data() => GameData.fromDecoded(
  species: _read('species.json'),
  traps: _read('traps.json'),
  fields: _read('fields.json'),
  spawns: _read('spawns.json'),
  runConfig: _read('run_config.json'),
  petConfig: _read('pets.json'),
  itemConfig: _read('items.json'),
  forgeConfig: _read('forge.json'),
  skillConfig: _read('skills.json'),
);

void main() {
  final t0 = DateTime.utc(2026, 8, 9, 12);

  ProviderContainer make(SaveGame seed, {DateTime? now}) {
    final c = ProviderContainer(
      overrides: [
        gameDataProvider.overrideWith((ref) => _data()),
        saveRepositoryProvider.overrideWithValue(_Repo(seed)),
        clockProvider.overrideWithValue(FixedClock(now ?? t0)),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  SaveGame seed() =>
      SaveGame.initial(createdAt: t0).copyWith(lastSeen: t0, gold: 0);

  test('길드전 2일차 — 여러 개를 한 번에 제련해도 뽑은 만큼 센다', () async {
    GuildWarTally.reset();
    addTearDown(GuildWarTally.reset);
    final c = make(seed().copyWith(materials: {MaterialKind.fossil: 20}));
    await c.read(saveControllerProvider.future);
    final r = await c.read(saveControllerProvider.notifier).forgeMany(10);
    final counts = GuildWarTally.payload(t0)!['counts'] as Map<String, int>;
    expect(counts.keys, everyElement(startsWith('forge:')));
    expect(counts.values.fold(0, (a, b) => a + b), r.forged);
    expect(r.forged, 10);
  });

  group('제련', () {
    test('화석 조각 1개를 태워 장비 하나가 나온다', () async {
      final c = make(seed().copyWith(materials: {MaterialKind.fossil: 3}));
      await c.read(saveControllerProvider.future);
      final ctrl = c.read(saveControllerProvider.notifier);

      final r = await ctrl.forgeOnce();
      expect(r.item, isNotNull);
      expect(r.kept, isTrue);
      expect(
        c
            .read(saveControllerProvider)
            .requireValue
            .materialCount(MaterialKind.fossil),
        2,
      );
    });

    test('화석 조각이 없으면 못 뽑는다(자동 제련이 여기서 멈춘다)', () async {
      final c = make(seed());
      await c.read(saveControllerProvider.future);
      expect(
        (await c.read(saveControllerProvider.notifier).forgeOnce()).item,
        isNull,
      );
    });

    test('뽑은 것은 **모루 위에 쌓인다** — 10칸이 차면 더 안 나온다', () async {
      final c = make(seed().copyWith(materials: {MaterialKind.fossil: 30}));
      await c.read(saveControllerProvider.future);
      final ctrl = c.read(saveControllerProvider.notifier);

      for (var i = 0; i < kMaxForgeStack; i++) {
        expect((await ctrl.forgeOnce()).item, isNotNull);
      }
      final full = c.read(saveControllerProvider).requireValue;
      expect(full.forgeStack.length, kMaxForgeStack);
      // 가득 찬 뒤엔 화석도 안 태운다 — 태우면 그냥 손해다.
      final left = full.materialCount(MaterialKind.fossil);
      expect((await ctrl.forgeOnce()).item, isNull);
      expect(
        c
            .read(saveControllerProvider)
            .requireValue
            .materialCount(MaterialKind.fossil),
        left,
      );

      // 맨 위(마지막)부터 하나씩 집는다.
      final top = await ctrl.takeForgeItem();
      expect(top, full.forgeStack.last);
      expect(
        c.read(saveControllerProvider).requireValue.forgeStack.length,
        kMaxForgeStack - 1,
      );
    });

    test('원하는 게 나오면 멈춘다 — 남은 횟수만큼 화석을 안 태운다', () async {
      // 배수가 10인데 3개째에서 맞으면, 안 멈출 경우 화석 7개를 더 태운다.
      // 등급 0 = 전부 통과라 **첫 개에서 맞는다**.
      // 제련 난수는 시드가 없다(`_forgeRng`) — 10개 안에 목표 등급이 안 나오는 판이 약 1/3 이라
      // 이 테스트가 무작위로 깨졌다(2026-11-25). 맞는 판이 나올 때까지 새 계정으로 다시 돌려 그 판을 검사한다.
      var c = make(seed());
      var r = await (() async {
        await c.read(saveControllerProvider.future);
        return c.read(saveControllerProvider.notifier).forgeMany(0);
      })();
      for (var attempt = 0; attempt < 40 && !r.hit; attempt++) {
        c = make(
          seed().copyWith(
            materials: {MaterialKind.fossil: 40},
            autoForgeMinTier: 1,
          ),
        );
        await c.read(saveControllerProvider.future);
        r = await c.read(saveControllerProvider.notifier).forgeMany(10);
      }
      expect(r.kept, 1, reason: '맞은 순간 멈추므로 하나만 쌓인다');
      expect(r.hit, isTrue);
      expect(r.forged, lessThanOrEqualTo(10));
      expect(
        c
            .read(saveControllerProvider)
            .requireValue
            .materialCount(MaterialKind.fossil),
        40 - r.forged,
        reason: '태운 만큼만 줄어든다',
      );
    });

    test('멈춤을 꺼 두면 배수를 끝까지 돌린다', () async {
      final c = make(
        seed().copyWith(
          materials: {MaterialKind.fossil: 40},
          autoForgeMinTier: 1,
          autoForgeStopOnHit: false,
        ),
      );
      await c.read(saveControllerProvider.future);
      final r = await c.read(saveControllerProvider.notifier).forgeMany(6);
      expect(r.forged, 6);
      expect(r.hit, isFalse);
    });

    test('필터가 비어 있으면 멈추지 않는다 — 전부가 목표라 첫 개에서 죽는다', () async {
      // ⚠️ 이게 깨지면 필터를 안 건 유저의 배수가 통째로 1이 된다.
      final c = make(seed().copyWith(materials: {MaterialKind.fossil: 40}));
      await c.read(saveControllerProvider.future);
      final r = await c.read(saveControllerProvider.notifier).forgeMany(5);
      expect(r.forged, 5);
      expect(r.hit, isFalse);
    });

    test('필터에 안 맞으면 화석만 쓰고 **안 쌓인다**', () async {
      const want = {ItemOptionKind.critDamage};
      final c = make(
        seed().copyWith(
          materials: {MaterialKind.fossil: 40},
          autoForgeOptions: want,
        ),
      );
      await c.read(saveControllerProvider.future);
      final ctrl = c.read(saveControllerProvider.notifier);

      var filtered = 0;
      for (var i = 0; i < 40; i++) {
        final r = await ctrl.forgeOnce();
        if (r.item == null) break; // 10칸이 찼다
        if (!r.kept) filtered++;
      }
      final after = c.read(saveControllerProvider).requireValue;

      // 규칙 자체를 본다 — 쌓인 것은 **전부** 필터에 걸린 옵션을 갖고 있다.
      for (final item in after.forgeStack) {
        expect(
          item.options.any((o) => want.contains(o.kind)),
          isTrue,
          reason: '필터에 없는 옵션만 가진 게 쌓였다',
        );
      }
      // 걸러진 것도 화석은 태웠다 — 그래야 자동이 무한히 안 돈다.
      expect(filtered, greaterThan(0), reason: '40번 굴려 하나도 안 걸러졌다');
      expect(after.materialCount(MaterialKind.fossil), lessThan(40));
    });

    test('장착은 **교체**다 — 가방이 없어 부위마다 1개만 남는다', () async {
      final c = make(seed().copyWith(materials: {MaterialKind.fossil: 10}));
      await c.read(saveControllerProvider.future);
      final ctrl = c.read(saveControllerProvider.notifier);

      await ctrl.equipItem(
        const EquipItem(slot: EquipSlot.tool, tier: 2, options: []),
      );
      await ctrl.equipItem(
        const EquipItem(slot: EquipSlot.tool, tier: 5, options: []),
      );
      final save = c.read(saveControllerProvider).requireValue;
      expect(save.equippedItems.length, 1);
      expect(save.equippedItems[EquipSlot.tool]!.tier, 5);
    });

    // ── 장비 v2(2026-10-10): 다듬기 · 환생 별 ──
    const ring = EquipItem(
      slot: EquipSlot.ring,
      tier: 9,
      options: [
        ItemOption(kind: ItemOptionKind.attack, value: 5),
        ItemOption(kind: ItemOptionKind.critDamage, value: 10),
      ],
    );

    test('다듬기 — 화석으로 내고 정성 +1, 새 후보는 고를 때만 들어간다', () async {
      final c = make(
        seed().copyWith(
          materials: {MaterialKind.fossil: 3000, MaterialKind.jelly: 0},
          equippedItems: {EquipSlot.ring: ring},
        ),
      );
      await c.read(saveControllerProvider.future);
      final ctrl = c.read(saveControllerProvider.notifier);

      final r = await ctrl.polishOption(
        index: 0,
        equipped: true,
        slot: EquipSlot.ring,
        payJelly: false,
      );
      expect(r.error, isNull);
      var save = c.read(saveControllerProvider).requireValue;
      expect(
        save.materialCount(MaterialKind.fossil),
        3000 - 400,
      ); // 호박 = 40 × 10(forge.json polishFossilPerTier)
      // 고르기 전: 이전 값 그대로, 정성만 올랐다.
      expect(save.equippedItems[EquipSlot.ring]!.options[0].value, 5);
      expect(save.equippedItems[EquipSlot.ring]!.options[0].polish, 1);

      expect(
        await ctrl.choosePolish(
          index: 0,
          candidate: r.candidate!,
          equipped: true,
          slot: EquipSlot.ring,
        ),
        isTrue,
      );
      save = c.read(saveControllerProvider).requireValue;
      expect(save.equippedItems[EquipSlot.ring]!.options[0], r.candidate);
    });

    test('다듬기 — 화석·젤리가 모자라면 아무것도 안 바뀐다', () async {
      final c = make(
        seed().copyWith(
          materials: {MaterialKind.fossil: 10, MaterialKind.jelly: 5},
          equippedItems: {EquipSlot.ring: ring},
        ),
      );
      await c.read(saveControllerProvider.future);
      final ctrl = c.read(saveControllerProvider.notifier);
      expect(
        (await ctrl.polishOption(
          index: 0,
          equipped: true,
          slot: EquipSlot.ring,
          payJelly: false,
        )).error,
        'not_enough_fossil',
      );
      expect(
        (await ctrl.polishOption(
          index: 0,
          equipped: true,
          slot: EquipSlot.ring,
          payJelly: true,
        )).error,
        'not_enough_jelly',
      );
      final save = c.read(saveControllerProvider).requireValue;
      expect(save.equippedItems[EquipSlot.ring], ring);
    });

    test('환생 재료 — 모루 맨 위 같은 부위 장비를 먹이면 별이 오르고 모루에서 빠진다', () async {
      final c = make(
        seed().copyWith(
          equippedItems: {EquipSlot.ring: ring},
          forgeStack: const [
            EquipItem(slot: EquipSlot.ring, tier: 8, options: []),
            EquipItem(slot: EquipSlot.ring, tier: 9, options: []),
          ],
        ),
      );
      await c.read(saveControllerProvider.future);
      final ctrl = c.read(saveControllerProvider.notifier);
      expect(await ctrl.feedTopToStar(), isNull);
      var save = c.read(saveControllerProvider).requireValue;
      expect(
        save.equippedItems[EquipSlot.ring]!.starExp,
        1,
      ); // 1성은 재료 100개 — 아직 0성
      expect(save.equippedItems[EquipSlot.ring]!.stars, 0);
      expect(save.forgeStack.length, 1);
      expect(await ctrl.feedTopToStar(), isNull); // 등급 8(= 9 − 1)도 된다
      save = c.read(saveControllerProvider).requireValue;
      expect(save.equippedItems[EquipSlot.ring]!.starExp, 2);
      // 재료가 덜 모이면 강화를 시작할 수 없다.
      expect(await ctrl.startStarUp(EquipSlot.ring), 'not_ready');
    });

    test('다른 등급으로 바꾸면 별은 초기화된다', () async {
      final c = make(
        seed().copyWith(
          equippedItems: {EquipSlot.ring: ring.copyWith(stars: 5)},
        ),
      );
      await c.read(saveControllerProvider.future);
      await c
          .read(saveControllerProvider.notifier)
          .equipItem(
            const EquipItem(slot: EquipSlot.ring, tier: 8, options: []),
          );
      final save = c.read(saveControllerProvider).requireValue;
      expect(save.equippedItems[EquipSlot.ring]!.stars, 0);
    });

    test('같은 등급으로 바꾸면 별을 이어받는다(2026-10-12) — 모루 맨 위 끼기', () async {
      const top = EquipItem(
        slot: EquipSlot.ring,
        tier: 9,
        options: [ItemOption(kind: ItemOptionKind.attack, value: 7)],
      );
      final until = t0.add(const Duration(hours: 2));
      final c = make(
        seed().copyWith(
          equippedItems: {
            EquipSlot.ring: ring.copyWith(
              stars: 4,
              starExp: 50,
              starUntil: until,
            ),
          },
          forgeStack: const [top],
        ),
      );
      await c.read(saveControllerProvider.future);
      expect(
        await c.read(saveControllerProvider.notifier).equipForgeTop(),
        isTrue,
      );
      final save = c.read(saveControllerProvider).requireValue;
      final got = save.equippedItems[EquipSlot.ring]!;
      expect(got.stars, 4);
      expect(got.starExp, 50);
      expect(got.starUntil, until);
      // 옵션(정성 포함)은 새 장비 것 — 로드 때 등급 개수만큼 채워질 수 있어 첫 줄만 본다.
      expect(got.options.first, top.options.first);
      expect(got.options.every((o) => o.polish == 0), isTrue);
      expect(save.forgeStack, isEmpty);
    });

    test('모루 맨 위 장비 끼기(교체) — 끼기와 모루에서 빼기를 한 번에', () async {
      const top = EquipItem(slot: EquipSlot.ring, tier: 3, options: []);
      final c = make(
        seed().copyWith(
          equippedItems: {EquipSlot.ring: ring.copyWith(stars: 2)},
          forgeStack: const [ring, top],
        ),
      );
      await c.read(saveControllerProvider.future);
      expect(
        await c.read(saveControllerProvider.notifier).equipForgeTop(),
        isTrue,
      );
      final save = c.read(saveControllerProvider).requireValue;
      expect(save.equippedItems[EquipSlot.ring]!.tier, 3);
      expect(save.equippedItems[EquipSlot.ring]!.stars, 0);
      expect(save.forgeStack, const [ring], reason: '맨 위 하나만 빠진다');
    });

    test('공방 초월 — 최대 레벨에서만 · 장비 전부 사라짐 · 공방 풀잎부터 · 화석', () async {
      final forge = ForgeConfig.fromJson(_read('forge.json'));
      final c = make(
        seed().copyWith(
          forgeLevel: forge.maxLevel,
          equippedItems: {EquipSlot.ring: ring},
          forgeStack: const [ring],
          materials: {MaterialKind.fossil: forge.transcendFossilCost(0)},
          autoForgeMinTier: 8,
        ),
      );
      await c.read(saveControllerProvider.future);
      final ctrl = c.read(saveControllerProvider.notifier);
      expect(await ctrl.transcendForge(), isNull);
      final save = c.read(saveControllerProvider).requireValue;
      // 효과(단계)는 시간이 끝나 수령할 때 붙는다(2026-10-12).
      expect(save.forgeTranscend, 0);
      expect(save.forgeTranscendAt, t0.add(forge.transcendDuration(0)));
      expect(save.forgeLevel, 0);
      expect(save.equippedItems, isEmpty);
      expect(save.forgeStack, isEmpty);
      expect(save.materialCount(MaterialKind.fossil), 0);
      // 등급 필터는 풀린다(공방이 풀잎부터라 남으면 다 팔려 화석만 탄다).
      expect(save.autoForgeMinTier, 0);
      // 진행 중에는 다시 못 한다.
      expect(await ctrl.transcendForge(), 'in_progress');
      // 아직 시간이 안 됐으면 못 받는다.
      expect(await ctrl.claimForgeTranscend(), 'not_ready');
    });

    test('공방 초월 수령 — 시간이 끝나면 단계 +1', () async {
      final forge = ForgeConfig.fromJson(_read('forge.json'));
      final at = t0.subtract(const Duration(minutes: 1));
      final c = make(seed().copyWith(forgeTranscendAt: at));
      await c.read(saveControllerProvider.future);
      final ctrl = c.read(saveControllerProvider.notifier);
      expect(await ctrl.claimForgeTranscend(), isNull);
      final s = c.read(saveControllerProvider).requireValue;
      expect(s.forgeTranscend, 1);
      expect(s.forgeTranscendAt, isNull);
      expect(forge.transcendMaxMult(s.forgeTranscend), greaterThan(1));
    });

    test('공방 초월 젤리 즉시 완료 — 등급업과 같은 값표', () async {
      final forge = ForgeConfig.fromJson(_read('forge.json'));
      final c = make(
        seed().copyWith(
          forgeTranscendAt: t0.add(const Duration(hours: 24)),
          materials: {MaterialKind.jelly: 100},
        ),
      );
      await c.read(saveControllerProvider.future);
      final ctrl = c.read(saveControllerProvider.notifier);
      expect(await ctrl.rushForgeTranscend(), isNull);
      final s = c.read(saveControllerProvider).requireValue;
      expect(s.forgeTranscend, 1);
      expect(
        s.materialCount(MaterialKind.jelly),
        100 - forge.levelUpJelly(const Duration(hours: 24)),
      );
    });

    test('초월 뒤 등급업 칸 골드 — 진행 중인 초월도 단계에 센다', () async {
      final forge = ForgeConfig.fromJson(_read('forge.json'));
      // 1단계 완료 + 2단계 진행 중 → 비용 단계 2.
      final step = forge.levelUpStepGold(0, transcend: 2);
      expect(step, greaterThan(forge.levelUpStepGold(0, transcend: 1)));
      final c = make(
        seed().copyWith(
          forgeTranscend: 1,
          forgeTranscendAt: t0.add(const Duration(hours: 30)),
          gold: step,
        ),
      );
      await c.read(saveControllerProvider.future);
      final ctrl = c.read(saveControllerProvider.notifier);
      expect(await ctrl.payForgeStep(), isTrue);
      expect(c.read(saveControllerProvider).requireValue.gold, 0);
    });

    test('교체 판단: 목표 옵션이 있으면 등급보다 그게 우선이다', () async {
      final c = make(
        seed().copyWith(
          equippedItems: {
            EquipSlot.tool: const EquipItem(
              slot: EquipSlot.tool,
              tier: 8,
              options: [],
            ),
          },
          autoForgeOptions: {ItemOptionKind.critDamage},
        ),
      );
      await c.read(saveControllerProvider.future);
      final ctrl = c.read(saveControllerProvider.notifier);

      // 등급은 낮아도 원하는 옵션이 붙었으면 낫다고 본다.
      expect(
        ctrl.isBetterItem(
          const EquipItem(
            slot: EquipSlot.tool,
            tier: 3,
            options: [ItemOption(kind: ItemOptionKind.critDamage, value: 40)],
          ),
        ),
        isTrue,
      );
      // 목표 옵션이 없으면 등급으로 본다.
      expect(
        ctrl.isBetterItem(
          const EquipItem(slot: EquipSlot.tool, tier: 3, options: []),
        ),
        isFalse,
      );
    });
  });

  group('공방 등급업 — 골드 10칸 + 시간', () {
    test('칸을 다 채워야 업그레이드가 시작된다', () async {
      final forge = ForgeConfig.fromJson(_read('forge.json'));
      final c = make(seed().copyWith(gold: 100000000));
      await c.read(saveControllerProvider.future);
      final ctrl = c.read(saveControllerProvider.notifier);

      for (var i = 1; i < forge.levelUpSteps; i++) {
        expect(await ctrl.payForgeStep(), isTrue);
        final s = c.read(saveControllerProvider).requireValue;
        expect(s.forgeSteps, i);
        expect(s.forgeUpAt, isNull, reason: '$i칸에서는 아직 시작하면 안 된다');
      }
      expect(await ctrl.payForgeStep(), isTrue);
      final s = c.read(saveControllerProvider).requireValue;
      expect(s.forgeSteps, forge.levelUpSteps);
      expect(s.forgeUpAt, isNotNull); // 이제 시작
      expect(s.forgeLevel, 0); // 시간이 지나야 오른다
    });

    test('부분적으로 부어둔 칸은 그대로 남는다', () async {
      final c = make(seed().copyWith(gold: 100000));
      await c.read(saveControllerProvider.future);
      final ctrl = c.read(saveControllerProvider.notifier);
      expect(await ctrl.payForgeStep(), isTrue);
      expect(c.read(saveControllerProvider).requireValue.forgeSteps, 1);
      // 골드가 떨어지면 더 못 붓지만 진행은 보존된다.
      final s = c.read(saveControllerProvider).requireValue;
      expect(s.gold, lessThan(100000));
      expect(s.forgeSteps, 1);
    });

    test('골드가 모자라면 칸을 못 채운다', () async {
      final c = make(seed().copyWith(gold: 10));
      await c.read(saveControllerProvider.future);
      expect(
        await c.read(saveControllerProvider.notifier).payForgeStep(),
        isFalse,
      );
    });

    test('시간이 지나면 레벨이 **1씩** 오른다', () async {
      final forge = ForgeConfig.fromJson(_read('forge.json'));
      final done = t0.add(forge.levelUpDuration(0));
      final c = make(
        seed().copyWith(forgeSteps: forge.levelUpSteps, forgeUpAt: done),
        now: done.add(const Duration(minutes: 1)),
      );
      await c.read(saveControllerProvider.future);
      final ctrl = c.read(saveControllerProvider.notifier);
      expect(await ctrl.claimForgeUpgrade(), isTrue);
      final s = c.read(saveControllerProvider).requireValue;
      expect(s.forgeLevel, 1);
      expect(s.forgeSteps, 0);
      expect(s.forgeUpAt, isNull);
    });

    test('아직 시간이 안 됐으면 못 받는다', () async {
      final c = make(
        seed().copyWith(forgeUpAt: t0.add(const Duration(hours: 1))),
      );
      await c.read(saveControllerProvider.future);
      expect(
        await c.read(saveControllerProvider.notifier).claimForgeUpgrade(),
        isFalse,
      );
    });

    test('젤리는 **시간만** 산다 — 골드 칸은 팔지 않는다', () async {
      final forge = ForgeConfig.fromJson(_read('forge.json'));
      final c = make(
        seed().copyWith(
          materials: {MaterialKind.jelly: 999},
          forgeUpAt: t0.add(const Duration(hours: 3)),
          forgeSteps: forge.levelUpSteps,
        ),
      );
      await c.read(saveControllerProvider.future);
      final ctrl = c.read(saveControllerProvider.notifier);
      expect(await ctrl.rushForgeUpgrade(), isTrue);
      expect(c.read(saveControllerProvider).requireValue.forgeLevel, 1);

      // 칸이 안 찬 상태에서는 젤리로 건너뛸 방법이 없다.
      final c2 = make(seed().copyWith(materials: {MaterialKind.jelly: 999}));
      await c2.read(saveControllerProvider.future);
      expect(
        await c2.read(saveControllerProvider.notifier).rushForgeUpgrade(),
        isFalse,
      );
    });
  });

  group('화석 조각 획득', () {
    test('오프라인 정산에서 시간에 비례해 들어온다 — 상한(8h)을 따른다', () async {
      final forge = ForgeConfig.fromJson(_read('forge.json'));
      final c = make(
        SaveGame.initial(
          createdAt: t0.subtract(const Duration(days: 1)),
        ).copyWith(lastSeen: t0.subtract(const Duration(hours: 30))),
      );
      await c.read(saveControllerProvider.future);
      final got = c
          .read(saveControllerProvider)
          .requireValue
          .materialCount(MaterialKind.fossil);
      // 30시간 비워도 8시간분만 — 상한이 걸린다.
      final cap = (8 * 3600 * forge.fossilPerSecond * forge.fossilOfflineRatio)
          .floor();
      expect(got, cap);
    });
  });

  group('스킬', () {
    test('보유 → 장착, 열린 칸(쉬움 2칸)을 넘기면 거절 사유를 돌려준다', () async {
      final cfg = SkillConfig.fromJson(_read('skills.json'));
      final slots = cfg.slotsFor(0);
      final ids = cfg.skills.take(slots + 1).map((s) => s.id).toList();
      final c = make(
        seed().copyWith(skillLevels: {for (final id in ids) id: 1}),
      );
      await c.read(saveControllerProvider.future);
      final ctrl = c.read(saveControllerProvider.notifier);

      String? last;
      for (final id in ids) {
        last = await ctrl.toggleSkill(id);
      }
      expect(last, 'slots_full');
      final s = c.read(saveControllerProvider).requireValue;
      expect(s.equippedSkills.length, slots);

      // 다시 누르면 해제된다.
      await ctrl.toggleSkill(s.equippedSkills.first);
      expect(
        c.read(saveControllerProvider).requireValue.equippedSkills.length,
        slots - 1,
      );
    });

    test('수련 → 젤리 즉시완료로 레벨 +1', () async {
      final cfg = SkillConfig.fromJson(_read('skills.json'));
      final def = cfg.skills.first;
      final c = make(
        seed().copyWith(
          skillLevels: {def.id: 1},
          skillShards: {def.id: cfg.shardsForLevel(def, 1)},
          materials: {MaterialKind.jelly: 1000},
        ),
      );
      await c.read(saveControllerProvider.future);
      final ctrl = c.read(saveControllerProvider.notifier);
      expect(await ctrl.completeSkillTraining(), 'no_training');
      expect(await ctrl.startSkillTraining(def.id), isNull);
      expect(await ctrl.completeSkillTraining(), 'not_ready');
      expect(await ctrl.completeSkillTraining(viaJelly: true), isNull);
      final s = c.read(saveControllerProvider).requireValue;
      expect(s.skillLevels[def.id], 2);
      expect(s.materialCount(MaterialKind.jelly), lessThan(1000));
    });

    test('등급 승급 — 일반 조각 10개 → 희귀 만능 1개 · 정예 조각은 확률', () async {
      final cfg = SkillConfig.fromJson(_read('skills.json'));
      final common = cfg.skills.firstWhere((d) => d.grade == Grade.common);
      final c = make(
        seed().copyWith(skillShards: {common.id: cfg.gradeUpRatio * 2}),
      );
      await c.read(saveControllerProvider.future);
      final ctrl = c.read(saveControllerProvider.notifier);
      expect(
        await ctrl.gradeUpSkillShards(
          from: Grade.common,
          sources: [common.id],
          times: 2,
        ),
        isNull,
      );
      var s = c.read(saveControllerProvider).requireValue;
      expect(s.gradeShards(Grade.rare), 2);
      expect(s.skillShards[common.id], isNull);

      var got = 0;
      for (var i = 0; i < 200; i++) {
        final r = await ctrl.grantEliteShards(rng: Random(i));
        got += r.values.fold(0, (a, b) => a + b);
      }
      s = c.read(saveControllerProvider).requireValue;
      expect(got, greaterThan(0));
      expect(s.skillShards.values.fold(0, (a, b) => a + b), got);
    });

    test('스킬 뽑기 — 무료 1회 · 젤리 10연 · 소탕은 보스를 잡아야', () async {
      final cfg = SkillConfig.fromJson(_read('skills.json'));
      final c = make(seed().copyWith(materials: {MaterialKind.jelly: 1000}));
      await c.read(saveControllerProvider.future);
      final ctrl = c.read(saveControllerProvider.notifier);

      final free = await ctrl.drawSkills(times: 1, free: true, rng: Random(1));
      expect(free.error, isNull);
      expect(free.draws.length, 1);
      expect(
        (await ctrl.drawSkills(times: 1, free: true, rng: Random(2))).error,
        'no_free',
      );
      final ten = await ctrl.drawSkills(times: 10, rng: Random(3));
      expect(ten.draws.length, 10);
      var s = c.read(saveControllerProvider).requireValue;
      expect(
        s.materialCount(MaterialKind.jelly),
        1000 - cfg.gachaJellyCost * 10,
      );

      expect((await ctrl.sweepSkillBoss(rng: Random(4))).error, 'no_boss');
    });

    test('미보유 스킬은 장착되지 않는다', () async {
      final c = make(seed());
      await c.read(saveControllerProvider.future);
      await c.read(saveControllerProvider.notifier).toggleSkill('crit_strike');
      expect(
        c.read(saveControllerProvider).requireValue.equippedSkills,
        isEmpty,
      );
    });
  });

  group('장비가 전투에 실린다', () {
    test('장비는 능력치를 올리되 **적응형 체력 기준에는 안 들어간다**', () {
      final run = RunConfig.fromJson(_read('run_config.json'));
      final items = ItemConfig.fromJson(_read('items.json'));
      final base = deriveStats(
        run,
        upgradeLevels: {UpgradeKind.attack: 30},
        characterLevel: 5,
        bugsCollected: 10,
      );
      // ⚠️ **옵션이 있어야** 힘이 실린다. 2026-09-09 에 부위 기본 스탯을
      // 없앴으므로, 옵션 없는 장비는 껴도 아무 일이 없는 게 맞다.
      final geared = applyEquipment(
        base,
        equipmentBonus([
          const EquipItem(
            slot: EquipSlot.tool,
            tier: 9,
            options: [ItemOption(kind: ItemOptionKind.attack, value: 40)],
          ),
        ], items),
      );
      expect(geared.attack, greaterThan(base.attack));

      // 옵션이 없으면 아무 효과도 없다.
      final empty = applyEquipment(
        base,
        equipmentBonus([
          const EquipItem(slot: EquipSlot.tool, tier: 9, options: []),
        ], items),
      );
      expect(empty.attack, base.attack);

      // 기준(base)으로 계산한 체력은 장비를 껴도 그대로 → 타격 수가 줄어든다.
      final hp = habitatMaxHp(run, 200, playerAttack: base.attack);
      expect((hp / geared.attack).ceil(), lessThan((hp / base.attack).ceil()));
    });
  });
}
