import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:core_models/core_models.dart';
import 'package:core_models/core_models.dart' as core_element show Element;
import 'package:core_run/core_run.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'pet_attackers.dart';
import 'upgrade_fork_dialog.dart';
import 'festival_sheet.dart';
import 'newbie_sheet.dart';
import '../guild/guild_help_sheet.dart';
import 'today_sheet.dart';
import 'offline_reward_table.dart';
import 'abyss_blessing_dialog.dart';
import 'abyss_imprint_dialog.dart';
import 'achievements_dialog.dart';
import 'buff_wait_dialog.dart';
import '../battle/trial_duel.dart';
import '../shop/attendance_sheet.dart';
import '../shop/craft_screen.dart' show StoreProductCard;
import '../../domain/pass_expiry.dart';
import '../../domain/store_iap_service.dart' show storePricesProvider;
import '../character/fairy_panel.dart' show openFairyWindow;
import '../../ui/sheet_close.dart';
import '../../ui/toast.dart';
import '../../ui/tour.dart';
import '../../app_version.dart';
import '../../data/game_data.dart';
import '../../domain/guild_service.dart';
import '../../domain/iap_service.dart';
import '../../domain/admob_ad_service.dart';
import '../../domain/audio_service.dart';
import '../../domain/combat_power.dart';
import '../../domain/chat_service.dart';
import '../../domain/notify_prefs.dart';
import '../../domain/discovery.dart';
import '../../domain/play_prefs.dart';
import 'boss_challenge_button.dart';
import '../../domain/auth_service.dart';
import '../../domain/cloud_save_service.dart';
import '../../domain/game_server.dart';
import '../../domain/locale_prefs.dart';
import '../../domain/providers.dart';
import '../guide/guide_screen.dart';
import '../../domain/pvp_backend.dart';
import '../../domain/save_controller.dart';
import '../../domain/device_session.dart';
import '../../domain/server_sync.dart';
import 'package:core_save/core_save.dart';
import '../../l10n/app_localizations.dart';
import '../chat/blocked_users.dart';
import '../chat/chat_screen.dart';
import '../chat/chat_unread.dart';
import '../../ui/ad_gate.dart';
import '../../ui/art.dart';
import '../../ui/fairy_art.dart';
import '../../ui/concept_card.dart';
import '../../ui/event_badge.dart';
import '../../ui/format.dart';
import '../../ui/achievement_title.dart';
import '../../ui/apple_sign_in_button.dart';
import '../../ui/game_dialog.dart';
import '../../ui/jelly_confirm.dart';
import '../../ui/guest_warning.dart';
import '../../ui/nickname_gate.dart';
import '../../ui/home_news.dart';
import '../../ui/popup_gate.dart';
import '../../ui/labels.dart';
import '../../ui/skins.dart';
import '../leaderboard/leaderboard_screen.dart';
import '../character/item_gallery.dart';
import 'monster_gallery.dart';
import '../battle/duel_capture_screen.dart';
import '../storage/skin_gallery.dart';
import '../storage/hatch_reveal.dart';
import '../battle/kotk_screen.dart';
import '../battle/world_boss_screen.dart';
import '../event/event_screen.dart';
import '../storage/specimen_box.dart';
import '../../ui/weekly_summary.dart' show WeeklyStats;
import '../roadmap/roadmap_screen.dart';
import '../notice/notice_screen.dart';
import '../../domain/review_service.dart';
import '../../domain/notice_service.dart';
import '../../ui/tier_label.dart';
import '../../ui/colors.dart';
import '../../ui/avatar.dart';
import '../../domain/red_dots.dart';
import '../../domain/unlocks.dart';
import '../../ui/red_dot.dart';

const _uuid = Uuid();
const _honey = kHoney;
const _onScene = Color(0xFFFFFFFF);

/// 일반 강화 재료(처치/채집 드롭 대상). 젤리는 프리미엄이라 제외(§E).
/// 일반 재료 3종은 `game_rules.dart` 한 곳에 있다(앱·서버 공용).
const _regularMaterials = kRegularMaterials;
// 걷는 시간(walkSeconds)·부스트 지속시간·속도계수는 밸런스라 run_config.json 에 있다(§6).
const _deathDuration = 0.4;
const _defeatDuration = 2.5;

/// 전투 씬 아래에 **스킬 바가 차지하는 높이**(논리 px).
///
/// 스킬 바는 씬 위에 얹히므로(오른쪽 아래), 몬스터·캐릭터가 그 아래로 내려오면
/// 가려진다(사장님 지시 2026-09-20 — 가리는 게 없게). 둘 다 이만큼 띄운다.
/// ⚠️ **캐릭터와 몬스터가 같은 값을 써야 한다** — 다르면 지면선이 어긋나
/// 한쪽이 공중에 뜬 것처럼 보인다.
/// 스킬 칸 한 변(논리 px). 40 이면 5칸 + 자동발동이 씬 폭의 3/4 를 먹어
/// 몬스터를 가렸다(사장님 지시 2026-09-20). 여기만 바꾸면 바 전체가 따라 준다.
const double _kSkillBtn = 27;

/// 자동발동 토글 한 변 — 칸보다 한 치수 작게.
const double _kSkillAuto = 23;

/// 칸 사이 간격.
const double _kSkillGap = 4;

/// 보스 도전 버튼 아래에 이름·체력바가 들어가는 몬스터 그림 최대 높이. 넘는 만큼 머리 위로 겹친다.
const double _kEnemyHeadRoom = 82;

/// 바 높이 = 칸 + 위아래 여백(4×2) + 씬 바닥 여백 2.
const double _kSkillBarRoom = _kSkillBtn + 10;

/// 캐릭터 그림 한 변(논리 px).
const double _kCharSize = 92;

/// 캐릭터 체력바 폭(2026-10-01 — 106 이면 뒤쪽 어깨 위 요정을 가렸다).
const double _kCharHpBarWidth = 64;

/// 동행 요정 자리 — 가로 정렬(-1 왼쪽 끝)과 발밑 기준 높이(캐릭터 키의 몇 배).
/// 2026-10-01 사장님: 왼쪽으로 조금 더, 아래로 살짝(-0.78·0.78 → -0.86·0.64).
const double _kFairyAlignX = -0.86;
const double _kFairyLift = 0.64;

/// 도우미 요정 자리 — 동행 요정 위쪽, 캐릭터 머리 위.
const double _kFairyHelperAlignX = -0.5;
const double _kFairyHelperLift = 1.25;

/// 스킬 효과 그림 한 변. 캐릭터를 **감싸야** 하므로 더 크다 — 그림
/// 가운데가 비어 있게 그려졌다(프롬프트 조건).
const double _kFxSize = 150;

/// 캐릭터의 첫 타 뒤 곤충이 따라 치기까지의 간격(초, 슬롯마다 한 칸씩 더).
/// 연출 값이다 — 누산기는 기다리는 동안에도 쌓이므로 DPS 는 안 바뀐다.
const _petFollowStep = 0.08;

BoxDecoration _glass([double r = 999]) => BoxDecoration(
  color: const Color(0x66121A10),
  borderRadius: BorderRadius.circular(r),
  border: Border.all(color: const Color(0x28FFFFFF)),
);

/// 공용 라벨(`ui/labels.dart`)로 위임 — 도감의 종 패시브와 **같은 이름**이어야
/// "이 패시브가 무슨 능력치인지"가 연결된다.
String _statLabel(AppLocalizations l, UpgradeKind k) => upgradeLabel(l, k);

String _statDesc(AppLocalizations l, UpgradeKind k) => switch (k) {
  UpgradeKind.attack => l.upAttackDesc,
  UpgradeKind.attackSpeed => l.upAttackSpeedDesc,
  UpgradeKind.crit => l.upCritDesc,
  UpgradeKind.critDamage => l.upCritDamageDesc,
  UpgradeKind.bossDamage => l.upBossDamageDesc,
  UpgradeKind.maxHp => l.upMaxHpDesc,
  UpgradeKind.defense => l.upDefenseDesc,
  UpgradeKind.regen => l.upRegenDesc,
  UpgradeKind.reward => l.upRewardDesc,
  UpgradeKind.xp => l.upXpDesc,
  UpgradeKind.bugFind => l.upBugFindDesc,
  UpgradeKind.materialFind => l.upMaterialFindDesc,
  UpgradeKind.evade => l.upEvadeDesc,
  UpgradeKind.boost => l.upBoostDesc,
  UpgradeKind.bugBuff => l.upBugBuffDesc,
};

/// 업그레이드 아이콘 탭 시 뜨는 상세 설명 카드.
void _showUpgradeInfo(
  BuildContext context,
  AppLocalizations l,
  UpgradeKind kind,
  double cur, {
  String? extra,
}) {
  showConceptCard(
    context,
    // 업그레이드 목록과 동일한 아이콘(이미지 없으면 동일 색상칩 폴백).
    iconBox: SizedBox(
      width: 46,
      height: 46,
      child: upgradeImage(
        kind,
        size: 46,
        fallback: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _statColor(kind),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(_statIcon(kind), color: Colors.white, size: 24),
        ),
      ),
    ),
    title: _statLabel(l, kind),
    body: extra == null
        ? _statDesc(l, kind)
        : '${_statDesc(l, kind)}\n\n$extra',
    closeLabel: l.actionClose,
  );
}

IconData _statIcon(UpgradeKind k) => switch (k) {
  UpgradeKind.attack => Icons.bolt,
  UpgradeKind.attackSpeed => Icons.speed,
  UpgradeKind.crit => Icons.gps_fixed,
  UpgradeKind.critDamage => Icons.whatshot,
  UpgradeKind.bossDamage => Icons.local_fire_department,
  UpgradeKind.maxHp => Icons.favorite,
  UpgradeKind.defense => Icons.shield,
  UpgradeKind.regen => Icons.healing,
  UpgradeKind.reward => Icons.paid,
  UpgradeKind.xp => Icons.school,
  UpgradeKind.bugFind => Icons.pest_control,
  UpgradeKind.materialFind => Icons.inventory_2,
  UpgradeKind.evade => Icons.air,
  UpgradeKind.boost => Icons.flash_on,
  UpgradeKind.bugBuff => Icons.menu_book,
};

Color _statColor(UpgradeKind k) {
  switch (k) {
    case UpgradeKind.attack:
    case UpgradeKind.attackSpeed:
    case UpgradeKind.crit:
    case UpgradeKind.critDamage:
    case UpgradeKind.bossDamage:
      return const Color(0xFFB5432E); // 전투
    case UpgradeKind.maxHp:
    case UpgradeKind.defense:
    case UpgradeKind.regen:
    case UpgradeKind.evade: // 회피(옛 이동속도 칸) — 생존 축
      return const Color(0xFF2E6DA4); // 생존
    case UpgradeKind.reward:
    case UpgradeKind.xp:
    case UpgradeKind.bugFind:
    case UpgradeKind.materialFind:
      return const Color(0xFF3E7D4F); // 보상
    case UpgradeKind.boost:
    case UpgradeKind.bugBuff:
      return const Color(0xFF7E57C2); // 편의
  }
}

/// 상한에 닿은 축은 화살표 없이 현재값만 — `→` 뒤에 같은 값을 쓰면 "왜 안
/// 오르지"로 읽힌다.
String _valueSingle(UpgradeKind k, double cur) {
  switch (k) {
    // 채집력·체력·방어는 자릿수가 계속 늘어난다 — 후반엔 열 자리가 넘어
    // 칸을 밀어내고 읽을 수도 없다. 다른 화면과 같은 단위 표기를 쓴다.
    case UpgradeKind.attack:
    case UpgradeKind.maxHp:
    case UpgradeKind.defense:
      return formatCompact(cur);
    case UpgradeKind.attackSpeed:
      return '${cur.toStringAsFixed(2)}/s';
    case UpgradeKind.regen:
      // 회복은 최대 체력 비율(초당)이다 — %/s 로 읽힌다.
      return '${(cur * 100).toStringAsFixed(2)}%/s';
    case UpgradeKind.crit:
    case UpgradeKind.evade:
      // 레벨당 +0.4%p(회피 +0.125%p)라 정수로 반올림하면 사도 숫자가 안 바뀌는 레벨이 생긴다.
      return '${(cur * 100).toStringAsFixed(1)}%';
    default:
      return 'x${cur.toStringAsFixed(2)}';
  }
}

String _valuePair(UpgradeKind k, double cur, double next) {
  switch (k) {
    case UpgradeKind.attack:
    case UpgradeKind.maxHp:
    case UpgradeKind.defense:
      return '${formatCompact(cur)} → ${formatCompact(next)}';
    case UpgradeKind.attackSpeed:
      return '${cur.toStringAsFixed(2)}/s → ${next.toStringAsFixed(2)}/s';
    case UpgradeKind.regen:
      return '${(cur * 100).toStringAsFixed(2)}%/s → ${(next * 100).toStringAsFixed(2)}%/s';
    case UpgradeKind.crit:
    case UpgradeKind.evade:
      return '${(cur * 100).toStringAsFixed(1)}% → ${(next * 100).toStringAsFixed(1)}%';
    default:
      return 'x${cur.toStringAsFixed(2)} → x${next.toStringAsFixed(2)}';
  }
}

class _Pop {
  _Pop(
    this.text,
    this.dx,
    this.color,
    this.size, {
    this.baseX = 0.0,
    this.baseY = 0.25,
    this.delay = 0,
  });
  final String text;
  final double dx;
  final Color color;
  final double size;
  final double baseX;
  final double baseY; // 시작 세로 위치(−1 상단 ~ 1 하단).
  double delay; // 이 시간(초)이 지난 뒤부터 떠오르기 시작.
  double age = 0;
}

/// 요정 한 자리(동행·도우미)의 스킬 상태 — 화면 세션에만 있다.
class _FairySeat {
  String? id;

  /// 남은 쿨타임 · 준비된 뒤 지난 시간(초).
  double cd = 0;
  double readyT = 0;

  /// 지속형 스킬(피해 감소·공속·곤충)의 남은 시간 · 그 발동의 배율(순간을 맞춰 누르면 커진다).
  double on = 0;
  double mult = 1;

  /// 볼테아 — 모든 공격이 치명인 남은 시간(초). 타수가 아니라 시간인 이유: 공속이 빨라지면
  /// "다음 N타"는 순식간에 끝나 후반 가치가 사라졌다(2026-10-01 시뮬).
  double critT = 0;

  /// 시전 그림 · 폴짝 뛰기를 보여 줄 남은 시간.
  double castT = 0;
  double hopT = 0;

  void reset(double cooldown) {
    cd = cooldown;
    readyT = on = critT = 0;
    mult = 1;
  }

  void tick(double dt) {
    if (cd <= 0) readyT += dt;
    cd = math.max(0, cd - dt);
    on = math.max(0, on - dt);
    critT = math.max(0, critT - dt);
    castT = math.max(0, castT - dt);
    hopT = math.max(0, hopT - dt);
  }
}

class _Impact {
  _Impact(this.crit);
  final bool crit;
  double age = 0;
}

/// 처치 시 몬스터 근처에서 튀어나와 캐릭터로 빨려 들어가는 재화 알갱이.
class _Pickup {
  _Pickup(this.glyph, this.color, this.scatterX, this.scatterY, this.life);
  final String glyph;
  final Color color;
  final double scatterX; // 초기 흩뿌림(적 기준 픽셀)
  final double scatterY;
  final double life; // 총 수명(초). 도착까지 시간.
  double age = 0;
}

class _Particle {
  _Particle(this.vx, this.vy, this.color);
  double x = 0;
  double y = 0;
  double vx;
  double vy;
  final Color color;
  double age = 0;
}

/// 적 히트 반응: 뒤로 밀림 + 찌그러짐 + 하얀 번쩍.
class _EnemyArt extends StatelessWidget {
  const _EnemyArt({
    required this.art,
    required this.hitFlash,
    this.flashOpacity = 0.85,
  });
  final Widget art;
  final double hitFlash;

  /// 맞을 때 하얘지는 정도 — 화면을 채우는 보스는 옅게(번쩍임이 눈을 찌른다).
  final double flashOpacity;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(hitFlash * 12, 0),
      child: Transform.scale(
        scaleX: 1 + hitFlash * 0.14,
        scaleY: 1 - hitFlash * 0.12,
        alignment: Alignment.bottomCenter,
        child: Stack(
          alignment: Alignment.center,
          children: [
            art,
            if (hitFlash > 0.02)
              Positioned.fill(
                child: Opacity(
                  opacity: (hitFlash * flashOpacity).clamp(0.0, 1.0),
                  child: ColorFiltered(
                    colorFilter: const ColorFilter.mode(
                      Colors.white,
                      BlendMode.srcATop,
                    ),
                    child: art,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 타격 임팩트 스파크(원 + 방사 스파이크).
class _ImpactPainter extends CustomPainter {
  _ImpactPainter(this.t, this.crit);
  final double t; // 0..1
  final bool crit;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final op = (1 - t).clamp(0.0, 1.0);
    final color = (crit ? const Color(0xFFFFCA28) : Colors.white).withValues(
      alpha: op,
    );
    final radius = size.width / 2 * (0.35 + t * 0.85);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = crit ? 4 : 2.5
        ..color = color,
    );
    final n = crit ? 8 : 6;
    final spike = Paint()
      ..strokeWidth = crit ? 4 : 3
      ..strokeCap = StrokeCap.round
      ..color = color;
    for (var i = 0; i < n; i++) {
      final a = i / n * 2 * math.pi;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        center + d * (radius * 0.55),
        center + d * (radius * 1.2),
        spike,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ImpactPainter old) => true;
}

/// 유리 깨짐 균열 오버레이 (때릴 때 하양 / 맞을 때 빨강).
class _CrackPainter extends CustomPainter {
  _CrackPainter(this.cracks, this.progress, this.color);
  final List<List<Offset>> cracks;
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final op = progress.clamp(0.0, 1.0);
    final line = Paint()
      ..color = color.withValues(alpha: op)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final glow = Paint()
      ..color = color.withValues(alpha: op * 0.35)
      ..strokeWidth = 5.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    for (final crack in cracks) {
      final path = Path()
        ..moveTo(crack.first.dx * size.width, crack.first.dy * size.height);
      for (final pt in crack.skip(1)) {
        path.lineTo(pt.dx * size.width, pt.dy * size.height);
      }
      canvas.drawPath(path, glow);
      canvas.drawPath(path, line);
    }
  }

  @override
  bool shouldRepaint(covariant _CrackPainter old) =>
      old.progress != progress || old.color != color;
}

/// 홈: 상단 전투 뷰포트(자동 사냥, 적 반격) + 하단 능력치 업그레이드 목록.
class PlayScreen extends ConsumerStatefulWidget {
  const PlayScreen({super.key});

  @override
  ConsumerState<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends ConsumerState<PlayScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final GameData _data;
  late final RunConfig _config;
  late final Ticker _ticker;
  final _rng = math.Random();

  Duration _lastElapsed = Duration.zero;

  /// 설정의 빌드 상세(빌드일·기능) 펼침 여부.
  bool _showBuildDetail = false;

  int _stage = 1;

  /// 캠페인 끝을 깼다 — 다음 빌드에서 회차 전환 안내를 띄운다.
  bool _tierClearPending = false;

  /// 사냥터 모드: 지금 보스에 도전 중인가(도전 버튼 또는 자동 도전으로 켜진다).
  bool _bossChallenge = false;

  /// 보스 자동 도전 카운트다운(2026-10-08 사장님 확정 — [PlayPrefs.autoBoss]).
  final _autoBoss = AutoBossCountdown();

  /// 카운트다운이 몬스터 처치 연출 중에 끝났다 — 연출이 끝나면 바로 도전한다.
  bool _autoBossPending = false;

  /// 처음 게이지가 찼을 때의 안내 팝업이 떠 있다(중복으로 띄우지 않게).
  bool _bossIntroShowing = false;

  /// 일일보상 창 자동 열기 대기 — 홈이 이만큼 이어서 보여야 연다(시작 팝업이 먼저 뜨게, 2026-11-09).
  final _dailyAuto = AutoBossCountdown(seconds: 2);

  /// 새 곤충 발견 창 대기 — 처치 연출이 끝나고 화면이 잠깐 가라앉은 뒤에(2026-11-09, [DiscoveryFeed]).
  final _discoveryWait = AutoBossCountdown(seconds: 1);

  /// 같은 사냥터에서 자동 도전이 연달아 지면 그 사냥터는 자동을 멈춘다(2026-10-09 사장님 확정).
  final _autoFails = AutoBossFailGuard();

  /// 지금 보스전이 자동 도전으로 시작됐는가 — 진 도전이 자동 연패에 들어가는지 가른다.
  bool _bossByAuto = false;

  /// 쓰러진 순간 보스에게 남은 체력(%) — 실패 안내에 싣는다. 보스전이 아니면 null.
  int? _bossLeftPct;

  /// 강제 닉네임 변경 창을 이번 세션에 띄웠는지(매 빌드마다 뜨면 안 된다).
  bool _renamePrompted = false;

  /// 스크롤러가 로컬에서 도달한 **최고** 스테이지. 실패 후퇴(_stage↓)와 무관하게
  /// 유지된다 — 시작 시 서버 세이브 채택(다른 기기 진행)을 따라잡을지 판단하는
  /// 기준으로만 쓴다. 이게 없으면 후퇴할 때마다 최고기록으로 튕겨 올라간다.
  int _stageMax = 1;
  int _habitatIndex = 0;
  bool _isBoss = false;
  HabitatKind _kind = HabitatKind.tree;

  /// 지금 몬스터의 id(`run_config.json → monsters`). 그림·이름·크기가 여기서 온다.
  String _monsterId = HabitatKind.tree.key;

  /// 지금 몬스터가 엘리트인가 — 크고 단단하고 보상이 크다.
  bool _isElite = false;
  double _hpMax = 1;
  double _hp = 1;

  double _playerHp = 100;
  double _playerHpMax = 100;
  double _retreatFlash = 0;

  bool _walking = false;
  double _walkT = 0;
  double _attackAcc = 0;

  /// 이 몬스터에게 캐릭터가 첫 타를 넣은 뒤 흐른 시간(초). 음수 = 아직 안 쳤다.
  ///
  /// 곤충은 이 값이 [_petFollowStep] × 슬롯을 넘어야 친다. 곤충 누산기는
  /// 스폰 때 리셋되지 않아 몬스터가 달라붙자마자 곤충이 먼저 쳤고, 한 방에
  /// 죽는 구간에서는 **캐릭터가 공격 모션 한 번 없이** 곤충만 싸웠다(2026-09-15 지적).
  double _playerStruckT = -1;

  /// 곤충별 타격 누산기(bugId → 쌓인 초). 플레이어 `_attackAcc` 와 같은 방식.
  ///
  /// 스폰마다 리셋하지 않는다 — `_enemyAtkAcc` 와 같은 이유로, 빨리 죽는
  /// 구간에서 곤충이 영영 한 대도 못 때리게 된다.
  final Map<String, double> _petAcc = {};

  /// 이번 프레임에 곤충이 낸 타격(연출용). `_step` 이 채우고 Task 5 가 비운다.
  final List<({String bugId, double damage, bool restrained})> _petHits = [];

  /// 곤충별 공격 모션 펄스(0~1). 플레이어 `_attackPulse` 와 같은 감쇠.
  final Map<String, double> _petPulse = {};

  /// 곤충별 데미지 팝업 쿨다운 — 4주체가 각자 팝업을 띄우면 화면이 숫자로
  /// 덮인다. 플레이어 `_dmgCooldown = 0.12` 와 같은 방식.
  final Map<String, double> _petPopCd = {};

  /// 곤충별 현재 체력. 팀 최대체력을 `hpMult` 로 나눠 가진 몫이다.
  ///
  /// 팀 총 체력은 오늘과 **정확히 같다** — 캐릭터 몫이 그만큼 줄어든다.
  /// 위협도(§7) 기준은 안 바뀌므로 몬스터가 세지지도 약해지지도 않는다.
  final Map<String, double> _petHp = {};

  /// 쓰러진 곤충의 남은 부활 시간(초). 여기 있으면 **때리지도, 맞지도** 않는다.
  ///
  /// 맞지도 않는 게 중요하다 — 쓰러진 곤충이 계속 맞으면 부활하자마자 다시
  /// 쓰러져 영영 못 일어난다.
  final Map<String, double> _petDown = {};

  /// 곤충별 피격 점멸(0~1). 플레이어 `_playerHitFlash` 와 같은 자리.
  final Map<String, double> _petHitFlash = {};
  double _giftCheckAcc = 0; // 깜짝 선물 스폰 체크 누적(초)
  double _attackPulse = 0;
  double _hitFlash = 0;

  /// 때릴 때 유리 균열(1 → 0). 번쩍임·균열은 [_strikeFxCd] 로 간격을 둔다 — 공속이 빠르면
  /// 매 타격마다 다시 켜져 몬스터가 내내 하얗게 덮였다(2026-12-28). 공격 동작·피해 숫자는 그대로.
  double _crackPulse = 0;
  double _strikeFxCd = 0;

  /// 탭 연타로 쌓이는 공격 배율(1.0 = 부스트 없음). 안 누르면 초당 감소한다.
  double _boostMult = 1.0;

  /// 이번 몬스터를 잡는 데 걸린 시간(초). 화석 조각을 시간에 비례해 주기 위함.
  double _killSeconds = 0;

  /// 화석 조각의 소수점 이월분 — 반올림으로 새거나 덜 주지 않게 누적한다.
  double _fossilPending = 0;

  /// 탭 순간의 화면 파동(1 → 0). 눌렀다는 시각 피드백.
  double _tapFlash = 0;

  double _tapHint = 0; // 손가락 탭 힌트 애니 주기
  double _bgOffset = 0;
  double _dmgCooldown = 0;
  double _enemyAtkAcc = 0;

  /// 지금 몬스터의 **첫 물기**까지 남은 시간. 음수 = 이미 물었다(또는 꺼짐).
  /// 마리당 한 대를 보장하는 장치 — RunConfig.enemyFirstBiteDelay 참조.
  double _firstBiteT = -1;

  /// 직전에 계산한 "한 대"의 피해량. 죽으면서 무는 한 대에 쓴다.
  double _lastBite = 0;

  /// 직전에 계산한 회피 확률(상한 후) — 죽으면서 무는 한 대도 같은 확률로 빗나간다.
  double _lastEvade = 0;
  double _enemyLunge = 0; // 적(보스·서식지) 공격 달려듦 모션 값
  double _playerHitFlash = 0;
  double _screenShake = 0;

  final _buyAmount = 1;
  final List<_Pop> _pops = [];
  final List<_Impact> _impacts = [];
  final List<_Particle> _particles = [];
  final List<_Pickup> _pickups = [];

  late final Clock _clock;
  late final List<List<Offset>> _cracks;
  bool _dying = false;
  double _dyingT = 0;
  bool _defeated = false;
  double _defeatT = 0;

  /// 탈피(스킬) 다음 사용 가능 시각. 화면 세션 동안만 기억한다 — 앱을 껐다 켜서
  /// 쿨타임을 지우는 건 부활 한 번이라 세이브에 둘 만큼의 값어치가 없다.
  DateTime? _reviveReadyAt;

  // ── 홈 스킬 바(액티브, §2.8) ──
  // 쿨타임·지속은 **이 화면 세션에만** 있다. 세이브에 두지 않는 이유: 재화를 주는
  // 액티브가 없어서 껐다 켜서 쿨을 지워도 얻는 게 없고, 60초 업로드에 실을 값도 아니다.
  /// 스킬 id → 남은 쿨타임(초).
  final Map<String, double> _skillCd = {};

  // ── 동행 요정(docs/design_fairy.md) ── 스킬 바와 같은 이유로 화면 세션에만 둔다.
  /// 0 = 동행 · 1 = 도우미(보통 난이도부터 — 능력치 없이 스킬만 절반, 2026-12-28).
  final List<_FairySeat> _fairySeats = [_FairySeat(), _FairySeat()];

  /// 요정이 하는 말(누르면)과 남은 시간(초) · 말한 자리.
  String _fairySay = '';
  double _fairySayT = 0;
  int _fairySaySeat = 0;

  /// 함께 사냥한 시간(초) — 60 이 차면 유대 1분([SaveController.fairyBondTick]).
  double _fairyBondT = 0;

  /// 날갯짓·둥실 흔들림에 쓰는 누적 시간(초).
  double _fairyAnimT = 0;

  /// 요정 스킬 효과 그림을 보여 주는 남은 시간(초)과 대상(true = 상대 몬스터, false = 우리 캐릭터).
  double _fairyFxT = 0;
  bool _fairyFxOnEnemy = true;
  String _fairyFxKind = '';
  static const _kFairyFxShow = 0.8;

  /// 지금 그리는 몬스터 크기(빌드에서 갱신) — 요정 효과 위치용.
  double _enemyDrawSize = 84;

  /// 몬스터 몸 가운데(씬 좌표). 몬스터 칸 = Align(0.45, 1) · 아래 여백 스킬 바 · 위에 체력바.
  Offset _enemyCenter(Size scene) {
    final w = math.max(_isBoss ? 152.0 : 106.0, _enemyDrawSize);
    final x = (scene.width - w) * (1 + 0.45) / 2 + w / 2;
    final y = scene.height - _kSkillBarRoom - _enemyDrawSize / 2;
    return Offset(x, y);
  }

  /// 캐릭터 몸 가운데(씬 좌표). 캐릭터 칸 = Align(-0.55, 1) · 아래 여백 스킬 바.
  Offset _charCenter(Size scene) {
    const w = _kCharSize;
    final x = (scene.width - w) * (1 - 0.55) / 2 + w / 2;
    final y = scene.height - _kSkillBarRoom - _kCharSize / 2;
    return Offset(x, y);
  }

  /// 캐릭터가 칠 때 요정이 보태는 빛 알갱이(연출만 — 데미지는 그대로, 2026-10-01 사장님).
  /// 값 = 날아간 정도(0 → 1). [_fairyMoteCd] 로 너무 잦지 않게.
  final List<double> _fairyMotes = [];
  double _fairyMoteCd = 0;
  static const _kFairyMoteFly = 0.35;
  static const _kFairyMoteGap = 0.45;

  /// (개발) 다음 판정에서 요정 스킬을 조건·쿨타임 없이 한 번 발동.
  bool _devForceFairy = false;

  /// (개발) 연출 미리보기 중인 요정 종류 — 동행 요정 그림 대신 이 종류를 보여 준다(효과는 없음).
  String? _devFairyShowKind;

  /// 스킬 id → 남은 지속(초). 지속형(공속·재료·곤충·방벽)만.
  final Map<String, double> _skillOn = {};

  /// 지금 재생 중인 스킬 효과(4프레임)와 경과 시간. **한 번에 하나만** 둔다 —
  /// 여러 개를 겹치면 빛이 뭉개져 무엇이 터졌는지 안 보인다(늦게 쓴 것이 이긴다).
  String? _fxId;
  double _fxT = 0;

  /// 지금 재생 중인 효과가 **패시브**인가. 패시브는 상시라 액티브와 같은
  /// 세기로 터지면 화면이 쉴 새 없다 — 옅게 깐다.
  bool _fxFaint = false;

  /// 패시브 효과를 **돌아가며** 보여 주는 타이머(초)와 차례.
  ///
  /// 패시브는 눌러서 쓰는 게 아니라 늘 걸려 있어서, 화면만 보면 끼고 있는지
  /// 아닌지 알 수 없었다(사장님 지시 2026-09-20). 주기마다 한 종씩 옅게
  /// 재생해 "이것들이 돌고 있다"를 알린다. 액티브가 터지는 중이면 건너뛴다
  /// — 그쪽이 지금 일어난 일이고, `_fxId` 는 한 번에 하나다.
  double _passiveFxT = 0;
  int _passiveFxIdx = 0;
  static const _passiveFxPeriod = 6.0;

  /// 공격 스킬은 **몬스터 위에서도** 터진다(사장님 지시 2026-09-20).
  ///
  /// 캐릭터 쪽에만 그리면 스킬이 몬스터에게 무슨 일을 했는지 보이지 않아
  /// 타격감이 없다. 캐릭터 쪽(`_fxId`)과 **따로** 두는 이유: 지속형
  /// 버프(공속·재료·방벽)는 내 몸에만 떠야 하고, 둘은 꺼지는 시점도 다르다.
  String? _fxEnemyId;
  double _fxEnemyT = 0;

  /// 효과 재생 시간(초). 프레임 4장을 이 시간에 나눠 보여 준다.
  static const _fxDuration = 0.44;

  /// 직접 누른 스킬 — 다음 전투 틱에 자동발동과 같은 경로로 쓴다.
  final Set<String> _skillQueue = {};

  /// **개발자 모드 전용** — 쿨타임을 걷어낸다(실기 지적 2026-09-20:
  /// 전설 스킬은 쿨이 90초라 발동 그림을 한 번 보려면 화면을 붙들고
  /// 기다려야 했다).
  ///
  /// ⚠️ **완전히 0 으로 두지 않는다.** 0 이면 전투 틱마다 다시 나가서
  /// 효과가 첫 프레임에서 계속 되감기고, 그러면 오히려 아무것도 안 보인다.
  /// 효과 재생 시간(`_fxDuration` 0.44초)보다 넉넉히 긴 값을 쓴다.
  bool _devNoSkillCd = false;
  static const _devSkillCd = 0.9;

  /// 이번 방벽이 타이밍 보너스(반사)를 받았나 · 쿨 환급을 이미 받았나.
  bool _guardReflect = false;
  bool _guardTimed = false;
  bool _guardRefunded = false;

  /// 켜진 지속형 스킬의 효과값 — 쓰는 순간의 갈림길·연계까지 담는다.
  final Map<String, double> _skillOnValue = {};

  /// 준비된 연계 id → 방벽이 막은 횟수. 뒤 칸 스킬을 쓰면 비운다.
  final Map<String, int> _chainReady = {};

  /// 스킬로 잡은 몬스터의 재료 배율(유인 수액 → 포충망 연계).
  double _killMaterialMult = 1;

  /// 오행 덤 — 남은 시간(초)과 세기. 화(이어지는 피해) · 금(주는 피해) · 토(받는 피해).
  double _burnT = 0, _burnDps = 0;
  double _metalT = 0, _metalUp = 0;
  double _earthT = 0, _earthCut = 0;

  /// 탈피 뒤 무적(수호형 갈림길) · 몬스터가 나온 뒤 지난 시간.
  double _reviveGuardT = 0;
  double _sinceSpawn = 0;

  SaveGame? _bossSaveSrc, _bossSaveOut;

  /// 보스 세트를 장착한 것으로 본 세이브(보스 세트가 없으면 그대로).
  SaveGame _bossSave(SaveGame save) {
    final set = save.skillExtras.bossSet;
    if (set == null) return save;
    if (!identical(save, _bossSaveSrc)) {
      _bossSaveSrc = save;
      _bossSaveOut = save.copyWith(equippedSkills: set);
    }
    return _bossSaveOut!;
  }

  /// 지금 싸움에 쓰는 스킬 세트 — 보스전이면 보스 세트(2026-12-28). 쿨타임은 스킬마다 이어진다.
  SaveGame _battleSave(SaveGame save) => _isBoss ? _bossSave(save) : save;

  SkillTuning _tuneOf(SaveGame save) =>
      skillTuneOf(save, _data, _clock.now().toUtc());

  SkillTint? _fxTint(String skill) => _data.skillConfig?.tintById(
    ref.read(saveControllerProvider).value?.skillExtras.tints[skill],
  );

  SkillMoment _moment() {
    final pets = _split?.pets ?? const <PetAttacker>[];
    return (
      boss: _isBoss,
      elite: _isElite && !_isBoss,
      hpFraction: _hpMax <= 0 ? 1.0 : _hp / _hpMax,
      sinceSpawn: _sinceSpawn,
      timeToBite: _timeToBite(),
      petsUp: pets.where((p) => !_petDown.containsKey(p.bugId)).length,
      petsEquipped: pets.length,
    );
  }

  @override
  void initState() {
    super.initState();
    // 백그라운드에 있던 시간도 방치 보상으로 쳐야 한다 — 복귀를 직접 듣는다.
    WidgetsBinding.instance.addObserver(this);
    _cracks = _makeCracks();
    _clock = ref.read(clockProvider);
    _data = ref.read(gameDataProvider).requireValue;
    _config = _data.runConfig!;
    final save = ref.read(saveControllerProvider).requireValue;
    _stage = save.stageNumber;
    _stageMax = save.stageNumber;
    final stats = _stats(save);
    // 분배는 첫 `_step` 이 잡는다. 여기선 팀 전체를 만피로만 둔다.
    _teamHpMax = stats.maxHp;
    _playerHpMax = stats.maxHp;
    _playerHp = stats.maxHp;
    _spawn(announce: false);
    _ticker = createTicker(_tick)..start();
    // 보스 자동 도전 설정(기기 로컬). 다 읽기 전엔 자동 도전·첫 안내를 걸지 않는다.
    if (!PlayPrefs.instance.loaded) unawaited(PlayPrefs.instance.load());
    // 끊기면 **게임을 멈춘다.** 이 게임은 오프라인 플레이를 허용하지 않는다 —
    // 계속 돌게 두면 저장되지 않는 진행이 쌓이고, 앱을 껐다 켜는 순간 서버의
    // 낡은 세이브에 덮여 통째로 사라진다.
    serverDisconnected.addListener(_onConnectionChanged);
    DeviceSession.taken.addListener(_onConnectionChanged);

    // 오프라인 복귀 보상 알림 (1회)
    final controller = ref.read(saveControllerProvider.notifier);
    final offline = controller.pendingOffline;
    if (offline != null) {
      controller.consumeOffline();
      // 순위 팝업(앱 셸)이 이 팝업 위에 겹쳐 뜨지 않게 자리를 잡는다 — 닫히면 그 뒤에 뜬다(2026-10-09).
      StartupPopupGate.hold();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          StartupPopupGate.release();
          return;
        }
        unawaited(
          _announceOffline(offline).whenComplete(StartupPopupGate.release),
        );
      });
    }
    // 선물 예약 초기화 + 만료 정리(첫 진입 시).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) controller.maybeSpawnGift();
    });
    // 패스 만료 안내(2026-10-25) — 다른 시작 팝업(방치 보상 등)이 닫힌 뒤.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) await _comebackGift();
      if (mounted) await _passExpiryNoticeOnce();
    });
    // 1.0.21 업데이트 직후 한 번 — 장착해 둔 알을 내렸으면 펫을 다시 채우고 알린다 · 무료 다시 찍기 선물을 알린다.
    final eggsOff = controller.pendingEggUnequip;
    final respecGift = controller.pendingRespecGift;
    controller.pendingEggUnequip = 0;
    controller.pendingRespecGift = 0;
    if (eggsOff > 0 || respecGift > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        final l = AppLocalizations.of(context);
        if (eggsOff > 0) {
          await controller.autoEquipBest();
          if (!mounted) return;
          showCenterToast(context, l.eggUnequipAutoToast);
          if (respecGift > 0) {
            await Future<void>.delayed(const Duration(seconds: 2));
          }
        }
        if (respecGift > 0 && mounted) {
          showCenterToast(context, l.respecGift1021Toast);
        }
      });
    }
  }

  /// 잠깐(10분 미만) 나갔다 왔으면 창 대신 한 줄로 알린다(2026-12-28) — 귀한 것이나 곤충이 있으면 창.
  Future<void> _announceOffline(OfflineReport r) async {
    if (r.accrued >= const Duration(minutes: 10) ||
        r.bugs > 0 ||
        r.fairyStones + r.duelStones + r.potions > 0) {
      return _showOfflineReward(r);
    }
    showCenterToast(
      context,
      AppLocalizations.of(
        context,
      ).offlineShort(formatCompact(r.gold), formatCompact(r.xp)),
    );
  }

  /// 복귀 보상 팝업(방치 정산). 닫히면 완료된다.
  Future<void> _showOfflineReward(OfflineReport r) {
    final l = AppLocalizations.of(context);
    final d = r.accrued;
    final h = d.inHours;
    final m = d.inMinutes % 60;
    final timeStr = h > 0 ? l.durationHm(h, m) : l.durationM(m);
    final rare = <String>[
      if (r.fairyStones > 0) l.offlineRareFairyStone(r.fairyStones),
      if (r.duelStones > 0) l.offlineRareDuelStone(r.duelStones),
      if (r.potions > 0) l.offlineRarePotion(r.potions),
    ];
    // 버프 없이 / 버프 있을 때 두 칸 표(2026-10-15 사장님 확정) — 버프 비교가 없으면 예전 목록.
    // 하루 예상 기준 = 이 유저의 방치 상한(곤충학자 패스면 16시간 — 2026-10-15 사장님 지적).
    final save = ref.read(saveControllerProvider).value;
    final dayHours = save != null && save.passActive(_clock.now().toUtc())
        ? (_data.iapConfig?.passOfflineCapHours ?? kOfflineDayHours)
        : kOfflineDayHours;
    final table = offlineRewardTable(l, r, dayHours: dayHours);
    return showGameDialog<void>(
      context,
      title: l.offlineTitle,
      subtitle: l.offlineElapsed(timeStr),
      iconWidget: dialogIcon('offline'),
      // 방치 중 드롭(2026-10-04) — 재료와 곤충(알) 수까지 보여 준다.
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (table != null)
            table
          else
            gameRewardList(
              context,
              gold: r.gold,
              xp: r.xp,
              materials: r.materials,
            ),
          if (table == null && r.bugs > 0) ...[
            const SizedBox(height: 8),
            Text(
              l.offlineBugs(r.bugs),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
          // 채집함이 가득 차 못 받은 알 — 말없이 버리면 "방치했는데 알이 없다"가 된다(§2.1).
          if (r.bugsBlocked > 0) ...[
            const SizedBox(height: 6),
            Text(
              l.offlineBugsBlocked(r.bugsBlocked),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFFFFCC80),
                fontSize: 12.5,
                height: 1.35,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          // 곤충학자 패스였다면 더 받았을 골드(2026-11-18) — 정산 함수로 잰 실제 값. 누르면 상점.
          if (r.passMissedGold > 0) ...[
            const SizedBox(height: 8),
            InkWell(
              onTap: () {
                Navigator.pop(context);
                ref.read(tabIndexProvider.notifier).set(kShopTabIndex);
              },
              child: Padding(
                // 아래 닫기 버튼과 띄운다 — 바로 위라 잘못 눌러 상점으로 갔다.
                padding: const EdgeInsets.fromLTRB(0, 4, 0, 14),
                child: Text(
                  l.offlinePassMissed(formatCompact(r.passMissedGold)),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: kHoney,
                    fontSize: 12.5,
                    height: 1.35,
                    fontWeight: FontWeight.w800,
                    decoration: TextDecoration.underline,
                    decorationColor: kHoney,
                  ),
                ),
              ),
            ),
          ],
          // 방치 정예 희귀 드롭(2026-10-14) — 속성석·결투석·성장물약.
          if (table == null && rare.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              l.offlineRareLine(rare.join(' · ')),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFFCE93D8),
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ],
      ),
      actions: [
        // 놓친 사람에게만 — 버프 화면으로 바로 간다.
        if (r.buffMissed != null && _data.buffConfig != null)
          gameDialogButton(l.offlineBuffMissedButton, () {
            Navigator.pop(context);
            unawaited(_showBuffSheet(l));
          }),
        // 버프 버튼이 있으면 닫기는 회색 — 같은 모양 두 개라 어느 쪽인지 안 보였다.
        gameDialogButton(
          l.actionClose,
          popOnTap(context),
          color: r.buffMissed != null && _data.buffConfig != null
              ? const Color(0xFF5A5148)
              : null,
        ),
      ],
    );
  }

  @override
  void dispose() {
    _luckyTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    serverDisconnected.removeListener(_onConnectionChanged);
    DeviceSession.taken.removeListener(_onConnectionChanged);
    _ticker.dispose();
    // 챕터 보스전 도중에 화면을 떠나도 보스 배경음이 남지 않게 되돌린다.
    unawaited(AudioService.instance.restoreBgm());
    super.dispose();
  }

  /// 백그라운드 → 복귀. 그동안의 방치 보상을 정산하고 팝업으로 알린다.
  ///
  /// 예전엔 **앱 시작 때만** 정산해서, 앱을 내려놨다가 다시 열면 그 시간이
  /// 통째로 사라졌다. 방치형 게임에서 가장 손해가 큰 구간이다.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !mounted) return;
    unawaited(_settleOnResume());
    // 홈 채팅 바 — 나가 있던 동안의 마지막 글을 다시 받는다(실시간 구독은 그 사이 글을 안 보내 준다, 2026-10-10).
    ref.invalidate(chatLatestProvider);
  }

  void _onConnectionChanged() {
    if (!mounted) return;
    // 다른 기기에 밀려났을 때도 멈춘다(한 기기만 접속, 1.0.16) — 이 기기의 진행은 저장되지 않는다.
    if (serverDisconnected.value || DeviceSession.taken.value) {
      _ticker.stop();
    } else if (!_ticker.isActive) {
      // `_tick` 이 dt 를 0.05초로 클램프하므로 재시작해도 튀지 않는다.
      _ticker.start();
    }
  }

  Future<void> _settleOnResume() async {
    final ctrl = ref.read(saveControllerProvider.notifier);
    // 패스 보유자는 쌓인 선물을 **자동으로** 받는다(2배). 선물은 접속 1시간에
    // 5.5개씩 나와서 탭 노동이 만만치 않다 — 그 노동을 없애는 게 패스의 값이다.
    unawaited(ctrl.autoClaimGifts());
    unawaited(ctrl.claimPassDailiesNow());
    // 복귀 정산은 앱 셸이 업로드 전에 먼저 했을 수 있다 — 결과([pendingOffline])로 판단한다.
    await ctrl.settleOffline();
    final report = ctrl.pendingOffline;
    if (report == null || !mounted) return;
    ctrl.consumeOffline();
    // 복귀 직후 진행 상태(스테이지·체력)도 세이브에 맞춰 다시 잡는다.
    final save = ref.read(saveControllerProvider).requireValue;
    final stats = _stats(save);
    setState(() {
      _resyncTeamHp(stats.maxHp, _split?.playerHpMult ?? 1.0);
    });
    await _announceOffline(report);
    if (mounted) unawaited(_comebackGift());
  }

  /// 복귀 선물(2026-12-27, core_save `comeback.dart`) — 방치 보상 창 다음에. 안 받고 닫으면 다음에 켤 때 다시 뜬다.
  Future<void> _comebackGift() async {
    await StartupPopupGate.whenIdle();
    final save = ref.read(saveControllerProvider).value;
    final cfg = _data.giftConfig?.comeback;
    if (!mounted || save == null || cfg == null) return;
    final gift = comebackReady(save, cfg);
    if (gift == null) return;
    StartupPopupGate.hold();
    try {
      final l = AppLocalizations.of(context);
      final chips = [
        if (gift.bossEggs > 0)
          (
            gameIcon('egg_place', size: 34, fallback: Icons.egg_rounded),
            gift.bossEggs,
          ),
        ...grantChips(gift.grant),
      ];
      final go = await showGameDialog<bool>(
        context,
        title: l.comebackTitle,
        iconWidget: gameIcon('first_gift', size: 44),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l.comebackBody(gift.days),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 18,
              runSpacing: 8,
              children: [
                for (final (icon, n) in chips)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      icon,
                      const SizedBox(width: 4),
                      Text(
                        '×$n',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            if (gift.bossEggs > 0) ...[
              const SizedBox(height: 12),
              Text(
                l.comebackEggNote,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 11),
              ),
            ],
          ],
        ),
        actions: [gameDialogButton(l.dailyClaim, popOnTap(context, true))],
      );
      if (go != true || !mounted) return;
      final err = await ref
          .read(saveControllerProvider.notifier)
          .claimOffer('comeback');
      if (!mounted) return;
      showCenterToast(
        context,
        err == null
            ? l.comebackClaimed
            : err == 'nothing_to_claim'
            ? l.todayNothing
            : l.fairyRerollNetwork,
      );
    } finally {
      StartupPopupGate.release();
    }
  }

  // 유리 깨짐 균열 패턴을 한 번 생성(시드 고정 → 프레임마다 안 흔들림).
  List<List<Offset>> _makeCracks() {
    final rng = math.Random(7);
    const origin = Offset(0.6, 0.42);
    final out = <List<Offset>>[];
    const mains = 9;
    for (var i = 0; i < mains; i++) {
      var a = i / mains * 2 * math.pi + (rng.nextDouble() - 0.5) * 0.5;
      var p = origin;
      final pts = <Offset>[p];
      final segs = 4 + rng.nextInt(3);
      for (var s = 0; s < segs; s++) {
        a += (rng.nextDouble() - 0.5) * 0.55;
        final len = 0.07 + rng.nextDouble() * 0.09;
        p = p + Offset(math.cos(a), math.sin(a)) * len;
        pts.add(p);
        if (s > 0 && rng.nextDouble() < 0.45) {
          var ba = a + (rng.nextBool() ? 0.8 : -0.8);
          var bp = p;
          final bpts = <Offset>[bp];
          for (var b = 0; b < 2; b++) {
            ba += (rng.nextDouble() - 0.5) * 0.4;
            bp =
                bp +
                Offset(math.cos(ba), math.sin(ba)) *
                    (0.04 + rng.nextDouble() * 0.05);
            bpts.add(bp);
          }
          out.add(bpts);
        }
      }
      out.add(pts);
    }
    return out;
  }

  /// [announce] 는 보스 등장 스팅어 재생 여부. 앱 시작·개발도구처럼 **플레이 흐름이
  /// 아닌** 스폰에서는 꺼서, 켜자마자 보스음이 튀어나오지 않게 한다.
  void _spawn({bool announce = true}) {
    // 사냥터 모드(2026-09-14): 보스는 **도전 버튼**으로만 나온다. 사냥터의
    // 몬스터는 무한히 나오고, 20마리마다 보스가 끼어들지 않는다.
    _isBoss = _config.zoneMode
        ? _bossChallenge
        : _habitatIndex >= _config.habitatsPerStage;
    if (_isBoss && announce) AudioService.instance.sfxBoss();
    // 챕터 최종보스에서만 전용 배경음. 스테이지 보스마다 바꾸면 1분에 한 번씩
    // 곡이 갈려서 오히려 산만하다. 매 스폰마다 호출되지만 같은 트랙이면 무시된다.
    final ch = _data.roadmapConfig?.chapterForStage(_stage);
    unawaited(
      _isBoss && ch != null && _stage == ch.endStage
          ? AudioService.instance.switchBgm('bgm_boss')
          : AudioService.instance.restoreBgm(),
    );
    final depth = _stage - 1;
    // 적응형 체력(§7) — 내 공격력을 넘겨야 "한 방에 죽는" 오버킬이 막힌다.
    // 방치 정산(simulateIdleProgress)도 같은 보정을 쓰므로 화면과 어긋나지 않는다.
    //
    // ⚠️ 기준은 **영구 전력(업그레이드+펫)** 이다. `_stats` 는 버프가 실린
    // 값이라 그걸 쓰면 광폭화를 켤 때마다 몬스터 체력도 같이 올라
    // **버프 효과가 상쇄된다**(버프가 끝나면 반대로 쉬워진다).
    // 탭 부스트도 같은 이유로 여기 들어오면 안 된다 — 데미지 계산에만 실린다.
    //
    // 기준값은 생 `attack` 이 아니라 `baselineHitPower` — 치명타까지 센 1타
    // 데미지다. 치명타를 빼고 잡으면 설정이 "6대"여도 화면은 2~3대가 된다.
    final perm = _petStats(ref.read(saveControllerProvider).requireValue);
    // 회차(난이도)가 오르면 몬스터가 통째로 세진다
    // (docs/design_difficulty_loop.md). 적응형 보정 **밖**에 곱해진다 —
    // 안쪽이면 보정이 회차 상승을 그대로 상쇄해 아무 일도 안 일어난다.
    final tier = ref.read(saveControllerProvider).requireValue.difficultyTier;
    // 심연이면 층 배율이 얹힌다(심연 밖이면 0 — 그대로).
    final abyss = activeAbyssFloor(
      ref.read(saveControllerProvider).requireValue,
    );
    _hpMax =
        (_isBoss
                ? bossMaxHp(
                    _config,
                    depth,
                    playerAttack: baselineHitPower(perm, boss: true),
                    tier: tier,
                    abyssFloor: abyss,
                  )
                : habitatMaxHp(
                    _config,
                    depth,
                    playerAttack: baselineHitPower(perm),
                    tier: tier,
                    abyssFloor: abyss,
                  ))
            .toDouble();
    // 심연 주간 변이·축복·강화 갈림길 — 몬스터 쪽 체력 배율.
    final mut = _huntMods(ref.read(saveControllerProvider).requireValue);
    if (mut != null) _hpMax *= mut.of(_isBoss ? 'bossHp' : 'monsterHp');
    // 엘리트는 **적응형 체력 위에** 곱한다(월드 관문과 같은 층 — §7 기준 밖).
    // 기준에 넣으면 일반 몬스터까지 같이 세져 엘리트가 사건이 아니라 인플레가 된다.
    _isElite = isEliteAt(
      stageNumber: _stage,
      habitatIndex: _habitatIndex,
      chance: _config.eliteChance,
      boss: _isBoss,
    );
    if (_isElite) _hpMax *= _config.eliteHpMult;
    _hp = _hpMax;
    _monsterId = monsterIdAt(_config, _stage, _isBoss ? 0 : _habitatIndex);
    _kind = HabitatKind.fromKeyOrNull(_monsterId) ?? HabitatKind.tree;
    _walking = false;
    _walkT = 0;
    _attackAcc = 0;
    _sinceSpawn = 0;
    _playerStruckT = -1;
    // ⚠️ `_enemyAtkAcc` 는 **일부러 리셋하지 않는다.** 리셋하면 몬스터가 공격
    // 주기(1.5초)를 채우기 전에 죽는 구간에서 **평생 한 대도 못 때린다** —
    // 위협도를 아무리 올려도 체력이 안 닳던 진짜 원인이었다. 이월시키면
    // 처치가 빨라도 "몇 마리에 한 번"으로 결국 같은 DPS 가 들어온다.
    _enemyLunge = 0;
    _dying = false;
    // 달라붙자마자 한 번은 문다(처치가 아무리 빨라도). 0 이면 예전 동작.
    _firstBiteT = _config.enemyFirstBiteDelay > 0
        ? _config.enemyFirstBiteDelay
        : -1;
  }

  /// 장착 애완펫 보너스까지 반영한 능력치 — 전투력 표시 기준.
  /// 랭킹 전투력과 **같은 함수**다(`domain/combat_power.dart`).
  CharacterStats _petStats(SaveGame save) =>
      permanentStatsOf(save, _data, _clock.now().toUtc());

  /// 장착 곤충 → 분배 입력. `_petStats` 와 같은 목록을 훑되 **기준은 안 건드린다**.
  List<PetAttackerInput> _equippedAttackerInputs(SaveGame save) {
    final cfg = _data.petConfig;
    if (cfg == null || save.equippedBugIds.isEmpty) return const [];
    final now = _clock.now().toUtc();
    final out = <PetAttackerInput>[];
    for (final id in save.equippedBugIds) {
      IndividualBug? bug;
      for (final b in save.bugs) {
        if (b.id == id) {
          bug = b;
          break;
        }
      }
      if (bug == null) continue;
      final sp = _data.speciesById[bug.speciesId];
      if (sp == null) continue;
      final c = petContribution(
        petStatOf(
          bug,
          sp,
          cfg,
          now,
          trainMult: trainPetMult(
            save,
            bug.id,
            (_data.battleConfig ?? const BattleConfig()).training,
          ),
        ),
        cfg,
      );
      out.add((
        bugId: bug.id,
        element: bug.element,
        spd: sp.baseStats.spd,
        attack: c.attack,
        hp: c.hp,
      ));
    }
    return out;
  }

  /// 이번 프레임의 타격자 분배. `_step` 이 채우고 피격·연출·렌더가 함께 본다.
  ///
  /// 한 프레임에 여러 번 다시 계산하지 않으려고 들고 있는다.
  ({double playerMult, double playerHpMult, List<PetAttacker> pets})? _split;

  /// 곤충 하나의 최대 체력 — 팀 최대체력 중 제 몫.
  double _petMaxHp(PetAttacker p) => _teamHpMax * p.hpMult;

  /// 팀 전체(캐릭터+곤충) 최대 체력. `_playerHpMax` 는 이 중 **캐릭터 몫**이다.
  double _teamHpMax = 100;

  /// 쓰러져 있지 않은 곤충들.
  Iterable<PetAttacker> get _alivePets =>
      (_split?.pets ?? const <PetAttacker>[]).where(
        (p) => !_petDown.containsKey(p.bugId) && p.hpMult > 0,
      );

  /// 팀 체력을 새 최대치에 맞춰 다시 잡는다(장착 변경·복귀·부팅).
  ///
  /// 비율을 유지한다 — 절대값으로 두면 펫을 갈아 끼울 때마다 체력이 튄다.
  void _resyncTeamHp(double teamMax, double playerShare) {
    final ratio = _playerHpMax <= 0
        ? 1.0
        : (_playerHp / _playerHpMax).clamp(0.0, 1.0);
    _teamHpMax = teamMax;
    _playerHpMax = teamMax * playerShare;
    _playerHp = _playerHpMax * ratio;
    for (final p in _split?.pets ?? const <PetAttacker>[]) {
      final max = _petMaxHp(p);
      final cur = _petHp[p.bugId];
      _petHp[p.bugId] = cur == null ? max : math.min(cur, max);
    }
    // 이제 없는 곤충(장착 해제)의 흔적은 지운다.
    final ids = {
      for (final p in _split?.pets ?? const <PetAttacker>[]) p.bugId,
    };
    _petHp.removeWhere((k, _) => !ids.contains(k));
    _petDown.removeWhere((k, _) => !ids.contains(k));
    _petAcc.removeWhere((k, _) => !ids.contains(k));
  }

  /// 팀 전원 만피(스테이지 이동·패배 후 재시작·부팅).
  void _healTeamFull() {
    _playerHp = _playerHpMax;
    _petDown.clear();
    for (final p in _split?.pets ?? const <PetAttacker>[]) {
      _petHp[p.bugId] = _petMaxHp(p);
    }
  }

  /// 팀 전원을 **각자 최대치의 [frac] 만큼** 회복(처치 회복·상시 재생).
  ///
  /// 쓰러진 곤충도 회복시키지 않는다 — 부활은 시간이 정하지 회복이 정하지
  /// 않는다. 두 축이 섞이면 "왜 어떤 땐 금방 일어나지"가 된다.
  /// 처치 회복 — 팀원마다 **자기 잃은 체력** 기준으로 채운다.
  ///
  /// 최대체력 비례 몫만 있으면 "가득 아니면 줄줄"이다. 잃은 만큼에 비례해
  /// 채워야 피격과 회복이 만나는 높이가 생겨 체력이 그 근처를 오르내린다
  /// (RunConfig.killHealMissingPct). 곤충도 같은 식이다 — 캐릭터만 되살아나면
  /// 곤충은 한 번 깎인 채 영영 안 차서 벽을 두 번 만나면 반드시 쓰러진다.
  void _healTeamOnKill({required bool boss}) {
    // 흡즙(스킬 패시브) — 처치 회복 자체를 키운다. 곤충도 같은 배율.
    final save = ref.read(saveControllerProvider).value;
    final skills = _data.skillConfig;
    // 연구 "처치 회복"(2026-11-12)도 같은 자리에 곱한다.
    final researchMult = save == null
        ? 1.0
        : researchKillHealMult(_data.researchFxOf(save));
    final skillMult = (save == null || skills == null)
        ? 1.0
        : skillKillHealMult(
            skills,
            levels: save.skillLevels,
            equipped: _battleSave(save).equippedSkills,
            tune: _tuneOf(save),
          );
    final modMult = save == null ? 1.0 : _huntMods(save)?.of('killHeal') ?? 1.0;
    final mult = researchMult * skillMult * modMult;
    _playerHp = math.min(
      _playerHpMax,
      _playerHp +
          mult *
              killHealAmount(
                _config,
                hp: _playerHp,
                maxHp: _playerHpMax,
                boss: boss,
              ),
    );
    for (final p in _alivePets) {
      final max = _petMaxHp(p);
      final cur = _petHp[p.bugId] ?? max;
      _petHp[p.bugId] = math.min(
        max,
        cur + mult * killHealAmount(_config, hp: cur, maxHp: max, boss: boss),
      );
    }
  }

  /// 마지막으로 계산한 "한 대"를 즉시 먹인다(죽으면서 무는 경우).
  /// 값은 [_applyHabitatThreat] 가 매 틱 갱신해 둔다 — 여기서 다시 계산하면
  /// 세이브·스탯을 또 읽어야 하고, 그 사이 값이 달라질 수 있다.
  void _biteNow() {
    if (_lastBite <= 0) return;
    final save = ref.read(saveControllerProvider).value;
    if (save != null && _skillEffectOn(save, 'invulnerable')) return;
    if (_reviveGuardT > 0) return;
    if (_rollEvade(_lastEvade)) return;
    _spreadDamage(_lastBite);
    _enemyLunge = 1;
    _playerHitFlash = 0.6;
  }

  /// 회피 판정 — 빗나가면 "회피!" 를 띄우고 true. [chance] 는 상한까지 씌운 값([evadeChance]).
  /// 연출용 난수(_rng)를 쓴다 — 온라인 화면 판정이라 결정론 대상이 아니다(방치 정산엔 피격이 없다).
  bool _rollEvade(double chance, {bool walking = false}) {
    if (chance <= 0 || _rng.nextDouble() >= chance) return false;
    // 덤벼들었다가 빗나간다 — 이동 중에는 화면에 몬스터가 없으니 모션은 뺀다.
    if (!walking) _enemyLunge = 1;
    _pops.add(
      _Pop(
        AppLocalizations.of(context).evadePop,
        (_rng.nextDouble() - 0.5) * 0.2,
        const Color(0xFFB3E5FC),
        15,
        baseX: -0.55,
        baseY: 0.3,
      ),
    );
    return true;
  }

  void _healTeamFraction(double frac) {
    if (frac <= 0) return;
    _playerHp = math.min(_playerHpMax, _playerHp + _playerHpMax * frac);
    for (final p in _alivePets) {
      final max = _petMaxHp(p);
      _petHp[p.bugId] = math.min((_petHp[p.bugId] ?? max) + max * frac, max);
    }
  }

  /// 들어온 피해 [burst] — **캐릭터가 먼저, 그리고 전부 받는다.**
  ///
  /// ⚠️ 예전엔 팀 최대체력 비율로 캐릭터와 곤충이 나눠 받았다. 곤충이 세면
  /// 캐릭터 몫이 몇 %로 줄어 **내 체력바는 거의 움직이지 않았다**(2026-09-14
  /// 지시). 두 가지가 어긋난다:
  ///  · 화면: 맞고 있는데 내 바가 안 움직여 위험이 보이지 않는다.
  ///  · 밸런스: 위협도(§7)는 **캐릭터 맷집** 기준으로 계산된 값이다. 그걸
  ///    곤충과 나눠 받으면 시뮬이 계산한 "한 대 12%"가 실제로는 4% 가 되어,
  ///    시뮬은 빠듯하다는데 게임은 심심한 상태가 된다.
  ///
  /// 곤충은 [_petBiteShare] 만큼을 **따로** 받는다(캐릭터 몫을 빼앗지 않는다).
  /// 맨 앞 한 마리가 통째로 받고, 쓰러지면 다음 마리로 넘어간다 — 누가 맞고
  /// 있는지 보이고, 부활 타이머도 그대로 작동한다.
  void _spreadDamage(double burst) {
    if (burst <= 0) return;
    _playerHp -= burst;

    final revive = _data.petConfig?.petReviveSeconds ?? 12;
    var petShare = burst * _petBiteShare;
    for (final p in _alivePets) {
      if (petShare <= 0) break;
      final hp = _petHp[p.bugId] ?? _petMaxHp(p);
      _petHitFlash[p.bugId] = 0.8;
      if (petShare >= hp) {
        _petHp[p.bugId] = 0;
        _petDown[p.bugId] = revive;
        petShare -= hp; // 넘친 만큼 다음 곤충이 받는다
      } else {
        _petHp[p.bugId] = hp - petShare;
        petShare = 0;
      }
    }
  }

  /// 곤충이 함께 받는 몫(캐릭터 몫과 **별개**). 수치는 데이터에서.
  double get _petBiteShare => _config.petBiteShare;

  /// 지금 스테이지가 월드 관문(x-100)인가.
  bool get _isWorldGate =>
      _config.worldSize > 0 && _stage % _config.worldSize == 0;

  /// 장비 옵션 "스킬 쿨타임 감소"(2026-10-14) + 연구소 "스킬 숙련"(2026-10-22) — 스킬·탈피 쿨타임에 곱하는 값
  /// (1 − 감소, 장비 30% · 연구 20% 를 따로 자른다 — [skillCooldownMult]).
  double get _skillCdMult {
    final save = ref.read(saveControllerProvider).value;
    if (save == null) return 1;
    return skillCooldownMult(
      _config,
      gearCut: equipmentSkillCooldownCut(
        equipmentBonus(save.equippedItems.values, _data.itemConfig),
        budget: _config.skillCooldownBudgetGear,
      ),
      research: _data.researchFxOf(save),
    );
  }

  /// 장비 공격 배율(기준 밖·순수 이득) vs 권장치. 권장의 85% 미만이면 경고.
  List<Widget> _gateGearHint(AppLocalizations l) {
    final save = ref.read(saveControllerProvider).requireValue;
    final bonus = equipmentBonus(save.equippedItems.values, _data.itemConfig);
    final cur = 1 + (bonus[ItemOptionKind.attack] ?? 0) / 100.0;
    final need = _config.gearHintAt(_stage);
    final weak = cur < need * 0.85;
    return [
      Container(
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: weak ? const Color(0xCC7A3E00) : const Color(0x99000000),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: weak ? const Color(0xFFFFB74D) : const Color(0x44FFFFFF),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l.gateGearHint(cur.toStringAsFixed(2), need.toStringAsFixed(2)),
              style: TextStyle(
                color: weak ? const Color(0xFFFFE0B2) : const Color(0xCCFFFFFF),
                fontWeight: FontWeight.w800,
                fontSize: 9.5,
              ),
            ),
            if (weak)
              Text(
                l.gateGearWeak,
                style: const TextStyle(color: Color(0xFFFFB74D), fontSize: 9),
              ),
          ],
        ),
      ),
    ];
  }

  /// 지역 속성 설명 — 배지를 눌렀을 때. 무엇을 끼면 세지는지 한 줄로만 말한다.
  /// ⚠️ 매개변수 타입을 `Element` 로 쓰면 안 된다 — `core_models` 의 오행
  /// `Element` 와 Flutter 위젯 트리의 `Element` 가 이름이 겹쳐 모호해진다.
  /// 지역을 통째로 받아 `region.element!` 로 추론시킨다.
  void _showRegionElement(AppLocalizations l, RegionConfig region) {
    final e = region.element!;
    showGameDialog<void>(
      context,
      title: l.regionElementTitle,
      iconWidget: elementIcon(e, size: 22),
      subtitle: elementLabel(l, e),
      content: Text(
        l.regionElementHint,
        style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 12.5),
      ),
      actions: [gameDialogButton(l.actionClose, popOnTap(context))],
    );
  }

  /// 펫 + **종 패시브 + 도감 + 장비** + 활성 버프까지 반영한 유효 능력치
  /// — 전투/보상 계산에 사용.
  ///
  /// ⚠️ 이 값은 **적응형 몬스터 체력의 기준으로 쓰지 않는다**(기준은 `_petStats`).
  /// 장비를 기준에 넣으면 좋은 걸 껴도 몬스터가 같이 세져 **모으는 맛이
  /// 사라진다** — 전설 장비를 껴도 체감이 1.7배밖에 안 됐다(실측).
  /// 장비는 순수 이득이어야 관문을 뚫는 수단이 된다.
  ///
  /// **종 패시브·도감도 같은 이유로 여기(기준 밖)에 있다**:
  ///  - 종 패시브를 기준에 넣으면 어떤 종을 껴도 결과가 같아져서, 종을 고르는
  ///    의미가 통째로 사라진다(= 종 패시브를 만든 이유가 무너진다).
  ///  - 도감을 기준에 넣으면 채울수록 몬스터도 세져서 모을 이유가 없어진다.
  /// 이번 주 심연 변이 — 심연 안에서만(밖이면 null). 모든 유저에게 같다(core_save `abyssMutationAt`).
  /// 변이 길들이기(심연 연구, 2026-11-12) — 불리한 배율만 1 쪽으로 당긴다(이름·설명은 그대로).
  AbyssMutation? _abyssMutation(SaveGame save) => save.inAbyss
      ? abyssMutationAt(
          _config,
          _data.battleConfig ?? const BattleConfig(),
          _clock.now().toUtc(),
        )?.tamed(
          abyssLabFx(
            save,
            _data.researchConfig,
          ).of(ResearchEffect.mutationTame),
        )
      : null;

  /// 지금 사냥에 곱하는 배율 전부 — 강화 갈림길 × (심연이면) 주간 변이 × 축복(2026-12-28).
  AbyssMutation? _huntMods(SaveGame save) => huntMods(
    save,
    _config,
    _clock.now().toUtc(),
    mutation: _abyssMutation(save),
  );

  /// 지금 열린 주말 이벤트(없으면 null) — 결투 시즌과 같은 고정 시간대(KST).
  ({WeekendEvent event, DateTime endsAt})? _weekendEvent() =>
      _config.weekendEvents.at(
        _clock.now().toUtc(),
        (_data.battleConfig ?? const BattleConfig()).seasonTzOffsetMinutes,
      );

  /// 주말 이벤트 띠(2026-11-10) — 상단 줄 아래. 누르면 설명.
  Widget _weekendBar(AppLocalizations l) {
    final w = _weekendEvent();
    if (w == null) return const SizedBox.shrink();
    final lang = Localizations.localeOf(context).languageCode;
    String pick(Map<String, String> m) => m[lang] ?? m['en'] ?? m['ko'] ?? '';
    final left = w.endsAt.difference(_clock.now().toUtc());
    final leftText = left.inHours >= 1
        ? l.weekendHours('${left.inHours}')
        : l.upgradeFxMin('${math.max(1, left.inMinutes)}');
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      color: const Color(0x33FFC107),
      child: Text(
        l.weekendEventBar(pick(w.event.name), pick(w.event.desc), leftText),
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Color(0xFFFFE082),
          fontWeight: FontWeight.w800,
          fontSize: 11.5,
        ),
      ),
    );
  }

  CharacterStats _stats(SaveGame hunting) {
    final save = _battleSave(hunting);
    // 버프 아래 층(펫·장비·종 패시브·스킬 패시브·요정·길드·도감)은 교환소와 같은 함수다.
    var s = huntStatsUncapped(
      save,
      _data,
      _clock.now().toUtc(),
      guildBonus: ref.read(guildBonusProvider),
    );
    s = applyBuffs(s, save.activeBuffs(_clock.now().toUtc()), _data.buffConfig);
    // 지속형 액티브(질풍 채집·유인 수액) — 버프와 같은 층(기준 밖).
    final gale =
        _activeSkillMult(save, 'attackSpeed') *
        (1 + _fairyOnValue(save, 'attackSpeed'));
    final lure = _activeSkillMult(save, 'materialFind');
    if (gale != 1 || lure != 1) {
      s = CharacterStats(
        attack: s.attack,
        attackSpeed: s.attackSpeed * gale,
        rewardMultiplier: s.rewardMultiplier,
        critChance: s.critChance,
        critDamage: s.critDamage,
        bossDamage: s.bossDamage,
        maxHp: s.maxHp,
        defense: s.defense,
        hpRegen: s.hpRegen,
        xpMultiplier: s.xpMultiplier,
        bugFind: s.bugFind,
        materialFind: s.materialFind * lure,
        evade: s.evade,
        boostBonus: s.boostBonus,
      );
    }
    // 심연 주간 변이·축복·강화 갈림길 — 내 쪽 배율.
    s = applyAbyssMutation(s, _huntMods(save));
    // 주말 이벤트(2026-11-10) — 온라인 사냥 보상 배율(방치·선물 제외).
    s = applyWeekendEvent(s, _weekendEvent()?.event);
    // 맨 마지막에 치명확률 상한을 씌운다 — 업그레이드·펫·장비·버프가 **다
    // 더해진 뒤**의 값이라야 실제로 100%에 닿았는지 알 수 있다.
    // 넘친 만큼은 치명피해로 돌아가므로 전력은 그대로다.
    return capCritChance(s, _config.critChanceMax);
  }

  /// 서식지 반격 — 게이지가 차면 한 번에 문다.
  ///
  /// 전투와 이동이 **같은 게이지**(`_enemyAtkAcc`)를 쓴다. 따로 두면 이동에서
  /// 찬 게 버려져 "걸어도 안 맞는다"가 그대로 남는다. 게이지를 스폰마다
  /// 리셋하지 않는 것도 같은 이유다(§_spawn) — 몹이 1.5초 안에 죽는 구간에서
  /// 몬스터가 평생 한 대도 못 때리게 된다.
  void _applyHabitatThreat(
    CharacterStats stats,
    double dt, {
    bool walking = false,
  }) {
    // ⚠️ 기준은 **영구 전력(업그레이드+펫)** 이다. 장비·버프를 넣으면 좋은 옷을
    // 입을수록 몬스터가 세져 **입은 보람이 사라진다** — 체력에서 겪은 그대로다.
    // 회복은 이 식에 없으므로 올린 만큼 그대로 버틴다.
    final save = ref.read(saveControllerProvider).requireValue;
    final boss = _isBoss && !walking;
    final perm = _petStats(save);
    // 장비 방어는 **후반에만, 정해진 몫만** 기준에 섞인다(threatEquipShare).
    // 안 섞으면 장비가 갖춰질수록 위협이 통째로 무의미해져서, 후반 한
    // 스테이지 수지가 -20% 까지 떨어졌다(초반은 -178%). 버프·도감·종패시브는
    // 여기 넣지 않는다 — 기준 밖이라는 원칙은 그대로다.
    final geared = applyEquipment(
      perm,
      equipmentBonus(save.equippedItems.values, _data.itemConfig),
      critBudget: _config.critBudgetGear,
    );
    // ⚠️ 기준 맷집은 **캐릭터 몫**이다. 곤충 체력은 팀 체력을 늘리지만 그만큼
    // 캐릭터 몫(playerHpMult)이 줄어 캐릭터 체력은 그대로인데, 한 대는 캐릭터가
    // 전부 받는다. 팀 맷집으로 재면 좋은 곤충을 낄수록 한 대가 커져서, 곤충 3마리
    // (체력 x3.35)인 계정은 일반 몬스터 한 대가 캐릭터 체력의 51% 였다
    // (2026-09-15 zone_check 실측 — 곤충 체력을 빼면 15%).
    final charShare = _split?.playerHpMult ?? 1.0;
    final threat =
        habitatThreat(
          _config,
          _stage - 1,
          boss: boss,
          playerToughness: toughnessOf(perm) * charShare,
          gearToughness: toughnessOf(geared) * charShare,
          // 회차가 오르면 **맞는 게 아프다** — 여기가 난이도의 본체다.
          tier: save.difficultyTier,
          abyssFloor: activeAbyssFloor(save),
        ) *
        (_huntMods(save)?.threatFor(boss: boss) ?? 1.0);
    final walkMul = walking ? _config.walkThreatMult : 1.0;
    if (walkMul <= 0) return;
    // 테라리엘(피해 감소) — 켜져 있는 동안만.
    final fairyGuard = 1 - _fairyOnValue(save, 'damageReduce').clamp(0.0, 0.8);
    final incoming =
        threat *
        100 /
        (100 + stats.defense) *
        walkMul *
        fairyGuard *
        (_earthT > 0 ? 1 - _earthCut : 1);
    // 안내 창(사냥터 클리어·게스트 경고·튜토리얼 등)이 화면을 가리는 동안은 맞지 않는다 — 사냥터 2 에 막 도착해
    // 창을 읽는 사이 창 뒤에서 쓰러져 아래 칸으로 내려갔고, 쓰러졌다는 안내도 못 봤다(2026-11-12 에뮬 점검).
    // 내 공격·처치는 그대로 돈다(방치 게임 — 창이 떠도 사냥은 계속된다). 다른 탭을 볼 때는 그대로 맞는다(무적이 되지 않게).
    if (tourShowing || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
    _enemyAtkAcc += dt;
    // 간격·배율은 데이터다(§6). 간격이 길수록 같은 DPS 가 **한 대로 뭉친다** —
    // 가랑비(1.5초마다 1~2%)를 한 대 15~20% 로 바꾼 자리(2026-09-14).
    final atkInterval = boss
        ? _config.bossAtkInterval
        : _config.enemyAtkInterval;
    // 첫 물기 — 달라붙고 잠깐 뒤 **반드시 한 대**. 그 뒤 게이지는 0 부터.
    var firstBite = false;
    if (!walking && _firstBiteT > 0) {
      _firstBiteT -= dt;
      if (_firstBiteT <= 0) {
        firstBite = true;
        _enemyAtkAcc = 0;
      }
    }
    if (!firstBite) {
      if (_enemyAtkAcc < atkInterval) return;
      _enemyAtkAcc -= atkInterval;
    }
    // 첫 물기 뒤의 물기는 작다 — 긴 전투에서 두 대가 겹쳐 죽지 않게.
    final followMul = (firstBite || _config.enemyFirstBiteDelay <= 0)
        ? 1.0
        : _config.enemyFollowBiteMult;
    // 이전 상시 피해와 평균 DPS 가 같도록 interval 만큼 묶어서 준다.
    final burst =
        incoming * atkInterval * (boss ? _config.bossHitMult : 1.0) * followMul;
    // 죽으면서 무는 한 대는 **첫 물기 크기**(followMul 이 붙지 않은 값)다.
    _lastBite = incoming * atkInterval * (boss ? _config.bossHitMult : 1.0);
    _lastEvade = evadeChance(_config, stats);
    if (burst <= 0) return;
    // 번데기 방벽(액티브) — 막는다. 타이밍을 맞춰 눌렀으면 반사.
    if (_reviveGuardT > 0 || _skillEffectOn(save, 'invulnerable')) {
      _onGuardBlock(save, stats, boss: boss, walking: walking);
      return;
    }
    // 회피(옛 이동속도 칸, 2026-10-09) — 이 한 대가 빗나간다(피해 0). 위협 자체는 그대로 온다:
    // 회피는 적응형 위협 기준(맷집) **밖**이라 올린 만큼 순수하게 덜 맞는다.
    if (_rollEvade(_lastEvade, walking: walking)) return;
    // 팀에 나눠 준다 — 총량은 오늘과 같고, 곤충이 쓰러지면 그 몫이 넘어온다.
    _spreadDamage(burst);
    // 이동 중에는 달려드는 몬스터가 화면에 없다 — 돌진 모션은 빼고
    // 피격 표시만 남긴다(없는 적이 무는 것처럼 보이면 그게 버그로 읽힌다).
    if (!walking) _enemyLunge = 1;
    _playerHitFlash = boss ? 1.0 : 0.6;
    AudioService.instance.sfxHurt();
    _pops.add(
      _Pop(
        '-${formatCompact(burst)}',
        (_rng.nextDouble() - 0.5) * 0.2,
        const Color(0xFFFF5252),
        boss ? 18 : 15,
        baseX: -0.55,
        baseY: 0.3,
      ),
    );
  }

  void _tick(Duration elapsed) {
    final raw = (elapsed - _lastElapsed).inMicroseconds / 1000000.0;
    _lastElapsed = elapsed;
    final dt = raw.clamp(0.0, 0.05);
    if (dt <= 0) return;
    _killSeconds += dt;
    setState(() => _step(dt));
    // 온라인 중 주기적으로 깜짝 선물 스폰 체크(20초마다).
    _giftCheckAcc += dt;
    if (_giftCheckAcc >= 20) {
      _giftCheckAcc = 0;
      final ctrl = ref.read(saveControllerProvider.notifier);
      ctrl.maybeSpawnGift();
      // 패스 보유자는 플레이 중에도 선물을 자동으로 받고, 켜 둔 채 날이 바뀌면 오늘 몫을 받는다
      // (2026-11-26 — 복귀할 때만 돌아 "자동 수령"·"매일" 문구와 달랐다).
      unawaited(ctrl.autoClaimGifts());
      unawaited(ctrl.claimPassDailiesNow());
    }
    // 키스톤 자동 처리(2026-11-16) — 5초마다, 앞 처리가 끝난 뒤에만.
    _keystoneAcc += dt;
    if (_keystoneAcc >= 5 && !_keystoneBusy) {
      _keystoneAcc = 0;
      _runKeystones();
    }
  }

  double _keystoneAcc = 0;
  bool _keystoneBusy = false;

  /// 자동 강화(추천 줄 — 강화 패널과 같은 [_upgradeFx]) · 별 강화 · 매일 무료 받기(컨트롤러). 켠 키스톤만.
  Future<void> _runKeystones() async {
    final ctrl = ref.read(saveControllerProvider.notifier);
    final save = ref.read(saveControllerProvider).value;
    if (save == null || !mounted) return;
    _keystoneBusy = true;
    try {
      final freebies = await ctrl.runKeystoneChores();
      if (!mounted) return;
      // 매일 무료를 알아서 받았으면 한 줄만 — 사냥 탭을 보고 있을 때만(다른 탭 위에 띄우지 않는다).
      if (freebies > 0 && ref.read(tabIndexProvider) == 0) {
        showCenterToast(
          context,
          AppLocalizations.of(context).todayAutoGot('$freebies'),
        );
      }
      if (save.autoUpgradeOn && ctrl.keystoneOn('autoUpgrade')) {
        final now = ref.read(saveControllerProvider).value ?? save;
        final l = AppLocalizations.of(context);
        final best = _upgradeFx(l, now).best;
        // 손으로 살 때와 같은 길(주간 요약·각성 안내) — 못 사면 아무 일도 없다.
        if (best != null) await _buyUpgrade(l, best, auto: true);
      }
    } finally {
      _keystoneBusy = false;
    }
  }

  void _step(double dt) {
    _tapHint += dt;
    if (_tapHint > 60) _tapHint -= 60; // 시작 시 1회 + 60초마다
    if (_tapFlash > 0) _tapFlash = math.max(0, _tapFlash - dt * 3.2);
    // 탭을 멈추면 배율이 서서히 1.0 으로 돌아간다 — 계속 두드리게 만드는 축.
    if (_boostMult > 1.0) {
      _boostMult = math.max(1.0, _boostMult - _config.boostDecayPerSec * dt);
    }
    if (_attackPulse > 0) _attackPulse = math.max(0, _attackPulse - dt * 2.6);
    if (_crackPulse > 0) _crackPulse = math.max(0, _crackPulse - dt * 2.6);
    if (_strikeFxCd > 0) _strikeFxCd -= dt;
    for (final k in _petPulse.keys.toList()) {
      final v = _petPulse[k]! - dt * 2.6;
      v <= 0 ? _petPulse.remove(k) : _petPulse[k] = v;
    }
    for (final k in _petPopCd.keys.toList()) {
      final v = _petPopCd[k]! - dt;
      v <= 0 ? _petPopCd.remove(k) : _petPopCd[k] = v;
    }
    if (_hitFlash > 0) _hitFlash = math.max(0, _hitFlash - dt * 7);
    if (_retreatFlash > 0) _retreatFlash = math.max(0, _retreatFlash - dt);
    if (_enemyLunge > 0) _enemyLunge = math.max(0, _enemyLunge - dt * 3);
    if (_playerHitFlash > 0) {
      _playerHitFlash = math.max(0, _playerHitFlash - dt * 4);
    }
    if (_dmgCooldown > 0) _dmgCooldown -= dt;
    for (final p in _pops) {
      if (p.delay > 0) {
        p.delay -= dt;
        continue;
      }
      p.age += dt;
    }
    _pops.removeWhere((p) => p.age > 1.0);
    for (final pk in _pickups) {
      pk.age += dt;
    }
    _pickups.removeWhere((pk) => pk.age > pk.life);
    if (_screenShake > 0) _screenShake = math.max(0, _screenShake - dt * 4);
    for (final im in _impacts) {
      im.age += dt;
    }
    _impacts.removeWhere((im) => im.age > 0.28);
    for (final pt in _particles) {
      pt.x += pt.vx * dt;
      pt.y += pt.vy * dt;
      pt.vy += 900 * dt;
      pt.age += dt;
    }
    _particles.removeWhere((pt) => pt.age > 0.5);
    _tickSkills(dt);
    _tickAutoBoss(dt);
    // 발견 창이 먼저 — 띄우는 순간 관문을 잡으므로 같은 프레임의 일일보상 자동 열기는 기다린다.
    _tickDiscovery(dt);
    _tickDailyAuto(dt);
    _tickTour();
    _tickGiftNotice(dt);

    if (_defeated) {
      _defeatT -= dt;
      if (_defeatT <= 0) _resumeAfterDefeat();
      return;
    }

    if (_dying) {
      _dyingT -= dt;
      if (_dyingT <= 0) _advanceAfterDeath();
      return;
    }

    final save = ref.read(saveControllerProvider).requireValue;
    final stats = _stats(save);
    // 분배를 **타격부보다 먼저** 잡는다. 피격(이동 중 포함)도 곤충 체력 몫을
    // 알아야 나눠 줄 수 있기 때문이다.
    //
    // ⚠️ 간격은 **부스트가 실린 값**이어야 한다. 생 `attackSpeed` 로 잡으면
    // 곤충 몫이 실제 타격 간격과 어긋나 총 DPS 중립성이 깨진다.
    // ⚠️ `PetConfig.fromJson(const {})` 는 필수 키가 없어 던진다 — 설정이 아직
    // 안 실렸으면 분배 자체를 건너뛴다(플레이어가 전부 때린다).
    final speedMul = 1 + (_boostMult - 1) * _config.boostSpeedFactor;
    final atkSpeed = stats.attackSpeed * speedMul;
    final interval = 1.0 / math.max(0.0001, atkSpeed);
    final petCfg = _data.petConfig;
    _split = petCfg == null
        ? null
        : buildPetAttackers(
            equipped: _equippedAttackerInputs(save),
            playerInterval: interval,
            petConfig: petCfg,
          );
    _resyncTeamHp(stats.maxHp, _split?.playerHpMult ?? 1.0);
    // 쓰러진 곤충의 부활 카운트다운.
    for (final k in _petDown.keys.toList()) {
      final v = _petDown[k]! - dt;
      if (v <= 0) {
        _petDown.remove(k);
        final p = _split?.pets.where((x) => x.bugId == k).firstOrNull;
        if (p != null) _petHp[k] = _petMaxHp(p);
      } else {
        _petDown[k] = v;
      }
    }
    for (final k in _petHitFlash.keys.toList()) {
      final v = _petHitFlash[k]! - dt * 3;
      v <= 0 ? _petHitFlash.remove(k) : _petHitFlash[k] = v;
    }

    if (_walking) {
      // 부스트는 이동에도 실린다 — 때리는 속도만 빨라지고 다음 몬스터를 만나는
      // 데 그대로 걸리면, 연타해도 진행이 안 빨라져 손맛이 죽는다.
      final boostMove = 1 + (_boostMult - 1) * _config.boostSpeedFactor;
      _walkT += dt * boostMove;
      _bgOffset += dt * 130 * boostMove;
      // 회복도 팀 전원에게. 캐릭터만 회복하면 곤충은 한 번 깎인 채 영영
      // 안 차서 벽을 두 번 만나면 반드시 쓰러진다.
      _healTeamFraction(
        _playerHpMax <= 0 ? 0 : stats.hpRegen * 2 * dt / _playerHpMax,
      );
      // 이동 중에도 **서식지가 위협한다**(§walkThreatMult).
      //
      // 예전엔 여기서 그냥 return 해서 이동이 완전 공짜였다 — 무피해에 회복은
      // 2배. 몹이 서너 대에 죽는 구간에서는 전투보다 이동이 길어 **판의 절반이
      // 안전지대**가 되고, 처치 회복만 쌓여 피가 안 닳았다(2026-09-07 제보).
      //
      // 게이지는 전투와 **공유한다** — 따로 두면 이동에서 찬 게 버려져
      // "걸어도 안 맞는다"가 그대로 남는다.
      _applyHabitatThreat(stats, dt, walking: true);
      if (_playerHp <= 0 && !_fairyStand(save)) {
        _beginDefeat();
        return;
      }
      // 걷는 시간은 고정(walkSeconds) — 옛 이동속도 강화 칸은 회피가 됐다(2026-10-09).
      if (_walkT >= _config.walkSeconds) _spawn();
      return;
    }

    // 회복은 상시 적용.
    _healTeamFraction(
      _playerHpMax <= 0 ? 0 : stats.hpRegen * dt / _playerHpMax,
    );
    _applyHabitatThreat(stats, dt);
    if (_playerHp <= 0 && !_fairyStand(save)) {
      _beginDefeat();
      return;
    }

    _sinceSpawn += dt;
    if (_burnT > 0) _hp -= _burnDps * math.min(dt, _burnT);
    // 액티브 스킬 — 자동발동 + 직접 누른 것. 즉발 피해로 몬스터가 죽으면 여기서 끝.
    _castSkills(save, stats);
    _castFairySkill(save, stats);
    if (_hp <= 0) {
      _beginDeath(stats);
      return;
    }

    // 플레이어 공격
    // ⚠️ 부스트는 **플레이어 공격에만** 실린다(몬스터 공격은 아래에서 따로).
    final dmgMul = _boostMult;
    var perHit = stats.attack * dmgMul * (_metalT > 0 ? 1 + _metalUp : 1);
    if (_isBoss) perHit *= stats.bossDamage;

    // 분배는 `_step` 머리에서 이미 잡았다(피격도 써야 하므로).
    final region = _config.regionForStage(_stage);
    final split =
        _split ??
        (playerMult: 1.0, playerHpMult: 1.0, pets: const <PetAttacker>[]);
    // 곤충 데미지는 **나누기 전** 값을 기준으로 한다. 나눈 값을 쓰면 플레이어
    // 지분만큼 한 번 더 깎인다(가장 흔한 실수다).
    final perHitFull = perHit;
    perHit *= split.playerMult;

    _attackAcc += dt;
    // 첫 타를 넣은 프레임에는 0 에서 시작한다 — 곤충은 다음 프레임부터 센다.
    if (_playerStruckT >= 0) _playerStruckT += dt;
    var guard = 0;
    while (_attackAcc >= interval && _hp > 0 && guard < 20) {
      _attackAcc -= interval;
      var dmg = perHit;
      // 볼테아 — 켜진 동안 모든 공격 치명.
      final crit =
          _fairySeats.any((x) => x.critT > 0) ||
          _rng.nextDouble() < stats.critChance;
      if (crit) dmg *= stats.critDamage;
      _hp -= dmg;
      if (_playerStruckT < 0) _playerStruckT = 0;
      _attackPulse = 1;
      if (_strikeFxCd <= 0) {
        _hitFlash = 1;
        // 금은 보스·치명타에만 옅게 — 때릴 때마다 화면이 하얗게 갈라져 몬스터가 안 보였다(2026-12-28).
        if (_isBoss || crit) _crackPulse = crit ? 0.55 : 0.3;
        _strikeFxCd = 0.8;
      }
      if (_dmgCooldown <= 0) {
        _pops.add(
          _Pop(
            formatCompact(dmg),
            (_rng.nextDouble() - 0.5) * 0.24,
            crit ? const Color(0xFFFFCA28) : Colors.white,
            crit ? 26 : 20,
          ),
        );
        _impacts.add(_Impact(crit));
        _addFairyMote();
        final n = crit ? 7 : 4;
        for (var i = 0; i < n; i++) {
          final ang = _rng.nextDouble() * math.pi * 2;
          final sp = 120 + _rng.nextDouble() * 200;
          _particles.add(
            _Particle(
              math.cos(ang) * sp,
              math.sin(ang) * sp - 120,
              crit ? const Color(0xFFFFCA28) : Colors.white,
            ),
          );
        }
        if (_particles.length > 40) {
          _particles.removeRange(0, _particles.length - 40);
        }
        _screenShake = crit ? 0.7 : 0.4;
        _dmgCooldown = 0.12;
        // 타격음 — 연출 쿨다운과 같은 주기라 연타에도 시끄럽지 않다.
        AudioService.instance.sfxHit();
      }
      guard++;
    }

    // 곤충 타격 — 각자 자기 간격으로. 플레이어와 같은 누산기 방식이라
    // 프레임이 튀어도 넣어야 할 대수가 안 사라진다.
    _petHits.clear();
    final petPower =
        _activeSkillMult(save, 'petPower') *
        fairyPetMult(_fairyBonus(save)) *
        (1 + _fairyOnValue(save, 'petPower'));
    for (var i = 0; i < split.pets.length; i++) {
      final p = split.pets[i];
      // 쓰러진 곤충은 때리지 않는다 — 빠진 몫이 곧 순항의 긴장이다.
      // 누산기는 그대로 둔다(일어나면 이어서 친다).
      if (_petDown.containsKey(p.bugId)) continue;
      // 처음 보는 곤충은 누산기를 **슬롯마다 어긋나게** 시작한다.
      //
      // 0 에서 다 같이 출발하면 같은 종 3마리는 간격도 같아 **완전히
      // 동기화**되어 한 몸처럼 때린다(2026-09-08 제보). 같은 종을 모아
      // 끼우는 편성이 오히려 밋밋해지는 셈이다.
      // 위상만 밀 뿐 간격은 그대로라 DPS 는 안 변한다.
      final phase = p.interval * i / split.pets.length;
      var left = (_petAcc[p.bugId] ?? phase) + dt;
      // 캐릭터가 먼저 친다. 곤충은 캐릭터의 첫 타 뒤 슬롯 순서대로 따라 친다.
      // 기다리는 동안에도 누산기는 쌓으므로(아래) 기다린 몫은 풀리는 순간 들어간다.
      final follow = _petFollowStep * (i + 1);
      final ready = _playerStruckT >= follow;
      // ⚠️ 몬스터가 이미 죽었어도 이번 프레임의 dt 는 누산기에 저장해야 한다.
      // 여기서 그냥 break/continue 하면 남은 곤충들의 dt 가 통째로 사라져
      // 빨리 죽는 구간에서 곤충 DPS 가 설계보다 낮게 나온다.
      if (!ready) {
        // 쌓는 데는 상한을 둔다 — 캐릭터 한 방에 죽는 구간에서는 곤충이 끝내
        // 못 치므로, 그대로 두면 몇십 대분이 쌓였다가 버티는 몬스터(보스)에게
        // 한꺼번에 쏟아진다. 상한 = 지난 몬스터의 남은 몫 + 캐릭터 한 간격 +
        // 따라가는 시간 — 캐릭터를 기다리지 않았다면 쳤을 만큼이다.
        left = math.min(left, p.interval + interval + follow);
      } else if (_hp > 0) {
        var petGuard = 0;
        final rest = petRestrainMult(
          p.element,
          region.element,
          _config.petRestrainMult,
        );
        while (left >= p.interval && _hp > 0 && petGuard < 20) {
          left -= p.interval;
          petGuard++;
          // 곤충 타격에는 치명타를 굴리지 않는다 — 굴리면 화면이 노란 숫자로
          // 덮이고, 무엇보다 치명 기대값이 분배에 이미 들어 있어 **총량이
          // 어긋난다**.
          final dmg = perHitFull * p.damageMult * rest * petPower;
          _hp -= dmg;
          _petHits.add((bugId: p.bugId, damage: dmg, restrained: rest > 1));
        }
      }
      _petAcc[p.bugId] = left;
    }

    // 곤충 타격 연출 — 펄스(공격 자세·앞으로 튐)와 데미지 팝업.
    // ⚠️ 여기서만 소비한다. `_walking`/`_dying`/`_defeated` 이른 return 프레임에
    // 걸리면 지난 히트가 다음 프레임에 다시 재생되어 곤충이 헛스윙으로 보인다.
    for (final h in _petHits) {
      _petPulse[h.bugId] = 1;
      if (_petPopCd.containsKey(h.bugId)) continue;
      _petPopCd[h.bugId] = 0.12;
      final idx = split.pets.indexWhere((p) => p.bugId == h.bugId);
      final slot = idx < 0 ? 0 : idx;
      // 플레이어 팝업(baseX 0.4 · baseY 0.0 · 20~26px · 순백)과 **자리와
      // 높이를 둘 다 갈라 놓는다**. 예전엔 같은 자리에서 같은 높이로 떠서
      // 큰 흰 숫자에 그대로 묻혔다(2026-09-08 제보).
      //
      // 곤충 몫은 전력의 일부라 숫자 자체가 작다 — 작은 숫자일수록 겹치면
      // 안 보인다. 아래에서 떠오르게 하고 좌우로도 벌린다.
      _pops.add(
        _Pop(
          formatCompact(h.damage),
          (_rng.nextDouble() - 0.5) * 0.24,
          h.restrained ? const Color(0xFF69F0AE) : Colors.white,
          18,
          baseX: 0.18 + slot * 0.22,
          baseY: 0.34,
        ),
      );
    }
    _petHits.clear();

    if (_hp <= 0) _beginDeath(stats);
  }

  void _beginDeath(CharacterStats stats) {
    AudioService.instance.sfxDie(); // 몬스터 처치음
    final depth = _stage - 1;
    // 캠페인 끝에 눌러앉아 파밍 중인가. 끝에 닿으면 더 나아가지 않고 계속
    // 잡을 수 있는데, 그 구간은 이미 자기 전력에 한참 못 미친다. 그대로 두면
    // **회차를 넘기지 않는 게 최적**이 된다(다음 회차는 몬스터가 세지니까).
    final lastStage = _data.roadmapConfig?.finalStage ?? 0;
    final parked = lastStage > 0 && _stage >= lastStage;
    // 접속 보너스 — **직접 잡았을 때만** 붙는다(방치 정산에는 안 붙는다).
    // 켜두는 쪽이 이득이어야 자주 들어오고, 그래야 업그레이드·채팅도 돈다.
    var gold =
        (rewardGold(
                  _config,
                  depth,
                  stats.rewardMultiplier,
                  boss: _isBoss,
                  // 보상도 회차와 함께 오른다 — 몬스터만 세지면 넘어갈 이유가 없다.
                  tier: ref
                      .read(saveControllerProvider)
                      .requireValue
                      .difficultyTier,
                  parked: parked,
                  abyssFloor: activeAbyssFloor(
                    ref.read(saveControllerProvider).requireValue,
                  ),
                ) *
                (1 + _config.onlineGoldBonus))
            .round();
    var xp =
        (rewardXp(_config, depth, boss: _isBoss, parked: parked) *
                stats.xpMultiplier)
            .round();

    final save = ref.read(saveControllerProvider).requireValue;
    IndividualBug? bug;
    // 등급 필터에 걸린 곤충은 **칸을 쓰지 않는다**(자동 방생) — 그래서 종을
    // 뽑기 전에는 가득 찼는지로 롤을 막을 수 없다. 종을 먼저 정하고,
    // 필터 → 칸 순으로 판정한다.
    Grade? released;
    String? releasedSpeciesId;
    // 알 예산(2026-12-26): 시간당 개수가 정해져 있다 — 확률 = 시간당 목표 × 직전 처치 뒤 지난 시간.
    // 보스는 **처음 잡을 때만** 확정(다시 잡으면 일반 확률 — 보스를 돌려 알을 캐지 못하게). 꺼져 있으면 옛 규칙.
    // 보스 알(`bossEggGachaChance`)이 켜지면 확정 알은 처치 기록(`advanceZone`)이 준다 — 여기서 또 주지 않는다.
    final budget = _config.eggBudgetOn;
    final sureBoss =
        _isBoss &&
        (_config.bossEggGachaChance <= 0 || save.inAbyss) &&
        (!budget ||
            !_config.zoneMode ||
            !collectedBosses(save, _config, _data.roadmapConfig).contains(
              _config.bossArtId(save.difficultyTier, _config.zoneOf(_stage)),
            ));
    final bugChance = sureBoss
        ? 1.0
        : eggChanceOnline(
            _config,
            bugFind: stats.bugFind,
            seconds: _killSeconds,
            discovered: save.dexDiscovered,
          );
    // 희귀 천장(§2.1) — 순수 RNG 만 두면 운 나쁜 유저는 전설을 영영 못 본다.
    // 천장에 닿으면 **드롭 확률 관문도 건너뛰고** 희귀+ 를 강제로 준다.
    // 확률만 강제하고 관문을 남기면 천장 뒤에도 수십 마리를 더 잡아야 한다.
    // 알 예산이 켜지면 천장은 **알 수**로 세고 드롭을 강제하지 않는다(다음 알이 희귀 이상).
    var pity = save.rarePity + (budget ? 0 : 1);
    var dropRarePlus = false; // 받았거나 필터로 재료가 된 희귀+ (곤충 희귀도)
    final pityDue =
        _config.rarePityAt > 0 && save.rarePity >= _config.rarePityAt;
    if ((pityDue && !budget) || _rng.nextDouble() < bugChance) {
      if (budget) pity++;
      // 등급 가중치 + 한정 종(기간)을 한 함수가 처리한다 — 앱과 서버가
      // **같은 함수**를 써야 "화면에선 전설인데 정산은 일반"이 안 생긴다.
      final now = _clock.now().toUtc();
      // 곤충 희귀도(1.0.22)는 id 롤이라 id 를 먼저 만든다 — 방치 정산(`rollIdleDrops`)과 같은 함수.
      final petCfg = _data.petConfig;
      final id = petCfg == null || pityDue
          ? _uuid.v4()
          : wildBugId(petCfg.bugRarity, save.difficultyTier, _rng, _uuid.v4);
      final drop = petCfg == null
          ? null
          : pickWildDrop(
              _rng,
              _data.allSpecies,
              run: _config,
              pet: petCfg,
              id: id,
              topTier: save.topTier,
              now: now,
              pity: pityDue,
              wish: save.wildWish,
            );
      // 종을 못 고르면(전부 기간 밖 등) **곤충만** 건너뛴다 — 여기서
      // return 하면 골드·재료·경험치까지 통째로 날아간다.
      if (drop != null) {
        final sp = drop.species;
        if (drop.rarity.index >= Grade.rare.index) dropRarePlus = true;
        if (!save.acceptsGrade(drop.rarity)) {
          released = drop.rarity; // 재료로 환산(아래 mats 에서 합산)
          releasedSpeciesId = sp.id; // 스킨 계열 보너스 판정용
        } else if (!save.storageFull) {
          // 채집함이 가득 차면 개체 롤 자체를 건너뛴다 — 굴려서 버리면
          // 연출만 뜨고 실제로는 안 들어와 버그로 보인다.
          final potential = wildPotentialOf(
            petCfg,
            _rng.nextDouble(),
            _rng.nextDouble(),
          );
          bug =
              IndividualBug.roll(
                id: id,
                species: sp,
                rng: _rng,
                potential: potential.clamp(1, 5),
                variantChance: petCfg?.variantWildChance ?? 0,
              ).copyWith(
                stage: LifeStage.egg,
                stageSince: _clock.now().toUtc(),
                // 개체 등급이 켜진 뒤 생긴 곤충 표식(정수 가치 — essenceOf).
                newGen: petCfg?.individualGrade.enabled ?? false,
                rarity: drop.fixed,
              );
          // 희귀 이상은 전용 팡파레 — "이번 건 다르다"가 즉시 귀로 구분돼야 한다.
          if (drop.rarity.index >= Grade.rare.index) {
            AudioService.instance.sfxRare();
          } else {
            AudioService.instance.sfxCatch();
          }
        } else {
          dropRarePlus = false; // 채집함이 가득 차 버려진 롤 — 천장을 되감지 않는다
        }
      }
    }

    // 희귀+ 가 실제로 **나왔을 때만**(받았든 필터로 재료가 됐든) 천장을
    // 되감는다. 채집함이 가득 차 버려진 롤로 되감으면, 천장이 허공에 쓰인다.
    // 필터 방생은 유저의 선택이라 "나온 것"으로 친다.
    if (dropRarePlus) pity = 0;

    // 화석 조각(제련용) — **잡는 데 걸린 시간에 비례**해 쌓는다.
    // 스테이지를 보지 않으므로 낮은 난이도로 내려가도 시간당 획득이 같고,
    // 관문에서 느려질 때도 시간당은 그대로다(막혔는데 장비도 못 만드는 일 방지).
    Map<MaterialKind, int>? mats;
    final forgeCfg = _data.forgeConfig;
    if (forgeCfg != null) {
      _fossilPending += _killSeconds * forgeCfg.fossilPerSecond;
      if (_fossilPending >= 1) {
        final give = _fossilPending.floor();
        _fossilPending -= give;
        mats = {MaterialKind.fossil: give};
      }
    }
    _killSeconds = 0;
    // 확률·수량 분배는 core 의 한 함수가 정한다 — 서버 정산과 같아야 한다.
    final drop = materialDrop(_config, stats.materialFind);
    if (_rng.nextDouble() < drop.chance) {
      final kind = _regularMaterials[_rng.nextInt(_regularMaterials.length)];
      mats ??= {};
      // 수량도 깊이에 따라 자란다 — 골드만 지수로 커지면 재료는 중반에
      // 쌓이기만 하고(골드 병목) 후반엔 반대로 재료가 병목이 된다.
      final amount =
          (1 + _rng.nextInt(2)) *
          materialAmountMult(
            _config,
            depth,
            tier: ref.read(saveControllerProvider).requireValue.difficultyTier,
            abyssFloor: activeAbyssFloor(
              ref.read(saveControllerProvider).requireValue,
            ),
          ) *
          drop.amountMult;
      mats[kind] = math.max(1, amount.round());
    }
    // 등급 필터에 걸린 곤충 → 재료 환산(§2.1). 젤리가 아니라 일반 재료다 —
    // 자동으로 굴러가는 통로에 프리미엄 재화를 흘리면 IAP 가 무의미해진다.
    final petCfg = _data.petConfig;
    if (released != null && petCfg != null) {
      // 분해 기술(연구) → 스킨 계열 편의 보너스(§2.6 — 재료만).
      final salvageFx = _data.researchFxOf(save);
      final give =
          _data.iapConfig?.skinnedReleaseMaterial(
            petCfg.releaseMaterial(released, research: salvageFx),
            save.ownedSkins,
            releasedSpeciesId ?? '',
          ) ??
          petCfg.releaseMaterial(released, research: salvageFx);
      if (give > 0) {
        final kind = _regularMaterials[_rng.nextInt(_regularMaterials.length)];
        mats ??= {};
        mats[kind] = (mats[kind] ?? 0) + give;
      }
    }

    // 엘리트는 보상도 크다 — 단단하기만 하면 그냥 성가신 놈이 된다.
    //
    // ⚠️ 곤충 드롭 확률에는 **안 곱한다.** 채집함 상한(§2.1)이 있어서 드롭을
    // 늘리면 칸만 빨리 차고, 곤충 수 버프는 이미 50에서 멈춘다.
    // 늘리는 건 골드·경험치·재료뿐이다.
    if (_isElite && !_isBoss) {
      unawaited(_eliteSkillShard());
      unawaited(_eliteFairyDrop());
    }
    if (_isElite) {
      final m = _config.eliteRewardMult;
      gold = (gold * m).round();
      xp = (xp * m).round();
      if (mats != null) {
        mats = {
          for (final e in mats.entries)
            e.key: math.max(1, (e.value * m).round()),
        };
      }
    }
    if (_killMaterialMult > 1) {
      mats = mats?.map(
        (k, v) => MapEntry(
          k,
          k == MaterialKind.fossil ? v : (v * _killMaterialMult).round(),
        ),
      );
    }
    _killMaterialMult = 1;

    ref
        .read(saveControllerProvider.notifier)
        .applyReward(
          gold: gold,
          xp: xp,
          bug: bug,
          materials: mats,
          mission: _isBoss ? MissionType.killBosses : MissionType.killMonsters,
          idle: true, // 표시용 힌트(현재 로직에서 분기 없음)
          rarePity: pity,
          zoneKill: !_isBoss, // 사냥터 보스 도전 게이지
        );

    // 재화 드롭 연출: 처치 지점에서 코인/재료가 튀어나와 캐릭터로 빨려 들어간다.
    _spawnPickups(hasMaterial: mats != null, hasBug: bug != null);

    // 코인이 캐릭터에 도착할 즈음(≈0.42s 뒤) +골드 / +경험치 숫자가 캐릭터 쪽에서 떠오름.
    _pops.add(
      _Pop(
        '+${formatCompact(gold)} ${AppLocalizations.of(context).curGold}',
        (_rng.nextDouble() - 0.5) * 0.2,
        _honey,
        17,
        baseX: -0.55,
        baseY: 0.35,
        delay: 0.42,
      ),
    );
    if (xp > 0) {
      _pops.add(
        _Pop(
          '+${formatCompact(xp)} ${AppLocalizations.of(context).offlineXpLabel}',
          (_rng.nextDouble() - 0.5) * 0.2,
          const Color(0xFF66D9FF),
          15,
          baseX: -0.35,
          baseY: 0.5,
          delay: 0.52,
        ),
      );
    }
    // 곤충 포획 시 캐릭터에 획득 표시.
    if (bug != null) {
      _pops.add(
        _Pop(
          '🐛 +1',
          (_rng.nextDouble() - 0.5) * 0.15,
          const Color(0xFFB9F6CA),
          17,
          baseX: -0.45,
          baseY: 0.2,
          delay: 0.62,
        ),
      );
    }

    // 적이 쓰러지는 연출(죽음 애니) 후 다음으로.
    _dying = true;
    _dyingT = _deathDuration;
  }

  /// 처치 지점(몬스터 발밑)에서 아래로 떨어졌다가 캐릭터 발밑으로 끌려가는 재화 생성.
  void _spawnPickups({required bool hasMaterial, required bool hasBug}) {
    for (var i = 0; i < 5; i++) {
      _pickups.add(
        _Pickup(
          '🪙',
          _honey,
          (_rng.nextDouble() - 0.5) * 46,
          8 + _rng.nextDouble() * 26, // 몬스터 아래로 흩어짐
          0.42 + _rng.nextDouble() * 0.18,
        ),
      );
    }
    if (hasMaterial) {
      _pickups.add(
        _Pickup(
          '💠',
          const Color(0xFF4FC3F7),
          (_rng.nextDouble() - 0.5) * 30,
          14,
          0.55,
        ),
      );
    }
    if (hasBug) {
      _pickups.add(_Pickup('🐛', Colors.white, 0, 6, 0.62));
    }
    if (_pickups.length > 60) {
      _pickups.removeRange(0, _pickups.length - 60);
    }
  }

  void _advanceAfterDeath() {
    _dying = false;
    // ⚠️ **죽으면서 문다.** 한 대도 못 문 채 죽었으면 그 한 대를 여기서 준다.
    // 전력이 커지면 몬스터가 첫 물기(0.3초) 전에 죽어 **한 대도 안 맞는**
    // 구간이 생긴다 — 스테이지 600 실측에서 한 마리가 0.0초였다(2026-09-14).
    // 그러면 위협도를 아무리 올려도 화면에서는 아무 일도 안 일어난다.
    // 이 한 대가 "마리당 한 대"를 처치 속도와 무관하게 보장한다.
    if (!_isBoss && _firstBiteT > 0) {
      _firstBiteT = -1;
      _biteNow();
    }
    // 처치 회복은 데이터에서 온다(§6). 서식지 20마리 × 30% 였던 시절엔
    // 스테이지마다 최대체력의 600% 를 회복해 **피가 절대 안 닳았다**.
    // 잃은 체력 비례 몫은 `killHealAmount` 한 곳(앱·시뮬 공용)에서 계산한다.
    _healTeamOnKill(boss: _isBoss);
    if (_config.zoneMode) {
      if (_isBoss) {
        // 보스를 깼다 → 다음 사냥터. 마지막(최종 보스)이면 회차 전환 안내.
        _bossChallenge = false;
        // 잡았으면(직접·자동) 자동 연패 기록을 비운다 — 다음 사냥터에서 다시 자동으로 도전한다.
        _autoFails.recordWin();
        _bossByAuto = false;
        // 심연 층 보스 → 다음 층(사냥터·스테이지는 그대로, 층만 오른다).
        if (ref.read(saveControllerProvider).requireValue.inAbyss) {
          _habitatIndex = 0;
          unawaited(_clearAbyssFloor());
          _spawn();
          _walking = true;
          _walkT = 0;
          return;
        }
        final zone = _config.zoneOf(_stage);
        if (_config.isFinalZone(zone)) {
          _habitatIndex = 0;
          // 최종 보스는 사냥터를 옮기지 않지만 도감 수집은 남긴다.
          // ⚠️ 도감 기록이 **끝난 뒤** 클리어 보상을 판정한다 — 마지막 사냥터 클리어는
          // 최종 보스 도감으로 본다(`chapterClearedAt`). 동시에 돌리면 보상이 빠진다.
          // ⚠️ 다음 난이도 안내(= 자동으로 다음 난이도로 넘김)는 그 판정까지 **끝난 뒤에** 띄운다
          // (2026-10-05). 먼저 넘어가면 옛 스테이지(1001)가 새 난이도 세이브에 써져 새 난이도
          // 사냥터 1~10 이 통째로 깬 것이 됐다(클리어 골드·보스 도감까지). 스테이지·난이도는
          // 잡은 순간 값으로 묶는다 — 콜백이 돌 때의 `_stage` 는 이미 새 난이도일 수 있다.
          final stage = _stage;
          final tier = ref
              .read(saveControllerProvider)
              .requireValue
              .difficultyTier;
          unawaited(
            _advanceZoneWithShards()
                .then((_) => _afterBossAdvance(stage, tier: tier))
                .whenComplete(() {
                  if (mounted) setState(() => _tierClearPending = true);
                }),
          );
          _spawn();
          return;
        }
        final next = _config.zoneStartStage(zone + 1);
        unawaited(_advancing = _advanceZoneWithShards());
        _stage = next;
        _stageMax = math.max(_stageMax, _stage);
        _habitatIndex = 0;
        _afterBossAdvance(_stage); // 최고기록 갱신 + 챕터(사냥터) 클리어 보상
      } else {
        // 순서표는 20마리 주기로 돌린다 — 무한 사냥이라 인덱스는 감는다.
        _habitatIndex = (_habitatIndex + 1) % _config.habitatsPerStage;
      }
      _spawn();
      _walking = true;
      _walkT = 0;
      return;
    }
    if (_isBoss) {
      // 캠페인 끝(로드맵 마지막 스테이지)에 닿으면 **더 나아가지 않는다**.
      // 예전에는 상한이 없어 1708 같은 값까지 흘러갔고, 그 구간은 저항이
      // 없어 의미가 없으며 골드가 int64 를 넘겨 음수가 됐다
      // (docs/design_difficulty_loop.md). 여기서 멈추고 회차 전환을 제안한다.
      final last = _data.roadmapConfig?.finalStage ?? 0;
      if (last > 0 && _stage >= last) {
        _habitatIndex = 0;
        _tierClearPending = true; // 화면이 다음 빌드에서 안내를 띄운다
        _spawn();
        return;
      }
      _stage++;
      _stageMax = math.max(_stageMax, _stage);
      _habitatIndex = 0;
      _afterBossAdvance(_stage); // 최고기록 갱신 + 챕터 클리어 보상
    } else {
      _habitatIndex++;
    }
    // 다음 몬스터를 즉시 스폰해 걷는 동안 이전 몬스터가 다시 보이지 않게 함.
    _spawn();
    _walking = true;
    _walkT = 0;
  }

  void _beginDefeat() {
    // 탈피(스킬 패시브) — 쿨타임이 돌았으면 쓰러지는 대신 그 자리에서 일어난다.
    // 곤충은 건드리지 않는다(캐릭터의 스킬이다).
    final save = ref.read(saveControllerProvider).value;
    final skills = _data.skillConfig;
    final revive = (save == null || skills == null)
        ? null
        : skillRevive(
            skills,
            levels: save.skillLevels,
            equipped: _battleSave(save).equippedSkills,
            tune: _tuneOf(save),
          );
    final now = _clock.now();
    if (revive != null &&
        (_reviveReadyAt == null || !now.isBefore(_reviveReadyAt!))) {
      _reviveReadyAt = now.add(revive.cooldown * _skillCdMult);
      _playerHp = _playerHpMax * revive.hpFraction;
      _reviveGuardT = revive.guard;
      _enemyAtkAcc = 0;
      _playerHitFlash = 0;
      // 탈피는 패시브라 _castSkill 을 안 지난다 — 효과는 여기서 띄운다.
      // 쓰러질 뻔한 순간이라 무엇이 살렸는지 보여야 한다.
      _fxId = 'molting';
      _fxT = 0;
      if (mounted) {
        showCenterToast(context, AppLocalizations.of(context).skillReviveToast);
      }
      return;
    }
    // 심연 층 보스에게 넣은 피해를 남긴다 — 주간 순위의 동률 판정(같은 층이면 더 깎은 쪽이 위).
    _recordAbyssBossDamage();
    // 보스에게 남은 체력 — 실패 안내에 싣는다(얼마나 모자랐는지 보여야 다음 판단을 한다).
    _bossLeftPct = _isBoss && _bossChallenge ? _bossHpLeftPct() : null;
    // 즉시 넘어가지 않고 다친/죽는 연출을 보여준 뒤 후퇴.
    _defeated = true;
    _defeatT = _defeatDuration;
    _retreatFlash = _defeatDuration;
  }

  void _resumeAfterDefeat() {
    _defeated = false;
    _retreatFlash = 0;
    if (_config.zoneMode) {
      // **쓰러지면 사냥터 게이지가 비워진다**(사장님 확정 2026-09-18).
      // 예전엔 벌칙이 없어 게이지를 그대로 들고 바로 재도전할 수 있었다.
      // ⚠️ 헌법 §2.4 의 "실패 벌칙 없음"이 이 지시로 바뀌었다 — 보스는 겨우
      // 잡히는 체력이라 실패가 잦고, 그때마다 100마리를 다시 채워야 한다.
      // 진행이 눈에 띄게 느려지면 여기부터 되돌린다.
      if (_bossChallenge) {
        unawaited(ref.read(saveControllerProvider.notifier).resetZoneKills());
        _bossChallenge = false;
        final paused = _endBossChallengeLost();
        if (mounted) {
          final l = AppLocalizations.of(context);
          final lost = _bossLostText(l, _bossLeftPct, paused);
          // 무엇을 올릴지 짚어 준다(강화 패널의 "추천"과 같은 줄, 2026-11-10).
          final rec = _fx?.best;
          showCenterToast(
            context,
            rec == null
                ? lost
                : '$lost\n${l.bossLostRecommend(_statLabel(l, rec))}',
          );
        }
        _bossLeftPct = null;
      } else {
        // **일반 몬스터에게 쓰러지면 한 칸 아래로**(2026-10-05 사장님 확정, zone_fall.dart) —
        // 그 사냥터를 버틸 힘이 없다는 뜻이다. 보스 도전이 열린 채로 도착해서, 아래 보스만 다시
        // 잡으면 돌아온다. 로드맵·랭킹도 그 칸까지로 내려간다.
        final before = ref.read(saveControllerProvider).requireValue;
        final after = ref
            .read(saveControllerProvider.notifier)
            .fallAfterDefeat();
        // 쉬움 사냥터 1 은 내려갈 곳이 없어 게이지만 비운다 — 움직이지 않았으니 안내도 없다.
        final moved =
            after != null &&
            (after.stageNumber != before.stageNumber ||
                after.difficultyTier != before.difficultyTier ||
                after.inAbyss != before.inAbyss ||
                after.abyssFloor != before.abyssFloor);
        if (after != null) {
          _stage = after.stageNumber;
          if (mounted && moved) {
            final l = AppLocalizations.of(context);
            final zone = _config.zoneOf(after.stageNumber);
            final msg = before.inAbyss && after.inAbyss
                ? l.abyssFellBack(after.abyssFloor)
                : before.inAbyss
                ? l.abyssFellOut
                : l.zoneFellBack(
                    tierName(l, after.difficultyTier),
                    _config.isFinalZone(zone)
                        ? l.zoneFinalLabel
                        : l.zoneLabel(zone),
                  );
            // 무엇을 올릴지 짚어 준다(보스에게 졌을 때와 같은 추천).
            final rec = _fx?.best;
            showCenterToast(
              context,
              rec == null
                  ? msg
                  : '$msg\n${l.bossLostRecommend(_statLabel(l, rec))}',
            );
          }
          if (moved) {
            // 내려온 칸은 보스 도전이 열린 채라 자동 도전이 곧바로 다시 걸려 "잡고 → 올라가 쓰러짐"을 끝없이 되풀이했다
            // (2026-11-12 에뮬 점검 — 체력을 안 산 신규). 강화를 하나라도 더 살 때까지 이 칸의 자동 도전을 멈춘다.
            _fallPausedZone = _zoneKey(after);
            _fallPausedUpgrades = _upgradeSum(after);
          }
        }
      }
    } else {
      _stage = math.max(1, _stage - 1); // 한 스테이지 뒤로
    }
    _habitatIndex = 0;
    // 곤충도 함께 일으켜 세운다 — 캐릭터만 살아나면 부활 직후가
    // 죽기 직전보다 약해서 같은 자리에서 또 죽는다.
    _healTeamFull();
    // 이월되는 공격 게이지(§_spawn)를 여기서만 비운다 — 부활하자마자 맞고
    // 시작하면 후퇴 패널티가 두 번 붙는다.
    _enemyAtkAcc = 0;
    _spawn();
  }

  /// 난이도 진입 안내(2026-12-27) — 글로만 적혀 있던 "그대로 남는 것"을 내 숫자로 보여 준다.
  Widget _tierKeepList(AppLocalizations l, SaveGame s) {
    final research = s.researchLevels.values.fold<int>(0, (a, b) => a + b);
    final keep = [
      if (s.bugs.isNotEmpty) l.tierKeepBugs(s.bugs.length),
      if (s.equippedItems.isNotEmpty) l.tierKeepGear(s.equippedItems.length),
      if (s.dex.isNotEmpty) l.tierKeepDex(s.dex.length),
      if (s.skillLevels.isNotEmpty) l.tierKeepSkill(s.skillLevels.length),
      if (research > 0) l.tierKeepResearch(research),
      l.tierKeepRest,
    ];
    // 난이도가 높을수록 귀한 알 · 빠른 부화(2026-12-27) — 바로 아래 난이도와 비교해 보여 준다.
    final rarity = _data.petConfig?.bugRarity;
    String pct(double v) =>
        v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);
    double legend(int tier) {
      final w = rarity!.wildWeightsAt(tier);
      return w.last / w.fold(0.0, (a, b) => a + b) * 100;
    }

    final to = s.topTier;
    final more = [
      if (_data.allSpecies.any(
        (x) => x.wildFromTier > 0 && x.wildFromTier == to,
      ))
        l.tierNewBugs,
      if (rarity != null && to > 0 && rarity.wildWeightsByTier.isNotEmpty)
        l.tierMoreRarity(pct(legend(to - 1)), pct(legend(to))),
      if (rarity != null && rarity.hatchMultAt(to) < rarity.hatchMultAt(to - 1))
        l.tierMoreHatch(
          pct(((1 - rarity.hatchMultAt(to)) * 100).roundToDouble()),
        ),
    ];
    const body = TextStyle(color: Color(0xDDFFFFFF), fontSize: 13, height: 1.4);
    Widget head(String t, Color c) => Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Text(
        t,
        style: TextStyle(color: c, fontSize: 13.5, fontWeight: FontWeight.w900),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        head(l.tierKeepTitle, const Color(0xFF9BE07A)),
        for (final t in keep)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 1),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('✓ ', style: TextStyle(color: Color(0xFF9BE07A))),
                Expanded(child: Text(t, style: body)),
              ],
            ),
          ),
        if (more.isNotEmpty) ...[
          head(l.tierMoreTitle, kHoney),
          for (final t in more) Text('· $t', style: body),
        ],
        head(l.tierResetTitle, kHoney),
        Text(l.tierResetBody, style: body),
        if (_data.iapConfig case final iap?
            when iapTierBonusEndsAt(s, iap) != null &&
                iap.products.any(
                  (p) =>
                      p.type == IapType.jelly && !iapFirstBonusAvailable(s, p),
                ))
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              l.tierBonusNote(
                '${iap.tierBonusHours}',
                '${iap.tierBonusJellyPct}',
              ),
              style: body,
            ),
          ),
      ],
    );
  }

  /// 캠페인 끝(= 그 난이도의 최종 보스)을 깼을 때.
  ///
  /// 사냥터 구조(2026-09-14 사장님 지시): **깨는 즉시 다음 난이도로 넘어간다.**
  /// 예전엔 "여기 머물기"를 줬는데, 머무르면 게이지가 찬 채로 남아 최종
  /// 보스를 몇 번이고 다시 잡을 수 있었다 — "깼는데 안 끝난다"가 된다.
  /// 넘어간 **뒤에** 무엇이 이어지고 무엇이 돌아가는지 알린다(선택이 아니라 안내).
  ///
  /// ⚠️ 몬스터가 얼마나 세지는지 **수치를 쓰지 않는다**(사장님 지시
  /// 2026-08-30). 배율은 JSON 이라 언제든 바뀌는데 문구에 박아 두면 거짓이
  /// 되고, 유저는 숫자보다 체감으로 판단한다.
  Future<void> _showTierClear(AppLocalizations l, SaveGame save) async {
    // 안내는 [_tierKeepList] — 내가 가져가는 것을 숫자로 먼저 보여 준다.
    final tier = save.difficultyTier;
    final last = tier >= kTierCount - 1;
    if (!last) {
      // 이미 가 본 난이도로 다시 올라가는 것이면 초기화가 없다(2026-09-15).
      final revisit = tier + 1 <= save.topTier;
      // 먼저 넘긴다 — 안내 창을 닫는 방식(바깥 탭)과 무관하게 확정되어야 한다.
      await ref.read(saveControllerProvider.notifier).enterNextTier();
      if (!mounted) return;
      final moved = ref.read(saveControllerProvider).requireValue;
      setState(() {
        _stage = moved.stageNumber;
        _habitatIndex = 0;
        _bossChallenge = false;
        // 곤충도 함께 일으켜 세운다 — 캐릭터만 살아나면 부활 직후가
        // 죽기 직전보다 약해서 같은 자리에서 또 죽는다.
        _healTeamFull();
        _spawn();
      });
      AudioService.instance.sfxLevelUp();
      if (revisit) {
        showCenterToast(context, l.tierMoved(tierName(l, tier + 1)));
        return;
      }
      await showGameDialog<void>(
        context,
        title: l.tierClearTitle(tierName(l, tier)),
        iconWidget: dialogIcon('tier_clear'),
        content: _tierKeepList(l, moved),
        actions: [gameDialogButton(l.actionClose, popOnTap(context))],
      );
      if (!mounted) return;
      showCenterToast(context, l.tierNextTitle(tierName(l, tier + 1)));
      return;
    }
    // 극한 최종 보스 — 심연이 열렸다(2026-09-28). 예전엔 "모든 난이도 정복" 뒤 할 일이 없었다.
    if (last) {
      final goAbyss = await showGameDialog<bool>(
        context,
        title: l.abyssUnlockedTitle,
        icon: Icons.nights_stay_rounded,
        content: Text(
          l.abyssUnlockedBody,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xDDFFFFFF), height: 1.45),
        ),
        actions: [
          gameDialogButton(
            l.abyssLater,
            popOnTap(context, false),
            primary: false,
          ),
          gameDialogButton(l.abyssEnter, popOnTap(context, true)),
        ],
      );
      if (goAbyss == true && mounted) await _goAbyss();
      return;
    }
    final go = await showGameDialog<bool>(
      context,
      title: l.tierClearTitle(tierName(l, tier)),
      iconWidget: dialogIcon(
        'tier_clear',
        fallback: Icons.military_tech_rounded,
      ),
      content: Text(
        last ? l.tierAllClear : l.tierNextBody,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Color(0xDDFFFFFF), height: 1.45),
      ),
      actions: [
        if (!last)
          gameDialogButton(
            l.tierStayHere,
            popOnTap(context, false),
            primary: false,
          ),
        gameDialogButton(
          last ? l.actionClose : l.tierNextGo,
          () => Navigator.pop(context, !last),
        ),
      ],
    );
    if (go != true || !mounted) return;
    await ref.read(saveControllerProvider.notifier).enterNextTier();
    if (!mounted) return;
    setState(() {
      _stage = 1;
      _habitatIndex = 0;
      // 곤충도 함께 일으켜 세운다 — 캐릭터만 살아나면 부활 직후가
      // 죽기 직전보다 약해서 같은 자리에서 또 죽는다.
      _healTeamFull();
      _spawn();
    });
    showCenterToast(context, l.tierNextTitle(tierName(l, tier + 1)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final save = ref.watch(saveControllerProvider).requireValue;
    // 다른 기기에서 더 진행한 세이브를 채택했을 때만 따라잡는다.
    // **로컬 최고치(_stageMax) 기준** — 실패 후퇴(_stage↓)는 방해하지 않는다.
    if (save.stageNumber > _stageMax) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && save.stageNumber > _stageMax) {
          _applyStageJump(save.stageNumber);
        }
      });
    }
    // 운영자가 닉네임 변경을 요구했다 → **닫을 수 없는 창**을 띄운다.
    // 화면에서 가리는 것(maskNickname)만으로는 본인이 계속 쓰므로,
    // 본인에게 직접 바꾸게 해야 실제로 사라진다(2026-09-02).
    if (save.renameRequired && !_renamePrompted) {
      _renamePrompted = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _showForcedRename(l));
    }
    // 캠페인 끝을 깼다 → 다음 회차 안내(한 번만).
    if (_tierClearPending) {
      _tierClearPending = false;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _showTierClear(l, save),
      );
    }
    return Column(
      children: [
        SafeArea(bottom: false, child: _topSection(l, save)),
        // 스테이지 배너는 이제 사냥 화면 위 오버레이로 → 사냥 화면이 더 넓어짐.
        Expanded(flex: 54, child: _combatViewport(l)),
        Expanded(
          flex: 46,
          child: KeyedSubtree(
            key: TourKeys.upgrades,
            child: _upgradePanel(l, save),
          ),
        ),
      ],
    );
  }

  Widget _combatViewport(AppLocalizations l) {
    final hpFrac = (_hp / _hpMax).clamp(0.0, 1.0);
    final pHpFrac = (_playerHp / _playerHpMax).clamp(0.0, 1.0);
    final shake = _hitFlash * math.sin(_hitFlash * 40) * 3;
    // 걷는 동안 새 적이 오른쪽에서 슬라이드해 들어옴.
    final walkSlide = _walking
        ? (1 - (_walkT / math.max(0.01, _config.walkSeconds)).clamp(0.0, 1.0)) *
              320
        : 0.0;
    final shakeOffset = Offset(
      math.sin(_screenShake * 90) * _screenShake * 4,
      math.cos(_screenShake * 70) * _screenShake * 3.5,
    );

    final region = _config.regionForStage(_stage);
    final regionId = region.id;
    final deathP = _dying
        ? (1 - _dyingT / _deathDuration).clamp(0.0, 1.0)
        : 0.0;

    // 캐릭터 상태/프레임
    String cState;
    int cFrame;
    if (_defeated) {
      cState = 'death';
      cFrame = _defeatT > _defeatDuration * 0.5 ? 1 : 2;
    } else if (_attackPulse > 0.12) {
      cState = 'attack';
      cFrame = _attackPulse > 0.6 ? 1 : 2;
    } else {
      cState = 'idle';
      cFrame = 1;
    }
    final charOpacity = _defeated
        ? (0.12 + 0.88 * (_defeatT / _defeatDuration)).clamp(0.12, 1.0)
        : 1.0;
    final cPaths = [
      'assets/images/character/${cState}_$cFrame.webp',
      'assets/images/character/$cState.webp',
      'assets/images/character/idle.webp',
    ];

    // 적 상태/프레임 (보스는 공격/죽음 애니, 서식지는 idle/죽음)
    String eState;
    int eFrame;
    if (_dying) {
      eState = 'death';
      eFrame = deathP < 0.5 ? 1 : 2;
    } else if (_enemyLunge > 0) {
      eState = 'attack';
      eFrame = _enemyLunge > 0.5 ? 1 : 2;
    } else if (!_isBoss && _hitFlash > 0.35) {
      // 맞는 순간 **움찔하는 자세**. 지금까지는 눌리는 변형(_EnemyArt)과 흰
      // 섬광만 있어서, 정물일 땐 그럴듯했지만 생물이 되면 "때렸는데 가만히
      // 있다"로 읽힌다.
      //
      // 그림이 없으면 조용히 기본 그림으로 내려가므로(gameImageChain) 넣지
      // 않은 종도 지금과 똑같이 나온다.
      // 보스는 시트에 이 자세가 없다 — 넣으면 매 타격마다 기본 그림으로
      // 떨어져 오히려 깜빡인다.
      eState = 'hurt';
      eFrame = 1;
    } else {
      eState = 'idle';
      eFrame = 1;
    }
    // 사냥터 구조: 보스는 난이도·사냥터마다 다른 종(e01 … x_final).
    // 그림이 아직 없는 마리는 지역 보스 그림으로 떨어진다.
    final bossArt = _config.zoneMode
        ? _config.bossArtId(
            ref.read(saveControllerProvider).requireValue.difficultyTier,
            _config.zoneOf(_stage),
          )
        : null;
    final ePaths = _isBoss
        ? [
            if (bossArt != null)
              'assets/images/bosses/${bossArt}_${eState}_$eFrame.webp',
            if (bossArt != null) 'assets/images/bosses/$bossArt.webp',
            'assets/images/bosses/${regionId}_${eState}_$eFrame.webp',
            'assets/images/bosses/$regionId.webp',
          ]
        : [
            'assets/images/habitats/${_monsterId}_${eState}_$eFrame.webp',
            'assets/images/habitats/$_monsterId.webp',
          ];
    // 종류마다 크기가 다르다(`monsters[].scale`) — 그림이 같아도 실루엣이
    // 갈리면 다른 놈으로 읽힌다. 엘리트는 그 위에 한 번 더 키운다.
    final mon = _config.monsters[_monsterId];
    final sizeMul = (mon?.scale ?? 1.0) * (_isElite ? _config.eliteScale : 1.0);
    // 요정 효과를 몬스터 정중앙에 맞추려고 그리는 크기를 기억한다.
    _enemyDrawSize = _isBoss ? 172 : 84 * sizeMul;
    final rawEnemy = gameImageChain(
      ePaths,
      size: _isBoss ? 172 : 84 * sizeMul,
      byHeight: true,
      fallback: _isBoss
          ? const Text('🪲', style: TextStyle(fontSize: 72))
          : Text(
              mon?.glyph ?? habitatGlyph(_kind),
              style: TextStyle(fontSize: 52 * sizeMul),
            ),
    );
    // 보스는 캐릭터(좌측)를 바라보도록 좌우 반전(지역별 bossFlip).
    // ⚠️ bossFlip 은 **옛 지역 보스 그림** 기준이다. 사냥터 보스 44마리(e01…)는
    // 전부 왼쪽을 보게 그렸으므로(docs/art_prompts_bosses.md) 뒤집지 않는다 —
    // 뒤집으면 계곡·밤산 지역 사냥터에서 보스가 등을 돌렸다(2026-09-15).
    final enemyBase =
        _isBoss && bossArt == null && _config.regionForStage(_stage).bossFlip
        ? Transform.scale(
            scaleX: -1,
            alignment: Alignment.center,
            child: rawEnemy,
          )
        : rawEnemy;
    final Widget enemyWidget = _dying
        ? Opacity(
            opacity: (1 - deathP).clamp(0.0, 1.0),
            child: Transform.rotate(
              angle: deathP * 1.3,
              alignment: Alignment.bottomCenter,
              child: Transform.translate(
                offset: Offset(0, deathP * 18),
                child: enemyBase,
              ),
            ),
          )
        : _EnemyArt(
            art: enemyBase,
            hitFlash: _hitFlash,
            flashOpacity: _isBoss ? 0.3 : 0.85,
          );

    // 공격 스킬 효과를 몬스터 위에 겹친다.
    //
    // ⚠️ `Positioned.fill` + `OverflowBox` 인 이유: 몬스터 그림은 종마다
    // 크기가 달라 미리 계산할 수 없다. `Positioned` 로 두어야 Stack 크기가
    // 효과에 끌려가지 않고(= 몬스터가 들썩이지 않고), `OverflowBox` 로
    // 풀어 줘야 작은 몬스터 위에서도 효과가 제 크기로 나온다.
    final Widget enemyWithFx = _fxEnemyId == null
        ? enemyWidget
        : Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              enemyWidget,
              Positioned.fill(
                child: IgnorePointer(
                  child: OverflowBox(
                    maxWidth: double.infinity,
                    maxHeight: double.infinity,
                    child: _SkillFx(
                      id: _fxEnemyId!,
                      t: _fxEnemyT,
                      tint: _fxTint(_fxEnemyId!),
                    ),
                  ),
                ),
              ),
            ],
          );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        // 손맛: 짧은 진동 + 화면 파동. 눌린 게 몸으로 느껴져야 계속 두드린다.
        AudioService.instance.hapticLight();
        setState(() {
          // 한 번에 오르는 폭은 부스트 업그레이드(boostBonus)에 비례한다.
          final stats = _stats(ref.read(saveControllerProvider).requireValue);
          _boostMult = math.min(
            _config.boostMultMax,
            _boostMult + _config.boostStepPerTap * stats.boostBonus,
          );
          _tapFlash = 1.0;
        });
      },
      child: ClipRect(
        child: Transform.translate(
          offset: shakeOffset,
          child: Stack(
            children: [
              // 화면 흔들림 시 가장자리 틈이 보이지 않게 배경을 크게(오버스캔) 깐다.
              Positioned(
                left: -24,
                top: -24,
                right: -24,
                bottom: -24,
                child: SceneBackground(
                  assetPath:
                      'assets/images/regions/${_config.regionForStage(_stage).id}.webp',
                ),
              ),
              // 상단 중앙 오버레이: 스테이지 배너
              // 왼쪽 미션 칸(8+120)과 오른쪽 출석부·축제 버튼 **사이**에만 — 가운데 정렬이면 미션 칸이 알약을 덮었다.
              Positioned(top: 8, left: 131, right: 94, child: _stageOverlay(l)),
              // 출석부(2026-11-24 사장님) — 버프 줄 위, 시즌 중에만.
              Positioned(
                right: 0,
                top: 0,
                child: Row(
                  children: [
                    // 숲 축제(2026-12-27) — 열려 있을 때만(왼쪽 미션 칸에 더 쌓으면 캐릭터를 덮는다).
                    if (festivalNow(_data, _clock.now()) != null)
                      _sceneBtn(
                        label: l.festivalTitle,
                        ready: festivalReady(
                          _data,
                          ref.watch(saveControllerProvider).requireValue,
                          _clock.now(),
                        ),
                        // 등불 몸통이 그림 아래쪽에 있어 옆 출석부보다 낮아 보인다 — 그만큼 올린다.
                        icon: Transform.translate(
                          offset: const Offset(0, -3),
                          child: gameIcon(
                            'festival',
                            size: 28,
                            fallback: Icons.celebration_rounded,
                          ),
                        ),
                        onTap: () => showFestivalSheet(context),
                      ),
                    _attendanceBtn(
                      l,
                      ref.watch(saveControllerProvider).requireValue,
                    ),
                  ],
                ),
              ),
              // 버프 — **사냥 화면 오른쪽에 세로 한 줄**(사장님 지시 2026-09-01).
              // HUD 안에 두면 닉네임·전투력·재화와 가로 폭을 다투고, 아래 한 줄로
              // 빼면 사냥 화면이 그만큼 낮아진다. 여기는 원래 비어 있는 자리다.
              Positioned(
                right: 4,
                top: 44,
                child: KeyedSubtree(
                  key: TourKeys.buffs,
                  child: _buffColumn(
                    l,
                    ref.watch(saveControllerProvider).requireValue,
                  ),
                ),
              ),
              Align(
                alignment: const Alignment(0.45, 1.0),
                child: Padding(
                  // 아래 여백 = 스킬 바 높이(약 50) + 숨 쉴 틈. 스킬 바가
                  // 씬 위에 얹히므로 몬스터·캐릭터가 그 아래로 내려가면
                  // 가려진다(사장님 지시 2026-09-20 — 가리는 게 없게).
                  padding: const EdgeInsets.only(bottom: _kSkillBarRoom),
                  child: Transform.translate(
                    offset: Offset(shake - _enemyLunge * 24 + walkSlide, 0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      // 아래(몬스터)부터 그린다 — 이름·체력바가 몬스터 위에 겹쳐도 보이게.
                      verticalDirection: VerticalDirection.up,
                      children: [
                        enemyWithFx,
                        const SizedBox(height: 4),
                        // 큰 몬스터(정예)는 이름·체력바를 머리 쪽으로 내린다 — 위의 보스 도전 버튼을 덮었다.
                        Transform.translate(
                          offset: Offset(
                            0,
                            _isBoss
                                ? 0
                                : math.max(0, _enemyDrawSize - _kEnemyHeadRoom),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // 몬스터 이름 — **이름이 있어야 몬스터로 읽힌다.**
                              // 정물(나무 덩어리)을 생물로 바꾸면서, 화면에도
                              // "무엇과 싸우는지"가 있어야 한다(2026-09-09).
                              // 보스는 자기 이름표가 따로 있으므로 일반 몬스터만.
                              if (!_isBoss && mon != null)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 2),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // 정예 이름표 — 이름과 같은 줄(따로 두면 보스 도전 버튼까지 올라갔다).
                                      if (_isElite)
                                        Container(
                                          margin: const EdgeInsets.only(
                                            right: 4,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 1,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xCC7E57C2),
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: Text(
                                            l.eliteLabel,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w900,
                                              fontSize: 10,
                                            ),
                                          ),
                                        ),
                                      Text(
                                        mon.name.resolve(l.localeName),
                                        style: const TextStyle(
                                          color: Color(0xE6FFFFFF),
                                          fontWeight: FontWeight.w800,
                                          fontSize: 10.5,
                                          shadows: [
                                            Shadow(
                                              color: Colors.black,
                                              blurRadius: 3,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              if (_isBoss)
                                Container(
                                  margin: const EdgeInsets.only(bottom: 2),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xCCE8503A),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    l.bossLabel,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              // 관문(월드 보스) 앞 장비 안내 — **벽을 만들지 않는다.**
                              // 왜 막히는지, 무엇을 모으면 되는지를 말할 뿐이다.
                              // 상한을 낮춰 벽을 만드는 건 실측상 장비로 못 뚫었다
                              // (2026-09-09, x3 을 줘도 801→820). 장비가 후반을 끄는
                              // 자리는 관문이고, 그걸 유저가 알아야 모을 이유가 생긴다.
                              if (_isBoss && _isWorldGate) ..._gateGearHint(l),
                              _Bar(
                                fraction: hpFrac,
                                wide: _isBoss,
                                colors: const [
                                  Color(0xFFFF7043),
                                  Color(0xFFE53935),
                                ],
                                // 숫자는 **보스에만** 남긴다.
                                //
                                // 적응형 체력(§7)이 들어가 같은 스테이지라도 사람마다
                                // 체력이 다르다 — 숫자를 보여주면 "쟤 몬스터는 왜 약해"가
                                // 되고 설명할 방법이 없다. 게다가 방치형에서 절대값은
                                // 정보 가치가 거의 없다(남은 비율만 알면 된다).
                                // 보스는 "얼마나 남았나"가 실제로 궁금한 유일한 지점이라
                                // 남긴다.
                                label: _isBoss
                                    ? '${formatCompact(_hp.clamp(0, _hpMax))} / ${formatCompact(_hpMax)}'
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // 장착 펫: 캐릭터 뒤를 따라다니는 작은 동행
              _petFollowers(),

              // 동행 요정: 캐릭터 **뒤쪽 어깨 위**에서 보조(2026-10-01 사장님 — 앞이 아니라 뒤).
              // 캐릭터보다 먼저 그려서 캐릭터 뒤에 겹친다.
              _fairyCompanion(1),
              _fairyCompanion(),

              // 캐릭터 + 플레이어 HP바 (하단=발 기준 정렬)
              Align(
                alignment: const Alignment(-0.55, 1.0),
                child: Padding(
                  // 몬스터와 **같은 값** — 다르면 지면선이 어긋난다.
                  padding: const EdgeInsets.only(bottom: _kSkillBarRoom),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _Bar(
                        fraction: pHpFrac,
                        wide: false,
                        // 캐릭터 몸 폭(92)보다 좁게 — 뒤쪽 위의 요정을 가리지 않는다.
                        width: _kCharHpBarWidth,
                        colors: const [Color(0xFF81C784), Color(0xFF43A047)],
                        // 내 체력도 숫자를 뺀다 — 위험한지 아닌지는 게이지가
                        // 더 빨리 읽힌다(전투 중에 자릿수를 읽지 않는다).
                        label: null,
                      ),
                      const SizedBox(height: 4),
                      Transform.translate(
                        offset: Offset(
                          _attackPulse * 24 +
                              _playerHitFlash *
                                  math.sin(_playerHitFlash * 40) *
                                  4,
                          _walking ? math.sin(_bgOffset * 0.4) * 2 : 0,
                        ),
                        child: Transform.rotate(
                          angle: _attackPulse * 0.22,
                          alignment: Alignment.bottomCenter,
                          child: Opacity(
                            opacity: charOpacity,
                            // 스킬 효과는 **캐릭터를 감싼다** — 그림 가운데가
                            // 비어 있게 그려졌다(프롬프트 조건). 캐릭터보다
                            // 크게 잡아야 고리가 바깥으로 돈다.
                            child: Stack(
                              alignment: Alignment.center,
                              clipBehavior: Clip.none,
                              children: [
                                gameImageChain(
                                  cPaths,
                                  size: _kCharSize,
                                  fallback: const Text(
                                    '🧑‍🌾',
                                    style: TextStyle(fontSize: 50),
                                  ),
                                ),
                                // ⚠️ **left·top·width·height 를 반드시 준다.**
                                // 값이 하나도 없는 `Positioned` 는 Flutter 가
                                // non-positioned 로 취급해 Stack 크기 계산에
                                // 넣는다(`RenderStack` 의 `isPositioned`).
                                // 효과(150)가 캐릭터(92)보다 커서 Column 이
                                // 그만큼 높아지고, **발 기준(bottom) 정렬**이라
                                // 스킬을 쓸 때마다 캐릭터가 위로 솟았다가
                                // 내려왔다(실기 지적 2026-09-20).
                                if (_fxId case final fx?)
                                  Positioned(
                                    left: (_kCharSize - _kFxSize) / 2,
                                    top: (_kCharSize - _kFxSize) / 2,
                                    width: _kFxSize,
                                    height: _kFxSize,
                                    child: IgnorePointer(
                                      child: _SkillFx(
                                        id: fx,
                                        t: _fxT,
                                        faint: _fxFaint,
                                        tint: _fxTint(fx),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 떠오르는 숫자 — 캐릭터·몬스터보다 앞에(골드·경험치 끝이 캐릭터에 가렸다).
              // 타격 숫자는 몬스터 왼쪽 어깨에서 떠서 이름표·체력바를 덮지 않는다(실기 지적 2026-09-18).
              for (final p in _pops)
                Align(
                  alignment: Alignment(p.baseX + p.dx, p.baseY - p.age * 0.5),
                  child: Opacity(
                    opacity: (1 - p.age).clamp(0.0, 1.0),
                    child: Text(
                      p.text,
                      style: TextStyle(
                        color: p.color,
                        fontWeight: FontWeight.w900,
                        fontSize: p.size,
                        shadows: const [
                          Shadow(color: Colors.black87, blurRadius: 4),
                        ],
                      ),
                    ),
                  ),
                ),

              // 좌측 오버레이: 퀘스트 진행 + 재화 목록 (레퍼런스 차용)
              // 캐릭터 **다음에** 그린다 — 화면이 낮은 폰에서 체력바가 글자를 가렸다(2026-12-27 실기).
              Positioned(
                left: 8,
                top: 8,
                child: _questAndResources(
                  l,
                  ref.watch(saveControllerProvider).requireValue,
                ),
              ),

              // 요정 스킬 효과(공격형 = 몬스터, 회복·방어 = 캐릭터) · 타격에 보태는 빛 알갱이
              _fairyFxLayer(),
              _fairyMoteLayer(),
              _fairySayLayer(),

              // 임팩트 스파크 + 파편
              Positioned.fill(
                child: IgnorePointer(
                  child: LayoutBuilder(
                    builder: (context, c) {
                      final ex = c.maxWidth * 0.72;
                      final ey = c.maxHeight * 0.6;
                      // 픽업: 몬스터 발밑 → 캐릭터 발밑(화면 하단)으로.
                      final pex = c.maxWidth * 0.7;
                      final pey = c.maxHeight * 0.82;
                      final pcx = c.maxWidth * 0.22;
                      final pcy = c.maxHeight * 0.9;
                      return Stack(
                        children: [
                          for (final pk in _pickups)
                            _buildPickup(pk, pex, pey, pcx, pcy),
                          for (final pt in _particles)
                            Positioned(
                              left: ex + pt.x,
                              top: ey + pt.y,
                              child: Opacity(
                                opacity: (1 - pt.age / 0.5).clamp(0.0, 1.0),
                                child: Container(
                                  width: 5,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    color: pt.color,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                            ),
                          for (final im in _impacts)
                            Positioned(
                              left: ex - (im.crit ? 45 : 35),
                              top: ey - (im.crit ? 45 : 35),
                              child: SizedBox(
                                width: im.crit ? 90 : 70,
                                height: im.crit ? 90 : 70,
                                child: CustomPaint(
                                  painter: _ImpactPainter(
                                    im.age / 0.28,
                                    im.crit,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),

              // 타격감: 때릴 때 하얀 유리 균열, 맞을 때 빨간 유리 균열
              if (_crackPulse > 0.01)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _CrackPainter(
                        _cracks,
                        _crackPulse,
                        Colors.white,
                      ),
                    ),
                  ),
                ),
              if (_playerHitFlash > 0.01)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _CrackPainter(
                        _cracks,
                        _playerHitFlash,
                        const Color(0xFFFF5252),
                      ),
                    ),
                  ),
                ),

              if (_retreatFlash > 0)
                Center(
                  child: Opacity(
                    opacity: (_retreatFlash / 1.5).clamp(0.0, 1.0),
                    child: Text(
                      l.retreat,
                      style: const TextStyle(
                        color: Color(0xFFFF5252),
                        fontWeight: FontWeight.w900,
                        fontSize: 34,
                        shadows: [Shadow(color: Colors.black, blurRadius: 6)],
                      ),
                    ),
                  ),
                ),

              // 탭 파동 — 눌린 순간 화면 전체가 살짝 밝아졌다 사라진다.
              if (_tapFlash > 0)
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          colors: [
                            _honey.withValues(alpha: 0.18 * _tapFlash),
                            const Color(0x00000000),
                          ],
                          radius: 0.9 - 0.25 * _tapFlash,
                        ),
                      ),
                    ),
                  ),
                ),
              if (_boostMult > 1.0)
                Positioned(
                  top: 8,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: _glass(),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        gameImage(
                          'assets/images/ui/icon/boost.webp',
                          width: 16,
                          height: 16,
                          fallback: const Text(
                            '⚡',
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          'x${_boostMult.toStringAsFixed(1)}',
                          style: const TextStyle(
                            color: _honey,
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              // 부스트 유도: 주기적으로 나타났다 사라지는 손가락 탭 아이콘
              if (_boostMult <= 1.0) _buildTapHint(),
              // 홈 스킬 바(§2.8) — **전투 화면 오른쪽 아래**(사장님 지시
              // 2026-09-18). 강화 패널 위에 따로 자리를 잡으면 씬이 그만큼
              // 줄어든다. 왼쪽에 자동발동 토글(아이콘만).
              if (ref.watch(saveControllerProvider).value case final sv?)
                Positioned(right: 6, bottom: 2, child: _skillBar(l, sv)),
              // 보스전에서만 — 물러날 문.
              if (_bossChallenge && !_defeated) _fleeButton(l),
            ],
          ),
        ),
      ),
    );
  }

  // 강화 효과 미리보기 캐시 — 패널은 매 프레임 다시 그려지므로 세이브·사냥터·구매 수량이 바뀔 때만 다시 잰다.
  SaveGame? _fxSave;
  int _fxStage = -1;
  int _fxAmount = -1;
  String? _fxLocale; // 언어를 바꾸면 옛 언어 글이 남았다
  ({Map<UpgradeKind, String> text, UpgradeKind? best})? _fx;

  static const _fightUpgrades = {
    UpgradeKind.attack,
    UpgradeKind.attackSpeed,
    UpgradeKind.crit,
    UpgradeKind.critDamage,
    UpgradeKind.bossDamage,
    UpgradeKind.maxHp,
    UpgradeKind.defense,
  };

  /// 강화 효과 미리보기(2026-11-10 사장님 확정) — 이번 구매가 **지금 사냥터에서** 바꾸는 것.
  /// 능력치는 교환소와 같은 [huntStatsOf](버프 제외 — 켜고 끌 때 숫자가 흔들리지 않게)로 잰다.
  /// 추천(`best`) = 버티는 힘(맷집) × 보스에게 때리는 힘(초당)을 **다음 1레벨 골드당** 가장 많이 올리는 전투 줄.
  /// 사냥터 1 에서 떠난 유저가 강화를 15종에 고르게 찍고 있었다(무엇을 올릴지 몰랐다).
  ({Map<UpgradeKind, String> text, UpgradeKind? best}) _upgradeFx(
    AppLocalizations l,
    SaveGame save,
  ) {
    final cached = _fx;
    if (cached != null &&
        identical(save, _fxSave) &&
        _fxStage == _stage &&
        _fxAmount == _buyAmount &&
        _fxLocale == l.localeName) {
      return cached;
    }
    final now = _clock.now().toUtc();
    final guild = ref.read(guildBonusProvider);
    // 강화 갈림길 · 심연이면 이번 주 변이·축복까지(몬스터 체력·위협·내 능력치).
    final mut = _huntMods(save);
    final base = applyAbyssMutation(
      huntStatsOf(save, _data, now, guildBonus: guild),
      mut,
    );
    CharacterStats statsAt(UpgradeKind k, int lv) => applyAbyssMutation(
      huntStatsOf(
        save.copyWith(upgradeLevels: {...save.upgradeLevels, k: lv}),
        _data,
        now,
        guildBonus: guild,
      ),
      mut,
    );
    final depth = _stage - 1;
    final tier = save.difficultyTier;
    final abyss = activeAbyssFloor(save);
    final hp =
        habitatMaxHp(_config, depth, tier: tier, abyssFloor: abyss) *
        (mut?.of('monsterHp') ?? 1.0);
    final bossHp =
        bossMaxHp(_config, depth, tier: tier, abyssFloor: abyss) *
        (mut?.of('bossHp') ?? 1.0);
    final threat =
        habitatThreat(_config, depth, tier: tier, abyssFloor: abyss) *
        (mut?.threatFor(boss: false) ?? 1.0);
    int hits(CharacterStats s) =>
        (hp / math.max(1e-9, baselineHitPower(s))).ceil();
    double bossSec(CharacterStats s) =>
        bossHp /
        math.max(1e-9, baselineHitPower(s, boss: true) * s.attackSpeed);
    // 한 대 = 캐릭터 체력의 몇 % — 화면의 캐릭터 체력(_playerHpMax)을 최대 체력이 오른 비율만큼 옮긴다.
    double bite(CharacterStats s) {
      final hpNow = _playerHpMax * s.maxHp / math.max(1e-9, base.maxHp);
      if (hpNow <= 0) return 0;
      return threat *
          100 /
          (100 + s.defense) *
          _config.enemyAtkInterval /
          hpNow *
          100;
    }

    // 일반 몬스터 한 대를 몇 번 맞아도 버티나. 정수로 같으면(맷집 한 레벨) 소수 한 자리로 — 변화가 보이게.
    double surviveN(CharacterStats s) {
      final b = bite(s);
      return b <= 0 ? double.infinity : 100 / b;
    }

    (String, String) survive2(CharacterStats a, CharacterStats b) {
      final x = surviveN(a), y = surviveN(b);
      if (x.isInfinite || y.isInfinite) return ('∞', '∞');
      final fine = x.floor() == y.floor() || y < 10;
      String f(double v) => fine ? v.toStringAsFixed(1) : v.floor().toString();
      return (f(x), f(y));
    }

    double power(CharacterStats s) =>
        toughnessOf(s) * baselineHitPower(s, boss: true) * s.attackSpeed;
    String time(double sec) => sec >= 600
        ? l.upgradeFxMin('${(sec / 60).round()}')
        : l.upgradeFxSec('${sec.round()}');
    String pct(double m) {
      final v = (m - 1) * 100;
      return v.abs() >= 100 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
    }

    String? total(double a, double b, String Function(String, String) f) =>
        b <= a ? null : f(pct(a), pct(b));

    final text = <UpgradeKind, String>{};
    UpgradeKind? best;
    var bestScore = 0.0;
    final basePower = power(base);
    for (final kind in _config.upgrades.keys) {
      final spec = upgradeSpecOf(_config, save, kind);
      final level = save.upgradeLevel(kind);
      if (!spec.canBuyAt(level)) continue;
      final mk = spec.materialKind;
      final count = _upgradeRowCount(
        spec,
        level,
        save.gold,
        mk == null ? 0 : (save.materials[mk] ?? 0),
        _buyAmount,
      );
      final after = statsAt(kind, level + count);
      // 양쪽 단위를 앞쪽 값에 맞춘다("10분 → 595초" 방지) · 반올림이 같으면 소수 한 자리.
      String? boss() {
        final a = bossSec(base), b = bossSec(after);
        final from = a < 600 ? time(a) : l.upgradeFxMin('${(a / 60).round()}');
        final to = a < 600 ? time(b) : l.upgradeFxMin('${(b / 60).round()}');
        if (a < 3600 && from != to) return l.upgradeFxBoss(from, to);
        // 한 시간이 넘거나("약 10445분") 반올림이 같으면("16초 → 16초") 시간 대신 초당 피해로(2026-12-28).
        String n(double v) =>
            v < 1000 ? v.toStringAsFixed(1) : formatCompact(v);
        final x = n(bossHp / a), y = n(bossHp / b);
        return x == y ? null : l.upgradeFxBossDps(x, y);
      }

      final t = switch (kind) {
        UpgradeKind.attack || UpgradeKind.crit || UpgradeKind.critDamage =>
          hits(base) != hits(after)
              ? l.upgradeFxHits('${hits(base)}', '${hits(after)}')
              : boss(),
        UpgradeKind.attackSpeed || UpgradeKind.bossDamage => boss(),
        // 버티는 대수(늘어나는 숫자) — "한 대 6.5% → 5.2%"는 강화할수록 줄어 약해지는 것처럼 읽혔다(2026-11-12 사장님).
        UpgradeKind.maxHp || UpgradeKind.defense => switch (survive2(
          base,
          after,
        )) {
          (final x, final y) => l.upgradeFxSurvive(x, y),
        },
        // 누적 값(+A% → +B%) — 이번 구매만의 비율(+N%)을 보이면 이미 받는 몫이 클수록 숫자가 작아져
        // "올릴수록 줄어든다"로 읽혔다(2026-11-12 사장님 지적). 보스 시간·한 대처럼 오르는 쪽으로 읽히게.
        UpgradeKind.reward || UpgradeKind.bugBuff => total(
          base.rewardMultiplier,
          after.rewardMultiplier,
          l.upgradeFxGold,
        ),
        UpgradeKind.xp => total(
          base.xpMultiplier,
          after.xpMultiplier,
          l.upgradeFxXp,
        ),
        UpgradeKind.bugFind => total(
          base.bugFind,
          after.bugFind,
          l.upgradeFxBugs,
        ),
        UpgradeKind.materialFind => total(
          base.materialFind,
          after.materialFind,
          l.upgradeFxMats,
        ),
        _ => null,
      };
      if (t != null) text[kind] = t;
      if (_fightUpgrades.contains(kind) &&
          basePower > 0 &&
          _upgradeOpen(save, kind)) {
        final one = statsAt(kind, level + 1);
        final score =
            (power(one) / basePower - 1) /
            math.max(1, upgradeCost(spec, level));
        if (score > bestScore) {
          bestScore = score;
          best = kind;
        }
      }
    }
    _fxSave = save;
    _fxStage = _stage;
    _fxAmount = _buyAmount;
    _fxLocale = l.localeName;
    return _fx = (text: text, best: best);
  }

  /// 강화 구매 — 각성에 닿거나 대성공이 나면 알린다(2026-11-10).
  /// [auto] = 키스톤 자동 강화 — 1레벨씩 · 알림 없이(다른 탭 위에 뜨지 않게) · 쓰러진 뒤 자동 도전 멈춤을 풀지 않는다.
  Future<void> _buyUpgrade(
    AppLocalizations l,
    UpgradeKind kind, {
    bool auto = false,
  }) async {
    final spec = _config.upgrade(kind);
    final before = ref
        .read(saveControllerProvider)
        .requireValue
        .upgradeLevel(kind);
    final r = await ref
        .read(saveControllerProvider.notifier)
        .buyUpgrade(
          kind,
          count: auto
              ? 1
              : _buyAmount == _kBuyMax
              ? _kBuyMaxLimit
              : _buyAmount,
        );
    if (!mounted || r.levels == 0) return;
    if (auto) {
      // 손으로 산 강화만 멈춤을 푼다(2026-11-16 점검 — 자동 강화가 5초 만에 풀어 "잡고 → 올라가 쓰러짐" 반복이 되살아났다).
      final now = ref.read(saveControllerProvider).value;
      if (now != null && _fallPausedZone == _zoneKey(now)) {
        _fallPausedUpgrades = _upgradeSum(now);
      }
    }
    // 주간 요약(2026-11-12) — 기기 기록.
    unawaited(
      WeeklyStats.addUpgrade(
        levels: r.levels,
        lucky: r.lucky,
        awaken: r.awakened,
      ),
    );
    if (auto) return;
    if (r.awakened > 0) {
      final bonus =
          spec.awakenLevelsAt(before + r.levels) - spec.awakenLevelsAt(before);
      AudioService.instance.hapticLight();
      showCenterToast(
        context,
        l.upgradeAwakenToast(_statLabel(l, kind), '$bonus'),
      );
    } else if (r.lucky > 0) {
      // 꾹 누르기 중 대성공이 연달아 나면 토스트가 겹쳤다(2026-11-12 점검) — 모아서 손을 뗀 뒤 한 번에.
      _luckyRun += r.lucky;
      _luckyTimer?.cancel();
      _luckyTimer = Timer(const Duration(milliseconds: 700), () {
        if (!mounted) return;
        final n = _luckyRun;
        _luckyRun = 0;
        showCenterToast(context, l.upgradeLuckyToast('$n'));
      });
    }
  }

  int _luckyRun = 0;
  Timer? _luckyTimer;

  /// 심연 결정으로 강화 상한을 한 단계 연다(2026-11-10). 결정이 모자라면 몇 개 더 필요한지 알린다.
  Future<void> _openUpgradeCap(
    AppLocalizations l,
    UpgradeKind kind,
    int cost,
  ) async {
    final have = ref.read(saveControllerProvider).requireValue.abyssCrystals;
    if (have < cost) {
      showCenterToast(context, l.upgradeCapNeed('$have', '$cost'));
      return;
    }
    final ok = await ref
        .read(saveControllerProvider.notifier)
        .openUpgradeCap(kind);
    if (!mounted || !ok) return;
    AudioService.instance.sfxLevelUp();
    showCenterToast(
      context,
      l.upgradeCapOpened(_statLabel(l, kind), '${_config.abyss.capStep}'),
    );
  }

  Widget _blessingRow(AppLocalizations l, SaveGame save) {
    final n = pendingBlessingFloors(save, _config).length;
    final color = n > 0 ? kHoney : const Color(0xFFD1C4E9);
    return InkWell(
      onTap: () => unawaited(showAbyssBlessingDialog(context)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
        child: Row(
          children: [
            Icon(Icons.style_rounded, size: 15, color: color),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                n > 0
                    ? l.abyssBlessingPending(n)
                    : l.abyssBlessingOwned(save.abyssBlessings.length),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
            Icon(Icons.chevron_right, size: 16, color: color),
          ],
        ),
      ),
    );
  }

  /// 이 강화 줄이 보이나 — 이미 찍은 줄은 늘 보인다([bossesToUnlock]).
  bool _upgradeOpen(SaveGame save, UpgradeKind k) =>
      save.upgradeLevel(k) > 0 || bossesToUnlock(_data, save, k.key) == 0;

  Widget _upgradePanel(AppLocalizations l, SaveGame save) {
    final kinds = [
      for (final k in _config.upgrades.keys)
        if (_upgradeOpen(save, k)) k,
    ];
    final hidden = _config.upgrades.length - kinds.length;
    final fx = _upgradeFx(l, save);
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xF21C2A12), Color(0xF20B1206)],
        ),
        border: Border(top: BorderSide(color: Color(0x33FFFFFF))),
      ),
      child: Column(
        children: [
          // 채집함 만석 알림 — 구매 버튼 바로 위(씬을 가리지 않는 자리).
          _storageFullBar(l, save),
          // 심연 결정 · 각인(2026-11-10) — 심연을 연 뒤에만.
          if (save.abyssUnlocked && _config.abyss.imprintOn)
            InkWell(
              onTap: () => unawaited(showAbyssImprintDialog(context)),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                child: Row(
                  children: [
                    const Icon(
                      Icons.auto_awesome,
                      size: 15,
                      color: Color(0xFFB39DDB),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${l.abyssImprintTitle} · ${l.abyssCrystalsHave('${save.abyssCrystals}')}',
                      style: const TextStyle(
                        color: Color(0xFFD1C4E9),
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.chevron_right,
                      size: 16,
                      color: Color(0xFFB39DDB),
                    ),
                  ],
                ),
              ),
            ),
          // 심연 축복(2026-12-28) — 심연 안에서만. 창을 저절로 띄우지 않는다(창이 떠 있으면 맞지 않아 켜 두는 게 이득이 된다).
          if (save.inAbyss && _config.abyss.blessings.isNotEmpty)
            _blessingRow(l, save),
          // 수량 버튼(+1·+10·+100·최대)은 없앴다(2026-11-12 사장님) — 한 번에 1레벨씩.
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              itemCount: kinds.length + (hidden > 0 ? 1 : 0),
              itemBuilder: (context, i) {
                if (i == kinds.length) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      l.upgradeLockedMore(hidden),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0x99FFFFFF),
                        fontSize: 12,
                      ),
                    ),
                  );
                }
                final kind = kinds[i];
                final capCost = save.abyssUnlocked
                    ? upgradeCapStepCost(_config, save, kind)
                    : null;
                return _UpgradeRow(
                  kind: kind,
                  spec: upgradeSpecOf(_config, save, kind),
                  capCost: capCost,
                  crystals: save.abyssCrystals,
                  onCapBreak: capCost == null
                      ? null
                      : () => unawaited(_openUpgradeCap(l, kind, capCost)),
                  level: save.upgradeLevel(kind),
                  gold: save.gold,
                  materials: save.materials,
                  buyAmount: _buyAmount,
                  // "최대"는 넉넉한 수를 넘긴다 — `buyUpgrade` 가 골드·재료·상한에서 스스로 멈춘다
                  // (꾹 누르기로 연속 구매해도 누르는 순간의 잔액으로 다시 센다).
                  onBuy: () => unawaited(_buyUpgrade(l, kind)),
                  effect: fx.text[kind],
                  forkOpen: openUpgradeForks(save, _config, kind).isNotEmpty,
                  hasForks: _config.upgradeForks.containsKey(kind),
                  recommended: fx.best == kind,
                  isNew:
                      save.upgradeLevel(kind) == 0 &&
                      isNewUnlock(_data, save, kind.key),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
  // ─────────────────────────────────────────────────────────────
  // 상단 상태창 + 버프 스트립 (레퍼런스 레이아웃 차용)
  // ─────────────────────────────────────────────────────────────

  Widget _topSection(AppLocalizations l, SaveGame save) => Container(
    color: const Color(0xF20B1206),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _topBar(l, save),
        _weekendBar(l),
        // 게스트 안내는 채팅과 한 줄에 — 따로 한 줄이면 사냥 화면이 그만큼 줄었다.
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 0, 10, 7),
          child: Row(
            children: [
              _loginNudge(l),
              Expanded(child: _chatBar(l)),
            ],
          ),
        ),
      ],
    ),
  );

  /// 대회(왕충 선발대회) 진입 — **상단 아이콘 줄 바로 아래에 제목만**.
  ///
  /// 사장님 지시(2026-09-20). 전체 폭 배너는 한 줄을 통째로 먹어 씬이 그만큼
  /// 줄었고, "진행 중 · 참가권 N장" · "대기중 · D-8" 같은 상태 문구는 배너를
  /// 안내문처럼 읽히게 했다. 상태는 대회 화면이 첫 줄에 보여 주므로 홈에는
  /// **들어가는 문**만 남긴다.
  ///
  /// **개막 전에도 띄운다.** 서버는 기간 밖이면 `event_closed` 로 아무것도 안
  /// 주는데, 그 상태를 "없음"으로 처리하니 시작 전날까지 대회의 존재 자체가
  /// 화면에 없었다. 시작 전 예고는 **로컬 설정(`event.json`)만 보고** 판단한다.
  /// 골드·일반 재료 한 줄(상단 오른쪽). 골드 칸에 `goldHud` 키(테스트가 찾는다).
  Widget _materialRow(SaveGame save) {
    // 다섯 칸이 좌우를 **꽉 채운다**(2026-10-01 사장님). 칸마다 같은 폭, 좁으면 글자가 줄어든다.
    Widget item(Widget icon, String v, {Key? key}) => Expanded(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: 15, height: 15, child: Center(child: icon)),
            const SizedBox(width: 3),
            Text(
              v,
              key: key,
              style: const TextStyle(
                color: _onScene,
                fontWeight: FontWeight.w800,
                fontSize: 11.5,
              ),
            ),
          ],
        ),
      ),
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0x55101A0A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          item(
            goldIcon(size: 13),
            formatCompact(save.gold),
            key: const Key('goldHud'),
          ),
          // 젤리도 다른 재료와 같은 모양(2026-10-01 — 따로 알약이면 버튼처럼 보였다).
          // 젤리 칸을 누르면 상점으로(2026-10-02 — 젤리를 사러 가는 가장 짧은 길).
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () =>
                  ref.read(tabIndexProvider.notifier).set(kShopTabIndex),
              child: Row(
                children: [
                  item(
                    jellyIcon(size: 13),
                    formatCompact(save.materialCount(MaterialKind.jelly)),
                  ),
                ],
              ),
            ),
          ),
          for (final m in _regularMaterials)
            item(
              materialImage(
                m,
                size: 13,
                fallback: Icon(
                  materialIcon(m),
                  size: 12,
                  color: Colors.white70,
                ),
              ),
              formatCompact(save.materialCount(m)),
            ),
        ],
      ),
    );
  }

  /// 아이콘 줄 아래 가로 배너 = 왕중왕전(2026-11-12 사장님: 왕충 선발대회 배너는 숨기고 그 자리를 왕중왕전이 대신한다 —
  /// 선발대회 화면은 개발자 모드 "왕충 선발대회 체험"으로만 들어간다).
  Widget _kotkBanner(AppLocalizations l) => _hudBanner(
    kotkTrophyIcon(size: 18),
    l.kotkTitle,
    () => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const KotkScreen())),
  );

  /// 월드 보스 입구(2026-12-27) — 첫 성충이 생기면 보인다.
  Widget? _worldBossBanner(AppLocalizations l, SaveGame save) {
    final data = ref.watch(gameDataProvider).value;
    final battle = data?.battleConfig;
    final now = ref.read(clockProvider).now().toUtc();
    if (battle == null ||
        !battle.worldBoss.enabled ||
        worldBossAdults(save, data?.petConfig, now).isEmpty) {
      return null;
    }
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(left: 4),
        child: _hudBanner(
          worldBossIcon(size: 18),
          l.worldBossTitle,
          () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const WorldBossScreen()),
          ),
        ),
      ),
    );
  }

  /// 왕중왕전 · 월드 보스 버튼 — 아이콘 줄 폭을 **한 줄에 나눠** 쓴다(2026-12-28 사장님: 두 줄에 18px 글자라
  /// 화면을 너무 차지했다). 글자가 긴 언어는 두 줄로 접는다.
  Widget _hudBanner(Widget icon, String title, VoidCallback onTap) =>
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0x667E57C2), Color(0x333F2C63)],
            ),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: const Color(0xCC9575CD)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon,
              const SizedBox(width: 3),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 52),
                    child: Text(
                      title,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      textScaler: TextScaler.noScaling,
                      style: const TextStyle(
                        color: Color(0xFFEDE0FF),
                        fontSize: 12,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  /// 게스트(익명) 상태에서만 뜨는 로그인 유도 배너 — 눌러서 계정 시트를 연다.
  /// 로그인하지 않은 유저는 기기 변경·앱 삭제 시 진행도를 복구할 수 없으므로,
  /// 계정 창을 열지 않아도 홈에서 바로 보이도록 상단에 상시 노출한다.
  /// `_signIn` 성공 시 setState 로 리빌드되어 자동으로 사라진다.
  Widget _loginNudge(AppLocalizations l) {
    final auth = ref.read(authServiceProvider);
    if (!auth.available || auth.isSignedIn) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _showAccount(l),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: _honey.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: _honey.withValues(alpha: 0.55)),
          ),
          child: Text(
            l.loginNudge,
            maxLines: 1,
            style: const TextStyle(
              color: _honey,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _topBar(AppLocalizations l, SaveGame save) {
    final xpNeed = xpForNextLevel(save.level);
    // 장비·펫 패시브 포함(표시용) — 랭킹 전투력과 같은 함수.
    final cp = displayCombatPower(save, _data, _clock.now().toUtc()) ?? 0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 8, 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              // 캐릭터 초상화 → 탭하면 능력치/닉네임 카드
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => _showCharacterCard(l, save),
                child: _portrait(save),
              ),
              const SizedBox(width: 8),
              // 닉네임 · 전투력 · 경험치
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 닉네임 → 경험치 바 → 전투력 세 줄(2026-10-01 사장님).
                    Text(
                      save.nickname,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _onScene,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (save.xp / xpNeed).clamp(0.0, 1.0),
                        minHeight: 5,
                        backgroundColor: const Color(0x33FFFFFF),
                        valueColor: const AlwaysStoppedAnimation(
                          Color(0xFF66BB6A),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        gameIcon(
                          'combat_power',
                          size: 15,
                          fallback: Icons.local_fire_department,
                          color: _honey,
                        ),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            '${l.combatPowerLabel} ${formatCompact(cp)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _honey,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              // 공지~설정 아이콘 줄 + 그 아래 왕충 선발대회 배너(아이콘 줄 폭만큼 길게, 2026-10-01 사장님).
              IntrinsicWidth(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 첫 결제 선물(2026-11-18) — 받을 때까지만 보인다. 누르면 상점(맨 위 카드에 내용).
                        if (_data.iapConfig case final iap?
                            when iapFirstGiftAvailable(save, iap))
                          _iconBtn(
                            'first_gift',
                            Icons.redeem_rounded,
                            () => ref
                                .read(tabIndexProvider.notifier)
                                .set(kShopTabIndex),
                          ),
                        // 공지 — 안 읽은 글이 있으면 빨간 점.
                        // 못 본 소식(업데이트 내용 · 지난주 기록)이 있으면 먼저 보여 준다.
                        _iconBtn(
                          'home_notice',
                          Icons.campaign_rounded,
                          () async {
                            await ref
                                .read(homeNewsProvider.notifier)
                                .showAll(context);
                            if (!mounted) return;
                            // 열 때마다 최신 공지를 다시 받는다(플레이 중 올라온 글 반영).
                            ref.invalidate(noticesProvider);
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const NoticeScreen(),
                              ),
                            );
                          },
                          badge:
                              ref.watch(hasUnreadNoticeProvider) ||
                              ref.watch(homeNewsProvider).isNotEmpty,
                        ),
                        _iconBtn(
                          'home_rank',
                          Icons.leaderboard_rounded,
                          () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const LeaderboardScreen(),
                            ),
                          ),
                        ),
                        _iconBtn(
                          'home_mail',
                          Icons.mail_rounded,
                          () => _showMail(l),
                          // 운영 우편(점검 보상 등)도 편지함 알림에 포함한다.
                          badge:
                              _hasClaimableDaily(save) ||
                              (ref
                                      .watch(serverMailProvider)
                                      .value
                                      ?.isNotEmpty ??
                                  false),
                        ),
                        _iconBtn(
                          'home_settings',
                          Icons.settings_rounded,
                          () => _showSettings(l),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Expanded(child: _kotkBanner(l)),
                        ?_worldBossBanner(l, save),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          // 골드·젤리·재료 — 한 줄 전체(오른쪽 칸 안에 두면 폭이 모자라 잘렸다, 2026-10-01).
          const SizedBox(height: 4),
          _materialRow(save),
        ],
      ),
    );
  }

  /// 버프 5칸 — **한 줄을 통째로 쓴다**.
  ///
  /// ⚠️ 예전엔 아이콘 줄 아래(오른쪽 칸 안)에 있었다. 그러면 버프 줄 폭이
  /// 오른쪽 칸의 폭을 정하고, 그만큼 왼쪽(닉네임·전투력)이 좁아져 **둘 다
  /// 잘렸다**(2026-09-01 지적, 세 번째). 자리를 다투지 않게 아예 분리한다.
  /// 출석부 버튼 — 오늘 출석 전이면 빨간 점. 시즌 밖이면 그리지 않는다.
  Widget _attendanceBtn(AppLocalizations l, SaveGame save) {
    final iap = _data.iapConfig;
    final battle = _data.battleConfig ?? const BattleConfig();
    final now = _clock.now().toUtc();
    if (iap == null || seasonPassId(save, iap, now) == null) {
      return const SizedBox.shrink();
    }
    return _sceneBtn(
      label: l.attendanceTitle,
      ready: seasonCanCheckIn(save, iap, battle, now),
      icon: attendanceIcon(size: 28),
      onTap: () => showAttendanceSheet(context),
    );
  }

  /// 사냥 화면 오른쪽 위 그림 버튼(출석부 · 숲 축제).
  Widget _sceneBtn({
    required String label,
    required bool ready,
    required Widget icon,
    required VoidCallback onTap,
  }) => Semantics(
    button: true,
    label: label,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      // 그림은 그대로 두고 누르는 범위만 넓힌다(왼쪽·위 여백 — 바로 아래가 버프 줄).
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 6, 4, 4),
        child: RedDotBadge(
          show: ready,
          top: -2,
          right: -2,
          size: 9,
          child: Container(
            width: 36,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0x55101A0A),
              borderRadius: BorderRadius.circular(12),
            ),
            child: icon,
          ),
        ),
      ),
    ),
  );

  Widget _buffColumn(AppLocalizations l, SaveGame save) {
    final now = _clock.now().toUtc();
    final hasPass = save.buffPassActive(now);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _showBuffSheet(l),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
        decoration: BoxDecoration(
          // 사냥 배경 위에 얹히므로 옅은 판을 깐다 — 밝은 서식지에서 아이콘이
          // 배경에 묻힌다.
          color: const Color(0x55101A0A),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final k in BuffKind.values)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: _buffMini(
                  k,
                  save.buffRemaining(k, now),
                  hasPass: hasPass,
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// 상단 우측 미니 버프 아이콘 + 아래 남은시간. 탭 시 버프 시트.
  /// 버프 칸 하나의 **고정 폭**. 남은 시간 글자가 길어져도 이 폭을 넘지 않으므로
  /// 옆 칸(재화·전투력)이 밀리지 않는다 — 예전엔 자연 크기라 `43193:14` 가
  /// 뜨는 순간 HUD 전체가 어긋났다(2026-09-01 실기 지적, 두 번째).
  /// 30 = 아이콘 24 + 좌우 여백 3씩. 글자는 이 안에서 줄여 그린다.
  ///
  /// ⚠️ 이 값을 키우면 버프 5칸 x 폭만큼 오른쪽이 넓어지고, 그만큼 왼쪽
  /// (닉네임·전투력)이 좁아진다. 전투력은 말줄임으로 버티지만 결국 읽기가
  /// 나빠지므로, 넓히기 전에 실기에서 전투력 칸을 확인할 것.
  static const _buffMiniWidth = 30.0;

  Widget _buffMini(BuffKind k, Duration? remaining, {bool hasPass = false}) {
    final active = remaining != null;
    // 비활성 버프는 부드럽게 맥동하는 글로우 + "!" 로 활성화를 유도한다.
    final pulse = 0.5 + 0.5 * math.sin(_tapHint * 3.2);
    return SizedBox(
      width: _buffMiniWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                if (!active)
                  // 맥동 글로우(활성화 유도)
                  Container(
                    width: 20 + pulse * 6,
                    height: 20 + pulse * 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _honey.withValues(alpha: 0.35 + pulse * 0.4),
                          blurRadius: 6 + pulse * 6,
                          spreadRadius: 0.5 + pulse * 1.5,
                        ),
                      ],
                    ),
                  ),
                Opacity(
                  opacity: active ? 1.0 : 0.55 + pulse * 0.3,
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: _buffIconCircle(k, 20),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 10,
            // 패스 보유 중엔 시간이 아니라 **무한대**다. 남은 초를 그리면
            // 패스가 끝나가는 것처럼 보이고, 숫자도 계속 길어진다.
            //
            // ⚠️ 고정 폭 안에서 **줄여서** 그린다. 잘라내면(ellipsis) 값이
            // 틀리게 보이고, 그대로 두면 칸이 밀린다.
            child: active
                ? FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      hasPass
                          ? '∞'
                          : formatShortDuration(
                              remaining,
                              Localizations.localeOf(context).languageCode,
                            ),
                      maxLines: 1,
                      style: const TextStyle(
                        color: _honey,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }

  /// 홈 상단 채팅 바. 탭하면 전체 채팅 화면으로 들어간다.
  Widget _chatBar(AppLocalizations l) => Padding(
    padding: EdgeInsets.zero,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        // 연 순간 지금 보이는 마지막 글까지 읽은 것으로(채팅창 안에서도 새 글을 받을 때마다 갱신한다).
        final last = ref.read(chatLatestProvider).value;
        if (last != null &&
            !last.id.startsWith('echo:') &&
            !last.id.startsWith('local:')) {
          ref.read(chatSeenProvider.notifier).markSeen(last.createdAt);
        }
        Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const ChatScreen()));
      },
      // 안 읽은 남의 글이 있으면 꿀빛 테두리 + NEW, 새 글이 막 들어오면 반짝인다(2026-10-10 사장님 — 참여 유도).
      child: ChatBarFrame(
        child: Row(
          children: [
            const Icon(
              Icons.chat_bubble_outline_rounded,
              color: Color(0x99FFFFFF),
              size: 14,
            ),
            const SizedBox(width: 6),
            // 마지막 채팅을 보여준다 — "탭하면 열려요"만 있으면 들어갈 이유가
            // 없다. 대화가 오가는 게 보여야 눌러본다.
            Expanded(
              child: Consumer(
                builder: (context, r, _) {
                  final last = r.watch(chatLatestProvider).value;
                  if (last == null) {
                    return Text(
                      l.chatPlaceholder,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0x99FFFFFF),
                        fontSize: 11.5,
                      ),
                    );
                  }
                  return Text.rich(
                    TextSpan(
                      children: [
                        // 프로필 그림(2026-10-10) — 한 줄에 들어가게 작게.
                        if (!last.isAdmin)
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 4),
                              child: AvatarCircle(
                                // 내 글은 지금 고른 그림(서버가 찍은 값을 기다리지 않는다).
                                id:
                                    last.userId ==
                                        r.read(authServiceProvider).userId
                                    ? (r
                                              .read(saveControllerProvider)
                                              .value
                                              ?.avatar ??
                                          last.avatar)
                                    : last.avatar,
                                size: 16,
                              ),
                            ),
                          ),
                        // 운영자 메시지는 홈 채팅바에서도 구분된다 — 여기가
                        // 대부분의 유저가 채팅을 접하는 유일한 자리다.
                        TextSpan(
                          text: last.nickname,
                          style: TextStyle(
                            color: last.isAdmin
                                ? const Color(0xFF9FD3F5)
                                : kHoney,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        // 대회 뱃지는 한 줄에 들어가도록 **아이콘만**.
                        if (!last.isAdmin && last.badge.isNotEmpty)
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: EventBadgeChip(
                              id: last.badge,
                              size: 9,
                              compact: true,
                            ),
                          ),
                        const TextSpan(text: ' '),
                        TextSpan(
                          text: last.body,
                          style: const TextStyle(color: Color(0xE6FFFFFF)),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11.5),
                  );
                },
              ),
            ),
            const ChatNewPill(),
          ],
        ),
      ),
    ),
  );

  Widget _portrait(SaveGame save) => SizedBox(
    width: 44,
    height: 48,
    child: Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        // 프로필 그림(2026-10-10 사장님 — 고른 그림이 홈 초상화를 대신한다). 고르지 않았으면 기본 프로필.
        AvatarCircle(id: save.avatar, size: 44),
        Positioned(
          bottom: -3,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(
              color: _honey,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'Lv ${save.level}',
              style: const TextStyle(
                color: kHoneyInk,
                fontWeight: FontWeight.w900,
                fontSize: 10,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  /// [art] = `assets/images/ui/icon/<art>.webp`(2026-11-24 사장님 — 코드 글리프 대신 그림). 그림이 없을 때만 [icon].
  Widget _iconBtn(
    String art,
    IconData icon,
    VoidCallback onTap, {
    bool badge = false,
  }) => KeyedSubtree(
    key: icon == Icons.mail_rounded ? TourKeys.mail : null,
    child: _iconBtnInner(art, icon, onTap, badge: badge),
  );

  Widget _iconBtnInner(
    String art,
    IconData icon,
    VoidCallback onTap, {
    bool badge = false,
  }) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Padding(
      padding: const EdgeInsets.all(4),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          gameIcon(
            art,
            size: 23,
            fallback: icon,
            color: const Color(0xE6FFFFFF),
          ),
          if (badge)
            Positioned(
              right: -1,
              top: -1,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF5252),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF0B1206), width: 1),
                ),
              ),
            ),
        ],
      ),
    ),
  );

  /// 지금 수령 가능한 일일보상/깜짝선물이 하나라도 있는지(편지 아이콘 알림 점).
  bool _hasClaimableDaily(SaveGame save) {
    final now = _clock.now();
    // 만료 전 깜짝 선물이 있으면 알림.
    final nowUtc = now.toUtc();
    if (save.gifts.any((g) => !g.isExpired(nowUtc))) return true;
    final daily = _data.dailyConfig;
    if (daily == null) return false;
    final today = dailyDateKey(now);
    for (final rw in daily.rewards) {
      if (now.hour >= rw.hour && save.dailyClaimedDate(rw.id) != today) {
        return true;
      }
      // 받았지만 "한 번 더 받기"(+1배)가 남았다 — 우편 줄에 버튼이 있다(2026-10-19).
      if (save.dailyClaimedDate(rw.id) == today &&
          save.dailyClaims[dailyBonusKey(rw.id)] != today) {
        return true;
      }
    }
    return false;
  }

  /// 버프 아이콘. 아트가 이미 원형 배지라 그대로 표시(추가 프레임 없음).
  /// 아트가 없을 때만 테마색 원형 + 이모지로 폴백.
  Widget _buffIconCircle(BuffKind k, double size) => buffImage(
    k,
    size: size,
    fallback: Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF141E0C),
        border: Border.all(
          color: buffColor(k).withValues(alpha: 0.7),
          width: 1.4,
        ),
      ),
      child: Text(buffGlyph(k), style: TextStyle(fontSize: size * 0.5)),
    ),
  );

  /// "채집함이 가득 찼어요" 알림 바 — 곤충 드롭이 멈춘 이유 안내.
  ///
  /// 강화 패널의 [1/10/100] 버튼 **바로 위**에 얇게 깐다. 씬 위에 띄우면
  /// 캐릭터·연출과 겹쳐 가리기 때문이다. 가득 찼을 때만 아래에서 슬라이드로
  /// 올라오고, 자리가 생기면 높이 0 으로 접혀 레이아웃을 밀지 않는다.
  Widget _storageFullBar(AppLocalizations l, SaveGame save) => AnimatedSize(
    duration: const Duration(milliseconds: 240),
    curve: Curves.easeOutCubic,
    alignment: Alignment.bottomCenter,
    child: !save.storageFull
        ? const SizedBox(width: double.infinity)
        : ClipRect(
            child: TweenAnimationBuilder<double>(
              key: const ValueKey('storage-full-bar'),
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOutCubic,
              builder: (context, t, child) => Opacity(
                opacity: t,
                // 아래에서 위로 밀려 올라오는 슬라이드.
                child: Transform.translate(
                  offset: Offset(0, (1 - t) * 14),
                  child: child,
                ),
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                color: const Color(0xCC4A1A0A),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    gameIcon('incubator', size: 14),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        // 알이 못 들어와 부화기까지 쉬면 그것부터 알린다(2027-01-02). 문구에 줄바꿈이 있어 한 줄이면 뒷부분("곤충이 들어오지 않아요")이 잘렸다.
                        (save.incubating.length < save.incubatorCapacity
                                ? l.storageFullIncubatorIdle
                                : l.storageFullBanner)
                            .replaceAll('\n', ' · '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFFFCCBC),
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
  );

  /// 상단 중앙 스테이지 배너(사냥 화면 위 오버레이).
  Widget _stageOverlay(AppLocalizations l) {
    final region = _config.regionForStage(_stage);
    final name = region.name.resolve(
      Localizations.localeOf(context).languageCode,
    );
    // "1-37" = 월드-스테이지. 월드 미설정(worldSize=0)이면 지역 기준(구버전).
    final chapter = _config.worldSize > 0
        ? _config.worldOf(_stage)
        : (_stage - 1) ~/ _config.stagesPerRegion + 1;
    final stageInRegion = _config.worldSize > 0
        ? _config.stageInWorld(_stage)
        : (_stage - 1) % _config.stagesPerRegion + 1;
    // ⚠️ 챕터에 박힌 고정 난이도(`chapter.difficulty` — w1~w3 쉬움, w4~w6 보통…)를
    // 쓰지 않는다. 회차 이름과 **같은 단어**라, 회차 1(보통)인 유저가 w1 에
    // 있으면 "참나무 숲 · 쉬움"이 떠서 지금 난이도가 뭔지 헷갈린다
    // (2026-09-01 지적). 화면에 난이도 단어는 **하나만** 있어야 한다.
    final diff = tierName(
      AppLocalizations.of(context),
      ref.read(saveControllerProvider).requireValue.difficultyTier,
    );
    // 지역 오행 — 지역 전체(25스테이지)의 속성이라 지역 알약 안에 둔다. 몬스터 체력바 위에 두면
    // "이 몬스터의 속성"으로 읽힌다. 둘째 줄에 둬야 알약이 좁아져 왼쪽 미션 칸과 안 겹친다(2026-12-28).
    final element = region.element == null
        ? null
        : GestureDetector(
            onTap: () => _showRegionElement(l, region),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: elementColor(region.element!).withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: elementColor(region.element!).withValues(alpha: 0.75),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  elementIcon(region.element!, size: 12),
                  const SizedBox(width: 2),
                  Text(
                    elementLabel(l, region.element!),
                    style: TextStyle(
                      color: elementColor(region.element!),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          );
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.topCenter,
      // 보스 도전 버튼은 **로드맵 알약 아래 따로 줄**을 쓴다(2026-09-14 지시).
      // 한 줄에 같이 두니 글자가 넘쳐 왼쪽 미션 패널과 겹쳤다.
      // 둘러보기 키는 Center 안쪽 — 바깥에 달면 화면 폭 전체가 밝혀진다.
      child: Column(
        key: TourKeys.stage,
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: _data.roadmapConfig == null ? null : _openRoadmap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xB3101A0A),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: const Color(0x66EBA52F)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '🗺 $name · $diff',
                        style: const TextStyle(
                          color: _onScene,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                      if (_data.roadmapConfig != null) ...[
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.expand_more_rounded,
                          color: Color(0xAAEBA52F),
                          size: 15,
                        ),
                      ],
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_config.zoneMode)
                        _zoneProgressRow(l)
                      else
                        Text(
                          _isBoss
                              ? '$chapter-$stageInRegion · ${l.bossLabel}'
                              : '$chapter-$stageInRegion · $_habitatIndex/${_config.habitatsPerStage}',
                          style: const TextStyle(
                            color: Color(0xCCFFFFFF),
                            fontSize: 10.5,
                          ),
                        ),
                      if (element != null) ...[
                        const SizedBox(width: 5),
                        element,
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_config.zoneMode && !_isBoss) ...[
            const SizedBox(height: 5),
            _bossChallengeButton(l),
          ],
        ],
      ),
    );
  }

  /// 사냥터 모드의 진행 줄 — `사냥터 3`.
  ///
  /// 처치 수(`42/100`)는 **여기 적지 않는다**(2026-09-14 지시). 같은 숫자를
  /// 아래 [보스 도전] 버튼이 이미 세고 있어, 두 번 쓰면 줄이 넘쳐 왼쪽
  /// 미션 패널을 침범했다.
  Widget _zoneProgressRow(AppLocalizations l) {
    final zone = _config.zoneOf(_stage);
    final save = ref.watch(saveControllerProvider).requireValue;
    final zoneText = save.inAbyss
        ? (save.abyssBossBest > 0
              // 막힌 층 보스를 얼마나 깎았나 — 주간 순위의 동률 판정이다.
              ? '${l.abyssFloorLabel(save.abyssFloor)} · ${save.abyssBossBest ~/ 10}%'
              : l.abyssFloorLabel(save.abyssFloor))
        : _config.isFinalZone(zone)
        ? l.zoneFinalLabel
        : l.zoneLabel(zone);
    final text = Text(
      _isBoss ? '$zoneText · ${l.bossLabel}' : zoneText,
      style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 10.5),
    );
    // 심연 주간 변이(2026-11-10) — 이름을 붙이고 누르면 설명.
    final mut = _abyssMutation(save);
    if (mut == null) return text;
    final lang = Localizations.localeOf(context).languageCode;
    String pick(Map<String, String> m) => m[lang] ?? m['en'] ?? m['ko'] ?? '';
    return GestureDetector(
      onTap: () => showCenterToast(
        context,
        '${l.abyssMutationTitle(pick(mut.name))}\n${pick(mut.desc)}',
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          text,
          Text(
            ' · ${pick(mut.name)}',
            style: const TextStyle(
              color: Color(0xFFB39DDB),
              fontWeight: FontWeight.w800,
              fontSize: 10.5,
            ),
          ),
        ],
      ),
    );
  }

  /// [보스 도전] — 로드맵 알약 **아래 따로** 놓이는 버튼.
  ///
  /// 게이지가 차야 켜진다. 잠겨 있을 땐 남은 마리 수를 이 버튼이 센다 —
  /// 얼마나 더 잡아야 하는지가 보여야 사냥에 목적이 생긴다.
  ///
  /// 게이지가 차면 크게 맥동하고, 자동 도전 카운트다운을 같은 판 위쪽 줄에 적는다(2026-10-08).
  Widget _bossChallengeButton(AppLocalizations l) {
    final save = ref.watch(saveControllerProvider).requireValue;
    return BossChallengeButton(
      kills: save.zoneKills,
      need: bossUnlockKillsFor(save, _config, _data.researchConfig),
      autoSecondsLeft: _autoBoss.secondsLeft,
      autoPaused: _autoBossPausedHere(save),
      onTap: _startBossChallenge,
    );
  }

  /// 보스 격파로 스테이지 상승 시: 최고기록 반영 후 새로 클리어한 챕터 축하.
  // ── 동행 요정 ──────────────────────────────────────────────

  /// 시전 그림을 보여 주는 시간(초).
  static const _kFairyCastShow = 0.6;

  /// 동행 요정의 능력치(없으면 빈 맵).
  Map<String, double> _fairyBonus(SaveGame save) {
    final cfg = _data.fairyConfig;
    return cfg == null ? const {} : fairyCompanionBonus(save.fairy, cfg);
  }

  /// [seat] 자리의 요정과 그 종류 정의(없거나 모르는 종류면 null). 도우미 자리는 열린 난이도부터.
  (Fairy, FairyKindDef)? _fairyNow(SaveGame save, [int seat = 0]) {
    final cfg = _data.fairyConfig;
    final f = seat == 0
        ? save.fairy.companion
        : cfg != null && cfg.helperOpen(save.maxTierReached)
        ? save.fairy.helper
        : null;
    final st = _fairySeats[seat];
    // 요정을 바꾸면 켜져 있던 스킬을 끄고 새 요정은 쿨타임부터 — 남은 지속시간이 새 요정 효과로
    // 넘어가거나(실피드 → 티타니아), 바꿔 끼워 쿨타임을 건너뛰지 않게(2026-10-01 점검).
    if (f?.id != st.id) {
      if (st.id != null || seat == 1) {
        final d = f == null ? null : cfg?.byId(f.kind);
        st.reset(d == null ? 0 : d.skill.cooldown.inMilliseconds / 1000);
      }
      st.id = f?.id;
    }
    final def = f == null ? null : cfg?.byId(f.kind);
    return f == null || def == null ? null : (f, def);
  }

  double _fairySkillValue(Fairy f, int seat) {
    final cfg = _data.fairyConfig!;
    return cfg.skillValue(f) * (seat == 0 ? 1 : cfg.helperSkillMult);
  }

  /// 지속형 요정 스킬 [effect] 가 켜져 있으면 그 효과값(두 자리의 합), 아니면 0.
  double _fairyOnValue(SaveGame save, String effect) {
    var sum = 0.0;
    for (var i = 0; i < _fairySeats.length; i++) {
      final now = _fairyNow(save, i);
      final st = _fairySeats[i];
      if (st.on <= 0 || now == null || now.$2.skill.effect != effect) continue;
      sum += _fairySkillValue(now.$1, i) * st.mult;
    }
    return sum;
  }

  double get _playerHpRatio => _playerHpMax <= 0 ? 1 : _playerHp / _playerHpMax;

  /// 지금 [def] 를 누르면 순간이 맞나.
  bool _fairyTimed(FairyKindDef def) => fairyTimingNow(
    def.skill.timing,
    _moment(),
    hpRatio: _playerHpRatio,
    boosting: _boostMult > 1.0,
  );

  /// 요정 스킬 자동 발동. 쓸지 말지는 core_run `fairySkillShouldCast`(회복은 체력이 낮을 때,
  /// 보스 일격은 보스전에서만). 준비된 뒤 `tapWindow` 초는 직접 누를 틈으로 기다리고, 기다린 만큼 다음
  /// 쿨타임에서 뺀다 — 자동만 쓰는 사람이 손해 보지 않게(2026-12-28).
  void _castFairySkill(SaveGame save, CharacterStats stats) {
    final forced = _devForceFairy;
    _devForceFairy = false;
    for (var i = 0; i < _fairySeats.length; i++) {
      final now = _fairyNow(save, i);
      if (now == null) continue;
      final st = _fairySeats[i];
      if (forced && i == 0) {
        _fireFairy(now.$1, now.$2, i, stats);
        continue;
      }
      if (st.cd > 0 ||
          save.fairy.castManual ||
          st.readyT < _data.fairyConfig!.tapWindow) {
        continue;
      }
      if (fairySkillShouldCast(
        now.$2.skill.effect,
        inCombat: !_walking && !_dying,
        boss: _isBoss,
        hpRatio: _playerHpRatio,
      )) {
        _fireFairy(now.$1, now.$2, i, stats);
      }
    }
  }

  void _fireFairy(
    Fairy f,
    FairyKindDef def,
    int seat,
    CharacterStats stats, {
    double mult = 1,
  }) {
    final sk = def.skill;
    final st = _fairySeats[seat];
    final v = _fairySkillValue(f, seat) * mult;
    final waited = math.min(st.readyT, _data.fairyConfig!.tapWindow);
    st
      ..cd = sk.cooldown.inMilliseconds / 1000 - waited
      ..readyT = 0
      ..castT = _kFairyCastShow
      ..mult = mult;
    switch (sk.effect) {
      case 'burstDamage' || 'bossBurst':
        // 스킬 순간 피해와 같은 규칙 — 지금 초당 피해 × 값(초).
        final dmg = skillBurstDamage(stats, v, boss: _isBoss);
        _hp -= dmg;
        _hitFlash = 1;
        _impacts.add(_Impact(true));
        _pops.add(_Pop(formatCompact(dmg), 0, fairyGradeColor(f.grade), 26));
      case 'heal' || 'lastStand':
        _healTeamFraction(v);
      case 'critWindow':
        st.critT = v.clamp(0.0, 30.0);
      default:
        st.on = sk.duration.inMilliseconds / 1000;
    }
    _startFairyFx(f.kind, sk.effect);
    _fairyShout(def, f);
  }

  /// 요정을 눌렀다 — 스킬이 찼으면 발동(순간이 맞으면 [FairyConfig.tapMult] 배), 아니면 한마디 한다.
  /// 헛되이 쓰이는 때(체력이 가득한데 회복 · 보스가 없는데 보스 일격)는 쓰지 않고 말만 한다.
  void _tapFairy(int seat) {
    final save = ref.read(saveControllerProvider).value;
    final now = save == null ? null : _fairyNow(save, seat);
    if (save == null || now == null) return;
    final (f, def) = now;
    final effect = def.skill.effect;
    final timed = _fairyTimed(def);
    final can =
        _fairySeats[seat].cd <= 0 &&
        !_walking &&
        !_dying &&
        !_defeated &&
        switch (effect) {
          'heal' => _playerHpRatio < 0.95,
          'bossBurst' => _isBoss,
          // 버티기는 쓰러질 때 스스로 나간다 — 위태로울 때 누르면 미리 회복한다.
          'lastStand' => timed,
          _ => true,
        };
    setState(() {
      if (!can) {
        _fairyTalk(f, seat);
        return;
      }
      _fireFairy(
        f,
        def,
        seat,
        _stats(save),
        mult: timed ? _data.fairyConfig!.tapMult : 1,
      );
      if (timed) {
        _pops.add(
          _Pop(
            AppLocalizations.of(context).skillTimingBonus,
            0,
            kHoney,
            15,
            baseX: -0.3,
            baseY: -0.86,
          ),
        );
      }
    });
  }

  /// 유대만큼 열린 대사 중 하나 + 폴짝.
  void _fairyTalk(Fairy f, int seat) {
    if (_fairySayT > 0) return;
    final lines = _data.fairyConfig!.linesOf(f);
    if (lines.isEmpty) return;
    _fairySay = lines[_rng.nextInt(lines.length)].resolve(
      Localizations.localeOf(context).languageCode,
    );
    _fairySayT = 2.6;
    _fairySaySeat = seat;
    _fairySeats[seat].hopT = _kFairyHop;
  }

  /// (개발) 요정 8종 스킬 연출을 차례로 — 시전 모션 + 효과 그림 + 이름(효과 수치는 없음).
  /// 그림은 동행 요정 자리에 그리므로 **동행 요정이 하나는 있어야** 보인다.
  Future<void> _devPreviewFairySkills() async {
    final cfg = _data.fairyConfig;
    if (cfg == null) return;
    final locale = Localizations.localeOf(context).languageCode;
    for (final k in cfg.kinds) {
      if (!mounted) return;
      setState(() {
        _devFairyShowKind = k.id;
        _fairySeats[0].castT = _kFairyCastShow;
        _startFairyFx(k.id, k.skill.effect);
        _pops.add(
          _Pop(
            '${k.name.resolve(locale)} · ${k.skill.effect}',
            0,
            kHoney,
            14,
            baseX: -0.3,
            baseY: -0.7,
          ),
        );
      });
      await Future<void>.delayed(const Duration(milliseconds: 1600));
    }
    if (mounted) setState(() => _devFairyShowKind = null);
  }

  /// 캐릭터 타격에 요정 빛 알갱이를 하나 띄운다(동행 요정이 있을 때만, 간격 제한).
  void _addFairyMote() {
    if (_fairyMoteCd > 0) return;
    final save = ref.read(saveControllerProvider).value;
    if (save == null || _fairyNow(save) == null) return;
    _fairyMoteCd = _kFairyMoteGap;
    _fairyMotes.add(0);
  }

  /// 요정 → 몬스터로 날아가는 빛 알갱이(살짝 위로 휘며, 끝에서 작아진다).
  Widget _fairyMoteLayer() {
    if (_fairyMotes.isEmpty) return const SizedBox.shrink();
    final save = ref.read(saveControllerProvider).value;
    final now = save == null ? null : _fairyNow(save);
    if (now == null) return const SizedBox.shrink();
    final color = fairyGradeColor(now.$1.grade);
    return Positioned.fill(
      child: IgnorePointer(
        child: LayoutBuilder(
          builder: (context, c) {
            // 출발 = 요정 몸 가운데(_fairyCompanion 의 자리) · 도착 = 임팩트 스파크 자리.
            final sx =
                (c.maxWidth - _kFairySize) / 2 * (1 + _kFairyAlignX) +
                _kFairySize / 2;
            final sy =
                c.maxHeight -
                _kSkillBarRoom -
                _kCharSize * _kFairyLift -
                _kFairySize / 2;
            final to = _enemyCenter(Size(c.maxWidth, c.maxHeight));
            final ex = to.dx;
            final ey = to.dy;
            return Stack(
              children: [
                for (final t in _fairyMotes)
                  Builder(
                    builder: (_) {
                      final e = Curves.easeIn.transform(t);
                      final x = sx + (ex - sx) * e;
                      final y = sy + (ey - sy) * e - math.sin(t * math.pi) * 40;
                      final r = 9.0 * (1 - 0.5 * t);
                      return Positioned(
                        left: x - r,
                        top: y - r,
                        width: r * 2,
                        height: r * 2,
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: color.withValues(alpha: 0.9),
                                blurRadius: 10,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// 스킬 효과 그림 — 공격형은 **상대에게**, 회복·방어·버프형은 **우리 캐릭터에게**.
  void _startFairyFx(String kind, String effect) {
    _fairyFxKind = kind;
    _fairyFxOnEnemy = fairySkillTargetsEnemy(effect);
    _fairyFxT = _kFairyFxShow;
  }

  /// 아스테리아 — 쓰러질 한 대를 **한 번** 버틴다(쿨마다). 버텼으면 true. 자동 발동을 꺼도 버티기는 한다.
  bool _fairyStand(SaveGame save) {
    for (var i = 0; i < _fairySeats.length; i++) {
      final now = _fairyNow(save, i);
      final st = _fairySeats[i];
      if (st.cd > 0 || now == null || now.$2.skill.effect != 'lastStand') {
        continue;
      }
      final (f, def) = now;
      _playerHp = _playerHpMax * _fairySkillValue(f, i).clamp(0.05, 1.0);
      st
        ..cd = def.skill.cooldown.inMilliseconds / 1000
        ..readyT = 0
        ..castT = _kFairyCastShow;
      _startFairyFx(f.kind, def.skill.effect);
      _fairyShout(def, f);
      return true;
    }
    return false;
  }

  /// 요정 이름을 요정 쪽에 띄운다(무엇이 터졌는지).
  void _fairyShout(FairyKindDef def, Fairy f) {
    final locale = Localizations.localeOf(context).languageCode;
    _pops.add(
      _Pop(
        f.name.isEmpty ? def.name.resolve(locale) : f.name,
        0,
        fairyGradeColor(f.grade),
        14,
        baseX: -0.3,
        baseY: -0.7,
      ),
    );
  }

  static const _kFairyHop = 0.7;

  /// 동행 요정 크기(빛 테두리 포함).
  static const double _kFairySize = 58;

  /// 캐릭터 옆을 나는 동행 요정 — 날갯짓 두 장을 번갈아(파닥임) · 스킬을 쓰면 시전 그림 ·
  /// 위아래로 둥실. 그림이 없으면 등급 빛 속 🧚 로 떨어진다.
  ///
  /// 누를 수 있다([_tapFairy]) — [seat] 1 = 도우미(작게, 동행 요정 위쪽).
  Widget _fairyCompanion([int seat = 0]) {
    final save = ref.read(saveControllerProvider).value;
    final now = save == null ? null : _fairyNow(save, seat);
    if (now == null) return const SizedBox.shrink();
    final (f, def) = now;
    final st = _fairySeats[seat];
    final size = seat == 0 ? _kFairySize : _kFairySize * 0.72;
    final color = fairyGradeColor(f.grade);
    // 도우미는 박자를 어긋나게 — 둘이 똑같이 움직이면 복사한 것처럼 보인다.
    final anim = _fairyAnimT + seat * 1.7;
    final flap = (anim * 7).floor().isEven ? 1 : 2;
    final cdMax = def.skill.cooldown.inMilliseconds / 1000;
    const dir = 'assets/images/fairies';
    final kind =
        (seat == 0 ? _devFairyShowKind : null) ??
        f.kind; // (개발) 미리보기 중이면 그 종류 그림
    final paths = [
      if (st.castT > 0) '$dir/fairy_${kind}_cast.webp',
      '$dir/fairy_${kind}_$flap.webp',
      '$dir/fairy_${kind}_1.webp',
    ];
    final bob = math.sin(anim * 2.2) * 6;
    final sway = math.sin(anim * 0.9) * 4;
    // 말할 때 — 폴짝 뛰고, 친해지면(4단계부터) 한 바퀴 돈다.
    final hop = st.hopT / _kFairyHop;
    final jump = -18 * math.sin(hop * math.pi);
    final spin = _data.fairyConfig!.bondLevel(f.bond) >= 4
        ? hop * 2 * math.pi
        : 0.0;
    // 시전하면 앞으로 살짝 날아간다.
    final lunge = st.castT > 0 ? 14 * (st.castT / _kFairyCastShow) : 0.0;
    return Align(
      // 캐릭터(-0.55) **뒤쪽 어깨 위** — 펫(-0.72~-0.94, 발밑)보다 높이 떠서 겹치지 않는다.
      alignment: Alignment(
        seat == 0 ? _kFairyAlignX : _kFairyHelperAlignX,
        1.0,
      ),
      child: Padding(
        padding: EdgeInsets.only(
          bottom:
              _kSkillBarRoom +
              _kCharSize * (seat == 0 ? _kFairyLift : _kFairyHelperLift),
        ),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          key: ValueKey('fairy.seat$seat'),
          onTap: () => _tapFairy(seat),
          child: Transform.translate(
            offset: Offset(sway + lunge, bob + jump),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 스킬 쿨타임 — 머리 위 작은 원(차오르면 준비). 남은 초를 가운데에.
                _fairyCooldownBadge(st, cdMax, color, timed: _fairyTimed(def)),
                const SizedBox(height: 2),
                Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        color.withValues(alpha: st.on > 0 ? 0.7 : 0.45),
                        color.withValues(alpha: 0),
                      ],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Transform.rotate(
                    angle: spin,
                    child: gameImageChain(
                      paths,
                      size: size * 0.9,
                      fallback: const Text(
                        '🧚',
                        style: TextStyle(fontSize: 26),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 요정 머리 위 쿨타임 원 — 남은 시간만큼 비어 있고, 다 차면 반짝이며 "준비".
  /// 지금 누르면 더 센 순간이면 금색으로 커진다.
  Widget _fairyCooldownBadge(
    _FairySeat st,
    double cdMax,
    Color gradeColor, {
    required bool timed,
  }) {
    final ready = st.cd <= 0;
    final now = ready && timed;
    final color = now ? kHoney : gradeColor;
    final size = now ? 25.0 : 20.0;
    final frac = cdMax <= 0 ? 1.0 : (1 - st.cd / cdMax).clamp(0.0, 1.0);
    final pulse = ready ? 0.6 + 0.4 * math.sin(_fairyAnimT * 6).abs() : 1.0;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xAA101A0A),
              boxShadow: ready
                  ? [
                      BoxShadow(
                        color: color.withValues(alpha: 0.7 * pulse),
                        blurRadius: 8,
                      ),
                    ]
                  : null,
            ),
          ),
          CircularProgressIndicator(
            value: frac,
            strokeWidth: 2.4,
            backgroundColor: const Color(0x33FFFFFF),
            valueColor: AlwaysStoppedAnimation(color),
          ),
          Text(
            ready ? '✦' : '${st.cd.ceil()}',
            style: TextStyle(
              color: ready ? color : Colors.white,
              fontSize: ready ? 10 : 8.5,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  /// 요정의 한마디 — 말한 요정 옆 말풍선.
  Widget _fairySayLayer() {
    if (_fairySayT <= 0) return const SizedBox.shrink();
    final up = _fairySaySeat == 0 ? _kFairyLift : _kFairyHelperLift;
    return Align(
      alignment: const Alignment(-0.45, 1.0),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: _kSkillBarRoom + _kCharSize * up + _kFairySize + 26,
        ),
        child: IgnorePointer(
          child: Opacity(
            opacity: (_fairySayT / 0.4).clamp(0.0, 1.0),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 190),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xF2FFF8E6),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kHoney),
              ),
              child: Text(
                _fairySay,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF3A2600),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 요정 스킬 효과 그림 — 공격형은 몬스터 자리, 회복·방어·버프형은 캐릭터 자리에 터진다.
  /// 그림(`assets/images/fairies/fx_<종류>.webp`)이 없으면 등급 색 빛 원으로 떨어진다.
  Widget _fairyFxLayer() {
    if (_fairyFxT <= 0 || _fairyFxKind.isEmpty) return const SizedBox.shrink();
    final save = ref.read(saveControllerProvider).value;
    final now = save == null ? null : _fairyNow(save);
    final color = now == null ? kHoney : fairyGradeColor(now.$1.grade);
    final t = 1 - _fairyFxT / _kFairyFxShow; // 0 → 1
    final scale = 0.6 + 0.7 * Curves.easeOut.transform(t);
    final fade = t < 0.7 ? 1.0 : (1 - (t - 0.7) / 0.3).clamp(0.0, 1.0);
    // 우리 캐릭터 위 효과는 캐릭터가 비쳐 보이게(방벽·별빛 그림은 가운데가 채워져 있다).
    final opacity = fade * (_fairyFxOnEnemy ? 1.0 : 0.72);
    const size = 130.0;
    return Positioned.fill(
      child: IgnorePointer(
        child: LayoutBuilder(
          builder: (context, c) {
            // 몬스터 = 임팩트 스파크와 같은 자리 · 캐릭터 = 캐릭터 몸 가운데.
            // 몬스터·캐릭터 **몸 정중앙**(2026-10-01 실기 지적 — 비율 좌표라 어긋났다).
            final scene = Size(c.maxWidth, c.maxHeight);
            final at = _fairyFxOnEnemy
                ? _enemyCenter(scene)
                : _charCenter(scene);
            final x = at.dx;
            final y = at.dy;
            return Stack(
              children: [
                Positioned(
                  left: x - size / 2,
                  top: y - size / 2,
                  width: size,
                  height: size,
                  child: Opacity(
                    opacity: opacity,
                    child: Transform.scale(
                      scale: scale,
                      child: gameImageChain(
                        ['assets/images/fairies/fx_$_fairyFxKind.webp'],
                        size: size,
                        fallback: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                color.withValues(alpha: 0.8),
                                color.withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// 장착·보유한 액티브 중 [effect] 가 **지금 켜져 있으면** 효과값을 곱한 배율(없으면 1).
  double _activeSkillMult(SaveGame save, String effect) {
    final cfg = _data.skillConfig;
    if (cfg == null || _skillOn.isEmpty) return 1;
    var m = 1.0;
    for (final e in _skillOn.entries) {
      if (e.value <= 0) continue;
      final def = cfg.byId(e.key);
      final lv = save.skillLevels[e.key] ?? 0;
      if (def == null || def.effect != effect || lv <= 0) continue;
      if (effect == 'invulnerable') continue; // 배율이 아니라 켜짐 여부
      m *= _skillOnValue[e.key] ?? def.valueAt(lv);
    }
    return m;
  }

  bool _skillEffectOn(SaveGame save, String effect) {
    final cfg = _data.skillConfig;
    if (cfg == null) return false;
    for (final e in _skillOn.entries) {
      if (e.value > 0 && cfg.byId(e.key)?.effect == effect) return true;
    }
    return false;
  }

  void _tickSkills(double dt) {
    for (final st in _fairySeats) {
      st.tick(dt);
    }
    if (_fairySayT > 0) _fairySayT = math.max(0, _fairySayT - dt);
    if (_fairySeats[0].id != null || _fairySeats[1].id != null) {
      _fairyBondT += dt;
      if (_fairyBondT >= 60) {
        _fairyBondT = 0;
        unawaited(ref.read(saveControllerProvider.notifier).fairyBondTick());
      }
    }
    if (_fairyFxT > 0) _fairyFxT = math.max(0, _fairyFxT - dt);
    if (_fairyMoteCd > 0) _fairyMoteCd = math.max(0, _fairyMoteCd - dt);
    for (var i = _fairyMotes.length - 1; i >= 0; i--) {
      final v = _fairyMotes[i] + dt / _kFairyMoteFly;
      v >= 1 ? _fairyMotes.removeAt(i) : _fairyMotes[i] = v;
    }
    _fairyAnimT += dt;
    for (final k in _skillCd.keys.toList()) {
      final v = _skillCd[k]! - dt;
      v <= 0 ? _skillCd.remove(k) : _skillCd[k] = v;
    }
    for (final k in _skillOn.keys.toList()) {
      final v = _skillOn[k]! - dt;
      v <= 0 ? _skillOn.remove(k) : _skillOn[k] = v;
    }
    _burnT = math.max(0, _burnT - dt);
    _metalT = math.max(0, _metalT - dt);
    _earthT = math.max(0, _earthT - dt);
    _reviveGuardT = math.max(0, _reviveGuardT - dt);
    if (_fxId != null) {
      _fxT += dt;
      if (_fxT >= _fxDuration) _fxId = null;
    }
    if (_fxEnemyId != null) {
      _fxEnemyT += dt;
      if (_fxEnemyT >= _fxDuration) _fxEnemyId = null;
    }
    _passiveFxT += dt;
    if (_passiveFxT >= _passiveFxPeriod) {
      _passiveFxT = 0;
      _playPassiveFx();
    }
  }

  /// 다음 물기까지 남은 시간(초) — 방벽 타이밍 판정용.
  double _timeToBite() {
    if (_firstBiteT > 0) return _firstBiteT;
    final interval = _isBoss
        ? _config.bossAtkInterval
        : _config.enemyAtkInterval;
    return math.max(0, interval - _enemyAtkAcc);
  }

  /// 자동발동 켜기/끄기 버튼(아이콘). 위의 "자동" 글자는 [_skillBar] 가 겹쳐 올린다.
  Widget _skillAutoToggle(AppLocalizations l, SaveGame save) => Tooltip(
    message: l.skillAuto,
    child: InkWell(
      onTap: () => ref
          .read(saveControllerProvider.notifier)
          .setSkillAutoCast(!save.skillAutoCast),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: _kSkillAuto,
        height: _kSkillAuto,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: save.skillAutoCast
              ? const Color(0x3380DEEA)
              : const Color(0x33000000),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: save.skillAutoCast
                ? const Color(0xFF80DEEA)
                : const Color(0x33FFFFFF),
          ),
        ),
        child: Opacity(
          opacity: save.skillAutoCast ? 1 : 0.4,
          child: skillButtonImage(
            'auto',
            size: 14,
            fallback: Icon(
              Icons.autorenew_rounded,
              size: 12,
              color: save.skillAutoCast ? Colors.white : Colors.white54,
            ),
          ),
        ),
      ),
    ),
  );

  /// 전투 틱에서 액티브를 쓴다 — 자동발동(켜져 있으면)과 직접 누른 것.
  ///
  /// 자동발동은 **효율 벌칙이 없다**(§2.8). 대신 타이밍 보너스는 직접 눌렀을 때만 붙는다
  /// — 자동은 쿨이 차면 바로 쓰므로 보스 막타·물기 직전을 기다리지 않는다.
  void _castSkills(SaveGame hunting, CharacterStats stats) {
    final save = _battleSave(hunting);
    final cfg = _data.skillConfig;
    if (cfg == null || save.equippedSkills.isEmpty) {
      _skillQueue.clear();
      return;
    }
    for (final (i, id) in save.equippedSkills.indexed) {
      final def = cfg.byId(id);
      final lv = save.skillLevels[id] ?? 0;
      if (def == null || !def.isActive || lv <= 0) continue;
      if ((_skillCd[id] ?? 0) > 0) continue;
      final manual = _skillQueue.remove(id);
      if (!manual && !save.skillAutoCast) continue;
      _castSkill(cfg, save, i, def, lv, stats, manual: manual);
      if (_hp <= 0) break;
    }
    _skillQueue.clear();
  }

  /// **개발자 모드 전용** — 장착한 액티브를 차례로 한 번씩 발동시킨다.
  ///
  /// 실기에서 발동 그림을 확인하려면 스킬마다 쿨이 찰 때까지 기다려야 했다
  /// (사장님 지시 2026-09-20). 쿨을 지우고 `_skillQueue` 에 넣으므로
  /// **직접 누른 것과 같은 경로**로 나간다 — 타이밍 보너스까지 그대로 탄다.
  void _devCastEquipped() {
    final save = ref.read(saveControllerProvider).value;
    final cfg = _data.skillConfig;
    if (save == null || cfg == null) return;
    final ids = [
      for (final id in _battleSave(save).equippedSkills)
        if (cfg.byId(id) case final d?)
          if (d.isActive && (save.skillLevels[id] ?? 0) > 0) id,
    ];
    // 한 번에 다 넣으면 같은 틱에 전부 나가 효과가 서로를 덮어쓴다
    // (`_fxId` 는 한 번에 하나다). 효과 재생 시간보다 넉넉히 띄운다.
    for (final (i, id) in ids.indexed) {
      Future.delayed(Duration(milliseconds: 900 * i), () {
        if (!mounted) return;
        setState(() {
          _skillCd.remove(id);
          _skillQueue.add(id);
        });
      });
    }
  }

  /// 장착한 패시브를 한 종씩 돌아가며 옅게 재생한다(6초 주기).
  void _playPassiveFx() {
    // 액티브가 터지는 중이면 양보한다 — 덮으면 무엇이 터졌는지 흐려진다.
    if (_fxId != null) return;
    final save = ref.read(saveControllerProvider).value;
    final cfg = _data.skillConfig;
    if (save == null || cfg == null) return;
    final passives = [
      for (final id in _battleSave(save).equippedSkills)
        if (cfg.byId(id) case final d?)
          if (!d.isActive && (save.skillLevels[id] ?? 0) > 0) id,
    ];
    if (passives.isEmpty) return;
    _passiveFxIdx = (_passiveFxIdx + 1) % passives.length;
    _fxId = passives[_passiveFxIdx];
    _fxT = 0;
    _fxFaint = true;
  }

  void _castSkill(
    SkillConfig cfg,
    SaveGame save,
    int index,
    SkillDef def,
    int lv,
    CharacterStats stats, {
    required bool manual,
  }) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final st = cfg.statAt(def, lv, _tuneOf(save));
    _skillCd[def.id] = _devNoSkillCd ? _devSkillCd : st.cooldown * _skillCdMult;
    // 스킬 효과 — 그림이 없는 스킬이면 아무것도 안 뜬다(gameImage 폴백).
    _fxId = def.id;
    _fxT = 0;
    _fxFaint = false;
    // ⚠️ **액티브 발동에만** 소리를 낸다. 패시브 알림(`_playPassiveFx`)은
    // 6초마다 돌아 소리까지 붙이면 귀가 쉴 틈이 없다.
    AudioService.instance.sfxSkill(def.id);

    // 타이밍 보너스 — 직접 눌렀을 때만(자동은 기다리지 않는다).
    final timed = manual && skillTimingNow(def.timing, _moment());
    double bonus(String key) =>
        timed ? 1 + (def.timingValue(key, 1) - 1) * st.mod('timing') : 1;

    // 연계 — 바로 앞 칸을 쓴 뒤의 첫 한 번.
    final order = save.equippedSkills;
    final chain = cfg.chainInto(order, index);
    final blocked = chain == null ? null : _chainReady.remove(chain.id);
    final linked =
        chain != null &&
        blocked != null &&
        (chain.effect != 'blocked' || blocked > 0);
    double chained(String effect) => !linked || chain.effect != effect
        ? 0
        : effect == 'blocked'
        ? chain.value * math.min(blocked, chain.max)
        : chain.value;
    if (cfg.chainInto(order, index + 1) case final next?) {
      _chainReady[next.id] = 0;
    }

    final element = save.equippedBugIds
        .map((id) => save.bugs.where((b) => b.id == id).firstOrNull)
        .nonNulls
        .firstOrNull
        ?.element;
    final elementFx = element == null ? null : cfg.elements[element];
    final wood = element == core_element.Element.wood ? elementFx : null;

    final extra =
        bonus('mult') *
        (1 + chained('power') + chained('blocked')) *
        (1 + (def.duration > Duration.zero ? 0 : wood?.burst ?? 0));
    final seconds =
        st.seconds *
        bonus('durationMult') *
        (1 + chained('duration')) *
        (1 + (wood?.value ?? 0));
    switch (def.effect) {
      case 'burstDamage' || 'areaDamage':
        // 값 = 몇 초 분량의 피해(skillBurstDamage) — 공속·치명이 자라도 묽어지지 않는다.
        final dmg =
            skillBurstDamage(
              stats,
              st.value(boss: _isBoss, extra: extra),
              boss: _isBoss,
            ) *
            (_metalT > 0 ? 1 + _metalUp : 1);
        _hp -= dmg;
        if (_hp <= 0) _killMaterialMult = 1 + chained('materialKill');
        _hitFlash = 1;
        _screenShake = 1;
        // 맞은 쪽에서도 터진다 — 피해 숫자만으로는 무엇이 때렸는지 모른다.
        _fxEnemyId = def.id;
        _fxEnemyT = 0;
        _impacts.add(_Impact(true));
        _pops.add(
          _Pop(
            formatCompact(dmg),
            0,
            const Color(0xFFE040FB),
            timed || linked ? 32 : 28,
          ),
        );
        AudioService.instance.sfxHit();
      case 'invulnerable':
        _skillOn[def.id] = seconds;
        _guardRefunded = false;
        _guardTimed = timed;
        _guardReflect = timed || st.mod('autoReflect', 0) > 0;
      default:
        _skillOn[def.id] = seconds;
        _skillOnValue[def.id] = st.value(boss: _isBoss, extra: extra);
    }
    if (elementFx != null) _applyElementFx(element!, elementFx, stats);
    if (linked && !save.skillExtras.chainsFound.contains(chain.id)) {
      unawaited(
        ref.read(saveControllerProvider.notifier).noteSkillChain(chain.id),
      );
      showCenterToast(
        context,
        l.skillChainFound(
          cfg.byId(chain.from)?.name.resolve(locale) ?? '',
          def.name.resolve(locale),
        ),
      );
    }
    _pops.add(
      _Pop(
        [
          def.name.resolve(locale),
          if (timed) l.skillTimingBonus,
          if (linked) l.skillChainPop,
        ].join(' · '),
        0,
        timed || linked ? kHoney : const Color(0xFF80DEEA),
        timed || linked ? 17 : 15,
        baseX: 0,
        baseY: -0.6,
      ),
    );
  }

  /// 첫 번째 장착 곤충의 오행 덤(목은 [_castSkill] 에서 지속·위력에 곱한다).
  void _applyElementFx(
    core_element.Element e,
    SkillElementFx fx,
    CharacterStats stats,
  ) {
    switch (e) {
      case core_element.Element.wood:
        break;
      case core_element.Element.fire:
        _burnT = fx.seconds;
        _burnDps =
            skillBurstDamage(stats, fx.value, boss: _isBoss) /
            math.max(0.1, fx.seconds);
      case core_element.Element.earth:
        _earthT = fx.seconds;
        _earthCut = fx.value;
      case core_element.Element.metal:
        _metalT = fx.seconds;
        _metalUp = fx.value;
      case core_element.Element.water:
        _healTeamFraction(fx.value);
    }
  }

  /// 방벽이 물기를 막았다. 타이밍을 맞춘 방벽이면 반사 + 쿨 환급(한 번).
  void _onGuardBlock(
    SaveGame save,
    CharacterStats stats, {
    required bool boss,
    required bool walking,
  }) {
    final l = AppLocalizations.of(context);
    var text = l.skillBlocked;
    final cfg = _data.skillConfig;
    SkillDef? def;
    for (final id in _skillOn.keys) {
      final d = cfg?.byId(id);
      if (d?.effect == 'invulnerable') def = d;
    }
    if (def != null) {
      for (final c in cfg!.chains) {
        final n = _chainReady[c.id];
        if (c.from == def.id && n != null) _chainReady[c.id] = n + 1;
      }
    }
    if (_guardReflect && !walking && cfg != null) {
      if (def != null) {
        final st = cfg.statAt(
          def,
          save.skillLevels[def.id] ?? 1,
          _tuneOf(save),
        );
        var dmg =
            stats.attack *
            def.timingValue('reflectAttackMult') *
            st.mod('reflect');
        if (boss) dmg *= stats.bossDamage;
        if (dmg > 0) {
          _hp -= dmg;
          _hitFlash = 1;
          text = l.skillReflect(formatCompact(dmg));
        }
        if (_guardTimed && !_guardRefunded) {
          _guardRefunded = true;
          final cd = _skillCd[def.id] ?? 0;
          final refund = (def.timingValue('cooldownRefund') * st.mod('refund'))
              .clamp(0.0, 1.0);
          if (cd > 0) _skillCd[def.id] = cd * (1 - refund);
        }
      }
    }
    _pops.add(
      _Pop(text, 0, const Color(0xFF80DEEA), 17, baseX: -0.55, baseY: 0.3),
    );
  }

  /// 홈 스킬 바 — 열린 칸이 **늘 보이고**, 장착한 액티브가 그 칸에 끼워진다.
  ///
  /// 예전엔 액티브가 없으면 바를 통째로 숨겼다. 그러면 ① 스킬을 끼는 순간
  /// 화면이 밀려 올라가고 ② 스킬을 끼기 전에는 **이런 자리가 있는 줄 모른다**
  /// (실기 지적 2026-09-16). 빈 칸을 점선으로 두어 자리를 잡아 둔다.
  Widget _skillBar(AppLocalizations l, SaveGame hunting) {
    final cfg = _data.skillConfig;
    if (cfg == null) return const SizedBox.shrink();
    final save = _battleSave(hunting);
    final tune = _tuneOf(save);
    final moment = _walking || _dying || _defeated ? null : _moment();
    // 액티브뿐 아니라 **패시브도 칸을 차지한다**(사장님 지시 2026-09-20).
    // 패시브만 끼면 바가 텅 비어 스킬을 안 낀 것처럼 보였다. 누를 수는
    // 없으므로 `_skillButton` 이 모양으로 가른다.
    final equipped = [
      for (final id in save.equippedSkills)
        if (cfg.byId(id) case final def?)
          if ((save.skillLevels[id] ?? 0) > 0) def,
    ];
    // 칸은 **항상 최대치(5칸)** 를 그린다(사장님 지시 2026-09-18).
    // 열린 칸은 점선, 아직 안 열린 칸은 자물쇠 — 몇 칸까지 늘어나는지
    // 보여야 난이도를 올릴 이유가 된다(도감 미수집 실루엣과 같은 규칙).
    final opened = cfg.slotsFor(save.topTier);
    final free = (opened - save.equippedSkills.length).clamp(0, cfg.maxSlots);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
      decoration: BoxDecoration(
        // 씬 위에 얹히므로 옅은 받침을 깔아 아이콘이 배경에 묻히지 않게.
        color: const Color(0x4D000000),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 자동발동 — 아이콘 + **위에 "자동" 글자**(늘 보인다). 아이콘만으로는 무슨
          // 버튼인지 몰랐다(2026-09-22 사장님 지적). 글자는 바 **위로 삐져나오게**
          // 겹쳐서 스킬 바 높이(= 씬 여백 _kSkillBarRoom)를 건드리지 않는다.
          Stack(
            clipBehavior: Clip.none,
            children: [
              _skillAutoToggle(l, save),
              Positioned(
                left: -6,
                right: -6,
                top: -13,
                child: IgnorePointer(
                  child: Text(
                    l.skillAuto,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.visible,
                    style: TextStyle(
                      fontSize: 10,
                      height: 1,
                      fontWeight: FontWeight.w800,
                      color: save.skillAutoCast
                          ? const Color(0xFF80DEEA)
                          : Colors.white60,
                      shadows: const [
                        Shadow(color: Colors.black, blurRadius: 3),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 5),
          for (final def in equipped)
            Padding(
              padding: const EdgeInsets.only(left: _kSkillGap),
              child: _skillButton(
                def,
                cfg.statAt(def, save.skillLevels[def.id] ?? 1, tune),
                goodMoment:
                    moment != null && skillTimingNow(def.timing, moment),
              ),
            ),
          for (var i = 0; i < free; i++)
            const Padding(
              padding: EdgeInsets.only(left: _kSkillGap),
              child: _EmptySkillSlot(),
            ),
          for (var i = 0; i < cfg.maxSlots - opened; i++)
            const Padding(
              padding: EdgeInsets.only(left: _kSkillGap),
              child: _EmptySkillSlot(locked: true),
            ),
        ],
      ),
    );
  }

  /// [goodMoment] = 지금 누르면 타이밍 보너스 — 테두리가 반짝인다(2026-12-28).
  Widget _skillButton(SkillDef def, SkillStat st, {required bool goodMoment}) {
    var cd = _skillCd[def.id] ?? 0;
    final total = st.cooldown * _skillCdMult;
    // 쿨타임이 있는 패시브(탈피 — 쓰러지면 부활)도 링·남은 초를 보인다(2026-10-08 사장님 지시).
    // 언제 다시 살려 주는지 모르면 믿고 버틸 수 없다. 발동 시각은 _beginDefeat 가 적는다.
    if (!def.isActive && def.effect == 'revive' && _reviveReadyAt != null) {
      final left =
          _reviveReadyAt!.difference(_clock.now()).inMilliseconds / 1000;
      cd = left > 0 ? left : 0;
    }
    final on = (_skillOn[def.id] ?? 0) > 0;
    final queued = _skillQueue.contains(def.id);
    final color = gradeColor(def.grade);
    final icon = switch (def.effect) {
      'burstDamage' => Icons.flash_on_rounded,
      'areaDamage' => Icons.waves_rounded,
      'attackSpeed' => Icons.air_rounded,
      'materialFind' => Icons.water_drop_rounded,
      'petPower' => Icons.pets_rounded,
      'invulnerable' => Icons.shield_rounded,
      _ => Icons.auto_awesome_rounded,
    };
    // 패시브는 누를 게 없다 — **둥근 사각**으로 그려 모양만으로 갈리게 한다
    // (스킬 화면의 장착 칸과 같은 규칙). 쿨타임 링·남은 초는 쿨타임이 있는 패시브(탈피)만.
    final passive = !def.isActive;
    final shine = goodMoment && cd <= 0 && !passive;
    final glow = shine ? 0.55 + 0.45 * math.sin(_sinceSpawn * 9) : 0.0;
    return GestureDetector(
      onTap: passive || cd > 0
          ? null
          : () => setState(() => _skillQueue.add(def.id)),
      child: SizedBox(
        width: _kSkillBtn,
        height: _kSkillBtn,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: passive ? BoxShape.rectangle : BoxShape.circle,
                borderRadius: passive ? BorderRadius.circular(8) : null,
                color: color.withValues(alpha: cd > 0 ? 0.15 : 0.35),
                border: Border.all(
                  color: shine
                      ? Colors.white
                      : on || queued
                      ? kHoney
                      : color,
                  width: shine || on || queued ? 2.4 : 1.4,
                ),
                boxShadow: shine
                    ? [
                        BoxShadow(
                          color: kHoney.withValues(alpha: 0.4 + 0.6 * glow),
                          blurRadius: 8 + 8 * glow,
                          spreadRadius: 1 + 2 * glow,
                        ),
                      ]
                    : on
                    ? const [
                        BoxShadow(color: Color(0x88FFD54F), blurRadius: 10),
                      ]
                    : null,
              ),
            ),
            // 스킬 아트(없으면 아이콘 폴백). 쿨타임 중에는 흐리게 —
            // 아래 쿨타임 링·남은 초와 같은 신호를 아트에도 준다.
            Opacity(
              opacity: cd > 0 ? 0.45 : 1,
              child: skillImage(
                def.id,
                size: 20,
                fallback: Icon(
                  icon,
                  color: cd > 0 ? Colors.white38 : Colors.white,
                  size: 15,
                ),
              ),
            ),
            if (cd > 0 && total > 0) ...[
              SizedBox(
                width: _kSkillBtn,
                height: _kSkillBtn,
                child: CircularProgressIndicator(
                  value: (cd / total).clamp(0.0, 1.0),
                  strokeWidth: 2.4,
                  color: const Color(0xCC000000),
                  backgroundColor: Colors.transparent,
                ),
              ),
              Text(
                '${cd.ceil()}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 10,
                  shadows: [Shadow(color: Colors.black, blurRadius: 3)],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// 정예 처치 스킬 조각(10% 확률, §2.8). 나오면 몬스터 자리에 작게 띄운다 —
  /// 하루 스무 번쯤이라 가운데 알림으로 띄우면 전투를 가린다.
  Future<void> _eliteSkillShard() async {
    final ctrl = ref.read(saveControllerProvider.notifier);
    final got = await ctrl.grantEliteShards();
    // 결투석(오행석 0.2%) — 조각과 같은 처치에서 굴린다.
    if (mounted) _duelStonePops(ctrl.lastDuelStones);
    // 성장물약(개체 등급 — 정예 0.3%).
    if (mounted) _potionPop();
    if (!mounted || got.isEmpty) return;
    final l = AppLocalizations.of(context);
    setState(() {
      _pops.add(
        _Pop(
          l.skillShardPop('${got.values.fold(0, (a, b) => a + b)}'),
          0,
          const Color(0xFFCE93D8),
          17,
          baseX: 0.62,
          baseY: -0.35,
        ),
      );
    });
  }

  /// 정예 처치 요정 드롭(확률 — 알·속성석·가속기). 스킬 조각처럼 몬스터 자리에 작게 띄운다.
  Future<void> _eliteFairyDrop() async {
    final r = await ref.read(saveControllerProvider.notifier).grantEliteFairy();
    if (!mounted || !r.isOk) return;
    _fairyDropPops(
      (r.extra['eggs'] as List<FairyGrade>?) ?? const [],
      stones: ((r.extra['stones'] as Map?)?.isNotEmpty ?? false),
      accel: r.extra['accel'] != null,
      overflowEggs: (r.extra['overflowEggs'] as int?) ?? 0,
      overflowDust: (r.extra['overflowDust'] as int?) ?? 0,
      autoEggs: (r.extra['autoEggs'] as int?) ?? 0,
      autoDust: (r.extra['autoDust'] as int?) ?? 0,
    );
  }

  /// 요정 드롭 알림 — 알은 등급 색으로, 속성석·가속기는 이름만. 스킬 조각 알림보다 조금 아래.
  void _fairyDropPops(
    List<FairyGrade> eggs, {
    bool stones = false,
    bool accel = false,
    int overflowEggs = 0,
    int overflowDust = 0,
    int autoEggs = 0,
    int autoDust = 0,
  }) {
    if (eggs.isEmpty && !stones && !accel) return;
    final l = AppLocalizations.of(context);
    // 요정함이 차서 가루가 된 알(뒤쪽부터)은 알로 알리지 않는다 — 알 팝업이 뜨고 실제론 가루였다(2026-10-01 점검).
    // 자동 분해된 알도 같다(2026-10-06). 보스·정예 알은 한 번에 하나뿐이라 수만 빼면 된다.
    final shown = eggs.take(math.max(0, eggs.length - overflowEggs - autoEggs));
    setState(() {
      var y = -0.2;
      if (autoEggs > 0) {
        _pops.add(
          _Pop(
            l.fairyAutoReleasePop('$autoDust'),
            0,
            const Color(0xFFFFE08A),
            15,
            baseX: 0.6,
            baseY: y,
          ),
        );
        y += 0.12;
      }
      if (overflowEggs > 0) {
        _pops.add(
          _Pop(
            l.fairyOverflowPop('$overflowDust'),
            0,
            const Color(0xFFFFE08A),
            15,
            baseX: 0.6,
            baseY: y,
          ),
        );
        y += 0.12;
      }
      for (final g in shown) {
        _pops.add(
          _Pop(
            l.fairyEggPop(fairyGradeLabel(l, g)),
            0,
            fairyGradeColor(g),
            17,
            baseX: 0.6,
            baseY: y,
          ),
        );
        y += 0.12;
      }
      if (stones) {
        _pops.add(_Pop(l.fairyStone, 0, kHoney, 15, baseX: 0.6, baseY: y));
        y += 0.12;
      }
      if (accel) {
        _pops.add(
          _Pop(
            l.fairyAccel,
            0,
            const Color(0xFF80DEEA),
            15,
            baseX: 0.6,
            baseY: y,
          ),
        );
      }
    });
  }

  /// 성장물약 알림(개체 등급 2026-10-11) — 결투석 알림보다 아래에 작게. 한 번 띄우면 비운다.
  void _potionPop() {
    final n = ref.read(saveControllerProvider.notifier).takeLastPotions();
    if (n <= 0) return;
    final l = AppLocalizations.of(context);
    setState(() {
      _pops.add(
        _Pop(
          l.igPotionBought('$n'),
          0,
          const Color(0xFF80DEEA),
          16,
          baseX: 0.6,
          baseY: 0.3,
        ),
      );
    });
  }

  /// 결투석 드롭 알림(훈련 v2 §3) — 스킬 조각처럼 몬스터 자리에 작게. 요정 알림보다 아래.
  void _duelStonePops(Map<DuelStone, int> got) {
    if (got.isEmpty) return;
    final l = AppLocalizations.of(context);
    setState(() {
      var y = 0.05;
      for (final e in got.entries) {
        if (e.value <= 0) continue;
        _pops.add(
          _Pop(
            l.duelStonePop(duelStoneLabel(l, e.key), '${e.value}'),
            0,
            e.key == DuelStone.element
                ? const Color(0xFF7FD3FF)
                : const Color(0xFFE6B3FF),
            16,
            baseX: 0.6,
            baseY: y,
          ),
        );
        y += 0.12;
      }
    });
  }

  /// 보스 처치 기록 + 스킬 조각(§2.8). 받은 조각을 한 줄로 알린다 —
  /// 모르고 지나가면 스킬 화면에 가 볼 이유가 생기지 않는다.
  /// 보스 알 안내(2026-12-26)는 사냥터 클리어 창에 싣는다 — 띠 안내로 띄우면 바로 뒤의 스킬 조각 안내가 덮었다.
  String? _bossEggNote;
  List<String> _newUnlocks = const [];
  Future<void>? _advancing;
  Future<void> _advanceZoneWithShards() async {
    final ctrl = ref.read(saveControllerProvider.notifier);
    final owed = ref.read(saveControllerProvider).value?.bossEggs ?? 0;
    final firstBoss = ref.read(saveControllerProvider).value?.bossDex.length;
    final shards = await ctrl.advanceZone();
    // 보스 알 — 첫 처치면 받았거나(채집함) 자리가 없어 기다린다.
    if (mounted) {
      final s = ref.read(saveControllerProvider).requireValue;
      if (_config.bossEggGachaChance > 0 && s.bossDex.length != firstBoss) {
        final l = AppLocalizations.of(context);
        _bossEggNote = s.bossEggs > owed
            ? l.bossEggWaiting('${s.bossEggs}')
            : l.bossEggGot;
      }
      // 이번 보스로 새로 열린 강화·탭(2026-12-27) — 클리어 창에 그림과 이름으로.
      if (s.bossDex.length != firstBoss) {
        _newUnlocks = newlyUnlocked(_data, s, s.bossDex.length);
      }
    }
    // 보스 재처치 결투석(오행 1% · 기질 0.5%).
    if (mounted) _duelStonePops(ctrl.lastDuelStones);
    // 성장물약(개체 등급 — 보스 첫 처치 확정 · 재처치 확률).
    if (mounted) _potionPop();
    // 보스 첫 처치 요정 알(+ 속성석) — 조각 알림과 따로 띄운다.
    if (mounted) {
      _fairyDropPops(
        ctrl.lastBossFairyEggs,
        stones: ctrl.lastBossFairyEggs.isNotEmpty,
        overflowEggs: ctrl.lastBossFairyOverflow.eggs,
        overflowDust: ctrl.lastBossFairyOverflow.dust,
        autoEggs: ctrl.lastBossFairyAuto.eggs,
        autoDust: ctrl.lastBossFairyAuto.dust,
      );
    }
    final skills = _data.skillConfig;
    if (!mounted || shards.isEmpty || skills == null) return;
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final parts = [
      for (final e in shards.entries)
        if (skills.byId(e.key) case final def?)
          '${def.name.resolve(locale)} ×${e.value}',
    ];
    if (parts.isEmpty) return;
    showCenterToast(context, l.skillShardsGot(parts.join(', ')));
  }

  /// 심연 층 보스 처치 → 다음 층 · 10층마다 첫 도달 보상 · 조각 안내.
  Future<void> _clearAbyssFloor() async {
    final s0 = ref.read(saveControllerProvider).requireValue;
    final before = s0.abyssFloor;
    final ctrl = ref.read(saveControllerProvider.notifier);
    final r = await ctrl.clearAbyssFloorNow();
    if (!mounted) return;
    // 10층마다 첫 도달 결투석(오행 2 · 기질 1).
    _duelStonePops(ctrl.lastDuelStones);
    // 성장물약(개체 등급 — 10층마다 첫 도달).
    _potionPop();
    final l = AppLocalizations.of(context);
    // 새 주 — 심연 지름길 연구가 있으면 1층이 아닌 층에서 시작하므로 층 비교가 아니라 주로 가른다.
    if (ref.read(saveControllerProvider).requireValue.abyssWeek !=
        s0.abyssWeek) {
      showCenterToast(context, l.abyssWeekReset(r.floor));
      return;
    }
    AudioService.instance.sfxLevelUp();
    showCenterToast(
      context,
      r.milestone
          ? l.abyssMilestone(before, r.fossil)
          : l.abyssFloorClear(before),
    );
    if (r.crystals > 0) {
      showCenterToast(context, l.abyssCrystalsGot('${r.crystals}'));
    }
    if (r.spores > 0) {
      showCenterToast(context, l.abyssSporesGot('${r.spores}'));
    }
    final skills = _data.skillConfig;
    if (r.shards.isEmpty || skills == null) return;
    final locale = Localizations.localeOf(context).languageCode;
    final parts = [
      for (final e in r.shards.entries)
        if (skills.byId(e.key) case final def?)
          '${def.name.resolve(locale)} ×${e.value}',
    ];
    if (parts.isNotEmpty) {
      showCenterToast(context, l.skillShardsGot(parts.join(', ')));
    }
  }

  /// 심연 보스전이 (못 잡고) 끝날 때 — 넣은 피해 비율을 기록한다(이번 주 막힌 층의 최고치만).
  void _recordAbyssBossDamage() {
    if (!_isBoss || !_bossChallenge || _hpMax <= 0) return;
    final save = ref.read(saveControllerProvider).requireValue;
    if (!save.inAbyss) return;
    unawaited(
      ref
          .read(saveControllerProvider.notifier)
          .recordAbyssBossDamageNow(1 - _hp / _hpMax),
    );
  }

  /// 심연으로 들어가 화면을 그 자리에 맞춘다.
  Future<void> _goAbyss() async {
    await ref.read(saveControllerProvider.notifier).enterAbyssNow();
    if (!mounted) return;
    final s = ref.read(saveControllerProvider).requireValue;
    if (!s.inAbyss) return;
    setState(() {
      _stage = s.stageNumber;
      _habitatIndex = 0;
      _bossChallenge = false;
      _healTeamFull();
      _spawn();
    });
    AudioService.instance.sfxLevelUp();
  }

  Future<void> _afterBossAdvance(int stage, {int? tier}) async {
    // 안내 사슬(사냥터 보상 → 리뷰 → 스타터 → 게스트 경고) 사이의 빈틈에 다른 창(일일보상 자동 열기 등)이
    // 끼어들지 않게 관문을 잡는다(2026-11-09). 관문을 기다리는 것은 팝업뿐이라 게임 진행은 멈추지 않는다.
    StartupPopupGate.hold();
    try {
      await _afterBossAdvanceChain(stage, tier: tier);
    } finally {
      StartupPopupGate.release();
    }
  }

  Future<void> _afterBossAdvanceChain(int stage, {int? tier}) async {
    final ctrl = ref.read(saveControllerProvider.notifier);
    final t =
        tier ?? ref.read(saveControllerProvider).requireValue.difficultyTier;
    await ctrl.reachStage(stage, tier: t);
    final cleared = await ctrl.grantChapterClears(tier: t);
    await _advancing; // 보스 알을 받았는지 정해진 뒤에 창을 띄운다
    if (!mounted) return;
    var eggNote = _bossEggNote;
    _bossEggNote = null;
    var unlocked = _newUnlocks;
    _newUnlocks = const [];
    if (cleared.isEmpty && eggNote != null) showCenterToast(context, eggNote);
    for (final c in cleared) {
      AudioService.instance.sfxLevelUp(); // 챕터 돌파 — 스테이지 클리어보다 큰 마디
      await _showChapterClearDialog(
        c.chapter,
        c.gold,
        eggNote: eggNote,
        unlocked: unlocked,
      );
      eggNote = null;
      unlocked = const [];
      if (!mounted) return;
    }
    // 챕터를 깬 직후 = 기분 좋은 순간. 리뷰는 **여기서 계정당 한 번만** 묻는다
    // (보상 없음 — 평점에 보상을 걸 수 없다. review_service.dart 주석 참조).
    // 사냥터 클리어 창 뒤에는 안내를 **하나까지만**(2026-11-12 에뮬 점검 — 첫 보스 뒤 클리어·리뷰·게스트 경고가 연달아 셋).
    // 리뷰는 사냥터 4 이상(시작 5분 첫 보스 직후는 이르다) · 스타터는 사냥터 2 이상 · 둘 다 아니면 게스트 경고.
    var shown = false;
    if (cleared.isNotEmpty) {
      final chapters =
          _data.roadmapConfig?.chapters ?? const <RoadmapChapter>[];
      final zone =
          chapters.indexWhere((c) => c.id == cleared.last.chapter.id) + 1;
      if (zone >= 4) shown = await _askReviewOnce();
      if (!shown && zone >= 2 && mounted) shown = await _offerStarterOnce();
      // 첫 보스 뒤에는 알림 권한 창이 이어진다 — 게스트 경고는 다음 보스부터(홈에 늘 띠가 있다, 2026-12-27).
      if (zone <= 1) shown = true;
    }
    if (!mounted || shown) return;
    // 게스트면 진척 지점에서 데이터 유실을 상기시킨다(하루 1회 상한은 내부에서).
    await maybeWarnGuest(context, ref, stage);
  }

  /// 서버 우편의 고정 문구(운영 지급·운영자 답변)를 기기 언어로 바꾼다(2026-10-02 출시 점검).
  /// 서버는 한국어로 적어 보내므로 앱이 알아보고 바꿔 보여 준다. 운영자가 직접 쓴 우편은 그대로.
  static const _grantPrefix = '[운영자 지급] ';
  static const _grantBodyKo = '운영자가 보낸 보상입니다. 받기를 눌러 수령하세요.';
  static const _replyTitleKo = '[운영자 답변]';

  String _mailTitle(AppLocalizations l, String t) {
    if (t == _replyTitleKo) return l.mailReplyTitle;
    if (t.startsWith(_grantPrefix)) {
      var name = t.substring(_grantPrefix.length);
      // 서버는 상품명을 **한국어로** 박아 보낸다 — iap.json 에서 같은 한국어 이름을 찾아
      // 기기 언어로 바꾼다(2026-10-02 출시 점검: en/ja 유저에게 상품명만 한글이었다).
      final locale = Localizations.localeOf(context).languageCode;
      for (final p in _data.iapConfig?.products ?? const <IapProduct>[]) {
        if (p.name?.resolve('ko') == name) {
          name = p.name!.resolve(locale);
          break;
        }
      }
      return l.mailGrantTitle(name);
    }
    return t;
  }

  String _mailBody(AppLocalizations l, String b) =>
      b == _grantBodyKo ? l.mailGrantBody : b;

  /// 사냥터 보스를 깬 직후 **게임 창**으로 리뷰를 묻는다(2026-10-02 사장님).
  /// - 예전엔 시스템 리뷰창만 불렀는데, 스토어가 횟수를 제한해 **아무것도 안 뜨고** "물어봤음"만
  ///   기록되는 경우가 많았다.
  /// - **난이도마다 한 번**(쉬움 → 보통 → 어려움 → 극한): "게임 평가하기"로 스토어를 열었으면
  ///   더 묻지 않고, "나중에"면 다음 난이도의 첫 클리어 때 다시 묻는다. 같은 난이도에서는 반복하지 않는다.
  /// ⚠️ 평점을 먼저 묻고 좋은 쪽만 스토어로 보내는 "게이팅"은 스토어 정책 위반이다 — 중립 문구로만 묻는다.
  /// 보상도 걸지 않는다(review_service.dart 주석).
  Future<bool> _askReviewOnce({bool preview = false}) async {
    final save = ref.read(saveControllerProvider).value;
    if (save == null) return false;
    // 클리어 창을 닫고 다른 탭(결투 등)으로 갔으면 묻지 않는다 — 결투에 진 직후에 떴다(2026-12-28). 다음 클리어 때 다시.
    if (!preview &&
        (ref.read(tabIndexProvider) != 0 ||
            ModalRoute.of(context)?.isCurrent == false)) {
      return false;
    }
    final tier = save.difficultyTier;
    if (!preview &&
        !shouldAskReview(save.reviewPromptTier, save.reviewOpened, tier)) {
      return false;
    }
    final l = AppLocalizations.of(context);
    final go = await showGameDialog<bool>(
      context,
      title: l.reviewAskTitle,
      icon: Icons.star_rounded,
      content: Text(
        l.reviewAskBody,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.4),
      ),
      actions: [
        gameDialogButton(
          l.reviewAskLater,
          popOnTap(context, false),
          primary: false,
        ),
        gameDialogButton(l.reviewAction, popOnTap(context, true)),
      ],
    );
    if (!mounted) return true;
    if (go == true) {
      await requestStoreReview(ref, force: true); // 스토어 페이지를 연다
    }
    if (preview) return true; // 미리보기는 이동까지만 — 기록은 남기지 않는다
    await ref
        .read(saveControllerProvider.notifier)
        .markReviewPrompt(tier, opened: go == true);
    return true;
  }

  /// 스타터 패키지 소개 — 아직 안 산 계정에 **사냥터 보스를 깬 직후 한 번만**(2026-10-02 출시 점검).
  /// 계정당 1회 상품이라 부담이 적고 첫 결제 전환에 효과가 크다. 기록은 기기에만(한 번 보여 주면 끝).
  /// 결제는 여기서 하지 않고 상점으로 보낸다(상점 맨 위에 스타터가 있다).
  /// 패스 만료 안내(2026-10-25 사장님) — 3일 이하 남았을 때 한 번, 하루 이하 남았을 때 한 번.
  /// 같은 만료 시각·단계는 다시 띄우지 않는다(기기 기록 — 다시 깔면 한 번 더 뜰 수 있다, 스타터 소개와 같은 수준).
  /// 여러 패스가 함께 끝나면 한 창에 이름을 모은다. "상점으로"는 상점 탭으로 보낸다.
  Future<void> _passExpiryNoticeOnce({bool preview = false}) async {
    await StartupPopupGate.whenIdle();
    if (!mounted) return;
    final data = ref.read(gameDataProvider).value;
    final iap = data?.iapConfig;
    final save = ref.read(saveControllerProvider).value;
    if (iap == null || save == null) return;
    final now = ref.read(clockProvider).now().toUtc();
    final prefs = await SharedPreferences.getInstance();
    final due = <({IapProduct product, DateTime until, PassExpiryStage stage})>[
      for (final p in activePasses(save, iap, now))
        if (passExpiryStage(p.until, now) case final st?)
          if (preview ||
              prefs.getBool(
                    'pass_expiry_${p.product.id}_'
                    '${p.until.millisecondsSinceEpoch}_${st.name}',
                  ) !=
                  true)
            (product: p.product, until: p.until, stage: st),
    ];
    if (due.isEmpty || !mounted) return;
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final names = due
        .map((d) => d.product.name?.resolve(locale) ?? d.product.id)
        .join(', ');
    final soonest = due
        .map((d) => d.until)
        .reduce((a, b) => a.isBefore(b) ? a : b);
    final today = due.any((d) => d.stage == PassExpiryStage.today);
    StartupPopupGate.hold();
    try {
      final go = await showGameDialog<bool>(
        context,
        title: l.passExpireTitle,
        icon: Icons.workspace_premium_rounded,
        content: Text(
          today
              ? l.passExpireToday(names)
              : l.passExpireBody(names, '${passDaysLeft(soonest, now)}'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xD9FFFFFF),
            fontSize: 13,
            height: 1.45,
          ),
        ),
        actions: [
          gameDialogButton(
            l.actionClose,
            popOnTap(context, false),
            primary: false,
          ),
          gameDialogButton(l.passExpireGo, popOnTap(context, true)),
        ],
      );
      if (!preview) {
        for (final d in due) {
          await prefs.setBool(
            'pass_expiry_${d.product.id}_'
            '${d.until.millisecondsSinceEpoch}_${d.stage.name}',
            true,
          );
        }
      }
      if (go == true && mounted) {
        ref.read(tabIndexProvider.notifier).set(kShopTabIndex);
      }
    } finally {
      StartupPopupGate.release();
    }
  }

  Future<bool> _offerStarterOnce({bool preview = false}) async {
    final save = ref.read(saveControllerProvider).value;
    if (save == null || (save.starterBought && !preview)) return false;
    final prefs = await SharedPreferences.getInstance();
    if (!preview && (prefs.getBool('starter_offer_v1') ?? false)) return false;
    if (!mounted) return false;
    final l = AppLocalizations.of(context);
    // 구성은 **상품 데이터에서** 읽는다 — 문구에 박아 두면 구성을 바꿀 때 팝업만 옛 내용으로 남는다
    // (2026-10-08 실기: 스타터를 젤리 400 으로 바꿨는데 팝업은 300).
    final locale = Localizations.localeOf(context).languageCode;
    final items = ref
        .read(gameDataProvider)
        .value
        ?.iapConfig
        ?.byId('starter_pack')
        ?.desc
        ?.resolve(locale);
    final go = await showGameDialog<bool>(
      context,
      title: l.starterOfferTitle,
      iconWidget: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: gameImage(
          'assets/images/shop/starter_pack.webp',
          width: 36,
          height: 36,
          fit: BoxFit.cover,
          fallback: const Icon(
            Icons.card_giftcard_rounded,
            color: _honey,
            size: 28,
          ),
        ),
      ),
      content: Text(
        items == null ? l.starterOfferBody : '$items\n${l.starterOfferBody}',
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.4),
      ),
      actions: [
        gameDialogButton(
          l.reviewAskLater,
          popOnTap(context, false),
          primary: false,
        ),
        gameDialogButton(l.starterOfferGo, popOnTap(context, true)),
      ],
    );
    if (!preview) await prefs.setBool('starter_offer_v1', true);
    if (go == true && mounted) {
      ref.read(tabIndexProvider.notifier).set(kShopTabIndex);
    }
    return true;
  }

  /// "새로 열렸어요" 칸(2026-12-27) — 이번 보스로 열린 강화·탭을 그림과 이름으로.
  Widget _unlockedBox(AppLocalizations l, List<String> keys) {
    Widget item(Widget icon, String name) => SizedBox(
      width: 76,
      child: Column(
        children: [
          icon,
          const SizedBox(height: 3),
          Text(
            name,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 11.5,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
    Widget tab(String art, IconData fallback) => tabImage(
      art,
      size: 40,
      fallback: Icon(fallback, color: kHoney, size: 32),
    );
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
      decoration: BoxDecoration(
        color: const Color(0x339BE07A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF9BE07A)),
      ),
      child: Column(
        children: [
          Text(
            l.unlockedNew,
            style: const TextStyle(
              color: Color(0xFF9BE07A),
              fontWeight: FontWeight.w900,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 8,
            children: [
              // 탭이 먼저 — 다른 쪽에 있어 스스로는 찾기 어렵다.
              if (keys.contains('tab:fairy'))
                item(tab('fairy', Icons.flutter_dash_rounded), l.navFairy),
              if (keys.contains('tab:research'))
                item(tab('research', Icons.science_rounded), l.navResearch),
              for (final k in _config.upgrades.keys)
                if (keys.contains(k.key))
                  item(
                    upgradeImage(
                      k,
                      size: 40,
                      fallback: Icon(_statIcon(k), color: kHoney, size: 32),
                    ),
                    _statLabel(l, k),
                  ),
            ],
          ),
        ],
      ),
    );
  }

  /// 목표 스킬까지 남은 보스 — 정하지 않았으면 정해 보라는 한 줄(다 키웠으면 없음).
  String? _skillGoalLine(AppLocalizations l, SaveGame save, String locale) {
    final cfg = _data.skillConfig;
    if (cfg == null) return null;
    final goal = activeSkillGoal(save, cfg);
    if (goal == null) return l.skillGoalHint;
    final name = goal.name.resolve(locale);
    final left = skillGoalBossesLeft(save, cfg, goal);
    return left > 0 ? l.skillGoalLeft(name, '$left') : l.skillGoalReady(name);
  }

  Future<void> _showChapterClearDialog(
    RoadmapChapter ch,
    int gold, {
    String? eggNote,
    List<String> unlocked = const [],
  }) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final save = ref.read(saveControllerProvider).requireValue;
    final color = Color(ch.color);
    final chapters = _data.roadmapConfig?.chapters ?? const <RoadmapChapter>[];
    final zone = chapters.indexWhere((c) => c.id == ch.id) + 1;
    return showGameDialog<void>(
      context,
      title: l.chapterClearTitle,
      // 챕터 고정 난이도 대신 **현재 회차**(위와 같은 이유).
      subtitle:
          '${tierName(l, save.difficultyTier)} · 👑 ${ch.boss.resolve(locale)}',
      iconWidget: dialogIcon('zone_clear'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color.withValues(alpha: 0.35),
                  color.withValues(alpha: 0.08),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color),
            ),
            child: Text(
              // 난이도의 마지막 사냥터만 "정복" — 사냥터 1 보스에도 "쉬움 정복! 최종보스"가 떴다(2026-11-12 에뮬 점검).
              zone >= chapters.length
                  ? l.chapterClearMsg(
                      tierName(l, save.difficultyTier),
                      ch.boss.resolve(locale),
                    )
                  : l.chapterClearZoneMsg(zone, ch.boss.resolve(locale)),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 13,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l.chapterClearReward,
            style: const TextStyle(
              color: kHoney,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          gameRewardList(context, gold: gold, materials: ch.rewardMaterials),
          if (eggNote != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                gameIcon('egg_place', size: 30, fallback: Icons.egg_rounded),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    eggNote,
                    style: const TextStyle(
                      color: kHoney,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (_skillGoalLine(l, save, locale) case final line?) ...[
            const SizedBox(height: 10),
            Text(
              line,
              style: const TextStyle(
                color: Color(0xFFCE93D8),
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
                height: 1.35,
              ),
            ),
          ],
          if (unlocked.isNotEmpty) _unlockedBox(l, unlocked),
        ],
      ),
      actions: [gameDialogButton(l.actionClose, popOnTap(context))],
    );
  }

  /// 스테이지 배너 탭 → 로드맵. 챕터 선택 시 해당 스테이지로 이동.
  Future<void> _openRoadmap() async {
    final cfg = _data.roadmapConfig;
    if (cfg == null) return;
    final save = ref.read(saveControllerProvider).requireValue;
    final picked = await Navigator.of(context).push<Object>(
      MaterialPageRoute(
        builder: (_) => RoadmapScreen(
          config: cfg,
          runConfig: _config,
          highestStage: save.highestStageInTier(_config),
          conqueredStage: save.conqueredStageInTier(_config),
          liveStage: _stage,
          tier: save.difficultyTier,
          // 쓰러져 내려왔으면 한계까지만(zone_fall.dart) — 심연도 극한 최종 보스를 다시 잡아야 열린다.
          topTier: save.climbTopTier,
          abyssUnlocked: save.abyssUnlocked && save.capStage == 0,
          inAbyss: save.inAbyss,
          abyssFloor: save.abyssFloor,
          abyssBest: save.abyssBest,
        ),
      ),
    );
    if (picked is RoadmapAbyssPick && mounted) {
      if (picked.enter) {
        await _goAbyss();
      } else {
        await ref.read(saveControllerProvider.notifier).leaveAbyssNow();
        if (!mounted) return;
        final s = ref.read(saveControllerProvider).requireValue;
        _applyStageJump(s.stageNumber);
      }
      return;
    }
    // 심연 안에서 난이도·사냥터를 고르면 먼저 심연을 나온다.
    if ((picked is RoadmapTierPick || picked is int) &&
        ref.read(saveControllerProvider).requireValue.inAbyss) {
      await ref.read(saveControllerProvider.notifier).leaveAbyssNow();
      if (!mounted) return;
    }
    if (picked is RoadmapTierPick && mounted) {
      // 난이도 이동(2026-09-15) — 가 본 난이도까지, 초기화 없음.
      await ref.read(saveControllerProvider.notifier).selectTier(picked.tier);
      if (!mounted) return;
      final s = ref.read(saveControllerProvider).requireValue;
      _applyStageJump(s.stageNumber);
      final l = AppLocalizations.of(context);
      showCenterToast(context, l.tierMoved(tierName(l, s.difficultyTier)));
      return;
    }
    final target = picked is int ? picked : null;
    if (target != null && mounted) {
      if (_config.zoneMode) {
        // 점령한 사냥터로 내려간다(위로는 보스를 깨야 간다).
        final zone = _config.zoneOf(target);
        await ref.read(saveControllerProvider.notifier).selectZone(zone);
        if (!mounted) return;
        final s = ref.read(saveControllerProvider).requireValue;
        _applyStageJump(s.stageNumber);
        return;
      }
      _applyStageJump(target);
      ref.read(saveControllerProvider.notifier).reachStage(target);
    }
  }

  /// 보스 도전 — 게이지가 찼을 때만. 사냥터의 몬스터를 치우고 보스를 부른다.
  void _startBossChallenge() {
    if (!_canStartBoss()) return;
    final save = ref.read(saveControllerProvider).value;
    if (save != null && _bossLooksHopeless(save)) {
      unawaited(_showGrowHow(save));
      return;
    }
    setState(_beginBossChallenge);
  }

  /// 질 게 뻔한 보스를 직접 눌렀을 때 — 무엇을 하면 빨라지는지 바로 가기와 함께(2026-11-12 사장님 확정).
  /// 시뮬 측정: 선물·일일보상·버프를 챙기면 쉬움이 11일 → 4일(펫·장비는 이 무렵 영향이 거의 없다).
  /// "그래도 도전"으로 그대로 도전할 수 있다(막지 않는다).
  Future<void> _showGrowHow(SaveGame save) async {
    final l = AppLocalizations.of(context);
    final now = _clock.now().toUtc();
    final st = huntStatsOf(
      _bossSave(save),
      _data,
      now,
      guildBonus: ref.read(guildBonusProvider),
    );
    final bossHp = bossMaxHp(
      _config,
      _stage - 1,
      tier: save.difficultyTier,
      abyssFloor: activeAbyssFloor(save),
    );
    final sec =
        bossHp /
        math.max(1e-9, baselineHitPower(st, boss: true) * st.attackSpeed);
    final time = sec >= 600
        ? l.upgradeFxMin('${(sec / 60).round()}')
        : l.upgradeFxSec('${sec.round()}');
    final buffOff =
        !save.buffPassActive(now) &&
        BuffKind.values.any((k) => save.buffRemaining(k, now) == null);
    final mailWaiting = _hasClaimableDaily(save);
    final rec = _fx?.best;
    Widget row(IconData icon, String text, VoidCallback? onTap) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Material(
        color: const Color(0x33FFFFFF),
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            child: Row(
              children: [
                Icon(icon, color: _honey, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    text,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
                if (onTap != null)
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.white54,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    final go = await showGameDialog<String>(
      context,
      title: l.growHowTitle,
      icon: Icons.trending_up_rounded,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l.growHowBody(time),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xDDFFFFFF),
              fontSize: 13,
              height: 1.4,
            ),
          ),
          if (buffOff)
            row(
              Icons.local_fire_department_rounded,
              l.growHowBuff,
              () => Navigator.pop(context, 'buff'),
            ),
          if (mailWaiting)
            row(
              Icons.mail_rounded,
              l.growHowMail,
              () => Navigator.pop(context, 'mail'),
            ),
          if (rec != null)
            row(
              Icons.upgrade_rounded,
              l.growHowUpgrade(_statLabel(l, rec)),
              null,
            ),
        ],
      ),
      actions: [
        gameDialogButton(
          l.growHowFight,
          popOnTap(context, 'fight'),
          primary: false,
        ),
        gameDialogButton(l.actionClose, popOnTap(context, null)),
      ],
    );
    if (!mounted) return;
    switch (go) {
      case 'buff':
        await _showBuffSheet(l);
      case 'mail':
        await _showMail(l);
      case 'fight':
        if (_canStartBoss()) setState(_beginBossChallenge);
    }
  }

  bool _canStartBoss() =>
      _config.zoneMode &&
      !_bossChallenge &&
      !_defeated &&
      ref.read(saveControllerProvider.notifier).bossUnlocked;

  /// 보스를 부른다(setState 없이 — 틱 안의 자동 도전도 이걸 쓴다). [auto] = 자동 도전으로 시작했다.
  void _beginBossChallenge({bool auto = false}) {
    _autoBoss.reset();
    _autoBossPending = false;
    _bossByAuto = auto;
    _bossChallenge = true;
    _dying = false;
    _walking = false;
    _healTeamFull();
    _enemyAtkAcc = 0;
    _spawn();
  }

  /// 이 화면이 지금 유저 눈앞에 있는가 — 홈 탭이고, 위에 팝업·시트가 없다.
  ///
  /// 홈 화면은 [IndexedStack] 이라 다른 탭에서도 런이 돈다. 거기서 자동 도전을 걸면 유저가 못 본
  /// 사이에 보스전이 끝나고(실패면 게이지 100마리가 비워진다), 최종 보스면 난이도 전환 안내가
  /// 엉뚱한 화면 위에 뜬다. 그래서 **보고 있을 때만** 센다.
  bool _playVisible() {
    if (ref.read(tabIndexProvider) != 0) return false;
    return ModalRoute.of(context)?.isCurrent ?? true;
  }

  /// 보스 자동 도전 — 게이지가 차면 [AutoBossCountdown.seconds] 뒤 스스로 도전한다
  /// (2026-10-08 사장님 확정, 기본 켬 · 설정에서 끈다).
  ///
  /// 신규 유저 다수가 [보스 도전] 버튼을 몰라 쉬움 사냥터 1 에서 수만 마리를 잡고도 보스를 한 번도
  /// 도전하지 않았다. 실패해 게이지가 비면 다시 100마리 뒤에 같은 흐름으로 재도전한다(진행 리듬).
  /// 화면 흐름일 뿐이라 방치·오프라인 정산과는 무관하다.
  ///
  /// 2026-10-09 보완(사장님 확정):
  /// - **올라갈 수 있는 가장 높은 칸**([atClimbFront])에서만 자동으로 도전한다. 로드맵으로 일부러 내려간
  ///   아래 사냥터(농사)에서 자동으로 보스를 잡으면 원치 않게 위로 끌려 올라간다. 쓰러져 내려온 한계 칸과
  ///   심연은 앞 칸이라 자동 그대로.
  /// - 같은 사냥터에서 자동 도전이 2번 연달아 지면 그 사냥터는 자동을 멈춘다([AutoBossFailGuard]).
  void _tickAutoBoss(double dt) {
    final prefs = PlayPrefs.instance;
    final save = ref.read(saveControllerProvider).value;
    if (save != null) _autoFails.enter(_zoneKey(save));
    final ready =
        _config.zoneMode &&
        save != null &&
        save.zoneKills >=
            bossUnlockKillsFor(save, _config, _data.researchConfig) &&
        !_isBoss &&
        !_bossChallenge &&
        !_defeated &&
        !_tierClearPending;
    final visible = ready && prefs.loaded && _playVisible();
    // 처음 게이지가 찼을 때 한 번 — 보스가 무엇인지 알리고, 자동 도전을 켜 둘지 묻는다.
    // 이미 보스를 잡아 본 계정은 아는 내용이라 묻지 않는다(2026-12-28 — 켤 때마다 창이 겹치지 않게).
    if (visible &&
        !prefs.bossIntroSeen &&
        (save.maxTierReached > 0 || save.bestStage > 1)) {
      unawaited(prefs.markBossIntroSeen());
    }
    if (visible && !prefs.bossIntroSeen && !_bossIntroShowing) {
      _bossIntroShowing = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _showBossIntro());
    }
    final armed =
        visible &&
        prefs.bossIntroSeen &&
        !_bossIntroShowing &&
        prefs.autoBoss.value &&
        _autoBossAllowedHere(save);
    if (_autoBoss.tick(dt, armed: armed)) _autoBossPending = true;
    if (!armed) {
      _autoBossPending = false;
      return;
    }
    // 처치 연출(_dying) 도중이면 끝날 때까지 기다린다 — 그 몬스터의 다음 처리가 꼬이지 않게.
    if (_autoBossPending && !_dying && _canStartBoss()) {
      _beginBossChallenge(auto: true);
    }
  }

  /// 첫 실행 둘러보기(2026-11-12 사장님 확정) — 새 계정(쉬움 사냥터 1)만, 시작 팝업(알림 권한·편지함)이 없을 때 한 번.
  /// 진행한 계정(업데이트로 들어온 기존 유저)은 보지 않는다. 떠 있는 동안 관문을 잡아 다른 창이 끼지 않는다.
  bool _tourRunning = false;
  void _tickTour() {
    final prefs = PlayPrefs.instance;
    if (_tourRunning || !prefs.loaded || prefs.tourDone) return;
    final save = ref.read(saveControllerProvider).value;
    if (save == null) return;
    // 진행한 계정은 건너뛰기만 한다 — 기록은 기기에 남아서, 여기서 적으면 같은 기기에서 새로 만든 계정도 못 봤다(2026-11-12 실기).
    if (save.maxTierReached > 0 || save.bestStage > 1) return;
    if (StartupPopupGate.busy ||
        !_playVisible() ||
        _isBoss ||
        _bossChallenge ||
        _defeated) {
      return;
    }
    _tourRunning = true;
    StartupPopupGate.hold();
    unawaited(prefs.markTourDone());
    unawaited(prefs.markTourEligible());
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        if (mounted) {
          await showTour(context, firstRunTour(AppLocalizations.of(context)));
        }
      } finally {
        StartupPopupGate.release();
      }
    });
  }

  /// 깜짝 선물 안내(2026-11-12 사장님 확정) — 도착하면 한 번, 사라지기 30분 전에 한 번. 신규 유저는 선물이 3시간 뒤
  /// 사라지는 줄 몰라 놓쳤다(시뮬: 선물을 안 받으면 쉬움이 4 → 5일). 기기 메모리에만 센다(다시 켜면 남은 선물은 한 번 더 알린다).
  final _giftSeen = <String>{};
  final _giftWarned = <String>{};
  double _giftNoticeT = 0;
  void _tickGiftNotice(double dt) {
    _giftNoticeT -= dt;
    if (_giftNoticeT > 0) return;
    _giftNoticeT = 1.0;
    if (!_playVisible() || StartupPopupGate.busy || centerToastShowing) return;
    final save = ref.read(saveControllerProvider).value;
    if (save == null) return;
    final now = _clock.now().toUtc();
    // 패스 보유자는 선물이 자동으로 들어온다 — "편지함에서 받으세요"는 틀린 안내다.
    if (save.anyPassActive(now)) return;
    final l = AppLocalizations.of(context);
    for (final g in save.gifts) {
      if (g.isExpired(now)) continue;
      final left = g.expiry.difference(now);
      if (_giftSeen.add(g.id)) {
        // 이미 받을 시간이 30분 안이면 도착 안내 대신 곧 사라짐 안내로.
        if (left > const Duration(minutes: 30)) {
          showCenterToast(context, l.giftArrivedToast);
          return;
        }
      }
      if (left <= const Duration(minutes: 30) && _giftWarned.add(g.id)) {
        showCenterToast(
          context,
          l.giftExpiringToast(math.max(1, left.inMinutes)),
        );
        return;
      }
    }
  }

  /// 새 칭호와 새 곤충 발견(새 종·첫 이색)을 하나씩 보여 준다 — 일일보상 자동 열기와 같은 조건에서만.
  void _tickDiscovery(double dt) {
    final armed =
        (DiscoveryFeed.instance.pending.value.isNotEmpty ||
            PlayPrefs.instance.titlesNew.value.isNotEmpty) &&
        !_isBoss &&
        !_bossChallenge &&
        !_defeated &&
        !_tierClearPending &&
        !_bossIntroShowing &&
        !StartupPopupGate.busy &&
        _playVisible();
    if (!_discoveryWait.tick(dt, armed: armed)) return;
    if (DiscoveryFeed.instance.pending.value.isEmpty) {
      final got = PlayPrefs.instance.titlesNew.value;
      PlayPrefs.instance.titlesNew.value = const [];
      StartupPopupGate.hold();
      unawaited(
        showTitleGot(context, got).whenComplete(StartupPopupGate.release),
      );
      return;
    }
    final d = DiscoveryFeed.instance.take();
    if (d == null) return;
    StartupPopupGate.hold();
    unawaited(_showDiscovery(d).whenComplete(StartupPopupGate.release));
  }

  Future<void> _showDiscovery(Discovery d) async {
    final l = AppLocalizations.of(context);
    final species = _data.speciesById[d.speciesId];
    if (species == null) return;
    final save = ref.read(saveControllerProvider).value;
    final locale = Localizations.localeOf(context).languageCode;
    AudioService.instance.sfxRare();
    // 한꺼번에 여러 종이면 마지막 하나만 창으로(2026-12-27 — 창이 연달아 떴다).
    // 처음 3종까지만 창으로 — 그 뒤 새 종은 화면을 막지 않는 안내로(2026-11-12 에뮬 점검: 15분에 8번 창이 떠
    // 플레이·자동 보스 도전이 자주 멈췄다). 첫 이색은 귀해서 계속 창으로 알린다.
    if (!d.variant &&
        save != null &&
        (save.dex.length > 3 ||
            DiscoveryFeed.instance.pending.value.isNotEmpty)) {
      showCenterToast(
        context,
        '${l.discoveryNewTitle} ${species.name.resolve(locale)} · '
        '${l.discoveryDexProgress(save.dex.length, _data.speciesById.length)}',
      );
      return;
    }
    // 체험 결투(2026-12-23) — 기기마다 한 번, 새 종 발견 창에서. 결투는 성충 3마리가 있어야 열려 첫 접속엔 못 봤다.
    final trial = d.newSpecies && !PlayPrefs.instance.trialDuelDone;
    final tryDuel = await showGameDialog<bool>(
      context,
      title: d.newSpecies ? l.discoveryNewTitle : l.discoveryVariantTitle,
      iconWidget: bugStageImage(
        species.id,
        LifeStage.adult,
        size: 72,
        fallback: bugAvatar(species, size: 64),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            species.name.resolve(locale),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (d.variant) ...[
            const SizedBox(height: 4),
            Text(
              l.discoveryVariantNote,
              textAlign: TextAlign.center,
              style: const TextStyle(color: kHoney, fontSize: 12.5),
            ),
          ],
          if (save != null) ...[
            const SizedBox(height: 8),
            Text(
              l.discoveryDexProgress(save.dex.length, _data.speciesById.length),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 13),
            ),
          ],
          if (trial) ...[
            const SizedBox(height: 8),
            Text(
              l.trialDuelHint,
              textAlign: TextAlign.center,
              style: const TextStyle(color: kHoney, fontSize: 12.5),
            ),
          ],
        ],
      ),
      actions: [
        gameDialogButton(
          l.discoveryOk,
          popOnTap(context, null),
          primary: !trial,
        ),
        if (trial) gameDialogButton(l.trialDuelButton, popOnTap(context, true)),
      ],
    );
    if (tryDuel != true || !mounted) return;
    unawaited(PlayPrefs.instance.markTrialDuelDone());
    final won = await playTrialDuel(context, _data, species.id);
    if (won == null || !mounted) return;
    await showGameDialog<void>(
      context,
      title: won ? l.battleWin : l.battleLose,
      iconWidget: bugStageImage(
        species.id,
        LifeStage.adult,
        size: 72,
        fallback: bugAvatar(species, size: 64),
      ),
      content: Text(
        l.trialDuelAfter,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 13),
      ),
      actions: [gameDialogButton(l.discoveryOk, popOnTap(context, null))],
    );
  }

  /// 받을 수 있는 일일보상이 있으면 우편 창을 저절로 연다 — 시간대마다 한 번([dailyAutoOpenKey]).
  /// 보스전·쓰러짐·다른 안내 중이거나 홈이 안 보이면 기다린다(첫 보스 안내와 같은 조건).
  void _tickDailyAuto(double dt) {
    final prefs = PlayPrefs.instance;
    final save = ref.read(saveControllerProvider).value;
    final daily = _data.dailyConfig;
    final key = save == null || daily == null || !prefs.loaded
        ? null
        : dailyAutoOpenKey(
            daily,
            save.dailyClaims,
            _clock.now(),
            prefs.dailyAutoShown,
          );
    final armed =
        key != null &&
        !_isBoss &&
        !_bossChallenge &&
        !_defeated &&
        !_tierClearPending &&
        !_bossIntroShowing &&
        // 시작 팝업(복귀 보상·새 소식·순위)·보스 처치 뒤 안내 사슬이 도는 중이면 기다린다.
        !StartupPopupGate.busy &&
        _playVisible();
    if (!_dailyAuto.tick(dt, armed: armed)) return;
    // 닫는 방식과 무관하게 이 시간대에는 다시 안 열리게 먼저 기록한다.
    unawaited(prefs.markDailyAutoShown(key!));
    // 떠 있는 동안 관문을 잡는다 — 순위 팝업처럼 조회를 마치고 관문을 기다리는 창이 그 위에 겹치지 않게.
    StartupPopupGate.hold();
    unawaited(
      _showMail(
        AppLocalizations.of(context),
      ).whenComplete(StartupPopupGate.release),
    );
  }

  /// 연패 기록을 가르는 사냥터 열쇠 — 난이도·사냥터(심연은 층).
  String _zoneKey(SaveGame s) => s.inAbyss
      ? 'abyss:${s.abyssFloor}'
      : '${s.difficultyTier}:${_config.zoneOf(s.stageNumber)}';

  /// 이 칸에서 자동 도전을 걸어도 되는가 — 앞 칸이고, 연패로 멈추지 않았고, 질 게 뻔하지 않고, 쓰러져 내려온 뒤 그대로가 아니다.
  bool _autoBossAllowedHere(SaveGame save) =>
      atClimbFront(save, _config) &&
      !_autoFails.pausedAt(_zoneKey(save)) &&
      !_bossLooksHopeless(save) &&
      !_fellPausedHere(save);

  /// 쓰러져 이 칸으로 내려왔고 그 뒤 강화를 하나도 안 샀다.
  String? _fallPausedZone;
  int _fallPausedUpgrades = 0;
  bool _fellPausedHere(SaveGame save) =>
      _fallPausedZone != null &&
      _fallPausedZone == _zoneKey(save) &&
      _upgradeSum(save) <= _fallPausedUpgrades;
  static int _upgradeSum(SaveGame s) =>
      s.upgradeLevels.values.fold(0, (a, b) => a + b);

  /// 버튼에 "자동 멈춤"을 적을까 — 자동 도전은 켜져 있는데 이 칸에서는 연패로 멈췄거나 질 게 뻔하다.
  bool _autoBossPausedHere(SaveGame save) =>
      PlayPrefs.instance.autoBoss.value &&
      _config.zoneMode &&
      atClimbFront(save, _config) &&
      (_autoFails.pausedAt(_zoneKey(save)) ||
          _bossLooksHopeless(save) ||
          _fellPausedHere(save));

  SaveGame? _hopelessSave;
  int _hopelessStage = -1;
  bool _hopeless = false;

  /// 지금 힘으로 이 보스를 잡는 데 걸리는 시간이 **버티는 시간의 2배를 넘는가** — 그러면 자동 도전을 걸지 않는다
  /// (2026-11-12 에뮬 점검: "보스 약 103분" 보스에게 자동으로 들어가 1분 만에 지고 100마리 게이지를 잃었다).
  /// 스킬·펫·요정·버프·탭은 넣지 않은 보수적인 셈이라 2배 여유를 둔다(잡을 수 있는 보스를 막지 않게). 손으로 누르면 그대로 도전한다.
  bool _bossLooksHopeless(SaveGame save) {
    if (identical(save, _hopelessSave) && _hopelessStage == _stage) {
      return _hopeless;
    }
    _hopelessSave = save;
    _hopelessStage = _stage;
    final st = applyAbyssMutation(
      huntStatsOf(
        _bossSave(save),
        _data,
        _clock.now().toUtc(),
        guildBonus: ref.read(guildBonusProvider),
      ),
      _huntMods(save),
    );
    final depth = _stage - 1;
    final tier = save.difficultyTier;
    final abyss = activeAbyssFloor(save);
    final mut = _huntMods(save);
    final bossHp =
        bossMaxHp(_config, depth, tier: tier, abyssFloor: abyss) *
        (mut?.of('bossHp') ?? 1.0);
    final kill =
        bossHp /
        math.max(1e-9, baselineHitPower(st, boss: true) * st.attackSpeed);
    final inc =
        habitatThreat(
          _config,
          depth,
          boss: true,
          tier: tier,
          abyssFloor: abyss,
        ) *
        (mut?.threatFor(boss: true) ?? 1.0) *
        100 /
        (100 + st.defense) *
        (1 - evadeChance(_config, st));
    final net = inc - st.hpRegen;
    final live = net <= 0 ? double.infinity : st.maxHp / net;
    _hopeless = kill > live * 2;
    return _hopeless;
  }

  /// 보스에게 남은 체력(%, 1~100 — 0 으로 보이면 "다 깎았는데 졌다"로 읽힌다).
  int _bossHpLeftPct() =>
      _hpMax <= 0 ? 100 : (_hp / _hpMax * 100).ceil().clamp(1, 100);

  /// 보스전이 지고 끝났다(쓰러짐·도망) — 자동 도전이었으면 연패를 센다. 이번에 멈췄으면 true.
  bool _endBossChallengeLost() {
    final auto = _bossByAuto;
    _bossByAuto = false;
    final save = ref.read(saveControllerProvider).value;
    if (!auto || save == null) return false;
    return _autoFails.recordAutoFail(_zoneKey(save));
  }

  /// 보스전 실패 안내 — 남은 체력 %를 싣고, 자동이 멈췄으면 "강해진 뒤 눌러 주세요".
  String _bossLostText(AppLocalizations l, int? leftPct, bool paused) {
    if (leftPct == null) return l.bossChallengeFailed;
    return paused
        ? l.bossAutoPaused(leftPct)
        : l.bossChallengeFailedHp(leftPct);
  }

  /// 처음 게이지가 찼을 때의 안내(기기당 1회 — [PlayPrefs.bossIntroSeen]).
  /// 자동 도전을 [켜 두기]/[끄기] 중에서 고르게 한다(2026-10-09). 바깥을 눌러 닫으면 지금 설정 그대로.
  Future<void> _showBossIntro() async {
    if (!mounted) {
      _bossIntroShowing = false;
      return;
    }
    final l = AppLocalizations.of(context);
    // 닫는 방식(버튼·바깥 탭)과 무관하게 다시 뜨지 않게 먼저 기록한다.
    unawaited(PlayPrefs.instance.markBossIntroSeen());
    final keep = await showGameDialog<bool>(
      context,
      title: l.bossIntroTitle,
      icon: Icons.whatshot_rounded,
      iconWidget: gameIcon(
        'boss_challenge',
        size: 40,
        fallback: Icons.whatshot_rounded,
      ),
      content: Text(
        '${l.bossIntroBody}\n\n${l.bossIntroAuto}',
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.45),
      ),
      actions: [
        gameDialogButton(
          l.bossIntroTurnOff,
          popOnTap(context, false),
          primary: false,
        ),
        gameDialogButton(l.bossIntroKeepOn, popOnTap(context, true)),
      ],
    );
    if (keep != null) await PlayPrefs.instance.setAutoBoss(keep);
    _bossIntroShowing = false;
  }

  /// 보스에게서 **도망친다** — 사냥터로 돌아간다(사장님 지시 2026-09-20).
  ///
  /// 벌칙은 **쓰러진 것과 똑같다**: 사냥터 게이지(100마리)가 비워진다.
  /// ⚠️ 무벌칙으로 두면 "죽기 직전에 도망"이 늘 최적이라 쓰러짐 벌칙
  /// (§2.4, 2026-09-18)이 통째로 죽는다. 도망으로 아끼는 것은 **시간**이다 —
  /// 이길 수 없는 보스를 붙들고 체력이 다 닳기를 기다릴 필요가 없다.
  ///
  /// 게이지 100마리가 날아가므로 **반드시 확인을 받는다**.
  Future<void> _fleeBoss(AppLocalizations l) async {
    if (!_bossChallenge || _defeated) return;
    final ok = await showGameDialog<bool>(
      context,
      title: l.bossFleeTitle,
      icon: Icons.directions_run_rounded,
      content: Text(
        l.bossFleeDesc,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 13),
      ),
      actions: [
        gameDialogButton(
          l.actionCancel,
          popOnTap(context, false),
          primary: false,
        ),
        gameDialogButton(l.bossFlee, popOnTap(context, true)),
      ],
    );
    if (ok != true || !mounted || !_bossChallenge) return;
    _recordAbyssBossDamage();
    // 자동으로 건 도전에서 도망쳐도 진 것으로 센다(연패 멈춤 — 2026-10-09).
    final left = _isBoss ? _bossHpLeftPct() : null;
    final paused = _endBossChallengeLost();
    // 쓰러졌을 때(`_resumeAfterDefeat`)와 **같은 것을 되돌린다** — 게이지,
    // 서식지 자리, 팀 체력, 이월된 공격 게이지.
    unawaited(ref.read(saveControllerProvider.notifier).resetZoneKills());
    setState(() {
      _bossChallenge = false;
      _dying = false;
      _habitatIndex = 0;
      _healTeamFull();
      _enemyAtkAcc = 0;
      _spawn();
    });
    if (mounted) {
      showCenterToast(
        context,
        paused && left != null ? l.bossAutoPaused(left) : l.bossFled,
      );
    }
  }

  /// 보스전 동안 씬 **왼쪽 아래**에 뜨는 도망 버튼.
  ///
  /// 오른쪽 아래는 스킬 바 자리라 왼쪽에 둔다. 상시 노출이다(사장님 지시
  /// 2026-09-20) — 체력이 위험할 때만 띄우면, 정작 "이건 못 이기겠다"를
  /// 아는 시점(보스 체력이 안 깎일 때)에는 안 보인다.
  Widget _fleeButton(AppLocalizations l) => Positioned(
    left: 8,
    bottom: _kSkillBarRoom + 2,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _fleeBoss(l),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0x99101A0A),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0x66FFFFFF)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.directions_run_rounded,
              size: 15,
              color: Color(0xFFE0E0E0),
            ),
            const SizedBox(width: 4),
            Text(
              l.bossFlee,
              style: const TextStyle(
                color: Color(0xFFE0E0E0),
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _questAndResources(AppLocalizations l, SaveGame save) {
    final mcfg = _data.missionConfig;
    final missions = mcfg?.missions ?? const <MissionDef>[];
    return Container(
      width: 120,
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: const Color(0x88121A10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0x33FFFFFF)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              gameIcon(
                'mission',
                size: 15,
                fallback: Icons.assignment_rounded,
                color: _honey,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  l.missionsTitle,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _onScene,
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          // 한 번에 하나의 미션만 노출. 수집하면 다음 미션으로 순환.
          if (missions.isNotEmpty)
            KeyedSubtree(
              key: TourKeys.mission,
              child: _missionRow(
                l,
                save,
                mcfg!,
                missions[mcfg.activeIndex(save.missionClaims)],
              ),
            ),
          if (newbieToday(_data, save, _clock.now()) > 0)
            _questChip(
              // 다음에 할 일 하나(2026-12-27) — 받을 것이 있거나 오늘 몫을 다 했으면 창 이름.
              label:
                  newbieNextGoal(
                    _data,
                    save,
                    _clock.now(),
                  )?.desc[Localizations.localeOf(context).languageCode] ??
                  l.newbieTitle,
              icon: 'mission',
              fallback: Icons.flag_rounded,
              ready: newbieReady(_data, save, _clock.now()).isNotEmpty,
              onTap: () => showNewbieSheet(context),
            ),
          _todayEntry(l, save),
          // 길드 도움 요청은 한 줄로 모은다(2026-12-29 사장님 — 요청마다 알림이면 너무 잦다).
          if (ref.watch(guildHelpStatusProvider) case final h when h.count > 0)
            _questChip(
              label: l.guildHelpChip(h.count),
              icon: 'mission',
              fallback: Icons.volunteer_activism_rounded,
              ready: h.reward,
              onTap: () => showGuildHelpSheet(context, ref),
            ),
        ],
      ),
    );
  }

  /// "오늘 할 일" 버튼(2026-11-16 사장님) — 받을 것이 있으면 빨간 점.
  Widget _todayEntry(AppLocalizations l, SaveGame save) {
    return _questChip(
      label: l.todayTitle,
      icon: 'today',
      fallback: Icons.checklist_rounded,
      ready: todayItems(_data, save, _clock.now()).any((e) => e.ready),
      onTap: () => showTodaySheet(context, onBuffs: () => _showBuffSheet(l)),
    );
  }

  /// 미션 칸 아래 한 줄 버튼(오늘 할 일 · 신규 7일 미션) — 받을 것이 있으면 빨간 점.
  Widget _questChip({
    required String label,
    required String icon,
    required IconData fallback,
    required bool ready,
    required VoidCallback onTap,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: RedDotBadge(
        show: ready,
        bottom: -2,
        right: -2,
        size: 9,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
          decoration: BoxDecoration(
            color: ready ? const Color(0x33EBA52F) : const Color(0x22000000),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: ready ? _honey : const Color(0x22FFFFFF)),
          ),
          child: Row(
            children: [
              gameIcon(icon, size: 15, fallback: fallback, color: _honey),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _onScene,
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                    height: 1.15,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _missionRow(
    AppLocalizations l,
    SaveGame save,
    MissionConfig cfg,
    MissionDef def,
  ) {
    final run = _data.runConfig;
    // 강화 미션은 남은 강화 레벨로 줄어든다(2026-10-10) — 목표 0 = 깰 수 없음(무료 교체).
    final goal = missionGoal(save, def, run);
    final progress = save.missionProgressCount(def.id);
    final claimable = missionClaimable(save, def, run);
    final impossible = goal <= 0;
    final swapFree = missionSwapFree(save, def, run);
    // 젤리 미션은 하루 jellyPerDay 번까지(2026-10-10) — 다 받았으면 미리 알려 준다(받아도 젤리 없이 넘어간다).
    final jellyDone =
        def.reward == 'jelly' &&
        !missionJellyAvailable(
          save,
          def,
          dailyDateKey(ref.read(clockProvider).now()),
        );
    final canSwap = cfg.swapJelly > 0 && cfg.missions.length > 1;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        // 못 받는 미션을 누르면 **그 일을 하는 곳**으로 안내(2026-11-12 사장님 — "장비 제련"을 누르면 제련하는 곳으로).
        // 교체는 오른쪽 ⇄ 아이콘으로(2026-10-10 사장님 요청 — 깨기 어려운 미션을 젤리로 바꾼다). 무료 교체인 미션은 줄을 눌러도 교체.
        onTap: claimable
            ? () => _claimMission(l, def)
            : (swapFree && canSwap
                  ? () => _swapMission(l, save, cfg, def)
                  : () => _missionGuide(l, def)),
        // 받을 수 있으면 빨간 점도(2026-10-19 — 깜빡임만으로는 놓쳤다).
        child: RedDotBadge(
          show: claimable && !jellyDone,
          // 위 모서리는 사냥터 이름표가 덮는다(2026-10-20 에뮬 확인) — 아래 모서리에.
          bottom: -2,
          right: -2,
          size: 9,
          child: _PulseBox(
            // ⚠️ 깜빡임은 **스스로** 돌아야 한다. 예전엔 부모(_tapHint)의 값을 읽어
            //    계산했는데, 미션 목록은 바텀시트라 부모가 갱신돼도 다시 그려지지
            //    않아 한 프레임 값에 멈춰 있었다(=깜빡이지 않았다).
            // 오늘 젤리를 다 받은 젤리 미션은 깜빡이지 않는다 — 눌러도 빈손이다(2026-10-10 점검).
            active: claimable && !jellyDone,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    missionImage(
                      def.type,
                      size: 15,
                      fallback: Icon(
                        missionIcon(def.type),
                        color: _honey,
                        size: 11,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      // 잘리면("몬스터 …") 무슨 미션인지 모른다 — 줄여서 다 보여 준다.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          missionLabel(l, def.type),
                          style: const TextStyle(
                            color: _onScene,
                            fontWeight: FontWeight.w700,
                            fontSize: 10.5,
                          ),
                        ),
                      ),
                    ),
                    if (claimable)
                      dialogIcon(
                        'gift',
                        size: 15,
                        fallback: Icons.card_giftcard,
                      )
                    else if (canSwap)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _swapMission(l, save, cfg, def),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Icon(
                            Icons.swap_horiz_rounded,
                            size: 14,
                            color: swapFree ? _honey : const Color(0x99FFFFFF),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                if (swapFree && canSwap && !claimable)
                  Text(
                    l.missionSwapFreeShort,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _honey,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                if (!impossible)
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                            value: (progress / goal).clamp(0.0, 1.0),
                            minHeight: 4,
                            backgroundColor: const Color(0x33FFFFFF),
                            valueColor: const AlwaysStoppedAnimation(_honey),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${math.min(progress, goal)}/$goal',
                        style: const TextStyle(
                          color: Color(0xCCFFFFFF),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                if (jellyDone)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      l.missionJellyDoneShort,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0x99FFFFFF),
                        fontSize: 9.5,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 미션 교체 — 보상 없이 다음 미션으로(젤리 `swapJelly`, [missionSwapFree] 면 무료).
  /// 미션이 하라는 일을 하는 곳을 짚어 준다(2026-11-12 사장님 확정) — 강화 패널·보스 칸은 그 자리를 밝히고,
  /// 제련은 장비 탭으로 가서 모루를 밝힌다. 사냥은 화면을 두드리라는 안내만.
  Future<void> _missionGuide(AppLocalizations l, MissionDef def) async {
    switch (def.type) {
      case MissionType.buyUpgrades:
        await showTour(context, [
          (key: TourKeys.upgrades, text: l.missionGuideUpgrade),
        ]);
      case MissionType.killBosses || MissionType.reachStage:
        await showTour(context, [
          (key: TourKeys.stage, text: l.missionGuideBoss),
        ]);
      case MissionType.forgeItems:
        ref.read(tabIndexProvider.notifier).set(kEquipTabIndex);
        // 탭이 바뀌어 모루가 그려진 다음 프레임에 짚는다(아직 없으면 안내만).
        await Future<void>.delayed(const Duration(milliseconds: 350));
        if (!mounted) return;
        if (TourKeys.forge.currentContext != null) {
          await showTour(context, [
            (key: TourKeys.forge, text: l.missionGuideForge),
          ]);
        } else {
          showCenterToast(context, l.missionGuideForge);
        }
      case MissionType.killMonsters:
        showCenterToast(context, l.missionGuideHunt);
    }
  }

  Future<void> _swapMission(
    AppLocalizations l,
    SaveGame save,
    MissionConfig cfg,
    MissionDef def,
  ) async {
    final run = _data.runConfig;
    final next =
        cfg.missions[(cfg.activeIndex(save.missionClaims) + 1) %
            cfg.missions.length];
    final jelly = missionSwapCost(save, cfg, run);
    final body = jelly <= 0
        ? l.missionSwapImpossible(missionLabel(l, next.type))
        : l.missionSwapBody(
            missionLabel(l, def.type),
            missionLabel(l, next.type),
          );
    final bool ok;
    if (jelly > 0) {
      ok = await confirmJellySpend(
        context,
        title: l.missionSwapTitle,
        body: body,
        jelly: jelly,
        actionLabel: l.missionSwapAction,
      );
    } else {
      ok =
          await showGameDialog<bool>(
            context,
            title: l.missionSwapTitle,
            icon: Icons.swap_horiz_rounded,
            content: Text(
              body,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
            actions: [
              gameDialogButton(
                l.actionCancel,
                popOnTap(context, false),
                primary: false,
              ),
              gameDialogButton(l.missionSwapFree, popOnTap(context, true)),
            ],
          ) ==
          true;
    }
    if (!ok || !mounted) return;
    final err = await ref.read(saveControllerProvider.notifier).swapMission();
    if (!mounted) return;
    showCenterToast(context, switch (err) {
      null => l.missionSwapped,
      'not_enough_jelly' => l.notEnoughJelly,
      _ => l.missionSwapFailed,
    });
  }

  /// 미션 보상 수령 — **무엇을 받았는지 보여 준다**(실기 지적 2026-09-18).
  ///
  /// 예전엔 "완료!" 토스트뿐이라 골드인지 젤리인지 재료인지 알 수 없었다.
  /// 보상은 컨트롤러가 **실제로 준 값**을 그대로 보인다(사냥 분치·하루 젤리 한도 — 2026-10-10).
  Future<void> _claimMission(AppLocalizations l, MissionDef def) async {
    final got = await ref
        .read(saveControllerProvider.notifier)
        .claimMission(def.id);
    if (got == null || !mounted) return;
    AudioService.instance.sfxMission();
    // 성장물약(개체 등급 — 그날 첫 미션 1개). 보상 창과 따로 짧게 알린다.
    final potions = ref.read(saveControllerProvider.notifier).takeLastPotions();
    final potionLine = potions > 0 ? l.igPotionBought('$potions') : null;
    if (got.gold <= 0 && got.materials.isEmpty) {
      // 오늘 젤리 한도를 다 쓴 젤리 미션 — 젤리 없이 다음 미션으로 넘어갔다.
      // 물약 알림과 한 토스트로 합친다 — 따로 띄우면 바로 뒤 토스트가 물약 알림을 덮었다(2026-10-12 점검).
      final limit = l.missionJellyDoneToday('${def.jellyPerDay}');
      showCenterToast(
        context,
        potionLine == null ? limit : '$limit\n$potionLine',
      );
      return;
    }
    if (potionLine != null) showCenterToast(context, potionLine);
    await showRewardPopup(
      context,
      title: l.missionClaimedSnack,
      subtitle: missionLabel(l, def.type),
      iconWidget: missionImage(
        def.type,
        size: 30,
        fallback: Icon(missionIcon(def.type), color: _honey, size: 22),
      ),
      gold: got.gold,
      materials: got.materials,
    );
  }

  /// 흩어졌다가 캐릭터로 흡수되는 재화 알갱이 1개를 배치한다.
  Widget _buildPickup(_Pickup pk, double ex, double ey, double cx, double cy) {
    final t = (pk.age / pk.life).clamp(0.0, 1.0);
    final ease = t * t; // 후반 가속(흡수)
    final sx = ex + pk.scatterX;
    final sy = ey + pk.scatterY;
    // 초반엔 살짝 더 떨어졌다가(중력) 캐릭터 발밑으로 끌려간다.
    final drop = math.sin(t * math.pi) * 10;
    final x = sx + (cx - sx) * ease;
    final y = sy + (cy - sy) * ease + drop;
    final opacity = t < 0.85 ? 1.0 : (1 - (t - 0.85) / 0.15);
    return Positioned(
      left: x - 9,
      top: y - 9,
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: Transform.scale(
          scale: 1.0 - t * 0.35,
          child: Text(
            pk.glyph,
            style: TextStyle(
              fontSize: 17,
              shadows: [
                Shadow(color: pk.color.withValues(alpha: 0.9), blurRadius: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 화면 중앙에서 크게, 시작 시 1회 + 60초마다 나타나는 손가락 탭 아이콘.
  Widget _buildTapHint() {
    const showDur = 1.9; // 노출 지속(초)
    final ph = _tapHint % 60.0;
    if (ph > showDur) return const SizedBox.shrink();
    final local = ph / showDur; // 0..1
    // 노출 구간 동안 두 번 누르는 동작.
    final press = 0.5 - 0.5 * math.cos(local * 4 * math.pi);
    final opacity = local < 0.12
        ? local / 0.12
        : (local > 0.85 ? (1 - local) / 0.15 : 1.0);
    return IgnorePointer(
      child: Center(
        child: Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 84 + press * 34,
                height: 84 + press * 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.55 * (1 - press)),
                    width: 3.5,
                  ),
                ),
              ),
              Transform.translate(
                offset: Offset(0, press * 8),
                child: Transform.scale(
                  scale: 1.0 - press * 0.2,
                  child: const Icon(
                    Icons.touch_app_rounded,
                    color: Colors.white,
                    size: 76,
                    shadows: [Shadow(color: Colors.black87, blurRadius: 10)],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 장착한 애완펫들을 캐릭터 뒤에서 살짝 떠서 따라다니게 렌더.
  Widget _petFollowers() {
    final save = ref.read(saveControllerProvider).requireValue;
    if (save.equippedBugIds.isEmpty) return const SizedBox.shrink();
    final cfg = _data.petConfig;
    final now = _clock.now().toUtc();
    // 캐릭터(x≈-0.55) 뒤(더 왼쪽) 3자리.
    const spots = <(Alignment, double)>[
      (Alignment(-0.82, 0.98), 30),
      (Alignment(-0.94, 0.90), 26),
      (Alignment(-0.72, 0.86), 24),
    ];
    final followers = <Widget>[];
    for (var i = 0; i < save.equippedBugIds.length && i < 3; i++) {
      IndividualBug? bug;
      for (final b in save.bugs) {
        if (b.id == save.equippedBugIds[i]) {
          bug = b;
          break;
        }
      }
      if (bug == null) continue;
      final sp = _data.speciesById[bug.speciesId];
      if (sp == null) continue;
      final stage = cfg == null
          ? bug.stage
          : effectiveStage(bug.stage, bug.stageSince, now, cfg);
      final (align, size) = spots[i];
      // ⚠️ 지역 변수로 뽑는다 — 클로저 안에서는 `bug` 의 null 승격이 풀린다.
      final bugId = bug.id;
      final down = _petDown[bugId];
      // 쓰러진 곤충은 **부유를 멈추고 누워** 있는다 — 움직이면 살아 있는
      // 것처럼 보여 "왜 얘만 안 때리지"가 된다.
      final bob = down != null ? 0.0 : math.sin(_tapHint * 3 + i * 2.1) * 4;
      final attacker = _split?.pets.where((x) => x.bugId == bugId).firstOrNull;
      final maxHp = attacker == null ? 0.0 : _petMaxHp(attacker);
      final hpFrac = maxHp <= 0
          ? 1.0
          : ((_petHp[bugId] ?? maxHp) / maxHp).clamp(0.0, 1.0);
      followers.add(
        Align(
          alignment: align,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            // 캐릭터를 따라 움직이던 것을 **자기 타격**에 반응하게 바꾼다.
            // 캐릭터 펄스를 그대로 쓰면 곤충이 자기 리듬으로 때리는 게
            // 화면에 안 보인다.
            child: Transform.translate(
              offset: Offset((_petPulse[bug.id] ?? 0) * 14, bob),
              child: Opacity(
                // 쓰러졌으면 흐리게. 피격 순간엔 잠깐 밝아진다.
                opacity: down != null ? 0.34 : 0.92,
                child: stage == LifeStage.adult
                    ? bugPoseImage(
                        bug.speciesId,
                        (_petPulse[bug.id] ?? 0) > 0.12
                            ? BugPose.attack
                            : BugPose.idle,
                        sex: bug.sex,
                        size: size,
                        fallback: bugAvatar(sp, size: size - 4),
                        skin: bugView(ref.watch(skinOfProvider), bug),
                      )
                    : bugStageImage(
                        bug.speciesId,
                        stage,
                        sex: bug.sex,
                        size: size,
                        fallback: bugAvatar(sp, size: size),
                        skin: bugView(ref.watch(skinOfProvider), bug),
                      ),
              ),
            ),
          ),
        ),
      );
      // 곤충 체력바 — 그림 **바로 위**에 아주 얇게. 안 보이면 왜 갑자기
      // 안 때리는지 알 수 없고, 크게 그리면 셋이 화면을 잡아먹는다.
      if (maxHp > 0) {
        followers.add(
          Align(
            alignment: Alignment(align.x, align.y - 0.055),
            child: Padding(
              padding: EdgeInsets.only(bottom: 16 + size * 0.62),
              child: down != null
                  // 남은 시간을 숫자로 준다 — "언제 일어나지"가 유일한 질문이다.
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xCC1A1A1A),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0x88FF8A80)),
                      ),
                      child: Text(
                        '${down.ceil()}',
                        style: const TextStyle(
                          color: Color(0xFFFF8A80),
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    )
                  : SizedBox(
                      width: size * 0.8,
                      height: 3,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: hpFrac,
                          minHeight: 3,
                          backgroundColor: const Color(0x66000000),
                          valueColor: AlwaysStoppedAnimation(
                            hpFrac > 0.35
                                ? const Color(0xFF81C784)
                                : const Color(0xFFFF7043),
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        );
      }
    }
    return Stack(children: followers);
  }

  // ── 다이얼로그/시트 ──────────────────────────────────────────

  /// 편지함 = 일일보상(점심/저녁) + 깜짝선물. 현재 로컬 시각·수령 이력으로 상태 표시.
  Future<void> _showMail(AppLocalizations l) {
    // 편지함을 열 때 운영 우편을 다시 받는다 — 플레이 중 발송된 보상이
    // 앱을 껐다 켜야 보이면 "안 왔다"는 문의가 된다.
    ref.invalidate(serverMailProvider);
    return showModalBottomSheet<void>(
      context: context,
      // 일일보상 + 선물이 쌓이면 기본 시트 높이를 넘는다 — 스크롤 없이는
      // 맨 아래(깜짝선물 섹션)가 하단 바 뒤로 잘려 안 보였다.
      isScrollControlled: true,
      backgroundColor: const Color(0xF2141F0E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.72,
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: Consumer(
          builder: (ctx, r, _) {
            final save = r.watch(saveControllerProvider).requireValue;
            final daily = _data.dailyConfig;
            final now = _clock.now();
            final today = dailyDateKey(now);
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      dialogIcon(
                        'mail',
                        size: 22,
                        fallback: Icons.mail_rounded,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        l.mailTitle,
                        style: const TextStyle(
                          color: _onScene,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                      const Spacer(),
                      const SheetCloseButton(),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l.mailDailyTitle,
                    style: const TextStyle(
                      color: kHoney,
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (daily == null || daily.rewards.isEmpty)
                    Text(
                      l.mailEmpty,
                      style: const TextStyle(color: Color(0xB3FFFFFF)),
                    )
                  else
                    for (final rw in daily.rewards)
                      _dailyMailRow(ctx, r, l, save, rw, now, today),
                  const SizedBox(height: 6),
                  Text(
                    l.giftSectionTitle,
                    style: const TextStyle(
                      color: kHoney,
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ..._giftSection(ctx, r, l, save),
                  ..._serverMailSection(ctx, r, l),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// 운영 우편(점검 보상·이벤트 지급). 서버가 보낸 것만 뜨고, 없으면 통째로 숨긴다.
  ///
  /// 수령은 **서버가 확정**한다 — 앱이 재화를 직접 더하면 다음 업로드에서
  /// 골드 급증 상한에 걸려 정당한 보상이 잘린다.
  List<Widget> _serverMailSection(
    BuildContext ctx,
    WidgetRef r,
    AppLocalizations l,
  ) {
    final mails = r.watch(serverMailProvider).value ?? const <ServerMail>[];
    if (mails.isEmpty) return const [];
    return [
      const SizedBox(height: 14),
      Text(
        l.mailNoticeSection,
        style: const TextStyle(
          color: kHoney,
          fontWeight: FontWeight.w700,
          fontSize: 11.5,
        ),
      ),
      const SizedBox(height: 10),
      // 2통 이상이면 한 번에 — 보상 팝업을 통마다 닫게 하는 건 노동이다.
      // 글만 있는 우편(운영자 답변)은 빼고 센다 — 일괄 수령에 휩쓸리면 읽기도 전에 사라진다.
      if (mails.where((m) => !m.textOnly).length >= 2)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () async {
                var gold = 0;
                final mats = <MaterialKind, int>{};
                var got = 0;
                for (final m in List<ServerMail>.from(
                  mails.where((m) => !m.textOnly),
                )) {
                  final res = await r
                      .read(rewardClaimerProvider)
                      .claimMail(m.id);
                  if (res != RedeemResult.ok) continue;
                  got++;
                  gold += m.gold;
                  if (m.jelly > 0) {
                    mats[MaterialKind.jelly] =
                        (mats[MaterialKind.jelly] ?? 0) + m.jelly;
                  }
                  if (m.chitin > 0) {
                    mats[MaterialKind.chitin] =
                        (mats[MaterialKind.chitin] ?? 0) + m.chitin;
                  }
                  if (m.mineral > 0) {
                    mats[MaterialKind.mineral] =
                        (mats[MaterialKind.mineral] ?? 0) + m.mineral;
                  }
                  if (m.sap > 0) {
                    mats[MaterialKind.sap] =
                        (mats[MaterialKind.sap] ?? 0) + m.sap;
                  }
                }
                if (!ctx.mounted || got == 0) return;
                AudioService.instance.sfxReward();
                // 합산 한 번만 보여준다 — 통마다 팝업이면 일괄의 의미가 없다.
                await showRewardPopup(
                  ctx,
                  title: l.mailClaimAll,
                  subtitle: l.rewardGained,
                  iconWidget: dialogIcon('reward'),
                  gold: gold,
                  materials: mats,
                );
              },
              icon: const Icon(Icons.done_all_rounded, size: 17),
              label: Text(l.mailClaimAll),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF3E7D4F),
              ),
            ),
          ),
        ),
      for (final m in mails) _serverMailRow(ctx, r, l, m),
    ];
  }

  /// 운영 우편 전문. 본문 상한이 1000자라 스크롤로 감싼다.
  Future<void> _showMailBody(
    BuildContext context,
    AppLocalizations l,
    ServerMail m,
  ) {
    return showDialog<void>(
      context: context,
      barrierColor: const Color(0xAA000000),
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xF21F2E13),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xAA5FA8D3), width: 1.5),
        ),
        title: Text(
          _mailTitle(l, m.title),
          style: const TextStyle(
            color: _onScene,
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
        content: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.5,
          ),
          child: SingleChildScrollView(
            child: SelectableText(
              _mailBody(l, m.body),
              style: const TextStyle(
                color: Color(0xE6FFFFFF),
                fontSize: 13,
                height: 1.45,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l.actionClose),
          ),
        ],
      ),
    );
  }

  Widget _serverMailRow(
    BuildContext ctx,
    WidgetRef r,
    AppLocalizations l,
    ServerMail m,
  ) {
    final parts = <String>[
      if (m.gold > 0) '💰${formatCompact(m.gold)}',
      if (m.jelly > 0) '${l.curJelly} ${m.jelly}',
      if (m.chitin + m.mineral + m.sap > 0) 'mat',
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0x2255AACC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xAA5FA8D3)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.campaign_rounded,
              color: Color(0xFFBFE3F5),
              size: 24,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _mailTitle(l, m.title),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _onScene,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                  // 본문은 두 줄로 줄여 보이고, 잘렸으면 눌러서 전문을 연다.
                  // 예전엔 잘린 뒤를 볼 방법이 없어 첫 문장만 읽혔다.
                  if (m.body.isNotEmpty)
                    LayoutBuilder(
                      builder: (_, box) {
                        const style = TextStyle(
                          color: Color(0xB3FFFFFF),
                          fontSize: 11,
                        );
                        final clipped = (TextPainter(
                          text: TextSpan(
                            text: _mailBody(l, m.body),
                            style: style,
                          ),
                          maxLines: 2,
                          textDirection: Directionality.of(ctx),
                          textScaler: MediaQuery.textScalerOf(ctx),
                        )..layout(maxWidth: box.maxWidth)).didExceedMaxLines;
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: clipped
                              ? () => _showMailBody(ctx, l, m)
                              : null,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _mailBody(l, m.body),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: style,
                              ),
                              if (clipped)
                                Text(
                                  '${l.mailReadMore} ›',
                                  style: const TextStyle(
                                    color: Color(0xFFBFE3F5),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  if (parts.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: _rewardLine(
                        gold: m.gold,
                        jelly: m.jelly,
                        mats: {
                          MaterialKind.chitin: m.chitin,
                          MaterialKind.mineral: m.mineral,
                          MaterialKind.sap: m.sap,
                        },
                        style: const TextStyle(
                          color: Color(0xFFFFE9A8),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: () async {
                // 글만 있는 우편은 전문을 먼저 보여 주고, 닫으면 읽음 처리한다 —
                // 두 줄 미리보기만 보고 누르면 나머지를 영영 못 읽는다.
                if (m.textOnly) {
                  await _showMailBody(ctx, l, m);
                  if (!ctx.mounted) return;
                }
                final res = await r.read(rewardClaimerProvider).claimMail(m.id);
                if (!ctx.mounted) return;
                if (res == RedeemResult.ok && m.textOnly) {
                  // 보상 없는 글(운영자 답변) — 빈 보상 팝업을 띄우지 않는다.
                  return;
                } else if (res == RedeemResult.ok) {
                  AudioService.instance.sfxReward();
                  await showRewardPopup(
                    ctx,
                    title: m.title,
                    subtitle: l.rewardGained,
                    icon: Icons.campaign_rounded,
                    gold: m.gold,
                    materials: m.materials,
                  );
                } else {
                  showCenterToast(ctx, _redeemMessage(l, res));
                }
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF3E7D4F),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              child: Text(m.textOnly ? l.mailConfirm : l.mailClaim),
            ),
          ],
        ),
      ),
    );
  }

  /// 수령·코드 실패 사유 → 안내 문구. 실패를 뭉뚱그리지 않는다.
  String _redeemMessage(AppLocalizations l, RedeemResult r) => switch (r) {
    RedeemResult.ok => l.giftCodeOk,
    RedeemResult.badCode => l.giftCodeBad,
    RedeemResult.expired => l.giftCodeExpired,
    RedeemResult.exhausted => l.giftCodeExhausted,
    RedeemResult.alreadyUsed => l.giftCodeUsed,
    RedeemResult.failed => l.giftCodeFailed,
  };

  List<Widget> _giftSection(
    BuildContext ctx,
    WidgetRef r,
    AppLocalizations l,
    SaveGame save,
  ) {
    final now = _clock.now().toUtc();
    final gifts = save.gifts.where((g) => !g.isExpired(now)).toList()
      ..sort((a, b) => a.expiry.compareTo(b.expiry));
    if (gifts.isEmpty) {
      return [
        Text(
          l.giftNone,
          style: const TextStyle(color: Color(0x99FFFFFF), fontSize: 12),
        ),
      ];
    }
    return [for (final g in gifts) _giftMailRow(ctx, r, l, g, now)];
  }

  Widget _giftMailRow(
    BuildContext ctx,
    WidgetRef r,
    AppLocalizations l,
    GiftMail g,
    DateTime now,
  ) {
    final rem = g.expiry.difference(now);
    final h = rem.inHours;
    final m = rem.inMinutes % 60;
    final timeStr = h > 0 ? l.durationHm(h, m) : l.durationM(m);
    // 2배는 **받기 전에** 묻는다.
    //
    // 예전엔 1배로 먼저 주고 나서 "한 번 더"를 로컬로 얹었는데, 수령이 서버
    // 경로라 **서버가 돌려준 세이브를 그대로 채택**하면서 로컬로 올려 둔 무료
    // 횟수가 통째로 날아갔다(업로드 주기 60초). 그래서 하루 1회 제한이 사실상
    // 없었고 선물이 매번 2배로 나갔다(2026-09-12 사장님 지적).
    // 이제 배수는 **서버가 판정하고 센다** — 앱은 묻기만 한다.
    Future<void> claimGiftFlow() async {
      final notifier = r.read(saveControllerProvider.notifier);
      final canDouble = notifier.canDoubleGift();
      // 그날 첫 2배에만 젤리가 붙는다 — **받기 전에** 재 둔다(받고 나면 횟수가 올라간다).
      final jellyPending = canDouble && notifier.hasGiftDoubleJelly();
      final giftCfg = r.read(gameDataProvider).value?.giftConfig;
      var wantDouble = false;
      if (canDouble) {
        final more = await showGameDialog<bool>(
          ctx,
          title: l.giftAdMoreTitle,
          iconWidget: dialogIcon('gift'),
          // 이 다이얼로그가 곧 패스 광고판이다 — "1회뿐"과 "패스면 무제한"을
          // 받는 순간에 같이 보여준다(2026-08-20 문구·강조 사장님 지시).
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l.giftAdMoreBody,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xD9FFFFFF),
                  fontSize: 13.5,
                  height: 1.4,
                ),
              ),
              if (jellyPending && giftCfg != null) ...[
                const SizedBox(height: 8),
                Text(
                  l.giftDoubleJellyLine(
                    giftCfg.doubleJellyMin,
                    giftCfg.doubleJellyMax,
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF9CE37D),
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    height: 1.35,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Text(
                l.giftAdMoreFreeLine,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w900,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0x33EBA52F),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  l.giftAdMorePassLine,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: kHoney,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w900,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            gameDialogButton(
              l.giftAdMoreLater,
              () => Navigator.pop(ctx, false),
              primary: false,
            ),
            gameDialogButton(l.giftAdMoreYes, () => Navigator.pop(ctx, true)),
          ],
        );
        wantDouble = more == true;
        if (!ctx.mounted) return;
      }
      final ok = await notifier.claimGift(g.id, doubled: wantDouble);
      if (!ok || !ctx.mounted) return;
      // 배수는 선물마다 다르다(2~4) — **몇 배 받았는지 제목에 넣는다.**
      // "2배 획득"으로 고정하면 4배를 받아도 2배라고 말하는 셈이다.
      final cfg = giftCfg;
      final mult = wantDouble
          ? (cfg?.multiplierFor(g.id) ?? cfg?.adMultiplier ?? 2)
          : 1;
      final bonusJelly = wantDouble && jellyPending
          ? (cfg?.doubleJellyFor(g.id) ?? 0)
          : 0;
      await showRewardPopup(
        ctx,
        title: wantDouble ? l.giftDoubledMult('$mult') : l.giftClaimedSnack,
        iconWidget: dialogIcon('reward'),
        subtitle: l.rewardGained,
        gold: g.gold * mult,
        materials:
            {
              for (final e in g.materials.entries)
                e.key:
                    e.value *
                    (wantDouble
                        ? (cfg?.multiplierForMaterial(g.id, e.key) ?? mult)
                        : 1),
            }..update(
              MaterialKind.jelly,
              (v) => v + bonusJelly,
              ifAbsent: () => bonusJelly,
            ),
      );
      if (!ctx.mounted || canDouble) return;
      // 무료 2배를 다 썼으면 **패스를 안내한다**. 이미 뜬 보상은 1배로 받았으니
      // 손해는 없다 — 여기서 막는 건 덤뿐이고, 계속 2배로 받는 것이 패스의 값어치다.
      {
        final capAction = await showGameDialog<_CapAction>(
          ctx,
          title: l.giftDoubleCapTitle,
          iconWidget: dialogIcon('gift', size: 40),
          content: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0x33EBA52F),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              l.giftDoubleCapBody,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: kHoney,
                fontSize: 14.5,
                fontWeight: FontWeight.w900,
                height: 1.4,
              ),
            ),
          ),
          // [패스 구입하기] = 결제창 바로 / [닫기] = 상점 탭으로
          // (2026-08-20 사장님 재확인 — 어느 쪽을 눌러도 패스 앞에 서게 한다.
          //  그냥 빠져나가는 길은 바깥 탭·뒤로가기로 남아 있다.)
          actions: [
            gameDialogButton(
              l.actionClose,
              () => Navigator.pop(ctx, _CapAction.shop),
              primary: false,
            ),
            gameDialogButton(
              l.giftBuyPassBtn,
              () => Navigator.pop(ctx, _CapAction.buy),
            ),
          ],
        );
        if (!ctx.mounted || capAction == null) return;
        // ⚠️ 편지함 시트도 같이 닫는다 — 탭만 바꾸면 상점 **위에** 시트가
        // 그대로 떠 있어 이동한 게 안 보인다(실기 지적 2026-08-20).
        Navigator.of(ctx).pop();
        r.read(tabIndexProvider.notifier).set(kShopTabIndex);
        if (capAction == _CapAction.buy) {
          // 곤충학자 패스 결제창을 바로 연다(간판 패스 — 자동수령+2배가 이 값어치다).
          final data = r.read(gameDataProvider).value;
          final pass = data?.iapConfig?.products
              .where((p) => p.id == 'idle_pass')
              .firstOrNull;
          if (pass != null) {
            final outcome = await r.read(iapServiceProvider).buy(pass);
            if (!mounted) return;
            if (outcome == PurchaseOutcome.success) {
              showCenterToast(
                context,
                l.storeBought(
                  pass.name?.resolve(
                        Localizations.localeOf(context).languageCode,
                      ) ??
                      pass.id,
                ),
              );
            }
          }
        }
        return;
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0x33EBA52F),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _honey),
        ),
        child: Row(
          children: [
            dialogIcon('gift', size: 28, fallback: Icons.card_giftcard_rounded),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _rewardLine(
                    gold: g.gold,
                    jelly: g.jelly,
                    mats: {
                      MaterialKind.chitin: g.chitin,
                      MaterialKind.mineral: g.mineral,
                      MaterialKind.sap: g.sap,
                    },
                    style: const TextStyle(
                      color: _onScene,
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                    ),
                  ),
                  Text(
                    l.giftExpiresIn(timeStr),
                    style: const TextStyle(
                      color: Color(0xCCFFFFFF),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 104,
              height: 40,
              child: FilledButton(
                onPressed: claimGiftFlow,
                style: FilledButton.styleFrom(
                  backgroundColor: kHoney,
                  foregroundColor: kHoneyInk,
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 40),
                ),
                child: Text(
                  l.giftClaim,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _dailySlotLabel(AppLocalizations l, String id) => switch (id) {
    'lunch' => l.dailyLunch,
    'dinner' => l.dailyDinner,
    _ => id,
  };

  Widget _dailyMailRow(
    BuildContext ctx,
    WidgetRef r,
    AppLocalizations l,
    SaveGame save,
    DailyReward rw,
    DateTime now,
    String today,
  ) {
    final claimedToday = save.dailyClaimedDate(rw.id) == today;
    final unlocked = now.hour >= rw.hour;
    final claimable =
        unlocked &&
        (!claimedToday || save.dailyClaims[dailyBonusKey(rw.id)] != today);
    // 보상 요약 — 정액과 사냥 분치 중 큰 쪽(2026-10-08). 수령도 같은 값을 쓴다.
    final amt = r.read(saveControllerProvider.notifier).dailyRewardAmount(rw);
    // "한 번 더 받기"(+1배) — 받은 직후 제안 창에서, 또는 "나중에"를 눌렀으면 이 줄의 버튼에서(2026-10-19 —
    // 예전엔 제안 창을 닫으면 그날 다시 받을 곳이 없었다).
    final bonusLeft =
        claimedToday && save.dailyClaims[dailyBonusKey(rw.id)] != today;
    Future<void> claimBonus() async {
      final notifier = r.read(saveControllerProvider.notifier);
      if (!await watchAdForReward(ctx, r, l)) return;
      if (!ctx.mounted) return;
      if (!await notifier.claimDaily(rw, bonus: true)) return;
      if (!ctx.mounted) return;
      await showRewardPopup(
        ctx,
        title: l.giftDoubledSnack,
        iconWidget: dialogIcon('reward'),
        subtitle: l.rewardGained,
        icon: Icons.play_circle_fill_rounded,
        gold: amt.gold,
        materials: amt.materials,
      );
    }

    // 그냥 받기(1배) → 수령 후 "광고 보고 한 번 더 받기" 제안 → 수락 시 +1배.
    Future<void> claimDailyThenOffer() async {
      final notifier = r.read(saveControllerProvider.notifier);
      final ok = await notifier.claimDaily(rw);
      if (!ok || !ctx.mounted) return;
      await showRewardPopup(
        ctx,
        title: l.dailyRewardSnack,
        subtitle: l.rewardGained,
        iconWidget: gameIcon(
          rw.id == 'lunch' ? 'daily_lunch' : 'daily_dinner',
          size: 34,
          fallback: rw.id == 'lunch'
              ? Icons.wb_sunny_rounded
              : Icons.nightlight_round,
        ),
        gold: amt.gold,
        materials: amt.materials,
      );
      if (!ctx.mounted) return;
      final more = await showGameDialog<bool>(
        ctx,
        title: l.giftAdMoreTitle,
        iconWidget: dialogIcon('gift'),
        content: Text(
          l.dailyMoreBody,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xD9FFFFFF),
            fontSize: 13.5,
            height: 1.4,
          ),
        ),
        actions: [
          gameDialogButton(
            l.actionClose,
            () => Navigator.pop(ctx, false),
            primary: false,
          ),
          gameDialogButton(l.dailyClaimMore, () => Navigator.pop(ctx, true)),
        ],
      );
      if (more == true && ctx.mounted) await claimBonus();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: claimable ? const Color(0x33EBA52F) : const Color(0x22000000),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: claimable ? _honey : const Color(0x22FFFFFF),
          ),
        ),
        child: Row(
          children: [
            gameIcon(
              rw.id == 'lunch' ? 'daily_lunch' : 'daily_dinner',
              size: 28,
              fallback: rw.id == 'lunch'
                  ? Icons.wb_sunny_rounded
                  : Icons.nightlight_round,
              color: const Color(0xFFFFD977),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _dailySlotLabel(l, rw.id),
                    style: const TextStyle(
                      color: _onScene,
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                    ),
                  ),
                  _rewardLine(
                    gold: amt.gold,
                    jelly: rw.jelly,
                    mats: {
                      for (final e in amt.materials.entries)
                        if (e.key != MaterialKind.jelly) e.key: e.value,
                    },
                    style: const TextStyle(
                      color: Color(0xCCFFFFFF),
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // 받음·잠김 문구도 **버튼과 같은 폭**을 차지한다 — 폭이 다르면
            // 왼쪽 보상 문구의 줄바꿈 지점이 카드마다 달라진다.
            if (bonusLeft)
              SizedBox(
                width: 104,
                height: 40,
                child: FilledButton(
                  onPressed: claimBonus,
                  style: FilledButton.styleFrom(
                    backgroundColor: kHoney,
                    foregroundColor: kHoneyInk,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 40),
                  ),
                  child: Text(
                    l.dailyClaimMore,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              )
            else if (claimedToday)
              SizedBox(
                width: 104,
                height: 40,
                child: Center(
                  child: Text(
                    l.dailyClaimedToday,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0x88FFFFFF),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              )
            else if (!unlocked)
              SizedBox(
                width: 104,
                height: 40,
                child: Center(
                  child: Text(
                    l.dailyLockedUntil(rw.hour),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0x99FFFFFF),
                      fontSize: 11.5,
                    ),
                  ),
                ),
              )
            else
              // 깜짝선물 '받기'와 **같은 상자**(104x40). 크기가 다르면 두 카드가
              // 같은 목록에 붙어 있을 때 줄이 어긋나 보인다(실기 지적).
              SizedBox(
                width: 104,
                height: 40,
                child: FilledButton(
                  onPressed: claimDailyThenOffer,
                  style: FilledButton.styleFrom(
                    backgroundColor: kHoney,
                    foregroundColor: kHoneyInk,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 40),
                  ),
                  child: Text(
                    l.dailyClaim,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// 설정창 사운드 섹션 — 배경음/효과음 on-off + 볼륨(설정은 로컬 저장).
  Widget _audioSettings(AppLocalizations l) =>
      ValueListenableBuilder<AudioSettings>(
        valueListenable: AudioService.instance.settings,
        builder: (context, s, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text(
                l.settingsSound,
                style: const TextStyle(
                  color: kHoney,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
            _audioRow(
              'set_bgm',
              Icons.music_note_rounded,
              l.settingsBgm,
              s.bgmOn,
              (v) => AudioService.instance.setBgmOn(v),
              s.bgmVol,
              (v) => AudioService.instance.setBgmVol(v),
            ),
            _audioRow(
              'set_sfx',
              Icons.graphic_eq_rounded,
              l.settingsSfx,
              s.sfxOn,
              (v) => AudioService.instance.setSfxOn(v),
              s.sfxVol,
              (v) => AudioService.instance.setSfxVol(v),
            ),
            // 진동(2026-10-21) — 세기 조절이 없어 켜기/끄기만.
            Row(
              children: [
                gameIcon(
                  'set_vibration',
                  size: 24,
                  fallback: Icons.vibration_rounded,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l.settingsHaptic,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                ),
                Switch(
                  value: s.hapticOn,
                  onChanged: (v) => AudioService.instance.setHapticOn(v),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _audioRow(
    String art,
    IconData icon,
    String label,
    bool on,
    ValueChanged<bool> onToggle,
    double vol,
    ValueChanged<double> onVol,
  ) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        children: [
          gameIcon(art, size: 24, fallback: icon),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
              ),
            ),
          ),
          Switch(value: on, onChanged: onToggle),
        ],
      ),
      Slider(
        value: vol.clamp(0.0, 1.0),
        activeColor: kHoney,
        onChanged: on ? onVol : null,
      ),
    ],
  );

  /// 선물코드 입력. 지급은 서버가 확정하고 앱은 결과 세이브를 채택한다.
  void _showGiftCode(AppLocalizations l) {
    final ctrl = TextEditingController();
    var busy = false;
    showGameDialog<void>(
      context,
      title: l.giftCodeTitle,
      iconWidget: dialogIcon('gift_code'),
      content: StatefulBuilder(
        builder: (ctx, setLocal) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l.giftCodeHint,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xB3FFFFFF),
                fontSize: 12.5,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              maxLength: 32,
              enabled: !busy,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
              decoration: InputDecoration(
                counterText: '',
                hintText: l.giftCodeField,
                hintStyle: const TextStyle(color: Color(0x66FFFFFF)),
                filled: true,
                fillColor: const Color(0x22000000),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0x33FFFFFF)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: busy
                    ? null
                    : () async {
                        final code = ctrl.text.trim();
                        if (code.isEmpty) return;
                        setLocal(() => busy = true);
                        final res = await ref
                            .read(rewardClaimerProvider)
                            .redeemCode(code);
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        if (res == RedeemResult.ok) {
                          AudioService.instance.sfxReward();
                        }
                        if (mounted) {
                          showCenterToast(context, _redeemMessage(l, res));
                        }
                      },
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF3E7D4F),
                ),
                child: Text(busy ? l.giftCodeChecking : l.giftCodeSubmit),
              ),
            ),
          ],
        ),
      ),
      actions: [
        gameDialogButton(l.actionClose, popOnTap(context), primary: false),
      ],
    );
  }

  void _showSettings(AppLocalizations l) {
    // 실기에서 어떤 빌드로 켰는지(온라인 Supabase / 로컬) 바로 확인.
    final online = ref.read(pvpBackendProvider).isRemote;
    // 권위 서버 연결 여부는 Supabase 연결과 별개다 — GAME_SERVER_URL 이
    // 주입돼야 붙는다. 실기 검증 때 "지금 서버 경로로 도는가"를 눈으로 본다.
    final serverAuthority = ref.read(gameServerProvider).available;
    showGameDialog<void>(
      context,
      title: l.settingsTitle,
      iconWidget: gameIcon(
        'home_settings',
        size: 34,
        fallback: Icons.settings_rounded,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 개발자 모드는 **릴리즈만** 숨긴다. 예전엔 kDebugMode 전용이라
          // 폰에 넣는 profile 빌드(.dev)에서 열리지 않아 확인을 못 했다.
          if (!kReleaseMode) ...[
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _showDevTools(l);
                },
                icon: const Icon(Icons.build, size: 18),
                label: const Text('개발자 모드'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF2E6DA4),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          // 공략집 — 오행·기질·특성 등 용어 설명(2026-10-01 사장님 요청).
          // 버튼이 창 폭을 꽉 채워 바깥(-3)에 붙인 점이 창 가장자리에 잘렸다(2026-10-22 사장님) —
          // 버튼 안쪽 오른쪽 위 끝에 둔다(버튼 둘레 터치 여백 4px 만큼 들인다).
          RedDotBadge(
            show: !ref.read(guideSeenProvider),
            top: 6,
            right: 6,
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  ref.read(guideSeenProvider.notifier).markSeen();
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const GuideScreen(),
                    ),
                  );
                },
                icon: gameIcon(
                  'set_guide',
                  size: 24,
                  fallback: Icons.menu_book_rounded,
                ),
                label: Text(l.guideTitle),
                style: OutlinedButton.styleFrom(
                  foregroundColor: kHoney,
                  side: const BorderSide(color: Color(0x55EBA52F)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _audioSettings(l),
          const SizedBox(height: 10),
          _LanguageSection(
            // 창이 열린 채면 제목·버튼이 옛 언어로 남는다 — 새 언어로 다시 연다.
            onChanged: () {
              Navigator.pop(context);
              Future<void>.delayed(const Duration(milliseconds: 300), () {
                if (mounted) _showSettings(AppLocalizations.of(context));
              });
            },
          ),
          const SizedBox(height: 10),
          if (_config.zoneMode) ...[
            const _GameplaySection(),
            const SizedBox(height: 10),
          ],
          const _NotifySection(),
          // ⚠️ "게임 데이터 초기화" 버튼을 여기 두지 말 것.
          //    확인 다이얼로그가 있어도 **되돌릴 수 없고**, 초기화된 세이브가
          //    60초 안에 서버로 올라가 서버 백업까지 덮는다(무료 플랜은 백업이
          //    없어 복구 수단이 전무하다). 실제로 잘못 눌러 진행도를 통째로 잃는
          //    사고가 났다. 초기화는 개발자 도구(_devTools)에만 둔다.
          // ── 계정(구글 로그인) ──
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                _showAccount(l);
              },
              icon: gameIcon(
                'set_account',
                size: 24,
                fallback: Icons.account_circle_rounded,
                color: const Color(0xFF9BE38B),
              ),
              label: Text(
                ref.read(authServiceProvider).accountLabel ?? l.accountTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF9BE38B),
                side: const BorderSide(color: Color(0x559BE38B)),
              ),
            ),
          ),
          // ── 차단한 사용자(채팅) ──
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                showBlockedUsers(context);
              },
              icon: gameIcon('block', size: 24),
              label: Text(l.chatBlockedList),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFE79A9A),
                side: const BorderSide(color: Color(0x55E79A9A)),
              ),
            ),
          ),
          // ── 클라우드 백업/복원 ──
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                _showCloudSave(l);
              },
              icon: gameIcon(
                'set_cloud',
                size: 24,
                fallback: Icons.cloud_sync_rounded,
                color: const Color(0xFF7FD3F5),
              ),
              label: Text(l.cloudTitle),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF7FD3F5),
                side: const BorderSide(color: Color(0x557FD3F5)),
              ),
            ),
          ),
          // ── 선물코드 ──
          //
          // ⚠️ **iOS 에서는 내보내지 않는다**(2026-09-02 심사 거절, 3.1.1).
          // 애플은 "앱 내 디지털 아이템·기능을 IAP 아닌 수단으로 열어 주는 것"을
          // 금지한다. 코드가 무료 지급이어도, **여는 대상이 디지털 재화면**
          // 걸린다 — 할인·무료 제공은 App Store 의 오퍼 코드로만 가능하다.
          //
          // 안드로이드는 그대로 둔다. 같은 규정이 아니고, 코드는 공지·이벤트
          // 운영의 실제 수단이라 두 플랫폼을 함께 없앨 이유가 없다.
          //
          // 서버 엔드포인트(`/code/redeem`)는 **남긴다** — 안드로이드가 쓰고,
          // 지우면 이미 뿌린 코드가 죽는다. 막는 지점은 입구 하나다.
          if (!Platform.isIOS) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _showGiftCode(l);
                },
                icon: dialogIcon(
                  'gift_code',
                  size: 24,
                  fallback: Icons.confirmation_number_rounded,
                ),
                label: Text(l.giftCodeTitle),
                style: OutlinedButton.styleFrom(
                  foregroundColor: kHoney,
                  side: const BorderSide(color: Color(0x55EBC24A)),
                ),
              ),
            ),
          ],
          // ── 리뷰 남기기 ──
          //
          // **보상을 걸지 않는다.** 스토어 API 는 리뷰 작성 여부·별점을 앱에
          // 알려주지 않아 검증이 불가능하고, 플레이·앱스토어 정책도 평점을
          // 대가로 보상 주는 것을 금지한다(적발 시 앱 내림 사유).
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                Navigator.pop(context);
                await requestStoreReview(ref, force: true);
              },
              icon: gameIcon(
                'set_review',
                size: 24,
                fallback: Icons.star_rounded,
                color: const Color(0xFFFFD977),
              ),
              label: Text(l.reviewAction),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFFFD977),
                side: const BorderSide(color: Color(0x55FFD977)),
              ),
            ),
          ),
          // ── 빌드 식별자 — 설치본이 어떤 업데이트인지 확인용 ──
          // ⓘ 아이콘을 누르면 빌드일·기능 상세가 펼쳐진다(기본 접힘).
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0x22FFFFFF)),
          const SizedBox(height: 8),
          StatefulBuilder(
            builder: (context, setLocal) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 빌드 라벨 + 상태 칩(온라인/서버권위)은 **줄바꿈**한다.
                  // 한 줄 고정이면 서버권위 칩이 붙는 순간 넘친다(실측 7.3px).
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 5,
                    runSpacing: 4,
                    children: [
                      InkResponse(
                        onTap: () => setLocal(
                          () => _showBuildDetail = !_showBuildDetail,
                        ),
                        radius: 16,
                        // 접혀 있으면 흐리게(같은 그림 — 2026-11-24 사장님 "ⓘ 도 그림으로").
                        child: gameIcon(
                          'set_info',
                          size: 20,
                          fallback: _showBuildDetail
                              ? Icons.info_rounded
                              : Icons.info_outline_rounded,
                          dim: !_showBuildDetail,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        l.settingsBuildLabel(kBuildLabel),
                        style: const TextStyle(
                          color: Color(0xCCFFFFFF),
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color:
                              (online ? const Color(0xFF5FD3C8) : Colors.white)
                                  .withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            gameIcon(
                              online ? 'set_language' : 'set_offline',
                              size: 14,
                              fallback: online
                                  ? Icons.public_rounded
                                  : Icons.cloud_off_rounded,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              online ? l.backendOnline : l.backendLocal,
                              style: TextStyle(
                                color: online
                                    ? const Color(0xFF7FE3D8)
                                    : const Color(0xCCFFFFFF),
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // 권위 서버에 붙었을 때만 뜬다. 이 칩이 없으면 전투·재화는
                      // 아직 로컬 계산이다 — 검증 빌드에서 반드시 확인할 신호.
                      if (serverAuthority) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0x333B7A2A),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              gameIcon(
                                'set_server',
                                size: 14,
                                fallback: Icons.lock_rounded,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                l.backendServer,
                                style: const TextStyle(
                                  color: Color(0xFF9FE38B),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      // 릴리즈인데 구글 테스트 광고 단위로 도는 경우 경고.
                      // 이대로 업로드하면 실사용자가 테스트 광고를 보고 수익도 0이라,
                      // 업로드 전에 눈으로 잡을 수 있게 빌드 표시 옆에 띄운다.
                      if (kReleaseMode && AdMobAdService.usingTestUnits) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0x33E05A5A),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            '⚠️ 테스트광고',
                            style: TextStyle(
                              color: Color(0xFFF3A5A5),
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  // 빌드 메모는 개발 빌드에서만(한국어 고정 문구 — 2026-10-14 점검).
                  if (_showBuildDetail && !kReleaseMode) ...[
                    const SizedBox(height: 6),
                    Text(
                      '$kBuildDate · $kBuildHighlights',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0x99FFFFFF),
                        fontSize: 10.5,
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
      actions: [
        gameDialogButton(l.actionClose, popOnTap(context), primary: false),
      ],
    );
  }

  /// 계정 시트 — 로그인 상태 표시 + 구글 로그인/로그아웃.
  Future<void> _showAccount(AppLocalizations l) async {
    final auth = ref.read(authServiceProvider);
    await showGameDialog<void>(
      context,
      title: l.accountTitle,
      icon: Icons.account_circle_rounded,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            auth.isSignedIn
                ? l.accountSignedIn(auth.accountLabel ?? '')
                : l.accountAnonymous,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xD9FFFFFF),
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          if (auth.available && !auth.isSignedIn) ...[
            // 데이터 유실 경고 — 게스트는 기기 변경·앱 삭제 시 복구 불가.
            // 회색 소극적 안내 대신 눈에 띄는 경고 박스로 로그인을 유도한다.
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: _honey.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _honey.withValues(alpha: 0.5)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: _honey,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l.accountAnonRisk,
                      style: const TextStyle(
                        color: Color(0xF2FFE7B0),
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l.accountWhy,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0x99FFFFFF),
                fontSize: 11,
                height: 1.35,
              ),
            ),
          ] else
            Text(
              auth.available ? l.accountWhy : l.accountUnavailable,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0x99FFFFFF),
                fontSize: 11,
                height: 1.35,
              ),
            ),
        ],
      ),
      actions: [
        gameDialogButton(l.actionClose, popOnTap(context), primary: false),
        // 구글 로그인 — iOS 도 iOS 클라이언트 ID 가 있으면 함께 노출(2026-10-24 스크린타임 문의).
        // Apple 4.8 은 "제3자 로그인이 있으면 애플도 함께"라서 둘을 같이 두면 된다.
        if (auth.googleAvailable && !auth.isSignedIn)
          gameDialogButton(l.accountSignIn, () async {
            Navigator.pop(context);
            await _signIn(l, ref.read(authServiceProvider).signInWithGoogle);
          }),
        // Apple 로그인은 iOS 에서만 노출(Apple 4.8 대응).
        // 흰 배경 + 진한 글씨(gameDialogButton 기본 전경색)로 가독성 확보 —
        // 기존 검정 배경은 진한 글씨와 겹쳐 버튼이 안 보였다.
        // 공식 버튼(2026-11-27 심사 반려 4 — 직접 그린 버튼은 Apple 로고 규정 위반).
        if (auth.appleAvailable && !auth.isSignedIn)
          SizedBox(
            width: 240,
            child: appleSignInButton(l.accountSignInApple, () async {
              Navigator.pop(context);
              await _signIn(l, ref.read(authServiceProvider).signInWithApple);
            }),
          ),
        if (auth.isSignedIn)
          gameDialogButton(l.accountSignOut, () async {
            Navigator.pop(context);
            await _signOut(l);
          }, color: const Color(0xFF556070)),
        // 계정 삭제는 로그인 여부와 무관하게 제공한다 — 익명 계정도 서버에
        // 랭킹·방어팀 데이터가 쌓이므로 지울 경로가 있어야 한다(Play 요구사항).
        gameDialogButton(l.accountDelete, () async {
          Navigator.pop(context);
          await _deleteAccount(l);
        }, color: const Color(0xFF7A2E2E)),
        // 이용약관·개인정보처리방침 — 스토어 심사(특히 채팅 UGC) 요건.
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _policyLink(l.termsOfUse, _termsUrl),
            const Text('·', style: TextStyle(color: Color(0x66FFFFFF))),
            _policyLink(l.privacyPolicy, _privacyUrl),
          ],
        ),
      ],
    );
  }

  static const _termsUrl =
      'https://dkc260701.github.io/bugchamp-policy/terms.html';
  static const _privacyUrl = 'https://dkc260701.github.io/bugchamp-policy/';

  Widget _policyLink(String label, String url) => TextButton(
    onPressed: () =>
        launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
    child: Text(
      label,
      style: const TextStyle(
        color: Color(0x99FFFFFF),
        fontSize: 11.5,
        decoration: TextDecoration.underline,
      ),
    ),
  );

  /// 계정·서버 데이터 영구 삭제. 되돌릴 수 없으므로 **확인 단어 입력**을 요구한다.
  ///
  /// 순서가 중요하다: **서버 삭제가 성공한 뒤에만 로컬을 초기화**한다.
  /// 반대로 하면 서버 삭제가 실패했을 때 진행도만 날아간다.
  /// 로그아웃(2026-10-24 문의 — 랭킹·심연에 같은 닉네임이 두 줄). 예전엔 로그아웃 뒤 새 익명 계정으로 돌아가면서
  /// **로컬 세이브를 그 계정에 이관**해 진행·닉네임이 복제됐다(프로필 둘 → 순위표 두 줄, 실제로 강군 님 계정이 둘이 됐다).
  /// 이제: 확인 창 → 최신 로컬을 **원래 계정에 올린 뒤** → 로그아웃 → 이 기기는 **빈 세이브**로 시작한다.
  /// 진행은 원래 계정에 그대로 있고 다시 로그인하면 돌아온다. 올리기에 실패하면 로그아웃하지 않는다(진행이 기기에만 남는 일이 없게).
  Future<void> _signOut(AppLocalizations l) async {
    final confirmed = await showGameDialog<bool>(
      context,
      title: l.accountSignOutTitle,
      icon: Icons.logout_rounded,
      content: Text(
        l.accountSignOutBody,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xD9FFFFFF),
          fontSize: 13,
          height: 1.45,
        ),
      ),
      actions: [
        gameDialogButton(
          l.actionClose,
          popOnTap(context, false),
          primary: false,
        ),
        gameDialogButton(
          l.accountSignOut,
          popOnTap(context, true),
          color: const Color(0xFF556070),
        ),
      ],
    );
    if (confirmed != true || !mounted) return;
    final server = ref.read(gameServerProvider);
    final ctrl = ref.read(saveControllerProvider.notifier);
    if (!await flushSaveBeforeServerAction(server, () => ctrl.latestSave)) {
      if (!mounted) return;
      showCenterToast(context, l.accountSignOutUploadFailed);
      return;
    }
    await ref.read(authServiceProvider).signOut();
    // 이 기기는 처음부터 — 새 익명 계정에 옛 진행을 이관하지 않는다.
    await ctrl.resetGame();
    if (!mounted) return;
    setState(() {});
    ref.invalidate(myRankProvider); // 로그아웃 → 랭킹 표시 제거
    forgetGuildSession(ref); // 이전 계정의 길드·버프 캐시를 잊는다
    showCenterToast(context, l.accountSignedOut);
  }

  Future<void> _deleteAccount(AppLocalizations l) async {
    final auth = ref.read(authServiceProvider);
    final controller = TextEditingController();
    final word = l.accountDeleteWord;

    final confirmed = await showGameDialog<bool>(
      context,
      title: l.accountDeleteTitle,
      icon: Icons.delete_forever_rounded,
      content: StatefulBuilder(
        builder: (ctx, setLocal) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l.accountDeleteBody(word),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xD9FFFFFF),
                fontSize: 13,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l.accountDeleteWarnPurchase,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFFE79A9A),
                fontSize: 11.5,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              onChanged: (_) => setLocal(() {}),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 15),
              decoration: InputDecoration(
                hintText: word,
                hintStyle: const TextStyle(color: Color(0x55FFFFFF)),
                filled: true,
                fillColor: const Color(0x22000000),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                gameDialogButton(
                  l.actionClose,
                  () => Navigator.pop(ctx, false),
                  primary: false,
                ),
                const SizedBox(width: 8),
                // 확인 단어가 정확히 입력됐을 때만 삭제 버튼이 살아난다.
                if (controller.text.trim() == word)
                  gameDialogButton(
                    l.accountDeleteConfirm,
                    () => Navigator.pop(ctx, true),
                    color: const Color(0xFF9A3434),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: const [],
    );

    if (confirmed != true || !mounted) return;

    final ok = await auth.deleteAccount();
    if (!mounted) return;
    if (!ok) {
      // 서버 삭제 실패 → 로컬은 절대 건드리지 않는다.
      showCenterToast(context, l.accountDeleteFailed);
      return;
    }

    await ref.read(saveControllerProvider.notifier).resetGame();
    if (!mounted) return;
    forgetGuildSession(ref);
    setState(() {});
    showCenterToast(context, l.accountDeleteDone);
  }

  /// 로그인(구글/Apple) → 성공 시 클라우드 백업 유무에 따라 동기화 방향을 묻는다.
  /// [doSignIn] 만 갈아끼우면 어느 제공자든 같은 후처리를 공유한다.
  Future<void> _signIn(
    AppLocalizations l,
    Future<bool> Function() doSignIn,
  ) async {
    final ok = await doSignIn();
    if (!mounted) return;
    if (!ok) {
      showCenterToast(context, l.accountSignInFailed);
      return;
    }
    setState(() {});
    ref.invalidate(myRankProvider); // 로그인 후 랭킹 재조회
    forgetGuildSession(ref); // 계정이 바뀌었다 — 길드를 새 계정으로 다시 받는다
    // 이 계정에 이미 백업이 있으면 어느 쪽을 쓸지 선택하게 한다(덮어쓰기 사고 방지).
    final cloud = ref.read(cloudSaveProvider);
    final existing = cloud.available ? await cloud.download() : null;
    if (!mounted) return;
    if (existing == null) {
      await _cloudBackup(l); // 백업이 없으면 현재 진행도를 그대로 올림
      await _promptNicknameMandatory(l);
      return;
    }
    final useCloud = await showGameDialog<bool>(
      context,
      title: l.accountSyncTitle,
      icon: Icons.cloud_sync_rounded,
      content: Text(
        l.accountSyncBody,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xD9FFFFFF),
          fontSize: 13,
          height: 1.4,
        ),
      ),
      actions: [
        gameDialogButton(
          l.accountKeepDevice,
          popOnTap(context, false),
          primary: false,
        ),
        gameDialogButton(l.accountUseCloud, popOnTap(context, true)),
      ],
    );
    if (!mounted || useCloud == null) return;
    if (useCloud) {
      final done = await ref
          .read(saveControllerProvider.notifier)
          .restoreFromJson(existing);
      if (!mounted) return;
      showCenterToast(context, done ? l.cloudRestoreDone : l.cloudFailed);
    } else {
      await _cloudBackup(l);
    }
    await _promptNicknameMandatory(l);
  }

  /// 첫 로그인 시 닉네임 강제 설정 — 공용 게이트(ui/nickname_gate.dart)에 위임.
  /// 빈 값·금칙어·**중복(온라인)** 검증까지 한 곳에서 처리한다.
  Future<void> _promptNicknameMandatory(AppLocalizations l) async {
    if (!mounted) return;
    await ensureNicknameSet(context, ref);
    if (mounted) setState(() {});
  }

  /// 클라우드 백업/복원 시트. 백엔드 미연결이면 안내만 표시.
  Future<void> _showCloudSave(AppLocalizations l) async {
    final cloud = ref.read(cloudSaveProvider);
    final lastAt = cloud.available ? await cloud.lastBackupAt() : null;
    if (!mounted) return;
    await showGameDialog<void>(
      context,
      title: l.cloudTitle,
      icon: Icons.cloud_sync_rounded,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            cloud.available
                ? (lastAt == null
                      ? l.cloudNoBackup
                      : l.cloudLastBackup(
                          '${lastAt.toLocal()}'.split('.').first,
                        ))
                : l.cloudUnavailable,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xD9FFFFFF),
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l.cloudAnonWarning,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0x99FFFFFF),
              fontSize: 11,
              height: 1.35,
            ),
          ),
        ],
      ),
      actions: [
        gameDialogButton(l.actionClose, popOnTap(context), primary: false),
        if (cloud.available)
          gameDialogButton(l.cloudRestore, () async {
            Navigator.pop(context);
            await _cloudRestore(l);
          }, color: const Color(0xFF2E6DA4)),
        if (cloud.available)
          gameDialogButton(l.cloudBackup, () async {
            Navigator.pop(context);
            await _cloudBackup(l);
          }),
      ],
    );
  }

  Future<void> _cloudBackup(AppLocalizations l) async {
    final save = ref.read(saveControllerProvider).requireValue;
    final ok = await ref.read(cloudSaveProvider).upload(save.toJson());
    if (!mounted) return;
    showCenterToast(context, ok ? l.cloudBackupDone : l.cloudFailed);
  }

  /// 서버 세이브로 덮어쓴다(되돌릴 수 없어 확인 후 실행).
  Future<void> _cloudRestore(AppLocalizations l) async {
    final data = await ref.read(cloudSaveProvider).download();
    if (!mounted) return;
    if (data == null) {
      showCenterToast(context, l.cloudNoBackup);
      return;
    }
    final yes = await showGameDialog<bool>(
      context,
      title: l.cloudRestore,
      icon: Icons.warning_amber_rounded,
      content: Text(
        l.cloudRestoreConfirm,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xD9FFFFFF),
          fontSize: 13,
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
          l.cloudRestore,
          popOnTap(context, true),
          color: const Color(0xFFC85454),
        ),
      ],
    );
    if (yes != true || !mounted) return;
    final ok = await ref
        .read(saveControllerProvider.notifier)
        .restoreFromJson(data);
    if (!mounted) return;
    showCenterToast(context, ok ? l.cloudRestoreDone : l.cloudFailed);
  }

  void _confirmReset(AppLocalizations l) {
    showGameDialog<void>(
      context,
      title: l.settingsReset,
      icon: Icons.warning_amber_rounded,
      content: Text(
        l.settingsResetConfirm,
        style: const TextStyle(
          color: Color(0xD9FFFFFF),
          fontSize: 13.5,
          height: 1.4,
        ),
      ),
      actions: [
        gameDialogButton(l.actionCancel, popOnTap(context), primary: false),
        gameDialogButton(l.exitAction, () async {
          Navigator.pop(context);
          await ref.read(saveControllerProvider.notifier).resetGame();
          if (!mounted) return;
          _devJumpStage(1); // 라이브 화면도 처음으로 동기화
          showCenterToast(context, l.settingsResetDone);
        }, color: const Color(0xFFC85454)),
      ],
    );
  }

  /// 개발자(테스트) 도구 시트 — 채집함/스테이지/재화 조작. (개발 전용, 하드코딩 허용)
  /// 개발자 모드: 이벤트 참가권 지급을 **서버에 요청**한다.
  ///
  /// 참가권은 서버 소유 필드라 로컬로 못 늘린다(`_serverOwnedKeys`) — 세이브를
  /// 고쳐 봐야 다음 업로드에 서버 값으로 덮인다. 그래서 운영 라우트
  /// (`/admin/event-ticket`)를 쓰며, 키는 기기에 저장해 두고 없을 때만 한 번
  /// 묻는다(손으로 옮기는 값이라 매번 입력하면 오타가 난다).
  Future<String> _devGrantEventTickets(
    int amount, {
    bool resetDaily = false,
  }) async {
    final server = ref.read(gameServerProvider);
    if (!server.available) return '서버 연결이 없어요 (GAME_SERVER_URL 필요)';
    final uid = ref.read(authServiceProvider).userId;
    if (uid == null) return '로그인 정보가 없어요';

    final prefs = await SharedPreferences.getInstance();
    var key = prefs.getString('dev_admin_key') ?? '';
    if (key.isEmpty) {
      if (!mounted) return '';
      final ctrl = TextEditingController();
      final ok = await showGameDialog<bool>(
        context,
        title: '운영 키 입력',
        icon: Icons.key_rounded,
        content: TextField(
          controller: ctrl,
          autofocus: true,
          obscureText: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'ADMIN_KEY',
            hintStyle: TextStyle(color: Color(0x66FFFFFF)),
          ),
        ),
        actions: [
          gameDialogButton('취소', popOnTap(context, false), primary: false),
          gameDialogButton('저장', popOnTap(context, true)),
        ],
      );
      if (ok != true) return '';
      key = ctrl.text.trim();
      if (key.isEmpty) return '키가 비어 있어요';
      await prefs.setString('dev_admin_key', key);
    }

    final r = await server.adminEventTicket(
      adminKey: key,
      userId: uid,
      amount: amount,
      resetDaily: resetDaily,
    );
    if (!r.isOk) {
      // 키가 틀리면 저장분을 지워 다시 물어볼 수 있게 한다.
      if (r.status == 401 || r.status == 403) {
        await prefs.remove('dev_admin_key');
        return '운영 키가 틀렸어요 (다시 입력해 주세요)';
      }
      return '실패: ${r.error ?? r.status}';
    }
    ref.invalidate(eventStateProvider);
    if (resetDaily) {
      // 카운터는 서버 소유 필드라, 서버가 지운 값을 **다시 받아 채택**해야
      // 화면이 바뀐다 — 로컬 세이브만 봐서는 초기화가 안 보인다.
      final ctrl = ref.read(saveControllerProvider.notifier);
      // 조회 → 채택 사이에 업로드가 끼지 않게 줄을 선다([withServerSaveLock]).
      await withServerSaveLock(() async {
        final st = await server.fetchState();
        final sv = st.save;
        if (st.isOk && sv != null) await ctrl.adoptServerSave(sv);
      });
      return '오늘 충전 횟수 초기화';
    }
    return '참가권 ${r.data?['tickets']}/${r.data?['max']}';
  }

  /// 개발자 모드 — 부화 공개 연출 미리보기. 알이 아닌 곤충 [n] 마리로 띄운다(없으면 안내).
  void _devHatchReveal(int n, {bool great = false}) {
    Navigator.pop(context);
    final save = ref.read(saveControllerProvider).value;
    // 장착·잠금 곤충은 뒤로 — 앞에 두면 "정수로 바꾸기" 버튼이 안 나와 확인할 수 없었다(2026-10-15).
    final pinned = save?.pinnedBugIds ?? const <String>{};
    final ids = [
      for (final b in save?.bugs ?? const <IndividualBug>[])
        if (b.stage != LifeStage.egg && !pinned.contains(b.id)) b.id,
      for (final b in save?.bugs ?? const <IndividualBug>[])
        if (b.stage != LifeStage.egg && pinned.contains(b.id)) b.id,
    ].take(n).toList();
    if (ids.isEmpty) {
      showCenterToast(context, '곤충이 없어요 — 채집함 채우기 먼저');
      return;
    }
    unawaited(
      showHatchReveal(
        context,
        ref,
        ids,
        previewRolls: great ? const [92, 88, 95, 81, 90, 86, 97, 84, 89] : null,
      ),
    );
  }

  void _showDevTools(AppLocalizations l) {
    final stageCtrl = TextEditingController();
    void toast(String m) => showCenterToast(context, m);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xF2141F0E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Consumer(
          builder: (ctx, r, _) {
            final ctrl = r.read(saveControllerProvider.notifier);
            // 스킨 버튼 라벨(켜기/끄기)이 바로 바뀌도록 watch 한다.
            final skins = r.watch(
              saveControllerProvider.select(
                (v) => v.value?.ownedSkins ?? const <String>{},
              ),
            );
            final locale = Localizations.localeOf(ctx).languageCode;
            // 스킬 버튼의 ✓ 표시도 누르는 즉시 바뀌어야 한다(스킨과 같은 이유).
            final skillLevels = r.watch(
              saveControllerProvider.select(
                (v) => v.value?.skillLevels ?? const <String, int>{},
              ),
            );
            // ⚠️ **스크롤**. 항목이 늘어날 때마다 아래가 잘려 안 보인다
            // (2026-08-31 실기 지적 — 이색 섹션을 넣자 바로 잘렸다).
            // 화면의 85% 까지만 쓰고 그 안에서 스크롤한다.
            return ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.85,
              ),
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  16,
                  14,
                  16,
                  16 + MediaQuery.of(ctx).viewInsets.bottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '🛠 개발자 모드',
                      style: TextStyle(
                        color: _onScene,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // 홍보 숏폼 촬영 — 아무 곤충이나 붙여 결투를 재생한다(서버·세이브 무관).
                    _devSection('촬영 모드', [
                      _devBtn('결투 촬영', () {
                        Navigator.pop(context);
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const DuelCaptureScreen(),
                          ),
                        );
                      }),
                      // 결투 밖(뽑기·부화 등)을 찍을 때 — 효과음·결과 시각을 로그로 남긴다.
                      _devBtn(
                        AudioService.captureLog ? '촬영 로그 끄기' : '촬영 로그 켜기',
                        () {
                          AudioService.captureLog = !AudioService.captureLog;
                          Navigator.pop(context);
                          toast(
                            AudioService.captureLog ? '촬영 로그 켬' : '촬영 로그 끔',
                          );
                        },
                      ),
                    ]),
                    // 설정 화면에서 옮겨온 것 — 유저가 잘못 눌러 진행도를 통째로
                    // 잃는 사고가 나서, 개발자 모드 안으로만 남긴다.
                    _devSection('세이브', [
                      _devBtn('게임 데이터 초기화', () {
                        Navigator.pop(context);
                        _confirmReset(AppLocalizations.of(context));
                      }),
                    ]),
                    // 리뷰 창 미리보기 — 실제 조건(난이도·기록)과 상관없이 띄우고 기록도 남기지 않는다.
                    _devSection('리뷰', [
                      _devBtn('리뷰 창 미리보기', () {
                        Navigator.pop(context);
                        _askReviewOnce(preview: true);
                      }),
                      _devBtn('스타터 소개 미리보기', () {
                        Navigator.pop(context);
                        _offerStarterOnce(preview: true);
                      }),
                      // 패스가 3일 이하 남았을 때만 내용이 있다(없으면 아무것도 안 뜬다).
                      _devBtn('패스 만료 안내 미리보기', () {
                        Navigator.pop(context);
                        _passExpiryNoticeOnce(preview: true);
                      }),
                    ]),
                    // 스킬은 보스 조각으로만 열린다(§2.8) — 실기기에서
                    // 12종을 다 보려면 며칠 걸린다. 미리 보기용 스위치.
                    // 규칙 강제(enforceSkillRules)를 그대로 지나므로
                    // 상한을 넘은 값은 저장되지 않는다.
                    if (_data.skillConfig case final skillCfg?)
                      _devSection('스킬 (12종 · 눌러서 켜고/끄기)', [
                        _devBtn('전부 Lv.1 + 장착', () async {
                          await ctrl.devAllSkills(on: true);
                          toast('스킬 전부 해금');
                        }),
                        _devBtn('전부 만렙', () async {
                          await ctrl.devAllSkills(
                            on: true,
                            level: skillCfg.maxLevel,
                          );
                          toast('스킬 전부 Lv.${skillCfg.maxLevel}');
                        }),
                        _devBtn('전부 끄기', () async {
                          await ctrl.devAllSkills(on: false);
                          toast('스킬 초기화');
                        }, danger: true),
                        _devBtn('스킬 칸 전부 열기', () async {
                          await ctrl.devOpenAllSkillSlots();
                          toast('스킬 칸 ${skillCfg.maxSlots}개');
                        }),
                        _devBtn('만능 조각 +50', () async {
                          await ctrl.devAddGradeShards(50);
                          toast('만능 조각 +50');
                        }),
                        // 쿨을 걷어내고 실제 전투 화면에서 발동 그림을 본다
                        // (실기 지적 2026-09-20). 뷰어와 달리 **게임 안**
                        // 이라 몬스터·피해량과 겹치는 모습까지 보인다.
                        _devBtn('쿨타임 없음${_devNoSkillCd ? " ✓" : ""}', () {
                          setState(() => _devNoSkillCd = !_devNoSkillCd);
                          toast(
                            _devNoSkillCd ? '쿨타임 $_devSkillCd초 고정' : '쿨타임 원래대로',
                          );
                        }),
                        _devBtn('장착 스킬 차례로 발동', () {
                          // 시트를 닫아야 전투 화면이 보인다.
                          Navigator.pop(context);
                          _devCastEquipped();
                        }),
                        // 쿨타임 때문에 효과를 보려면 몇 분씩 기다려야 한다 —
                        // 발동 없이 모션만 돌려 보는 창(실기 지적 2026-09-18).
                        _devBtn('스킬 모션 보기', () {
                          Navigator.pop(context);
                          showDialog<void>(
                            context: context,
                            builder: (_) =>
                                _SkillFxViewer(cfg: skillCfg, locale: locale),
                          );
                        }),
                        for (final d in skillCfg.skills)
                          _devBtn(
                            '${d.name.resolve(locale)}'
                            '${(skillLevels[d.id] ?? 0) > 0 ? " ✓" : ""}',
                            () async {
                              final on = (skillLevels[d.id] ?? 0) > 0;
                              await ctrl.devSetSkillLevel(d.id, on ? 0 : 1);
                              toast(
                                '${d.name.resolve(locale)} '
                                '${on ? "끔" : "켬"}',
                              );
                            },
                          ),
                      ]),
                    _devSection('채집함', [
                      _devBtn('채우기(종별 3)', () async {
                        await ctrl.devFillBugs();
                        toast('채집함 채움');
                      }),
                      _devBtn('초기화', () async {
                        await ctrl.devClearBugs();
                        toast('채집함 초기화');
                      }, danger: true),
                    ]),
                    // 1.0.21 확인용(2026-10-14) — 새 상태에선 보기 힘든 것을 만들어 본다.
                    _devSection('1.0.21 확인', [
                      _devBtn('방치 2시간 다시 정산(복귀 팝업)', () async {
                        Navigator.pop(context);
                        final ok = await ctrl.devReplayOffline(
                          const Duration(hours: 2),
                        );
                        final r = ctrl.pendingOffline;
                        if (!ok || r == null || !mounted) return;
                        ctrl.consumeOffline();
                        await _showOfflineReward(r);
                      }),
                      _devBtn('곤충 전부 업데이트 전 곤충으로(무료 재굴림)', () async {
                        await ctrl.devMakeLegacyBugs();
                        toast('업데이트 전 곤충으로 바꿈');
                      }),
                      _devBtn('업데이트 첫 실행 재현(알 해제·다시 찍기 선물)', () async {
                        Navigator.pop(context);
                        final (eggs, gift) = await ctrl.devReplayUpdate1021();
                        if (!mounted) return;
                        final l = AppLocalizations.of(context);
                        if (eggs > 0) {
                          await ctrl.autoEquipBest();
                          if (!mounted) return;
                          showCenterToast(context, l.eggUnequipAutoToast);
                          await Future<void>.delayed(
                            const Duration(seconds: 2),
                          );
                        }
                        if (gift > 0 && mounted) {
                          showCenterToast(context, l.respecGift1021Toast);
                        }
                        if (eggs == 0 && gift == 0 && mounted) {
                          showCenterToast(context, '알·훈련 곤충이 없어 재현할 것이 없어요');
                        }
                      }),
                    ]),
                    // 연구소 확인용(2026-10-24 사장님) — 골드·재료·화석 각 1천조 · 젤리 5천 · 연구 표본 1만.
                    _devSection('연구소', [
                      _devBtn('연구 재료 충전', () async {
                        await ctrl.devResearchKit();
                        toast('골드·재료·화석·표본·젤리 충전');
                      }),
                      for (final lv in const [10, 15, 20, 30])
                        _devBtn('연구 전부 Lv$lv', () async {
                          await ctrl.devResearchLevels(lv);
                          toast('연구 전부 Lv$lv');
                        }),
                      _devBtn('연구 Lv20 + 교리 켜기(첫 짝은 대기)', () async {
                        await ctrl.devResearchLevels(20, doctrines: true);
                        toast('교리 켬 · 첫 짝 대기');
                      }),
                    ]),
                    _devSection('개체 등급', [
                      _devBtn('정수 +200(전 종)·물약 +10', () async {
                        await ctrl.devGradeKit();
                        toast('정수·물약 넣음');
                      }),
                      _devBtn('희귀도 올리기 재료(같은 종·일반 4마리)', () async {
                        await ctrl.devRarityUpKit();
                        toast('같은 종·일반 희귀도 4마리 넣음 — 채집함에서 초록 ↑ 확인');
                      }),
                      // 부화 공개 연출 미리보기(2026-10-14) — 가진 곤충으로 연출만 띄운다(세이브는 그대로).
                      _devBtn('부화 연출 1마리', () => _devHatchReveal(1)),
                      _devBtn(
                        '부화 연출 평균 85↑',
                        () => _devHatchReveal(1, great: true),
                      ),
                      _devBtn('부화 연출 3마리 차례로', () => _devHatchReveal(3)),
                    ]),
                    _devSection('스테이지 (현재 $_stage)', [
                      _devBtn('초기화(1)', () {
                        _devJumpStage(1);
                        toast('스테이지 1');
                      }, danger: true),
                      SizedBox(
                        width: 90,
                        child: TextField(
                          controller: stageCtrl,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(
                            isDense: true,
                            hintText: '스테이지',
                            hintStyle: TextStyle(color: Color(0x66FFFFFF)),
                          ),
                        ),
                      ),
                      _devBtn('이동', () {
                        final n = int.tryParse(stageCtrl.text.trim());
                        if (n != null && n >= 1) {
                          _devJumpStage(n);
                          toast('스테이지 $n 이동');
                        }
                      }),
                      // 회차 전환은 1000 보스를 실제로 잡아야 재현되는데,
                      // 적응형 체력(§7) 때문에 업그레이드를 아무리 쥐여줘도
                      // 몬스터가 같이 세져 테스트 캐릭터로는 며칠 걸린다.
                      // "1000 보스를 방금 잡은 상태"로 바로 보낸다 —
                      // 이후 흐름(안내 → 전환 → 유지 확인)은 전부 실제 코드다.
                      // 대회가 닫혀 있어도(회차 사이) 화면에서 곤충을 골라
                      // "대회 체험(개발자)" 로 새 방식(1마리 결투 웨이브전)을 해 본다.
                      _devBtn('왕충 선발대회 체험', () {
                        Navigator.pop(context);
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const EventScreen(),
                          ),
                        );
                      }),
                      // 표본함 진열장(2026-11-12) — 왕중왕전에서 지지 않아도 종마다 하나씩 가짜 표본을 띄워 본다
                      // (내 곤충 하나를 종·크기만 바꿔 복사 — 세이브는 그대로).
                      _devBtn('표본함 미리보기', () {
                        final bugs = ref
                            .read(saveControllerProvider)
                            .requireValue
                            .bugs;
                        final species = ref
                            .read(gameDataProvider)
                            .requireValue
                            .allSpecies;
                        final preview = bugs.isEmpty
                            ? <IndividualBug>[]
                            : [
                                for (final (i, sp) in species.indexed)
                                  bugs.first.copyWith(
                                    id: 'dev_specimen_$i',
                                    speciesId: sp.id,
                                    stage: LifeStage.adult,
                                    sizeMm: sp.sizeMaxMm,
                                  ),
                              ];
                        Navigator.pop(context);
                        showSpecimenBox(context, preview: preview);
                      }),
                      _devBtn('심연 열기(극한으로)', () async {
                        await ref
                            .read(saveControllerProvider.notifier)
                            .devOpenAbyss();
                        if (!mounted) return;
                        Navigator.pop(context);
                        setState(() {});
                        toast('심연 1층 — 극한 최종 사냥터 뒤');
                      }),
                      _devBtn('강화 전부 최대', () async {
                        await ref
                            .read(saveControllerProvider.notifier)
                            .devMaxUpgrades();
                        toast('강화 전부 최대');
                      }),
                      _devBtn('보스 도전 열기(게이지 100)', () async {
                        await ref
                            .read(saveControllerProvider.notifier)
                            .devSetZoneKills(100);
                        toast('보스 도전 열림');
                      }),
                      _devBtn('채집력 +20', () async {
                        final ctrl = ref.read(saveControllerProvider.notifier);
                        final lv =
                            ref
                                .read(saveControllerProvider)
                                .requireValue
                                .upgradeLevels[UpgradeKind.attack] ??
                            0;
                        await ctrl.devSetUpgrade(UpgradeKind.attack, lv + 20);
                        toast('채집력 Lv.${lv + 20}');
                      }),
                      _devBtn('심연 층 +10', () async {
                        await ref
                            .read(saveControllerProvider.notifier)
                            .devAbyssFloors(10);
                        toast('심연 층 +10');
                      }),
                      _devBtn('회차 전환 테스트(1000 클리어)', () {
                        final last = _data.roadmapConfig?.finalStage ?? 0;
                        if (last <= 0) {
                          toast('로드맵 없음');
                          return;
                        }
                        _devJumpStage(last);
                        _tierClearPending = true;
                        Navigator.pop(context);
                        setState(() {});
                        toast('스테이지 $last — 회차 전환 안내');
                      }),
                    ]),
                    // 이벤트 참가권은 **서버 소유 필드**라 로컬로 늘려도 다음
                    // 업로드에 서버 값으로 덮인다. 그래서 서버에 요청해야 하고,
                    // 아무나 부르면 순위가 무너지므로 **운영 키**로 보호한다.
                    // 이색은 1/300 이라 실기에서 자연히 나오길 기다릴 수 없다.
                    // 확인용으로 **보유 곤충 하나를 이색으로 바꾼다**(새로 만들지
                    // 않는다 — 채집함 상한·도감 경로를 그대로 타야 진짜 확인이다).
                    // 결제 없이 상품을 적용해 본다 — 패스·스타터가 화면에
                    // 제대로 뜨는지, 버프 ∞ 표기가 도는지 확인용.
                    // 서버 지급(/admin/grant)과 달리 **로컬 세이브에 바로** 넣는다:
                    // 소모품이 우편으로 도는 경로를 거치지 않아 즉시 확인된다.
                    // 요정 점검(2026-10-01 사장님 요청) — 둥지·뽑기·합성·도감을 한 곳에서.
                    _devSection('요정', [
                      _devBtn('요정 8종 넣기(영웅 동행)', () async {
                        await ref
                            .read(saveControllerProvider.notifier)
                            .devGrantFairies();
                        toast('요정 8종 — 영웅 1·희귀 1·일반 6');
                      }),
                      _devBtn('동행 요정 바꾸기', () async {
                        final kind = await ref
                            .read(saveControllerProvider.notifier)
                            .devCycleFairy();
                        setState(() => _fairySeats[0].cd = 0);
                        toast(kind == null ? '요정 없음' : '동행: $kind');
                      }),
                      _devBtn('요정 스킬 지금 발동', () {
                        Navigator.pop(context);
                        setState(() => _devForceFairy = true);
                        toast('다음 순간 발동(쿨·조건 무시) — 동행 요정 필요');
                      }),
                      _devBtn('요정 8종 스킬 차례로 보기', () {
                        Navigator.pop(context);
                        _devPreviewFairySkills();
                      }),
                      _devBtn('알 5개(등급별 1개)', () async {
                        await ref
                            .read(saveControllerProvider.notifier)
                            .devFairyEggs();
                        toast('요정 알 — 일반·희귀·영웅·전설·신화');
                      }),
                      _devBtn('둥지 즉시 완료', () async {
                        await ref
                            .read(saveControllerProvider.notifier)
                            .devFairyNestNow();
                        toast('둥지 — 지금 꺼낼 수 있음(둥지가 비었으면 그대로)');
                      }),
                      _devBtn('속성석·가속기·가루 넣기', () async {
                        await ref
                            .read(saveControllerProvider.notifier)
                            .devFairyItems();
                        toast('속성석 ×10 · 가속기 ×5 · 가루 +5,000');
                      }),
                      _devBtn('합성 재료(일반 9마리)', () async {
                        await ref
                            .read(saveControllerProvider.notifier)
                            .devFairyMergeFodder();
                        toast('같은 종류 일반 9마리 — 자동 합성하면 희귀 3마리');
                      }),
                      _devBtn('뽑기 천장 직전', () async {
                        await ref
                            .read(saveControllerProvider.notifier)
                            .devFairyPityNear();
                        toast('다음 뽑기가 천장');
                      }),
                      _devBtn('젤리 +1,000(뽑기용)', () async {
                        await ref
                            .read(saveControllerProvider.notifier)
                            .devAddResources(jelly: 1000);
                        toast('젤리 +1,000');
                      }),
                      _devBtn('둥지 창 열기', () {
                        Navigator.pop(context);
                        openFairyWindow(context, 'nest');
                      }),
                      _devBtn('알 뽑기 창 열기', () {
                        Navigator.pop(context);
                        openFairyWindow(context, 'gacha');
                      }),
                      _devBtn('도감 창 열기', () {
                        Navigator.pop(context);
                        openFairyWindow(context, 'dex');
                      }),
                      _devBtn('요정 전부 비우기', () async {
                        await ref
                            .read(saveControllerProvider.notifier)
                            .devFairyReset();
                        setState(() => _fairySeats[0].cd = 0);
                        toast('요정·알·둥지·아이템·도감 비움');
                      }),
                    ]),
                    _devSection('상품 적용(결제 없이)', [
                      for (final id in const [
                        'starter_pack',
                        'idle_pass',
                        'buff_pass',
                        'jelly_l',
                      ])
                        _devBtn(id, () async {
                          final cfg = _data.iapConfig;
                          final p = cfg?.byId(id);
                          if (p == null) {
                            toast('$id 없음');
                            return;
                          }
                          final ok = await ctrl.applyPurchase(p);
                          toast(ok ? '$id 적용' : '$id 실패(이미 보유?)');
                        }),
                      _devBtn('패스 전부 끄기', () async {
                        await ctrl.devClearPasses();
                        toast('패스 해제');
                      }, danger: true),
                    ]),
                    _devSection('이색(변이)', [
                      _devBtn('무지개로 바꾸기', () async {
                        final msg = await ctrl.devMakeVariant(
                          BugVariant.rainbow,
                        );
                        toast(msg);
                      }),
                      _devBtn('알비노로 바꾸기', () async {
                        final msg = await ctrl.devMakeVariant(
                          BugVariant.albino,
                        );
                        toast(msg);
                      }),
                      _devBtn('전부 보통으로', () async {
                        final msg = await ctrl.devMakeVariant(BugVariant.none);
                        toast(msg);
                      }, danger: true),
                    ]),
                    _devSection('이벤트', [
                      _devBtn('참가권 +5', () async {
                        final msg = await _devGrantEventTickets(5);
                        if (msg.isNotEmpty) toast(msg);
                      }),
                      _devBtn('충전 하루한도 초기화', () async {
                        final msg = await _devGrantEventTickets(
                          1,
                          resetDaily: true,
                        );
                        if (msg.isNotEmpty) toast(msg);
                      }),
                    ]),
                    _devSection('재화 추가', [
                      _devBtn('골드 +100K', () {
                        ctrl.devAddResources(gold: 100000);
                        toast('골드 +100K');
                      }),
                      _devBtn('재료 +500', () {
                        ctrl.devAddResources(
                          chitin: 500,
                          mineral: 500,
                          sap: 500,
                        );
                        toast('재료 +500');
                      }),
                      _devBtn('젤리 +100', () {
                        ctrl.devAddResources(jelly: 100);
                        toast('젤리 +100');
                      }),
                      _devBtn('경험치 +10K', () {
                        ctrl.devAddResources(xp: 10000);
                        toast('경험치 +10K');
                      }),
                      _devBtn('화석 조각 +1000', () {
                        ctrl.devAddResources(fossil: 1000);
                        toast('화석 조각 +1000 (제련 50분치)');
                      }),
                    ]),
                    // 스킨은 IAP 전용이라 사이드로드 빌드에선 살 수가 없다.
                    // 색 필터가 종마다 어떻게 나오는지는 실기로 봐야 한다.
                    _devSection('스킨(코스메틱)', [
                      _devBtn('스킨 그림 확인(확대)', () {
                        Navigator.pop(context);
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const SkinGalleryScreen(),
                          ),
                        );
                      }),
                      for (final (id, name) in const [
                        ('gold_rhino', '황금 장수풍뎅이'),
                        ('albino_stag', '알비노 사슴벌레'),
                        ('arena_theme', '아레나 테마'),
                      ])
                        _devBtn(
                          '$name ${skins.contains(id) ? '끄기' : '켜기'}',
                          () async {
                            final on = await ctrl.devToggleSkin(id);
                            if (!ctx.mounted) return;
                            Navigator.pop(ctx);
                            toast('$name ${on ? '적용' : '해제'}');
                          },
                        ),
                    ]),
                    // 아트 확인용 — 제련은 부위가 랜덤이라 특정 그림을 보려면
                    // 수십 번 돌려야 한다. 격자로 한 번에 본다.
                    _devSection('장비', [
                      _devBtn('장비 그림 80종 보기', () {
                        Navigator.pop(context);
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ItemGalleryScreen(),
                          ),
                        );
                      }),
                    ]),
                    // 몬스터도 같은 이유 — 스테이지를 실제로 밟아야 나오고,
                    // 타격·피격 자세는 찰나에만 스친다. 좌우반전이 틀렸는지도
                    // 게임 안에서는 지나가 버려 못 잡는다.
                    _devSection('몬스터', [
                      _devBtn('몬스터·보스 그림/모션 보기', () {
                        Navigator.pop(context);
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const MonsterGalleryScreen(),
                          ),
                        );
                      }),
                    ]),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _devSection(String title, List<Widget> children) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: kHoney,
            fontWeight: FontWeight.w800,
            fontSize: 12.5,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: children,
        ),
      ],
    ),
  );

  Widget _devBtn(String label, VoidCallback onTap, {bool danger = false}) =>
      FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: danger
              ? const Color(0xFF7A2E2E)
              : const Color(0xFF2E6DA4),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          minimumSize: const Size(0, 36),
          textStyle: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: Text(label),
      );

  /// (개발) 라이브 스테이지 즉시 이동 + 세이브 기록.
  /// 라이브 화면을 스테이지 [n]으로 이동(세이브 기록 없음).
  void _applyStageJump(int n) {
    setState(() {
      _stage = n;
      _stageMax = math.max(_stageMax, n);
      _habitatIndex = 0;
      _isBoss = false;
      _bossChallenge = false;
      _defeated = false;
      _dying = false;
      _walking = false;
      _spawn(announce: false);
      // 곤충도 함께 일으켜 세운다 — 캐릭터만 살아나면 부활 직후가
      // 죽기 직전보다 약해서 같은 자리에서 또 죽는다.
      _healTeamFull();
    });
  }

  void _devJumpStage(int n) {
    _applyStageJump(n);
    ref.read(saveControllerProvider.notifier).devSetStage(n);
  }

  /// 초상화 탭 → 현재 능력치 카드 + 닉네임 설정.
  /// 닉네임은 전투력 표기보다 길어지지 않도록 8자로 제한.
  /// 운영자가 요구한 닉네임 변경 — **닫을 수 없다**. 바꿔야 나간다.
  ///
  /// 변경은 무료다(`SaveController.renamePlayer` 가 요구 상태를 보고 면제).
  /// 이유를 함께 적는다 — 갑자기 창이 뜨면 해킹으로 읽힌다.
  Future<void> _showForcedRename(AppLocalizations l) async {
    final controller = TextEditingController();
    var busy = false;
    await showGameDialog<void>(
      context,
      title: l.renameForcedTitle,
      icon: Icons.badge_rounded,
      barrierDismissible: false,
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.renameForcedBody,
              style: const TextStyle(color: Color(0xDDFFFFFF), height: 1.4),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              enabled: !busy,
              maxLength: 8,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                filled: true,
                fillColor: Color(0x22000000),
                border: OutlineInputBorder(),
                counterStyle: TextStyle(color: Color(0x66FFFFFF)),
              ),
            ),
            FilledButton(
              onPressed: busy
                  ? null
                  : () async {
                      final name = controller.text.trim();
                      if (name.isEmpty) return;
                      final rules = _data.chatRules ?? const ChatRules();
                      // 앱이 먼저 막는다 — 서버까지 갔다 와서 거절당하면
                      // 무엇이 문제인지 알 수 없다.
                      if (!rules.nicknameAllowed(name)) {
                        showCenterToast(context, l.nicknameBadChars);
                        return;
                      }
                      setD(() => busy = true);
                      final r = await ref
                          .read(saveControllerProvider.notifier)
                          .renamePlayer(name);
                      if (!ctx.mounted) return;
                      if (r != RenameResult.ok) {
                        setD(() => busy = false);
                        // 같은 이름이면 **그렇다고 말한다** — "쓸 수 없는 문자"로
                        // 뭉뚱그리면 유저는 이름이 문제인 줄 알고 헤맨다.
                        showCenterToast(
                          ctx,
                          r == RenameResult.sameName
                              ? l.nicknameSameName
                              : l.nicknameBadChars,
                        );
                        return;
                      }
                      // 지금 바로 올린다 — 60초를 기다리면 그동안 서버는
                      // 여전히 변경을 요구하는 상태다.
                      await pushSaveNow(ref);
                      if (!ctx.mounted) return;
                      Navigator.pop(ctx);
                    },
              child: Text(l.actionSave),
            ),
          ],
        ),
      ),
      actions: const [],
    );
    controller.dispose();
  }

  void _showCharacterCard(AppLocalizations l, SaveGame save) {
    final controller = TextEditingController(text: save.nickname);
    // 닉네임 편집 모드. 처음엔 잠겨 있고, 옆 버튼을 눌러야 열린다.
    var editing = false;
    // 캐릭터 카드도 홈 상단과 같은 값(장비 포함)으로 보인다.
    final base = displayStatsOf(save, _data, _clock.now().toUtc());
    final rows = <(String, String)>[
      (
        l.statCombatPower,
        formatCompact(
          displayCombatPower(save, _data, _clock.now().toUtc()) ??
              combatPower(base),
        ),
      ),
      (l.statAttack, formatCompact(base.attack)),
      (l.statAttackSpeed, '${base.attackSpeed.toStringAsFixed(2)}/s'),
      (l.statCrit, '${(base.critChance * 100).toStringAsFixed(1)}%'),
      (l.statMaxHp, formatCompact(base.maxHp)),
      (l.statDefense, formatCompact(base.defense)),
      // 캐릭터 레벨 효과(2026-10-14) — 레벨당 공격·체력 +N%(회복도 체력 비율이라 같이 오른다). 어디에도 안내가 없었다.
      (
        l.statLevelBonus,
        '+${(_config.levelStatPerLevel * (save.level - 1) * 100).toStringAsFixed(0)}%',
      ),
    ];
    showDialog<void>(
      context: context,
      barrierColor: const Color(0xAA000000),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 36),
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xF21F2E13), Color(0xF20E1608)],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0x88EBA52F), width: 1.5),
            boxShadow: const [
              BoxShadow(color: Color(0x99000000), blurRadius: 18),
            ],
          ),
          // 닉네임은 **잠겨 있다가** 옆 버튼을 눌러야 고칠 수 있다. 바로 입력
          // 가능하면 실수로 건드린 뒤 저장 단계에서야 젤리가 든다는 걸 알게 된다.
          child: StatefulBuilder(
            builder: (ctx, setD) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // 프로필 그림(2026-10-10 사장님 확정) — 누르면 고르기 창. 채팅·랭킹·결투·대회에 이 그림이 보인다.
                    GestureDetector(
                      key: const ValueKey('profileAvatarButton'),
                      onTap: () async {
                        await showAvatarPicker(ctx, ref);
                        if (ctx.mounted) setD(() {});
                      },
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          AvatarCircle(
                            id: ref.read(saveControllerProvider).value?.avatar,
                            size: 58,
                          ),
                          Positioned(
                            right: -3,
                            bottom: -3,
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: kHoney,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFF1F2E13),
                                  width: 1.5,
                                ),
                              ),
                              child: const Icon(
                                Icons.edit_rounded,
                                size: 12,
                                color: Color(0xFF1F2E13),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: editing
                          ? TextField(
                              controller: controller,
                              maxLength: 8,
                              autofocus: true,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                              decoration: InputDecoration(
                                isDense: true,
                                counterText: '',
                                labelText: l.settingsNickname,
                                labelStyle: const TextStyle(color: kHoney),
                                hintText: l.settingsNicknameHint,
                                enabledBorder: const UnderlineInputBorder(
                                  borderSide: BorderSide(
                                    color: Color(0x55EBA52F),
                                  ),
                                ),
                                focusedBorder: const UnderlineInputBorder(
                                  borderSide: BorderSide(color: kHoney),
                                ),
                              ),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  l.settingsNickname,
                                  style: const TextStyle(
                                    color: kHoney,
                                    fontSize: 11,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  save.nickname,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 17,
                                  ),
                                ),
                                // 칭호(2026-11-10) — 업적 창에서 고른다.
                                if (achievementTitleName(
                                      _config,
                                      ref
                                          .read(saveControllerProvider)
                                          .value
                                          ?.title,
                                      Localizations.localeOf(ctx).languageCode,
                                    )
                                    case final t?)
                                  Text(
                                    '「$t」',
                                    style: const TextStyle(
                                      color: Color(0xFFFFD977),
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                    ),
                                  ),
                              ],
                            ),
                    ),
                    if (!editing) ...[
                      const SizedBox(width: 8),
                      // 비용을 버튼에 박아둔다 — 누르기 전에 보여야 한다.
                      OutlinedButton(
                        onPressed: () {
                          // 젤리가 모자라면 **편집을 열지 않는다**. 열어두면 다
                          // 고치고 나서야 못 바꾼다는 걸 알게 된다.
                          if (save.nicknameSet &&
                              save.materialCount(MaterialKind.jelly) <
                                  SaveController.kNicknameChangeCost) {
                            showCenterToast(ctx, l.notEnoughJelly);
                            return;
                          }
                          if (save.nicknameSet) {
                            showCenterToast(
                              ctx,
                              l.nicknameChangeCostHint(
                                SaveController.kNicknameChangeCost,
                              ),
                            );
                          }
                          controller.text = save.nickname;
                          setD(() => editing = true);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: kHoney,
                          side: const BorderSide(color: Color(0x66EBA52F)),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          minimumSize: const Size(0, 34),
                          visualDensity: VisualDensity.compact,
                        ),
                        child: Text(
                          save.nicknameSet
                              ? l.nicknameEditAction
                              : l.nicknameEditAction,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(height: 1, color: Color(0x33EBA52F)),
                ),
                // 업적 · 칭호(2026-11-10).
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await showAchievementsDialog(ctx);
                      if (ctx.mounted) setD(() {});
                    },
                    icon: const Icon(Icons.emoji_events_rounded, size: 16),
                    label: Text(l.achievementsTitle),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: kHoney,
                      side: const BorderSide(color: Color(0x66EBA52F)),
                    ),
                  ),
                ),
                ?nearestTitleLine(
                  ctx,
                  ref.read(saveControllerProvider).value,
                  _data,
                ),
                const SizedBox(height: 6),
                for (final r in rows)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Text(
                          r.$1,
                          style: const TextStyle(
                            color: Color(0xB3FFFFFF),
                            fontSize: 13,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          r.$2,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => editing
                          ? setD(() => editing = false)
                          : Navigator.pop(ctx),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xB3FFFFFF),
                      ),
                      child: Text(editing ? l.actionCancel : l.actionClose),
                    ),
                    if (editing)
                      FilledButton(
                        onPressed: () async {
                          final rules = _data.chatRules ?? const ChatRules();
                          final name = controller.text.trim();
                          if (name.isEmpty || name == save.nickname) {
                            setD(() => editing = false);
                            return;
                          }
                          if (!rules.nicknameAllowed(name)) {
                            showCenterToast(ctx, l.nicknameBlockedWord);
                            return;
                          }
                          final taken = await ref
                              .read(pvpBackendProvider)
                              .isNicknameTaken(name);
                          if (!ctx.mounted) return;
                          if (taken) {
                            showCenterToast(ctx, l.nicknameTaken);
                            return;
                          }
                          // 이미 확정된 닉네임 변경 → 젤리 소비, 먼저 확인.
                          if (save.nicknameSet) {
                            final confirm = await showGameDialog<bool>(
                              ctx,
                              title: l.nicknameChangeTitle,
                              icon: Icons.badge_rounded,
                              content: Text(
                                l.nicknameChangeBody,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xD9FFFFFF),
                                  fontSize: 13.5,
                                  height: 1.4,
                                ),
                              ),
                              actions: [
                                gameDialogButton(
                                  l.actionCancel,
                                  () => Navigator.pop(ctx, false),
                                  primary: false,
                                ),
                                gameDialogButton(
                                  l.nicknameChangeConfirm,
                                  () => Navigator.pop(ctx, true),
                                ),
                              ],
                            );
                            if (confirm != true || !ctx.mounted) return;
                          }
                          final res = await ref
                              .read(saveControllerProvider.notifier)
                              .renamePlayer(name);
                          if (!ctx.mounted) return;
                          if (res == RenameResult.notEnoughJelly) {
                            showCenterToast(ctx, l.notEnoughJelly);
                            return;
                          }
                          // 다음 실행에 서버 세이브가 덮지 않도록 즉시 올린다.
                          await pushSaveNow(ref);
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: kHoney,
                          foregroundColor: kHoneyInk,
                        ),
                        child: Text(l.nicknameEditAction),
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

  /// 기기 단위 무료 발동 기록. `buff_free_cd_v1` = `kind=iso8601;...`.
  /// 서버 소유까지는 과하다 — 버프는 PvE 편의고 적응 체력 기준에서도 빠져 있다(§7).
  static Future<Map<BuffKind, DateTime>> _loadBuffFreeAt() async {
    final prefs = await SharedPreferences.getInstance();
    final out = <BuffKind, DateTime>{};
    for (final part in (prefs.getString('buff_free_cd_v1') ?? '').split(';')) {
      final i = part.indexOf('=');
      if (i <= 0) continue;
      final kind = BuffKind.fromKey(part.substring(0, i));
      final at = DateTime.tryParse(part.substring(i + 1));
      if (kind != null && at != null) out[kind] = at.toUtc();
    }
    return out;
  }

  static Future<void> _saveBuffFreeAt(Map<BuffKind, DateTime> m) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'buff_free_cd_v1',
      [
        for (final e in m.entries) '${e.key.key}=${e.value.toIso8601String()}',
      ].join(';'),
    );
  }

  /// 'h:mm' — 쿨다운 표시용(초 단위까지는 필요 없다).
  static String _hmm(Duration d) {
    final m = d.inMinutes.clamp(0, 24 * 60);
    return '${m ~/ 60}:${(m % 60).toString().padLeft(2, '0')}';
  }

  Future<void> _showBuffSheet(AppLocalizations l) async {
    final buffs = _data.buffConfig;
    if (buffs == null) return;
    final minutes = (buffs.durationSeconds / 60).round();
    // 시트를 열기 **전에** 읽는다 — 행마다 async 로 읽으면 첫 프레임에
    // 쿨다운 칩이 늦게 떠서 깜빡인다. 맵은 발동 시 제자리 갱신된다.
    final freeAt = await _loadBuffFreeAt();
    if (!mounted) return;
    showModalBottomSheet<void>(
      context: context,
      // 상품 카드가 맨 위에 들어가 키가 커졌다 — 작은 화면에서도 넘치지 않게 스크롤(2026-10-15).
      isScrollControlled: true,
      // 꽉 차면 머리 줄의 닫기(X)가 아이폰 노치 밑으로 숨지 않게.
      useSafeArea: true,
      backgroundColor: const Color(0xF2141F0E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Consumer(
          builder: (ctx, r, _) {
            final save = r.watch(saveControllerProvider).requireValue;
            final now = _clock.now().toUtc();
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l.buffSheetTitle,
                            style: const TextStyle(
                              color: _onScene,
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        const SheetCloseButton(),
                      ],
                    ),
                    // 버프는 꺼 둔 동안에도 돈다(2026-10-14) — 방치 정산이 만료 시각까지 입힌다.
                    const SizedBox(height: 4),
                    Text(
                      l.buffSheetOfflineNote,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _onScene.withValues(alpha: 0.75),
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // 무한 버프 패스를 맨 위에(2026-10-15 사장님 — 결제 유도). 산 사람도 남은 기간·연장이 보인다.
                    if (_data.iapConfig?.byId('buff_pass')
                        case final pass?) ...[
                      StoreProductCard(
                        product: pass,
                        save: save,
                        now: now,
                        locale: Localizations.localeOf(ctx).languageCode,
                        storePrice: r
                            .watch(storePricesProvider)
                            .value?[pass.id],
                      ),
                      const SizedBox(height: 12),
                    ],
                    for (final k in BuffKind.values)
                      _buffSheetRow(
                        l,
                        r,
                        k,
                        save.buffRemaining(k, now),
                        minutes,
                        freeAt,
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// 버프 발동권 — 무료(buffs.json `freeDaily`회/일) 소진 후엔 젤리.
  ///
  /// 기기 단위 카운트다. 버프는 PvE 편의라 서버 소유까지는 과하다 —
  /// 몬스터 적응 체력 기준에서도 버프는 빠져 있다(§7).
  Future<bool> _takeBuffActivation(
    AppLocalizations l,
    BuffKind kind,
    Map<BuffKind, DateTime> freeAt,
  ) async {
    // 무한 버프 패스 보유 중이면 발동 자체가 필요 없다(항상 켜져 있다).
    final save = ref.read(saveControllerProvider).requireValue;
    if (save.buffPassActive(ref.read(clockProvider).now().toUtc())) return true;
    final cfg = _data.buffConfig;
    final free = cfg?.freeDaily ?? 12;
    final cost = cfg?.jellyActivate ?? 2;
    final cd = Duration(seconds: cfg?.freeCooldownSeconds ?? 0);
    final prefs = await SharedPreferences.getInstance();
    final now = ref.read(clockProvider).now().toUtc();
    final today = dailyDateKey(now);
    final parts = (prefs.getString('buff_free_v1') ?? '|').split('|');
    final used = parts[0] == today ? (int.tryParse(parts[1]) ?? 0) : 0;
    // 같은 버프의 무료 발동은 [cd] 텀을 둔다(2026-08-27) — 예전엔 하루치
    // 12회를 한자리에서 연달아 눌러 6시간을 공짜로 쌓을 수 있었다.
    final last = freeAt[kind];
    final coolLeft = (last == null || cd == Duration.zero)
        ? Duration.zero
        : cd - now.difference(last);
    if (used < free && coolLeft <= Duration.zero) {
      // 무료로 켤 때는 대기 화면(2026-10-15 사장님 확정 60초) — 예전 광고 시청의 자리.
      // 끝까지 기다려야 무료 횟수를 쓴다. "젤리로 바로 켜기"면 무료 횟수를 남기고 젤리로.
      final wait = cfg?.freeWaitSeconds ?? 0;
      if (wait > 0) {
        if (!mounted) return false;
        final pass = _data.iapConfig?.byId('buff_pass');
        final res = await showBuffWait(
          context,
          icon: _buffIconCircle(kind, 96),
          buffName: buffLabel(l, kind),
          seconds: wait,
          jellyCost: cost,
          passCard: pass == null
              ? null
              : Consumer(
                  builder: (ctx, r, _) => StoreProductCard(
                    product: pass,
                    save: r.watch(saveControllerProvider).requireValue,
                    now: ref.read(clockProvider).now().toUtc(),
                    locale: Localizations.localeOf(ctx).languageCode,
                    storePrice: r.watch(storePricesProvider).value?[pass.id],
                  ),
                ),
        );
        if (res == BuffWaitResult.cancel) return false;
        // 대기 중에 패스를 샀으면 그대로 켜진다(무료 횟수 안 씀).
        if (ref
            .read(saveControllerProvider)
            .requireValue
            .buffPassActive(ref.read(clockProvider).now().toUtc())) {
          return true;
        }
        if (res == BuffWaitResult.jelly) {
          if (!await ref
              .read(saveControllerProvider.notifier)
              .trySpendJelly(cost)) {
            if (mounted) showCenterToast(context, l.notEnoughJelly);
            return false;
          }
          return true;
        }
      }
      // 대기가 끝난 **지금** 시각으로 적는다 — 대기 전 시각이면 쿨다운이 1분 일찍 풀리고, 자정을 걸치면
      // 무료 횟수가 어제 날짜에 적혀 1회가 덤으로 생겼다(2026-10-15 점검).
      final at = ref.read(clockProvider).now().toUtc();
      final day = dailyDateKey(at);
      final p2 = (prefs.getString('buff_free_v1') ?? '|').split('|');
      final used2 = p2[0] == day ? (int.tryParse(p2[1]) ?? 0) : 0;
      await prefs.setString('buff_free_v1', '$day|${used2 + 1}');
      freeAt[kind] = at; // 시트가 이 맵을 그대로 보므로 제자리 갱신
      await _saveBuffFreeAt(freeAt);
      return true;
    }
    // 무료 불가(쿨다운 또는 소진) — **먼저 묻는다**(말없이 젤리를 깎지 않는다).
    // 젤리 발동은 쿨다운을 소모하지도, 걸지도 않는다 — 결제는 시간만 절약(§2.6).
    if (!mounted) return false;
    final ok = await showGameDialog<bool>(
      context,
      title: l.jellyContinueTitle,
      icon: Icons.water_drop_rounded,
      content: Text(
        coolLeft > Duration.zero
            ? l.buffCooldownAsk(_hmm(coolLeft), cost)
            : l.jellyContinueAsk(cost),
        style: const TextStyle(color: Color(0xDDFFFFFF), height: 1.4),
      ),
      actions: [
        gameDialogButton(
          l.actionCancel,
          popOnTap(context, false),
          primary: false,
        ),
        gameDialogButton(l.jellyContinueYes, popOnTap(context, true)),
      ],
    );
    if (ok != true) return false;
    if (!await ref.read(saveControllerProvider.notifier).trySpendJelly(cost)) {
      if (mounted) showCenterToast(context, l.notEnoughJelly);
      return false;
    }
    // 젤리 발동은 무료 카운트를 늘리지 않는다.
    return true;
  }

  /// 무한 버프 패스의 남은 날짜(올림). 0.5일 남았는데 "0일"이면 만료로 읽힌다.
  int _passDaysLeft(WidgetRef r, DateTime now) {
    final until = r.read(saveControllerProvider).requireValue.buffPassExpiresAt;
    if (until == null) return 0;
    final left = until.difference(now);
    return left.isNegative ? 0 : (left.inHours / 24).ceil();
  }

  Widget _buffSheetRow(
    AppLocalizations l,
    WidgetRef r,
    BuffKind k,
    Duration? remaining,
    int minutes,
    Map<BuffKind, DateTime> freeAt,
  ) {
    final active = remaining != null;
    final now = _clock.now().toUtc();
    // 패스 보유 중엔 쿨다운 표시가 무의미하다(항상 켜져 있고 무료 발동을 안 쓴다).
    final hasPass = r
        .read(saveControllerProvider)
        .requireValue
        .buffPassActive(now);
    final cd = Duration(seconds: _data.buffConfig?.freeCooldownSeconds ?? 0);
    final last = freeAt[k];
    var coolLeft = Duration.zero;
    if (!hasPass && last != null && cd > Duration.zero) {
      final left = cd - now.difference(last);
      if (left > Duration.zero) coolLeft = left;
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          _buffIconCircle(k, 44),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        buffLabel(l, k),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _onScene,
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                    // 활성 시 남은 시간을 이름 옆에 표시(설명은 그대로 유지).
                    if (active) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: _honey.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          hasPass
                              ? '∞'
                              : formatShortDuration(remaining, l.localeName),
                          style: const TextStyle(
                            color: _honey,
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  buffDesc(l, k),
                  style: const TextStyle(
                    color: Color(0xB3FFFFFF),
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // 두 상태(무료 / 젤리)의 **크기를 고정**한다. 라벨 길이에 맡기면
          // 무료→쿨다운으로 바뀔 때 버튼이 커졌다 작아졌다 해서 줄이 흔들린다.
          SizedBox(
            width: 132,
            height: 48,
            // ⚠️ `FilledButton.icon` 은 아이콘을 **라벨 두 줄 전체 왼쪽**에
            // 건다. 젤리 그림은 아랫줄("2개로 켜기")에만 붙어야 하므로
            // 일반 `FilledButton` 에 직접 구성한다(2026-08-27).
            child: FilledButton(
              onPressed: () async {
                // 무료 발동 소진 후엔 젤리(사장님 결정 2026-08-18). 광고가
                // 비용이던 자리라, 무료 무제한이면 버프가 사실상 상시화된다.
                if (!await _takeBuffActivation(l, k, freeAt)) return;
                if (!mounted) return;
                final ctrl = r.read(saveControllerProvider.notifier);
                await ctrl.activateBuff(k);
                // 광고 덤 젤리는 **데이터에서 온다**(§6). 예전엔 여기 1이 박혀
                // 있었고, 누적 상한 6시간 = 하루 12회라 덤만으로 12젤리/일이 샜다.
                // 광고의 보상은 버프 자체 — 프리미엄 재화를 얹으면 이중 지급이다.
                final bonus = _data.buffConfig?.adJelly ?? 0;
                if (bonus > 0) {
                  await ctrl.applyReward(
                    gold: 0,
                    xp: 0,
                    materials: {MaterialKind.jelly: bonus},
                  );
                }
                if (!mounted) return;
                showCenterToast(
                  context,
                  l.buffActivatedSnack(buffLabel(l, k), minutes),
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: coolLeft > Duration.zero
                    ? const Color(0xFF1E6091)
                    : const Color(0xFF2E7D32),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: hasPass
                  // 무한 버프 패스 보유 중 — 무료/젤리 문구는 거짓말이다.
                  // 남은 기간을 보여줘야 "내가 뭘 샀는지"가 화면에 남는다.
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.all_inclusive_rounded, size: 16),
                        const SizedBox(width: 5),
                        Text(
                          l.buffBtnPassLeft(_passDaysLeft(r, now)),
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    )
                  : coolLeft > Duration.zero
                  // 윗줄 = 언제 무료가 되는지, 아랫줄 = 지금 켜는 값.
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l.buffBtnFreeLeft(_hmm(coolLeft)),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Color(0xCCFFFFFF),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            jellyIcon(size: 15),
                            const SizedBox(width: 4),
                            Text(
                              l.buffBtnJelly(
                                _data.buffConfig?.jellyActivate ?? 2,
                              ),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.play_arrow_rounded, size: 18),
                        const SizedBox(width: 6),
                        Text(l.buffWatchAd),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 우편·선물·일일보상 줄의 보상 요약 — 재화마다 **아이콘 + 수**(2026-11-12 에뮬 점검: 재료 셋을 "🧪723" 한 덩이로 적어
/// 받고 나서야 키틴·미네랄·수액이 241개씩인 줄 알았다).
Widget _rewardLine({
  int gold = 0,
  int jelly = 0,
  Map<MaterialKind, int> mats = const {},
  required TextStyle style,
}) {
  final size = (style.fontSize ?? 12) + 3;
  Widget item(Widget icon, int n) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      icon,
      const SizedBox(width: 2),
      Text(formatCompact(n), style: style),
    ],
  );
  return Wrap(
    spacing: 8,
    runSpacing: 2,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      if (gold > 0) item(goldIcon(size: size), gold),
      if (jelly > 0)
        item(
          materialImage(
            MaterialKind.jelly,
            size: size,
            fallback: Icon(materialIcon(MaterialKind.jelly), size: size * 0.9),
          ),
          jelly,
        ),
      for (final k in kRegularMaterials)
        if ((mats[k] ?? 0) > 0)
          item(
            materialImage(
              k,
              size: size,
              fallback: Icon(materialIcon(k), size: size * 0.9),
            ),
            mats[k]!,
          ),
    ],
  );
}

/// 구매 수량 "최대" 표시값(지금 골드·재료로 살 수 있는 만큼, 상한까지).
const _kBuyMax = 0;

/// "최대" 구매 한 번에 넘기는 수 — [maxAffordableUpgrades] 기본 한도와 같게 둔다.
const _kBuyMaxLimit = 1000;

/// 이번에 누르면 오를 레벨 수(대성공 덤 제외). ×10·×100 은 **상한까지만** 센다(2026-10-09 점검 — 상한 너머 레벨
/// 값까지 더해, 남은 3레벨을 살 골드가 있어도 버튼이 꺼졌다). "최대"는 지금 골드·재료가 되는 만큼,
/// 하나도 못 사면 다음 1레벨 값을 꺼진 채로 보여 준다. 행 버튼과 효과 미리보기가 같은 수를 본다.
int _upgradeRowCount(
  UpgradeSpec spec,
  int level,
  int gold,
  int haveMat,
  int buyAmount,
) {
  if (buyAmount != _kBuyMax) return upgradeBuyableCount(spec, level, buyAmount);
  final n = maxAffordableUpgrades(
    spec,
    level,
    gold: gold,
    material: haveMat,
    limit: _kBuyMaxLimit,
  );
  return n > 0 ? n : upgradeBuyableCount(spec, level, 1);
}

/// 구매 버튼 — 한 번 탭하면 1회, **꾹 누르고 있으면 연속**으로 레벨업한다.
/// 홀드 중 재화가 부족해지면(enabled=false) 자동으로 멈춘다.
class _HoldBuyButton extends StatefulWidget {
  const _HoldBuyButton({
    required this.enabled,
    required this.onFire,
    required this.child,
    this.onBlocked,
    this.recommended = false,
  });

  final bool enabled;
  final VoidCallback onFire;

  /// 이 줄이 지금 "추천"인가 — 추천 줄을 꾹 누르고 있으면 **추천이 다른 줄로 옮겨 갈 때 멈춘다**
  /// (2026-11-12 에뮬 점검: 추천 줄을 4초 누르자 골드 3.4만이 전부 체력에 들어갔다 — 처음 한 레벨만 추천이었다).
  final bool recommended;
  final Widget child;

  /// 못 살 때 눌렀을 때(2026-11-12 점검 — 골드가 모자라면 눌러도 아무 반응이 없어 고장처럼 보였다).
  final VoidCallback? onBlocked;

  @override
  State<_HoldBuyButton> createState() => _HoldBuyButtonState();
}

class _HoldBuyButtonState extends State<_HoldBuyButton> {
  Timer? _timer;
  // 홀드가 이어지면 점점 빨라진다(초반 천천히 → 빠르게).
  int _ticks = 0;

  bool _holdFromRecommended = false;

  void _startHold() {
    if (!widget.enabled) return;
    _holdFromRecommended = widget.recommended;
    widget.onFire(); // 홀드 인식 즉시 1회
    _ticks = 0;
    _schedule(const Duration(milliseconds: 180));
  }

  void _schedule(Duration d) {
    _timer?.cancel();
    _timer = Timer(d, () {
      if (!mounted ||
          !widget.enabled ||
          (_holdFromRecommended && !widget.recommended)) {
        _stopHold();
        return;
      }
      widget.onFire();
      _ticks++;
      // 가속: 180ms → 최소 45ms 까지 단계적으로 단축.
      final ms = (180 - _ticks * 12).clamp(45, 180);
      _schedule(Duration(milliseconds: ms));
    });
  }

  void _stopHold() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _stopHold();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // 짧게 탭 = 1회 구매. 꾹 누르면 = 연속.
      // 진동은 **여기 한 곳**에만 — 연속 구매(_schedule)마다 울리면 손이 아프다.
      onTap: widget.enabled
          ? () {
              // selectionClick 은 기기·설정에 따라 아예 안 느껴진다 —
              // 구매는 확실한 피드백이 필요하므로 lightImpact 로 쓴다.
              AudioService.instance.hapticLight();
              widget.onFire();
            }
          : widget.onBlocked,
      onLongPressStart: (_) {
        AudioService.instance.hapticLight();
        _startHold();
      },
      onLongPressEnd: (_) => _stopHold(),
      onLongPressCancel: _stopHold,
      child: widget.child,
    );
  }
}

class _UpgradeRow extends StatelessWidget {
  const _UpgradeRow({
    required this.kind,
    required this.spec,
    required this.level,
    required this.gold,
    required this.materials,
    required this.buyAmount,
    required this.onBuy,
    this.effect,
    this.forkOpen = false,
    this.hasForks = false,
    this.recommended = false,
    this.isNew = false,
    this.capCost,
    this.crystals = 0,
    this.onCapBreak,
  });

  /// 상한에 닿았을 때 심연 결정으로 여는 다음 돌파 단계 비용(못 열면 null).
  final int? capCost;
  final int crystals;
  final VoidCallback? onCapBreak;

  final UpgradeKind kind;

  /// 이 세이브의 곡선(심연 결정으로 연 상한 돌파 포함 — core_save `upgradeSpecOf`).
  final UpgradeSpec spec;
  final int level;
  final int gold;
  final Map<MaterialKind, int> materials;
  final int buyAmount;
  final VoidCallback onBuy;

  /// 이번 구매가 사냥에서 바꾸는 것(몬스터 타수·보스 시간·한 대 피해·수입) — [_PlayScreenState._upgradeFx].
  final String? effect;

  /// 갈림길이 있는 줄인가 · 지금 고를 것이 있나(2026-12-28).
  final bool hasForks;
  final bool forkOpen;

  /// 보스를 잡아 새로 열렸고 아직 안 산 줄.
  final bool isNew;

  /// 보스를 이기는 힘(버티는 힘 × 때리는 힘)을 골드당 가장 많이 올리는 줄.
  final bool recommended;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cur = spec.valueAt(level);
    final next = spec.valueAt(level + 1);
    final awakenInfo = spec.awakenAt.isEmpty
        ? null
        : l.upgradeAwakenInfo(
            spec.awakenAt
                .where((a) => spec.maxLevel == null || a <= spec.maxLevel!)
                .join('·'),
          );

    void openInfo() => hasForks
        ? unawaited(
            showUpgradeForkDialog(
              context,
              kind: kind,
              title: _statLabel(l, kind),
              body: awakenInfo == null
                  ? _statDesc(l, kind)
                  : '${_statDesc(l, kind)}\n$awakenInfo',
            ),
          )
        : _showUpgradeInfo(context, l, kind, cur, extra: awakenInfo);

    // 재료 추가비용(있으면).
    final matKind = spec.materialKind;
    final haveMat = matKind == null ? 0 : (materials[matKind] ?? 0);
    final maxed = !spec.canBuyAt(level);
    final count = _upgradeRowCount(spec, level, gold, haveMat, buyAmount);
    final batchCost = bulkUpgradeCost(spec, level, count);
    final batchMatCost = bulkUpgradeMaterialCost(spec, level, count);
    // ⚠️ 구매 가능 판정은 **화면에 적힌 금액(묶음 전체)** 기준이다
    // (2026-09-14 지적). 예전엔 1레벨분만 보고 켰다 — x100 버튼에 12만이
    // 적혀 있는데 1,200원만 있어도 초록으로 켜져서, 누르면 몇 레벨만 오르고
    // 멈췄다. 적힌 값을 못 내면 꺼져 있어야 한다.
    final matOk = matKind == null || haveMat >= batchMatCost;
    final matCost = matKind != null && batchMatCost > 0;
    final affordable = !maxed && count > 0 && gold >= batchCost && matOk;

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      decoration: BoxDecoration(
        color: const Color(0x22FFFFFF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x1AFFFFFF)),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: openInfo,
            borderRadius: BorderRadius.circular(10),
            child: Stack(
              children: [
                SizedBox(
                  width: 46,
                  height: 46,
                  child: upgradeImage(
                    kind,
                    size: 46,
                    fallback: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _statColor(kind),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        _statIcon(kind),
                        color: Colors.white,
                        size: 21,
                      ),
                    ),
                  ),
                ),
                // 설명 힌트(ⓘ)
                const Positioned(
                  right: -1,
                  top: -1,
                  child: Icon(Icons.info, size: 13, color: Color(0xCCFFD977)),
                ),
                if (isNew) const Positioned(left: 0, top: 0, child: NewBadge()),
                // 추천 — 아이콘 아래 배지(제목 줄을 비워 두려고, 2026-11-12).
                if (recommended)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 0.5,
                        ),
                        decoration: BoxDecoration(
                          color: kHoney,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          l.upgradeRecommend,
                          maxLines: 1,
                          style: const TextStyle(
                            color: kHoneyInk,
                            fontWeight: FontWeight.w900,
                            fontSize: 10,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              onTap: openInfo,
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    // 상한이 있으면 `Lv.85/100` — 끝이 보여야 다음 길(펫·장비)을 찾는다.
                    spec.maxLevel == null
                        ? '${_statLabel(l, kind)}  Lv.$level'
                        : '${_statLabel(l, kind)}  Lv.$level/${spec.capLevel}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _onScene,
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  // 값 줄 끝에 다음 각성 — 줄마다 다음 목표가 보이게(2026-11-10). 한 줄로 자른다(2026-11-12 —
                  // 제목 줄에 추천·각성을 함께 두던 시절 좁은 화면에서 제목이 잘리거나 넘쳤다).
                  Text.rich(
                    TextSpan(
                      text: maxed
                          ? _valueSingle(kind, cur)
                          : _valuePair(kind, cur, next),
                      children: [
                        if (spec.nextAwakenAt(level) case final a?)
                          TextSpan(
                            text: '  ·  ${l.upgradeAwakenNext('$a')}',
                            style: const TextStyle(
                              color: Color(0xFFFFD977),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xB3FFFFFF),
                      fontSize: 11.5,
                    ),
                  ),
                  if (forkOpen)
                    Text(
                      '${l.skillForkPick} ›',
                      maxLines: 1,
                      style: const TextStyle(
                        color: kHoney,
                        fontWeight: FontWeight.w900,
                        fontSize: 11.5,
                      ),
                    )
                  else if (effect != null && !maxed)
                    Text(
                      effect!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFC5E1A5),
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          // 상한에 닿았고 심연 결정으로 더 열 수 있으면 "최대" 자리에 한계 돌파(2026-11-10).
          if (maxed && capCost != null)
            InkWell(
              onTap: onCapBreak,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 96,
                padding: const EdgeInsets.symmetric(vertical: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: crystals >= capCost!
                      ? const Color(0xFF4527A0)
                      : const Color(0x33000000),
                  border: Border.all(color: const Color(0xFFB39DDB)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l.upgradeCapBreak,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '💠$capCost',
                      style: TextStyle(
                        color: crystals >= capCost!
                            ? const Color(0xFFD1C4E9)
                            : const Color(0x66FFFFFF),
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            _HoldBuyButton(
              enabled: affordable,
              recommended: recommended,
              onFire: onBuy,
              onBlocked: maxed
                  ? null
                  : () => showCenterToast(
                      context,
                      gold < batchCost ? l.notEnoughGold : l.notEnoughMaterials,
                    ),
              child: Container(
                width: 96,
                padding: const EdgeInsets.symmetric(vertical: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: affordable
                      ? const Color(0xFF2E7D32)
                      : const Color(0x33000000),
                  border: Border.all(
                    color: affordable
                        ? const Color(0xFF66BB6A)
                        : const Color(0x22FFFFFF),
                  ),
                ),
                // 상한이면 "최대" **한 줄만** 크게 — 위아래 여백 없이 칸을 채운다.
                // 예전엔 작은 글씨 + 빈 15px 이라 버튼 아래쪽이 뚫려 보였다
                // (2026-09-14 지시). 높이는 일반 줄과 같게 고정해 목록이 안 흔들린다.
                child: maxed
                    ? SizedBox(
                        height: 30,
                        child: Center(
                          child: Text(
                            l.upgradeMaxed,
                            style: const TextStyle(
                              color: Color(0xFFFFE082),
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // 재료까지 들면 골드·재료 두 줄 — 한 줄에 넣으면 글자가 줄어 못 읽었다. 줄 수는 늘 둘이라 행 높이가 같다.
                          if (!matCost)
                            Text(
                              // 상한이 가까우면 남은 만큼만(`+3 Lv`) — 적힌 값이 실제로 오를 레벨이다.
                              '+$count Lv',
                              style: TextStyle(
                                color: affordable
                                    ? Colors.white
                                    : const Color(0x66FFFFFF),
                                fontWeight: FontWeight.w800,
                                fontSize: 11,
                              ),
                            ),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '💰${formatCompact(batchCost)}',
                              style: TextStyle(
                                color: affordable
                                    ? const Color(0xFFFFE082)
                                    : const Color(0x66FFFFFF),
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                          if (matCost)
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  materialImage(
                                    matKind,
                                    size: 13,
                                    fallback: Icon(
                                      materialIcon(matKind),
                                      size: 12,
                                      color: matOk
                                          ? const Color(0xFF9CCC65)
                                          : const Color(0xFFEF9A9A),
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    formatCompact(batchMatCost),
                                    style: TextStyle(
                                      color: matOk
                                          ? const Color(0xFFC5E1A5)
                                          : const Color(0xFFEF9A9A),
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.fraction,
    required this.wide,
    required this.colors,
    this.label,
    this.width,
  });
  final double fraction;
  final bool wide;

  /// 폭을 직접 줄 때(캐릭터 — 요정을 가리지 않게 짧게, 2026-10-01).
  final double? width;
  final List<Color> colors;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? (wide ? 152 : 106),
      height: 15,
      decoration: BoxDecoration(
        color: const Color(0x99000000),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: const Color(0x33FFFFFF)),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: fraction.clamp(0.0, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: colors),
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
            ),
          ),
          if (label != null)
            Center(
              child: Text(
                label!,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  height: 1.0,
                  fontWeight: FontWeight.w800,
                  shadows: [Shadow(color: Colors.black, blurRadius: 2)],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 달성한 미션처럼 "지금 눌러야 할" 칸을 은은하게 깜빡이는 상자.
///
/// 스스로 애니메이션을 돈다 — 부모의 틱 값을 읽어 계산하면, 바텀시트처럼
/// 부모와 함께 다시 그려지지 않는 자리에서 값이 멈춰 깜빡이지 않는다.
class _PulseBox extends StatefulWidget {
  const _PulseBox({
    required this.active,
    required this.child,
    this.padding = EdgeInsets.zero,
  });

  final bool active;
  final Widget child;
  final EdgeInsets padding;

  @override
  State<_PulseBox> createState() => _PulseBoxState();
}

class _PulseBoxState extends State<_PulseBox>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) {
      return Padding(padding: widget.padding, child: widget.child);
    }
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_c.value);
        return Container(
          padding: widget.padding,
          decoration: BoxDecoration(
            color: _honey.withValues(alpha: 0.14 + 0.16 * t),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _honey.withValues(alpha: 0.5 + 0.5 * t),
              width: 1.3,
            ),
            boxShadow: [
              BoxShadow(
                color: _honey.withValues(alpha: 0.25 * t),
                blurRadius: 10 * t,
              ),
            ],
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// 설정 시트의 게임 섹션 — 보스 자동 도전(2026-10-08, 기기 로컬 [PlayPrefs]).
class _GameplaySection extends StatelessWidget {
  const _GameplaySection();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ValueListenableBuilder<bool>(
      valueListenable: PlayPrefs.instance.autoBoss,
      builder: (context, on, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l.settingsGameplay,
            style: const TextStyle(
              color: kHoney,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
          Row(
            children: [
              gameIcon(
                'boss_challenge',
                size: 21,
                fallback: Icons.whatshot_rounded,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.settingsAutoBoss,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
              ),
              // 알림 스위치와 같은 꿀색(2026-10-09 점검 — 기본 초록이라 혼자 달랐다).
              Switch(
                key: const ValueKey('autoBossSwitch'),
                value: on,
                onChanged: PlayPrefs.instance.setAutoBoss,
                activeThumbColor: _honey,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 설정 시트의 알림 섹션.
///
/// ⚠️ **자체 State 를 가져야 한다.** 설정은 바텀시트라 화면(_PlayScreenState)의
/// setState 로는 다시 그려지지 않는다 — 펼치기가 먹지 않던 원인.
class _NotifySection extends StatefulWidget {
  const _NotifySection();

  @override
  State<_NotifySection> createState() => _NotifySectionState();
}

class _NotifySectionState extends State<_NotifySection> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ValueListenableBuilder<NotifySettings>(
      valueListenable: NotifyPrefs.instance.settings,
      builder: (context, s, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: () => setState(() => _open = !_open),
            child: Row(
              children: [
                Text(
                  l.settingsNotify,
                  style: const TextStyle(
                    color: kHoney,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                // 아래 화살표 그림 하나 — 펼치면 뒤집는다.
                RotatedBox(
                  quarterTurns: _open ? 2 : 0,
                  child: gameIcon(
                    'set_expand',
                    size: 22,
                    fallback: Icons.expand_more_rounded,
                    color: const Color(0xCCFFFFFF),
                  ),
                ),
              ],
            ),
          ),
          // 제목뿐 아니라 "알림 받기" 줄을 눌러도 펼쳐진다 — 스위치만 피해서
          // 탭하면 되도록 InkWell 을 행 전체에 건다.
          InkWell(
            onTap: () => setState(() => _open = !_open),
            child: _row(
              'ui/icon/notify_bell.webp',
              Icons.notifications_active_rounded,
              l.notifyAll,
              s.enabled,
              NotifyPrefs.instance.setEnabled,
            ),
          ),
          if (_open)
            Padding(
              padding: const EdgeInsets.only(left: 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _row(
                    'ui/dlg/offline.webp',
                    Icons.hourglass_full_rounded,
                    l.notifyOfflineFull,
                    s.offlineFull,
                    NotifyPrefs.instance.setOfflineFull,
                    enabled: s.enabled,
                  ),
                  _row(
                    'ui/icon/incubator.webp',
                    Icons.egg_alt_rounded,
                    l.notifyHatchDone,
                    s.hatchDone,
                    NotifyPrefs.instance.setHatchDone,
                    enabled: s.enabled,
                  ),
                  _row(
                    'ui/tab/research.webp',
                    Icons.science_rounded,
                    l.notifyResearchDone,
                    s.researchDone,
                    NotifyPrefs.instance.setResearchDone,
                    enabled: s.enabled,
                  ),
                  _row(
                    'ui/icon/daily_lunch.webp',
                    Icons.card_giftcard_rounded,
                    l.notifyDaily,
                    s.daily,
                    NotifyPrefs.instance.setDaily,
                    enabled: s.enabled,
                  ),
                  _row(
                    'ui/dlg/gift.webp',
                    Icons.redeem_rounded,
                    l.notifyGift,
                    s.gift,
                    NotifyPrefs.instance.setGift,
                    enabled: s.enabled,
                  ),
                  _row(
                    'ui/icon/notify_quiet.webp',
                    Icons.bedtime_rounded,
                    l.notifyQuietHours,
                    s.quietHours,
                    NotifyPrefs.instance.setQuietHours,
                    enabled: s.enabled,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// [art] = `assets/images/` 아래 그림 경로 — 없을 때만 [icon].
  Widget _row(
    String art,
    IconData icon,
    String label,
    bool on,
    Future<void> Function(bool) onChanged, {
    bool enabled = true,
  }) => Opacity(
    opacity: enabled ? 1 : 0.4,
    child: Row(
      children: [
        gameIcon(
          art,
          size: 24,
          fallback: icon,
          color: const Color(0xCCFFFFFF),
          assetPath: 'assets/images/$art',
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: Color(0xE6FFFFFF), fontSize: 13),
          ),
        ),
        Switch(
          value: on,
          onChanged: enabled ? (v) => onChanged(v) : null,
          activeThumbColor: _honey,
        ),
      ],
    ),
  );
}

/// 무료 2배 소진 다이얼로그의 선택지.
enum _CapAction { shop, buy }

/// 표시 언어 — **기기 설정 / 한국어 / English / 日本語**.
///
/// 기본은 기기 설정을 따르는 것이고, 그게 맞는 동작이다. 그래도 고를 수 있어야
/// 하는 이유가 둘 있다:
///  - 기기가 한국어인데 영어로 하고 싶은 사람이 있다.
///  - 지원하지 않는 언어(프랑스어 등) 기기는 `supportedLocales` 의 첫 항목인
///    **영어**로 떨어진다 — 한국어를 원해도 방법이 없었다.
///
/// 각 언어 이름은 **그 언어로** 적는다(`日本語`). 지금 화면이 못 읽는 언어로
/// 되어 있어도 자기 언어는 찾을 수 있어야 한다 — 이게 언어 설정의 요점이다.
class _LanguageSection extends ConsumerWidget {
  const _LanguageSection({required this.onChanged});

  final VoidCallback onChanged;

  static const _options = <(String?, String)>[
    (null, ''), // 기기 설정 — 라벨은 현지화 문자열을 쓴다
    ('ko', '한국어'),
    ('en', 'English'),
    ('ja', '日本語'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final current = ref.watch(localePrefsProvider)?.languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            gameIcon(
              'set_language',
              size: 22,
              fallback: Icons.language_rounded,
              color: const Color(0xCCFFFFFF),
            ),
            const SizedBox(width: 6),
            Text(
              l.settingsLanguage,
              style: const TextStyle(
                color: Color(0xDDFFFFFF),
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        // ⚠️ Material3 `ChoiceChip` 을 쓰면 안 된다 — 어두운 다이얼로그 위에서
        // 흰 알약으로 떠서 글씨가 안 읽힌다(실기 지적). 게다가 `label` 의 Text
        // 에 style 을 주면 chip 의 `labelStyle` 색이 덮여 더 나빠진다.
        // 앱의 다른 선택 버튼(`_AmountButton`)과 같은 손그림 스타일로 맞춘다.
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final (code, name) in _options)
              InkWell(
                onTap: () {
                  if (current == code) return;
                  ref
                      .read(localePrefsProvider.notifier)
                      .set(code == null ? null : Locale(code));
                  onChanged();
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: current == code
                        ? const LinearGradient(
                            colors: [Color(0xFFFFD977), kHoney],
                          )
                        : null,
                    color: current == code ? null : const Color(0x22FFFFFF),
                    border: Border.all(
                      color: current == code
                          ? Colors.transparent
                          : const Color(0x33FFFFFF),
                    ),
                  ),
                  child: Text(
                    code == null ? l.languageSystem : name,
                    style: TextStyle(
                      color: current == code
                          ? kHoneyInk
                          : const Color(0xCCFFFFFF),
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// 홈 스킬 바의 **빈 칸**. 장착 칸은 열려 있는데 아직 안 낀 자리다.
///
/// 점선 원 + 옅은 더하기 — 눌러도 아무 일이 없는 자리라 **버튼처럼 보이지
/// 않게** 둔다(누를 수 있어 보이는데 반응이 없으면 고장으로 읽힌다).
class _EmptySkillSlot extends StatelessWidget {
  const _EmptySkillSlot({this.locked = false});

  /// 아직 열리지 않은 칸(난이도를 처음 밟으면 열린다, §2.8).
  final bool locked;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: locked ? 0.45 : 1,
    child: SizedBox(
      width: _kSkillBtn,
      height: _kSkillBtn,
      child: CustomPaint(
        painter: _DashedCirclePainter(),
        child: Center(
          child: Icon(
            locked ? Icons.lock_rounded : Icons.add_rounded,
            size: 11,
            color: const Color(0x40FFFFFF),
          ),
        ),
      ),
    ),
  );
}

class _DashedCirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..color = const Color(0x33FFFFFF);
    final r = size.width / 2 - 1;
    final c = Offset(size.width / 2, size.height / 2);
    const dash = 0.30; // 조각 / 빈틈 비율(라디안 단위로 12조각)
    for (var i = 0; i < 12; i++) {
      final a = i * 2 * math.pi / 12;
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        a,
        2 * math.pi / 12 * dash * 2,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter oldDelegate) => false;
}

/// 스킬 효과 — 4프레임을 짧게 넘겨 보여 준다.
///
/// 빛이라 오려 내지 않고 **밝기를 알파로** 바꿔 두었다(`tool/import_skill_fx.py`).
/// 그냥 겹쳐 그리면 가산 합성처럼 보인다. 그림이 없으면 아무것도 안 그린다 —
/// 효과가 없다고 전투가 달라지지는 않는다(§6 폴백).
class _SkillFx extends StatelessWidget {
  const _SkillFx({
    required this.id,
    required this.t,
    this.faint = false,
    this.tint,
  });

  /// 다 키운 스킬의 효과 색(보이는 것만).
  final SkillTint? tint;

  final String id;

  /// 패시브를 알리는 재생인가 — 옅게 깐다(§ 패시브는 상시라 또렷하면
  /// 액티브가 터진 것으로 오해된다).
  final bool faint;

  /// 발동 후 경과 시간(초).
  final double t;

  @override
  Widget build(BuildContext context) {
    const total = _PlayScreenState._fxDuration;
    final p = (t / total).clamp(0.0, 1.0);
    final frame = (p * 4).floor().clamp(0, 3) + 1;
    // 마지막 구간은 조금 더 흐려지게 — 4장만으로는 뚝 끊겨 보인다.
    final fade = p > 0.75 ? (1 - (p - 0.75) / 0.25).clamp(0.0, 1.0) : 1.0;
    Widget art = gameImage(
      'assets/images/fx/${id}_$frame.webp',
      width: _kFxSize,
      height: _kFxSize,
      fallback: const SizedBox.shrink(),
    );
    if (tint case final c?) {
      art = Transform.scale(
        scale: c.scale,
        child: ColorFiltered(
          colorFilter: ColorFilter.mode(
            Color(c.argb).withValues(alpha: 0.7),
            BlendMode.srcATop,
          ),
          child: art,
        ),
      );
    }
    return Opacity(opacity: fade * (faint ? 0.5 : 1.0), child: art);
  }
}

/// **개발자 모드 전용** — 스킬 효과 모션을 쿨타임 없이 돌려 본다.
///
/// 액티브는 쿨타임이 2분씩이고 탈피는 쓰러질 뻔해야 뜬다. 모션만 확인하려고
/// 그걸 기다릴 수는 없다. 게임 배경과 비슷한 어두운 판 위에 캐릭터 크기의
/// 원을 두고 그 위에 효과를 얹어, 실제 화면에서 어떻게 보일지 그대로 맞춘다.
class _SkillFxViewer extends StatefulWidget {
  const _SkillFxViewer({required this.cfg, required this.locale});

  final SkillConfig cfg;
  final String locale;

  @override
  State<_SkillFxViewer> createState() => _SkillFxViewerState();
}

class _SkillFxViewerState extends State<_SkillFxViewer>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  String? _id;
  double _t = 0;
  bool _loop = true;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
  }

  Duration _last = Duration.zero;

  void _tick(Duration now) {
    final dt = (now - _last).inMicroseconds / 1e6;
    _last = now;
    if (_id == null) return;
    setState(() {
      _t += dt.clamp(0.0, 0.05);
      if (_t >= _PlayScreenState._fxDuration) {
        // 반복이면 바로 다시 — 한 번만 보면 0.44초라 눈에 안 남는다.
        _t = _loop ? 0 : _PlayScreenState._fxDuration;
      }
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 효과 그림이 있는 스킬만 — 없는 것을 눌러도 아무 일이 없으면 고장으로 읽힌다.
    final ids = widget.cfg.skills.map((d) => d.id).toList();
    return GameDialog(
      title: '스킬 모션 보기',
      subtitle: _id == null ? '스킬을 고르세요' : null,
      iconWidget: skillButtonImage(
        'auto',
        size: 26,
        fallback: const Icon(Icons.play_circle_fill_rounded, size: 22),
      ),
      actions: [
        TextButton(
          onPressed: () => setState(() => _loop = !_loop),
          child: Text(_loop ? '반복 켬' : '반복 끔'),
        ),
        FilledButton(onPressed: popOnTap(context), child: const Text('닫기')),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 무대 — 게임 씬과 비슷한 어둡기. 가운데 원이 캐릭터 자리(92px).
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: const Color(0xFF16240D),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0x22FFFFFF)),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0x22FFFFFF),
                    border: Border.all(color: const Color(0x33FFFFFF)),
                  ),
                  alignment: Alignment.center,
                  child: const Text('🧑‍🌾', style: TextStyle(fontSize: 38)),
                ),
                if (_id case final fx?) _SkillFx(id: fx, t: _t),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              for (final id in ids)
                InkWell(
                  onTap: () => setState(() {
                    _id = id;
                    _t = 0;
                  }),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _id == id
                          ? const Color(0x33EBA52F)
                          : const Color(0x22FFFFFF),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _id == id ? kHoney : const Color(0x22FFFFFF),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        skillImage(
                          id,
                          size: 18,
                          fallback: const SizedBox.shrink(),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          widget.cfg.byId(id)?.name.resolve(widget.locale) ??
                              id,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
