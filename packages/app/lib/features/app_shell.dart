import '../domain/play_prefs.dart';
import '../domain/pass_expiry.dart';
import '../domain/guild_service.dart' show kGuildOpen, guildHasRequestsProvider;
import 'guild/guild_screen.dart';
import 'dart:async';
import '../domain/marketing_service.dart';
import 'package:core_models/core_models.dart' show LifeStage, MaterialKind;
import 'package:core_run/core_run.dart' show seasonStartAt;
import 'package:core_save/core_save.dart'
    show SaveGame, abyssRankFloorOf, abyssWeekId;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../domain/audio_service.dart';
import '../domain/iap_service.dart';
import '../domain/notification_service.dart';
import '../domain/notify_prefs.dart';
import '../data/save_repository.dart';
import '../domain/device_session.dart';
import '../domain/server_sync.dart';
import '../domain/update_checker.dart';
import '../domain/providers.dart';
import '../domain/save_controller.dart';
import '../l10n/app_localizations.dart';
import '../ui/art.dart';
import '../ui/labels.dart' show leagueIcon;
import 'battle/league_board_screen.dart' show leagueName;
import '../ui/event_badge.dart';
import '../ui/format.dart' show keepWords, noBreak;
import '../ui/game_dialog.dart';
import '../ui/popup_gate.dart';
import '../ui/tour.dart';
import '../ui/whats_new.dart';
import 'battle/battle_screen.dart';
import 'play/play_screen.dart';
import 'character/equipment_tab.dart';
import 'character/fairy_tab.dart';
import 'character/skill_tab.dart';
import 'research/research_screen.dart';
import 'shop/craft_screen.dart';
import 'title/title_screen.dart';
import '../ui/weekly_summary.dart';
import 'storage/specimen_box.dart';
import 'storage/storage_screen.dart';
import '../ui/colors.dart';
import '../domain/red_dots.dart';
import '../domain/unlocks.dart';
import '../ui/toast.dart';
import '../ui/red_dot.dart';

