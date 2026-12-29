import 'dart:convert';
import 'dart:io';

import 'package:core_battle/core_battle.dart';
import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:server/src/guild_store.dart';
import 'package:server/src/guild_war_actions.dart';
import 'package:server/src/guild_war_store.dart';
import 'package:test/test.dart';

DuelBug _bug(String id, [double scale = 1]) => DuelBug(
  id: id,
  name: id,
  speciesId: 'x',
  element: Element.wood,
  temperament: Temperament.steadfast,
  specialty: Specialty.grip,
  sizeMm: 60,
  maxHp: 150 * scale,
  atk: 60 * scale,
  def: 50 * scale,
  spd: 50 * scale,
);

void main() {
  late DateTime t;
  late Map<String, List<DuelBug>> teams;
  late MemoryGuildStore guilds;
  late MemoryGuildWarStore store;
  late GuildWarActions w;
  late GuildConfig cfg;
  late String ga, gb;

  setUp(() async {
    final j =
        jsonDecode(File('../app/assets/data/guild.json').readAsStringSync())
            as Map<String, dynamic>;
    (j['war'] as Map)['startWeek'] = '2026-10-05';
    cfg = GuildConfig.fromJson(j);
    t = DateTime.utc(2026, 10, 4, 12); // 대전 전 주 일요일 — 이때 가입
    guilds = MemoryGuildStore(clock: () => t);
    teams = {};
    store = MemoryGuildWarStore(
      clock: () => t,
      membersOf: (g) =>
          guilds.memberRows.values.where((m) => m.guildId == g).length,
      guildOf: (g) {
        final x = guilds.guilds[g];
        return x == null ? null : (tier: x.tier, gr: x.gr);
      },
    );
    w = GuildWarActions(
      guilds: guilds,
      store: store,
      config: cfg,
      now: () => t,
      teamOf: (u) async => teams[u],
      duelParams: const DuelParams(),
      addExp: guilds.addGuildExp,
    );
    Future<String> make(String name, String prefix) async {
      final g = (await guilds.insertGuild(
        name: name,
        lang: 'ko',
        leader: '${prefix}0',
        maxMembers: 20,
        joinMode: GuildJoinMode.open,
      ))!;
      for (var i = 0; i < 5; i++) {
        await guilds.insertMember(g.id, '$prefix$i', GuildRole.member);
      }
      store.knownGuilds.add(g.id);
      return g.id;
    }

    ga = await make('A길드', 'a');
    gb = await make('B길드', 'b');
  });

  String day(DateTime x) => guildDayKey(x);

  // /save 와 같은 순서: 저장본 → 인정 → 저장 → 점수. [jelly] = 이번 업로드에서 쓴 젤리.
  late Map<String, SaveGame> saves;
  setUp(() => saves = {});
  Future<void> tally(
    String u,
    String dayKey,
    Map<String, int> counts, {
    int jelly = 0,
    int fossil = 0,
  }) async {
    SaveGame have(SaveGame s, int j, int f) =>
        s.copyWith(materials: {MaterialKind.jelly: j, MaterialKind.fossil: f});
    final s = saves[u] ?? SaveGame.initial(createdAt: DateTime.utc(2026));
    final r = await w.creditTally(
      u,
      before: have(s, jelly, fossil),
      after: have(s, 0, 0),
      pet: null,
      dayKey: dayKey,
      counts: counts,
    );
    if (r == null) return;
    saves[u] = r.save;
    await w.addTally(u, r);
  }

  test('startWeek 전에는 열리지 않고 점수도 안 쌓인다', () async {
    await tally('a0', day(t), {'breedDone:10': 5});
    expect(store.scores, isEmpty);
    final (_, v) = await w.view('a0');
    expect(v['open'], false);
  });

  test('같은 업로드가 겹쳐도 앱 몫은 한 번 — 서버가 센 몫은 그대로 더한다', () async {
    t = DateTime.utc(2026, 10, 5, 3);
    final s = SaveGame.initial(createdAt: DateTime.utc(2026));
    final r = (await w.creditTally(
      'a0',
      before: s,
      after: s,
      pet: null,
      dayKey: day(t),
      counts: {'hatch:5': 4},
    ))!;
    await Future.wait([for (var i = 0; i < 5; i++) w.addTally('a0', r)]);
    expect(await store.myScore('2026-10-05', 'a0', 1), 20);
    await w.recordServerAction('a0', 'mission');
    await w.addTally('a0', r);
    expect(
      await store.myScore('2026-10-05', 'a0', 1),
      20 + (w.c.points['mission'] ?? 0),
    );
  });

  test('돌파 단계를 올렸다 내렸다 해도 하루 인정은 breakthroughMax 까지', () async {
    final five = [
      for (var i = 1; i <= 7; i++)
        if (w.c.dayDef(i)?.theme == 'train') i,
    ].single;
    t = DateTime.utc(2026, 10, 5 + five - 1, 0, 1);
    final bugs = [
      for (var i = 0; i < 30; i++)
        IndividualBug(
          id: 'b$i',
          speciesId: 'rhinoceros_beetle',
          element: Element.fire,
          sizeMm: 40,
          potential: 5,
          temperament: Temperament.steadfast,
          sex: Sex.male,
          stage: LifeStage.adult,
        ),
    ];
    var s = SaveGame.initial(
      createdAt: DateTime.utc(2026),
    ).copyWith(bugs: bugs);
    for (var i = 0; i < 6; i++) {
      final up = [
        for (final b in bugs) b.copyWith(breakthroughTier: i.isEven ? 4 : 0),
      ];
      final r = (await w.creditTally(
        'a0',
        before: s,
        after: s.copyWith(bugs: up),
        pet: const PetConfig(
          gradeAttackPct: {},
          gradeHpPct: {},
          stageMult: {},
          stageDurationsSec: {},
          breakthroughDurationsSec: [3600, 10800, 32400, 86400],
        ),
        dayKey: day(t),
        counts: {'breakthrough:80': 9999},
      ))!;
      s = r.save;
      await w.addTally('a0', r);
    }
    final g = w.c.guard;
    expect(
      await store.myScore('2026-10-05', 'a0', five),
      g.trainGrant + g.breakthroughMax + (g.trainPerHour / 60).ceil(),
    );
  });

  test('1일차(육성) — 주제에 맞는 행동만 · 누적 수라 두 번 더하지 않는다', () async {
    const wk = '2026-10-05';
    t = DateTime.utc(2026, 10, 5, 3); // 월 12시 KST = 1일차
    await tally('a0', day(t), {'hatch:5': 4, 'elite': 999});
    expect(await store.myScore(wk, 'a0', 1), 20);
    await tally('a0', day(t), {'hatch:5': 6});
    expect(await store.myScore(wk, 'a0', 1), 30);
    await tally('a1', day(t), {'synth': 2});
    expect(await store.myScore(wk, 'a1', 1), 20);
    // 결투는 1일차 주제가 아니다 · 길드 미션은 매일 센다(앱 집계와 더해진다).
    await w.recordServerAction('a0', 'duelWin');
    await w.recordServerAction('a0', 'mission');
    await tally('a0', day(t), {'hatch:5': 7});
    expect(await store.myScore(wk, 'a0', 1), 35 + cfg.war.points['mission']!);
  });

  test('위조한 수는 지난 시간·쓴 젤리만큼만 — 모자란 몫은 나중에 들어간다', () async {
    const wk = '2026-10-05';
    t = DateTime.utc(2026, 10, 5, 0, 1);
    await tally('a0', day(t), {'hatch:50': 1000000});
    final first = await store.myScore(wk, 'a0', 1);
    expect(first, inInclusiveRange(100, 250));
    // 젤리 1,000 을 쓴 것이 저장본에서 확인되면 그만큼.
    await tally('a0', day(t), {'hatch:50': 1000000}, jelly: 1000);
    expect(await store.myScore(wk, 'a0', 1), first + 1000);
    // 새 집계 없이도 시간이 지나면 미뤄 둔 몫이 들어간다.
    t = DateTime.utc(2026, 10, 5, 5, 1);
    await tally('a0', day(t), const {});
    expect(await store.myScore(wk, 'a0', 1), greaterThan(first + 1000));
    // 날이 바뀌면 처음부터.
    t = DateTime.utc(2026, 10, 6, 1);
    await tally('a0', day(t), const {});
    expect(await store.myScore(wk, 'a0', 2), 0);
    // 제련은 화석을 아무리 많이 썼다고 해도 망치질할 시간만큼.
    await tally('a0', day(t), {'forge:9': 99999999}, fossil: 99999999);
    expect(
      await store.myScore(wk, 'a0', 2),
      cfg.war.guard.grant + cfg.war.guard.forgePerHour,
    );
  });

  test('4일차 결투 승리·6일차 보스 공격은 서버가 센다', () async {
    t = DateTime.utc(2026, 10, 8, 3); // 목 = 4일차
    for (var i = 0; i < 9; i++) {
      await w.recordServerAction('a0', 'duelWin');
    }
    expect(await store.myScore('2026-10-05', 'a0', 4), 270);
    await tally('a0', day(t), {'duelWin': 99}); // 앱이 보낸 결투 수는 무시
    expect(await store.myScore('2026-10-05', 'a0', 4), 270);
  });

  test('매칭 — 5명 이상 두 길드가 붙고, 7일차에 결과·등급점·보상', () async {
    t = DateTime.utc(2026, 10, 5, 3);
    final (_, v) = await w.view('a0');
    expect((v['match'] as Map)['opponent'], 'B길드');
    // 상대 문장 — 고른 적 없으면 null(앱이 opponentId 해시로 기본 문장), 고르면 그 값.
    expect((v['match'] as Map)['opponentId'], gb);
    expect((v['match'] as Map)['opponentEmblem'], isNull);
    await guilds.updateGuild(gb, {'emblem': 9});
    final (_, v2) = await w.view('a0');
    expect((v2['match'] as Map)['opponentEmblem'], 9);
    // A 가 1·2·4·5·6일차(1+2+3+3+4 = 13), B 가 3일차(2)를 이긴다. 7일차(6)는 누가 이겨도 A 승.
    await tally('a0', day(t), {'breedDone:10': 5});
    await tally('b1', day(t), {'breedDone:10': 1});
    t = DateTime.utc(2026, 10, 6, 3);
    await tally('a0', day(t), {'forge:3': 100}, fossil: 100);
    await tally('b1', day(t), {'forge:3': 20}, fossil: 20);
    t = DateTime.utc(2026, 10, 7, 3);
    await tally('b0', day(t), {'zoneClear': 2});
    await tally('b1', day(t), {'elite': 1});
    t = DateTime.utc(2026, 10, 8, 3);
    await w.recordServerAction('a0', 'duelWin');
    t = DateTime.utc(2026, 10, 9, 3);
    await tally('a0', day(t), {'trainStep:5': 1});
    t = DateTime.utc(2026, 10, 10, 3);
    await w.recordServerAction('a0', 'bossAttack');
    // 7일차(일 09시 KST 이후).
    t = DateTime.utc(2026, 10, 11, 3);
    final (_, r) = await w.view('a0');
    final res = r['result'] as Map;
    expect(res['won'], true);
    expect(res['draw'], false);
    expect(res['points'], greaterThan(res['theirPoints'] as int));
    expect(
      (res['points'] as int) + (res['theirPoints'] as int),
      21,
      reason: '무승부 없음 — 날마다 한쪽이 승점을 가져간다',
    );
    expect(guilds.guilds[ga]!.gr, cfg.war.grWin);
    expect(guilds.guilds[gb]!.gr, 0, reason: '0 아래로는 내려가지 않는다');
    // 결과는 한 번만 — 다시 봐도 등급점이 안 바뀐다.
    await w.view('b0');
    expect(guilds.guilds[ga]!.gr, cfg.war.grWin);

    final (st, out, jelly) = await w.claim('a0');
    expect(st, 200);
    expect(jelly, cfg.war.tiers.first.jelly);
    expect(out['coins'], cfg.war.tiers.first.coins);
    expect((await w.claim('a0')).$1, 409, reason: '한 번만');
    expect(out['fossil'], cfg.war.tiers.first.fossil);
    // 진 쪽 — 3일을 채운 b1 은 패자 표(젤리 없음), 하루만 한 b0 은 못 받는다.
    int? gotFossil;
    final (st2, lose, loseJelly) = await w.claim(
      'b1',
      deliver: (_, fossil) async => gotFossil = fossil,
    );
    expect(st2, 200);
    expect(loseJelly, 0);
    expect(gotFossil, cfg.war.tiers.first.loseFossil);
    expect(lose['coins'], cfg.war.tiers.first.loseCoins);
    expect((await w.claim('b0')).$1, 409, reason: '하루만 참여');
    // 점수를 안 낸 사람은 못 받는다.
    expect((await w.claim('a4')).$1, 409);
  });

  test('주중에 들어온 사람은 그 주 보상을 못 받는다', () async {
    t = DateTime.utc(2026, 10, 5, 3);
    await guilds.insertMember(ga, 'late', GuildRole.member);
    await tally('late', day(t), {'breedDone:10': 1});
    t = DateTime.utc(2026, 10, 11, 3);
    await w.view('late');
    expect((await w.claim('late')).$1, 409);
  });

  test('상대가 없으면 야생 길드 — 하루 동안 점수가 차오르고 7일차는 실제 결투', () async {
    for (var i = 0; i < 5; i++) {
      await guilds.deleteMember('b$i');
      teams['a$i'] = [_bug('a$i')];
    }
    Future<Map> look() async => (await w.view('a0')).$2['match'] as Map;
    t = DateTime.utc(2026, 10, 5, 0, 1);
    final early = await look();
    expect(early['virtual'], true);
    expect(cfg.war.wild.guilds.map((g) => g.id), contains(early['wild']));
    expect(early['opponentEmblem'], isNotNull);
    expect((early['theirs'] as List).first, 0, reason: '하루가 막 시작했다');
    // 하루 동안 줄지 않고, 지난날은 그대로다.
    var last = 0;
    for (var h = 1; h < 24; h += 3) {
      t = DateTime.utc(2026, 10, 5, h);
      final now = ((await look())['theirs'] as List).first as int;
      expect(now, greaterThanOrEqualTo(last));
      last = now;
    }
    t = DateTime.utc(2026, 10, 11, 3);
    final (_, r) = await w.view('a0');
    expect(((r['match'] as Map)['theirs'] as List).first, last);
    final pairs = (r['result'] as Map)['pairs'] as List;
    expect(pairs, hasLength(5));
    expect(pairs.every((p) => (p as Map)['wild'] == 'x'), isTrue);
    expect((r['result'] as Map)['won'], isFalse, reason: '아무도 점수를 안 냈다');
  });

  test('인원 보너스 — 한 명마다 +10%', () async {
    t = DateTime.utc(2026, 10, 5, 3);
    for (final u in ['a0', 'a1', 'a2']) {
      await tally(u, day(t), {'breedDone:10': 1});
    }
    final m = (await w.view('a0')).$2['match'] as Map;
    expect((m['mine'] as List).first, 39);
    expect((m['mineMembers'] as List).first, 3);
  });

  test('지난주 점수가 3배 넘게 차이 나면 붙지 않고 야생 길드를 만난다', () async {
    store.scores['2026-10-05|$ga|a0|1'] = 1000;
    store.scores['2026-10-05|$gb|b0|1'] = 100;
    t = DateTime.utc(2026, 10, 12, 3);
    final m = (await w.view('a0')).$2['match'] as Map;
    expect(m['virtual'], true);
  });

  test('인원 미달이면 매칭하지 않는다', () async {
    for (final u in ['a2', 'a3', 'a4']) {
      await guilds.deleteMember(u);
    }
    t = DateTime.utc(2026, 10, 5, 3);
    final (_, v) = await w.view('a0');
    expect(v['match'], isNull);
  });

  test('직전 주 상대는 피한다 — 다른 후보가 없으면 다시 붙는다', () async {
    // C 길드(5명) 추가 — 등급점이 멀어 원래라면 B 가 먼저 뽑힌다.
    final gc = (await guilds.insertGuild(
      name: 'C길드',
      lang: 'ko',
      leader: 'c0',
      maxMembers: 20,
      joinMode: GuildJoinMode.open,
    ))!.id;
    for (var i = 0; i < 5; i++) {
      await guilds.insertMember(gc, 'c$i', GuildRole.member);
    }
    store.knownGuilds.add(gc);
    await guilds.updateGuild(gc, {'gr': 500});

    t = DateTime.utc(2026, 10, 5, 3); // 1주차
    final (_, w1) = await w.view('a0');
    expect((w1['match'] as Map)['opponent'], 'B길드');
    await w.view('c0'); // C 는 상대가 없어 가상

    t = DateTime.utc(2026, 10, 12, 3); // 2주차 — A 가 먼저 조회
    final (_, w2) = await w.view('a0');
    expect((w2['match'] as Map)['opponent'], 'C길드', reason: 'B 는 직전 상대');

    // 3주차: 후보가 직전 상대(C)뿐이면 가상 길드 대신 다시 붙는다.
    for (var i = 0; i < 5; i++) {
      await guilds.deleteMember('b$i');
    }
    t = DateTime.utc(2026, 10, 19, 3);
    final (_, w3) = await w.view('a0');
    expect((w3['match'] as Map)['opponent'], 'C길드');
  });

  test('하루 점수가 같으면 그날 점수 낸 인원이 많은 쪽 → 같으면 먼저 도달한 쪽', () async {
    t = DateTime.utc(2026, 10, 5, 1);
    await w.view('a0');
    // 1일차: 합은 30 으로 같지만 B 는 세 명이 냈다(인원 보너스 ×1.3 대 ×1.1) → B.
    await tally('a0', day(t), {'breedDone:10': 3});
    for (final u in ['b0', 'b1', 'b2']) {
      await tally(u, day(t), {'breedDone:10': 1});
    }
    // 2일차: 둘 다 한 명이 5점 — A 가 먼저.
    t = DateTime.utc(2026, 10, 6, 1);
    await tally('a0', day(t), {'forge:0': 100}, fossil: 100);
    t = DateTime.utc(2026, 10, 6, 2);
    await tally('b0', day(t), {'forge:0': 100}, fossil: 100);
    t = DateTime.utc(2026, 10, 11, 3);
    final (_, r) = await w.view('a0');
    final days = (r['result'] as Map)['days'] as List;
    expect(days[0], 1, reason: '인원 많은 B');
    expect(days[1], 0, reason: '먼저 도달한 A');
    expect(days.every((d) => d == 0 || d == 1), isTrue, reason: '무승부 없음');
  });

  test('7일차에 아무도 안 열었으면 다음 주 조회·수령 때 지난주를 판정한다', () async {
    t = DateTime.utc(2026, 10, 5, 3);
    await w.view('a0'); // 매칭만
    await tally('a0', day(t), {'breedDone:10': 5});
    await tally('b0', day(t), {'breedDone:10': 1});
    for (final d in [2, 3]) {
      store.scores['2026-10-05|$ga|a0|$d'] = 5;
      store.scores['2026-10-05|$gb|b0|$d'] = 1;
    }
    // 7일차를 건너뛰고 다음 주 월요일에 바로 수령.
    t = DateTime.utc(2026, 10, 12, 3);
    final m = await store.matchOf('2026-10-05', ga);
    expect(m!.result, isNull);
    final (st, _, _) = await w.claim('a0');
    expect(st, 200, reason: '수령하면서 지난주 경기를 판정한다');
    expect((await store.matchOf('2026-10-05', ga))!.result, isNotNull);
    final (_, v) = await w.view('b0');
    expect((v['lastWeek'] as Map)['eligible'], true);
  });

  test('판정은 한 번만 맡는다 — 다른 요청이 판정 중이면 계산하지 않는다', () async {
    t = DateTime.utc(2026, 10, 5, 3);
    await w.view('a0');
    final m = await store.matchOf('2026-10-05', ga);
    expect(await store.tryLockResolve(m!.id), isTrue);
    t = DateTime.utc(2026, 10, 11, 3);
    final (_, v) = await w.view('a0');
    expect(v['result'], isNull, reason: '판정 중 — 결과를 다시 계산하지 않는다');
    expect(guilds.guilds[ga]!.gr, 0);
  });

  test('7일차 대결은 그 주 월 09시 전에 가입한 길드원만(용병 차단)', () async {
    for (var i = 0; i < 5; i++) {
      teams['a$i'] = [_bug('a$i')];
      teams['b$i'] = [_bug('b$i')];
    }
    t = DateTime.utc(2026, 10, 5, 3);
    await w.view('a0');
    // 수요일에 센 용병이 A 에 들어온다.
    t = DateTime.utc(2026, 10, 7, 3);
    await guilds.insertMember(ga, 'merc', GuildRole.member);
    teams['merc'] = [_bug('merc', 50)];
    t = DateTime.utc(2026, 10, 11, 3);
    final (_, r) = await w.view('a0');
    final pairs = (r['result'] as Map)['pairs'] as List;
    expect(pairs, hasLength(5));
    expect(pairs.any((p) => (p as Map)['me'] == 'merc'), isFalse);
  });

  test('같은 날 길드를 옮기면 이미 넣은 점수는 새 길드에 다시 안 들어간다', () async {
    t = DateTime.utc(2026, 10, 5, 3);
    await tally('a0', day(t), {'breedDone:10': 10});
    await guilds.deleteMember('a0');
    await guilds.insertMember(gb, 'a0', GuildRole.member);
    await tally('a0', day(t), {'breedDone:10': 12});
    final b = await store.dayStats('2026-10-05', gb);
    expect(b[0].total, 20, reason: '새로 한 두 번만');
  });

  group('작전 카드', () {
    Future<Map> match(String u) async => (await w.view(u)).$2['match'] as Map;
    setUp(() async {
      await guilds.setRole('a0', GuildRole.leader);
      await guilds.setRole('b0', GuildRole.leader);
      t = DateTime.utc(2026, 10, 5, 3);
      await w.view('a0'); // 매칭
    });

    test('길드장·부길드장만 · 시작된 날은 못 건다 · 종류마다 한 장(옮길 수 있다)', () async {
      expect((await w.setCard('a1', 2, 'focus')).$1, 403);
      await guilds.setRole('a1', GuildRole.deputy);
      expect((await w.setCard('a1', 2, 'focus')).$1, 200);
      expect((await w.setCard('a0', 1, 'stakes')).$1, 400);
      expect((await w.setCard('a0', 7, 'stakes')).$1, 400);
      expect((await w.setCard('a0', 3, 'nope')).$1, 400);
      // 아직 시작 안 한 날이면 옮긴다.
      expect((await w.setCard('a0', 3, 'focus')).$1, 200);
      expect((await match('a0'))['mineCards'], [
        null,
        null,
        'focus',
        null,
        null,
        null,
      ]);
      t = DateTime.utc(2026, 10, 7, 3); // 3일차 — 이미 쓴 카드
      expect((await w.setCard('a0', 3, null)).$2['error'], 'too_late');
      expect((await w.setCard('a0', 5, 'focus')).$2['error'], 'card_used');
    });

    test('상대 카드는 그날이 시작돼야 보인다', () async {
      await w.setCard('b0', 3, 'stakes');
      expect((await match('a0'))['theirCards'], everyElement(isNull));
      t = DateTime.utc(2026, 10, 7, 3);
      expect((await match('a0'))['theirCards'][2], 'stakes');
    });

    test('집중 +20% · 방해는 상대 카드를 없앤다', () async {
      await w.setCard('a0', 2, 'focus');
      t = DateTime.utc(2026, 10, 6, 3);
      await w.recordServerAction('a0', 'mission'); // 20
      expect((await match('a0'))['mine'][1], (20 * 1.1 * 1.2).floor());
      store.planRows['2026-10-05|$gb'] = const GuildWarPlan(
        cards: {2: 'disrupt'},
      );
      expect((await match('a0'))['mine'][1], 22);
    });

    test('승부수 — 그날 이긴 쪽이 승점 +2(합은 홀수로 남는다)', () async {
      await w.setCard('a0', 2, 'stakes');
      t = DateTime.utc(2026, 10, 6, 3);
      await w.recordServerAction('b0', 'mission');
      t = DateTime.utc(2026, 10, 11, 3);
      final r = (await w.view('b0')).$2['result'] as Map;
      expect((r['points'] as int) + (r['theirPoints'] as int), 23);
    });

    test('이긴 길드는 다음 주에 승리 깃발', () async {
      t = DateTime.utc(2026, 10, 11, 3);
      final won = ((await w.view('a0')).$2['result'] as Map)['won'];
      t = DateTime.utc(2026, 10, 12, 3);
      final m = await match('a0');
      expect(m['flag'], won);
      expect(m['opponentFlag'], !(won as bool));
    });
  });

  test('오늘의 작전 — 길드장·부길드장이 쓰고 우리 길드만 본다 · 다음 주엔 비운다', () async {
    await guilds.setRole('a0', GuildRole.leader);
    t = DateTime.utc(2026, 10, 6, 3); // 2일차
    await w.view('a0');
    Future<Object?> note(String u) async =>
        ((await w.view(u)).$2['match'] as Map)['note'];
    expect((await w.setNote('a1', 'x')).$1, 403);
    expect((await w.setNote('a0', 'x' * 101)).$1, 400);
    expect((await w.setNote('a0', ' 사냥에 집중! ')).$1, 200);
    expect(await note('a1'), {'body': '사냥에 집중!', 'by': 'a0', 'day': 2});
    expect(await note('b0'), isNull);
    await w.setNote('a0', ' ');
    expect(await note('a1'), isNull);
    await w.setNote('a0', '남는 글');
    t = DateTime.utc(2026, 10, 12, 3);
    expect(await note('a1'), isNull);
  });

  test('7일차 출전 순서 — 정한 순서대로, 안 정한 사람은 전투력 순으로 뒤에', () async {
    for (var i = 0; i < 5; i++) {
      teams['a$i'] = [_bug('a$i', 1 + i * 0.1)];
      teams['b$i'] = [_bug('b$i')];
    }
    await guilds.setRole('a0', GuildRole.leader);
    t = DateTime.utc(2026, 10, 5, 3);
    await w.view('a0');
    expect((await w.setLineup('a1', ['a1'])).$1, 403);
    expect((await w.setLineup('a0', ['a1', 'zz', 'a0', 'a1'])).$1, 200);
    t = DateTime.utc(2026, 10, 11, 3);
    expect((await w.setLineup('a0', [])).$2['error'], 'too_late');
    final pairs = ((await w.view('a0')).$2['result'] as Map)['pairs'] as List;
    final nick = {
      for (final m in guilds.memberRows.values) m.userId: m.nickname,
    };
    expect(
      [for (final p in pairs) (p as Map)['me']],
      [
        for (final u in ['a1', 'a0', 'a4', 'a3', 'a2']) nick[u],
      ],
    );
  });

  test('GUILD_WAR_START_WEEK — 월요일이면 덮고, 아니면 무시', () {
    final logs = <String>[];
    final c2 = guildConfigWithStartWeekEnv(cfg, '2026-10-12', log: logs.add);
    expect(c2.war.startWeek, '2026-10-12');
    expect(c2.war.dayPoints, cfg.war.dayPoints);
    expect(
      guildConfigWithStartWeekEnv(
        cfg,
        '2026-10-13',
        log: logs.add,
      ).war.startWeek,
      cfg.war.startWeek,
      reason: '화요일',
    );
    expect(
      guildConfigWithStartWeekEnv(
        cfg,
        '2026-02-30',
        log: logs.add,
      ).war.startWeek,
      cfg.war.startWeek,
    );
    expect(
      guildConfigWithStartWeekEnv(cfg, null).war.startWeek,
      cfg.war.startWeek,
    );
    expect(logs.where((l) => l.contains('무시')), hasLength(2));
  });
}
