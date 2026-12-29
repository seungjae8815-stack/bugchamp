import 'dart:io' show stderr;
import 'dart:math' as math;

import 'package:core_run/core_run.dart';

import 'guild_actions.dart' show GuildResult, guildUndo;
import 'guild_mission_store.dart';
import 'guild_store.dart';

/// 수령 결과 — 라우트가 서버 세이브에 넣는다(재료·화석·요정 알). 코인은 여기서 서버 테이블에 넣는다.
class GuildMissionClaim {
  const GuildMissionClaim({
    this.reward = const GuildMissionReward(),
    this.eggs = 0,
    this.missions = 0,
  });
  final GuildMissionReward reward;

  /// 요정 알 수([GuildMissionConfig.eggGrade] 등급).
  final int eggs;
  final int missions;
}

/// 앱이 보낸 전투력 — 합이 무한대가 되면 응답(JSON)을 만들지 못해 길드원 모두의 미션 화면이 멈춘다.
double _power(double v, double min) => v.isNaN ? min : v.clamp(min, 1e30);

/// 길드 미션(docs/design_guild.md §2) — 게시판·출발·도와주기·판정·보상 받기.
///
/// 판정은 **끝난 뒤 첫 조회 때**(cron 없음 — 대회·시즌과 같은 구조). 누가 조회하든 한 번만 판정되게
/// DB 가 `settled=false` 조건으로 막는다.
class GuildMissionActions {
  GuildMissionActions({
    required this.guilds,
    required this.store,
    required this.config,
    required this.run,
    required this.now,
    required this.addExp,
    this.onWarAction,
    this.extraStarts,
  });

  final GuildStore guilds;
  final GuildMissionStore store;
  final GuildConfig config;
  final RunConfig run;
  final DateTime Function() now;

  /// 길드 경험치 더하기 + 레벨·인원 맞추기([GuildActions.addExp]).
  final Future<void> Function(String guildId, int exp) addExp;

  /// 길드전 점수(`mission` · `missionHelp`). 실패해도 미션은 그대로 진행한다.
  final Future<void> Function(String userId, String action)? onWarAction;

  /// 길드 패스의 하루 출발 추가.
  final Future<int> Function(String userId)? extraStarts;

  Future<int> _dailyStarts(String userId) async =>
      c.dailyStarts + (await extraStarts?.call(userId) ?? 0);

  Future<void> _war(String userId, String action) async {
    try {
      await onWarAction?.call(userId, action);
    } catch (e) {
      stderr.writeln('[guild/missionWar] $userId $action: $e');
    }
  }

  GuildMissionConfig get c => config.mission;

  static GuildResult _err(
    String code, [
    int status = 409,
    Map<String, dynamic> extra = const {},
  ]) => (status, {'error': code, ...extra});

  String _day(DateTime t) => guildDayKey(t, anchorHour: c.dayAnchorHourKst);
  DateTime _keepSince(DateTime t) =>
      t.subtract(Duration(days: c.rewardKeepDays));

  // ── 조회 ──

  /// 미션 탭 — 게시판 · 오늘 남은 출발 · 도움 목록 · 받을 보상.
  Future<GuildResult> view(String userId) async {
    final t = now().toUtc();
    final mine = await guilds.membershipOf(userId);
    final day = _day(t);
    var my = await _settleDue(
      await store.userMissions(userId, _keepSince(t)),
      t,
    );
    var inGuild = mine == null
        ? <GuildMissionRow>[]
        : await _settleDue(
            await store.guildMissions(
              mine.guildId,
              t.subtract(const Duration(days: 1)),
            ),
            t,
          );
    // 방금 판정한 것이 양쪽 목록에 다 있을 수 있다 — 판정 결과를 서로 맞춘다.
    final settled = {
      for (final m in [...my, ...inGuild])
        if (m.settled) m.id: m,
    };
    my = [for (final m in my) settled[m.id] ?? m];
    inGuild = [for (final m in inGuild) settled[m.id] ?? m];

    final claimed = await store.claimedIds(userId, _keepSince(t));
    final starts = await _dailyStarts(userId);
    final pending = _claimable(userId, my, claimed);
    final sum = pending.fold(
      const GuildMissionReward(),
      (a, m) => a + _rewardOf(userId, m),
    );
    return (
      200,
      {
        'dayKey': day,
        'nextDayAt': guildNextDayAt(
          t,
          anchorHour: c.dayAnchorHourKst,
        ).toIso8601String(),
        'now': t.toIso8601String(),
        'inGuild': mine != null,
        'board': mine == null
            ? const []
            : [
                for (final s in guildMissionBoard(c, userId, day))
                  {
                    ...s.toJson(),
                    if (_slotDone(userId, my, day, s.slot)) 'done': true,
                  },
              ],
        'startsLeft': math.max(0, starts - _startsOn(userId, my, day)),
        'startsMax': starts,
        'helpRewardsLeft': math.max(
          0,
          c.helpRewardsPerDay - _helpRewardsOn(userId, my, day),
        ),
        'active': [
          for (final m in inGuild)
            if (!m.settled) _toApi(m, userId),
        ],
        'recent': [
          for (final m in inGuild)
            if (m.settled && m.dayKey == day) _toApi(m, userId),
        ],
        'claimable': {'missions': pending.length, ...sum.toJson()},
      },
    );
  }

