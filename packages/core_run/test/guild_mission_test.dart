import 'dart:convert';
import 'dart:io';

import 'package:core_run/core_run.dart';
import 'package:test/test.dart';

Map<String, dynamic> _read(String f) =>
    jsonDecode(File('../app/assets/data/$f').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  final guild = GuildConfig.fromJson(_read('guild.json'));
  final c = guild.mission;
  final run = RunConfig.fromJson(_read('run_config.json'));

  test('실데이터를 읽는다', () {
    expect(guild.createJellyCost, 500);
    expect(guild.createJellyCost % 10, 0, reason: '젤리 가격은 5·10 단위');
    expect(c.boardMults, hasLength(5));
    expect(c.waitSec, greaterThan(0));
  });

  test('하루 경계는 KST 09시다', () {
    // 2026-10-05 08:59 KST = 10-04 23:59 UTC → 아직 10-04
    expect(guildDayKey(DateTime.utc(2026, 10, 4, 23, 59)), '2026-10-04');
    expect(guildDayKey(DateTime.utc(2026, 10, 5)), '2026-10-05');
    expect(
      guildNextDayAt(DateTime.utc(2026, 10, 4, 23, 59)),
      DateTime.utc(2026, 10, 5),
    );
  });

  test('게시판은 길드원마다 다르고(같은 날 다시 열면 같다), 배율은 칸 순서대로', () {
    final a = guildMissionBoard(c, 'u1', '2026-10-05');
    final again = guildMissionBoard(c, 'u1', '2026-10-05');
    expect(a.map((s) => s.kind), again.map((s) => s.kind));
    expect(a.map((s) => s.mult), c.boardMults);
    // 여러 길드원 중 적어도 한 명은 목록이 다르다.
    final others = [
      for (var i = 2; i < 12; i++)
        guildMissionBoard(c, 'u$i', '2026-10-05').map((s) => s.kind).join(),
    ];
    expect(others.any((o) => o != a.map((s) => s.kind).join()), isTrue);
  });

  test('실패 보상 — 어려운 칸을 혼자 실패해도 쉬운 칸 성공보다 적다', () {
    double pay(double mult) {
      final o = guildMissionOutcome(c, total: 1, need: mult);
      return mult * o.factor;
    }

    expect(pay(0.8), 0.8, reason: '×0.8 은 혼자 성공');
    for (final m in c.boardMults.where((m) => m > 1)) {
      expect(pay(m), lessThan(pay(0.8)), reason: '×$m 혼자 실패');
    }
  });

  test('보상은 자기 사냥터 기준 · 돕는 사람은 절반 · 스테이지가 깊을수록 많다', () {
    final lo = guildMissionReward(c, run, stage: 1, mult: 1.8, factor: 1);
    final hi = guildMissionReward(c, run, stage: 500, mult: 1.8, factor: 1);
    final help = guildMissionReward(
      c,
      run,
      stage: 1,
      mult: 1.8,
      factor: 1,
      helper: true,
    );
    expect(hi.chitin, greaterThan(lo.chitin * 10));
    expect(help.chitin, closeTo(lo.chitin / 2, 1));
    expect(help.coins, c.helperCoins);
    expect(lo.coins, (c.coinBase * 1.8).round());
    expect(lo.fossil, (c.fossilBase * 1.8).round());
  });

  test('보상 자리 — 난이도·심연 층까지 재료에 들어간다 · 옛 기록(스테이지만)은 쉬움', () {
    int mats(int spot) =>
        guildMissionReward(c, run, stage: spot, mult: 1, factor: 1).chitin;
    expect(guildMissionSpot(stage: 1001), 1001);
    for (final (tier, floor) in [(0, 0), (1, 0), (2, 0), (3, 0), (3, 125)]) {
      final want =
          materialAmountMult(run, 1001, tier: tier, abyssFloor: floor) *
          run.exchangeKillsPerHour *
          c.baseHours /
          3;
      expect(
        mats(guildMissionSpot(stage: 1001, tier: tier, abyssFloor: floor)),
        want.round(),
        reason: '$tier·$floor',
      );
    }
    // DB 칸은 int4 — 심연 999층이어도 넘치지 않는다.
    expect(
      guildMissionSpot(stage: 1001, tier: 3, abyssFloor: 999),
      lessThan(1 << 31),
    );
  });

  test('예상 보상 = 서버 지급 함수(guildMissionReward + 버프)와 같은 값 · 버프는 재료·화석만', () {
    for (final mult in c.boardMults) {
      final exp = guildMissionExpected(
        c,
        run,
        stage: 350,
        mult: mult,
        bonus: 0.2,
      );
      final server = guildMissionBoost(
        guildMissionReward(c, run, stage: 350, mult: mult, factor: 1),
        0.2,
      );
      expect(exp.toJson(), server.toJson(), reason: '$mult');
    }
    final m = c.boardMults.last;
    final nb = guildMissionExpected(c, run, stage: 350, mult: m);
    final wb = guildMissionExpected(c, run, stage: 350, mult: m, bonus: 0.2);
    expect(wb.coins, nb.coins);
    expect(wb.chitin, greaterThan(nb.chitin));
    final h = guildMissionExpected(c, run, stage: 350, mult: m, helper: true);
    expect(h.coins, c.helperCoins);
    expect(h.chitin / nb.chitin, closeTo(c.helperRewardShare, 0.02));
  });

  test('부여 등급은 번 등급보다 높을 때만 보인다 · 모르는 id 는 무시', () {
    String rank(int n, String g) =>
        guildMemberRank(guild.memberRanks, n, given: g).rank.id;
    expect(rank(0, 'elite'), 'elite');
    expect(rank(10000, 'worker'), 'elder', reason: '번 등급을 깎지 않는다');
    expect(rank(600, ''), 'worker');
    expect(rank(600, 'nope'), 'worker');
  });
}
