import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:core_save/core_save.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/save_repository.dart';
import 'combat_power.dart';
import 'device_session.dart';
import 'game_server.dart';
import 'pvp_backend.dart';
import 'providers.dart';
import 'save_controller.dart';

/// 앱 시작 시 서버와 세이브를 맞춘다.
///
/// 서버 권위 모델에서는 **서버에 세이브가 있어야** 구매·전투가 동작한다.
/// 그런데 기존 유저는 진행도가 기기에만 있으므로, 최초 1회 올려줘야 한다.
///
/// 규칙:
/// - 서버에 세이브가 **있으면** → 그걸 채택한다(서버가 진실).
/// - **없으면** → 로컬 것을 올린다(진행도 이관).
///
/// ⚠️ 순서를 뒤집으면 안 된다. 서버가 빈 세이브를 만들고 앱이 그걸 채택하면
/// 기존 진행도가 통째로 날아간다.
Future<void> syncWithServer(WidgetRef ref) => syncSaveWith(
  server: ref.read(gameServerProvider),
  ctrl: ref.read(saveControllerProvider.notifier),
  localSave: () => ref.read(saveControllerProvider.future),
);

/// [syncWithServer] 의 알맹이 — `WidgetRef` 없이 테스트할 수 있게 분리했다
/// (Riverpod 3 의 WidgetRef 는 sealed 라 가짜로 만들 수 없다).
///
/// [localSave] 는 **Future 를 돌려주는 함수**다. 세이브가 아직 로딩 중일 수
/// 있어서(첫 실행) 값을 바로 요구하면 안 된다.
Future<void> syncSaveWith({
  required GameServer server,
  required SaveController ctrl,
  required Future<SaveGame> Function() localSave,
}) async {
  if (!server.available) return;
  // 조회 → 비교 → 채택 사이에 업로드가 끼면 낡은 조회 결과로 방금 올린 진행을 덮는다.
  await withServerSaveLock(
    () => _syncSaveLocked(server: server, ctrl: ctrl, localSave: localSave),
  );
}

Future<void> _syncSaveLocked({
  required GameServer server,
  required SaveController ctrl,
  required Future<SaveGame> Function() localSave,
}) async {
  // 앱을 갓 켜면 **저장된 세션 토큰이 만료**돼 있을 수 있다. Supabase 가
  // 백그라운드로 토큰을 갱신하는 동안 첫 조회가 401 을 맞는다(콜드스타트 경쟁).
  // 인증이 준비될 시간을 주고 몇 번 재시도한다 — 여기서 포기하면 이번 실행 내내
  // 서버 세이브를 채택하지 못해, 다른 기기에서 더 진행한 상태가 묻힌다.
  final state = await fetchStateWithAuthRetry(server.fetchState);
  if (!state.isOk) {
    debugPrint('[sync] 서버 상태 조회 실패: ${state.error}');
    return; // 로컬 유지 — 연결이 없다고 진행도를 건드리지 않는다.
  }

  final remote = state.save;
  if (remote != null) {
    // ⚠️ **서버를 조건 없이 따르면 안 된다.**
    //
    // 예전에는 그렇게 했다. 마지막 업로드가 실패했거나(크래시·네트워크 끊김)
    // 서버 저장본이 더 오래됐으면, 앱을 켤 때마다 **그 사이 진행이 통째로
    // 사라졌다** — "돈이 줄어든다 · 스테이지가 되돌아간다 · 부화한 곤충이
    // 없어진다"가 전부 이 한 경로였다(2026-08-30 유저 제보).
    // 특히 20260830 은 실행 즉시 죽던 빌드라(R8) 크래시로 flush 를 못 하고,
    // 다음 실행에 되돌아가는 일이 반복됐다.
    //
    // 그래서 **더 진행된 쪽**을 남긴다. 판단 기준은 `lastSeen` 이 아니라
    // **진행도**다 — 시계는 기기마다 틀어질 수 있지만 스테이지·레벨은
    // 되돌아갈 이유가 없다.
    final local = await localSave();
    if (_localIsAhead(local, remote)) {
      debugPrint('[sync] 로컬이 더 진행됨 — 서버 채택을 건너뛴다');
      // 횟수는 서버 것까지 이어 센다 — 서버는 횟수를 줄이지 않아서, 안 맞추면 이 기기 내용이 다른 기기가
      // 남긴 큰 횟수로 저장되고 다음 동점 판정에서 이 기기의 새 변경이 "옛 것"으로 진다.
      await ctrl.catchUpSaveRev(
        (remote['rev'] as num?)?.toInt() ?? 0,
        createdAt: DateTime.tryParse('${remote['createdAt']}')?.toUtc(),
      );
      // 다음 주기 업로드가 서버를 따라잡게 둔다(여기서 올리면 중복 경로가 된다).
      return;
    }
    await ctrl.adoptServerSave(remote);
    return;
  }

  // 서버에 없음 → 로컬을 이관한다.
  //
  // ⚠️ `requireValue` 를 쓰면 안 된다. **완전 신규 설치**에서는 세이브가 아직
  // 로딩 중(AsyncLoading)이라 즉시 예외가 나고, 타이틀이 "불러오는 중"에서
  // 영영 멈춘다(기존 유저는 세이브가 이미 있어 이 경로를 안 밟는다).
  // 로드가 끝날 때까지 기다렸다가 이관한다.
  final local = await localSave();
  final res = await server.bootstrap(local.toJson());
  if (res.isOk) {
    debugPrint('[sync] 로컬 세이브를 서버로 이관했다');
  } else if (res.save != null) {
    // 그사이 다른 기기가 먼저 올렸다 → 서버 것을 따른다.
    await ctrl.adoptServerSave(res.save!);
  } else {
    debugPrint('[sync] 이관 실패: ${res.error}');
  }
}

