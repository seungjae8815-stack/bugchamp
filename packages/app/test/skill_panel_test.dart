import 'dart:convert';
import 'dart:io';

import 'package:app/data/game_data.dart';
import 'package:app/data/save_repository.dart';
import 'package:app/domain/providers.dart';
import 'package:app/domain/save_controller.dart';
import 'package:app/features/character/skill_detail_dialog.dart';
import 'package:app/features/character/skill_panel.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:core_models/core_models.dart';
import 'package:core_save/core_save.dart';
import 'package:flutter/material.dart' hide Element;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// 스킬 탭(2026-12-28) — 세트 전환 · 목표 · 갈림길 · 효과 색, 좁은 화면 3개 언어에서 넘치지 않는지.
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

final _data = GameData.fromDecoded(
  species: _read('species.json'),
  traps: _read('traps.json'),
  fields: _read('fields.json'),
  spawns: _read('spawns.json'),
  runConfig: _read('run_config.json'),
  petConfig: _read('pets.json'),
  battleConfig: _read('battle.json'),
  skillConfig: _read('skills.json'),
);

SaveGame _seed() =>
    SaveGame.initial(createdAt: DateTime.utc(2026, 10)).copyWith(
      skillLevels: const {'gale_hunt': 10, 'crit_strike': 5, 'tenacity': 2},
      skillShards: const {'gale_hunt': 80},
      equippedSkills: const ['gale_hunt', 'crit_strike'],
      bugs: const [
        IndividualBug(
          id: 'b1',
          speciesId: 'stag_dorcus',
          sizeMm: 40,
          potential: 3,
          temperament: Temperament.aggressive,
          sex: Sex.male,
          element: Element.fire,
        ),
      ],
      equippedBugIds: const ['b1'],
      skillExtras: const SkillExtras(
        chainsFound: {'gale_hunt>crit_strike', 'pupa_guard>crit_strike'},
      ),
    );

Future<ProviderContainer> _pump(WidgetTester tester, String lang) async {
  tester.view.physicalSize = const Size(360, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      gameDataProvider.overrideWith((ref) => _data),
      saveRepositoryProvider.overrideWithValue(_Repo(_seed())),
    ],
  );
  addTearDown(container.dispose);
  await tester.runAsync(() => container.read(saveControllerProvider.future));
  await tester.runAsync(() => container.read(gameDataProvider.future));
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Consumer(
            builder: (_, ref, _) => SkillPanel(
              save: ref.watch(saveControllerProvider).requireValue,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('보스 세트는 따로 고치고 사냥 세트는 그대로', (tester) async {
    final c = await _pump(tester, 'ko');
    SaveGame now() => c.read(saveControllerProvider).requireValue;
    final l = AppLocalizations.of(tester.element(find.byType(SkillPanel)));
    await tester.tap(find.text(l.skillSetBoss));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.skillUnequip).first);
    await tester.pumpAndSettle();
    expect(now().equippedSkills, ['gale_hunt', 'crit_strike']);
    expect(now().skillExtras.bossSet, hasLength(1));
    await tester.tap(find.text(l.skillSetReset));
    await tester.pumpAndSettle();
    expect(now().skillExtras.bossSet, isNull);
    await tester.pump(const Duration(seconds: 5));
  });

  for (final lang in ['ko', 'en', 'ja']) {
    testWidgets('상세 창 — 목표·갈림길·효과 색 ($lang, 360px)', (tester) async {
      final c = await _pump(tester, lang);
      SaveGame now() => c.read(saveControllerProvider).requireValue;
      final context = tester.element(find.byType(SkillPanel));
      final l = AppLocalizations.of(context);
      final cfg = _data.skillConfig!;

      // 만렙 스킬 — 갈림길 둘 · 효과 색.
      await tester.tap(
        find.text(cfg.byId('gale_hunt')!.name.resolve(lang)).last,
      );
      await tester.pumpAndSettle();
      expect(find.byType(SkillDetailDialog), findsOneWidget);
      expect(find.text(l.skillGoalSet), findsNothing);
      final fork = cfg.byId('gale_hunt')!.forks[5]![1];
      await tester.tap(
        find.textContaining(skillForkText(l, fork), findRichText: true).first,
      );
      await tester.pumpAndSettle();
      expect(now().skillExtras.forks, {'gale_hunt@5': 1});
      final gold = cfg.tints.last;
      await tester.tap(find.text(gold.name.resolve(lang)));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.mailConfirm));
      await tester.pumpAndSettle();
      expect(now().skillExtras.tints['gale_hunt'], gold.id);
      expect(now().skillShards['gale_hunt'], 80 - cfg.tintShards);
      await tester.tap(find.text(l.actionClose));
      await tester.pumpAndSettle();

      // 목표 정하기.
      await tester.tap(find.text(cfg.byId('tenacity')!.name.resolve(lang)));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.skillGoalSet));
      await tester.pumpAndSettle();
      expect(now().skillExtras.goal, 'tenacity');
      await tester.tap(find.text(l.actionClose));
      await tester.pumpAndSettle();
      expect(find.textContaining(l.skillGoalBadge), findsWidgets);

      // 연계 목록.
      await tester.tap(find.textContaining(l.skillChainsButton).first);
      await tester.pumpAndSettle();
      expect(find.textContaining('???'), findsNWidgets(6));
      await tester.pump(const Duration(seconds: 5));
      expect(tester.takeException(), isNull);
    });
  }
}