  // ── 출발 · 도와주기 ──

  /// 출발 — [power] 는 앱이 보낸 내 전투력(홈 상단 값), [stage]·[nickname] 은 서버 세이브.
  Future<GuildResult> start(
    String userId, {
    required int slot,
    required double power,
    required int stage,
    required String nickname,
  }) async {
    final mine = await guilds.membershipOf(userId);
    if (mine == null) return _err('not_in_guild');
    final t = now().toUtc();
    final day = _day(t);
    final board = guildMissionBoard(c, userId, day);
    if (slot < 0 || slot >= board.length) return _err('bad_request', 400);
    final my = await _settleDue(
      await store.userMissions(userId, _keepSince(t)),
      t,
    );
    // 빠른 거절(화면 안내용). **최종 판정은 DB 가 유저 잠금 아래 다시 센다**(startMission) —
    // 여기서만 보면 동시 요청 여러 개가 같은 "아직 0회"를 보고 모두 출발한다.
    final starts = await _dailyStarts(userId);
    if (_startsOn(userId, my, day) >= starts) {
      return _err('no_starts_left');
    }
    if (my.any((m) => m.owner == userId && !m.settled)) {
      return _err('mission_running');
    }
    // shortcut: 동시 요청 두 개면 혼자 되는 칸을 두 번 갈 수 있다(하루 출발 수는 DB 가 지킨다) — 악용이 보이면 SQL 로 옮긴다.
    if (_slotDone(userId, my, day, slot)) return _err('slot_done');
    final pw = _power(power, 1);
    final s = board[slot];
    final need = pw * s.mult;
    // 혼자로 이미 충분 = 바로 성공(배율 ≤ 1) — 앱 예상 보상과 같은 판정.
    final solo = guildMissionSoloSlot(s.mult);
    final (inserted, error) = await store.startMission(
      GuildMissionRow(
        guildId: mine.guildId,
        owner: userId,
        ownerNick: nickname,
        dayKey: day,
        slot: slot,
        kind: s.kind,
        mult: s.mult,
        waitSec: c.waitSec,
        needPower: need,
        ownerPower: pw,
        ownerStage: stage < 1 ? 1 : stage,
        startedAt: t,
        endsAt: solo ? t : t.add(Duration(seconds: c.waitSec)),
        solo: solo,
        helperMax: c.helperMax,
      ),
      dailyStarts: starts,
    );
    if (inserted == null) return _err(error ?? 'no_starts_left');
    final m = inserted;
    if (solo) {
      await _settleOne(m, t);
    } else {
      await store.postHelpChat(
        guildId: mine.guildId,
        userId: userId,
        nickname: nickname,
        missionId: m.id,
      );
    }
    await store.deleteOwnedBefore(userId, _keepSince(t));
    return view(userId);
  }