/// 인증이 아직 준비 안 됐거나 일시적 오류라 재시도할 가치가 있는지.
///
/// 401 은 보통 "저장된 토큰이 만료됐고 갱신이 진행 중"이라는 뜻이라
/// 여기서만 재시도 대상으로 본다(다른 경로에서는 401 을 재시도하지 않는다).
bool _authNotReady(ServerResult r) =>
    r.status == 401 || r.status == 0 || r.status >= 500;

/// 상태 조회를 하되, 인증이 아직 준비 안 됐으면(콜드스타트 토큰 갱신 중)
/// 준비될 때까지 짧게 재시도한다. 성공하거나 재시도가 소진되면 반환.
///
/// 진짜 실패(잘못된 토큰 등)면 재시도를 다 쓰고 마지막 실패를 그대로 돌려준다
/// — 호출부는 지금처럼 로컬을 유지한다.
@visibleForTesting
Future<ServerResult> fetchStateWithAuthRetry(
  Future<ServerResult> Function() fetch, {
  int maxAttempts = 7,
  Duration delay = const Duration(milliseconds: 700),
}) async {
  var state = await fetch();
  for (var i = 1; i < maxAttempts && !state.isOk && _authNotReady(state); i++) {
    await Future<void>.delayed(delay);
    state = await fetch();
  }
  return state;
}

/// 이 실패를 **연결 끊김**으로 볼 것인가.
///
/// `status == 0` 은 요청이 서버에 닿지도 못한 경우(네트워크 오류)다. 그 외에는
/// **응답을 받았다는 뜻이므로 네트워크는 멀쩡하다** — 막으면 안 된다.
/// 특히 `401 no_session` 은 **게스트라 세션이 없는 정상 상태**이고, 이걸 끊김으로
/// 세면 로그인 안 한 유저가 게임을 아예 못 한다.
bool countsAsDisconnect(int status) => status == 0;

/// 서버 연결이 끊겼는지. 화면(앱 셸)이 듣고 **게임을 멈춘 뒤 재접속을 요구**한다.
///
/// 이 게임은 오프라인 플레이를 허용하지 않는다 — 타이틀에서 네트워크가 없으면
/// 입장 자체를 막는다. 그런데 **입장 뒤에는** 감시가 없어서, 끊긴 채 계속 놀다가
/// 앱을 껐다 켜면 서버의 낡은 세이브를 채택하며 그동안의 진행이 사라졌다.
/// 들어온 뒤에도 같은 기준을 적용한다.
final serverDisconnected = ValueNotifier<bool>(false);

/// 기기 권위 세이브를 **주기적으로 서버에 올린다**(저장·백업).
///
/// 솔로 루프는 기기가 즉시 처리하고, 이 업로더가 변경분이 있을 때만
/// 몇 초마다 `/save` 로 올린다 — 서버는 보호필드(트로피·IAP)·골드상한만
/// 손대고 저장한다. 앱이 백그라운드로 갈 때도 [flush] 한다(놓친 진행 방지).
///
/// 변경이 없으면 올리지 않아 **호출 수를 억제**한다(AFK 중엔 사실상 0).
class ServerSaveUploader {
  ServerSaveUploader(this._ref);

