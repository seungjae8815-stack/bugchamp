import 'dart:io' show stderr;
import 'dart:math' as math;

import 'package:core_battle/core_battle.dart';
import 'package:core_models/core_models.dart'
    show ChatRules, Element, MaterialKind, Temperament;
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';

import 'guild_actions.dart' show GuildResult, guildUndo;
import 'guild_store.dart';
import 'guild_war_store.dart';

const _kDay = 'gwD',
    _kProven = 'gwP',
    _kClaimed = 'gwC',
    _kCredited = 'gwS',
    _kBroke = 'gwB';

/// 하루 한도 없음 — DB 함수(`guild_war_add_v2`)의 한도 칸에 넘기는 값.
const _kNoCap = 1 << 30;

/// [GuildWarActions.creditTally] 결과 — [save] 를 저장한 뒤 [add] 점을 넣는다.
class GuildWarCredit {
  const GuildWarCredit({
    required this.save,
    required this.week,
    required this.day,
    required this.guildId,
    required this.add,
    required this.total,
  });
  final SaveGame save;
  final String week;
  final int day;
  final String? guildId;
  final int add;

  /// 그날 인정한 앱 몫 누적([add] 포함) — DB 는 이 값까지만 채운다.
  final int total;
}

/// 저장본 [before] 과 이번 업로드 [after] 를 견줘 확인되는 점수 — `sure` 쓴 젤리·화석과 오른 등급 · `broke` 오른 돌파.
/// 돌파 단계는 기기가 정하는 값이라 내렸다 올리면 끝없이 는다 — 부르는 쪽이 하루 합을 [GuildWarGuard.breakthroughMax] 로 묶는다.
({int sure, int broke}) guildWarProven(
  GuildWarConfig c,
  String theme,
  SaveGame before,
  SaveGame after,
  PetConfig? pet,
) {
  int spent(MaterialKind k) =>
      math.max(0, before.materialCount(k) - after.materialCount(k));
  if (theme == 'forge') {
    return (
      sure: (spent(MaterialKind.fossil) * c.forgePoints(9)).ceil(),
      broke: 0,
    );
  }
  if (theme != 'breed' && theme != 'train') return (sure: 0, broke: 0);
  var out = spent(MaterialKind.jelly);
  var broke = 0;
  final old = {for (final b in before.bugs) b.id: b};
  for (final b in after.bugs) {
    final p = old[b.id];
    if (p == null) continue;
    if (theme == 'breed') {
      out += math.max(0, b.potential - p.potential) * (c.points['synth'] ?? 0);
    } else if (pet != null) {
      for (var tier = p.breakthroughTier; tier < b.breakthroughTier; tier++) {
        if (tier >= pet.maxTier) break;
        broke += pet.breakthroughJelly(
          Duration(seconds: pet.breakthroughDuration(tier)),
        );
      }
    }
  }
  return (sure: out, broke: broke);
}

/// 그날 [elapsed] 만큼 지났을 때 인정하는 최대 점수([GuildWarGuard]).
int guildWarAllowed(
  GuildWarConfig c,
  String theme,
  SaveGame s, {
  required Duration elapsed,
  required int proven,
}) {
  final g = c.guard;
  final h = math.max(0, elapsed.inMinutes) / 60;
  return switch (theme) {
    // 칸마다: 그날 시작 전에 넣어 둔 것 하나(전설 부화 50 · 산란 80) + 시간당.
    'breed' =>
      g.grant +
          s.incubatorCapacity * (50 + (g.hatchPerHour * h).ceil()) +
          s.breedingCapacity * (80 + (g.breedPerHour * h).ceil()) +
          proven,
    'train' => g.trainGrant + (g.trainPerHour * h).ceil() + proven,
    'hunt' => g.grant + (g.huntPerHour * h).ceil(),
    // 화석은 기기가 정하는 값이라 쓴 양만 믿으면 끝이 없다 — 망치질할 수 있는 시간으로도 묶는다.
    'forge' => g.grant + math.min(proven, (g.forgePerHour * h).ceil()),
    _ => 0,
  };
}

