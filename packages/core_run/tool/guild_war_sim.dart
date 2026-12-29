// 길드전 한 주 승률 — 결제 길드(A) 대 무료 길드(B). 실제 규칙 함수(인원 보너스·승점·하루 승자)를 그대로 쓴다.
//
//   cd packages\core_run ; dart run tool/guild_war_sim.dart [--a=5 --b=8 --n=4000 --set=memberBonus=0.05]
//
// 한 명의 하루 점수는 어림(guild.json → war.wild.perPerson, 저마다 0.6~1.4배)이고, 젤리는 1개 = 1점으로 얹는다.
// 젤리가 점수가 되는 날은 사흘뿐이다: 육성(가진 알까지) · 결투(하루 30젤리 = 15판) · 수련(가진 조각까지).
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:core_run/core_run.dart';

/// 하루에 젤리로 더 낼 수 있는 점수의 끝 — 채집함 알 약 50개 × 7.9 · 결투 15판 × 60% × 30 · 조각이 떨어질 때까지.
const _jellyCap = {'breed': 395, 'duel': 270, 'train': 300};

void main(List<String> args) {
  final o = {
    for (final a in args)
      if (a.startsWith('--') && a.contains('='))
        a.substring(2, a.indexOf('=')): a.substring(a.indexOf('=') + 1),
  };
  final war =
      (jsonDecode(File('../app/assets/data/guild.json').readAsStringSync())
              as Map<String, dynamic>)['war']
          as Map<String, dynamic>;
  if (o['set'] case final s?) {
    war[s.split('=').first] = num.parse(s.split('=').last);
  }
  final c = GuildWarConfig.fromJson(war);
  final na = int.parse(o['a'] ?? '5'), nb = int.parse(o['b'] ?? '8');
  final n = int.parse(o['n'] ?? '4000');

  ({double week, double days, double jelly}) run({
    required int jelly,
    required double actA,
    required double actB,
    required double duelWin,
  }) {
    final r = math.Random(7);
    var weeks = 0, dayWins = 0, spent = 0.0;
    GuildWarDayStat day(int d, int size, double act, int jelly, bool pays) {
      final theme = c.days[d - 1].theme;
      var total = 0, members = 0;
      for (var i = 0; i < size; i++) {
        if (r.nextDouble() >= act) continue;
        members++;
        total += (c.wild.perPerson[d - 1] * (0.6 + 0.8 * r.nextDouble()))
            .round();
        final cap = _jellyCap[theme];
        if (!pays || cap == null || jelly == 0) continue;
        final duel = theme == 'duel';
        final use = math.min(jelly, duel ? 30 : cap);
        total += duel ? cap * use ~/ 30 : use;
        spent += use;
      }
      return GuildWarDayStat(total: total, members: members);
    }

    for (var w = 0; w < n; w++) {
      final a = [
        for (var d = 1; d <= 6; d++) c.boosted(day(d, na, actA, jelly, true)),
      ];
      final b = [
        for (var d = 1; d <= 6; d++) c.boosted(day(d, nb, actB, 0, false)),
      ];
      final duels = [
        for (var i = 0; i < math.min(na, nb); i++) r.nextDouble() < duelWin,
      ];
      final wins = duels.where((x) => x).length;
      final out = guildWarOutcome(
        c,
        dayA: a,
        dayB: b,
        clashA: wins,
        clashB: duels.length - wins,
        topWinA: duels.first,
        seed: w,
      );
      if (out.winner == 0) weeks++;
      dayWins += out.dayWinners.where((x) => x == 0).length;
    }
    return (week: weeks * 100 / n, days: dayWins / n, jelly: spent / n / na);
  }

  print('결제 $na명 대 무료 $nb명 · $n주씩 · 표 = 결제 길드의 한 주 승률 %(이긴 날 수 / 6)');
  for (final duelWin in [0.5, 0.65, 0.8]) {
    print('\n7일차 한 판 승률 ${(duelWin * 100).round()}%(결제 쪽)');
    print('  하루 젤리(1명) | 무료 참여 50%   70%          90%        | 결제 1명 한 주 젤리');
    for (final j in [0, 30, 100, 300]) {
      final cells = [
        for (final b in [0.5, 0.7, 0.9])
          run(jelly: j, actA: 0.95, actB: b, duelWin: duelWin),
      ];
      print(
        '  ${'$j'.padLeft(6)}         | '
        '${cells.map((x) => '${x.week.toStringAsFixed(0).padLeft(3)}% (${x.days.toStringAsFixed(1)})').join('   ')}'
        ' | ${cells.first.jelly.toStringAsFixed(0)}',
      );
    }
  }
}
