import 'dart:convert';
import 'dart:io' show stderr;

import 'package:http/http.dart' as http;

/// 서버가 소유하는 세이브 저장소.
///
/// P1 에서는 기존 Supabase `saves` 테이블을 그대로 쓴다(이미 존재).
/// 접근은 **service_role 키**로 하므로 RLS 를 우회한다 — 즉 이 서버가
/// 유일한 쓰기 주체이고, 클라이언트는 REST 로 직접 못 쓴다(RLS 가 막음).
///
/// ⚠️ service_role 키는 **서버 환경변수로만** 주입한다.
class StateStore {
  StateStore({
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

  /// [userId] 의 세이브 JSON. 없으면 null(신규 유저).
  Future<Map<String, dynamic>?> load(String userId) async {
    final uri = Uri.parse(
      '$supabaseUrl/rest/v1/saves?id=eq.$userId&select=data&limit=1',
    );
    final res = await _http.get(uri, headers: _headers);
    if (res.statusCode != 200) {
      throw StateStoreException('load 실패: ${res.statusCode} ${res.body}');
    }
    final rows = jsonDecode(res.body) as List;
    if (rows.isEmpty) return null;
    final data = (rows.first as Map<String, dynamic>)['data'];
    if (data is Map<String, dynamic>) return data;
    if (data is String) return jsonDecode(data) as Map<String, dynamic>;
    return null;
  }

  /// [userId] 의 세이브를 통째로 덮어쓴다.
  Future<void> save(String userId, Map<String, dynamic> data) async {
    final uri = Uri.parse('$supabaseUrl/rest/v1/saves?on_conflict=id');
    final res = await _http.post(
      uri,
      headers: {..._headers, 'Prefer': 'resolution=merge-duplicates'},
      body: jsonEncode([
        {
          'id': userId,
          'data': data,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        },
      ]),
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('save 실패: ${res.statusCode} ${res.body}');
    }
  }

  /// [userId] 의 방어팀(곤충 3마리 스냅샷). 없으면 null.
  ///
  /// 상대 스탯을 **클라이언트가 보내게 하면 안 된다** — 약한 상대를 만들어
  /// 트로피를 쓸어담을 수 있다. 서버가 직접 읽는다.
  Future<List<Map<String, dynamic>>?> loadDefenderTeam(String userId) async {
    final uri = Uri.parse(
      '$supabaseUrl/rest/v1/defenders?id=eq.$userId&select=team&limit=1',
    );
    final res = await _http.get(uri, headers: _headers);
    if (res.statusCode != 200) {
      throw StateStoreException('defender load 실패: ${res.statusCode}');
    }
    final rows = jsonDecode(res.body) as List;
    if (rows.isEmpty) return null;
    var team = (rows.first as Map<String, dynamic>)['team'];
    if (team is String) team = jsonDecode(team);
    if (team is! List) return null;
    return [for (final t in team) t as Map<String, dynamic>];
  }

  /// 수동 전투 세션 저장(신규/갱신).
  Future<void> saveSession(
    String id,
    String userId,
    Map<String, dynamic> data,
  ) async {
    final uri = Uri.parse(
      '$supabaseUrl/rest/v1/battle_sessions?on_conflict=id',
    );
    final res = await _http.post(
      uri,
      headers: {..._headers, 'Prefer': 'resolution=merge-duplicates'},
      body: jsonEncode([
        {
          'id': id,
          'user_id': userId,
          'data': data,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        },
      ]),
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('session save 실패: ${res.statusCode}');
    }
  }

  /// 결투 한 판을 저장한다 — **아직 안 끝난 세션일 때만**. 이미 끝났으면 false.
  /// 같은 마지막 판을 동시에 여러 번 보내거나, 늦게 도착한 앞 판이 끝난 경기를 다시 열어
  /// 길드전 점수·승수를 겹쳐 받지 못하게(2026-12-29 점검).
  ///
  /// 결투 후보 묶음은 [flag] = `used`(한 번만 쓴다).
  Future<bool> advanceSession(
    String id,
    Map<String, dynamic> data, {
    String flag = 'finished',
  }) async {
    final res = await _http.patch(
      Uri.parse(
        '$supabaseUrl/rest/v1/battle_sessions?id=eq.$id&data->>$flag=eq.false&select=id',
      ),
      headers: {..._headers, 'Prefer': 'return=representation'},
      body: jsonEncode({
        'data': data,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }),
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('session advance 실패: ${res.statusCode}');
    }
    return (jsonDecode(res.body) as List).isNotEmpty;
  }

  /// 이벤트 최고 기록 기록(실물 경품 랭킹 이벤트).
  ///
  /// ⚠️ **이 테이블은 앱이 쓰지 못한다** — RLS 로 읽기만 열고 쓰기는
  /// service_role(=서버)만. 순위가 그대로 실물 상품이 되므로, 앱이 점수를
  /// 올리는 경로가 있으면 그게 곧 구멍이다(docs/event_ranking_prize.md §3).
  ///
  /// 갱신은 **더 높을 때만** 한다 — SQL 함수 `event_submit` 이 판단한다
  /// (여기서 읽고-비교-쓰기를 하면 동시 요청에 낮은 점수가 덮을 수 있다).
  Future<void> submitEventScore({
    required String roundId,
    required String userId,
    required String nickname,
    required int score,
    required int wave,
    required Map<String, dynamic> team,
  }) async {
    final res = await _http.post(
      Uri.parse('$supabaseUrl/rest/v1/rpc/event_submit'),
      headers: _headers,
      body: jsonEncode({
        'p_round': roundId,
        'p_user': userId,
        'p_nick': nickname,
        'p_score': score,
        'p_wave': wave,
        'p_team': team,
      }),
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('event 기록 실패: ${res.statusCode} ${res.body}');
    }
  }

  /// 결투 시즌 점수 기록(2026-09-28 순위 보상).
  ///
  /// 대회와 달리 **최고 기록이 아니라 지금 트로피**를 덮어쓴다 — 시즌 순위는
  /// "끝나는 순간의 트로피"다. 값이 바뀔 때만 `updated_at` 을 올려 동률은 먼저
  /// 도달한 쪽이 위가 되게 한다(SQL `pvp_season_submit` 이 판단한다).
  Future<void> submitPvpSeasonScore({
    required String seasonId,
    required String userId,
    required String nickname,
    required int trophies,
    required String league,
    double power = 0,
    String sp = '',
  }) async {
    final res = await _http.post(
      Uri.parse('$supabaseUrl/rest/v1/rpc/pvp_season_submit'),
      headers: _headers,
      body: jsonEncode({
        'p_season': seasonId,
        'p_user': userId,
        'p_nick': nickname,
        'p_trophies': trophies,
        'p_league': league,
        'p_power': power,
        'p_sp': sp,
      }),
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('결투 시즌 기록 실패: ${res.statusCode} ${res.body}');
    }
  }

  /// 결투 시즌 [seasonId] 의 리그 [league] 안에서 [userId] 의 순위. 기록이 없으면 null.
  Future<({int rank, int trophies, int total})?> pvpLeagueRankOf(
    String seasonId,
    String league,
    String userId,
  ) async {
    final res = await _http.post(
      Uri.parse('$supabaseUrl/rest/v1/rpc/pvp_league_rank_of'),
      headers: _headers,
      body: jsonEncode({
        'p_season': seasonId,
        'p_league': league,
        'p_user': userId,
      }),
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('리그 순위 조회 실패: ${res.statusCode}');
    }
    final rows = jsonDecode(res.body) as List;
    if (rows.isEmpty) return null;
    final r = rows.first as Map<String, dynamic>;
    return (
      rank: (r['rank'] as num).toInt(),
      trophies: (r['trophies'] as num?)?.toInt() ?? 0,
      total: (r['total'] as num?)?.toInt() ?? 0,
    );
  }

  /// 리그 순위표 상위 [limit] 명(닉네임·전투력·대표 곤충·뱃지 포함).
  Future<List<Map<String, dynamic>>> pvpLeagueTop(
    String seasonId,
    String league,
    int limit,
  ) async {
    final res = await _http.post(
      Uri.parse('$supabaseUrl/rest/v1/rpc/pvp_league_top'),
      headers: _headers,
      body: jsonEncode({
        'p_season': seasonId,
        'p_league': league,
        'lim': limit,
      }),
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('리그 순위표 조회 실패: ${res.statusCode}');
    }
    return (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
  }

  /// 리그 순위 [from]~[to] 위(상대 후보 뽑기). 순위 오름차순.
  Future<List<Map<String, dynamic>>> pvpLeagueRange(
    String seasonId,
    String league,
    int from,
    int to,
  ) async {
    final res = await _http.post(
      Uri.parse('$supabaseUrl/rest/v1/rpc/pvp_league_range'),
      headers: _headers,
      body: jsonEncode({
        'p_season': seasonId,
        'p_league': league,
        'p_from': from,
        'p_to': to,
      }),
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('리그 구간 조회 실패: ${res.statusCode}');
    }
    return (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
  }

  /// 같은 리그에서 **방어팀은 있는데 이번 시즌 아직 점수가 없는** 사람(무작위 [limit] 명) — 순위표가
  /// 모자랄 때 야생보다 먼저 상대로 넣는다(2026-10-01). SQL 이 아직 없으면 빈 목록(예전처럼 야생).
  Future<List<Map<String, dynamic>>> pvpLeagueIdle(
    String seasonId,
    int leagueIndex,
    String userId,
    int limit,
  ) async {
    final res = await _http.post(
      Uri.parse('$supabaseUrl/rest/v1/rpc/pvp_league_idle'),
      headers: _headers,
      body: jsonEncode({
        'p_season': seasonId,
        'p_league': leagueIndex,
        'p_user': userId,
        'lim': limit,
      }),
    );
    if (res.statusCode == 404) return const []; // SQL 적용 전 — 함수가 없다
    if (res.statusCode >= 300) {
      throw StateStoreException('리그 대기 인원 조회 실패: ${res.statusCode}');
    }
    return (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
  }

  /// 리그 인원.
  Future<int> pvpLeagueCount(String seasonId, String league) async {
    final res = await _http.post(
      Uri.parse('$supabaseUrl/rest/v1/rpc/pvp_league_count'),
      headers: _headers,
      body: jsonEncode({'p_season': seasonId, 'p_league': league}),
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('리그 인원 조회 실패: ${res.statusCode}');
    }
    final v = jsonDecode(res.body);
    return v is num ? v.toInt() : int.tryParse('$v') ?? 0;
  }

  /// [userId] 가 [seasonId] 에 뛴 리그 id. 기록이 없으면 null.
  Future<String?> pvpSeasonLeague(String seasonId, String userId) async {
    final res = await _http.post(
      Uri.parse('$supabaseUrl/rest/v1/rpc/pvp_season_row'),
      headers: _headers,
      body: jsonEncode({'p_season': seasonId, 'p_user': userId}),
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('시즌 리그 조회 실패: ${res.statusCode}');
    }
    final rows = jsonDecode(res.body) as List;
    if (rows.isEmpty) return null;
    return (rows.first as Map)['league']?.toString();
  }

  /// 심연 주간 순위표 상위 [limit] 명.
  Future<List<Map<String, dynamic>>> abyssTop(String week, int limit) async {
    final res = await _http.post(
      Uri.parse('$supabaseUrl/rest/v1/rpc/abyss_top'),
      headers: _headers,
      body: jsonEncode({'p_week': week, 'lim': limit}),
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('심연 순위표 조회 실패: ${res.statusCode}');
    }
    return (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
  }

  /// 심연 주간 점수 기록(2026-09-28) — 그 주에 닿은 **최고 층**(오를 때만 갱신, SQL 이 판단).
  Future<void> submitAbyssScore({
    required String week,
    required String userId,
    required String nickname,
    required int floor,
    int boss = 0,
  }) async {
    final res = await _http.post(
      Uri.parse('$supabaseUrl/rest/v1/rpc/abyss_submit'),
      headers: _headers,
      body: jsonEncode({
        'p_week': week,
        'p_user': userId,
        'p_nick': nickname,
        'p_floor': floor,
        'p_boss': boss,
      }),
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('심연 기록 실패: ${res.statusCode} ${res.body}');
    }
  }

  /// 왕중왕전 참가 기록(2026-11-10) — 주 [week] 의 전체(대진은 서버가 이걸로 다시 계산한다).
  Future<List<Map<String, dynamic>>> kotkEntries(String week) async {
    final res = await _http.get(
      Uri.parse(
        '$supabaseUrl/rest/v1/kotk_entries?week_id=eq.${Uri.encodeComponent(week)}'
        '&select=user_id,nickname,avatar,bug_id,species_id,bug,power,skin',
      ),
      headers: _headers,
    );
    if (res.statusCode != 200) {
      throw StateStoreException('왕중왕전 참가 조회 실패: ${res.statusCode}');
    }
    return (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
  }

  /// 왕중왕전 참가(같은 주에 다시 내면 덮어쓴다 — 참가 곤충 바꾸기).
  Future<void> upsertKotkEntry(Map<String, dynamic> row) async {
    final res = await _http.post(
      Uri.parse(
        '$supabaseUrl/rest/v1/kotk_entries?on_conflict=week_id,user_id',
      ),
      headers: {..._headers, 'Prefer': 'resolution=merge-duplicates'},
      body: jsonEncode([row]),
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('왕중왕전 참가 실패: ${res.statusCode} ${res.body}');
    }
  }

  /// 왕중왕전 확정 결과(2026-11-12) — 없으면 null. 처음 계산한 결과를 적어 두고 그 뒤로는 이것을 읽는다
  /// (결투 수치·엔진을 고쳐 배포해도 지난 대진이 바뀌지 않게). 표가 없으면(SQL 전) 예외 — 호출자가 다시 계산한다.
  Future<Map<String, dynamic>?> kotkResult(String week) async {
    final res = await _http.get(
      Uri.parse(
        '$supabaseUrl/rest/v1/kotk_results?week_id=eq.${Uri.encodeComponent(week)}&select=result',
      ),
      headers: _headers,
    );
    if (res.statusCode != 200) {
      throw StateStoreException('왕중왕전 결과 조회 실패: ${res.statusCode}');
    }
    final rows = jsonDecode(res.body) as List;
    if (rows.isEmpty) return null;
    return Map<String, dynamic>.from((rows.first as Map)['result'] as Map);
  }

  /// 왕중왕전 결과 적기 — **먼저 적은 쪽이 이긴다**(같은 주를 여러 인스턴스가 동시에 계산해도 결과는 하나).
  Future<void> saveKotkResult(String week, Map<String, dynamic> result) async {
    final res = await _http.post(
      Uri.parse('$supabaseUrl/rest/v1/kotk_results?on_conflict=week_id'),
      headers: {..._headers, 'Prefer': 'resolution=ignore-duplicates'},
      body: jsonEncode([
        {'week_id': week, 'result': result},
      ]),
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('왕중왕전 결과 저장 실패: ${res.statusCode}');
    }
  }

  /// 왕중왕전 확정 결과 지우기(운영 실격 처리 뒤 다시 계산하게).
  Future<void> deleteKotkResult(String week) async {
    final res = await _http.delete(
      Uri.parse(
        '$supabaseUrl/rest/v1/kotk_results?week_id=eq.${Uri.encodeComponent(week)}',
      ),
      headers: _headers,
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('왕중왕전 결과 지우기 실패: ${res.statusCode}');
    }
  }

  /// 왕중왕전 참가 취소.
  Future<void> deleteKotkEntry(String week, String userId) async {
    final res = await _http.delete(
      Uri.parse(
        '$supabaseUrl/rest/v1/kotk_entries?week_id=eq.${Uri.encodeComponent(week)}&user_id=eq.$userId',
      ),
      headers: _headers,
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('왕중왕전 취소 실패: ${res.statusCode}');
    }
  }

  /// 월드 보스(2026-12-27) DB 함수 부르기 — `world_boss_view` · `world_boss_hit`.
  Future<Map<String, dynamic>> worldBossRpc(
    String fn,
    Map<String, Object?> args,
  ) async {
    final res = await _http.post(
      Uri.parse('$supabaseUrl/rest/v1/rpc/$fn'),
      headers: _headers,
      body: jsonEncode(args),
    );
    if (res.statusCode != 200) {
      throw StateStoreException('월드 보스 실패($fn): ${res.statusCode} ${res.body}');
    }
    return Map<String, dynamic>.from(jsonDecode(res.body) as Map);
  }

  /// 번역할 채팅 글(2026-12-29) — [guildId] 길드 글만, null 이면 전체 채팅 글만 · [since] 뒤의 글만.
  /// ⚠️ [guildId] 는 부르는 쪽이 **구성원인지 확인한** 길드여야 한다.
  Future<Map<int, String>> chatBodies(
    List<int> ids, {
    required DateTime since,
    String? guildId,
  }) async => {
    for (final r in await _chatRows(
      'chat_messages?select=id,body&id=in.(${ids.join(',')})&guild_id=${_scope(guildId)}'
      '&created_at=gte.${Uri.encodeQueryComponent(since.toUtc().toIso8601String())}',
    ))
      (r['id'] as num).toInt(): '${r['body']}',
  };

  static String _scope(String? guildId) =>
      guildId == null ? 'is.null' : 'eq.${Uri.encodeQueryComponent(guildId)}';

  /// 이미 번역해 둔 글 — 원문이 [chatBodies] 와 같은 범위일 때만(번호만 넣어 남의 길드 글을 읽지 못하게).
  Future<Map<int, String>> chatTranslations(
    List<int> ids,
    String lang, {
    String? guildId,
  }) async => {
    for (final r in await _chatRows(
      'chat_translations?select=message_id,body,chat_messages!inner(id)'
      '&lang=eq.$lang&message_id=in.(${ids.join(',')})'
      '&chat_messages.guild_id=${_scope(guildId)}',
    ))
      (r['message_id'] as num).toInt(): '${r['body']}',
  };

  Future<List<Map<String, dynamic>>> _chatRows(String query) async {
    final res = await _http.get(
      Uri.parse('$supabaseUrl/rest/v1/$query'),
      headers: _headers,
    );
    if (res.statusCode != 200) {
      throw StateStoreException('채팅 번역 조회 실패: ${res.statusCode} ${res.body}');
    }
    return (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
  }

  /// 오늘 번역 글자 수에 [chars] 를 더한다. [max] 를 넘으면 더하지 않고 false(DB 가 한 번에 판정 — 서버가 여럿이어도 안 넘는다).
  Future<bool> reserveTranslateChars(String day, int chars, int max) async {
    final res = await _http.post(
      Uri.parse('$supabaseUrl/rest/v1/rpc/chat_translate_reserve'),
      headers: _headers,
      body: jsonEncode({'p_day': day, 'p_chars': chars, 'p_max': max}),
    );
    if (res.statusCode != 200) {
      throw StateStoreException('번역 한도 확인 실패: ${res.statusCode} ${res.body}');
    }
    return jsonDecode(res.body) == true;
  }

  Future<void> saveChatTranslations(Map<int, String> rows, String lang) async {
    final res = await _http.post(
      Uri.parse(
        '$supabaseUrl/rest/v1/chat_translations?on_conflict=message_id,lang',
      ),
      headers: {
        ..._headers,
        'Prefer': 'resolution=ignore-duplicates,return=minimal',
      },
      body: jsonEncode([
        for (final e in rows.entries)
          {'message_id': e.key, 'lang': lang, 'body': e.value},
      ]),
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('번역 저장 실패: ${res.statusCode} ${res.body}');
    }
  }

  /// 종별 최대 크기 기록(2026-11-10) — [sizes] = {종 id: mm}. 오를 때만 갱신(SQL 이 판단).
  Future<void> submitSpeciesSizes({
    required String userId,
    required String nickname,
    required Map<String, double> sizes,
  }) async {
    final res = await _http.post(
      Uri.parse('$supabaseUrl/rest/v1/rpc/size_submit'),
      headers: _headers,
      body: jsonEncode({
        'p_user': userId,
        'p_nick': nickname,
        'p_sizes': sizes,
      }),
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('크기 기록 실패: ${res.statusCode} ${res.body}');
    }
  }

  /// 종 [speciesId] 의 크기 순위 상위 [limit] 명.
  Future<List<Map<String, dynamic>>> speciesSizeTop(
    String speciesId,
    int limit,
  ) async {
    final res = await _http.post(
      Uri.parse('$supabaseUrl/rest/v1/rpc/size_top'),
      headers: _headers,
      body: jsonEncode({'p_species': speciesId, 'lim': limit}),
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('크기 순위 조회 실패: ${res.statusCode}');
    }
    return (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
  }

  /// 종 [speciesId] 에서 [userId] 의 순위. 기록이 없으면 null.
  Future<({int rank, double size, int total})?> speciesSizeRankOf(
    String speciesId,
    String userId,
  ) async {
    final res = await _http.post(
      Uri.parse('$supabaseUrl/rest/v1/rpc/size_rank_of'),
      headers: _headers,
      body: jsonEncode({'p_species': speciesId, 'p_user': userId}),
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('크기 순위 조회 실패: ${res.statusCode}');
    }
    final rows = jsonDecode(res.body) as List;
    if (rows.isEmpty) return null;
    final r = rows.first as Map<String, dynamic>;
    return (
      rank: (r['rank'] as num).toInt(),
      size: (r['size_mm'] as num?)?.toDouble() ?? 0,
      total: (r['total'] as num?)?.toInt() ?? 0,
    );
  }

  /// 심연 주 [week] 에서 [userId] 의 순위. 기록이 없으면 null.
  Future<({int rank, int floor, int total})?> abyssRankOf(
    String week,
    String userId,
  ) async {
    final res = await _http.post(
      Uri.parse('$supabaseUrl/rest/v1/rpc/abyss_rank_of'),
      headers: _headers,
      body: jsonEncode({'p_week': week, 'p_user': userId}),
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('심연 순위 조회 실패: ${res.statusCode}');
    }
    final rows = jsonDecode(res.body) as List;
    if (rows.isEmpty) return null;
    final r = rows.first as Map<String, dynamic>;
    return (
      rank: (r['rank'] as num).toInt(),
      floor: (r['floor'] as num?)?.toInt() ?? 0,
      total: (r['total'] as num?)?.toInt() ?? 0,
    );
  }

  /// 이벤트 순위 상위 [limit] 명.
  ///
  /// 앱에 Supabase RPC 권한을 열지 않고 **서버가 대신 읽어** 준다 —
  /// `event_scores` 는 RLS 정책이 없어 클라이언트가 직접 접근할 수 없다.
  Future<List<Map<String, dynamic>>> eventTop(String roundId, int limit) async {
    final res = await _http.post(
      Uri.parse('$supabaseUrl/rest/v1/rpc/event_top'),
      headers: _headers,
      body: jsonEncode({'p_round': roundId, 'lim': limit}),
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('event 순위 실패: ${res.statusCode}');
    }
    return (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
  }

  /// [userId] 의 **대표 뱃지**를 `profiles` 에 쓴다(순위표에 실린다).
  ///
  /// ⚠️ 앱이 쓰면 안 된다 — `profiles` 는 앱도 upsert 하는 테이블이라
  /// 뱃지까지 열어 두면 누구나 챔피언을 달 수 있다. 컬럼 UPDATE 권한을
  /// `authenticated` 에서 회수해 두고(docs/backend_supabase.md) 여기서만 쓴다.
  ///
  /// 프로필 행이 아직 없으면(닉네임 미설정) 조용히 넘어간다 — 뱃지 때문에
  /// 빈 닉네임 행을 만들면 순위표에 이름 없는 유령이 생긴다.
  Future<void> setBadge(String userId, String badge) async {
    final uri = Uri.parse('$supabaseUrl/rest/v1/profiles?id=eq.$userId');
    final res = await _http.patch(
      uri,
      headers: _headers,
      body: jsonEncode({'badge': badge}),
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('badge 저장 실패: ${res.statusCode}');
    }
  }

  /// 진행도 랭킹의 **심연 역대 최고 층**(2026-09-29) — 서버만 쓴다(앱이 쓰면 999층 위조).
  /// 프로필 행이 없으면 조용히 넘어간다(뱃지와 같은 이유 — 유령 행을 만들지 않는다).
  Future<void> setAbyssBest(String userId, int best) async {
    final res = await _http.patch(
      Uri.parse('$supabaseUrl/rest/v1/profiles?id=eq.$userId'),
      headers: _headers,
      body: jsonEncode({'abyss_best': best}),
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('심연 최고 층 저장 실패: ${res.statusCode}');
    }
  }

  /// 회차 종료 보상 판정용 — [userId] 의 [roundId] 순위. 기록이 없으면 null.
  ///
  /// ⚠️ `event_my_rank` 를 쓸 수 없다. 그건 `auth.uid()` 를 보는데 서버는
  /// service key 로 부르므로 null 이다(docs/backend_supabase.md).
  Future<({int rank, int score, int wave, int total})?> eventRankOf(
    String roundId,
    String userId,
  ) async {
    final res = await _http.post(
      Uri.parse('$supabaseUrl/rest/v1/rpc/event_rank_of'),
      headers: _headers,
      body: jsonEncode({'p_round': roundId, 'p_user': userId}),
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('event 순위 조회 실패: ${res.statusCode}');
    }
    final rows = jsonDecode(res.body) as List;
    if (rows.isEmpty) return null;
    final r = rows.first as Map<String, dynamic>;
    return (
      rank: (r['rank'] as num).toInt(),
      score: (r['score'] as num?)?.toInt() ?? 0,
      wave: (r['wave'] as num?)?.toInt() ?? 0,
      total: (r['total'] as num?)?.toInt() ?? 0,
    );
  }

  /// 수동 전투 세션 조회. 없으면 null.
  Future<Map<String, dynamic>?> loadSession(String id) async {
    final uri = Uri.parse(
      '$supabaseUrl/rest/v1/battle_sessions?id=eq.$id&select=user_id,data&limit=1',
    );
    final res = await _http.get(uri, headers: _headers);
    if (res.statusCode != 200) {
      throw StateStoreException('session load 실패: ${res.statusCode}');
    }
    final rows = jsonDecode(res.body) as List;
    if (rows.isEmpty) return null;
    return rows.first as Map<String, dynamic>;
  }

  // ── 공지 · 운영 우편 · 선물코드(2026-08-07) ──
  //
  // 셋 다 "서버가 유저에게 보낸다"는 같은 일이라 한 벌로 묶었다.
  // 테이블은 전부 **service_role 로만** 읽고 쓴다(RLS 는 클라 직접 접근 차단).
  // 스키마는 `docs/backend_supabase.md` §10.

  /// 진행 중인 공지(고정 먼저, 최신순).
  ///
  /// 기간 필터는 **Dart 에서** 건다 — 공지는 몇 건뿐이라 서버 필터를 복잡한
  /// PostgREST or() 문법으로 짜서 얻을 게 없다.
  Future<List<Map<String, dynamic>>> loadNotices({
    required DateTime now,
    int limit = 30,
  }) async {
    Uri uriFor(String cols) => Uri.parse(
      '$supabaseUrl/rest/v1/notices'
      '?select=$cols'
      '&order=pinned.desc,created_at.desc&limit=$limit',
    );
    const base = 'id,title,body,starts_at,ends_at,pinned,created_at';
    // 언어별 칸(2026-10-03, `_sql_20261003_notice_lang.sql`). SQL 이 아직 안 돌았으면
    // 없는 열이라 400 이 난다 — 그때는 예전 칸만 읽어 공지가 끊기지 않게 한다.
    var res = await _http.get(
      uriFor('$base,title_en,body_en,title_ja,body_ja'),
      headers: _headers,
    );
    if (res.statusCode == 400) {
      res = await _http.get(uriFor(base), headers: _headers);
    }
    if (res.statusCode != 200) {
      throw StateStoreException('notices 실패: ${res.statusCode} ${res.body}');
    }
    final rows = (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
    return [
      for (final r in rows)
        if (_inWindow(r['starts_at'], r['ends_at'], now)) r,
    ];
  }

  /// [userId] 가 아직 받지 않은 우편(개인 지정 + 전체 발송).
  ///
  /// `user_id` 가 null 인 행은 **전체 유저 대상**이다 — 점검 보상처럼 한 번
  /// 써서 모두에게 보내는 용도. 수령 여부는 `mail_claims` 로 유저별로 남는다.
  Future<List<Map<String, dynamic>>> loadMail({
    required String userId,
    required DateTime now,
    int limit = 50,
  }) async {
    final uri = Uri.parse(
      '$supabaseUrl/rest/v1/user_mail'
      // ⚠️ `fairy` 칸은 _sql_20261005_mail_fairy.sql 이 만든다(mail_gold_bigint 포함) — SQL 전에 이 서버를 올리면 우편함 전체가 400.
      '?select=id,title,body,gold,jelly,chitin,mineral,sap,fairy,starts_at,ends_at,created_at'
      '&or=(user_id.is.null,user_id.eq.$userId)'
      '&order=created_at.desc&limit=$limit',
    );
    final res = await _http.get(uri, headers: _headers);
    if (res.statusCode != 200) {
      throw StateStoreException('mail 실패: ${res.statusCode} ${res.body}');
    }
    final rows = (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
    final claimed = await _claimedMailIds(userId);
    return [
      for (final r in rows)
        if (!claimed.contains('${r['id']}') &&
            _inWindow(r['starts_at'], r['ends_at'], now))
          r,
    ];
  }

  Future<Set<String>> _claimedMailIds(String userId) async {
    final uri = Uri.parse(
      '$supabaseUrl/rest/v1/mail_claims?select=mail_id&user_id=eq.$userId',
    );
    final res = await _http.get(uri, headers: _headers);
    if (res.statusCode != 200) {
      throw StateStoreException('mail_claims 실패: ${res.statusCode}');
    }
    return {
      for (final r in (jsonDecode(res.body) as List).cast<Map>())
        '${r['mail_id']}',
    };
  }

  /// 우편 1통을 [userId] 앞으로 **수령 처리**한다. 이미 받았으면 false.
  ///
  /// 중복 지급 차단을 앱이나 조회 결과에 맡기지 않는다 — `mail_claims` 의
  /// 기본키(mail_id, user_id) 충돌로 **DB 가 막는다**. 연타·재시도해도 한 번만
  /// 들어간다.
  Future<bool> claimMail(String mailId, String userId) =>
      _insertOnce('mail_claims', {'mail_id': mailId, 'user_id': userId});

  /// 선물코드 1건. 없으면 null. 대소문자는 무시한다(유저가 손으로 친다).
  Future<Map<String, dynamic>?> loadGiftCode(String code) async {
    final uri = Uri.parse(
      '$supabaseUrl/rest/v1/gift_codes'
      '?select=code,gold,jelly,chitin,mineral,sap,max_uses,used_count,ends_at'
      '&code=eq.${Uri.encodeComponent(code.toUpperCase())}&limit=1',
    );
    final res = await _http.get(uri, headers: _headers);
    if (res.statusCode != 200) {
      throw StateStoreException('gift_codes 실패: ${res.statusCode}');
    }
    final rows = jsonDecode(res.body) as List;
    return rows.isEmpty ? null : rows.first as Map<String, dynamic>;
  }

  /// 코드 사용 기록. 이미 쓴 코드면 false(계정당 1회).
  Future<bool> redeemGiftCode(String code, String userId) => _insertOnce(
    'code_redemptions',
    {'code': code.toUpperCase(), 'user_id': userId},
  );

  /// 코드 총 사용 횟수 +1 (수량 제한용). 실패해도 지급은 이미 끝났으므로
  /// 예외로 흐름을 끊지 않는다 — 카운터는 통계·상한의 근사치다.
  Future<void> bumpGiftCodeUse(String code) async {
    try {
      await _http.post(
        Uri.parse('$supabaseUrl/rest/v1/rpc/bump_gift_code'),
        headers: _headers,
        body: jsonEncode({'c': code.toUpperCase()}),
      );
    } catch (_) {
      // 무시 — 중복 지급은 code_redemptions 기본키가 이미 막았다.
    }
  }

  // ── 운영 패널(/admin) ──
  //
  // 조회는 **기간 필터 없이 전부** 준다 — 운영자는 지난 공지·만료된 코드도
  // 봐야 관리가 된다(유저용 loadNotices/loadMail 과 다른 이유).

  /// 닉네임으로 프로필 찾기(운영 패널). 유저는 uuid 를 모르고 닉네임으로
  /// 말한다 — 매번 SQL 편집기를 여는 건 운영 도구가 아니다.
  ///
  /// ⚠️ 닉네임은 **중복될 수 있다.** 호출부가 여러 명이면 고르게 해야 한다 —
  /// 임의로 하나를 집으면 엉뚱한 계정에 상품을 지급한다.
  Future<List<Map<String, dynamic>>> findProfilesByNickname(
    String nickname, {
    int limit = 10,
  }) async {
    // PostgREST 값은 URL 인코딩한다 — 닉네임에 & 나 , 가 들어가면 질의가
    // 통째로 어긋난다(한글도 인코딩이 필요하다).
    final v = Uri.encodeQueryComponent(nickname);
    final res = await _http.get(
      Uri.parse(
        '$supabaseUrl/rest/v1/profiles'
        '?select=id,nickname,level,stage,tier,trophies'
        '&nickname=eq.$v&limit=$limit',
      ),
      headers: _headers,
    );
    if (res.statusCode != 200) {
      throw StateStoreException('프로필 조회 실패: ${res.statusCode} ${res.body}');
    }
    return (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
  }

  /// 관리 패널용 전체 조회(공지·우편·코드).
  Future<Map<String, List<Map<String, dynamic>>>> adminData({
    int limit = 100,
  }) async {
    Future<List<Map<String, dynamic>>> rows(String q) async {
      final res = await _http.get(
        Uri.parse('$supabaseUrl/rest/v1/$q'),
        headers: _headers,
      );
      if (res.statusCode != 200) {
        throw StateStoreException('admin 조회 실패: ${res.statusCode} ${res.body}');
      }
      return (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
    }

    return {
      'notices': await rows(
        'notices?select=*&order=created_at.desc&limit=$limit',
      ),
      'mail': await rows(
        'user_mail?select=*&order=created_at.desc&limit=$limit',
      ),
      'codes': await rows(
        'gift_codes?select=*&order=created_at.desc&limit=$limit',
      ),
      // 채팅 조회가 실패해도 **패널 전체를 죽이지 않는다.** 공지·우편·코드는
      // 채팅과 무관한데, 한 테이블이 없거나 권한이 어긋났다고 관리 화면이
      // 통째로 안 열리면 그때 손쓸 방법이 사라진다(실제로 그렇게 깨뜨렸다).
      'chat': await listChat().catchError((Object e) {
        stderr.writeln('[admin] chat 조회 건너뜀: $e');
        return const <Map<String, dynamic>>[];
      }),
    };
  }

  /// 운영자 이름으로 전체 채팅에 글을 쓴다.
  ///
  /// `is_admin = true` 는 **service_role 로만** 넣을 수 있다(RLS 가 클라이언트의
  /// true 삽입을 막는다) — 이게 없으면 누구나 닉네임을 '운영자'로 바꿔 사칭한다.
  ///
  /// ⚠️ [userId] 는 **실재하는 계정 uuid** 여야 한다. `chat_messages.user_id` 는
  /// NOT NULL + auth.users 참조이고, 무엇보다 앱의 `recent()` 가 파싱에 실패하면
  /// **목록 전체를 빈 배열로** 돌려준다 — 잘못된 값 하나가 모든 유저의 채팅창을
  /// 비워버린다.
  Future<void> insertAdminChat({
    required String userId,
    required String nickname,
    required String body,
  }) => insertRow('chat_messages', {
    'user_id': userId,
    'nickname': nickname,
    'body': body,
    'is_admin': true,
  });

  /// 최근 채팅(운영 모더레이션용). 부적절한 글을 지우려면 먼저 보여야 한다.
  ///
  /// 컬럼을 나열하지 않고 `select=*` 를 쓴다 — `is_admin` 을 아직 추가하지 않은
  /// 프로젝트에서도 그대로 동작해야 한다(마이그레이션 전에 패널이 죽으면 안 된다).
  Future<List<Map<String, dynamic>>> listChat({int limit = 40}) async {
    final res = await _http.get(
      Uri.parse(
        '$supabaseUrl/rest/v1/chat_messages'
        '?select=*&order=created_at.desc&limit=$limit',
      ),
      headers: _headers,
    );
    if (res.statusCode != 200) {
      throw StateStoreException('chat 조회 실패: ${res.statusCode} ${res.body}');
    }
    return (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
  }

  // ── 운영 설정(ops_settings, 2026-09-15) — 텔레그램 확인 대기·채팅 요약 기준 등 ──

  /// [key] 의 값. 없으면 null.
  Future<String?> getSetting(String key) async {
    final res = await _http.get(
      Uri.parse(
        '$supabaseUrl/rest/v1/ops_settings'
        '?select=value&key=eq.${Uri.encodeQueryComponent(key)}&limit=1',
      ),
      headers: _headers,
    );
    if (res.statusCode != 200) {
      throw StateStoreException('설정 조회 실패: ${res.statusCode} ${res.body}');
    }
    final rows = jsonDecode(res.body) as List;
    if (rows.isEmpty) return null;
    return (rows.first as Map<String, dynamic>)['value'] as String?;
  }

  /// [key] 에 [value] 를 넣는다(있으면 덮어쓴다).
  Future<void> putSetting(String key, String value) async {
    final res = await _http.post(
      Uri.parse('$supabaseUrl/rest/v1/ops_settings?on_conflict=key'),
      headers: {
        ..._headers,
        'Prefer': 'resolution=merge-duplicates,return=minimal',
      },
      body: jsonEncode([
        {
          'key': key,
          'value': value,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        },
      ]),
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('설정 저장 실패: ${res.statusCode} ${res.body}');
    }
  }

  /// 운영자 채팅 금지(2027-01-01, `_sql_20270101_chat_mute.sql`) — [until] 까지. null 이면 풀고 경고 기록도 지운다.
  Future<void> setChatMute(String userId, {required DateTime? until}) async {
    final res = await _http.post(
      Uri.parse('$supabaseUrl/rest/v1/chat_mutes?on_conflict=user_id'),
      headers: {
        ..._headers,
        'Prefer': 'resolution=merge-duplicates,return=minimal',
      },
      body: jsonEncode([
        {
          'user_id': userId,
          'muted_until': until?.toUtc().toIso8601String(),
          'reason': 'admin',
          if (until == null) ...{'strikes': 0, 'last_strike_at': null},
        },
      ]),
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('채팅 금지 실패: ${res.statusCode} ${res.body}');
    }
  }

  Future<void> deleteSetting(String key) =>
      deleteRow('ops_settings', 'key', key);

  /// 일일 리포트와 같은 통계(RPC `bugchamp_daily_stats`).
  Future<Map<String, dynamic>> dailyStats() async {
    final res = await _http.post(
      Uri.parse('$supabaseUrl/rest/v1/rpc/bugchamp_daily_stats'),
      headers: _headers,
      body: '{}',
    );
    if (res.statusCode != 200) {
      throw StateStoreException('통계 실패: ${res.statusCode} ${res.body}');
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  /// 행 1개 삽입(운영 등록). 실패는 예외 — 조용히 넘기면 "올렸는데 없다"가 된다.
  Future<void> insertRow(String table, Map<String, dynamic> row) async {
    final res = await _http.post(
      Uri.parse('$supabaseUrl/rest/v1/$table'),
      headers: {..._headers, 'Prefer': 'return=minimal'},
      body: jsonEncode([row]),
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('$table 등록 실패: ${res.statusCode} ${res.body}');
    }
  }

  /// 운영 행 삭제. [column] 기준 1건(공지·우편은 id, 코드는 code).
  /// 공지 고정 켜기/끄기(운영 패널, 2026-10-05) — 고정한 공지를 풀려면 지우고 다시 써야 했다.
  Future<void> setNoticePinned(String id, bool pinned) async {
    final res = await _http.patch(
      Uri.parse(
        '$supabaseUrl/rest/v1/notices?id=eq.${Uri.encodeComponent(id)}',
      ),
      headers: _headers,
      body: jsonEncode({'pinned': pinned}),
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('공지 고정 변경 실패: ${res.statusCode}');
    }
  }

  Future<void> deleteRow(String table, String column, String value) async {
    final res = await _http.delete(
      Uri.parse(
        '$supabaseUrl/rest/v1/$table?$column=eq.${Uri.encodeComponent(value)}',
      ),
      headers: _headers,
    );
    if (res.statusCode >= 300) {
      throw StateStoreException('$table 삭제 실패: ${res.statusCode}');
    }
  }

  /// 기본키 충돌을 "이미 처리됨"으로 읽는 1회성 삽입.
  Future<bool> _insertOnce(String table, Map<String, dynamic> row) async {
    final res = await _http.post(
      Uri.parse('$supabaseUrl/rest/v1/$table'),
      headers: {..._headers, 'Prefer': 'return=minimal'},
      body: jsonEncode([row]),
    );
    if (res.statusCode == 409) return false; // 기본키 중복 = 이미 받음
    if (res.statusCode >= 300) {
      throw StateStoreException('$table insert 실패: ${res.statusCode}');
    }
    return true;
  }

  /// [now] 가 게시 기간 안인지(둘 다 null 이면 항상 유효).
  static bool _inWindow(Object? startsAt, Object? endsAt, DateTime now) {
    final t = now.toUtc();
    if (startsAt is String) {
      final s = DateTime.tryParse(startsAt)?.toUtc();
      if (s != null && t.isBefore(s)) return false;
    }
    if (endsAt is String) {
      final e = DateTime.tryParse(endsAt)?.toUtc();
      if (e != null && !t.isBefore(e)) return false;
    }
    return true;
  }

  void close() => _http.close();
}

class StateStoreException implements Exception {
  StateStoreException(this.message);
  final String message;
  @override
  String toString() => 'StateStoreException: $message';
}