/// 길드전(docs/design_guild.md §4) — 점수 기록 · 매칭 · 7일차 결투 · 결과 · 보상.
///
/// cron 이 없다: 매칭은 그 주 첫 조회 때, 결과는 7일차 첫 조회 때 한 번 적는다(DB 가 `result is null`
/// 조건으로 두 번 적히지 않게 막는다 — 등급점도 한 번만 바뀐다). 7일차에 아무도 안 열었으면
/// **다음 주 조회·수령 때** 지난주 경기를 판정한다. 판정은 계산 **전에** 판정 표시를 잡아
/// (`tryLockResolve`) 동시에 여러 요청이 결투 30판을 돌리지 않게 한다.
class GuildWarActions {
  GuildWarActions({
    required this.guilds,
    required this.store,
    required this.config,
    required this.now,
    required this.teamOf,
    required this.duelParams,
    required this.addExp,
    this.rules = const ChatRules(),
  });

  final GuildStore guilds;
  final GuildWarStore store;
  final GuildConfig config;
  final ChatRules rules;
  final DateTime Function() now;

  /// 결투 방어팀(서버 편성 검증을 거친 것). 없으면 null — 7일차에 짝이 되지 않는다.
  final Future<List<DuelBug>?> Function(String userId) teamOf;
  final DuelParams duelParams;
  final Future<void> Function(String guildId, int exp) addExp;

  GuildWarConfig get c => config.war;

  static GuildResult _err(String code, [int status = 409]) =>
      (status, {'error': code});

  String _dayKey(DateTime t) =>
      guildDayKey(t, anchorHour: config.mission.dayAnchorHourKst);

  // ── 점수 ──

  /// 앱이 60초 업로드에 실어 보낸 **그날 누적 행동 수**([counts]) 중 인정할 만큼을 정한다. 하루 한도는 없고
  /// [GuildWarGuard] 를 넘는 몫은 **버리지 않고 미뤄 둔다** — 시간이 지나거나 쓴 젤리가 확인되면 다음 업로드에 들어간다.
  /// 결투·보스 날은 무시한다(서버가 확정 결과로 센다). 더할 것도 적을 것도 없으면 null.
  ///
  /// 기록은 서버 소유 `ofr`(gwD 날 · gwP 확인된 몫 · gwC 앱이 센 점수 · gwS 이미 넣은 점수) — [GuildWarCredit.save] 를
  /// 저장한 **뒤에** [addTally] 를 부른다(먼저 넣으면 저장이 실패했을 때 다음 업로드에 한 번 더 들어간다).
  Future<GuildWarCredit?> creditTally(
    String userId, {
    required SaveGame before,
    required SaveGame after,
    required PetConfig? pet,
    String? dayKey,
    Map<String, int> counts = const {},
  }) async {
    final t = now().toUtc();
    final week = guildWeekKey(t);
    if (!c.openOn(week)) return null;
    final today = _dayKey(t);
    final o = after.offers;
    final same = o[_kDay] == today;
    final sent = dayKey == today && counts.isNotEmpty;
    // 오늘 한 번도 집계를 보내지 않은 사람(길드 없음)은 아무것도 하지 않는다 — 60초마다 도는 길이다.
    if (!same && !sent) return null;
    final day = guildWarDayIndex(t, guildWeekStart(t));
    final theme = c.dayDef(day)?.theme;
    if (theme == null || !GuildWarConfig.appCounted(theme)) return null;
    int read(String k) => same ? int.tryParse(o[k] ?? '') ?? 0 : 0;
    final seen = guildWarProven(c, theme, before, after, pet);
    final sure = read(_kProven) + seen.sure;
    final broke = math.min(read(_kBroke) + seen.broke, c.guard.breakthroughMax);
    final claimed = math.max(
      read(_kClaimed),
      sent ? c.dayScore(day, counts) : 0,
    );
    final credited = read(_kCredited);
    final allowed = guildWarAllowed(
      c,
      theme,
      after,
      elapsed: t.difference(guildWeekStart(t).add(Duration(days: day - 1))),
      proven: sure + broke,
    );
    var add = math.max(0, math.min(claimed, allowed) - credited);
    String? guildId;
    if (add > 0) {
      guildId = (await guilds.membershipOf(userId))?.guildId;
      if (guildId == null) add = 0;
    }
    if (claimed > allowed && claimed != read(_kClaimed)) {
      stderr.writeln('[guild/warGuard] $userId $theme $claimed > $allowed');
    }
    return GuildWarCredit(
      save: after.copyWith(
        offers: {
          ...o,
          _kDay: today,
          _kProven: '$sure',
          _kBroke: '$broke',
          _kClaimed: '$claimed',
          _kCredited: '${credited + add}',
        },
      ),
      week: week,
      day: day,
      guildId: guildId,
      add: add,
      total: credited + add,
    );
  }

