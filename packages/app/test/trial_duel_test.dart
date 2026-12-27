import 'dart:convert';
import 'dart:io';

import 'package:app/data/game_data.dart';
import 'package:app/features/battle/duel_bug_build.dart';
import 'package:app/features/battle/trial_duel.dart';
import 'package:core_battle/core_battle.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _read(String f) =>
    jsonDecode(File('assets/data/$f').readAsStringSync())
        as Map<String, dynamic>;

/// 체험 결투(2026-12-23) — 처음 해 보는 판이라 **어느 종으로 해도, 게이지를 어디서 멈춰도, 탭을 안 쳐도** 이긴다.
/// 결투 수치(battle.json·species.json)를 고쳐 이 테스트가 깨지면 `trial_duel.dart` 의 상대·seed 를 다시 고른다.
void main() {
  final data = GameData.fromDecoded(
    species: _read('species.json'),
    traps: _read('traps.json'),
    fields: _read('fields.json'),
    spawns: _read('spawns.json'),
    runConfig: _read('run_config.json'),
    petConfig: _read('pets.json'),
    enhanceConfig: _read('enhance.json'),
    battleConfig: _read('battle.json'),
  );
  final params = duelParamsOf(data);

  test('모든 종이 체험 결투를 이긴다(게이지 0·0.5·1 · 탭 없음)', () {
    for (final id in data.speciesById.keys) {
      final bugs = trialDuelBugs(data, id, 'ko')!;
      for (final launch in [0.0, 0.5, 1.0]) {
        final bout = simulateBout(
          seed: duelBoutSeed(kTrialDuelSeed, 0),
          a: bugs.mine,
          b: bugs.foe,
          params: params,
          arena: kTrialDuelArena,
          launchA: launch,
          clutchScores: const [],
        );
        expect(bout.pending, isNull, reason: '$id 게이지 $launch — 위기에서 멈춤');
        expect(bout.winner, 0, reason: '$id 게이지 $launch');
      }
    }
  });
}
