import 'dart:async';
import 'dart:math' as math;

import 'package:core_battle/core_battle.dart';
import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart' hide Element;
import 'package:flutter/scheduler.dart';

import '../../domain/audio_service.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/arena_line.dart';
import '../../ui/art.dart';
import '../../ui/game_dialog.dart';
import '../../ui/skin_badges.dart';
import '../../ui/skins.dart';
import '../../ui/toast.dart';
import 'clutch_gauge.dart';
import 'duel_driver.dart';
import '../../ui/colors.dart';
import '../../ui/avatar.dart';
import '../../ui/labels.dart';

/// 곤충 배틀 스타디움 — **던질 때는 위에서, 싸울 때는 옆에서**(docs/design_duel.md §7).
///
/// 판마다: 게이지(직접 던지기만) → 위에서 본 경기장에 떨어짐 → 착지하면 옆에서 본 2.5D 무대에서
/// 서버가 확정한 궤적을 재생 → 판 결과 → 다음 판. 두 판을 먼저 이기면 결과 팝업.
///
/// 앱은 **계산하지 않는다** — 궤적·결판은 진행기([DuelDriver])가 준 그대로 그린다.
class DuelArenaScreen extends StatefulWidget {
  const DuelArenaScreen({
    super.key,
    required this.mine,
    required this.foe,
    required this.driver,
    required this.params,
    required this.arena,
    required this.onFinished,
    this.arenaAt,
    this.arenaEffect = false,
    this.mySkins = const {},
    this.foeSkins = const {},
    this.myBadges = const [],
    this.foeBadges = const [],
    this.myAvatar,
    this.foeAvatar,
    this.foeAt,
    this.foeIndex,
    this.header,
    this.between,
    this.showDuelResult = true,
    this.practice = false,
    this.mineStatus,
    this.boutNote,
    this.onQuit,
    this.playbackSpeed = 1,
    this.cinematic = false,
  });

  final List<DuelBug> mine;
  final List<DuelBug> foe;
  final DuelDriver driver;
  final DuelParams params;

  /// 경기장 오행 — 그림(2026-10-16 부터는 서버가 정한 경기장 · 효과는 엔진이 이미 입혔다).
  final Element arena;

  /// 판마다 경기장이 바뀌는 곳(대회 웨이브)의 지금 경기장. null = [arena] 고정.
  final Element Function()? arenaAt;

  Element get arenaNow => arenaAt?.call() ?? arena;

  /// 경기장 효과 줄을 보일지(서버가 경기장을 정한 경기·대회만 — 옛 세션은 그림만이라 효과가 없다).
  final bool arenaEffect;

  /// 경기가 끝났을 때(결과 팝업 전) — 호출자가 세이브를 채택하거나 로컬 보상을 반영한다.
  final Future<void> Function(DuelStep last) onFinished;
  final Map<String, SkinView?> mySkins;
  final Map<String, SkinView?> foeSkins;

  /// 이름표 옆 스킨 뱃지(2026-10-08) — 내 쪽은 내 `ownedSkins`, 상대는 서버가 준 `skins`.
  /// 비면 뱃지 없음(구서버·야생).
  final List<String> myBadges;
  final List<String> foeBadges;

  /// 점수판 이름표 옆 프로필 그림(2026-10-10). null = 그리지 않음(야생·개발 상대). 기본 프로필은 빈 문자열을 넘긴다.
  final String? myAvatar;
  final String? foeAvatar;

  // ── 왕충 선발대회(곤충 1마리 · 웨이브전)용 — 결투는 비워 둔다 ──

  /// 상대 [index] 번째(웨이브 index+1)를 그때그때 만든다 — 웨이브는 끝이 없어 목록으로 못 준다.
  final DuelBug Function(int index)? foeAt;

  /// 다음 판의 상대 번호. 없으면 승자 연속 규칙(내가 이긴 판 수). 대회는 카드(건너뛰기)·재도전이 있어
  /// 진행기가 정한다.
  final int Function()? foeIndex;

  /// 점수판 가운데 글(없으면 `이긴 판 : 진 판`).
  final String Function()? header;

  /// 판과 판 사이(다음 조준 전)에 부른다 — 대회는 여기서 카드를 고른다.
  /// true 를 돌려주면(카드 창에서 그만하기) 무대를 닫는다.
  final Future<bool> Function(DuelStep last)? between;

  /// 끝나고 결투 결과 팝업을 띄우나(대회는 [onFinished] 에서 자기 결과를 띄운다).
  final bool showDuelResult;

  /// 연습 결투 — 점수판·결과 창에 '연습'이라고 적고 별·보상 줄을 뺀다.
  final bool practice;

  /// 싸움터 바로 아래에 붙는 상태 줄(대회: 지금 받고 있는 강화).
  final Widget Function()? mineStatus;

  /// 판 결과 아래 한 줄(대회: "체력 −30% · 같은 웨이브 재도전"). null 이면 없음.
  final String? Function(DuelStep step)? boutNote;

  /// 그만하기(대회) — 조준 중에만 버튼이 보인다. 호출자가 확인·확정·결과까지 하고
  /// true 를 돌려주면 무대를 닫는다.
  final Future<bool> Function()? onQuit;

  // ── 홍보 영상 촬영(개발 빌드 전용 `DuelCaptureScreen`)용 — 결투·대회는 기본값 그대로 ──

  /// 재생 속도 배율(1 = 실제 속도). 연출·효과음 시각이 모두 함께 늘어난다.
  final double playbackSpeed;

  /// 촬영 모드 — 건너뛰기 버튼을 숨기고, 결판 직전·탭 반격 순간을 저절로 느리게 보여 준다.
  final bool cinematic;

  @override
  State<DuelArenaScreen> createState() => _DuelArenaScreenState();
}

/// `clutch` = 내 곤충 위기에서 재생을 멈추고 탭 게이지를 띄운 동안(훈련 v2 §4).
enum _Phase { aim, waiting, drop, fight, clutch, boutEnd, done }