  Future<void> addTally(String userId, GuildWarCredit r) async {
    final g = r.guildId;
    if (g == null || r.add <= 0) return;
    await store.setAppTotal(r.week, g, userId, r.day, r.total);
  }

  /// 서버가 확정한 행동(결투 승리·보스 공격·길드 미션 성공과 도움) — 그날 주제일 때만.
  Future<void> recordServerAction(String userId, String action) async {
    final t = now().toUtc();
    final week = guildWeekKey(t);
    if (!c.openOn(week)) return;
    final day = guildWarDayIndex(t, guildWeekStart(t));
    final def = c.dayDef(day);
    final pts = c.points[action] ?? 0;
    if (def == null || pts <= 0) return;
    if (!GuildWarConfig.actionOn(def.theme, action)) return;
    final mine = await guilds.membershipOf(userId);
    if (mine == null) return;
    await store.addScore(week, mine.guildId, userId, day, pts, _kNoCap);
  }

  // ── 조회 ──

  Future<GuildResult> view(String userId) async {
    final mine = await guilds.membershipOf(userId);
    if (mine == null) return _err('not_in_guild');
    final g = await guilds.guild(mine.guildId);
    if (g == null) return _err('not_in_guild');
    final t = now().toUtc();
    final week = guildWeekKey(t);
    final start = guildWeekStart(t);
    final base = <String, dynamic>{
      'week': week,
      'open': c.openOn(week),
      'startWeek': c.startWeek,
      'tier': c.tierOf(g.gr).id,
      'gr': g.gr,
      'now': t.toIso8601String(),
      'endsAt': start.add(const Duration(days: 7)).toIso8601String(),
      'lastWeek': await _rewardInfo(userId, mine, t, current: false),
    };
    if (!c.openOn(week)) return (200, base);
    final day = guildWarDayIndex(t, start);
    final m = await store.match(
      week,
      g.id,
      c.minMembers,
      // 직전 상대 회피(2026-10-01 사장님 요청) — 같은 상대와 2주 연속 붙지 않게.
      prevWeek: guildWeekKey(t.subtract(const Duration(days: 7))),
      maxRatio: c.matchMaxRatio,
    );
    if (m == null) {
      return (
        200,
        {...base, 'day': day, 'match': null, 'minMembers': c.minMembers},
      );
    }
    final result = day >= 7 ? await _resolve(m) : m.result;
    final a = m.sideA(g.id);
    final oppId = a ? m.guildB : m.guildA;
    final opp = oppId == null ? null : await guilds.guild(oppId);
    final plans = await _plans(m);
    final mineDays = await _days(m, plans, a: a, at: t);
    final oppDays = await _days(m, plans, a: !a, at: t);
    final myPlan = a ? plans.a : plans.b;
    final oppPlan = a ? plans.b : plans.a;
    final prevWeek = guildWeekKey(t.subtract(const Duration(days: 7)));
    final note = await store.note(week, g.id);
    final wild = oppId == null ? c.wild.guildFor(_seed(m)) : null;
    final def = c.dayDef(day);
    return (
      200,
      {
        ...base,
        'day': day,
        'theme': def?.theme,
        'myToday': await store.myScore(week, userId, day),
        // 보상 자격 — 1~6일차 중 점수를 낸 날 수 / 필요한 날 수.
        'myDays': await store.scoredDays(week, g.id, userId),
        'needDays': c.rewardMinDays,
        'match': {
          'opponent': opp?.name,
          // 상대 문장 — null 이면 앱이 [opponentId] 해시로 기본 문장.
          'opponentId': opp?.id,
          'opponentEmblem': opp?.emblem ?? wild?.emblem,
          'virtual': oppId == null,
          // 야생 길드 id — 이름은 앱이 guild.json 에서 자기 언어로 읽는다.
          'wild': ?wild?.id,
          'mine': [for (final d in mineDays) d.total],
          'theirs': [for (final d in oppDays) d.total],
          'mineMembers': [for (final d in mineDays) d.members],
          'theirMembers': [for (final d in oppDays) d.members],
          // 1~6일차 카드. 상대 카드는 **시작된 날만** 보낸다(미리 보이면 작전이 아니다).
          'mineCards': [for (var d = 1; d <= 6; d++) myPlan.cards[d]],
          'theirCards': [
            for (var d = 1; d <= 6; d++) d <= day ? oppPlan.cards[d] : null,
          ],
          'lineup': myPlan.lineup,
          'note': ?(note == null
              ? null
              : {'body': note.body, 'by': note.by, 'day': note.day}),
          'canPlan': mine.role.canPlanWar,
          // 지난주 승리 깃발(표시만).
          'flag': await _wonIn(prevWeek, g.id),
          'opponentFlag': oppId != null && await _wonIn(prevWeek, oppId),
        },
        if (result != null) 'result': _relative(result, a),
        'reward': result == null
            ? null
            : await _rewardInfo(userId, mine, t, current: true),
      },
    );
  }

