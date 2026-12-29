import 'dart:io' show stderr;
import 'dart:math' as math;

import 'package:core_run/core_run.dart';

import 'guild_actions.dart' show GuildResult, guildUndo;
import 'guild_gift_store.dart';
import 'guild_store.dart';

/// 한 번에 받은 것. 코인은 서버 표에, 나머지는 라우트가 서버 세이브에 넣는다.
typedef GuildGiftLoot = ({int gifts, int coins, int fossil, int rareShards});

/// 길드 선물 · 길드 패스(docs/design_guild.md §9.8-5).
class GuildGiftActions {
  GuildGiftActions({
    required this.guilds,
    required this.store,
    required this.config,
    required this.now,
  });

  final GuildStore guilds;
  final GuildGiftStore store;
  final GuildConfig config;
  final DateTime Function() now;

  GuildGiftConfig get g => config.gift;
  GuildPassConfig get p => config.pass;

  String _day(DateTime t) =>
      guildDayKey(t, anchorHour: config.mission.dayAnchorHourKst);
  DateTime _since(DateTime t) => t.subtract(Duration(days: g.keepDays));

  /// 결제 지급 뒤 — 길드 선물을 만들고 패스 기록을 옮긴다. **결제를 막지 않는다**(실패는 로그만).
  Future<void> onPurchase({
    required String userId,
    required String nickname,
    required int priceKrw,
    required String purchaseKey,
    DateTime? passUntil,
  }) async {
    try {
      if (passUntil != null) await store.setPass(userId, passUntil);
      final size = g.sizeFor(priceKrw);
      if (size == null) return;
      final mine = await guilds.membershipOf(userId);
      if (mine == null) return;
      await store.insertGift(
        GuildGiftRow(
          guildId: mine.guildId,
          buyerId: userId,
          buyerNick: nickname,
          size: size.id,
          purchaseKey: purchaseKey,
          createdAt: now().toUtc(),
        ),
      );
    } catch (e) {
      stderr.writeln('[guild/gift] $userId 선물 만들기 실패: $e');
    }
  }

  /// 패스가 있으면 길드 미션 출발 추가. 못 읽으면 0(미션은 그대로 돈다).
  Future<int> extraStarts(String userId) async {
    if (p.extraStarts <= 0) return 0;
    try {
      return await store.activePasses([userId], now().toUtc()) > 0
          ? p.extraStarts
          : 0;
    } catch (e) {
      stderr.writeln('[guild/gift] $userId 패스 확인 실패: $e');
      return 0;
    }
  }

  /// 받을 수 있는 패스 몫의 키 — 산 횟수 [buys] 와 만료 [until] 은 서버 세이브 값.
  List<String> _keys(DateTime t, int buys, DateTime? until, int passes) => [
    for (var i = 1; i <= buys; i++) 'start:$i',
    if (until != null && until.isAfter(t)) 'own:${_day(t)}',
    if (passes > 0) 'share:${_day(t)}',
  ];

  ({int coins, int fossil}) _passLoot(Iterable<String> keys, int passes) {
    var coins = 0, fossil = 0;
    for (final k in keys) {
      if (k.startsWith('start:')) coins += p.startCoins;
      if (k.startsWith('own:')) {
        coins += p.dailyCoins;
        fossil += p.dailyFossil;
      }
      if (k.startsWith('share:')) {
        coins += p.shareCoins * passes;
        fossil += p.shareFossil * passes;
      }
    }
    return (coins: coins, fossil: fossil);
  }

  Future<int> _passes(String guildId, DateTime t) async => math.min(
    p.shareMax,
    await store.activePasses([
      for (final m in await guilds.members(guildId)) m.userId,
    ], t),
  );

  /// 결제 때 못 옮긴 만료 시각을 여기서 채운다.
  Future<void> _syncPass(String userId, DateTime? until, DateTime t) async {
    if (until == null || !until.isAfter(t)) return;
    await store.setPass(userId, until);
  }

