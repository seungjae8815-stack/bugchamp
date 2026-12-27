import 'package:core_battle/core_battle.dart';
import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:flutter/material.dart' hide Element;

import '../../data/game_data.dart';
import 'duel_arena_screen.dart';
import 'duel_bug_build.dart';
import 'duel_driver.dart';

/// 체험 결투(2026-12-23 사장님) — 첫 곤충을 발견했을 때, 그 종이 **다 자라면 어떻게 싸우는지** 한 판 해 본다.
///
/// 스토어가 앞세우는 결투는 성충 3마리가 있어야 열려서(알 → 성충 약 30분) 첫 접속에는 볼 수 없었다
/// (신규 539명 중 58% 가 10분 안에 나갔다). 판은 앱에서 계산한다([LocalDuelDriver] — 던지기·탭 반격 그대로).
/// **세이브·서버·보상과 무관하다**(빈 세이브로 만든 곤충 — 티켓·점수·부상 없음).
const kTrialDuelSeed = 7;
const kTrialDuelArena = Element.fire;

/// 체험 상대 — 내 종과 같으면 둘째 것.
const _foeIds = ['stag_dorcus', 'longhorn_saw'];

/// 체험 결투의 두 곤충(내 쪽 · 상대). 내 쪽이 넉넉히 유리하게 짠다(전설 등급·큰 크기·상극·경기장) —
/// 처음 해 보는 판에서 지면 안 된다(`trial_duel_test` 가 20종 모두 이기는지 본다).
({DuelBug mine, DuelBug foe})? trialDuelBugs(
  GameData data,
  String speciesId,
  String locale,
) {
  final mine = data.speciesById[speciesId];
  final foe = data.speciesById[_foeIds.firstWhere((id) => id != speciesId)];
  if (mine == null || foe == null) return null;
  DuelBug bug(
    Species sp,
    String id,
    double at,
    int potential,
    Element el,
    Temperament t,
  ) => duelBugFor(
    IndividualBug(
      id: id,
      speciesId: sp.id,
      sizeMm: sp.sizeMinMm + (sp.sizeMaxMm - sp.sizeMinMm) * at,
      potential: potential,
      temperament: t,
      sex: Sex.male,
      element: el,
    ),
    data,
    SaveGame.initial(),
    locale,
  );
  return (
    mine: bug(mine, 'trialA', 0.8, 5, Element.fire, Temperament.aggressive),
    foe: bug(foe, 'trialB', 0.2, 1, Element.metal, Temperament.cautious),
  );
}

/// 체험 결투를 연다. 이겼는지 돌려준다(도중에 나가면 null).
Future<bool?> playTrialDuel(
  BuildContext context,
  GameData data,
  String speciesId,
) async {
  final locale = Localizations.localeOf(context).languageCode;
  final bugs = trialDuelBugs(data, speciesId, locale);
  if (bugs == null) return null;
  final params = duelParamsOf(data);
  bool? won;
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => DuelArenaScreen(
        mine: [bugs.mine],
        foe: [bugs.foe],
        driver: LocalDuelDriver(
          seed: kTrialDuelSeed,
          mine: [bugs.mine],
          foe: [bugs.foe],
          params: params,
          battle: data.battleConfig ?? const BattleConfig(),
          trophies: 0,
          rewardMult: 0,
          arena: kTrialDuelArena,
        ),
        params: params,
        arena: kTrialDuelArena,
        arenaEffect: true,
        showDuelResult: false,
        onFinished: (last) async => won = last.won,
      ),
    ),
  );
  return won;
}