  /// 결과를 "내 길드 기준"으로 뒤집는다(A/B → 우리/상대).
  Map<String, dynamic> _relative(Map<String, dynamic> r, bool a) {
    int w(int x) => x < 0 ? -1 : (a ? x : 1 - x);
    return {
      'points': a ? r['pointsA'] : r['pointsB'],
      'theirPoints': a ? r['pointsB'] : r['pointsA'],
      'won': w((r['winner'] as num).toInt()) == 0,
      // 2026-10-05~ 무승부 없음(승점 합 홀수 · 하루 동점도 갈린다). 앱 호환으로 키만 남긴다.
      'draw': false,
      'clash': a ? r['clashA'] : r['clashB'],
      'theirClash': a ? r['clashB'] : r['clashA'],
      'days': [
        for (final d in (r['dayWinners'] as List)) w((d as num).toInt()),
      ],
      'pairs': [
        for (final p in (r['pairs'] as List? ?? const []))
          {
            'me': (p as Map)[a ? 'a' : 'b'],
            'them': p[a ? 'b' : 'a'],
            'wild': ?p['wild'],
            'won': a ? p['winA'] == true : p['winA'] == false,
          },
      ],
    };
  }

  static int _seed(GuildWarMatch m) => fnv1a32('war|${m.id}');

  Future<bool> _wonIn(String week, String guildId) async {
    final m = await store.matchOf(week, guildId);
    final w = (m?.result?['winner'] as num?)?.toInt();
    return w != null && w == (m!.sideA(guildId) ? 0 : 1);
  }

  /// 양쪽 작전. 야생 길드는 카드를 쓰지 않는다.
  Future<({GuildWarPlan a, GuildWarPlan b})> _plans(GuildWarMatch m) async {
    final p = await store.plans(m.week, [m.guildA, ?m.guildB]);
    return (
      a: p[m.guildA] ?? const GuildWarPlan(),
      b: p[m.guildB] ?? const GuildWarPlan(),
    );
  }

  /// 작전을 바꿀 수 있나 — 길드장·부길드장, 이번 주 대전이 있을 때. 오류면 [error].
  Future<({GuildResult? error, String week, String guildId, int day})> _planner(
    String userId,
  ) async {
    final t = now().toUtc();
    final week = guildWeekKey(t);
    final day = guildWarDayIndex(t, guildWeekStart(t));
    final mine = await guilds.membershipOf(userId);
    final gid = mine?.guildId ?? '';
    GuildResult? error;
    if (mine == null) {
      error = _err('not_in_guild');
    } else if (!mine.role.canPlanWar) {
      error = _err('forbidden', 403);
    } else if (!c.openOn(week) || await store.matchOf(week, gid) == null) {
      error = _err('no_match');
    }
    return (error: error, week: week, guildId: gid, day: day);
  }

  /// 작전 카드 걸기([card] null = 빼기) — 그날이 시작되기 전까지.
  Future<GuildResult> setCard(String userId, int day, String? card) async {
    if (day < GuildWarCard.firstDay ||
        day > GuildWarCard.lastDay ||
        (card != null && !GuildWarCard.all.contains(card))) {
      return _err('bad_request', 400);
    }
    final p = await _planner(userId);
    if (p.error != null) return p.error!;
    if (day <= p.day) return _err('too_late');
    final ok = await store.setCard(
      p.week,
      p.guildId,
      day,
      card,
      minDay: p.day + 1,
      by: userId,
    );
    return ok ? view(userId) : _err('card_used');
  }

