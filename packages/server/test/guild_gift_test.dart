import 'dart:convert';
import 'dart:io';

import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:server/src/guild_gift_actions.dart';
import 'package:server/src/guild_gift_store.dart';
import 'package:server/src/guild_store.dart';
import 'package:test/test.dart';

/// 길드 선물 · 길드 패스 — **실제 guild.json·iap.json** 값으로 본다.
Map<String, dynamic> _data(String f) =>
    jsonDecode(File('../app/assets/data/$f').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  final cfg = GuildConfig.fromJson(_data('guild.json'));
  final iap = IapConfig.fromJson(_data('iap.json'));
  final pass = iap.byId('guild_pass')!;
  late DateTime t;
  late MemoryGuildStore guilds;
  late MemoryGuildGiftStore store;
  late GuildGiftActions a;
  late String gid;

  setUp(() async {
    t = DateTime.utc(2027, 1, 4, 3); // 월 12시 KST
    guilds = MemoryGuildStore(clock: () => t);
    store = MemoryGuildGiftStore(guilds, clock: () => t);
    a = GuildGiftActions(
      guilds: guilds,
      store: store,
      config: cfg,
      now: () => t,
    );
    gid = (await guilds.insertGuild(
      name: '선물길드',
      lang: 'ko',
      leader: 'a',
      maxMembers: 10,
      joinMode: GuildJoinMode.open,
    ))!.id;
    await guilds.insertMember(gid, 'a', GuildRole.leader);
    await guilds.insertMember(gid, 'b', GuildRole.member);
  });

  Future<void> buy(String u, String key, int krw, {DateTime? until}) =>
      a.onPurchase(
        userId: u,
        nickname: '닉-$u',
        priceKrw: krw,
        purchaseKey: key,
        passUntil: until,
      );

  Future<(int, Map<String, dynamic>)> claim(
    String u, {
    int buys = 0,
    DateTime? until,
    bool fail = false,
  }) => a.claim(
    u,
    buys: buys,
    until: until,
    deliver: (_) async {
      if (fail) throw StateError('저장 실패');
    },
  );

  Future<Map<String, dynamic>> view(
    String u, {
    int buys = 0,
    DateTime? until,
  }) async => (await a.view(u, buys: buys, until: until)).$2;

  int coins(String u) => guilds.memberRows[u]!.coins;

  test('상자 크기 — 실제 상품 값이 확정한 구간에 들어간다', () {
    String? size(String id) => cfg.gift.sizeFor(iap.byId(id)!.priceKrw)?.id;
    expect(size('jelly_s'), 'small');
    expect(size('piggy_bank'), 'small');
    expect(size('guild_pass'), 'small');
    expect(size('fairy_starter'), 'medium');
    expect(size('idle_pass'), 'medium');
    expect(size('jelly_l'), 'large');
    expect(size('jelly_xxl'), 'large');
    expect(cfg.gift.sizeFor(0), isNull);
  });

  test('길드원 모두(산 사람 포함) 하나씩 · 같은 결제는 한 번 · 두 번 못 받는다', () async {
    await buy('a', 'k1', 11000);
    await buy('a', 'k1', 11000);
    for (final u in ['a', 'b']) {
      final (st, r) = await claim(u);
      expect(st, 200);
      expect(
        [r['gifts'], r['coins'], r['fossil'], r['rareShards']],
        [1, 40, 120, 1],
      );
      expect(coins(u), 40);
      expect((await claim(u)).$1, 409);
    }
  });

  test('산 뒤에 들어온 사람은 못 받는다 · 3일이 지나면 사라진다', () async {
    await buy('a', 'k1', 1200);
    t = t.add(const Duration(minutes: 1));
    await guilds.insertMember(gid, 'c', GuildRole.member);
    expect((await view('c'))['gifts'], isEmpty);
    expect((await claim('c')).$1, 409);
    t = t.add(const Duration(days: 3));
    expect((await view('b'))['ready'], 0);
    expect((await claim('b')).$1, 409);
  });

  test('하루 5개까지 · 남은 것은 다음 날', () async {
    for (var i = 0; i < 7; i++) {
      await buy('a', 'k$i', 1200);
    }
    expect((await view('b'))['ready'], 5);
    expect((await claim('b')).$2['gifts'], 5);
    expect((await view('b'))['ready'], 0);
    expect((await claim('b')).$1, 409);
    t = t.add(const Duration(days: 1));
    expect((await claim('b')).$2['gifts'], 2);
  });

  test('이름 — 기본은 숨김, 산 사람만 바꾼다', () async {
    await buy('a', 'k1', 1200);
    Future<Map<String, dynamic>> gift(String u) async =>
        ((await view(u))['gifts'] as List).single as Map<String, dynamic>;
    expect((await gift('b')).containsKey('name'), isFalse);
    expect((await gift('b'))['mine'], isFalse);
    expect((await a.showName('b', 1, true)).$1, 409);
    expect((await a.showName('a', 1, true)).$1, 200);
    expect((await gift('b'))['name'], '닉-a');
    await a.showName('a', 1, false);
    expect((await gift('b')).containsKey('name'), isFalse);
  });

  test('세이브 저장이 실패하면 받은 기록을 되돌린다', () async {
    final until = t.add(const Duration(days: 30));
    await buy('a', 'k1', 1200, until: until);
    await expectLater(
      claim('a', buys: 1, until: until, fail: true),
      throwsStateError,
    );
    expect(coins('a'), 0);
    final (_, r) = await claim('a', buys: 1, until: until);
    // 상자 10 + 살 때 300 + 매일 60 + 길드원 몫 5.
    expect(r['coins'], 375);
    expect(r['fossil'], 20 + 30 + 10);
  });

  test('패스 — 살 때 300은 한 번 · 매일 몫은 하루 한 번 · 다시 사면 300 또', () async {
    final until = t.add(const Duration(days: 30));
    await store.setPass('a', until);
    expect((await claim('a', buys: 1, until: until)).$2['coins'], 365);
    expect((await claim('a', buys: 1, until: until)).$1, 409);
    expect((await claim('a', buys: 2, until: until)).$2['coins'], 300);
    t = t.add(const Duration(days: 1));
    expect((await claim('a', buys: 2, until: until)).$2['coins'], 65);
    // 패스가 없는 길드원은 매일 한 장당 5개.
    expect((await claim('b')).$2['coins'], 5);
    expect((await claim('b')).$1, 409);
    t = until.add(const Duration(seconds: 1));
    expect((await claim('a', buys: 2, until: until)).$1, 409);
    expect((await claim('b')).$1, 409);
  });

  test('길드원 몫은 패스 3장까지 · 미션 출발은 산 사람만 하나 더', () async {
    final until = t.add(const Duration(days: 30));
    for (final u in ['c', 'd', 'e', 'f']) {
      await guilds.insertMember(gid, u, GuildRole.member);
      await store.setPass(u, until);
    }
    expect((await view('b'))['passes'], 3);
    expect((await claim('b')).$2['coins'], 15);
    expect(await a.extraStarts('c'), 1);
    expect(await a.extraStarts('b'), 0);
  });

  test('길드 패스 지급 — 기간을 이어 붙이고 산 횟수를 센다 · 젤리 없음', () {
    final s0 = SaveGame.initial(
      createdAt: t,
    ).copyWith(boughtOnce: {kFirstGiftMark});
    SaveGame grant(SaveGame s, String id) => applyIapGrant(
      s,
      pass,
      iap,
      battle: const BattleConfig(),
      now: t,
      purchaseId: id,
    );
    final s2 = grant(grant(s0, 'p1'), 'p2');
    expect(guildPassUntil(s2), t.add(const Duration(days: 60)));
    expect(guildPassBuys(s2), 2);
    expect(s2.skillGradeShards['rare'], 40);
    expect(pass.grant.jelly, 0);
    expect(s2.materials, s0.materials);
  });

  test('상품 설명의 숫자가 설정값과 같다', () {
    final p = cfg.pass;
    final ko = pass.desc!.resolve('ko');
    for (final s in [
      '조각 ${pass.grant.skillGradeShards['rare']}개',
      '코인 ${p.startCoins}개',
      '매일 길드 코인 ${p.dailyCoins}개 + 화석 ${p.dailyFossil}개',
      '하루 ${p.extraStarts}번',
      '코인 ${p.shareCoins}개 + 화석 ${p.shareFossil}개 (패스 ${p.shareMax}장',
    ]) {
      expect(ko, contains(s));
    }
  });
}