/// 하단 탭 셸(2쪽 · ⇄ 전환 — [kNavPages]). 세이브 로드 완료 후 표시.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  bool _notifSetup = false;

  /// 일일 알림 예약 맞추기의 줄(앞 작업이 끝나야 다음이 돈다 — [_syncDailyNotifications]).
  Future<void> _dailySync = Future.value();

  /// 기기 권위 세이브 주기 업로드(서버 연결 시에만 동작).
  late final _uploader = ServerSaveUploader(ref);

  /// 앱이 앞에 있는 동안의 버전·점검 게이트 재확인([_recheckGatePeriodic]).
  Timer? _gateTimer;

  /// 게이트 재확인 주기. 켜 둔 채 노는 구버전 앱이 강제 업데이트 뒤에도 몇 시간씩 업로드해
  /// 서버가 정수를 되돌렸다(2026-10-18 운영 요약 — 1.0.21 앱이 1.0.22 서버에 붙음).
  /// `/version` 은 DB 를 안 보는 가벼운 요청이지만 사용자 수만큼 선형으로 늘어난다 — 줄일 땐 요청 수를 본다.
  static const _gatePeriod = Duration(minutes: 10);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // 알림 권한은 추적 권한(ATT) 창이 끝난 뒤에 — 시스템 창이 겹치면 iOS 가 ATT 를 건너뛴다(2026-11-27 심사 반려 2.1).
      unawaited(
        MarketingService.instance.ensureTracking().then((_) {
          if (mounted) _setupNotifications();
        }),
      );
      // 사운드 초기화 + 배경음 시작(설정 on 일 때).
      unawaited(
        AudioService.instance.init().then(
          (_) => AudioService.instance.startBgm(),
        ),
      );
      // ⚠️ 버전/점검 게이트·서버 동기화·닉네임은 **[TitleScreen] 이 이미 끝냈다.**
      //    여기로 되돌리지 말 것 — 게임 화면 위에 차단 다이얼로그가 얹히고,
      //    동기화 전에 닉네임을 묻는 경합이 다시 생긴다.
      _uploader.start();
      _gateTimer = Timer.periodic(
        _gatePeriod,
        (_) => unawaited(_recheckGatePeriodic()),
      );
      // 지난 실행에서 검증이 멈춘 결제를 되살린다. 상점을 열어야만 결제
      // 서비스가 만들어지던 구조라, 여기서 부르는 것이 **구매 스트림 구독의
      // 유일한 보장**이기도 하다(앱을 끈 사이 끝난 결제를 놓치지 않는다).
      unawaited(ref.read(iapServiceProvider).recoverPending());
      // 시작할 때 바로 뜨는 창은 방치 보상(홈)뿐 — 소식은 홈 확성기 버튼의 빨간 점으로(2026-12-28).
      unawaited(queueWhatsNew(context, ref));
      unawaited(queueWeeklySummary(context, ref));
    });
  }

  @override
  void dispose() {
    _uploader.stop();
    _gateTimer?.cancel();
    NotifyPrefs.instance.settings.removeListener(_onNotifyChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    final svc = NotificationService.instance;
    if (state == AppLifecycleState.paused) {
      // 백그라운드 진입 → 놓친 진행이 없게 세이브를 즉시 올린다.
      // (배경음 일시정지는 AudioService 가 스스로 처리한다 — 타이틀 화면에서도
      //  멈춰야 하고 hidden/detached 경로도 잡아야 해서 서비스로 옮겼다.)
      unawaited(_uploader.flush());
      final notify = NotifyPrefs.instance.settings.value;
      // 오프라인 상한(기본 8시간 · 패스는 더 길다) 도달 시 알림 예약.
      if (notify.enabled && notify.offlineFull) {
        final cap = ref.read(saveControllerProvider.notifier).maxOfflineAccrual;
        svc.scheduleOfflineFull(
          after: cap,
          title: l.notifOfflineTitle,
          body: l.notifOfflineBody('${cap.inHours}'),
          quiet: notify.quietHours,
        );
      } else {
        // 부화·선물과 같게 — 꺼져 있으면 남은 예약도 지운다.
        unawaited(svc.cancelOfflineFull());
      }
      // 부화 완료 예정 시각마다 알림 — 앱을 꺼둔 채 기다리는 시간이라
      // 알려주지 않으면 알이 다 익은 채 방치된다.
      final save = ref.read(saveControllerProvider).value;
      if (notify.enabled && notify.hatchDone && save != null) {
        unawaited(
          svc.scheduleHatches(
            save.incubating.values.toList(),
            title: l.notifHatchTitle,
            body: l.notifHatchBody,
            quiet: notify.quietHours,
          ),
        );
      } else {
        unawaited(svc.cancelHatches());
      }
      // 요정 — 둥지의 알이 깨는 시각 · 심부름에서 돌아오는 시각(2026-12-28 — 둥지 58개 중 45개가 다 깬 채
      // 기다리고 있었다). 부화와 같은 스위치를 쓴다.
      if (notify.enabled && notify.hatchDone && save != null) {
        unawaited(
          svc.scheduleFairy(
            nest: save.fairy.nest?.endsAt,
            nestTitle: l.notifFairyNestTitle,
            nestBody: l.notifFairyNestBody,
            errand: save.fairy.errand?.endsAt,
            errandTitle: l.notifFairyErrandTitle,
            errandBody: l.notifFairyErrandBody,
            quiet: notify.quietHours,
          ),
        );
      } else {
        unawaited(svc.cancelFairy());
      }
      // 연구 완료 — 칸마다 끝나는 시각에 한 번(몇 시간~하루 넘게 걸려 꺼 둔 채 끝난다).
      if (notify.enabled && notify.researchDone && save != null) {
        unawaited(
          svc.scheduleResearch(
            [for (final r in save.researchSlots) r.endsAt],
            title: l.notifResearchTitle,
            body: l.notifResearchBody,
            quiet: notify.quietHours,
          ),
        );
      } else {
        unawaited(svc.cancelResearch());
      }
      // 패스 만료 3일 전·12시간 전(2026-10-25 사장님) — 앱을 꺼 둔 사이 패스가 끊기지 않게.
      final iap = ref.read(gameDataProvider).value?.iapConfig;
      if (notify.enabled && save != null && iap != null) {
        final now = ref.read(clockProvider).now().toUtc();
        unawaited(
          svc.schedulePassExpiry(
            passExpiryNotifyTimes(activePasses(save, iap, now), now),
            title: l.notifPassTitle,
            body: l.notifPassBody,
            quiet: notify.quietHours,
          ),
        );
      } else {
        unawaited(svc.cancelPassExpiry());
      }
      // 깜짝선물은 10~25분마다 생긴다 — 매번 알리면 성가시므로 백그라운드
      // 진입 후 몇 개 쌓였을 무렵 **한 번만** 알린다.
      if (notify.enabled && notify.gift) {
        unawaited(
          svc.scheduleGift(
            after: const Duration(minutes: 40),
            title: l.notifGiftTitle,
            body: l.notifGiftBody,
            quiet: notify.quietHours,
          ),
        );
      } else {
        unawaited(svc.cancelGift());
      }
      // 왕중왕전 마감 안내(2026-11-12) — 이번 주가 열린 회차이고 아직 참가하지 않았으면 마감 13시간 전 1회.
      final battle = ref.read(gameDataProvider).value?.battleConfig;
      if (notify.enabled && save != null && battle != null) {
        final now = ref.read(clockProvider).now().toUtc();
        final week = abyssWeekId(now, battle);
        // 이번 주 심연 층(주간 요약용) — 기기 기록이라 여기서 본다.
        unawaited(WeeklyStats.noteAbyss(abyssRankFloorOf(save, week: week)));
        final close = seasonStartAt(now, battle).add(const Duration(days: 6));
        if (battle.kotk.roundOf(week) != null && save.kotkEntryWeek != week) {
          unawaited(
            svc.scheduleKotk(
              at: close.subtract(const Duration(hours: 13)),
              title: l.notifKotkTitle,
              body: l.notifKotkBody,
            ),
          );
        } else {
          unawaited(svc.cancelKotk());
        }
      } else {
        unawaited(svc.cancelKotk());
      }
    } else if (state == AppLifecycleState.resumed) {
      // 복귀 → 오프라인 알림 취소(이미 접속).
      svc.cancelOfflineFull();
      unawaited(svc.cancelHatches());
      unawaited(svc.cancelFairy());
      unawaited(svc.cancelResearch());
      unawaited(svc.cancelPassExpiry());
      unawaited(svc.cancelGift());
      unawaited(svc.cancelKotk());
      // 복귀 즉시 서버와 통신을 확인한다. 안 하면 다음 60초 주기까지
      // **백그라운드에서 끊긴 줄 모르고** 놀고, 반대로 백그라운드에서
      // 회복됐는데 "연결 끊김" 배너가 계속 떠 있기도 한다.
      // reconnect 는 변경 감지를 무력화해 반드시 한 번 올려본다 —
      // flush 만 부르면 세이브가 안 변했을 때 서버에 닿지 않아 확인이 안 된다.
      // 이 업로드가 **다른 기기에 밀려났는지**도 바로 드러낸다(한 기기만 접속, 1.0.16) —
      // 백그라운드에 둔 사이 다른 기기가 켜졌으면 409 → "다른 기기에서 접속 중" 덮개.
      // ⚠️ 복귀 때 서버 세이브를 통째로 받아 오지 않는다(2026-10-04 검토): 방치 보상은 서버가 아니라
      // 기기가 `lastSeen` 으로 정산하므로(`_settleOnResume`) 받아 와도 보상은 같고, 업로드 전 진행만 잃는다.
      // ⚠️ 방치 보상을 **먼저** 정산하고 올린다(2026-10-13). 정산 전 세이브가 먼저 닿으면 서버의 마지막 시각이
      // 지금으로 바뀌어, 몇 초 뒤 올라가는 방치 보상 골드가 "0초 만에 번 돈"으로 잘렸다(운영 요약 1.0.20).
      // 팝업은 홈 화면이 [SaveController.pendingOffline] 으로 띄운다.
      unawaited(() async {
        await ref.read(saveControllerProvider.notifier).settleOffline();
        await _uploader.reconnect();
      }());
      // 백그라운드에서 끝난 결제·보류된 결제를 복귀 즉시 다시 본다.
      unawaited(ref.read(iapServiceProvider).recoverPending());
      // 백그라운드에 오래 두면 그 사이 강제 업데이트·점검이 걸릴 수 있다.
      // 앱을 껐다 켜지 않는 한 게이트를 **다시 보지 않아서**, 차단된 버전으로
      // 계속 노는 상태가 됐다(2026-09-01 지적).
      unawaited(_recheckGateOnResume());
    }
  }

  /// 복귀 시 버전·점검 게이트를 다시 본다. 막혔으면 타이틀로 되돌린다.
  ///
  /// ⚠️ 타이틀이 그 판정을 다시 하므로 여기서는 **되돌리기만** 한다 —
  /// 게임 화면 위에 차단 다이얼로그를 얹지 않는다(초기화 경합의 원인이었다).
  ///
  /// soft(권장)는 되돌리지 않는다. 잠깐 다른 앱을 봤다고 게임이 끊기면
  /// 그게 더 나쁘다.
  Future<void> _recheckGateOnResume() async {
    final verdict = await checkAppVersion();
    if (!mounted) return;
    if (verdict == UpdateVerdict.none || verdict == UpdateVerdict.soft) return;
    // offline 도 되돌린다 — 시작 시 온라인 필수 규칙(2026-08)과 같은 자리다.
    await _backToTitle();
  }

  /// 앱이 앞에 있는 동안 [_gatePeriod] 마다 게이트를 다시 본다 — 복귀 때만 보던 시절, 켜 둔 채 노는
  /// 구버전 앱은 강제 업데이트를 영영 못 만났다. **강제 업데이트·점검만** 되돌린다:
  /// offline 은 놀던 중 잠깐 끊긴 것일 수 있어 게임을 끊지 않는다(연결 끊김 배너가 따로 있다).
  Future<void> _recheckGatePeriodic() async {
    if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return; // 백그라운드 — 복귀할 때 [_recheckGateOnResume] 이 본다.
    }
    final verdict = await checkAppVersion();
    if (!mounted) return;
    if (verdict != UpdateVerdict.hard && verdict != UpdateVerdict.maintenance) {
      return;
    }
    // 되돌리기 전에 진행을 올린다(타이틀이 다시 막는 동안 잃지 않게).
    await _uploader.flush();
    if (!mounted) return;
    await _backToTitle();
  }

  /// 타이틀로 되돌리는 중 — 복귀 확인·주기 확인이 겹쳐 타이틀을 두 번 쌓지 않게(2026-10-27 — 첫 타이틀이 치워지는 동안
  /// 띄운 업데이트 안내가 둘째 타이틀 위에 남아 `_showSoftUpdate` 크래시가 났다).
  bool _leaving = false;

  /// 탭 첫 방문 안내(2026-11-12 사장님 확정) — 첫 실행 둘러보기를 본 새 계정만, 탭마다 한 번.
  /// 탭 화면이 그려진 다음에 짚는다. 다른 창이 떠 있으면 이번엔 건너뛰고 다음 방문 때 다시 본다.
  bool _tabTourRunning = false;
  Future<void> _maybeTabTour(int tab) async {
    final prefs = PlayPrefs.instance;
    if (prefs.loaded && prefs.markTabOpened(tab) && mounted) setState(() {});
    if (tab == 0 || _tabTourRunning || !prefs.loaded || !prefs.tourEligible) {
      return;
    }
    if (prefs.tabToursSeen.contains(tab)) return;
    // 결투는 다 자란 곤충이 생긴 뒤에 안내한다(본 것으로 적지 않는다).
    if (tab == kBattleTabIndex && !ref.read(redDotsProvider).hasAdult) return;
    _tabTourRunning = true;
    try {
      await Future<void>.delayed(const Duration(milliseconds: 450));
      if (!mounted ||
          ref.read(tabIndexProvider) != tab ||
          StartupPopupGate.busy) {
        return;
      }
      final steps = tabTour(AppLocalizations.of(context), tab);
      if (steps.isEmpty) return;
      await prefs.markTabTourSeen(tab);
      if (!mounted) return;
      StartupPopupGate.hold();
      try {
        await showTour(context, steps);
      } finally {
        StartupPopupGate.release();
      }
    } finally {
      _tabTourRunning = false;
    }
  }

  Future<void> _backToTitle() async {
    if (_leaving) return;
    _leaving = true;
    await Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const TitleScreen()),
      (_) => false,
    );
  }

  /// 첫 프레임 후 1회: 알림 권한 요청 + 일일 보상 시각(daily.json)마다 반복 예약.
  /// 그 뒤로는 설정 스위치가 바뀔 때마다 예약을 다시 맞춘다([_onNotifyChanged]).
  Future<void> _setupNotifications() async {
    if (_notifSetup || !mounted) return;
    _notifSetup = true;
    await NotifyPrefs.instance.load();
    await _askNotifPermission(ref.read(saveControllerProvider).value);
    if (!mounted) return;
    await _syncDailyNotifications();
    // load() 가 값을 바꾼 뒤에 붙인다 — 붙이고 읽으면 위 예약이 한 번 더 돈다.
    NotifyPrefs.instance.settings.addListener(_onNotifyChanged);
  }

  bool _notifAsked = false;

  Future<void> _askNotifThenSync(SaveGame? save) async {
    await _askNotifPermission(save);
    if (_notifAsked && mounted) await _syncDailyNotifications();
  }

  /// 알림 권한 창 — **첫 보스를 잡은 계정에만**(2026-12-23 사장님). 첫 실행 2분 안에 창이 4~5개 떠서
  /// 신규의 37% 가 그 사이 나갔다. 아직 못 잡은 계정은 잡는 순간([build] 의 세이브 감시) 묻는다.
  Future<void> _askNotifPermission(SaveGame? save) async {
    if (_notifAsked || !_notifSetup || save == null) return;
    if (save.maxTierReached == 0 && save.bestStage <= 1) return;
    _notifAsked = true;
    // 첫 보스 클리어 창을 덮지 않게 그 창들이 끝난 뒤에 묻는다(2026-12-27 에뮬 점검).
    await Future<void>.delayed(const Duration(seconds: 3));
    while (StartupPopupGate.busy) {
      await StartupPopupGate.whenIdle();
    }
    if (!mounted) return;
    // 시스템 권한 창이 떠 있는 동안 편지함 자동 열기·새 곤충 팝업이 겹치지 않게 관문을 잡는다
    // (2026-11-12 에뮬 점검 — 첫 실행에 권한 창과 편지함이 한꺼번에 떴다).
    StartupPopupGate.hold();
    try {
      await NotificationService.instance.requestPermission();
    } finally {
      StartupPopupGate.release();
    }
  }

  /// 설정에서 알림 스위치를 바꿨다 → 꺼진 종류는 **이미 걸린 예약까지** 지우고, 켜진 일일 알림은 다시 건다.
  ///
  /// ⚠️ 점심·저녁 알림은 매일 반복 예약이라 기기에 남는다. 예전엔 꺼도 "다음 실행에 예약 안 함"뿐이라
  /// 이미 걸린 반복 예약이 계속 울렸다(2026-10-09 점검). 방치 가득·부화·선물은 백그라운드로 갈 때 걸고
  /// 돌아오면 지우는 1회 예약이라 앱이 떠 있는 지금은 남아 있지 않지만, 같은 원칙으로 함께 지운다.
  void _onNotifyChanged() {
    if (!mounted) return;
    final np = NotifyPrefs.instance.settings.value;
    final svc = NotificationService.instance;
    if (!np.enabled || !np.offlineFull) unawaited(svc.cancelOfflineFull());
    if (!np.enabled || !np.hatchDone) {
      unawaited(svc.cancelHatches());
      unawaited(svc.cancelFairy());
    }
    if (!np.enabled || !np.researchDone) unawaited(svc.cancelResearch());
    if (!np.enabled || !np.gift) unawaited(svc.cancelGift());
    if (!np.enabled) unawaited(svc.cancelPassExpiry());
    if (!np.enabled) unawaited(svc.cancelKotk());
    unawaited(_syncDailyNotifications());
  }

  /// 일일 알림 예약을 차례대로 맞춘다 — 스위치를 빠르게 껐다 켜도 마지막 설정이 이기게(앞 작업이 끝난 뒤 실행).
  Future<void> _syncDailyNotifications() => _dailySync = _dailySync
      .then((_) => _syncDailyOnce())
      .catchError((Object e) {
        debugPrint('일일 알림 예약 맞추기 실패(무시): $e');
      });

  Future<void> _syncDailyOnce() async {
    final svc = NotificationService.instance;
    final np = NotifyPrefs.instance.settings.value;
    if (!np.enabled || !np.daily) {
      await svc.cancelDaily();
      return;
    }
    // gameData 는 비동기 로드(FutureProvider) — 첫 프레임엔 .value 가 아직 null 이라
    // 예약이 통째로 건너뛰어졌다(점심/저녁 알림 미발화의 근본 원인).
    // .future 를 await 해 로드 완료를 보장한 뒤 예약한다.
    final data = await ref.read(gameDataProvider.future);
    if (!mounted) return;
    // 기다리는 사이 꺼졌으면 걸지 않는다(다음 차례가 지운다).
    final now = NotifyPrefs.instance.settings.value;
    if (!now.enabled || !now.daily) return;
    final l = AppLocalizations.of(context);
    final rewards = data.dailyConfig?.rewards ?? const [];
    for (var i = 0; i < rewards.length; i++) {
      final rw = rewards[i];
      await svc.scheduleDaily(
        id: i + 1,
        hour: rw.hour,
        title: switch (rw.id) {
          'lunch' => l.notifLunchTitle,
          'dinner' => l.notifDinnerTitle,
          _ => l.notifRewardBody,
        },
        body: l.notifRewardBody,
      );
    }
    // 보상 시각이 줄었으면 남는 옛 반복 예약을 지운다.
    await svc.cancelDaily(keep: rewards.length);
  }

  @override
  Widget build(BuildContext context) {
    final index = ref.watch(tabIndexProvider);
    final saveAsync = ref.watch(saveControllerProvider);
    ref.listen<int>(tabIndexProvider, (_, next) => _maybeTabTour(next));
    // 미뤄 둔 알림 권한 — 첫 보스를 잡으면 묻고, 허락 전에는 안 걸렸을 일일 알림을 다시 건다.
    ref.listen(saveControllerProvider, (_, next) {
      if (!_notifAsked) unawaited(_askNotifThenSync(next.value));
    });

    // 대회 회차 보상(서버가 지급) → 1회 다이얼로그.
    //
    // ⚠️ **대회 화면이 아니라 여기서 띄운다.** 보상은 회차가 끝난 뒤에 지급되는데
    // 그때는 대회가 닫혀 화면·배너가 감춰져 있어, 거기 두면 아무도 못 본다.
    final ctrl = ref.read(saveControllerProvider.notifier);
    final reward = ctrl.pendingEventReward;
    if (reward != null) {
      ctrl.consumeEventReward();
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _showEventReward(reward),
      );
    }
    // 결투 시즌 순위 보상 — 같은 이유로 결투 화면이 아니라 여기서 띄운다
    // (시즌이 끝난 뒤 첫 업로드에서 오므로 어느 탭에 있을지 모른다).
    final pvpRank = ctrl.pendingPvpRankReward;
    if (pvpRank != null) {
      ctrl.consumePvpRankReward();
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _showPvpRankReward(pvpRank),
      );
    }
    final leagueResult = ctrl.pendingLeagueResult;
    if (leagueResult != null) {
      ctrl.consumeLeagueResult();
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _showLeagueResult(leagueResult),
      );
    }
    final kotkPlace = ctrl.pendingKotkPlace;
    if (kotkPlace != null) {
      final kotkBug = ctrl.pendingKotkBug;
      final kotkN = ctrl.pendingKotkN;
      ctrl.consumeKotkPlace();
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _showKotkResult(kotkPlace, kotkBug, kotkN),
      );
    }
    final abyssRank = ctrl.pendingAbyssRankReward;
    if (abyssRank != null) {
      ctrl.consumeAbyssRankReward();
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _showPvpRankReward(abyssRank, abyss: true),
      );
    }

    // 차례로 열기(2026-12-27) — 아직 안 열린 탭은 흐리게, 빨간 점도 끈다.
    final gameData = ref.watch(gameDataProvider).value;
    final loaded = saveAsync.value;
    final locked = gameData == null || loaded == null
        ? const <int, int>{}
        : lockedTabs(gameData, loaded);
    // 새로 열린 탭의 "NEW" — 한 번 열어 보면 꺼진다(기기 기록).
    final prefs = PlayPrefs.instance;
    final fresh = {
      if (gameData != null && loaded != null && prefs.loaded)
        for (final (tab, key) in const [
          (kFairyTabIndex, 'tab:fairy'),
          (kResearchTabIndex, 'tab:research'),
        ])
          if (!prefs.tabsOpened.contains(tab) &&
              isNewUnlock(gameData, loaded, key))
            tab,
    };

    return saveAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (save) => PopScope(
        // 뒤로가기: 홈이 아니면 홈으로, 홈이면 종료 확인.
        canPop: false,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          if (dismissTour()) return;
          if (index != 0) {
            ref.read(tabIndexProvider.notifier).set(0);
            return;
          }
          final exit = await _confirmExit(context);
          if (exit) await SystemNavigator.pop();
        },
        child: Scaffold(
          body: Stack(
            children: [
              IndexedStack(
                index: index,
                children: [
                  // 순서 = 탭 번호(providers.dart kNavPages). 1쪽 0~4 · 2쪽 5~8.
                  const PlayScreen(),
                  StorageScreen(save: save),
                  const BattleScreen(),
                  // 길드(1.0.15) — 하단 메뉴(2026-10-02 사장님). 열기 전엔 "준비 중" 화면.
                  kGuildOpen ? const GuildScreen() : const GuildComingSoon(),
                  const CraftScreen(),
                  // 옛 캐릭터 탭의 세 패널이 각각 탭이 됐다(2026-10-22 사장님 — 능력치 패널 = 장비 탭).
                  const EquipmentTab(),
                  const SkillTab(),
                  const FairyTab(),
                  const ResearchScreen(),
                ],
              ),
              // 연결이 끊기면 **게임 위를 통째로 덮는다.** 오프라인 플레이를
              // 허용하지 않으므로(타이틀에서도 입장을 막는다) 들어온 뒤에도
              // 같은 기준을 적용한다.
              ValueListenableBuilder<bool>(
                valueListenable: serverDisconnected,
                builder: (context, lost, _) => lost
                    ? _DisconnectedOverlay(uploader: _uploader)
                    : const SizedBox.shrink(),
              ),
              // 다른 기기에 밀려났다(한 기기만 접속, 1.0.16). 끊김과 같은 자리에서 게임을 덮는다 —
              // 계속 놀게 두면 저장되지 않는 진행이 쌓인다(서버가 업로드를 거절한다).
              ValueListenableBuilder<bool>(
                valueListenable: DeviceSession.taken,
                builder: (context, taken, _) => taken
                    ? _SessionTakenOverlay(uploader: _uploader)
                    : const SizedBox.shrink(),
              ),
              // 세이브를 못 읽었으면 **끊김보다도 위**를 덮는다. 이 상태로 놀면
              // 초기 세이브 위에 진행이 쌓이고, 그게 서버로 올라가 계정을
              // 덮어쓴다(2026-08-26). 재시도 버튼을 두지 않는 이유 = 다시
              // 읽어도 같은 결과이고, 유저가 할 일은 앱 업데이트나 문의다.
              ValueListenableBuilder<SaveLoadFailure?>(
                valueListenable: saveUnreadable,
                builder: (context, why, _) => why == null
                    ? const SizedBox.shrink()
                    : _SaveBrokenOverlay(why: why),
              ),
            ],
          ),
          bottomNavigationBar: GameNavBar(
            locked: locked,
            fresh: fresh,
            // 탭 안에 놓치면 손해인 것이 있으면 그 탭에 빨간 점(2026-10-19 — 예전엔 길드 가입 신청뿐이라
            // 부화가 끝나도 채집함을 열기 전엔 몰랐다). 판정은 `red_dots.dart` 한 곳.
            dots: () {
              final d = ref.watch(redDotsProvider);
              return {
                ...d.tabDots,
                // 관리자인데 가입 신청이 쌓여 있으면 길드 아이콘에 빨간 점.
                if (ref.watch(guildHasRequestsProvider)) kGuildTabIndex,
              }.difference(locked.keys.toSet());
            }(),
          ),
        ),
      ),
    );
  }

  /// 회차 종료 보상 수령 안내.
  Future<void> _showEventReward(EventRewardReport r) async {
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    // 서버가 준 주소를 **먼저** 쓴다. 앱 번들 값은 서버가 구버전일 때의 폴백이다 —
    // 폼 주소를 스토어 배포 없이 바꿀 수 있어야 한다.
    final formUrl = r.prizeFormUrl.isNotEmpty
        ? r.prizeFormUrl
        : (ref.read(gameDataProvider).value?.eventConfig?.prizeFormUrl ?? '');
    // 실물 안내는 **폼이 있을 때만** 띄운다. 링크 없는 버튼은
    // "당첨됐는데 신청을 못 한다"가 된다.
    final showForm = r.physical && formUrl.isNotEmpty;

    await showGameDialog<void>(
      context,
      title: l.eventRewardTitle,
      iconWidget: rankImageDlg('trophy'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            r.rank == null
                ? l.eventRewardNone
                : l.eventRewardRank(
                    r.roundNo > 0 ? '${r.roundNo}' : r.roundId,
                    r.rank!,
                  ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14.5,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          gameRewardList(
            context,
            materials: {
              for (final k in MaterialKind.values)
                if (((k == MaterialKind.jelly ? r.jelly : 0) +
                        (r.materials[k.key] ?? 0)) >
                    0)
                  k:
                      (k == MaterialKind.jelly ? r.jelly : 0) +
                      (r.materials[k.key] ?? 0),
            },
          ),
          if (r.badge.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  l.eventRewardBadgeLabel,
                  style: const TextStyle(
                    color: Color(0xBBFFFFFF),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                EventBadgeChip(id: r.badge, size: 12),
              ],
            ),
          ],
          if (r.physical) ...[
            const SizedBox(height: 12),
            Text(
              l.eventRewardPhysical,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFFFFCC80),
                fontSize: 12.5,
                height: 1.35,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
      actions: [
        if (showForm)
          gameDialogButton(
            l.eventRewardApply,
            () => launchUrl(
              Uri.parse(formUrl),
              mode: LaunchMode.externalApplication,
            ),
            primary: false,
          ),
        gameDialogButton(l.eventRewardClaim, popOnTap(context)),
      ],
    );
  }

  /// 결투 시즌 순위 보상 수령 안내.
  Future<void> _showPvpRankReward(
    PvpRankRewardReport r, {
    bool abyss = false,
  }) async {
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    await showGameDialog<void>(
      context,
      title: abyss ? l.abyssRankRewardTitle : l.pvpRankRewardTitle,
      iconWidget: rankImageDlg('trophy'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            abyss
                ? l.abyssRankRewardBody(r.floor, r.rank)
                : l.pvpRankRewardBody(r.rank),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14.5,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          gameRewardList(context, materials: {MaterialKind.jelly: r.jelly}),
        ],
      ),
      actions: [gameDialogButton(l.eventRewardClaim, popOnTap(context))],
    );
  }

  /// 왕중왕전 결과(2026-11-12) — 성적 · 받은 보상(battle.json → kotk.rewards, 서버가 이미 넣었다) · 표본/왕관 안내.
  Future<void> _showKotkResult(int place, String? bugId, int? entrants) async {
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    // 어느 곤충이었는지(2026-11-12 점검) — 그림·이름. 표본이 됐으면 표본함으로 가는 버튼.
    final data = ref.read(gameDataProvider).value;
    final save = ref.read(saveControllerProvider).value;
    final bug = save?.bugs.where((b) => b.id == bugId).firstOrNull;
    final sp = bug == null ? null : data?.speciesById[bug.speciesId];
    final lang = Localizations.localeOf(context).languageCode;
    final retired =
        bug != null && (save?.retiredBugs.contains(bug.id) ?? false);
    // 참가가 적은 주는 젤리·뱃지·왕관 없이 재료만(2026-11-12 사장님 확정 — 서버 `kotkApply(prize:)` 와 같은 판정).
    final minN = data?.battleConfig?.kotk.minEntrants ?? 0;
    final prize = entrants == null || entrants >= minN;
    final rw = place <= 0
        ? null
        : ref.read(gameDataProvider).value?.battleConfig?.kotk.rewardFor(place);
    final title = switch (place) {
      1 => l.kotkPlace1,
      2 => l.kotkPlace2,
      _ => l.kotkPlaceN('$place'),
    };
    final extra = [
      if ((rw?.potions ?? 0) > 0) l.kotkRewardPotion('${rw!.potions}'),
      if ((rw?.elementStones ?? 0) > 0)
        l.kotkRewardElement('${rw!.elementStones}'),
      if ((rw?.temperamentStones ?? 0) > 0)
        l.kotkRewardTemper('${rw!.temperamentStones}'),
    ].map(noBreak).join(' · ');
    const body = TextStyle(color: Colors.white, fontSize: 13, height: 1.4);
    await showGameDialog<void>(
      context,
      title: l.kotkResultTitle,
      iconWidget: gameImage(
        'assets/images/ui/kotk_trophy.webp',
        width: 30,
        height: 30,
        fallback: rankImageDlg('trophy'),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (place <= 0)
            Text(
              keepWords(l.kotkResultNone),
              textAlign: TextAlign.center,
              style: body,
            )
          else ...[
            if (bug != null && sp != null) ...[
              // 우승이면 왕관이 위에서 내려앉는다(2026-11-12).
              if (place == 1 && prize)
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.bounceOut,
                  builder: (_, v, child) => Transform.translate(
                    offset: Offset(0, -40 * (1 - v)),
                    child: Opacity(opacity: v.clamp(0, 1), child: child),
                  ),
                  child: Center(child: rankImageDlg('crown', size: 38)),
                ),
              Center(
                child: bugStageImage(
                  sp.id,
                  LifeStage.adult,
                  size: 72,
                  sex: bug.sex,
                  fallback: bugAvatar(sp, size: 60),
                ),
              ),
              Text(
                sp.name.resolve(lang),
                textAlign: TextAlign.center,
                style: body.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
            ],
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFFFFD977),
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),
            if (rw != null)
              gameRewardList(
                context,
                materials: {
                  if (rw.jelly > 0 && prize) MaterialKind.jelly: rw.jelly,
                  if (rw.fossil > 0) MaterialKind.fossil: rw.fossil,
                },
              ),
            if (extra.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(extra, textAlign: TextAlign.center, style: body),
            ],
            const SizedBox(height: 8),
            if (!prize)
              Text(
                keepWords(l.kotkMinResult('$minN')),
                textAlign: TextAlign.center,
                style: body.copyWith(color: Colors.white70),
              ),
            if (place > 1 || prize)
              Text(
                keepWords(place == 1 ? l.kotkResultChamp : l.kotkResultRetired),
                textAlign: TextAlign.center,
                style: body.copyWith(color: const Color(0xFFFFE082)),
              ),
            if (place <= 16)
              Text(l.kotkHallIn, textAlign: TextAlign.center, style: body),
          ],
        ],
      ),
      actions: [
        if (retired)
          gameDialogButton(l.kotkSpecimenOpen, () {
            Navigator.of(context).pop();
            showSpecimenBox(context);
          }, primary: false),
        gameDialogButton(l.eventRewardClaim, popOnTap(context)),
      ],
    );
  }

  /// 결투 리그 주간 결산 — 승급·유지·강등과 지난주 순위·젤리.
  Future<void> _showLeagueResult(LeagueResultReport r) async {
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    final cfg = ref.read(gameDataProvider).value?.battleConfig;
    final up =
        cfg != null && cfg.leagueIndexOf(r.to) > cfg.leagueIndexOf(r.from);
    final down =
        cfg != null && cfg.leagueIndexOf(r.to) < cfg.leagueIndexOf(r.from);
    final name = leagueName(l, r.to);
    final head = up
        ? l.leagueResultUp(name)
        : (down ? l.leagueResultDown(name) : l.leagueResultStay(name));
    if (up) AudioService.instance.sfxLevelUp();
    await showGameDialog<void>(
      context,
      title: l.leagueResultTitle,
      iconWidget: leagueIcon(r.to, size: 40),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            head,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: up
                  ? const Color(0xFF9CE37D)
                  : (down ? const Color(0xFFEF9A9A) : Colors.white),
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          if (r.rank != null && r.total > 0)
            Text(
              l.leagueResultRank(r.rank!, r.total),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xCCFFFFFF)),
            ),
          if (r.inactive)
            Text(
              l.leagueResultInactive,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xAAFFFFFF), fontSize: 12),
            ),
          if (r.jelly > 0) ...[
            const SizedBox(height: 10),
            gameRewardList(context, materials: {MaterialKind.jelly: r.jelly}),
          ],
        ],
      ),
      actions: [gameDialogButton(l.eventRewardClaim, popOnTap(context))],
    );
  }

  Future<bool> _confirmExit(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final res = await showGameDialog<bool>(
      context,
      title: l.exitTitle,
      icon: Icons.exit_to_app_rounded,
      iconWidget: gameIcon(
        'game_exit',
        size: 40,
        fallback: Icons.exit_to_app_rounded,
      ),
      content: Text(
        l.exitConfirm,
        style: const TextStyle(
          color: Color(0xD9FFFFFF),
          fontSize: 13.5,
          height: 1.4,
        ),
      ),
      actions: [
        gameDialogButton(
          l.actionCancel,
          popOnTap(context, false),
          primary: false,
        ),
        gameDialogButton(
          l.exitAction,
          popOnTap(context, true),
          color: const Color(0xFFC85454),
        ),
      ],
    );
    return res ?? false;
  }
}