  /// 오늘의 작전 글 — 길드원만 본다(상대 응답에는 싣지 않는다). 빈 글이면 지운다.
  Future<GuildResult> setNote(String userId, String text) async {
    final body = text.trim();
    if (body.length > c.noteMaxLength || rules.hasBannedWord(body)) {
      return _err('notice_invalid', 400);
    }
    final p = await _planner(userId);
    if (p.error != null) return p.error!;
    await store.setNote(p.week, p.guildId, (
      body: body,
      by: userId,
      day: p.day,
    ));
    return view(userId);
  }

  /// 7일차 출전 순서 — 7일차가 시작되기 전까지. 비우면 전투력 순.
  Future<GuildResult> setLineup(String userId, List<String> order) async {
    final p = await _planner(userId);
    if (p.error != null) return p.error!;
    if (p.day >= 7) return _err('too_late');
    final members = {for (final m in await guilds.members(p.guildId)) m.userId};
    await store.setLineup(p.week, p.guildId, [
      for (final u in {...order})
        if (members.contains(u)) u,
    ], by: userId);
    return view(userId);
  }

  /// 한쪽의 1~6일차 성적(인원 보너스·카드 포함). B 가 없으면 야생 길드 — [at] 까지 난 점수.
  Future<List<GuildWarDayStat>> _days(
    GuildWarMatch m,
    ({GuildWarPlan a, GuildWarPlan b}) plans, {
    required bool a,
    required DateTime at,
  }) async {
    final gid = a ? m.guildA : m.guildB;
    final raw = gid != null
        ? (await store.dayStats(m.week, gid)).take(6)
        : [
            for (var d = 1; d <= 6; d++)
              c.wild.statOn(
                d,
                size: math.max(m.sizeA, c.minMembers),
                tier: m.tierA,
                seed: _seed(m),
                weekStart: DateTime.parse('${m.week}T00:00:00Z'),
                now: at,
              ),
          ];
    return [
      for (final (i, d) in raw.indexed)
        c.boosted(d, card: a ? _live(plans, i + 1).a : _live(plans, i + 1).b),
    ];
  }

  static ({String? a, String? b}) _live(
    ({GuildWarPlan a, GuildWarPlan b}) p,
    int day,
  ) => GuildWarCard.resolve(p.a.cards[day], p.b.cards[day]);

  /// 7일차 야생 길드의 [i]번째 팀 — 우리 같은 순위 팀의 세기 × 티어 배율, 오행·기질은 섞는다.
  List<DuelBug> _wildTeam(List<DuelBug> ours, GuildWarMatch m, int i) {
    final r = math.Random(fnv1a32('${_seed(m)}|wildTeam|$i'));
    final power = c.wild.level(m.tierA).power * (0.9 + 0.2 * r.nextDouble());
    return [
      for (final b in ours.reversed)
        b
            .withTraining(atkMult: power, defMult: power, hpMult: power)
            .copyWith(
              element: Element.values[r.nextInt(Element.values.length)],
              temperament:
                  Temperament.values[r.nextInt(Temperament.values.length)],
            ),
    ];
  }

  // ── 7일차 · 결과 ──

