import 'dart:convert';
import 'dart:io';

import 'package:app/data/game_data.dart';
import 'package:app/data/save_repository.dart';
import 'package:app/domain/providers.dart';
import 'package:app/features/app_shell.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:core_save/core_save.dart';
import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRepo implements SaveRepository {
  @override
  SaveLoadFailure? get lastFailure => null;

  _FakeRepo(this._game);
  SaveGame _game;
  @override
  Future<SaveGame> load() async => _game;
  @override
  Future<void> save(SaveGame g) async => _game = g;
  @override
  Future<void> clear() async =>
      _game = SaveGame.initial(createdAt: DateTime.utc(2026, 1, 1));
}

Map<String, dynamic> _name(String s) => {'ko': s, 'en': s, 'ja': s};

GameData _fixtureData({
  Map<String, dynamic>? skills,
  Map<String, dynamic>? fairies,
}) => GameData.fromDecoded(
  skillConfig: skills,
  fairyConfig: fairies,
  species: {
    'species': [
      {
        'id': 'a',
        'name': _name('Test Bug'),
        'grade': 'common',
        'specialty': 'grip',
        'baseStats': {'hp': 100, 'atk': 40, 'def': 30, 'spd': 20},
        'sizeMinMm': 20,
        'sizeMaxMm': 60,
      },
    ],
  },
  traps: {
    'traps': [
      {'id': 'sap_trap', 'name': _name('Sap Trap')},
    ],
  },
  fields: {
    'fields': [
      {'id': 'oak_forest', 'name': _name('Oak Forest'), 'unlockOrder': 0},
    ],
  },
  spawns: {
    'schemaVersion': 1,
    'defaultPotentialWeights': [
      {'potential': 1, 'weight': 1},
    ],
    'spawns': [
      {
        'fieldId': 'oak_forest',
        'trapId': 'sap_trap',
        'encountersPerHour': 1.0,
        'materialsPerHour': [
          {'kind': 'chitin', 'perHour': 2.0},
        ],
        'speciesWeights': [
          {'speciesId': 'a', 'weight': 1},
        ],
      },
    ],
  },
  runConfig: {
    'hpBase': 5,
    'hpGrowth': 1.0,
    'bossHpMult': 2.0,
    'goldBase': 10,
    'goldGrowth': 1.0,
    'xpBase': 4,
    'xpGrowth': 1.0,
    'bossRewardMult': 4.0,
    'habitatsPerStage': 3,
    'bugDropChance': 0.2,
    'materialDropChance': 0.3,
    'region': {
      'id': 'oak_forest',
      'name': _name('Oak Forest'),
      'bossName': _name('Boss'),
      'habitatKinds': ['tree', 'rock'],
    },
    'upgrades': [
      {
        'kind': 'attack',
        'baseCost': 10,
        'costGrowth': 1.1,
        'baseValue': 20,
        'perLevel': 5,
      },
      {
        'kind': 'attackSpeed',
        'baseCost': 10,
        'costGrowth': 1.1,
        'baseValue': 2.0,
        'perLevel': 0.1,
      },
      {
        'kind': 'reward',
        'baseCost': 10,
        'costGrowth': 1.1,
        'baseValue': 1.0,
        'perLevel': 0.05,
      },
    ],
  },
);

Widget _wrap(SaveRepository repo, {GameData? data}) => ProviderScope(
  overrides: [
    gameDataProvider.overrideWith((ref) => data ?? _fixtureData()),
    saveRepositoryProvider.overrideWithValue(repo),
    // 초기 세이브(lastSeen 2026-01-01)와 30초 차 → 오프라인 보상 미발동
    clockProvider.overrideWithValue(
      FixedClock(DateTime.utc(2026, 1, 1, 0, 0, 30)),
    ),
  ],
  // 이 테스트의 관심사는 **게임 셸**(탭·HUD·자동 타격 루프)이다.
  // 앱 진입점은 이제 TitleScreen(버전 게이트 → 로그인 선택 → 동기화 → 닉네임)
  // 이라 BugChampApp 을 띄우면 대문에서 멈춘다 — 셸을 직접 띄운다.
  child: MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: const AppShell(),
  ),
);