/// 하단 탭 줄 — 지금 쪽([navPageProvider])의 탭 5개 + 맨 끝 ⇄ 전환 버튼.
class GameNavBar extends ConsumerWidget {
  const GameNavBar({
    super.key,
    this.dots = const {},
    this.locked = const {},
    this.fresh = const {},
  });

  /// 새로 열렸고 아직 안 열어 본 탭("NEW").
  final Set<int> fresh;

  /// 아직 안 열린 탭 → 열리기까지 남은 사냥터 보스 수(`lockedTabs`). 흐리게 보이고 누르면 여는 법을 알린다.
  final Map<int, int> locked;

  /// 빨간 점을 달 탭 번호(양쪽 모두). 다른 쪽에 있는 점은 ⇄ 버튼에 모아 단다.
  final Set<int> dots;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final index = ref.watch(tabIndexProvider);
    final page = ref.watch(navPageProvider);
    void tap(int i) {
      AudioService.instance.sfxTap();
      if (locked[i] case final n?) {
        showCenterToast(context, l.tabLocked(n));
        return;
      }
      ref.read(tabIndexProvider.notifier).set(i);
    }

    // 6칸(320dp 폰이면 칸당 약 49dp)이라 큰 글씨 설정을 그대로 받으면 FittedBox 가 라벨을 8px 아래로 줄인다 —
    // 하단 탭 줄만 글씨 배율을 1 로 묶는다(높이도 64 고정이라 넘친다).
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.0,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1B2A12), Color(0xFF0E1608)],
          ),
          border: Border(top: BorderSide(color: Color(0x22FFFFFF))),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(
              children: [
                for (final i in kNavPages[page])
                  Expanded(
                    child: KeyedSubtree(
                      // 첫 실행 둘러보기가 짚는 칸(ui/tour.dart).
                      key: switch (i) {
                        kStorageTabIndex => TourKeys.navStorage,
                        kBattleTabIndex => TourKeys.navBattle,
                        kShopTabIndex => TourKeys.navShop,
                        _ => null,
                      },
                      child: Opacity(
                        opacity: locked.containsKey(i) ? 0.4 : 1,
                        child: _NavTab(
                          image: (color) => _navArt(i, color),
                          label: _navLabel(l, i),
                          active: i == index,
                          dot: dots.contains(i),
                          isNew: fresh.contains(i),
                          onTap: () => tap(i),
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  key: TourKeys.navSwitch,
                  child: _NavTab(
                    key: const Key('navSwitch'),
                    image: (color) =>
                        Icon(Icons.swap_horiz_rounded, color: color, size: 24),
                    label: l.navSwitch,
                    active: false,
                    dot: otherNavPageHasDot(page, dots),
                    isNew: otherNavPageHasDot(page, fresh),
                    onTap: () {
                      AudioService.instance.sfxTap();
                      ref.read(navPageProvider.notifier).toggle();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _navLabel(AppLocalizations l, int i) => switch (i) {
    0 => l.navHome,
    kStorageTabIndex => l.navStorageShort,
    kBattleTabIndex => l.navBattle,
    kGuildTabIndex => l.guildTitle,
    kShopTabIndex => l.navShop,
    kEquipTabIndex => l.navEquip,
    kSkillTabIndex => l.navSkills,
    kFairyTabIndex => l.navFairy,
    _ => l.navResearch,
  };

  /// 탭 아트 — 1쪽은 assets/images/ui/nav/{이름}.webp, 2쪽은 옛 캐릭터 탭 안 버튼 아트
  /// (ui/tab/{stats,skills,fairy}.webp)를 다시 쓴다. 애셋이 없으면 Material 아이콘(§6).
  static Widget _navArt(int i, Color color) {
    Widget icon(IconData d) => Icon(d, color: color, size: 24);
    return switch (i) {
      0 => navImage('home', size: 28, fallback: icon(Icons.home_rounded)),
      kStorageTabIndex => navImage(
        'storage',
        size: 28,
        fallback: icon(Icons.menu_book_rounded),
      ),
      kBattleTabIndex => navImage(
        'battle',
        size: 28,
        fallback: icon(Icons.sports_mma_rounded),
      ),
      kGuildTabIndex => navImage(
        'guild',
        size: 28,
        fallback: icon(Icons.groups_rounded),
      ),
      kShopTabIndex => navImage(
        'shop',
        size: 28,
        fallback: icon(Icons.storefront_rounded),
      ),
      kEquipTabIndex => tabImage(
        'stats',
        size: 28,
        fallback: icon(Icons.person_rounded),
      ),
      kSkillTabIndex => tabImage(
        'skills',
        size: 28,
        fallback: icon(Icons.auto_awesome_rounded),
      ),
      kFairyTabIndex => tabImage(
        'fairy',
        size: 28,
        fallback: icon(Icons.flutter_dash_rounded),
      ),
      _ => tabImage(
        'research',
        size: 28,
        fallback: icon(Icons.science_rounded),
      ),
    };
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    super.key,
    required this.image,
    required this.label,
    required this.active,
    required this.onTap,
    this.dot = false,
    this.isNew = false,
  });

  /// 아이콘(아트 또는 폴백). 색은 고른 탭/아닌 탭에 따라 넘겨준다.
  final Widget Function(Color color) image;
  final String label;
  final bool active;
  final VoidCallback onTap;

  /// 새로 열린 탭 — 빨간 점 대신 "NEW".
  final bool isNew;

  /// 아이콘 오른쪽 위 빨간 점(처리할 일이 있다).
  final bool dot;

  @override
  Widget build(BuildContext context) {
    const on = kHoney;
    const off = Color(0xB3FFFFFF);
    final color = active ? on : off;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 고른 탭만 아트를 제 색으로, 나머지는 살짝 흐리게 —
          // 아이콘 색으로 주던 선택 신호를 아트에도 유지한다.
          Stack(
            clipBehavior: Clip.none,
            children: [
              Opacity(opacity: active ? 1 : 0.62, child: image(color)),
              if (isNew)
                const Positioned(right: -14, top: -4, child: NewBadge())
              else if (dot)
                const Positioned(right: -3, top: -2, child: RedDot(size: 9)),
            ],
          ),
          const SizedBox(height: 1),
          // 6칸이라 칸이 좁다 — "コレクション"·"Character"(옛 탭)가 단어 중간에서 꺾였다(한 줄 · 칸에 맞게 줄임).
          // ja 채집함은 탭 줄에서만 짧은 이름(navStorageShort 収集) — コレクション 은 320dp 에서 8px 까지 줄었다.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 연결이 끊겼을 때 게임 위를 덮는 화면. 닫을 수 없다 — 재접속하거나
/// 타이틀로 돌아가야 한다.
class _DisconnectedOverlay extends StatefulWidget {
  const _DisconnectedOverlay({required this.uploader});

  final ServerSaveUploader uploader;

  @override
  State<_DisconnectedOverlay> createState() => _DisconnectedOverlayState();
}

class _DisconnectedOverlayState extends State<_DisconnectedOverlay> {
  bool _trying = false;
  bool _failedOnce = false;

  Future<void> _retry() async {
    setState(() => _trying = true);
    final ok = await widget.uploader.reconnect();
    if (!mounted) return;
    setState(() {
      _trying = false;
      _failedOnce = !ok;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Positioned.fill(
      child: ColoredBox(
        color: const Color(0xF20A1206),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.wifi_off_rounded,
                  size: 54,
                  color: Color(0xFFFF8A65),
                ),
                const SizedBox(height: 14),
                Text(
                  l.netLostTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l.netLostBody,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xCCFFFFFF),
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                ),
                if (_failedOnce) ...[
                  const SizedBox(height: 10),
                  Text(
                    l.netStillDown,
                    style: const TextStyle(
                      color: Color(0xFFEF9A9A),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    gameDialogButton(
                      l.netToTitle,
                      () => Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute<void>(
                          builder: (_) => const TitleScreen(),
                        ),
                        (r) => false,
                      ),
                      primary: false,
                    ),
                    const SizedBox(width: 10),
                    gameDialogButton(
                      _trying ? '...' : l.netRetry,
                      _trying ? () {} : _retry,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 다른 기기에 밀려났을 때 게임을 덮는 화면(한 기기만 접속, 2026-10-03 · 1.0.16).
///
/// 나가는 버튼은 두지 않는다 — 다른 기기에서 계속할 사람은 이 앱을 닫으면 된다.
/// "이 기기에서 계속하기"는 다시 쥐고 서버 저장본(= 다른 기기의 진행)을 받는다.
class _SessionTakenOverlay extends StatefulWidget {
  const _SessionTakenOverlay({required this.uploader});

  final ServerSaveUploader uploader;

  @override
  State<_SessionTakenOverlay> createState() => _SessionTakenOverlayState();
}

class _SessionTakenOverlayState extends State<_SessionTakenOverlay> {
  bool _trying = false;
  bool _failedOnce = false;

  Future<void> _continueHere() async {
    setState(() => _trying = true);
    final ok = await widget.uploader.takeOver();
    if (!mounted) return;
    setState(() {
      _trying = false;
      _failedOnce = !ok;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Positioned.fill(
      child: ColoredBox(
        color: const Color(0xF20A1206),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.devices_rounded,
                  size: 54,
                  color: Color(0xFFFFCC80),
                ),
                const SizedBox(height: 14),
                Text(
                  l.sessionTakenTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l.sessionTakenBody,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xCCFFFFFF),
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                ),
                if (_failedOnce) ...[
                  const SizedBox(height: 10),
                  Text(
                    l.sessionTakenFailed,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFEF9A9A),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                gameDialogButton(
                  _trying ? '...' : l.sessionTakenContinue,
                  _trying ? () {} : _continueHere,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 세이브를 읽지 못했을 때 게임을 통째로 덮는 화면.
///
/// **나가는 문을 주지 않는다** — 닫을 수 있으면 유저는 닫고 계속 논다.
/// 그동안 쌓인 진행은 저장되지 않고, 저장되지 않는다는 사실도 모른다.
class _SaveBrokenOverlay extends StatelessWidget {
  const _SaveBrokenOverlay({required this.why});

  final SaveLoadFailure why;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final needsUpdate = why == SaveLoadFailure.needsUpdate;
    return Positioned.fill(
      child: ColoredBox(
        color: const Color(0xF60A1206),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  needsUpdate
                      ? Icons.system_update_alt_rounded
                      : Icons.report_gmailerrorred_rounded,
                  size: 54,
                  color: const Color(0xFFFFB74D),
                ),
                const SizedBox(height: 14),
                Text(
                  l.saveBrokenTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  needsUpdate ? l.saveBrokenUpdate : l.saveBrokenCorrupt,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xCCFFFFFF),
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l.saveBrokenKeep,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFFEF9A9A),
                    fontSize: 12.5,
                    height: 1.35,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
