import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:test/test.dart';

/// 도감 세트 단계 · 종별 결투 승수(2026-12-27) — 실제 데이터로 본다.
void main() {
  Map<String, dynamic> read(String f) =>
      jsonDecode(File('../app/assets/data/$f').readAsStringSync())
          as Map<String, dynamic>;
  final cfg = DexConfig.fromJson(read('dex.json'));
  final species = [
    for (final s in read('species.json')['species'] as List)
      Species.fromJson(s as Map<String, dynamic>),
  ];
  final t = DateTime.utc(2026, 12, 28);

  SaveGame withTeam() => SaveGame.initial(createdAt: t).copyWith(
    bugs: [
      for (var i = 0; i < 3; i++)
        IndividualBug.roll(
          rng: Random(i),
          id: 'b$i',
          species: species[i],
          potential: 1,
        ),
    ],
  );

  test('승자 연속 — 그 판에 나간 곤충의 종에만 승수가 쌓이고 세이브를 오가도 남는다', () {
    // 1번 승 → 1번 패 → 2번 승 → 2번 승.
    var s = noteSpeciesWins(withTeam(), ['b0', 'b1', 'b2'], [0, 1, 0, 0]);
    expect(speciesDuelWins(s), {species[0].id: 1, species[1].id: 2});
    s = SaveGame.fromJson(
      jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>,
    );
    s = noteSpeciesWins(s, ['b1', 'b0', 'b2'], [0, 0, 0]);
    expect(speciesDuelWins(s)[species[1].id], 5);
    // 전패면 그대로 · 사라진 곤충은 건너뛴다.
    final lost = noteSpeciesWins(withTeam(), ['b0', 'b1', 'b2'], [1, 1, 1]);
    expect(speciesDuelWins(lost), isEmpty);
    expect(speciesDuelWins(noteSpeciesWins(lost, ['x'], [0])), isEmpty);
  });

  test('단계는 정복 → 희귀 등급+3승 → 전설 등급+10승 차례로', () {
    int st(bool c, int p, int w) =>
        cfg.setStageOf(conquered: c, potential: p, wins: w);
    expect(st(false, 5, 99), 0);
    expect(st(true, 1, 0), 1);
    expect(st(true, 3, 2), 1);
    expect(st(true, 3, 3), 2);
    expect(st(true, 5, 9), 2);
    expect(st(true, 4, 10), 2);
    expect(st(true, 5, 10), 3);
  });

  test('대물 도장은 암수 어느 쪽이든 그 성별 최대의 95%부터', () {
    final sp = species.firstWhere((s) => s.femaleSizeMaxMm != null);
    final f = sp.sizeRangeFor(Sex.female).max;
    expect(isBigCatch(const DexEntry(), sp, cfg), isFalse);
    expect(isBigCatch(DexEntry(maxSizeMmF: f * 0.96), sp, cfg), isTrue);
    expect(isBigCatch(DexEntry(maxSizeMmF: f * 0.94), sp, cfg), isFalse);
    expect(isBigCatch(DexEntry(maxSizeMm: sp.sizeMaxMm), sp, cfg), isTrue);
  });
}
