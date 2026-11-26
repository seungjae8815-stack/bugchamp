import 'dart:convert';
import 'dart:io';

import 'package:app/data/game_data.dart';
import 'package:app/data/save_repository.dart';
import 'package:app/domain/providers.dart';
import 'package:app/domain/red_dots.dart';
import 'package:app/domain/save_controller.dart';
import 'package:app/features/play/today_sheet.dart';
import 'package:core_models/core_models.dart' show FixedClock;
import 'package:core_save/core_save.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// "오늘 할 일" · 키스톤 "매일 무료 자동 받기"(2026-11-16) — 하루 무료만 받고, 두 번 받지 않는다.
class _Repo implements SaveRepository {
  _Repo(this._g);
  SaveGame _g;
  @override
  SaveLoadFailure? get lastFailure => null;
  @override
  Future<SaveGame> load() async => _g;
  @override
  Future<void> save(SaveGame g) async => _g = g;
  @override
  Future<void> clear() async {}
}

Map<String, dynamic> _read(String f) =>
    jsonDecode(File('assets/data/$f').readAsStringSync())
        as Map<String, dynamic>;

GameData _data() => GameData.fromDecoded(
  species: _read('species.json'),
  traps: _read('traps.json'),
  fields: _read('fields.json'),
  spawns: _read('spawns.json'),
  runConfig: _read('run_config.json'),
  petConfig: _read('pets.json'),
  missionConfig: _read('missions.json'),
  skillConfig: _read('skills.json'),
  dailyConfig: _read('daily.json'),
  fairyConfig: _read('fairies.json'),
  iapConfig: _read('iap.json'),
);

void main() {
  ProviderContainer make(DateTime now) {
    final c = ProviderContainer(
      overrides: [
        gameDataProvider.overrideWith((ref) => _data()),
        saveRepositoryProvider.overrideWithValue(
          _Repo(SaveGame.initial(createdAt: now).copyWith(lastSeen: now)),
        ),
        clockProvider.overrideWithValue(FixedClock(now)),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('저녁이면 점심·저녁(한 번 더 포함)·스킬 무료 뽑기를 받고, 보스를 안 잡았으면 소탕은 건너뛴다', () async {
    final now = DateTime(2026, 11, 16, 19);
    final c = make(now);
    await c.read(saveControllerProvider.future);
    final ctrl = c.read(saveControllerProvider.notifier);
    final data = c.read(gameDataProvider).requireValue;

    var items = todayItems(
      data,
      c.read(saveControllerProvider).requireValue,
      now,
    );
    expect(items.firstWhere((e) => e.id == 'sweep').locked, isTrue);
    expect(items.where((e) => e.ready).map((e) => e.id), [
      'daily:lunch',
      'daily:dinner',
      'skillDraw',
    ]);

    final got = await ctrl.claimDailyFreebies();
    expect(got.count, 5, reason: '점심 2 + 저녁 2 + 무료 뽑기 1');
    expect(got.gold, greaterThan(0));
    expect(got.shards, greaterThan(0));
    final s = c.read(saveControllerProvider).requireValue;
    expect(s.gold, got.gold, reason: '안내한 골드와 실제로 받은 골드가 같다');
    items = todayItems(data, s, now);
    expect(items.where((e) => e.ready), isEmpty);

    expect(
      (await ctrl.claimDailyFreebies()).count,
      0,
      reason: '같은 날 두 번 받지 않는다',
    );
  });

  test('줄의 받기 버튼 — 그 줄만 받는다(2026-11-24: 예전엔 글자라 눌러도 변화 없음)', () async {
    final now = DateTime(2026, 11, 16, 19);
    final c = make(now);
    await c.read(saveControllerProvider.future);
    final ctrl = c.read(saveControllerProvider.notifier);
    final data = c.read(gameDataProvider).requireValue;

    final lunch = await ctrl.claimDailyFreebies(only: 'daily:lunch');
    expect(lunch.count, 2, reason: '점심 기본 + 한 번 더');
    expect(lunch.shards, 0, reason: '스킬 뽑기는 건드리지 않는다');
    final ready = todayItems(
      data,
      c.read(saveControllerProvider).requireValue,
      now,
    ).where((e) => e.ready).map((e) => e.id);
    expect(ready, ['daily:dinner', 'skillDraw']);

    final draw = await ctrl.claimDailyFreebies(only: 'skillDraw');
    expect(draw.count, 1);
    expect(draw.gold, 0);
  });

  test('키스톤 자동 받기는 아래 난이도에 내려가 있으면 일일보상을 남겨 둔다(싼값에 굳지 않게)', () async {
    final now = DateTime(2026, 11, 16, 19);
    final c = ProviderContainer(
      overrides: [
        gameDataProvider.overrideWith((ref) => _data()),
        saveRepositoryProvider.overrideWithValue(
          _Repo(
            SaveGame.initial(
              createdAt: now,
            ).copyWith(lastSeen: now, maxTierReached: 1),
          ),
        ),
        clockProvider.overrideWithValue(FixedClock(now)),
      ],
    );
    addTearDown(c.dispose);
    await c.read(saveControllerProvider.future);
    final ctrl = c.read(saveControllerProvider.notifier);
    expect(
      (await ctrl.claimDailyFreebies(auto: true)).count,
      1,
      reason: '스킬 무료 뽑기만 — 일일보상은 건드리지 않는다',
    );
    final claims = c.read(saveControllerProvider).requireValue.dailyClaims;
    expect(claims.containsKey('lunch') || claims.containsKey('dinner'), false);
    expect(
      (await ctrl.claimDailyFreebies()).count,
      4,
      reason: '손으로(모두 받기)는 그대로 받는다',
    );
  });

  test('상점 오늘의 무료 선물 — 하루 한 번 · 받으면 상점 빨간 점이 꺼진다 · 모두 받기에는 안 들어간다', () async {
    final now = DateTime(2026, 11, 18, 19);
    final c = make(now);
    await c.read(saveControllerProvider.future);
    final ctrl = c.read(saveControllerProvider.notifier);
    final data = c.read(gameDataProvider).requireValue;
    bool dot() => computeRedDots(
      save: c.read(saveControllerProvider).requireValue,
      data: data,
      nowUtc: now.toUtc(),
      localNow: now,
    ).tabDots.contains(kShopTabIndex);

    expect(dot(), isTrue);
    await ctrl.claimDailyFreebies();
    expect(dot(), isTrue, reason: '모두 받기는 상점 선물을 건드리지 않는다');
    final before = c.read(saveControllerProvider).requireValue.fairy.dust;
    expect(await ctrl.claimShopFree(), isTrue);
    final after = c.read(saveControllerProvider).requireValue;
    expect(after.fairy.dust - before, data.iapConfig!.shopDailyFree.fairyDust);
    expect(await ctrl.claimShopFree(), isFalse);
    // 출석 패스 첫 시즌 전(2026-11-23)이라 상점에 더 기다리는 것이 없다.
    expect(dot(), isFalse);
  });

  test('점심 전에는 일일보상이 잠겨 있다', () async {
    final now = DateTime(2026, 11, 16, 11);
    final c = make(now);
    await c.read(saveControllerProvider.future);
    final items = todayItems(
      c.read(gameDataProvider).requireValue,
      c.read(saveControllerProvider).requireValue,
      now,
    );
    final lunch = items.firstWhere((e) => e.id == 'daily:lunch');
    expect(lunch.locked, isTrue);
    expect(lunch.ready, isFalse);
    expect(
      (await c.read(saveControllerProvider.notifier).claimDailyFreebies())
          .count,
      1,
      reason: '스킬 무료 뽑기만',
    );
  });
}
