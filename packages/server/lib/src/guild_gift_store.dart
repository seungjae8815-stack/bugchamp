import 'dart:convert';

import 'package:http/http.dart' as http;

import 'guild_store.dart';
import 'state_store.dart' show StateStoreException;

/// 길드 선물 한 줄(DB `guild_gifts`).
class GuildGiftRow {
  const GuildGiftRow({
    this.id = 0,
    required this.guildId,
    required this.buyerId,
    required this.buyerNick,
    required this.size,
    required this.purchaseKey,
    required this.createdAt,
    this.showName = false,
  });

  final int id;
  final String guildId;
  final String buyerId;
  final String buyerNick;
  final String size;
  final String purchaseKey;
  final DateTime createdAt;
  final bool showName;

  factory GuildGiftRow.fromJson(Map<String, dynamic> j) => GuildGiftRow(
    id: (j['id'] as num).toInt(),
    guildId: '${j['guild_id']}',
    buyerId: '${j['buyer_id']}',
    buyerNick: j['buyer_nick'] as String? ?? '',
    size: j['size'] as String? ?? '',
    purchaseKey: j['purchase_key'] as String? ?? '',
    createdAt: DateTime.parse('${j['created_at']}').toUtc(),
    showName: j['show_name'] == true,
  );
}

/// 길드 선물·길드 패스 기록. 두 번 받기는 저장소의 유일 키가 막는다.
abstract class GuildGiftStore {
  /// 선물 만들기 — 같은 결제([GuildGiftRow.purchaseKey])면 아무 일도 없다.
  Future<void> insertGift(GuildGiftRow g);
  Future<List<GuildGiftRow>> gifts(String guildId, DateTime since);

  /// [since] 뒤에 받은 선물(id → 받은 날).
  Future<Map<int, String>> claimed(String userId, DateTime since);

  /// 받을 수 있는 것을 오래된 것부터 하루 [max] 개까지 받는다.
  Future<List<({int id, String size})>> claimGifts({
    required String userId,
    required String guildId,
    required String day,
    required DateTime since,
    required int max,
  });
  Future<void> undoGifts(String userId, List<int> ids);

  /// 내가 산 선물의 이름 공개 — 내 것이 아니면 false.
  Future<bool> setShowName(int giftId, String buyerId, bool show);

  Future<void> setPass(String userId, DateTime until);

  /// 이 중 패스가 켜진 사람 수.
  Future<int> activePasses(List<String> userIds, DateTime now);

  /// [keys] 중 이미 받은 것.
  Future<Set<String>> passKeys(String userId, List<String> keys);

  /// [keys] 를 받았다고 적는다 — **이번에 새로 적힌 것만** 돌려준다.
  Future<Set<String>> claimPassKeys(String userId, List<String> keys);
  Future<void> undoPassKeys(String userId, Set<String> keys);
}

class SupabaseGuildGiftStore implements GuildGiftStore {
  SupabaseGuildGiftStore({
    required this.supabaseUrl,
    required this.serviceRoleKey,
    http.Client? client,
  }) : _http = client ?? http.Client();

  final String supabaseUrl;
  final String serviceRoleKey;
  final http.Client _http;

  Map<String, String> get _headers => {
    'apikey': serviceRoleKey,
    'Authorization': 'Bearer $serviceRoleKey',
    'Content-Type': 'application/json',
  };

  String _iso(DateTime t) => Uri.encodeComponent(t.toUtc().toIso8601String());
  String _eq(String v) => 'eq.${Uri.encodeComponent(v)}';
  String _in(Iterable<Object> v) =>
      'in.(${v.map((x) => Uri.encodeComponent('"$x"')).join(',')})';