  /// 7일차 대결을 돌리고 결과를 적는다(이미 있으면 그대로). 다른 요청이 판정 중이면 null —
  /// 그 요청이 적은 결과가 다음 조회에 보인다.
  Future<Map<String, dynamic>?> _resolve(GuildWarMatch m) async {
    if (m.result != null) return m.result;
    // 계산 **전에** 판정을 맡는다 — 동시에 여러 요청이 결투 30판을 다 돌리지 않게.
    if (!await store.tryLockResolve(m.id)) {
      return (await store.matchOf(m.week, m.guildA))?.result;
    }
    // 판정은 7일차 이후 — 야생 길드의 1~6일차가 다 끝난 시각으로 센다.
    final end = DateTime.parse(
      '${m.week}T00:00:00Z',
    ).add(const Duration(days: 6));
    final plans = await _plans(m);
    final dayA = await _days(m, plans, a: true, at: end);
    final dayB = await _days(m, plans, a: false, at: end);
    // 대결 참가 = 보상 자격과 같은 조건 — 그 주 월 09시 KST **전에** 가입한 길드원만(7일차 용병 차단).
    final weekStart = DateTime.parse('${m.week}T00:00:00Z');

    // 길드가 정한 출전 순서 → 나머지는 방어팀 전투력 순으로 1:1. 인원이 다르면 남는 쪽은 부전승 없음(인원 늘리기 경쟁 방지).
    Future<List<({String nick, List<DuelBug> team, double power})>> side(
      String? gid,
      List<String> lineup,
    ) async {
      if (gid == null) return const [];
      final at = {for (final (i, u) in lineup.indexed) u: i};
      final out = <({String nick, List<DuelBug> team, double power, int at})>[];
      for (final mem in await guilds.members(gid)) {
        if (mem.joinedAt.isAfter(weekStart)) continue;
        final team = await teamOf(mem.userId);
        if (team == null || team.isEmpty) continue;
        final p = team.fold<double>(
          0,
          (a, x) => a + x.atk + x.def + x.spd + x.maxHp * 0.15,
        );
        out.add((
          nick: mem.nickname,
          team: team,
          power: p,
          at: at[mem.userId] ?? lineup.length,
        ));
      }
      out.sort(
        (x, y) => x.at != y.at ? x.at - y.at : y.power.compareTo(x.power),
      );
      return [
        for (final x in out) (nick: x.nick, team: x.team, power: x.power),
      ];
    }

    final sa = await side(m.guildA, plans.a.lineup);
    final sb = await side(m.guildB, plans.b.lineup);
    var clashA = 0, clashB = 0;
    final pairs = <Map<String, dynamic>>[];
    final seed0 = _seed(m);
    final wild = m.guildB == null;
    final n = wild ? sa.length : math.min(sa.length, sb.length);
    for (var i = 0; i < n; i++) {
      final teamB = wild ? _wildTeam(sa[i].team, m, i) : sb[i].team;
      final duel = simulateDuel(
        seed: fnv1a32('$seed0|$i'),
        teamA: sa[i].team,
        teamB: teamB,
        params: duelParams,
      );
      final winA = duel.winsA > duel.winsB;
      winA ? clashA++ : clashB++;
      pairs.add({
        'a': sa[i].nick,
        'b': wild ? null : sb[i].nick,
        // 야생 쪽은 닉네임 대신 앞장선 곤충의 종.
        if (wild) 'wild': teamB.first.speciesId,
        'winA': winA,
      });
    }
    // 7일차 승수가 같으면 첫 짝 대결 결과. 대결이 없었으면 방어팀이 있는 쪽,
    // 그것도 같으면 null → seed(결정론).
    final bool? topWinA = pairs.isNotEmpty
        ? pairs.first['winA'] as bool
        : (sa.length != sb.length ? sa.length > sb.length : null);
    final o = guildWarOutcome(
      c,
      dayA: dayA,
      dayB: dayB,
      clashA: clashA,
      clashB: clashB,
      topWinA: topWinA,
      dayExtra: [
        for (var d = 1; d <= 6; d++)
          c.stakesExtra(_live(plans, d).a, _live(plans, d).b),
      ],
      seed: seed0,
    );
    final result = {
      'dayA': [for (final d in dayA) d.total],
      'dayB': [for (final d in dayB) d.total],
      'clashA': clashA,
      'clashB': clashB,
      'pointsA': o.pointsA,
      'pointsB': o.pointsB,
      'winner': o.winner,
      'dayWinners': o.dayWinners,
      'clashWinner': o.clashWinner,
      'pairs': pairs,
    };
    if (await store.saveResult(m.id, result)) {
      await _applyGr(m.guildA, o.winner == 0 ? c.grWin : c.grLose);
      if (m.guildB != null) {
        await _applyGr(m.guildB!, o.winner == 1 ? c.grWin : c.grLose);
      }
      return result;
    }
    // 다른 요청이 먼저 적었다(판정 표시가 오래 멈춰 다시 맡은 경우) — 그걸 쓴다.
    return (await store.matchOf(m.week, m.guildA))?.result ?? result;
  }

  Future<void> _applyGr(String guildId, int delta) async {
    final g = await guilds.guild(guildId);
    if (g == null) return;
    final gr = (g.gr + delta).clamp(0, 1 << 30);
    await guilds.updateGuild(guildId, {'gr': gr, 'tier': c.tierOf(gr).id});
    await addExp(guildId, 50);
  }

  // ── 보상 ──

