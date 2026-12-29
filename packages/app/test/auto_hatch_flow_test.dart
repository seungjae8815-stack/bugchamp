import 'dart:convert';
import 'dart:io';

import 'package:app/data/game_data.dart';
import 'package:app/data/save_repository.dart';
import 'package:app/domain/guild_service.dart';
import 'package:app/domain/providers.dart';
import 'package:app/domain/save_controller.dart';
import 'package:core_models/core_models.dart';
import 'package:core_save/core_save.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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
  Future<void> clear() async =>
      _g = SaveGame.initial(createdAt: DateTime.utc(2026));
}

class _Clock implements Clock {
  _Clock(this.t);
  DateTime t;
  @override
  DateTime now() => t;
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
  enhanceConfig: _read('enhance.json'),
  battleConfig: _read('battle.json'),
);

final _t0 = DateTime.utc(2026, 12, 26, 1);

/// 자동 부화(2026-12-26) — 저장 길(`_commit`)에 걸려 있어 손대지 않아도 넣고 꺼낸다 · 한 번에 정리.
void main() {
  IndividualBug egg(String id) => IndividualBug(
    id: id,
    speciesId: 'stag_dorcus',
    element: Element.wood,
    sizeMm: 40,
    potential: 1,
    temperament: Temperament.aggressive,
    sex: Sex.male,
    stage: LifeStage.egg,
    stageSince: _t0,
    rarity: Grade.common,
  );

  test('알이 있으면 저장할 때 스스로 넣고, 시간이 지나면 스스로 꺼낸다 → 한 번에 정리', () async {
    final clock = _Clock(_t0);
    final seed = SaveGame.initial(
      createdAt: _t0,
    ).copyWith(lastSeen: _t0, bugs: [egg('a'), egg('b'), egg('c')]);
    final c = ProviderContainer(
      overrides: [
        gameDataProvider.overrideWith((ref) => _data()),
        saveRepositoryProvider.overrideWithValue(_Repo(seed)),
        clockProvider.overrideWithValue(clock),
      ],
    );
    addTearDown(c.dispose);
    await c.read(gameDataProvider.future);
    await c.read(saveControllerProvider.future);
    final ctrl = c.read(saveControllerProvider.notifier);
    SaveGame s() => c.read(saveControllerProvider).requireValue;

    // 아무 저장이나 한 번 — 빈 칸(1칸)에 알이 들어간다.
    await ctrl.setHatchRare(true);
    expect(s().incubating.length, 1);

    // 하루 뒤 — 세 알이 차례로 다 부화했다(신규 단축 5분씩).
    clock.t = _t0.add(const Duration(days: 1));
    await ctrl.setHatchRare(false);
    expect(s().incubating, isEmpty);
    expect(s().bugs.every((b) => b.stage != LifeStage.egg), isTrue);
    expect(s().hatchNew.toSet(), {'a', 'b', 'c'});

    // 한 번에 정리 — 같은 종 세 마리 중 하나만 남고 양분이 찬다.
    final r = await ctrl.tidyHatched();
    expect(r.isOk, isTrue, reason: '${r.error}');
    expect(r.extra['fed'], 2);
    expect(s().bugs.length, 1);
    expect(s().bugs.single.rarityWorth, greaterThan(0));
  });

  test('길드전 집계 — 오늘 부화한 알만 젤리 값으로 센다(어제 끝난 알은 안 센다)', () async {
    Future<Map<String, dynamic>?> run(Duration away) async {
      GuildWarTally.reset();
      final clock = _Clock(_t0);
      final c = ProviderContainer(
        overrides: [
          gameDataProvider.overrideWith((ref) => _data()),
          saveRepositoryProvider.overrideWithValue(
            _Repo(
              SaveGame.initial(
                createdAt: _t0,
              ).copyWith(lastSeen: _t0, bugs: [egg('a'), egg('b')]),
            ),
          ),
          clockProvider.overrideWithValue(clock),
        ],
      );
      addTearDown(c.dispose);
      await c.read(gameDataProvider.future);
      await c.read(saveControllerProvider.future);
      final ctrl = c.read(saveControllerProvider.notifier);
      await ctrl.setHatchRare(true);
      clock.t = _t0.add(away);
      await ctrl.setHatchRare(false);
      return GuildWarTally.payload(clock.t);
    }

    final today = await run(const Duration(hours: 1));
    expect(today!['counts'], {'hatch:5': 2});
    expect(await run(const Duration(days: 1)), isNull);
    GuildWarTally.reset();
  });

  test('길드전 5일차 — 훈련 포인트는 몇 개를 한 번에 찍든 한 개씩과 같은 점수', () async {
    Future<Map<String, dynamic>> run(List<int> counts) async {
      GuildWarTally.reset();
      final clock = _Clock(_t0);
      final c = ProviderContainer(
        overrides: [
          gameDataProvider.overrideWith((ref) => _data()),
          saveRepositoryProvider.overrideWithValue(
            _Repo(
              SaveGame.initial(createdAt: _t0).copyWith(
                lastSeen: _t0,
                bugs: [egg('a').copyWith(stage: LifeStage.adult, potential: 5)],
                materials: {for (final k in kTrainingMaterials) k: 1 << 30},
              ),
            ),
          ),
          clockProvider.overrideWithValue(clock),
        ],
      );
      addTearDown(c.dispose);
      await c.read(gameDataProvider.future);
      await c.read(saveControllerProvider.future);
      final ctrl = c.read(saveControllerProvider.notifier);
      for (final n in counts) {
        expect(
          await ctrl.allocTrainPointNow('a', TrainSlot.attack, count: n),
          isNull,
        );
        // 끝난 훈련을 정리하지 않은 채 다음을 찍는다 — 그래도 세야 한다.
        clock.t = clock.t.add(const Duration(hours: 4));
      }
      return GuildWarTally.payload(_t0)!;
    }

    final once = await run([4]);
    expect(once['counts'], {'trainStep:5': 4});
    expect(await run([1, 1, 1, 1]), once);
    GuildWarTally.reset();
  });
}
