import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';

import 'save_game.dart';

/// 도감 세트 조건 "그 종으로 결투 N승"(2026-12-27 사장님 확정) — 서버 소유 `ofr` 한 칸에 `종:승` 을 쉼표로 적는다.
/// 서버가 결투를 확정할 때만 늘린다(연습 결투 제외 · 야생 팀 포함).
const kOfferSpeciesWins = 'dxW';
const _kWinsMax = 99; // 표시·조건에 그 이상은 필요 없다 — 세이브 크기를 묶는다.

/// 종마다 직접 이긴 결투 판 수.
Map<String, int> speciesDuelWins(SaveGame s) => {
  for (final part in (s.offers[kOfferSpeciesWins] ?? '').split(','))
    if (part.split(':') case [final id, final n]) id: int.tryParse(n) ?? 0,
};

/// 결투 한 경기가 끝났다(서버만 부른다). 승자 연속이라 [winners](0 = 나)를 따라가며 그 판에 나간 곤충을 찾는다.
SaveGame noteSpeciesWins(
  SaveGame s,
  List<String> teamBugIds,
  List<int> winners,
) {
  final species = {for (final b in s.bugs) b.id: b.speciesId};
  final wins = speciesDuelWins(s);
  var mine = 0;
  for (final w in winners) {
    if (w != 0) {
      mine++;
      continue;
    }
    final id = mine < teamBugIds.length ? species[teamBugIds[mine]] : null;
    if (id == null) continue;
    wins[id] = ((wins[id] ?? 0) + 1).clamp(0, _kWinsMax);
  }
  if (wins.isEmpty) return s;
  return s.copyWith(
    offers: {
      ...s.offers,
      kOfferSpeciesWins: [
        for (final e in wins.entries) '${e.key}:${e.value}',
      ].join(','),
    },
  );
}

/// 종마다 채운 도감 세트 단계(`DexConfig.setBonus` 에 넘긴다).
Map<String, int> dexSetStages(SaveGame s, DexConfig cfg) {
  final wins = speciesDuelWins(s);
  return {
    for (final e in s.dex.entries)
      e.key: cfg.setStageOf(
        conquered: e.value.conquered(cfg.conquerLevel),
        potential: e.value.maxPotential,
        wins: wins[e.key] ?? 0,
      ),
  };
}

/// "대물" 도장 — 암수 어느 쪽이든 그 성별 최대 크기의 `bigSizeRatio` 이상.
bool isBigCatch(DexEntry e, Species sp, DexConfig cfg) =>
    e.maxSizeMm >= sp.sizeRangeFor(Sex.male).max * cfg.bigSizeRatio ||
    e.maxSizeMmF >= sp.sizeRangeFor(Sex.female).max * cfg.bigSizeRatio;