  Future<GuildResult> view(
    String userId, {
    required int buys,
    required DateTime? until,
  }) async {
    final mine = await guilds.membershipOf(userId);
    if (mine == null) return (409, {'error': 'not_in_guild'});
    final t = now().toUtc();
    await _syncPass(userId, until, t);
    final rows = await store.gifts(mine.guildId, _since(t));
    // 받은 기록은 하루 더 넓게 본다 — 선물이 만들어진 뒤에만 받을 수 있어 이 범위면 빠지지 않는다.
    final got = await store.claimed(
      userId,
      _since(t).subtract(const Duration(days: 1)),
    );
    final left = math.max(
      0,
      g.perDay - got.values.where((d) => d == _day(t)).length,
    );
    final open = [
      for (final r in rows)
        if (!r.createdAt.isBefore(mine.joinedAt)) r,
    ];
    final passes = await _passes(mine.guildId, t);
    final keys = _keys(t, buys, until, passes);
    final taken = await store.passKeys(userId, keys);
    final loot = _passLoot(keys.where((k) => !taken.contains(k)), passes);
    return (
      200,
      {
        'gifts': [
          for (final r in open)
            {
              'id': r.id,
              'size': r.size,
              'at': r.createdAt.toIso8601String(),
              'mine': r.buyerId == userId,
              // 숨긴 이름은 길드원에게 보내지도 않는다.
              if (r.showName) 'name': r.buyerNick,
              'claimed': got.containsKey(r.id),
            },
        ],
        'ready': math.min(
          left,
          open.where((r) => !got.containsKey(r.id)).length,
        ),
        'leftToday': left,
        'passes': passes,
        'passCoins': loot.coins,
        'passFossil': loot.fossil,
      },
    );
  }

  /// 받을 것을 모두 받는다. [deliver] 가 실패하면 받은 기록을 되돌리고 다시 던진다.
  Future<GuildResult> claim(
    String userId, {
    required int buys,
    required DateTime? until,
    required Future<void> Function(GuildGiftLoot loot) deliver,
  }) async {
    final mine = await guilds.membershipOf(userId);
    if (mine == null) return (409, {'error': 'not_in_guild'});
    final t = now().toUtc();
    await _syncPass(userId, until, t);
    final passes = await _passes(mine.guildId, t);
    var gifts = const <({int id, String size})>[];
    var keys = const <String>{};
    late final GuildGiftLoot loot;
    try {
      gifts = await store.claimGifts(
        userId: userId,
        guildId: mine.guildId,
        day: _day(t),
        since: _since(t),
        max: g.perDay,
      );
      keys = await store.claimPassKeys(userId, _keys(t, buys, until, passes));
      final pass = _passLoot(keys, passes);
      var coins = pass.coins, fossil = pass.fossil, shards = 0;
      for (final x in gifts) {
        final s = g.byId(x.size);
        coins += s?.coins ?? 0;
        fossil += s?.fossil ?? 0;
        shards += s?.rareShards ?? 0;
      }
      loot = (
        gifts: gifts.length,
        coins: coins,
        fossil: fossil,
        rareShards: shards,
      );
      if (gifts.isEmpty && keys.isEmpty) {
        return (409, {'error': 'nothing_to_claim'});
      }
      await deliver(loot);
    } catch (_) {
      if (gifts.isNotEmpty) {
        await guildUndo(
          'gift',
          () => store.undoGifts(userId, [for (final x in gifts) x.id]),
        );
      }
      if (keys.isNotEmpty) {
        await guildUndo('pass', () => store.undoPassKeys(userId, keys));
      }
      rethrow;
    }
    if (loot.coins > 0) {
      try {
        await guilds.addCoins(userId, loot.coins);
      } catch (e) {
        // 나머지는 이미 저장됐다 — 되돌리면 두 번 받는다. 문의가 오면 이 기록으로 채운다.
        stderr.writeln('[guild/gift] $userId 코인 ${loot.coins} 미지급: $e');
        rethrow;
      }
    }
    return (
      200,
      {
        'gifts': loot.gifts,
        'coins': loot.coins,
        'fossil': loot.fossil,
        'rareShards': loot.rareShards,
      },
    );
  }

  /// 내가 산 선물에 이름을 보일지.
  Future<GuildResult> showName(String userId, int giftId, bool show) async =>
      await store.setShowName(giftId, userId, show)
      ? (200, {'ok': true})
      : (409, {'error': 'gift_not_found'});
}