  Future<List<Map<String, dynamic>>> _send(
    String method,
    String q, {
    Object? body,
    String? prefer,
  }) async {
    final req = http.Request(method, Uri.parse('$supabaseUrl/rest/v1/$q'))
      ..headers.addAll({..._headers, 'Prefer': ?prefer});
    if (body != null) req.body = jsonEncode(body);
    final res = await http.Response.fromStream(await _http.send(req));
    if (res.statusCode >= 300) {
      throw StateStoreException(
        '길드 선물 $method ${q.split('?').first} 실패: ${res.statusCode}',
      );
    }
    return res.body.isEmpty
        ? const []
        : (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
  }

  @override
  Future<void> insertGift(GuildGiftRow g) => _send(
    'POST',
    'guild_gifts?on_conflict=purchase_key',
    prefer: 'resolution=ignore-duplicates,return=minimal',
    body: [
      {
        'guild_id': g.guildId,
        'buyer_id': g.buyerId,
        'buyer_nick': g.buyerNick,
        'size': g.size,
        'purchase_key': g.purchaseKey,
        'created_at': g.createdAt.toUtc().toIso8601String(),
      },
    ],
  );

  @override
  Future<List<GuildGiftRow>> gifts(String guildId, DateTime since) async => [
    for (final r in await _send(
      'GET',
      'guild_gifts?guild_id=${_eq(guildId)}&created_at=gte.${_iso(since)}'
          '&order=created_at.desc,id.desc&limit=100',
    ))
      GuildGiftRow.fromJson(r),
  ];

  @override
  Future<Map<int, String>> claimed(String userId, DateTime since) async => {
    for (final r in await _send(
      'GET',
      'guild_gift_claims?user_id=${_eq(userId)}'
          '&claimed_at=gte.${_iso(since)}&select=gift_id,day_key',
    ))
      (r['gift_id'] as num).toInt(): '${r['day_key']}',
  };

  @override
  Future<List<({int id, String size})>> claimGifts({
    required String userId,
    required String guildId,
    required String day,
    required DateTime since,
    required int max,
  }) async => [
    for (final r in await _send(
      'POST',
      'rpc/guild_gift_claim',
      body: {
        'p_user': userId,
        'p_guild': guildId,
        'p_day': day,
        'p_since': since.toUtc().toIso8601String(),
        'p_max': max,
      },
    ))
      (id: (r['id'] as num).toInt(), size: '${r['size']}'),
  ];

  @override
  Future<void> undoGifts(String userId, List<int> ids) => _send(
    'DELETE',
    'guild_gift_claims?user_id=${_eq(userId)}&gift_id=in.(${ids.join(',')})',
  );

  @override
  Future<bool> setShowName(int giftId, String buyerId, bool show) async =>
      (await _send(
        'PATCH',
        'guild_gifts?id=eq.$giftId&buyer_id=${_eq(buyerId)}',
        prefer: 'return=representation',
        body: {'show_name': show},
      )).isNotEmpty;

  @override
  Future<void> setPass(String userId, DateTime until) => _send(
    'POST',
    'guild_passes?on_conflict=user_id',
    prefer: 'resolution=merge-duplicates,return=minimal',
    body: [
      {'user_id': userId, 'expires_at': until.toUtc().toIso8601String()},
    ],
  );

  @override
  Future<int> activePasses(List<String> userIds, DateTime now) async =>
      userIds.isEmpty
      ? 0
      : (await _send(
          'GET',
          'guild_passes?user_id=${_in(userIds)}'
              '&expires_at=gt.${_iso(now)}&select=user_id',
        )).length;

  Set<String> _keys(List<Map<String, dynamic>> rows) => {
    for (final r in rows) '${r['claim_key']}',
  };

  @override
  Future<Set<String>> passKeys(String userId, List<String> keys) async =>
      keys.isEmpty
      ? {}
      : _keys(
          await _send(
            'GET',
            'guild_pass_claims?user_id=${_eq(userId)}'
                '&claim_key=${_in(keys)}&select=claim_key',
          ),
        );

  @override
  Future<Set<String>> claimPassKeys(String userId, List<String> keys) async =>
      keys.isEmpty
      ? {}
      : _keys(
          await _send(
            'POST',
            'guild_pass_claims?on_conflict=user_id,claim_key',
            prefer: 'resolution=ignore-duplicates,return=representation',
            body: [
              for (final k in keys) {'user_id': userId, 'claim_key': k},
            ],
          ),
        );

  @override
  Future<void> undoPassKeys(String userId, Set<String> keys) => _send(
    'DELETE',
    'guild_pass_claims?user_id=${_eq(userId)}&claim_key=${_in(keys)}',
  );
}

/// 테스트용 메모리 구현 — [guilds] 로 가입 시각을 본다(SQL `guild_gift_claim` 과 같은 규칙).
class MemoryGuildGiftStore implements GuildGiftStore {
  MemoryGuildGiftStore(this.guilds, {required this.clock});

