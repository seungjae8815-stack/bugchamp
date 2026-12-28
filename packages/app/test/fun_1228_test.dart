import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:app/data/game_data.dart';
import 'package:app/data/save_repository.dart';
import 'package:app/domain/play_prefs.dart';
import 'package:app/domain/providers.dart';
import 'package:app/domain/red_dots.dart';
import 'package:app/domain/save_controller.dart';
import 'package:app/features/play/achievements_dialog.dart';
import 'package:app/features/storage/breed_order_card.dart';
import 'package:app/features/storage/nutrient_panel.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:core_models/core_models.dart';
import 'package:core_save/core_save.dart';
import 'package:flutter/material.dart';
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

/// 짝짓기 주문 카드 · 칭호 획득 창 · 등급 올리기 표시(2026-12-28).
void main() {
  final t0 = DateTime.utc(2026, 12, 30, 3);
  setUp(PlayPrefs.instance.resetForTest);

  GameData data() => GameData.fromDecoded(
    species: _read('species.json'),
    traps: _read('traps.json'),
    fields: _read('fields.json'),
    spawns: _read('spawns.json'),
    runConfig: _read('run_config.json'),
    petConfig: _read('pets.json'),
    battleConfig: _read('battle.json'),
  );

  SaveGame withOrderBug(GameData d) {
    final o = breedOrderNow(d.petConfig!, d.battleConfig!, d.allSpecies, t0)!;
    final b = IndividualBug.fromJson({
      ...IndividualBug.roll(
        rng: Random(1),
        id: 'b',
        species: o.species,
        potential: 1,
      ).toJson(),
      'bd': true,
    });
    return SaveGame.initial(createdAt: t0).copyWith(
      lastSeen: t0,
      bugs: [
        b.copyWith(
          element: o.element,
          temperament: o.temperament,
          stage: LifeStage.adult,
          stageSince: t0,
        ),
      ],
    );
  }

  Future<ProviderContainer> pump(
    WidgetTester tester,
    SaveGame save,
    Widget child,
    String locale,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = ProviderContainer(
      overrides: [
        gameDataProvider.overrideWith((ref) => data()),
        saveRepositoryProvider.overrideWithValue(_Repo(save)),
        clockProvider.overrideWithValue(FixedClock(t0)),
      ],
    );
    addTearDown(c.dispose);
    await c.read(saveControllerProvider.future);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          locale: Locale(locale),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (ctx, w) => MediaQuery(
            data: MediaQuery.of(
              ctx,
            ).copyWith(textScaler: const TextScaler.linear(1.3)),
            child: w!,
          ),
          home: Scaffold(body: child),
        ),
      ),
    );
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    return c;
  }

  for (final loc in ['ko', 'en', 'ja']) {
    testWidgets('주문 카드 · 칭호 창 — 작은 폰·큰 글씨에서 넘치지 않는다($loc)', (tester) async {
      final d = data();
      final c = await pump(
        tester,
        withOrderBug(d),
        const SingleChildScrollView(child: BreedOrderCard()),
        loc,
      );
      expect(find.byKey(const Key('breedOrderClaim')), findsOneWidget);
      expect(tester.takeException(), isNull);
      final ctx = tester.element(find.byType(BreedOrderCard));
      final ids = [for (final a in d.runConfig!.achievements.take(3)) a.id];
      showTitleGot(ctx, ids).ignore();
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.textContaining('「'), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(c.read(saveControllerProvider).requireValue.title, isNull);
    });
  }

  test('주문을 채운 곤충이 있으면 짝짓기 점 — 받은 주에는 꺼진다', () {
    final d = data();
    final s = withOrderBug(d);
    bool dot(SaveGame s) =>
        computeRedDots(data: d, save: s, nowUtc: t0, localNow: t0).breeding;
    expect(dot(s), isTrue);
    expect(
      dot(
        s.copyWith(
          offers: {
            kOfferBreedOrder: breedOrderNow(
              d.petConfig!,
              d.battleConfig!,
              d.allSpecies,
              t0,
            )!.week,
          },
        ),
      ),
      isFalse,
    );
  });

  test('등급 올리기 표시 — 정수가 충분한 성충만', () {
    final d = data();
    final s = withOrderBug(d);
    final b = s.bugs.single;
    expect(canGradeUp(d, s, b), isFalse);
    final rich = s.copyWith(essence: {b.speciesId: 99});
    expect(canGradeUp(d, rich, b), isTrue);
    expect(canGradeUp(d, rich, b.copyWith(potential: 5)), isFalse);
    expect(canGradeUp(d, rich, b.copyWith(stage: LifeStage.egg)), isFalse);
  });
}