  Future<GuildResult> help(
    String userId,
    String missionId, {
    required double power,
    required int stage,
    required String nickname,
  }) async {
    final mine = await guilds.membershipOf(userId);
    if (mine == null) return _err('not_in_guild');
    final m = await store.mission(missionId);
    final t = now().toUtc();
    if (m == null || m.guildId != mine.guildId) {
      return _err('mission_not_found', 404);
    }
    if (m.owner == userId) return _err('own_mission');
    if (m.settled || !t.isBefore(m.endsAt)) return _err('mission_closed');
    if (m.helpers.any((h) => h.userId == userId)) {
      return _err('already_helped');
    }
    if (m.helpers.length >= m.helperMax) return _err('helpers_full');
    final day = _day(t);
    final h = GuildHelperRow(
      missionId: m.id,
      userId: userId,
      nickname: nickname,
      // 한 사람 몫에 상한이 없다(2026-10-01 사장님 확정 — 센 길드원 한 명이 깨 줄 수 있다).
      power: _power(power, 0),
      stage: stage < 1 ? 1 : stage,
      dayKey: day,
      rewarded: false, // DB 가 정한다(하루 도움 보상 횟수를 유저 잠금 아래 센다)
      createdAt: t,
    );
    final ins = await store.insertHelper(h, maxRewards: c.helpRewardsPerDay);
    if (ins.error != null) return _err(ins.error!);
    final rewarded = ins.rewarded;
    // 하루 도움 보상 횟수 안에서만(보상 없는 도움을 되풀이해 점수를 쌓지 못하게).
    if (rewarded) await _war(userId, 'missionHelp');
    // 자리(3명)가 다 차면 시간이 남아도 바로 끝난다. 덜 찼으면 전투력이 이미 요구를 넘었어도 끝까지 기다린다
    // (2026-12-29 사장님 확정 — 센 한 명이 끝내 버리지 않고 다른 길드원도 도울 틈). 성공 여부는 끝날 때 합산으로.
    // 넣은 **뒤에** 다시 읽는다 — 동시에 도운 두 사람이 서로를 못 보고 둘 다 "아직 자리 있음"으로 세지 않게.
    final after = await store.mission(m.id);
    if (after != null &&
        !after.settled &&
        after.helpers.length >= after.helperMax) {
      await _settleOne(after, t);
    }
    final (st, body) = await view(userId);
    return (st, {...body, 'helpRewarded': rewarded});
  }

  // ── 보상 받기 ──

  /// 받을 수 있는 보상을 **모두** 받는다. 수령 기록을 **먼저** 남기고(우편과 같은 순서) [deliver]
  /// (라우트가 재료·화석·알을 서버 세이브에 넣고 저장)를 부른다. [deliver] 가 실패하면 수령 기록을
  /// 되돌리고 오류를 다시 던진다 — 기록만 남고 보상이 사라지지 않게. 코인은 [deliver] 가 성공한 **뒤에**
  /// 길드 테이블에 넣는다(되돌릴 일이 없게).
  Future<GuildMissionClaim> claimAll(
    String userId, {
    Future<void> Function(GuildMissionClaim claim)? deliver,
  }) async {
    final t = now().toUtc();
    final my = await _settleDue(
      await store.userMissions(userId, _keepSince(t)),
      t,
    );
    final claimed = await store.claimedIds(userId, _keepSince(t));
    var sum = const GuildMissionReward();
    var eggs = 0;
    var n = 0;
    // 길드 버프 "미션 보상" — **지금 속한 길드** 기준(나가면 사라진다, §5).
    final bonus = await _missionBonus(userId);
    final ids = <String>[];
    final GuildMissionClaim out;
    try {
      for (final m in _claimable(userId, my, claimed)) {
        if (!await store.insertClaim(m.id, userId)) continue;
        ids.add(m.id);
        // 재료·화석만 늘린다(코인은 그대로) — 앱 예상 보상과 같은 core_run 함수.
        sum = sum + guildMissionBoost(_rewardOf(userId, m), bonus);
        n++;
        if (m.owner == userId && m.success && _eggRoll(m)) eggs++;
      }
      out = GuildMissionClaim(reward: sum, eggs: eggs, missions: n);
      if (n > 0 && deliver != null) await deliver(out);
    } catch (_) {
      // 여러 건 중간에 실패해도 앞에서 적은 기록까지 되돌린다.
      if (ids.isNotEmpty) {
        await guildUndo('mission', () => store.deleteClaims(userId, ids));
      }
      rethrow;
    }
    if (sum.coins > 0) await guilds.addCoins(userId, sum.coins);
    return out;
  }

  // ── 내부 ──

  Future<double> _missionBonus(String userId) async {
    final mine = await guilds.membershipOf(userId);
    if (mine == null) return 0;
    final g = await guilds.guild(mine.guildId);
    if (g == null) return 0;
    return guildBonus(config.skills, g.skills)['missionReward'] ?? 0;
  }