  /// [current] 면 이번 주(7일차에 결과가 나온 뒤), 아니면 지난주.
  Future<Map<String, dynamic>?> _rewardInfo(
    String userId,
    GuildMemberRow mine,
    DateTime t, {
    required bool current,
  }) async {
    final ref = current ? t : t.subtract(const Duration(days: 7));
    final week = guildWeekKey(ref);
    final m = await store.matchOf(week, mine.guildId);
    if (m == null) return null;
    var result = m.result;
    // 지난주 경기를 7일차에 아무도 안 열었으면 여기서 판정한다(안 그러면 결과·보상이 영영 없다).
    // 이번 주는 7일차가 된 뒤에만.
    if (result == null &&
        (!current || guildWarDayIndex(t, guildWeekStart(t)) >= 7)) {
      result = await _resolve(m);
    }
    if (result == null) return null;
    final start = guildWeekStart(ref);
    // 자격: 그 주 월 09시 **전에** 가입 + 1~6일차 중 [GuildWarConfig.rewardMinDays]일 이상 점수.
    final eligible =
        !mine.joinedAt.isAfter(start) &&
        await store.scoredDays(week, mine.guildId, userId) >= c.rewardMinDays;
    final a = m.sideA(mine.guildId);
    final winner = (result['winner'] as num).toInt();
    final won = a ? winner == 0 : winner == 1;
    final tier = c.tierById(a ? m.tierA : m.tierB) ?? c.tierOf(0);
    final reward = tier.reward(won: won);
    return {
      'week': week,
      'won': won,
      'eligible': eligible,
      'coins': reward.coins,
      'jelly': reward.jelly,
      'fossil': reward.fossil,
      'claimed': await store.claimed(week, userId),
    };
  }

  /// 받을 수 있는 대전 보상(이번 주 결과 → 없으면 지난주). 수령 기록을 **먼저** 남기고 [deliver]
  /// (라우트가 젤리·화석을 서버 세이브에 넣고 저장)를 부른다. 실패하면 수령 기록을 되돌리고 오류를 다시 던진다.
  /// 코인은 [deliver] 가 성공한 **뒤에** 넣는다(되돌릴 일이 없게).
  Future<(int, Map<String, dynamic>, int)> claim(
    String userId, {
    Future<void> Function(int jelly, int fossil)? deliver,
  }) async {
    final mine = await guilds.membershipOf(userId);
    if (mine == null)
      return (409, <String, dynamic>{'error': 'not_in_guild'}, 0);
    final t = now().toUtc();
    for (final current in [true, false]) {
      final r = await _rewardInfo(userId, mine, t, current: current);
      if (r == null || r['eligible'] != true || r['claimed'] == true) continue;
      final week = r['week'] as String;
      if (!await store.insertClaim(week, userId)) continue;
      if (deliver != null) {
        try {
          await deliver(r['jelly'] as int, r['fossil'] as int);
        } catch (_) {
          await guildUndo('war', () => store.deleteClaim(week, userId));
          rethrow;
        }
      }
      await guilds.addCoins(userId, r['coins'] as int);
      return (
        200,
        <String, dynamic>{
          'coins': r['coins'],
          'fossil': r['fossil'],
          'won': r['won'],
        },
        r['jelly'] as int,
      );
    }
    return (409, <String, dynamic>{'error': 'nothing_to_claim'}, 0);
  }
}

/// 서버 환경변수 `GUILD_WAR_START_WEEK`(월요일 `YYYY-MM-DD`)로 길드전 첫 주를 덮는다 — 운영이 서버
/// 재빌드 없이(Cloud Run 환경변수만 바꿔) 길드전을 연다. guild.json 기본값은 먼 미래(= 닫힘).
/// 비었으면 그대로, 형식이 틀리거나 월요일이 아니면 **무시하고 로그**(잘못 연 날짜로 대전이 반쯤
/// 열리는 것보다 닫혀 있는 편이 낫다). `/guild/war` 응답의 `startWeek` 도 덮인 값이 나간다.
GuildConfig guildConfigWithStartWeekEnv(
  GuildConfig c,
  String? raw, {
  void Function(String line)? log,
}) {
  final say = log ?? stderr.writeln;
  final v = (raw ?? '').trim();
  if (v.isEmpty) return c;
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(v);
  final d = m == null
      ? null
      : DateTime.utc(
          int.parse(m.group(1)!),
          int.parse(m.group(2)!),
          int.parse(m.group(3)!),
        );
  final valid =
      d != null && guildWeekKey(d) == v && d.weekday == DateTime.monday;
  if (!valid) {
    say('[guild] GUILD_WAR_START_WEEK="$v" 무시 — 월요일 YYYY-MM-DD 가 아니다');
    return c;
  }
  say('[guild] 길드전 첫 주 = $v (환경변수 GUILD_WAR_START_WEEK)');
  return c.withWar(c.war.withStartWeek(v));
}