  final WidgetRef _ref;
  Timer? _timer;

  /// 마지막으로 올린 세이브의 직렬화(변경 감지용).
  String? _lastUploaded;
  bool _inFlight = false;

  /// 연속 실패 횟수. [_failThreshold] 를 넘으면 끊긴 것으로 본다.
  int _fails = 0;

  /// 몇 번 연속 실패해야 "끊김"인가. 한 번의 실패로 튕기면 지하철에서
  /// 잠깐 끊길 때마다 쫓겨난다 — 짧게 재시도해 보고 판단한다.
  @visibleForTesting
  static const failThreshold = 3;

  /// 실패 뒤 재시도 간격. 60초를 그대로 기다리면 유저가 3분 동안
  /// **저장되지 않는 줄 모르고** 논다.
  static const retryDelay = Duration(seconds: 10);

  Timer? _retry;

  /// 랭킹 프로필을 마지막으로 올린 시각. 세이브(60초)와 **다른 주기**다.
  DateTime? _rankPushedAt;

  /// 랭킹 프로필 갱신 주기.
  ///
  /// 예전엔 **랭킹 화면을 열 때만** 올렸다 — 랭킹을 안 여는 유저는 값이
  /// 영영 낡은 채로 남아, 랭킹판이 실제 진행도와 어긋났다(2026-09-01 지적).
  ///
  /// 그렇다고 세이브 업로드(60초)마다 올리면 DB 쓰기가 유저당 하루 120회다
  /// (1,000명이면 월 360만). 4시간이면 유저당 하루 0.5회 — **랭킹 화면을
  /// 열 때마다 쓰던 지금보다 오히려 적으면서** 항상 4시간 이내로 최신이다.
  static const rankPushPeriod = Duration(hours: 4);

  /// 업로드 주기. 세이브 **전체**를 올리는 호출이라 짧을수록 트래픽·서버
  /// 인스턴스 시간이 그대로 늘어난다(10초였을 때 하루 8 vCPU-시간까지 갔다).
  /// 백그라운드 전환 때도 [flush] 하므로 진행도 손실 위험은 낮다.
  static const period = Duration(seconds: 60);

  void start() {
    if (!_ref.read(gameServerProvider).available) return;
    _timer?.cancel();
    _timer = Timer.periodic(period, (_) => flush());
  }

  /// 랭킹 프로필을 주기적으로 올린다([rankPushPeriod]).
  ///
  /// 실패해도 재시도하지 않는다 — 다음 주기에 다시 온다. 세이브 업로드를
  /// 막지 않도록 기다리지도 않는다(fire-and-forget).
  void _maybePushRank(SaveGame save) {
    final now = _ref.read(clockProvider).now().toUtc();
    final last = _rankPushedAt;
    if (last != null && now.difference(last) < rankPushPeriod) return;
    _rankPushedAt = now;
    final backend = _ref.read(pvpBackendProvider);
    if (!backend.isRemote) return;
    final power = displayCombatPower(
      save,
      _ref.read(gameDataProvider).value,
      now,
    );
    unawaited(
      backend.pushTrophies(
        me: PvpProfile.me(
          save,
          power: power,
          now: now,
          battle: _ref.read(gameDataProvider).value?.battleConfig,
        ),
      ),
    );
  }

  /// 변경분이 있으면 서버에 올린다. 이미 올린 상태면 건너뛴다.
  Future<void> flush() async {
    final server = _ref.read(gameServerProvider);
    if (!server.available || _inFlight) return;
    // 화면의 `ref` 는 잠금을 기다리는 사이 닫힐 수 있다 — 필요한 것을 **지금** 쥐어 둔다.
    final ctrl = _ref.read(saveControllerProvider.notifier);
    final repo = _ref.read(saveRepositoryProvider);
    _inFlight = true;
    try {
      // 다른 서버 세이브 흐름(우편·결제·전투)과 한 줄로 선다 — 받기 직전에 읽은 세이브가
      // 받기 직후 서버에 도착하면 받은 것이 되돌아간다([withServerSaveLock]).
      await withServerSaveLock(() => _flushLocked(server, ctrl, repo));
    } finally {
      _inFlight = false;
    }
  }