Future<void> _advance(WidgetTester tester, double seconds) async {
  for (var t = 0.0; t < seconds; t += 0.05) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  testWidgets('부팅 → 3탭(홈/강화/도감) + 골드 HUD', (tester) async {
    final repo = _FakeRepo(
      SaveGame.initial(createdAt: DateTime.utc(2026, 1, 1)),
    );
    await tester.pumpWidget(_wrap(repo));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    expect(find.text('Home'), findsWidgets);
    expect(find.text('Storage'), findsWidgets);
    expect(find.text('Shop'), findsWidgets);
    expect(find.text('More'), findsWidgets); // ⇄ 하단 탭 2쪽 전환
    expect(
      tester.widget<Text>(find.byKey(const Key('goldHud'))).data,
      '0',
    ); // 골드 HUD 초기값
  });

  testWidgets('자동 타격 루프가 골드를 벌어들인다', (tester) async {
    final repo = _FakeRepo(
      SaveGame.initial(createdAt: DateTime.utc(2026, 1, 1)),
    );
    await tester.pumpWidget(_wrap(repo));
    await tester.pump();
    await _advance(tester, 3.0);

    // 서식지가 여러 번 파괴되어 골드가 0을 벗어남
    expect(
      tester.widget<Text>(find.byKey(const Key('goldHud'))).data,
      isNot('0'),
    );
  });

  testWidgets('스킬 연계 — 앞 칸을 쓴 뒤 뒤 칸이 나가면 기록된다', (tester) async {
    tester.view.physicalSize = const Size(400, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = _FakeRepo(
      SaveGame.initial(createdAt: DateTime.utc(2026, 1, 1)).copyWith(
        skillLevels: const {'gale_hunt': 5, 'crit_strike': 5},
        equippedSkills: const ['gale_hunt', 'crit_strike'],
        skillExtras: const SkillExtras(
          forks: {'gale_hunt@5': 1, 'crit_strike@5': 0},
          tints: {'gale_hunt': 'gold'},
        ),
      ),
    );
    await tester.pumpWidget(
      _wrap(
        repo,
        data: _fixtureData(
          skills:
              jsonDecode(File('assets/data/skills.json').readAsStringSync())
                  as Map<String, dynamic>,
        ),
      ),
    );
    await tester.pump();
    await _advance(tester, 4.0);
    expect((await repo.load()).skillExtras.chainsFound, {
      'gale_hunt>crit_strike',
    });
    await _advance(tester, 5.0);
  });

  testWidgets('요정 — 저절로 스킬을 쓰고, 찼을 때 누르면 바로 쓰고, 아니면 말을 한다', (tester) async {
    tester.view.physicalSize = const Size(400, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Fairy fy(String id, String kind) =>
        Fairy(id: id, kind: kind, grade: FairyGrade.epic, sub: 'hp');
    final repo = _FakeRepo(
      SaveGame.initial(createdAt: DateTime.utc(2026, 1, 1)).copyWith(
        maxTierReached: 1,
        fairy: FairyState(
          fairies: [fy('a', 'sylphid'), fy('b', 'undine')],
          companionId: 'a',
          helperId: 'b',
          castManual: true,
        ),
      ),
    );
    await tester.pumpWidget(
      _wrap(
        repo,
        data: _fixtureData(
          fairies:
              jsonDecode(File('assets/data/fairies.json').readAsStringSync())
                  as Map<String, dynamic>,
        ),
      ),
    );
    await tester.pump();
    await _advance(tester, 4.0);
    final fairy = find.byKey(const ValueKey('fairy.seat0'));
    expect(fairy, findsOneWidget);
    expect(find.byKey(const ValueKey('fairy.seat1')), findsOneWidget);
    // 직접 발동만 켜 뒀으니 찬 채로 기다린다.
    Finder ready() => find.descendant(of: fairy, matching: find.text('✦'));
    expect(ready(), findsOneWidget);
    // 걷는 중·처치 중엔 말만 하므로 싸우는 순간까지 몇 번 누른다.
    for (var i = 0; i < 12 && ready().evaluate().isNotEmpty; i++) {
      await tester.tap(fairy, warnIfMissed: false);
      await _advance(tester, 0.4);
    }
    expect(ready(), findsNothing);
    // 쿨타임 중에 누르면 한마디(대사 첫 줄).
    await _advance(tester, 3.0);
    await tester.tap(fairy, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text("Great wind! Let's go!"), findsOneWidget);
    await _advance(tester, 5.0);
  });
}
