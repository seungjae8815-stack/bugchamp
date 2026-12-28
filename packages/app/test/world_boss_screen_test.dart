import 'dart:convert';
import 'dart:io';

import 'package:app/data/game_data.dart';
import 'package:app/data/save_repository.dart';
import 'package:app/domain/game_server.dart';
import 'package:app/domain/providers.dart';
import 'package:app/domain/save_controller.dart';
import 'package:app/features/battle/world_boss_screen.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/ui/format.dart';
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

class _Server implements GameServer {
  _Server(this.result);
  final ServerResult result;
  @override
  bool get available => true;
  @override
  Future<ServerResult> worldBossStatus() async => result;
  @override
  Future<ServerResult> uploadSave(Map<String, dynamic> save) async =>
      ServerResult.ok(const {});
  @override
  Future<ServerResult> worldBossAttack(List<String> bugIds) async =>
      ServerResult.ok(const {'dealt': 1234});
  @override
  dynamic noSuchMethod(Invocation i) =>
      throw UnimplementedError('${i.memberName}');
}

Map<String, dynamic> _read(String f) =>
    jsonDecode(File('assets/data/$f').readAsStringSync())
        as Map<String, dynamic>;

final _data = GameData.fromDecoded(
  species: _read('species.json'),
  traps: _read('traps.json'),
  fields: _read('fields.json'),
  spawns: _read('spawns.json'),
  runConfig: _read('run_config.json'),
  petConfig: _read('pets.json'),
  enhanceConfig: _read('enhance.json'),
  battleConfig: _read('battle.json'),
);

IndividualBug _bug(String id, Element e, {LifeStage s = LifeStage.adult}) =>
    IndividualBug(
      id: id,
      speciesId: 'stag_dorcus',
      sizeMm: 40,
      potential: 1,
      temperament: Temperament.aggressive,
      sex: Sex.male,
      element: e,
      stage: s,
    );

Map<String, dynamic> _status({int dayHits = 0, bool closed = false}) => {
  'week': '2026-12-28',
  'prevWeek': '2026-12-21',
  'closed': closed,
  'closesAt': DateTime.now()
      .toUtc()
      .add(const Duration(days: 3))
      .toIso8601String(),
  'goal': 5000000,
  'damage': 3100000,
  'people': 123,
  'myDamage': 18000,
  'myHits': 2,
  'dayHits': dayHits,
  'myRank': 57,
  'open': 2,
  'prevOpen': 0,
  'top': [
    for (var i = 0; i < 20; i++)
      {'nickname': '아주긴닉네임을가진곤충왕$i', 'damage': 900000 - i, 'me': false},
  ],
};

Future<void> _pump(
  WidgetTester tester,
  ServerResult r, {
  List<IndividualBug>? bugs,
  String lang = 'ko',
}) async {
  tester.view.physicalSize = const Size(360, 2400);
  tester.view.devicePixelRatio = 1;
  // 보스가 끝없이 숨 쉬어 pumpAndSettle 이 안 끝난다 — 애니메이션 줄이기로 잰다.
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  addTearDown(tester.view.reset);
  final c = ProviderContainer(
    overrides: [
      gameDataProvider.overrideWith((ref) => _data),
      gameServerProvider.overrideWithValue(_Server(r)),
      saveRepositoryProvider.overrideWithValue(
        _Repo(
          SaveGame.initial(createdAt: DateTime.utc(2026, 10)).copyWith(
            bugs:
                bugs ??
                [for (final (i, e) in Element.values.indexed) _bug('b$i', e)],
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
        key: UniqueKey(),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const WorldBossScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

bool _attackEnabled(WidgetTester t) =>
    t.widget<FilledButton>(find.byType(FilledButton).first).onPressed != null;

void main() {
  for (final lang in ['ko', 'en', 'ja']) {
    testWidgets('폰 폭 360 에서 넘치지 않는다($lang)', (tester) async {
      await _pump(tester, ServerResult.ok(_status()), lang: lang);
      expect(tester.takeException(), isNull);
      expect(find.text('57'), findsOneWidget, reason: '20위 밖이면 내 줄을 따로');
      expect(_attackEnabled(tester), isTrue);
      // 열린 상자 2개를 아직 안 받았다 — 받기 버튼이 하나 더 있다.
      expect(find.byType(FilledButton), findsNWidgets(2));
    });
  }

  testWidgets('곤충 고르기 — 고른 곤충에 표시가 붙고, 넘치면 먼저 고른 것이 빠진다', (tester) async {
    await _pump(tester, ServerResult.ok(_status()));
    await tester.tap(find.byKey(const Key('worldBossTeam')));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(3));
    await tester.tap(find.byIcon(Icons.circle_outlined).first);
    await tester.pump();
    expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('화면을 내린 채 공격하면 보스가 보이게 맨 위로 올라간다', (tester) async {
    await _pump(tester, ServerResult.ok(_status()));
    tester.view.physicalSize = const Size(360, 700);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pumpAndSettle();
    final scroll = tester.widget<ListView>(find.byType(ListView)).controller!;
    expect(scroll.offset, greaterThan(0));
    await tester.tap(find.byType(FilledButton).first);
    await tester.pumpAndSettle();
    expect(scroll.offset, 0);
  });

  testWidgets('다 쳤거나 끝난 주면 공격할 수 없다', (tester) async {
    await _pump(tester, ServerResult.ok(_status(dayHits: 2)));
    expect(_attackEnabled(tester), isFalse);
    await _pump(tester, ServerResult.ok(_status(closed: true)));
    expect(_attackEnabled(tester), isFalse);
  });

  testWidgets('성충이 없으면 안내 · 서버 실패면 다시 시도', (tester) async {
    await _pump(
      tester,
      ServerResult.ok(_status()),
      bugs: [_bug('e', Element.fire, s: LifeStage.egg)],
    );
    expect(find.textContaining(keepWords('다 자란 곤충이')), findsOneWidget);
    expect(_attackEnabled(tester), isFalse);
    await _pump(tester, const ServerResult.fail('unavailable', 503));
    expect(find.text('다시 시도'), findsOneWidget);
  });
}