class _DuelArenaScreenState extends State<DuelArenaScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _last = Duration.zero;

  /// 현재 단계에서 흐른 시간(초).
  double _t = 0;
  _Phase _phase = _Phase.aim;
  int _bout = 0;

  /// 지금 판의 두 곤충 번호 — 승자 연속이라 **진 쪽만** 다음 곤충으로 바뀐다
  /// (내 곤충 = 상대가 이긴 판 수번째). 판 결과 화면까지는 방금 싸운 둘을 그대로 둔다.
  int _ia = 0, _ib = 0;

  /// 이번 판 경기장 — 조준이 시작될 때 정해 판이 끝날 때까지 그대로(2026-10-17 사장님 지적: 대회는 던지면
  /// 서버가 다음 웨이브 진행을 바로 돌려줘서, 이번 판을 재생하는 동안 경기장이 다음 웨이브 것으로 바뀌었다).
  late Element _arena = widget.arenaNow;
  DuelBug get _curA => widget.mine[_ia.clamp(0, widget.mine.length - 1)];
  DuelBug get _curB => widget.foeAt != null
      ? widget.foeAt!(_ib)
      : widget.foe[_ib.clamp(0, widget.foe.length - 1)];
  int _winsA = 0;
  int _winsB = 0;
  DuelStep? _step;
  bool _finishing = false;

  static const _gaugePeriod = 1.3;

  /// 게이지를 안 멈추면 이 시간 뒤 **그 순간의 값**으로 저절로 던진다(2026-09-29 사장님 확정).
  static const _autoThrowSeconds = 3.0;
  static const _dropSeconds = 1.1;
  static const _boutEndSeconds = 1.6;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
    AudioService.instance.switchBgm('bgm_pvp');
    // 탭 반격 첫 안내를 봤는지 미리 읽는다(위기는 판이 몇 초 돈 뒤에 온다).
    unawaited(ClutchTutorial.load());
    if (!widget.driver.interactive) _throw(widget.params.launchAuto);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _onTick(Duration now) {
    final dt = (now - _last).inMicroseconds / 1e6;
    _last = now;
    if (dt <= 0 || dt > 0.25) return; // 앱이 멈췄다 돌아온 틈은 건너뛴다
    setState(() => _t += dt * widget.playbackSpeed * _cinematicSlow);
    switch (_phase) {
      case _Phase.aim when _quitting:
        _t = 0;
      case _Phase.aim when widget.driver.interactive && _t >= _autoThrowSeconds:
        _throw(_quality);
      case _Phase.drop when _t >= _dropSeconds:
        _go(_Phase.fight);
      // 서버가 준 위기 지점에 닿았다 — 재생을 멈추고 탭 게이지(판 끝 검사보다 먼저).
      case _Phase.fight when _clutchAt != null && _t >= _clutchAt!:
        _playEventSfx();
        _phase = _Phase.clutch;
        _t = _clutchAt!;
      case _Phase.clutch:
        _t = _clutchAt ?? _t; // 멈춘 자리에 붙들어 둔다.
      case _Phase.fight when _t >= _fightSeconds + 0.8:
        _endBout();
      case _Phase.fight:
        _playEventSfx();
      case _Phase.boutEnd when _quitting:
        _t = 0;
      case _Phase.boutEnd when _t >= _boutEndSeconds:
        _nextBoutOrFinish();
      default:
        break;
    }
  }

  void _go(_Phase p) {
    _phase = p;
    _t = 0;
    if (p == _Phase.fight) _sfxUpTo = -1;
  }

  /// 이번 판에서 소리를 낸 마지막 사건 번호.
  int _sfxUpTo = -1;

  /// 재생 위치까지 온 사건의 효과음을 낸다(부딪힘·물기·던지기·착지·결판).
  /// 건너뛰기로 한꺼번에 넘어간 사건은 소리 없이 넘긴다(한꺼번에 울리면 소음이다).
  void _playEventSfx() {
    final b = _step?.bout;
    if (b == null) return;
    final tick = (_t * widget.params.tickHz).round();
    for (var i = _sfxUpTo + 1; i < b.events.length; i++) {
      final e = b.events[i];
      if (e.tick > tick) break;
      _sfxUpTo = i;
      if ((tick - e.tick) / widget.params.tickHz > 0.3) continue;
      final a = AudioService.instance;
      switch (e.kind) {
        case DuelEventKind.clash:
        case DuelEventKind.land:
          a.sfxHit();
        case DuelEventKind.grip:
          a.sfxHurt();
        case DuelEventKind.toss:
        case DuelEventKind.dodge:
          a.sfxSwipe();
        case DuelEventKind.flip:
        case DuelEventKind.ringOut:
        case DuelEventKind.knockout:
          a.sfxDie();
        case DuelEventKind.crit:
          a.sfxHurt();
        case DuelEventKind.weak:
          break;
        case DuelEventKind.evade:
          a.sfxSwipe();
        // 탭 반격(훈련 v2 §4) — 위기는 휙, 살아나면 반짝, 실패는 결판 소리가 뒤따른다.
        case DuelEventKind.clutch:
          a.sfxSwipe();
        case DuelEventKind.clutchSave:
          a.sfxRare();
        case DuelEventKind.clutchFail:
          break;
      }
    }
  }

  /// 촬영 모드의 저절로 느려지는 구간 — 결판 사건 직전 0.9초 ~ 직후 0.3초, 탭 반격 사건 앞뒤.
  double get _cinematicSlow {
    const slow = 0.3;
    final b = _step?.bout;
    if (!widget.cinematic || _phase != _Phase.fight || b == null) return 1;
    final hz = widget.params.tickHz;
    for (final e in b.events) {
      final at = e.tick / hz;
      switch (e.kind) {
        case DuelEventKind.ringOut:
        case DuelEventKind.flip:
        case DuelEventKind.knockout:
          if (_t >= at - 0.9 && _t <= at + 0.3) return slow;
        case DuelEventKind.clutch:
        case DuelEventKind.clutchSave:
          if (_t >= at - 0.4 && _t <= at + 0.6) return slow;
        default:
          break;
      }
    }
    return 1;
  }

  /// 촬영 모드 카메라 — 판마다 한 번, 1/30초 간격으로 초점·배율을 계산해 부드럽게 이어 둔다.
  /// `fx` = 화면 좌우(경기장 반지름 비), `fd` = 깊이, `z` = 배율. 결판 뒤에는 마지막 값을 유지한다.
  DuelBout? _camBout;
  List<({double fx, double fd, double z})> _camTrack = const [];

  ({double fx, double fd, double z}) _cameraAt(DuelBout bout, double playT) {
    if (!identical(_camBout, bout)) {
      _camBout = bout;
      _camTrack = _cameraTrackOf(bout);
    }
    final i = (playT * 30).round().clamp(0, _camTrack.length - 1);
    return _camTrack[i];
  }

  List<({double fx, double fd, double z})> _cameraTrackOf(DuelBout bout) {
    final p = widget.params;
    final r = p.arenaRadius;
    final reach = (_curA.radius(p) + _curB.radius(p)) * 1.35;
    final hz = p.tickHz;
    final slow = <(double, double)>[
      for (final e in bout.events)
        if (e.kind == DuelEventKind.ringOut ||
            e.kind == DuelEventKind.flip ||
            e.kind == DuelEventKind.knockout)
          (e.tick / hz - 0.9, e.tick / hz + 0.3)
        else if (e.kind == DuelEventKind.clutch ||
            e.kind == DuelEventKind.clutchSave)
          (e.tick / hz - 0.4, e.tick / hz + 0.6),
    ];
    final n = (bout.ticks / hz * 30).ceil() + 1;
    final out = <({double fx, double fd, double z})>[];
    double? sx, sd, sz;
    for (var i = 0; i < n; i++) {
      final t = i / 30;
      final fi = (t * hz / p.frameEvery).floor().clamp(
        0,
        bout.frames.length - 1,
      );
      final f = bout.frames[fi];
      final ax = f[0] / 10, ay = f[1] / 10, bx = f[6] / 10, by = f[7] / 10;
      final dist = math.sqrt(math.pow(ax - bx, 2) + math.pow(ay - by, 2));
      var tz = dist < reach ? 1.75 : 1.45;
      if (slow.any((s) => t >= s.$1 && t <= s.$2)) tz = 2.0;
      // 두 곤충이 모두 화면 안에 들어오게(좌우 폭 = 반지름 비 × 그림 폭 0.352).
      final span = (ay - by).abs() / r * 0.352;
      if (span > 0) tz = math.min(tz, 0.72 / span);
      tz = tz.clamp(1.0, 2.0);
      final tx = (ay + by) / 2 / r;
      final td = ((ax / r).clamp(-1.4, 1.4) + (bx / r).clamp(-1.4, 1.4)) / 2;
      sx = sx == null ? tx : sx + (tx - sx) * 0.14;
      sd = sd == null ? td : sd + (td - sd) * 0.14;
      sz = sz == null ? tz : sz + (tz - sz) * 0.08;
      out.add((fx: sx, fd: sd, z: sz));
    }
    return out;
  }

  double get _fightSeconds {
    final b = _step?.bout;
    if (b == null) return 0;
    return b.ticks / widget.params.tickHz;
  }

  /// 위기에서 멈춘 판이면 그 시각(초) — 재생이 여기 닿으면 탭 게이지를 띄운다.
  double? get _clutchAt {
    final c = _step?.clutch;
    return c == null ? null : c.tick / widget.params.tickHz;
  }

  /// 탭 점수를 보내는 중(게이지가 닫히고 서버 응답을 기다리는 동안).
  bool _clutchSending = false;

  /// 이 판에서 내 곤충이 쓸 수 있는 탭 반격 횟수(근성 칸이 높으면 +1, 엔진과 같은 규칙).
  int get _clutchUses {
    final p = widget.params;
    if (!p.clutchEnabled) return 0;
    return p.clutchUses + (_curA.gritOf(p) >= p.clutchBonusUseGrit ? 1 : 0);
  }

  /// [tick] 까지 내 곤충이 쓴 탭 반격 수.
  int _clutchUsedBy(int tick) =>
      _step?.bout.events
          .where(
            (e) =>
                e.who == 0 &&
                e.tick <= tick &&
                (e.kind == DuelEventKind.clutchSave ||
                    e.kind == DuelEventKind.clutchFail),
          )
          .length ??
      0;

  /// 게이지 점수를 서버(진행기)로 보내고, 받은 판(처음부터 다시 계산한 같은 판)을 멈춘 자리부터 이어 재생한다.
  Future<void> _sendClutch(double score) async {
    final c = _step?.clutch;
    if (c == null || _clutchSending) return;
    setState(() => _clutchSending = true);
    final s = await widget.driver.clutch(c.index, score);
    if (!mounted) return;
    if (s == null) {
      showCenterToast(context, AppLocalizations.of(context).battleServerFailed);
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _clutchSending = false;
      final at = c.tick / widget.params.tickHz;
      _step = s;
      // 앞부분 궤적은 같다 — 멈춘 시각부터 이어서. 이미 소리 낸 사건은 다시 울리지 않는다.
      _phase = _Phase.fight;
      _t = at;
    });
  }

  /// 게이지 값(0~1) — 바늘이 가운데일수록 1.
  double get _needle => 0.5 - 0.5 * math.cos(2 * math.pi * _t / _gaugePeriod);
  double get _quality => 1 - ((_needle - 0.5).abs() * 2);

  /// 게이지가 준 이번 판 공격 보너스(%) — 엔진 `launchPower` 와 같은 식(자동값 아래는 0).
  int _launchBonusPct(double q) {
    final p = widget.params;
    if (p.launchPowerMax <= 0 || p.launchAuto >= 1) return 0;
    final k = ((q - p.launchAuto) / (1 - p.launchAuto)).clamp(0.0, 1.0);
    return (p.launchPowerMax * k * 100).round();
  }

  Future<void> _throw(double launch) async {
    AudioService.instance.sfxSwipe();
    if (widget.driver.interactive) {
      final pct = _launchBonusPct(launch);
      if (pct > 0) {
        showCenterToast(
          context,
          AppLocalizations.of(context).duelLaunchBonus(pct),
        );
      }
    }
    setState(() => _go(_Phase.waiting));
    final s = await widget.driver.next(launch);
    if (!mounted) return;
    if (s == null) {
      final l = AppLocalizations.of(context);
      showCenterToast(context, l.battleServerFailed);
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _step = s;
      _go(_Phase.drop);
    });
  }

  void _endBout() {
    final s = _step!;
    _winsA = s.winsA;
    _winsB = s.winsB;
    s.bout.aWon
        ? AudioService.instance.sfxWin()
        : AudioService.instance.sfxLose();
    _go(_Phase.boutEnd);
  }

  /// 그만하기 확인 창이 떠 있는 동안 — 자동 던지기·화면 탭을 멈춘다.
  bool _quitting = false;

  Future<void> _quit() async {
    if (_quitting || widget.onQuit == null) return;
    // 싸우는 중 — 이 판의 결과는 서버가 이미 확정했다. 재생만 끝으로 넘기고 그만둔다.
    // 이 판으로 이미 끝났으면(체력 바닥) 그만둘 것 없이 끝까지 간다.
    // 위기에서 멈춘 판은 결과가 아직 없다 — 그만두지 않는다(점수를 보내 판을 끝낸 뒤에).
    if (_step?.clutch != null) return;
    if (_phase == _Phase.fight || _phase == _Phase.boutEnd) {
      if (_step?.done ?? true) {
        setState(() => _t = _fightSeconds + 0.8);
        return;
      }
      setState(() => _t = _fightSeconds + 0.8);
    }
    setState(() => _quitting = true);
    final done = await widget.onQuit!();
    if (!mounted) return;
    if (done) {
      _finishing = true;
      _go(_Phase.done);
      Navigator.of(context).pop();
      return;
    }
    // 취소 — 게이지를 처음부터(3초 자동 던지기가 바로 터지지 않게).
    setState(() {
      _quitting = false;
      _t = 0;
    });
  }

  /// 판 사이 처리(카드 고르기) 중 — 틱이 이 함수를 계속 부르므로 한 번만 돌게 막는다.
  bool _inBetween = false;

  Future<void> _nextBoutOrFinish() async {
    final s = _step!;
    if (!s.done) {
      if (widget.between != null) {
        if (_inBetween) return;
        _inBetween = true;
        final stop = await widget.between!(s);
        _inBetween = false;
        if (!mounted) return;
        if (stop) {
          _finishing = true;
          _go(_Phase.done);
          Navigator.of(context).pop();
          return;
        }
      }
      _bout++;
      _ia = _winsB;
      _ib = widget.foeIndex?.call() ?? _winsA;
      // 결투는 판마다 경기장이 바뀐다(2026-10-26) — 진행기가 다음 판 경기장을 주면 그것, 아니면 호출자 규칙.
      _arena = s.nextArena ?? widget.arenaNow;
      _step = null;
      _go(_Phase.aim);
      if (!widget.driver.interactive) _throw(widget.params.launchAuto);
      return;
    }
    if (_finishing) return;
    _finishing = true;
    _go(_Phase.done);
    await widget.onFinished(s);
    if (!mounted) return;
    if (widget.showDuelResult) await _showResult(s);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _showResult(DuelStep s) {
    final l = AppLocalizations.of(context);
    final win = s.won;
    final color = win ? const Color(0xFF6FCF6F) : const Color(0xFFEF9A9A);
    return showGameDialog<void>(
      context,
      title: win ? l.battleWin : l.battleLose,
      subtitle: widget.practice ? l.practiceDuel : null,
      // 졌는데 트로피가 뜨면 이긴 줄 안다.
      iconWidget: win
          ? rankImageDlg('trophy')
          : gameImage(
              'assets/images/duel/fx_dizzy.webp',
              width: 34,
              height: 34,
              fallback: const SizedBox.shrink(),
            ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${s.winsA} : ${s.winsB}',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: color,
              fontSize: 34,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          if (!widget.practice) ...[
            gameRewardList(context, gold: s.gold),
            const SizedBox(height: 6),
          ],
          Text(
            widget.practice
                ? (s.offers != null ? l.practiceCounted : l.practiceNoReward)
                : l.duelTrophy(
                    s.trophyDelta >= 0
                        ? '+${s.trophyDelta}'
                        : '${s.trophyDelta}',
                  ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
      actions: [gameDialogButton(l.duelResultOk, popOnTap(context))],
    );
  }

  // ── 그리기 ─────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PopScope(
      // 경기 중 뒤로가기 = 기권과 같다(선차감이 그대로 남는다) — 실수로 나가지 않게 막는다.
      canPop: _phase == _Phase.done,
      child: Scaffold(
        backgroundColor: const Color(0xFF1B1A14),
        // 조준 중에는 **화면 어디를 눌러도** 게이지가 멈추고 던진다(버튼을 찾지 않아도 된다).
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          // 뗄 때 던진다(onTap) — 누를 때 던지면 안쪽 버튼(그만하기)을 눌러도 먼저 던져졌다.
          onTap: _phase == _Phase.aim && widget.driver.interactive && !_quitting
              ? () => _throw(_quality)
              : null,
          child: SafeArea(
            // 점수판을 맨 나중에 그린다 — 조준할 때 큰 상대 곤충이 점수를 덮었다.
            child: Column(
              verticalDirection: VerticalDirection.up,
              children: [
                _bottomBar(l),
                // 싸움터 바로 아래 — 대회: 지금 받고 있는 강화(장면·결과 문구를 가리지 않게).
                if (widget.mineStatus != null &&
                    _phase != _Phase.aim &&
                    _phase != _Phase.waiting &&
                    _phase != _Phase.drop)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 2),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: widget.mineStatus!(),
                    ),
                  ),
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: LayoutBuilder(
                          builder: (context, box) => switch (_phase) {
                            _Phase.aim ||
                            _Phase.waiting => _topScene(box, falling: false),
                            _Phase.drop => _topScene(box, falling: true),
                            _ => _sideScene(box, l),
                          },
                        ),
                      ),
                      // 탭 반격 — 위기에서 멈춘 동안 큰 게이지. 보내는 중엔 빙글이만.
                      if (_phase == _Phase.clutch && _step?.clutch != null)
                        Positioned.fill(
                          child: _clutchSending
                              ? const ColoredBox(
                                  color: Color(0x66000000),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                    ),
                                  ),
                                )
                              : _clutchOverlay(),
                        ),
                    ],
                  ),
                ),
                _scoreBar(l),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 위기 순간의 탭 게이지(화면 전체를 덮는다 — 아무 데나 두드리면 된다).
  Widget _clutchOverlay() {
    final c = _step!.clutch!;
    final p = widget.params;
    final uses = math.max(1, _clutchUses);
    final used = _clutchUsedBy(c.tick);
    final grit = _curA.gritOf(p);
    return ClutchGauge(
      // 위기마다 새 게이지(같은 판에서 두 번째 위기가 와도 처음부터).
      key: ValueKey('clutch-$_bout-${c.index}'),
      kind: c.kind,
      seconds: p.clutchTapSeconds,
      target: p.clutchTapTarget,
      chance: math.min(uses, used + 1),
      chances: uses,
      // 근성 칸 + 연구 "근성 단련"(clutchEase) — 엔진 `tryClutch` 와 같은 함수.
      threshold: _curA.clutchThresholdOf(p).clamp(0.0, 1.0),
      // 기기당 첫 위기는 안내 → 탭하면 시작(2026-10-09).
      tutorial: ClutchTutorial.needed,
      onTutorialDone: ClutchTutorial.markSeen,
      // 한 번도 못 쳐도 자동 점수(엔진이 상대·구버전 앱에 주는 값의 가운데)보다 손해는 없게.
      minScore: (p.clutchAutoBase + grit * p.clutchAutoPerGrit).clamp(0.0, 1.0),
      // 근성이 키운 탭 한 번의 힘(2026-10-09) — 근성 10 이면 ×1.5.
      power: 1 + grit * p.clutchTapPowerPerGrit,
      onDone: _sendClutch,
    );
  }

  Widget _scoreBar(AppLocalizations l) {
    final a = _curA;
    final b = _curB;
    TextStyle st(Color c) =>
        TextStyle(color: c, fontSize: 13, fontWeight: FontWeight.w800);
    return Container(
      color: const Color(0xB31B1A14),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Column(
        children: [
          Text(
            widget.practice
                ? '${l.practiceDuel} · ${l.duelBout(_bout + 1)}'
                : l.duelBout(_bout + 1),
            style: const TextStyle(
              color: Color(0xCCFFFFFF),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    if (widget.myAvatar != null) ...[
                      AvatarCircle(id: widget.myAvatar, size: 24),
                      const SizedBox(width: 5),
                    ],
                    // 곤충 오행(2026-10-17 사장님 요청) — 경기장·상극을 경기 중에도 읽게.
                    elementIcon(a.element, size: 16),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text(
                        a.name,
                        style: st(const Color(0xFF9CE37D)),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    skinBadges(widget.myBadges, size: 16),
                  ],
                ),
              ),
              Text(
                widget.header?.call() ?? '$_winsA : $_winsB',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: widget.header == null ? 24 : 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    skinBadges(
                      widget.foeBadges,
                      size: 16,
                      margin: const EdgeInsets.only(right: 4),
                    ),
                    Flexible(
                      child: Text(
                        b.name,
                        textAlign: TextAlign.right,
                        style: st(const Color(0xFFEF9A9A)),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 3),
                    elementIcon(b.element, size: 16),
                    if (widget.foeAvatar != null) ...[
                      const SizedBox(width: 5),
                      AvatarCircle(id: widget.foeAvatar, size: 24),
                    ],
                  ],
                ),
              ),
            ],
          ),
          // 경기장 오행(2026-10-16) — 이름 줄 아래 따로(머리말에 붙이면 세 언어 모두 넘쳤다 — 출시 전 점검).
          // 던지기(조준) 중에는 숨긴다 — 상대 곤충에 글씨가 가렸다(2026-10-17 사장님 요청). 후보 창에서 이미 봤다.
          if (widget.arenaEffect &&
              widget.params.arenaOn &&
              _phase != _Phase.aim)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: arenaEffectLine(l, _arena, widget.params, fontSize: 11.5),
            ),
        ],
      ),
    );
  }

  Widget _bottomBar(AppLocalizations l) {
    if (widget.cinematic) return const SizedBox(height: 24);
    if (_phase == _Phase.aim && widget.driver.interactive) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _gauge(),
            const SizedBox(height: 6),
            Text(
              l.duelGaugeHint((widget.params.launchPowerMax * 100).round()),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              l.duelAutoThrowIn(math.max(1, (_autoThrowSeconds - _t).ceil())),
              style: const TextStyle(color: Color(0xAAFFFFFF), fontSize: 11.5),
            ),
            if (widget.onQuit != null)
              TextButton.icon(
                onPressed: _quit,
                icon: const Icon(Icons.flag_rounded, size: 16),
                label: Text(l.eventQuit),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFEF9A9A),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: () => _throw(_quality),
                style: FilledButton.styleFrom(
                  backgroundColor: kHoney,
                  foregroundColor: const Color(0xFF3A2410),
                ),
                child: Text(
                  '${l.duelThrowButton}  ${math.max(1, (_autoThrowSeconds - _t).ceil())}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }
    if (_phase == _Phase.fight) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Align(
          alignment: Alignment.centerRight,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // 그만하기(대회) — 이 판으로 끝나지 않을 때만. 위기에서 멈춘 판은 아직 결과가 없어서 안 보인다.
              if (widget.onQuit != null &&
                  !(_step?.done ?? true) &&
                  _step?.clutch == null)
                TextButton.icon(
                  onPressed: _quitting ? null : _quit,
                  icon: const Icon(Icons.flag_rounded, size: 16),
                  label: Text(l.eventQuit),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFEF9A9A),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              TextButton(
                // 위기가 남은 판이면 위기까지만 건너뛴다(탭 게이지는 건너뛸 수 없다).
                onPressed: () =>
                    setState(() => _t = _clutchAt ?? _fightSeconds + 0.8),
                child: Text(
                  l.duelSkip,
                  style: const TextStyle(color: Color(0xCCFFFFFF)),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return const SizedBox(height: 64);
  }

  Widget _gauge() => SizedBox(
    height: 44,
    child: LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white, width: 3),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFC85454),
                    Color(0xFFEBD24A),
                    Color(0xFF6FCF6F),
                    Color(0xFFEBD24A),
                    Color(0xFFC85454),
                  ],
                  stops: [0, 0.35, 0.5, 0.65, 1],
                ),
              ),
            ),
            Positioned(
              left: (w - 12) * _needle,
              top: -4,
              bottom: -4,
              width: 12,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFF22252E), width: 2),
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: const [
                    BoxShadow(color: Colors.black54, blurRadius: 4),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    ),
  );

  // ── 위에서 본 장면: 게이지·떨어지기 ────────────────────────────────

  /// 스킨·이색 곤충의 **입장 후광 배율**(2026-10-08) — 조준 중 1.8, 다 떨어지면 1.35.
  /// 그 뒤 옆 무대에서 1초 동안 1 로 가라앉는다. 스킨이 없으면 [SkinAura] 자체가 없어 무시된다.
  double _entranceBoost(double fallen) => 1.8 - 0.45 * fallen;

  Widget _topScene(BoxConstraints box, {required bool falling}) {
    final side = math.min(box.maxWidth, box.maxHeight) * 0.9;
    final a = _curA;
    final b = _curB;
    final k = falling ? (_t / _dropSeconds).clamp(0.0, 1.0) : 0.0;
    final ease = Curves.easeIn.transform(k);
    Widget bug(DuelBug d, SkinView? skin, double dir) {
      // 떨어지는 동안 크게 → 제 크기(가까웠다 멀어짐), 그림자는 반대로 커진다.
      final size = side * 0.2 * (d.radius(widget.params) / 12);
      final scale = falling ? 1.8 - 0.8 * ease : 1.8;
      final y = falling ? dir * side * (0.62 - 0.27 * ease) : dir * side * 0.62;
      return Transform.translate(
        offset: Offset(0, y),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (falling)
              Container(
                width: size * (0.4 + 0.6 * ease),
                height: size * (0.4 + 0.6 * ease),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withValues(alpha: 0.25 * ease),
                ),
              ),
            Transform.scale(
              scale: scale,
              child: Transform.rotate(
                angle: dir > 0 ? 0 : math.pi,
                // 떨어질 때도 이색·스킨을 입힌다(경기 본편과 같은 외형).
                child: skinnedWithoutArt(
                  gameImageChain(
                    [
                      'assets/images/duel/duel_${d.speciesId}.webp',
                      // 암컷 그림이 있으면 먼저(2026-10-24 §12 암수) — 없으면 수컷 그림으로 내려간다.
                      if (d.sex == Sex.female)
                        'assets/images/bugs/${d.speciesId}_female_adult.webp',
                      'assets/images/bugs/${d.speciesId}_adult.webp',
                    ],
                    size: size,
                    fallback: Icon(
                      Icons.bug_report,
                      size: size,
                      color: Colors.white,
                    ),
                  ),
                  skin,
                  size,
                  // 입장 — 조준 중엔 크게, 떨어지며 가라앉는다(스킨·이색만, 큰 크기에서만).
                  auraBoost: _entranceBoost(falling ? ease : 0),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final scene = Center(
      child: SizedBox(
        width: side,
        height: side,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            ClipOval(
              child: gameImageChain(
                ['assets/images/duel/arena_${_arena.key}.webp'],
                size: side,
                fit: BoxFit.cover,
                fallback: Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [Color(0xFF8A6A3E), Color(0xFF4A3520)],
                    ),
                  ),
                ),
              ),
            ),
            bug(a, widget.mySkins[a.id], 1),
            bug(b, widget.foeSkins[b.id], -1),
            if (_phase == _Phase.waiting)
              const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
    return scene;
  }

  // ── 옆에서 본 장면: 2.5D 무대 ──────────────────────────────────────

  /// 옆 무대 그림의 세로/가로(1024×572).
  static const double _sideAspect = 572 / 1024;

  Widget _sideScene(BoxConstraints box, AppLocalizations l) {
    final step = _step;
    if (step == null) return const SizedBox.shrink();
    final bout = step.bout;
    final w = box.maxWidth;
    final h = box.maxHeight;
    final cx = w / 2;
    final cy = h * 0.6;
    final r = widget.params.arenaRadius;
    // 옆 무대 그림(arena_*_side, 1024×572)은 숲까지 그린 한 장이다. 폭에 맞춰 깔고,
    // 곤충 좌표는 **그림 속 바닥 타원**에 맞춘다 — 다섯 장 모두 바닥 중심이 (0.5, 0.47),
    // 반지름이 폭의 0.35 · 높이의 0.2 안팎이다(실측 2026-09-29). 테두리 안쪽으로 조금 줄여 쓴다.
    // 폭보다 조금 크게 — 바닥이 화면을 거의 채워야 곤충 싸움이 크게 보인다(양옆 숲은 잘린다).
    // 좌표: 엔진은 위에서 본 경기장이라 두 곤충이 **y축**으로 마주 던져진다(내 곤충 y−).
    // 옆에서 볼 때는 그 축을 **화면 좌우**로, x축을 앞뒤 깊이로 쓴다 — 반대로 두면
    // 밀어붙이기가 "무대 안쪽으로 멀어지는" 움직임이 돼 읽히지 않는다.
    final imgW = w * 1.1;
    final imgH = imgW * _sideAspect;
    final halfX = imgW * 0.32;
    final halfY = imgH * 0.18;

    // 재생 위치(초) → 프레임 보간.
    // 위기에서 멈춘 동안(clutch)은 멈춘 시각에 붙들어 둔다.
    final playT = _phase == _Phase.fight
        ? _t.clamp(0.0, _fightSeconds)
        : _phase == _Phase.clutch
        ? (_clutchAt ?? _fightSeconds).clamp(0.0, _fightSeconds)
        : _fightSeconds;
    final framePos = playT * widget.params.tickHz / widget.params.frameEvery;
    final fi = framePos.floor().clamp(0, bout.frames.length - 1);
    final fj = (fi + 1).clamp(0, bout.frames.length - 1);
    final frac = (framePos - fi).clamp(0.0, 1.0);
    final f0 = bout.frames[fi];
    final f1 = bout.frames[fj];
    double lerp(int k) => f0[k] + (f1[k] - f0[k]) * frac;

    final tick = (playT * widget.params.tickHz).round();
    // 위기에서 멈춘 판은 아직 끝나지 않았다(결판 연출·문구를 띄우지 않는다).
    final ended =
        bout.done &&
        ((_phase != _Phase.fight && _phase != _Phase.clutch) ||
            playT >= _fightSeconds);

    // 판마다 한 쌍.
    final a = _curA;
    final b = _curB;

    ({double x, double y, double hp, int flags}) at(int side) {
      final o = side * 6;
      return (
        x: lerp(o) / 10,
        y: lerp(o + 1) / 10,
        hp: f1[o + 4] / 1000,
        flags: f0[o + 5],
      );
    }

    final pa = at(0);
    final pb = at(1);

    // 두 곤충이 **붙어 있는가**(몸이 닿을 거리). 붙어 있으면 번갈아 문다 — 사건(부딪힘·물기)
    // 순간만 공격 그림을 보여 주면 7초짜리 판에서 5초 넘게 대기 그림이 미끄러져
    // "날아다니는 느낌"이었다(2026-09-29 실기 지적).
    final reach = (a.radius(widget.params) + b.radius(widget.params)) * 1.35;
    final engaged =
        !ended &&
        math.sqrt(math.pow(pa.x - pb.x, 2) + math.pow(pa.y - pb.y, 2)) < reach;

    /// 사건 뒤 몇 초가 지났나(없으면 null) — 공격이면 +, 맞았으면 −.
    ({BugPose pose, double dt})? eventPose(int side) {
      for (final e in bout.events) {
        final dt = (tick - e.tick) / widget.params.tickHz;
        if (dt < -0.05 || dt > 0.45) continue;
        final mine = e.who == side;
        switch (e.kind) {
          case DuelEventKind.clash:
          case DuelEventKind.grip:
          case DuelEventKind.toss:
            return (pose: mine ? BugPose.attack : BugPose.hurt, dt: dt);
          case DuelEventKind.land:
            if (mine) return (pose: BugPose.hurt, dt: dt);
          default:
            break;
        }
      }
      return null;
    }

    BugPose poseOf(int side) {
      final ev = eventPose(side);
      if (ev != null) return ev.pose;
      if (engaged) {
        // 0.32초마다 번갈아 문다(양쪽이 엇갈리게).
        final beat = ((playT / 0.32).floor() + side) % 2;
        return beat == 0 ? BugPose.attack : BugPose.idle;
      }
      return BugPose.idle;
    }

    // 결판 뒤의 연출(진 쪽).
    final loser = bout.winner == 0 ? 1 : 0;
    final afterEnd = ended ? (_phase == _Phase.fight ? 0.0 : _t) : 0.0;

    Widget fighter(
      DuelBug d,
      int side,
      ({double x, double y, double hp, int flags}) p,
      SkinView? skin,
    ) {
      final other = side == 0 ? pb : pa;
      final faceRight = other.y >= p.y;
      final depth = (p.x / r).clamp(-1.4, 1.4);
      var sx = cx + p.y / r * halfX;
      var sy = cy - depth * halfY;
      final scale = 1 - depth * 0.12;
      final base = w * 0.3 * (d.radius(widget.params) / 12) * scale;
      var lift = 0.0;
      if (p.flags & DuelFlag.airborne != 0) lift = base * 0.8;
      var angle = 0.0;
      var opacity = 1.0;
      var flipK = 0.0;
      if (side == loser && ended) {
        switch (bout.finish) {
          case DuelFinish.flip:
            // 가로축으로 뒤집으며 한 번 튀어 오른다 — 머리 방향은 그대로, 배가 위로.
            flipK = math.min(1.0, afterEnd * 2.5);
            lift += math.sin(math.pi * flipK) * base * 0.7;
          case DuelFinish.ringOut:
            final k = math.min(1.0, afterEnd * 1.4);
            sx += (p.y >= 0 ? 1 : -1) * w * 0.35 * k;
            sy += h * 0.25 * k * k;
            opacity = 1 - k;
          default:
            break;
        }
      }
      final pose = ended && side == loser ? BugPose.hurt : poseOf(side);
      final toward = faceRight ? 1.0 : -1.0;
      if (!ended && p.flags & DuelFlag.airborne == 0) {
        // 걸음 — 움직이는 만큼 톡톡 튄다(다리 그림이 없어서 몸으로 걸음을 보인다).
        final o = side * 6;
        final v = math.sqrt(
          math.pow(f1[o] - f0[o], 2) + math.pow(f1[o + 1] - f0[o + 1], 2),
        );
        if (v > 0.5) {
          final step = (math.sin(playT * 22 + side * 1.7)).abs();
          lift += base * 0.045 * step * math.min(1.0, v / 6);
          angle += math.sin(playT * 22 + side * 1.7) * 0.035 * toward;
        }
        final ev = eventPose(side);
        if (pose == BugPose.attack) {
          // 공격 — 상대 쪽으로 튀어 나갔다 돌아온다.
          final k = ev == null
              ? math.sin(((playT / 0.32) % 1.0) * math.pi)
              : math.sin((ev.dt / 0.45).clamp(0.0, 1.0) * math.pi);
          sx += toward * base * 0.16 * k;
          angle += -toward * 0.08 * k;
        } else if (pose == BugPose.hurt) {
          // 맞음 — 뒤로 밀리며 부르르 떤다.
          final k = ev == null ? 0.0 : 1 - (ev.dt / 0.45).clamp(0.0, 1.0);
          sx -= toward * base * 0.12 * k;
          sx += math.sin(playT * 70) * base * 0.03 * k;
        }
      }
      final img = bugPoseImage(
        d.speciesId,
        pose,
        size: base,
        sex: d.sex,
        // 옆모습 그림은 가로로 길어 가운데 정렬이면 발 밑이 비어 공중에 뜬다(실기 "날아다닌다").
        alignment: Alignment.bottomCenter,
        skin: skin,
        // 착지 직후 잠깐 입장 후광이 남았다 사라진다(판 시작 1초).
        auraBoost: _phase == _Phase.fight
            ? 1 + (_entranceBoost(1) - 1) * (1 - (playT / 1.0).clamp(0.0, 1.0))
            : 1,
        fallback: Icon(Icons.bug_report, size: base, color: Colors.white),
      );
      return Positioned(
        left: sx - base / 2,
        top: sy - base - lift,
        width: base,
        height: base,
        child: Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Transform(
            // 그림 속 몸통 가운데(아래쪽 정렬 · 가로로 긴 그림) 근처를 축으로.
            alignment: const Alignment(0, 0.15),
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.002)
              ..rotateX(math.pi * flipK),
            child: Transform.rotate(
              angle: angle,
              child: Transform.flip(flipX: !faceRight, child: img),
            ),
          ),
        ),
      );
    }

    Widget shadow(DuelBug d, ({double x, double y, double hp, int flags}) p) {
      final depth = (p.x / r).clamp(-1.4, 1.4);
      final scale = 1 - depth * 0.12;
      final base = w * 0.3 * (d.radius(widget.params) / 12) * scale;
      final sx = cx + p.y / r * halfX;
      final sy = cy - depth * halfY;
      return Positioned(
        left: sx - base * 0.4,
        top: sy - base * 0.08,
        width: base * 0.8,
        height: base * 0.16,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.35),
            borderRadius: BorderRadius.all(Radius.elliptical(base, base * 0.2)),
          ),
        ),
      );
    }

    // 효과 그림(fx_*) — 충돌·착지는 사건 직후 잠깐, 기절·장외는 결판 뒤 진 쪽에.
    // 그림이 없으면 아무것도 안 그린다(연출은 자세·회전만으로도 읽힌다).
    Offset feet(({double x, double y, double hp, int flags}) p) {
      final depth = (p.x / r).clamp(-1.4, 1.4);
      return Offset(cx + p.y / r * halfX, cy - depth * halfY);
    }

    final fxBase = w * 0.24;
    Widget fx(
      String id,
      Offset at,
      double t, {
      double grow = 0.6,
      bool flip = false,
    }) {
      final k = t.clamp(0.0, 1.0);
      final size = fxBase * (0.7 + grow * k);
      return Positioned(
        left: at.dx - size / 2,
        top: at.dy - size / 2,
        width: size,
        height: size,
        child: IgnorePointer(
          child: Opacity(
            opacity: (1 - k * k).clamp(0.0, 1.0),
            child: Transform.flip(
              flipX: flip,
              child: gameImageChain(
                ['assets/images/duel/fx_$id.webp'],
                size: size,
                fallback: const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      );
    }

    // 사건 전후 체력 차이(천분율 → 실제 값). 프레임은 frameEvery 틱마다 찍힌다.
    double hpAt(int side, int t) {
      final i = (t / widget.params.frameEvery).floor().clamp(
        0,
        bout.frames.length - 1,
      );
      return bout.frames[i][side * 6 + 4] / 1000;
    }

    Widget damageText(
      Offset at,
      double t,
      int dmg, {
      required bool restrain,
      bool crit = false,
      bool weak = false,
    }) {
      final k = t.clamp(0.0, 1.0);
      final size = crit ? 28.0 : (restrain || weak ? 24.0 : 19.0);
      final tags = [
        if (crit) l.duelCritHit,
        if (weak) l.duelWeakHit,
        if (restrain) l.duelRestrainHit,
      ];
      return Positioned(
        left: at.dx - 60,
        top: at.dy - 30 - 34 * k,
        width: 120,
        child: IgnorePointer(
          child: Opacity(
            opacity: (1 - k * k).clamp(0.0, 1.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (tags.isNotEmpty)
                  Text(
                    tags.join(' '),
                    style: const TextStyle(
                      color: Color(0xFFFF9A3C),
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      shadows: [Shadow(color: Colors.black, blurRadius: 4)],
                    ),
                  ),
                Text(
                  '-$dmg',
                  style: TextStyle(
                    color: crit
                        ? kHoney
                        : restrain || weak
                        ? const Color(0xFFFF7043)
                        : const Color(0xFFFFFFFF),
                    fontSize: size,
                    fontWeight: FontWeight.w900,
                    shadows: const [
                      Shadow(color: Colors.black, blurRadius: 4),
                      Shadow(color: Colors.black, offset: Offset(1, 2)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    List<Widget> damages() {
      const life = 0.9;
      final out = <Widget>[];
      if (ended) return out;
      final bugs = [a, b];
      final pos = [pa, pb];
      for (final e in bout.events) {
        final dt = (tick - e.tick) / widget.params.tickHz;
        if (dt < 0 || dt > life) continue;
        if (e.kind == DuelEventKind.evade) {
          // 회피 — 피한 곤충 위에 "빗나감!".
          final k = (dt / life).clamp(0.0, 1.0);
          final head = feet(
            pos[e.who],
          ).translate(0, -w * 0.3 * (bugs[e.who].radius(widget.params) / 12));
          out.add(
            Positioned(
              left: head.dx - 60,
              top: head.dy - 30 - 34 * k,
              width: 120,
              child: IgnorePointer(
                child: Opacity(
                  opacity: (1 - k * k).clamp(0.0, 1.0),
                  child: Text(
                    l.duelMiss,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF9CE3F7),
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      shadows: [Shadow(color: Colors.black, blurRadius: 4)],
                    ),
                  ),
                ),
              ),
            ),
          );
        }
      }
      // 촬영 모드 — 숫자를 숨긴다(편집에서 자막·문구를 따로 얹는다).
      if (widget.cinematic) return out;
      // 몰아치는 연타는 0.45초 묶음마다 숫자 하나(합계)로 — 한 대마다 띄우면 글자 덩어리가 됐다.
      for (var v = 0; v < 2; v++) {
        final combos = <({int first, int last, bool crit, bool weak})>[];
        for (final e in bout.events) {
          if (e.tick > tick) continue;
          final hit =
              e.kind == DuelEventKind.clash ||
              (e.kind == DuelEventKind.land && e.who == v);
          if (!hit) continue;
          bool tagged(DuelEventKind k) => bout.events.any(
            (x) => x.tick == e.tick && x.kind == k && x.who == 1 - v,
          );
          final c = combos.isEmpty ? null : combos.last;
          final join =
              c != null && e.tick - c.first <= 0.45 * widget.params.tickHz;
          if (join) combos.removeLast();
          combos.add((
            first: join ? c.first : e.tick,
            last: e.tick,
            crit: (join && c.crit) || tagged(DuelEventKind.crit),
            weak: (join && c.weak) || tagged(DuelEventKind.weak),
          ));
        }
        for (final (i, c) in combos.indexed) {
          final dt = (tick - c.first) / widget.params.tickHz;
          if (dt > life) continue;
          final before = hpAt(v, c.first - 1);
          final after = hpAt(v, c.last + widget.params.frameEvery * 2);
          final dmg = ((before - after) * bugs[v].maxHp).round();
          if (dmg <= 0) continue;
          out.add(
            damageText(
              // 앞 묶음이 사라지기 전에 다음이 뜨므로 두 자리를 번갈아 쓴다.
              feet(pos[v]).translate(
                (v == 0 ? -1 : 1) * w * (0.08 + i % 2 * 0.14),
                -w * 0.3 * (bugs[v].radius(widget.params) / 12) - i % 2 * 20,
              ),
              dt / life,
              dmg,
              restrain: bugs[1 - v].element.restrains(bugs[v].element),
              crit: c.crit,
              weak: c.weak,
            ),
          );
        }
      }
      return out;
    }

    /// 탭 반격 연출 — 살아나면 금빛 반짝 + "버텼다!/일어났다!", 실패면 "실패…"(뒤이어 원래 결판).
    /// 내 곤충은 크게, 상대(자동 점수)는 작게 짧게.
    List<Widget> clutchFx() {
      final out = <Widget>[];
      final bugs = [a, b];
      final pos = [pa, pb];
      for (final e in bout.events) {
        if (e.kind != DuelEventKind.clutchSave &&
            e.kind != DuelEventKind.clutchFail) {
          continue;
        }
        final mine = e.who == 0;
        // 상대의 "실패…"는 띄우지 않는다 — 결판 문구와 겹치고, 붙어 있을 때 내가 진 것처럼 읽힌다.
        if (!mine && e.kind == DuelEventKind.clutchFail) {
          continue;
        }
        // 상대가 살아나면 무적(clutchInvulSeconds) 동안은 반짝임을 남긴다 — 때려도 안 깎이는 이유가 보이게.
        final life = mine
            ? 1.3
            : e.kind == DuelEventKind.clutchSave
            ? math.max(0.8, widget.params.clutchInvulSeconds)
            : 0.8;
        // 결판 뒤에는 재생 시각이 멈춰 있으니 판 결과 화면의 시간으로 잰다(실패 문구가 결판과 함께 보이게).
        final dt = ended
            ? afterEnd + (bout.ticks - e.tick) / widget.params.tickHz
            : (tick - e.tick) / widget.params.tickHz;
        if (dt < 0 || dt > life) continue;
        final k = (dt / life).clamp(0.0, 1.0);
        final crisis = bout.events
            .where(
              (x) =>
                  x.kind == DuelEventKind.clutch &&
                  x.who == e.who &&
                  x.tick == e.tick,
            )
            .firstOrNull;
        final woke = crisis?.value == DuelCrisis.knockout.index;
        final saved = e.kind == DuelEventKind.clutchSave;
        final r = w * 0.3 * (bugs[e.who].radius(widget.params) / 12);
        final at = feet(pos[e.who]);
        if (saved) {
          // 금빛 반짝 — 곤충을 감싸며 퍼진다.
          final glow = r * (mine ? 1.6 : 1.2) * (0.6 + 0.8 * k);
          out.add(
            Positioned(
              left: at.dx - glow / 2,
              top: at.dy - r * 0.5 - glow / 2,
              width: glow,
              height: glow,
              child: IgnorePointer(
                child: Opacity(
                  opacity: (1 - k).clamp(0.0, 1.0),
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Color(0xCCFFF3B0),
                          Color(0x66FFD54F),
                          Color(0x00FFD54F),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }
        final text = !saved
            ? l.duelClutchFailed
            : woke
            ? l.duelClutchWoke
            : l.duelClutchSaved;
        final size = mine ? 30.0 : 18.0;
        out.add(
          Positioned(
            left: at.dx - 110,
            top: at.dy - r - 34 - 30 * k,
            width: 220,
            child: IgnorePointer(
              child: Opacity(
                opacity: (1 - k * k).clamp(0.0, 1.0),
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: saved ? kHoney : const Color(0xFFB0BEC5),
                    fontSize: size,
                    fontWeight: FontWeight.w900,
                    shadows: const [
                      Shadow(color: Colors.black, blurRadius: 4),
                      Shadow(color: Colors.black, offset: Offset(2, 2)),
                      Shadow(color: Colors.black, offset: Offset(-2, -2)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }
      return out;
    }

    List<Widget> effects() {
      const life = 0.35;
      final out = <Widget>[...damages()];
      // 결판 뒤에는 시간이 멈춰 있어서, 끝 무렵 사건의 효과가 그대로 굳어 곤충을 가린다.
      for (final e in ended ? const <DuelEvent>[] : bout.events) {
        final dt = (tick - e.tick) / widget.params.tickHz;
        if (dt < 0 || dt > life) continue;
        final t = dt / life;
        final me = e.who == 0 ? pa : pb;
        switch (e.kind) {
          case DuelEventKind.clash:
            final m = (feet(pa) + feet(pb)) / 2;
            out.add(fx('clash', m.translate(0, -fxBase * 0.35), t));
          case DuelEventKind.land:
            out.add(fx('dust', feet(me), t, grow: 0.9));
          default:
            break;
        }
      }
      out.addAll(clutchFx());
      if (ended) {
        final lp = feet(loser == 0 ? pa : pb);
        switch (bout.finish) {
          case DuelFinish.knockout:
            // 머리 위에서 빙글빙글 — 사라지지 않고 계속 돈다.
            final size = fxBase * 0.8;
            out.add(
              Positioned(
                left: lp.dx - size / 2,
                top: lp.dy - fxBase * 1.25,
                width: size,
                height: size * 0.6,
                child: IgnorePointer(
                  child: Transform.rotate(
                    angle: _t * 4,
                    child: gameImageChain(
                      ['assets/images/duel/fx_dizzy.webp'],
                      size: size,
                      fallback: const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
            );
          case DuelFinish.ringOut:
            final k = math.min(1.0, afterEnd * 1.4);
            if (k < 1) {
              final dir = lp.dx >= cx ? 1.0 : -1.0;
              final at = lp.translate(dir * w * 0.3 * k, h * 0.2 * k * k);
              // 그림은 오른쪽으로 날아가는 꼬리 — 왼쪽으로 나가면 뒤집는다.
              out.add(fx('ringout', at, k, grow: 0.2, flip: dir < 0));
            }
          default:
            break;
        }
      }
      return out;
    }

    // 뒤(깊은 쪽)부터 그린다.
    final order = [
      (0, a, pa, widget.mySkins[a.id]),
      (1, b, pb, widget.foeSkins[b.id]),
    ]..sort((x, y) => y.$3.y.compareTo(x.$3.y));

    final finishText = switch (bout.finish) {
      DuelFinish.ringOut => l.duelFinishRingOut,
      DuelFinish.flip => l.duelFinishFlip,
      DuelFinish.knockout => l.duelFinishKnockout,
      DuelFinish.timeUp => l.duelFinishTimeUp,
    };

    // 부딪힘·물기 직후 0.15초 동안 화면이 흔들린다.
    var shake = 0.0;
    if (!ended) {
      for (final e in bout.events) {
        final dt = (tick - e.tick) / widget.params.tickHz;
        if (dt < 0 || dt > 0.15) continue;
        if (e.kind == DuelEventKind.clash || e.kind == DuelEventKind.grip) {
          shake = math.sin(playT * 90) * w * 0.012 * (1 - dt / 0.15);
        }
      }
    }
    // 무대·곤충·효과(촬영 모드에서는 카메라가 두 곤충 쪽으로 당겨 잡는다). 체력·결판 문구는 카메라 밖.
    final world = <Widget>[
      // 무대 — 위아래 끝을 배경색으로 흐려 네모 그림이 떠 보이지 않게 한다.
      Positioned(
        left: cx - imgW / 2,
        top: cy - imgH * 0.47,
        width: imgW,
        height: imgH,
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (rect) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0x00000000),
              Color(0xFF000000),
              Color(0xFF000000),
              Color(0x00000000),
            ],
            stops: [0, 0.14, 0.84, 1],
          ).createShader(rect),
          child: gameImageChain(
            ['assets/images/duel/arena_${_arena.key}_side.webp'],
            size: imgH,
            fit: BoxFit.fill,
            fallback: Center(
              child: Container(
                width: halfX * 2.3,
                height: halfY * 2.6,
                decoration: BoxDecoration(
                  gradient: const RadialGradient(
                    colors: [Color(0xFF9B7A48), Color(0xFF5A4028)],
                  ),
                  borderRadius: BorderRadius.all(
                    Radius.elliptical(halfX * 2.3, halfY * 2.6),
                  ),
                  border: Border.all(color: const Color(0xFF3A2814), width: 4),
                ),
              ),
            ),
          ),
        ),
      ),
      shadow(a, pa),
      shadow(b, pb),
      for (final (side, d, p, skin) in order) fighter(d, side, p, skin),
      ...effects(),
    ];
    final cam = widget.cinematic ? _cameraAt(bout, playT) : null;
    return Transform.translate(
      offset: Offset(shake, 0),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          if (cam == null)
            ...world
          else
            Positioned.fill(
              child: Transform(
                // 초점(두 곤충 사이 몸통 높이)을 화면 가운데 조금 아래로 가져와 배율만큼 키운다.
                transform: Matrix4.identity()
                  ..translateByDouble(cx, h * 0.55, 0, 1)
                  ..scaleByDouble(cam.z, cam.z, 1, 1)
                  ..translateByDouble(
                    -(cx + cam.fx * halfX),
                    -(cy - cam.fd * halfY - w * 0.09),
                    0,
                    1,
                  ),
                child: Stack(clipBehavior: Clip.none, children: world),
              ),
            ),
          // 체력.
          Positioned(
            left: 16,
            right: 16,
            top: 8,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _hpBar(pa.hp, const Color(0xFF6FCF6F)),
                      // 이 판에 남은 탭 반격(근성 칸이 높으면 2번).
                      if (_clutchUses > 0 && widget.driver.interactive)
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text(
                            l.duelClutchLeft(
                              math.max(0, _clutchUses - _clutchUsedBy(tick)),
                            ),
                            style: const TextStyle(
                              color: kHoney,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              shadows: [
                                Shadow(color: Colors.black, blurRadius: 3),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(child: _hpBar(pb.hp, const Color(0xFFC85454))),
              ],
            ),
          ),
          // 촬영 모드는 결판 문구를 편집에서 얹는다(겹쳐 두 겹으로 보이지 않게).
          if (ended && !widget.cinematic)
            Positioned(
              left: 0,
              right: 0,
              top: h * 0.14,
              child: Column(
                children: [
                  Text(
                    finishText,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: kHoney,
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      shadows: [Shadow(color: Colors.black, blurRadius: 6)],
                    ),
                  ),
                  if (_phase == _Phase.boutEnd || _phase == _Phase.done)
                    Text(
                      bout.aWon ? l.duelBoutWin : l.duelBoutLose,
                      style: TextStyle(
                        color: bout.aWon
                            ? const Color(0xFF9CE37D)
                            : const Color(0xFFEF9A9A),
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  if ((_phase == _Phase.boutEnd || _phase == _Phase.done) &&
                      _step != null &&
                      widget.boutNote?.call(_step!) != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        widget.boutNote!(_step!)!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          shadows: [Shadow(color: Colors.black, blurRadius: 5)],
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _hpBar(double v, Color c) => ClipRRect(
    borderRadius: BorderRadius.circular(5),
    child: LinearProgressIndicator(
      value: v.clamp(0.0, 1.0),
      minHeight: 10,
      backgroundColor: const Color(0x33FFFFFF),
      valueColor: AlwaysStoppedAnimation(c),
    ),
  );
}