  /// 요정 알 — 미션 id 로 seed 를 고정한다(다시 받기로 다시 굴릴 수 없다).
  bool _eggRoll(GuildMissionRow m) =>
      c.eggChance > 0 &&
      math.Random(fnv1a32('egg|${m.id}')).nextDouble() < c.eggChance;

  List<GuildMissionRow> _claimable(
    String userId,
    List<GuildMissionRow> my,
    Set<String> claimed,
  ) => [
    for (final m in my)
      if (m.settled &&
          !claimed.contains(m.id) &&
          (m.owner == userId ||
              m.helpers.any((h) => h.userId == userId && h.rewarded)))
        m,
  ];

  GuildMissionReward _rewardOf(String userId, GuildMissionRow m) {
    final o = guildMissionOutcome(c, total: m.total, need: m.needPower);
    final factor = m.settled
        ? (m.success ? 1.0 : m.ratio * c.partialRewardMult)
        : o.factor;
    if (m.owner == userId) {
      return guildMissionReward(
        c,
        run,
        stage: m.ownerStage,
        mult: m.mult,
        factor: factor,
      );
    }
    final h = m.helpers.where((h) => h.userId == userId).firstOrNull;
    if (h == null || !h.rewarded) return const GuildMissionReward();
    return guildMissionReward(
      c,
      run,
      stage: h.stage,
      mult: m.mult,
      factor: factor,
      helper: true,
    );
  }

  /// 오늘 이미 출발한 칸인가(길드를 옮겨도 이어진다 — 유저 기준).
  bool _slotDone(
    String userId,
    List<GuildMissionRow> my,
    String day,
    int slot,
  ) => my.any((m) => m.owner == userId && m.dayKey == day && m.slot == slot);

  int _startsOn(String userId, List<GuildMissionRow> my, String day) =>
      my.where((m) => m.owner == userId && m.dayKey == day).length;

  int _helpRewardsOn(String userId, List<GuildMissionRow> my, String day) => my
      .where(
        (m) => m.helpers.any(
          (h) => h.userId == userId && h.dayKey == day && h.rewarded,
        ),
      )
      .length;

  Future<List<GuildMissionRow>> _settleDue(
    List<GuildMissionRow> ms,
    DateTime t,
  ) async => [
    for (final m in ms)
      // 끝나는 순간 들어온 도움이 저장될 틈 1초 — 없으면 합산이 넘었는데 옛 합으로 실패가 굳는다.
      (!m.settled && !t.isBefore(m.endsAt.add(const Duration(seconds: 1))))
          ? await _settleOne(m, t)
          : m,
  ];

  Future<GuildMissionRow> _settleOne(GuildMissionRow m, DateTime t) async {
    final o = guildMissionOutcome(c, total: m.total, need: m.needPower);
    final early = t.isBefore(m.endsAt);
    final mine = await store.settle(
      m.id,
      ratio: o.ratio,
      success: o.success,
      endsAt: early ? t : null,
    );
    final gid = m.guildId;
    if (mine && gid != null) {
      try {
        await addExp(gid, o.success ? c.expSuccess : c.expPartial);
      } catch (e) {
        // 판정은 이미 저장됐다 — 경험치가 실패해도 길드전 점수와 응답은 잇는다.
        stderr.writeln('[guild/mission] 경험치 $gid: $e');
      }
      if (o.success) await _war(m.owner, 'mission');
    }
    return m.copyWith(
      settled: true,
      ratio: o.ratio,
      success: o.success,
      endsAt: early ? t : null,
    );
  }

  Map<String, dynamic> _toApi(GuildMissionRow m, String me) => {
    'id': m.id,
    'owner': m.owner,
    'ownerNick': m.ownerNick,
    'mine': m.owner == me,
    'kind': m.kind,
    'mult': m.mult,
    'need': m.needPower,
    'total': m.total,
    'endsAt': m.endsAt.toIso8601String(),
    'settled': m.settled,
    'success': m.success,
    'ratio': m.ratio,
    // 지금 돕고 있는 길드원 — 닉네임·보탠 전투력(2026-10-05). 출발자 몫은 ownerPower.
    'ownerPower': m.ownerPower,
    'helpers': [
      for (final h in m.helpers)
        {'userId': h.userId, 'nickname': h.nickname, 'power': h.power},
    ],
    'helped': m.helpers.any((h) => h.userId == me),
    'helperMax': m.helperMax,
  };
}