  /// [flush] 의 알맹이 — 잠금 안에서 돈다. 올릴 세이브도 **잠금을 잡은 뒤** 읽는다.
  Future<void> _flushLocked(
    GameServer server,
    SaveController ctrl,
    SaveRepository repo,
  ) async {
    // 다른 기기에 밀려났다 — 올리면 그 기기의 진행을 덮는다(서버도 거절한다).
    if (DeviceSession.taken.value) return;
    // ⚠️ 세이브를 못 읽은 상태의 화면값은 **초기 세이브**다. 올리면 서버의
    // 멀쩡한 계정을 그걸로 덮어쓴다. 사람이 고칠 때까지 올리지 않는다.
    if (repo.lastFailure != null) return;
    final save = ctrl.latestSave;
    if (save == null) return;

    final json = save.toJson();
    final encoded = jsonEncode(json);
    if (encoded == _lastUploaded) return; // 변경 없음 → 호출 안 함

    try {
      final res = await server.uploadSave(json);
      if (res.isOk) {
        _lastUploaded = encoded;
        _maybePushRank(save);
        // 서버가 값을 고쳤으면 채택해 화면과 맞춘다. 세 경우다 —
        //  · `clamped`: 골드·칸수를 잘랐다(치팅 의심).
        //  · `season`: 앱을 켜둔 채 주간 경계를 넘겨 **서버가 시즌을 정산**했다.
        //  · `eventReward`: 대회 회차 보상을 지급했다(회차당 1회).
        //  · `eventBadges`: 참가 뱃지를 채웠다(계정당 1회).
        //  · `pvpRankReward`: 결투 시즌 순위 보상을 지급했다(시즌당 1회).
        // 이때만 세이브가 실려 온다(전부 드물어 이그레스 부담이 없다).
        // ⚠️ 새 사유를 서버에 추가하면 **여기 조건도 같이** 넓혀야 한다 —
        // 안 그러면 서버는 지급했는데 앱은 채택하지 않아, 화면에 안 보이다가
        // 다음 업로드에서 낡은 값이 덮어쓴다.
        final data = res.data;
        final season = data?['season'] == true;
        final rewarded = data?['eventReward'] is Map;
        final badged = data?['eventBadges'] == true;
        final pvpRank = data?['pvpRankReward'];
        final abyssRank = data?['abyssRankReward'];
        final leagueResult = data?['pvpLeagueResult'];
        if ((data?['clamped'] == true ||
                season ||
                rewarded ||
                badged ||
                pvpRank is Map ||
                leagueResult is Map ||
                abyssRank is Map ||
                // 왕중왕전 결과(2026-11-10) — 진 곤충이 표본이 됐다(주 1회).
                data?['kotk'] is num) &&
            res.save != null) {
          // 왕중왕전 결과 팝업에 보일 곤충 — 채택하면 참가 기록(ktE)이 비므로 그 전에 적어 둔다.
          final kotkBug = _ref.read(saveControllerProvider).value?.kotkEntryBug;
          await ctrl.adoptServerSave(res.save!);
          _lastUploaded = jsonEncode(res.save);
          final kotkPlace = data?['kotk'];
          if (kotkPlace is num) {
            ctrl.pendingKotkPlace = kotkPlace.toInt();
            ctrl.pendingKotkBug = kotkBug;
            ctrl.pendingKotkN = (data?['kotkN'] as num?)?.toInt();
          }
          // 대회 회차 보상 — 서버가 지급했다. 회차당 1회다.
          final reward = data?['eventReward'];
          if (reward is Map) {
            ctrl.pendingEventReward = EventRewardReport.fromJson(
              Map<String, dynamic>.from(reward),
            );
          }
          // 리그 결산이 오면 그 팝업 하나로 보인다(젤리 포함) — 옛 순위 보상 모양은
          // 1.0.13 이하 앱 호환용이라 같이 오지만 두 번 띄우지 않는다.
          if (leagueResult is Map) {
            ctrl.pendingLeagueResult = LeagueResultReport.fromJson(
              Map<String, dynamic>.from(leagueResult),
            );
          } else if (pvpRank is Map) {
            ctrl.pendingPvpRankReward = PvpRankRewardReport.fromJson(
              Map<String, dynamic>.from(pvpRank),
            );
          }
          if (abyssRank is Map) {
            ctrl.pendingAbyssRankReward = PvpRankRewardReport.fromJson({
              ...Map<String, dynamic>.from(abyssRank),
              'season': abyssRank['week'],
            });
          }
          final report = data?['seasonReport'];
          if (season && report is Map) {
            // 전투 탭이 다음 빌드에서 "시즌 종료" 다이얼로그로 보여준다.
            ctrl.pendingSeason = SeasonReport.fromJson(
              Map<String, dynamic>.from(report),
            );
          }
        }
      } else if (isSessionTaken(res)) {
        // 다른 기기가 나중에 켜졌다 — 화면이 "다른 기기에서 접속 중"으로 덮는다.
        // 연결은 멀쩡하니 끊김으로 세지 않는다.
        return;
      } else if (await _adoptIfStale(res, ctrl)) {
        // 이 기기 세이브가 낡았다(다른 기기가 그 뒤에 더 저장했다) — 서버 것을 받았다.
        _lastUploaded = jsonEncode(res.errorData['save']);
      } else if (res.status == 409) {
        // 서버에 저장본이 없다 → 최초 이관(부트스트랩)이 먼저.
        final boot = await server.bootstrap(json);
        if (boot.isOk) _lastUploaded = encoded;
      } else {
        debugPrint('[save] 업로드 실패(${res.status}): ${res.error}');
        _onFail(res.status);
        return;
      }
      _onOk();
    } catch (e) {
      debugPrint('[save] 업로드 예외: $e');
      _onFail(0);
    }
  }