  final GuildStore guilds;
  final DateTime Function() clock;
  final rows = <GuildGiftRow>[];
  final claims = <(int, String), ({String day, DateTime at})>{};
  final passes = <String, DateTime>{};
  final keys = <(String, String)>{};

  @override
  Future<void> insertGift(GuildGiftRow g) async {
    if (rows.any((r) => r.purchaseKey == g.purchaseKey)) return;
    rows.add(_copy(g, id: rows.length + 1));
  }

  GuildGiftRow _copy(GuildGiftRow g, {int? id, bool? show}) => GuildGiftRow(
    id: id ?? g.id,
    guildId: g.guildId,
    buyerId: g.buyerId,
    buyerNick: g.buyerNick,
    size: g.size,
    purchaseKey: g.purchaseKey,
    createdAt: g.createdAt,
    showName: show ?? g.showName,
  );

  @override
  Future<List<GuildGiftRow>> gifts(String guildId, DateTime since) async => [
    for (final r in rows.reversed)
      if (r.guildId == guildId && !r.createdAt.isBefore(since)) r,
  ];

  @override
  Future<Map<int, String>> claimed(String userId, DateTime since) async => {
    for (final e in claims.entries)
      if (e.key.$2 == userId && !e.value.at.isBefore(since))
        e.key.$1: e.value.day,
  };

  @override
  Future<List<({int id, String size})>> claimGifts({
    required String userId,
    required String guildId,
    required String day,
    required DateTime since,
    required int max,
  }) async {
    final m = await guilds.membershipOf(userId);
    if (m == null || m.guildId != guildId) return const [];
    var left =
        max -
        claims.entries
            .where((e) => e.key.$2 == userId && e.value.day == day)
            .length;
    final out = <({int id, String size})>[];
    for (final g in rows) {
      if (left <= 0) break;
      if (g.guildId != guildId ||
          g.createdAt.isBefore(since) ||
          g.createdAt.isBefore(m.joinedAt) ||
          claims.containsKey((g.id, userId))) {
        continue;
      }
      claims[(g.id, userId)] = (day: day, at: clock());
      out.add((id: g.id, size: g.size));
      left--;
    }
    return out;
  }

  @override
  Future<void> undoGifts(String userId, List<int> ids) async =>
      claims.removeWhere((k, _) => k.$2 == userId && ids.contains(k.$1));

  @override
  Future<bool> setShowName(int giftId, String buyerId, bool show) async {
    final i = rows.indexWhere((r) => r.id == giftId && r.buyerId == buyerId);
    if (i < 0) return false;
    rows[i] = _copy(rows[i], show: show);
    return true;
  }

  @override
  Future<void> setPass(String userId, DateTime until) async =>
      passes[userId] = until;

  @override
  Future<int> activePasses(List<String> userIds, DateTime now) async =>
      userIds.where((u) => passes[u]?.isAfter(now) ?? false).length;

  @override
  Future<Set<String>> passKeys(String userId, List<String> ks) async => {
    for (final k in ks)
      if (keys.contains((userId, k))) k,
  };

  @override
  Future<Set<String>> claimPassKeys(String userId, List<String> ks) async => {
    for (final k in ks)
      if (keys.add((userId, k))) k,
  };

  @override
  Future<void> undoPassKeys(String userId, Set<String> ks) async =>
      keys.removeWhere((k) => k.$1 == userId && ks.contains(k.$2));
}
