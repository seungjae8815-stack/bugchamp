import 'dart:convert';
import 'dart:io';

import 'package:app/data/game_data.dart';
import 'package:app/data/save_repository.dart';
import 'package:app/domain/play_prefs.dart';
import 'package:app/domain/providers.dart';
import 'package:app/domain/save_controller.dart';
import 'package:app/features/storage/storage_screen.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:core_models/core_models.dart';
import 'package:core_save/core_save.dart';
import 'package:flutter/material.dart' hide Element;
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
  Future<void> clear() async {}
}

Map<String, dynamic> _read(String f) =>
    jsonDecode(File('assets/data/$f').readAsStringSync())
        as Map<String, dynamic>;

/// 부화기가 쉬는 이유 안내 · 전부터 쌓인 곤충까지 한 번에 정리(2027-01-02).
void main() {
  setUp(PlayPrefs.instance.resetForTest);
  final data = GameData.fromDecoded(
    species: _read('species.json'),
    traps: _read('traps.json'),
    fields: _read('fields.json'),
    spawns: _read('spawns.json'),
    runConfig: _read('run_config.json'),
    petConfig: _read('pets.json'),
    itemConfig: _read('items.json'),
    forgeConfig: _read('forge.json'),
    battleConfig: _read('battle.json'),
  );
  final sp = data.speciesById.values.first;

  IndividualBug bug(int i) => IndividualBug(
    id: 'b$i',
    speciesId: sp.id,
    sizeMm: sp.sizeMinMm,
    potential: 1,
    temperament: Temperament.cunning,
    sex: Sex.male,
    element: Element.fire,
    stage: LifeStage.larva,
    stageSince: DateTime.utc(2026, 12),
    rarity: i == 0 ? Grade.rare : Grade.common,
  );

  Future<ProviderContainer> open(
    WidgetTester tester, {
    required int bugs,
    Grade filter = Grade.common,
  }) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = ProviderContainer(
      overrides: [
        gameDataProvider.overrideWith((ref) => data),
        saveRepositoryProvider.overrideWithValue(
          _Repo(
            SaveGame.initial(createdAt: DateTime.utc(2026, 10)).copyWith(
              bugs: [for (var i = 0; i < bugs; i++) bug(i)],
              bugFilterMinGrade: filter,
            ),
          ),
        ),
      ],
    );
    addTearDown(c.dispose);
    await tester.runAsync(() => c.read(saveControllerProvider.future));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          locale: const Locale('ko'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Consumer(
              builder: (_, r, _) => StorageScreen(
                save: r.watch(saveControllerProvider).requireValue,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('부화기').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    return c;
  }

  testWidgets('채집함이 가득 차면 이유를 말하고, 정리하면 전부터 있던 곤충까지 먹인다', (tester) async {
    final c = await open(tester, bugs: 50);
    expect(find.textContaining('알이 들어오지'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('hatchTidy')));
    await tester.tap(find.byKey(const ValueKey('hatchTidy')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    // 사라질 곤충을 먼저 보여 준다.
    expect(find.textContaining('×49'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('한 번에 정리').last);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 4));
    expect(c.read(saveControllerProvider).requireValue.bugs.single.id, 'b0');
  });

  testWidgets('필터 때문에 알이 없으면 필터를 말하고 바꾸는 버튼을 준다', (tester) async {
    await open(tester, bugs: 1, filter: Grade.legendary);
    await tester.ensureVisible(find.text('필터 바꾸기'));
    await tester.tap(find.text('필터 바꾸기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(Dialog), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