  void _onOk() {
    _fails = 0;
    _retry?.cancel();
    _retry = null;
    serverDisconnected.value = false;
  }

  /// 실패를 끊김으로 셀지 판단한다.
  ///
  /// ⚠️ **`status == 0`(네트워크 오류)만 끊김이다.** 다른 실패는 연결 문제가
  /// 아니라 막으면 안 된다:
  ///  - `401 no_session` — **게스트는 세션이 없어 업로드가 항상 실패한다.**
  ///    이걸 세면 로그인 안 한 유저는 게임을 아예 못 한다(실제로 그랬다).
  ///  - `4xx` — 서버가 요청을 거절한 것이지 연결은 멀쩡하다.
  ///  - `5xx` — 서버 문제다. 유저 네트워크를 탓하며 가둘 일이 아니다.
  void _onFail(int status) {
    if (!countsAsDisconnect(status)) {
      // **HTTP 응답을 받았다는 건 네트워크가 살아 있다는 뜻이다.**
      // 끊김 화면이 떠 있었다면 걷어주고, 조용히 다음 주기에 다시 시도한다.
      _fails = 0;
      serverDisconnected.value = false;
      return;
    }
    _fails++;
    if (_fails >= failThreshold) {
      serverDisconnected.value = true;
      return; // 화면이 재접속을 요구한다 — 여기서 계속 두드리지 않는다.
    }
    _retry?.cancel();
    _retry = Timer(retryDelay, flush);
  }

  /// 재접속 시도(끊김 화면의 "다시 시도"). 성공하면 true.
  Future<bool> reconnect() async {
    _fails = 0;
    // 변경 감지를 무력화해 **반드시 한 번 올려본다** — 안 그러면 올릴 게
    // 없을 때 실패인지 성공인지 알 수 없다.
    _lastUploaded = null;
    await flush();
    return !serverDisconnected.value;
  }

  /// "이 기기에서 계속하기"(한 기기만 접속, 1.0.16). 다시 쥐고 **서버 저장본을 그대로 받는다** —
  /// 그동안 다른 기기에서 한 진행이 진짜다. 이 기기의 화면값은 낡았으니 비교하지 않는다
  /// ([_localIsAhead] 를 타면 낡은 쪽이 "더 진행됨"으로 보일 수 있다). 성공하면 true.
  Future<bool> takeOver() async {
    final server = _ref.read(gameServerProvider);
    final ctrl = _ref.read(saveControllerProvider.notifier);
    // 잠금이 진행 중인 업로드가 끝나길 기다려 준다 — 그게 409 로 돌아오며 밀려남을 다시 켜지 않게.
    return withServerSaveLock(() async {
      DeviceSession.claimed = false;
      final state = await server.fetchState();
      if (!state.isOk || !DeviceSession.claimed) return false;
      final remote = state.save;
      if (remote != null) {
        await ctrl.adoptServerSave(remote);
        _lastUploaded = jsonEncode(remote);
      }
      DeviceSession.taken.value = false;
      return true;
    });
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _retry?.cancel();
    _retry = null;
  }
}

/// 업로드가 낡은 기기 세이브라 거절됐으면([isStaleSave]) 함께 온 서버 저장본을 채택한다. 채택했으면 true.
///
/// 2026-11-12: 낡은 기기의 업로드를 서버가 받아 주던 시절, 그 세이브가 최신 진행을 덮었고 진짜 기기의 다음
/// 업로드가 "갑자기 늘었다"로 잘렸다(골드 48조). 이제 서버가 거절하고 저장본을 돌려주면 이 기기가 그걸 받는다.
Future<bool> _adoptIfStale(ServerResult res, SaveController ctrl) async {
  if (!isStaleSave(res)) return false;
  final fresh = res.errorData['save'];
  if (fresh is! Map<String, dynamic>) return false;
  debugPrint('[save] 이 기기 세이브가 낡았다 — 서버 저장본을 받는다');
  await ctrl.adoptServerSave(fresh);
  return true;
}

/// 지금 즉시 서버에 올린다(60초 주기 업로드를 기다리지 않는다).
///
/// **다음 실행에서 서버 세이브에 덮이면 안 되는 변경** 직후에 부른다.
/// 실제 사고: 닉네임을 정하고 60초 안에 앱을 끄면, 서버에는 이관 시점의
/// (닉네임 없는) 세이브가 남아 있다. 다음 실행에 [syncWithServer] 가 그걸
/// 채택하면서 닉네임이 사라지고 입력창이 매번 다시 떴다.
Future<void> pushSaveNow(WidgetRef ref) => ServerSaveUploader(ref).flush();

/// 낡은 세이브라 거절됐을 때 서버 저장본을 받는 함수 — [SaveController] 가 시작할 때 채운다.
Future<void> Function(Map<String, dynamic> json)? adoptStaleSave;

/// 서버가 **세이브를 고쳐서 돌려주는 액션 직전에** 최신 로컬 세이브를 올린다.
/// 성공했을 때만 true.
///
/// 이걸 건너뛰면 이렇게 된다: 서버에는 최대 60초 낡은 세이브가 있는데, 서버가
/// 그 위에 보상을 얹어 돌려주고 앱이 그걸 채택한다 → **최근 1분의 진행(골드·
/// 곤충·업그레이드)이 통째로 사라진다.** 그래서 실패하면 호출부는 액션 자체를
/// 진행하지 않는다(다음 주기 업로드가 따라잡은 뒤 다시 시도하면 된다).
///
/// 전투·우편수령·코드사용이 같은 함수를 쓴다 — 한 곳이라도 빠지면 그 경로에서만
/// 진행도가 사라지는, 재현하기 어려운 버그가 된다.
///
/// [latest] 는 세이브 **값이 아니라 읽는 함수**다(2026-10-05). 잠금을 잡은 **뒤에** 읽어야
/// 앞선 흐름(우편 받기 등)이 채택한 결과가 실린다 — 호출부가 미리 읽어 둔 세이브를 넘기던 시절,
/// 결제 복원이 받기 전에 읽은 세이브를 받기 직후 올려 서버 골드가 되돌아갔다.
/// 호출부는 "올리기 → 서버 행동 → 채택"을 통째로 [withServerSaveLock] 으로 감싼다. 이 함수도
/// 스스로 잠금을 잡으므로(같은 흐름 안이면 그대로 통과) 홀로 불려도 다른 흐름과 엇갈리지 않는다.
Future<bool> flushSaveBeforeServerAction(
  GameServer server,
  SaveGame? Function() latest,
) async {
  if (!server.available) return true; // 서버 미연결이면 로컬 경로로 진행
  return withServerSaveLock(() async {
    final save = latest();
    if (save == null) return false;
    final json = save.toJson();
    final res = await server.uploadSave(json);
    if (res.isOk) return true;
    // 이 기기 세이브가 낡았다 — 이번 행동은 하지 않는다(낡은 화면에서 고른 행동이다).
    // 저장본은 **바로 받는다**(2026-12-31) — 주기 업로드(60초)에 맡기던 시절 그동안 누르는 버튼이 모두 실패했다
    // (결투 시작을 45초 동안 20번 넘게 누른 유저). 다시 누르면 된다.
    if (isStaleSave(res)) {
      if (res.errorData['save'] case final Map<String, dynamic> fresh) {
        await adoptStaleSave?.call(fresh);
      }
      return false;
    }
    // 저장본이 없다 = 최초 이관이 먼저. 다른 기기에 밀려난 409 는 아니다.
    if (res.status == 409 && !isSessionTaken(res)) {
      return (await server.bootstrap(json)).isOk;
    }
    return false;
  });
}

/// 서버 세이브 잠금이 지금 이 흐름에 잡혀 있다는 표시(Zone 값).
///
/// 잠금 안에서 만든 타이머·`unawaited` 작업도 같은 Zone 을 물려받는다 — 그래서 bool 이 아니라
/// **잡고 있는 동안만 참**인 객체를 둔다. 풀린 뒤에 깨어난 작업(업로드 재시도 타이머 등)은
/// 재진입으로 오해받지 않고 줄을 다시 선다.
class _LockHold {
  bool active = true;
}

final Object _lockZoneKey = Object();

/// 잠금이 잡혀 있는가 · 기다리는 흐름(먼저 온 순서).
///
/// "앞 흐름의 Future 가 끝나면" 식의 체인으로 만들지 않는다 — Future 완료는 **그 Future 를 만든
/// Zone** 의 마이크로태스크로 전해져서, 그 Zone 이 더는 돌지 않으면(위젯 테스트의 FakeAsync 가
/// 끝난 뒤) 다음 흐름이 영영 깨어나지 못한다. 대신 기다리는 쪽이 **자기 Zone 에서** 만든
/// Completer 를 줄에 세우고, 놓는 쪽이 다음 사람 것을 완료해 소유권을 넘긴다.
bool _lockHeld = false;
final _lockWaiters = Queue<Completer<void>>();

/// **서버 세이브를 만지는 흐름을 한 줄로 세운다**(앱 전역, 2026-10-05).
///
/// 실제 사고(운영 로그 2026-10-05 12:08 UTC): 앱 복귀 때 결제 복원이 상품마다 "업로드 →
/// `/purchase` → 채택"을 하는 사이에 우편 받기가 끼었다. 우편이 서버 저장본에 골드를 더한
/// **직후**, 결제 흐름이 **받기 전에 읽어 둔 세이브**를 올렸고 서버는 골드 감소를 소비로
/// 받아들였다 → `/purchase` 가 되돌아간 세이브를 돌려주고 앱이 채택해 화면 골드도 되돌아갔다
/// ("우편을 받으면 받아지고 바로 이전으로 돌아간다").
///
/// 규칙:
///  - "로컬 세이브 업로드 → 서버 행동 → [SaveController.adoptServerSave]" 를 통째로 이 안에서 돈다.
///    주기 업로더([ServerSaveUploader.flush])도 같다.
///  - 올릴 세이브는 **잠금을 잡은 뒤** 읽는다([flushSaveBeforeServerAction] 의 `latest`).
///  - 서버 왕복과 채택 구간만 쥔다 — 결투 재생·카드 고르기 같은 긴 화면 동안 쥐면 업로드가 멈춘다.
///  - `adoptServerSave` 자체는 잠금을 잡지 않는다(바깥 흐름이 잡는다). 같은 흐름 안에서 다시
///    부르면 그대로 통과한다(재진입 — 교착 없음).
Future<T> withServerSaveLock<T>(Future<T> Function() body) async {
  final hold = Zone.current[_lockZoneKey];
  if (hold is _LockHold && hold.active) return body();
  if (_lockHeld) {
    final turn = Completer<void>();
    _lockWaiters.add(turn);
    await turn.future; // 앞 흐름이 놓으면서 소유권을 넘겨준다(_lockHeld 는 참 그대로).
  } else {
    _lockHeld = true;
  }
  final mine = _LockHold();
  try {
    return await runZoned(body, zoneValues: {_lockZoneKey: mine});
  } finally {
    mine.active = false;
    if (_lockWaiters.isNotEmpty) {
      _lockWaiters.removeFirst().complete();
    } else {
      _lockHeld = false;
    }
  }
}

/// 로컬 세이브가 서버 저장본보다 **더 진행됐는가**.
///
/// 시계(`lastSeen`)로 판단하지 않는다 — 기기 시간대가 틀어지면 멀쩡한 진행이
/// 묻힌다. 되돌아갈 이유가 없는 값들만 본다.
///
/// 하나라도 로컬이 앞서고 뒤처지는 게 없으면 로컬이 앞선 것으로 본다.
/// 전부 같으면 저장 횟수([SaveGame.saveRev])가 많은 쪽이다.
/// 애매하면(서로 엇갈리면) **서버를 따른다** — 서버가 진실이라는 기본 원칙은
/// 유지하고, 명백한 되돌림만 막는 게 목적이다.
bool _localIsAhead(SaveGame local, Map<String, dynamic> remoteJson) {
  final SaveGame remote;
  try {
    remote = SaveGame.fromJson(migrateToCurrent(remoteJson));
  } catch (_) {
    // 서버 것을 못 읽으면 로컬을 지킨다.
    return true;
  }
  // ⚠️ 회차가 다르면 **회차만으로 판정을 끝낸다.** 회차 전환은 스테이지 1·
  // 레벨 1·업그레이드 0 으로 일부러 되돌리는 동작이라, 아래 축들로 재면
  // 전환 직후의 로컬이 항상 "뒤처짐"으로 보인다 — 전환하고 60초(업로드 주기)
  // 안에 앱을 끄면 다음 실행에서 전환 전 서버 세이브를 채택해 회차가 조용히
  // 취소된다. 반대 방향(다른 기기가 전환)도 마찬가지다.
  //
  // 비교 기준은 **가 본 최고 난이도**(`topTier`)다(2026-09-15). 가 본 난이도로는
  // 내려갈 수 있어서(`selectTierSave`) 지금 난이도는 합법적으로 줄어든다 —
  // 지금 난이도로 재면 내려간 직후의 로컬이 "뒤처짐"이 되어 선택과 그 사이
  // 진행이 서버 옛 세이브로 덮인다.
  if (local.topTier != remote.topTier) {
    return local.topTier > remote.topTier;
  }
  // 같은 최고 난이도 안에서 난이도만 옮겼다 — 지금 스테이지는 난이도마다 뜻이
  // 달라 비교하지 않고, 대신 **최고 난이도 안의 최고 기록**(`bestStage`)으로 잰다.
  // 다른 기기가 그 사이 최고 난이도에서 더 나아갔으면 그쪽이 앞선 것이다 —
  // 이걸 안 보면 이 기기에서 난이도를 오간 것만으로 그 진행을 덮는다.
  final moved = local.difficultyTier != remote.difficultyTier;
  var ahead = moved;
  bool cmp(num l, num r) {
    if (l > r) ahead = true;
    return l < r; // 뒤처지는 항목이 하나라도 있으면 애매한 것
  }

  final behind = [
    // 지금 칸이 아니라 **가 본 최고**로 잰다(2026-10-05) — 쓰러지면 한 칸 아래로 내려가서
    // (zone_fall.dart), 지금 칸으로 재면 내려간 직후의 로컬이 "뒤처짐"이 되어 서버 옛 세이브가
    // 채택되며 하강이 취소된다. 내려간 것 자체는 저장 횟수(saveRev)가 가른다.
    moved
        ? cmp(local.bestStage, remote.bestStage)
        : cmp(
            math.max(local.bestStage, local.stageNumber),
            math.max(remote.bestStage, remote.stageNumber),
          ),
    cmp(local.level, remote.level),
    cmp(local.bugs.length, remote.bugs.length),
    cmp(
      local.upgradeLevels.values.fold<int>(0, (a, b) => a + b),
      remote.upgradeLevels.values.fold<int>(0, (a, b) => a + b),
    ),
    // 요정(1.0.15) — 요정만 키운 기기가 서버 세이브에 덮이지 않게.
    cmp(_fairyProgress(local), _fairyProgress(remote)),
  ].any((x) => x);
  if (behind) return false;
  if (ahead) return true;
  // 진행도가 **같다** — 저장 횟수가 많은 쪽이 나중 것이다(2026-10-05). 예전엔 동점이면 서버를 따라,
  // 훈련 시작·부위 강화처럼 진행도를 안 바꾸는 변경이 업로드 전에 앱이 꺼지면 사라졌다
  // ("훈련을 눌러도 나갔다 오면 취소돼 있다" 제보).
  return local.saveRev > remote.saveRev;
}

/// 요정 진행도 — 등급 가치 합(합성으로 안 변한다) + 레벨 합 + 도감 칸 수.
/// 알을 얻거나·키우거나·새로 모으면 오르고, 분해·합성만으로는 거의 안 움직인다.
int _fairyProgress(SaveGame s) =>
    fairyStateValue(s.fairy) +
    s.fairy.fairies.fold<int>(0, (a, f) => a + f.level) +
    s.fairy.dex.length;
