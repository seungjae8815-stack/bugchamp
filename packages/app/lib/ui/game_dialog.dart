import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart';

import '../domain/audio_service.dart';
import '../l10n/app_localizations.dart';
import 'art.dart';
import 'format.dart';
import 'labels.dart';
import 'colors.dart';

const _honey = kHoney;

/// 팝업 내용 여백. 액자 테두리(26논리px)보다 넉넉해야 글자가 나무를 타지 않는다.
const kDialogFramePadding = EdgeInsets.fromLTRB(30, 28, 30, 26);

/// 액자 애셋이 없을 때 — 조용히 그라데이션 틀만 쓴다(폴백, §6).
void _frameMissing(Object e, StackTrace? s) {}

/// 등급·영예 아트를 팝업 제목에 쓴다(트로피·계급장·왕관).
Widget rankImageDlg(String name, {double size = 30}) => rankImage(
  name,
  size: size,
  fallback: Icon(
    switch (name) {
      'promote' => Icons.military_tech_rounded,
      'crown' => Icons.workspace_premium_rounded,
      _ => Icons.emoji_events_rounded,
    },
    size: size * 0.75,
    color: _honey,
  ),
);

/// 팝업 버튼 아트(9분할). `backgroundBuilder` 는 버튼의 배경색 **위에** 그려지고
/// 버튼 모양으로 잘린다 — 그래서 호출부가 준 `backgroundColor` 를 덮는다.
/// 애셋이 없으면 아무것도 그리지 않아 예전 색 버튼이 그대로 보인다(폴백, §6).
///
/// ⚠️ **팝업 안에서만** 쓴다(GameDialog 가 테마를 덮어쓴다). 앱 전체에 걸면
/// 홈·상점의 버튼 94개까지 나무로 바뀐다 — 요청 범위를 넘는다.
ButtonStyle _artButtonStyle(
  String asset,
  Rect slice, {
  Color fg = const Color(0xFFFFF3D0),
  Color fgOff = const Color(0xFFD8D2C4),
  Shadow shadow = const Shadow(color: Color(0xCC000000), blurRadius: 3),
}) => ButtonStyle(
  shape: const WidgetStatePropertyAll(StadiumBorder()),
  // ⚠️ **글자색을 반드시 준다.** 배경은 아트가 그리는데 글자는 머티리얼
  // 기본색(FilledButton=onPrimary · TextButton=primary)이라, 나무·황동 위에서
  // 글자가 묻어 버튼이 비어 보였다(실기 지적 2026-09-20: 확률 보기·닫기·
  // 소탕·승급이 전부 안 읽혔다). 크림색 + 검은 그림자는 두 아트 모두에서 읽힌다.
  foregroundColor: WidgetStateProperty.resolveWith(
    // 비활성도 **읽혀야 한다** — 0x99 크림은 회색 판 위에서 묻혔다(2026-10-01 실기).
    (states) => states.contains(WidgetState.disabled) ? fgOff : fg,
  ),
  textStyle: WidgetStatePropertyAll(
    TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5, shadows: [shadow]),
  ),
  iconColor: WidgetStatePropertyAll(fg),
  // 아트가 배경을 담당하므로 그림자는 끈다(나무 위에 회색 그늘이 겹친다).
  elevation: const WidgetStatePropertyAll(0),
  shadowColor: const WidgetStatePropertyAll(Colors.transparent),
  // 비활성 = **회색 판**(채도 0)으로 "못 누름"을 보이고 글씨는 또렷하게 둔다.
  // 예전엔 판 전체를 0.4 로 흐려서 글씨까지 같이 사라졌다(2026-10-01 실기 — 그림을 따로 그릴 필요 없음).
  backgroundBuilder: (context, states, child) {
    final off = states.contains(WidgetState.disabled);
    final art = DecoratedBox(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: ExactAssetImage(asset, scale: 3),
          centerSlice: slice,
          fit: BoxFit.fill,
          onError: _frameMissing,
          colorFilter: off ? _greyFilter : null,
        ),
      ),
      child: child,
    );
    return off ? Opacity(opacity: 0.75, child: art) : art;
  },
);

/// 비활성 버튼 판 — 채도 0 · 조금 어둡게.
const _greyFilter = ColorFilter.matrix(<double>[
  0.24, 0.47, 0.09, 0, -18, //
  0.24, 0.47, 0.09, 0, -18, //
  0.24, 0.47, 0.09, 0, -18, //
  0, 0, 0, 1, 0, //
]);

// 황동(확인·실행) = **진갈색 글씨**(2026-10-02 출시 점검 — 크림 글씨는 황동 위 대비 약 2.7:1 이라 흐렸고,
// gameDialogButton 은 진갈색이라 같은 버튼이 두 가지 글자색이었다). 비활성(회색 판)도 진하게.
final _primaryBtn = _artButtonStyle(
  'assets/images/ui/dialog/btn_primary.webp',
  const Rect.fromLTRB(57, 2, 549, 130),
  fg: kHoneyInk,
  fgOff: const Color(0xFF2E2A24),
  shadow: const Shadow(color: Color(0x55FFF3D0), blurRadius: 2),
);
final _secondaryBtn = _artButtonStyle(
  'assets/images/ui/dialog/btn_secondary.webp',
  const Rect.fromLTRB(54, 2, 443, 130),
);

/// 닫기 버튼 콜백 — `popOnTap(context)` 대신 쓴다(2026-10-29 1.0.27 크래시 `showRewardPopup`).
///
/// 버튼을 **만드는 순간** 네비게이터를 잡아 두고, 누를 때 그것으로 닫는다. 바깥 [context] 로 누를 때 찾으면,
/// 팝업이 떠 있는 사이 그 위젯이 사라졌을 때(받은 우편·선물 칸이 목록에서 빠짐 · 앱 셸이 타이틀로 바뀜)
/// `Navigator.of` 가 "Null check operator used on a null value" 로 앱을 죽였다(rank_popup 의 2026-10-02 크래시와 같은 꼴).
/// 어떤 경우에도 던지지 않는다 — 잡을 네비게이터가 없으면 아무것도 안 한다.
/// ⚠️ [result] 는 **지금** 값을 잡는다 — 누르는 순간의 값(입력칸 등)을 넘기는 곳은 쓰지 않는다.
VoidCallback popOnTap(BuildContext context, [Object? result]) {
  NavigatorState? find() =>
      context.mounted ? Navigator.maybeOf(context, rootNavigator: true) : null;
  final held = find();
  return () {
    final nav = held != null && held.mounted ? held : find();
    if (nav != null && nav.canPop()) nav.pop(result);
  };
}

/// 게임 톤(다크그린 + 허니 테두리)으로 통일된 다이얼로그. 모든 팝업은 이걸 쓴다.
Future<T?> showGameDialog<T>(
  BuildContext context, {
  required String title,
  IconData? icon,

  /// 아이콘 대신 그림을 넣고 싶을 때(장비 등). [icon] 보다 우선한다.
  Widget? iconWidget,
  String? subtitle,

  /// 제목 바로 옆(같은 줄)에 붙는 작은 위젯 — 스킨 뱃지 등.
  Widget? titleTrailing,
  required Widget content,
  List<Widget> actions = const [],
  bool barrierDismissible = true,
}) {
  // 치워지는 화면에서는 띄우지 않는다(2026-10-27 1.0.26 크래시 `_showOfflineReward`·`_showSoftUpdate`).
  // 타이틀로 되돌리는(`pushAndRemoveUntil`) 동안 옛 화면은 애니메이션이 끝날 때까지 mounted 라 팝업이 **새 화면 위에**
  // 떴고, 옛 화면이 내려간 뒤 버튼이 그 화면의 context 로 `Navigator.pop` 을 불러 `navigator!` 에서 죽었다.
  // 치워지는 라우트는 `removing` 이라 `isActive` 가 false 다(시트가 위에 덮인 화면은 여전히 active — 그대로 뜬다).
  final host = context.mounted ? ModalRoute.of(context) : null;
  if (!context.mounted || (host != null && !host.isActive)) {
    return Future<T?>.value();
  }
  return showDialog<T>(
    context: context,
    barrierColor: const Color(0xB3000000),
    barrierDismissible: barrierDismissible,
    builder: (ctx) => GameDialog(
      title: title,
      icon: icon,
      iconWidget: iconWidget,
      subtitle: subtitle,
      titleTrailing: titleTrailing,
      actions: actions,
      child: content,
    ),
  );
}

class GameDialog extends StatelessWidget {
  const GameDialog({
    super.key,
    required this.title,
    required this.child,
    this.icon,
    this.iconWidget,
    this.subtitle,
    this.titleTrailing,
    this.actions = const [],
  });

  final String title;

  /// 제목 바로 옆(같은 줄)에 붙는 작은 위젯 — 스킨 뱃지 등.
  final Widget? titleTrailing;
  final IconData? icon;
  final Widget? iconWidget;
  final String? subtitle;
  final Widget child;
  final List<Widget> actions;

  Widget _titleText(String title) => Text(
    title,
    textAlign: TextAlign.center,
    style: const TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.w900,
      fontSize: 16.5,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      // 바깥 여백을 줄여 본문 폭을 넓힌다 — 액자·속판 여백까지 빠져 360dp 폰에서 본문이 약 208px 였다
      // (2026-10-02 출시 점검: 줄바꿈이 이상하다·칸에서 잘린다의 공통 원인).
      insetPadding: const EdgeInsets.symmetric(horizontal: 18),
      child: Theme(
        // 팝업 안의 버튼만 나무 아트로. 확인·실행 = 황동, 취소·닫기 = 회색 나무.
        //
        // ⚠️ **merge 는 수신자가 이긴다**(`a.merge(b)` = a 의 값을 남기고
        // 빈 칸만 b 로 채운다). 전역 테마를 앞에 두면 거기서 정한 값이
        // 팝업 스타일을 덮어 버린다 — `main.dart` 의 `styleFrom` 이
        // disabled 색만 주려고 해도 `foregroundColor` **속성 전체**를
        // 채워 놓기 때문에, 팝업이 준 글자색이 통째로 무시됐다
        // (2026-09-20: 글자색을 넣었는데 화면이 그대로였던 원인).
        // 그래서 **팝업 스타일을 앞에** 둔다.
        data: theme.copyWith(
          filledButtonTheme: FilledButtonThemeData(
            style: _primaryBtn.merge(theme.filledButtonTheme.style),
          ),
          textButtonTheme: TextButtonThemeData(
            style: _secondaryBtn.merge(theme.textButtonTheme.style),
          ),
          // 승급 팝업의 재료 목록(체크박스)·등급 칩도 같은 판 위에 있다.
          checkboxTheme: theme.checkboxTheme.copyWith(
            fillColor: WidgetStateProperty.resolveWith(
              (st) => st.contains(WidgetState.selected)
                  ? _honey
                  : const Color(0x22FFFFFF),
            ),
            checkColor: const WidgetStatePropertyAll(kHoneyInk),
            side: const BorderSide(color: Color(0x88FFFFFF)),
          ),
          chipTheme: theme.chipTheme.copyWith(
            backgroundColor: const Color(0x22FFFFFF),
            selectedColor: _honey,
            labelStyle: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
            secondaryLabelStyle: const TextStyle(
              color: kHoneyInk,
              fontWeight: FontWeight.w900,
              fontSize: 12,
            ),
            side: const BorderSide(color: Color(0x33FFFFFF)),
            checkmarkColor: kHoneyInk,
          ),
        ),
        child: Container(
          // 나무 액자 아트(9분할) — 애셋이 없으면 예전 그라데이션 틀로 떨어진다.
          // 내용 여백은 **테두리 두께(26)보다 커야** 글자가 나무에 올라타지 않는다.
          padding: kDialogFramePadding,
          decoration: BoxDecoration(
            image: const DecorationImage(
              image: ExactAssetImage(
                'assets/images/ui/dialog/frame.webp',
                // 3배 해상도로 저장했다 — scale 을 주지 않으면 centerSlice 의
                // 모서리가 원본 픽셀(77) 그대로 찍혀 테두리가 3배로 두꺼워진다.
                scale: 3,
              ),
              centerSlice: Rect.fromLTRB(77, 76, 499, 494),
              fit: BoxFit.fill,
              onError: _frameMissing,
            ),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xF21F2E13), Color(0xF20E1608)],
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(color: Color(0x99000000), blurRadius: 18),
            ],
          ),
          child: Container(
            // 나무 액자 가운데는 밝은 올리브다 — 그 위에 흰 글씨를 바로 얹으면
            // 대비가 모자라 흐릿하게 읽힌다. **어두운 속판**을 깔아 글씨를
            // 받치고, 나무는 테두리로만 보이게 한다.
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: BoxDecoration(
              color: const Color(0xD9121C0A),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0x33000000)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 머리말도 **가운데**로. 본문은 대부분 가운데 정렬인데 제목만
                // 왼쪽이라 창 전체가 어긋나 보였다(실기 지적 2026-09-18).
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (iconWidget != null) ...[
                      SizedBox(width: 40, height: 40, child: iconWidget),
                      const SizedBox(width: 10),
                    ] else if (icon != null) ...[
                      // 글리프 대신 그림(2026-11-24 사장님 — 창마다 그림). 대응표에 없거나 그림이 없으면 글리프.
                      dialogGlyphArt(icon!, size: 40),
                      const SizedBox(width: 10),
                    ],
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          if (titleTrailing == null)
                            _titleText(title)
                          else
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(child: _titleText(title)),
                                titleTrailing!,
                              ],
                            ),
                          if (subtitle != null)
                            Text(
                              subtitle!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: _honey,
                                fontWeight: FontWeight.w700,
                                fontSize: 11.5,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1, color: Color(0x33EBA52F)),
                ),
                // 본문은 **스크롤 가능**해야 한다 — 설정·계정처럼 줄이 많은 창은
                // 작은 화면에서 다이얼로그가 화면보다 커진다(세로 오버플로우).
                // 머리말·버튼은 고정하고 본문만 흐르게 둔다.
                Flexible(child: SingleChildScrollView(child: child)),
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  // 버튼은 **줄바꿈**한다. 한 줄 고정이면 버튼이 3개만 넘어도
                  // 가로로 넘쳐 잘린다(계정 창 = 닫기·로그인·삭제·약관).
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 8,
                    children: actions,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 게임 다이얼로그용 주/보조 버튼.
Widget gameDialogButton(
  String label,
  VoidCallback onPressed, {
  bool primary = true,
  Color? color,
}) {
  if (primary) {
    if (color != null) {
      // 색을 지정한 버튼(삭제·초기화·신고 = 붉은색)은 **단색 판**으로 그린다. 팝업 테마의
      // 황동 아트(`backgroundBuilder`)가 `backgroundColor` 를 덮어 위험 버튼이 확인 버튼과
      // 똑같이 보였다(2026-10-02 출시 점검). 속성별로 테마가 채워지므로 빌더를 직접 준다.
      return FilledButton(
        onPressed: onPressed,
        style: ButtonStyle(
          foregroundColor: const WidgetStatePropertyAll(Color(0xFFFFF3D0)),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 13.5,
              shadows: [Shadow(color: Color(0xCC000000), blurRadius: 3)],
            ),
          ),
          backgroundBuilder: (context, states, child) => DecoratedBox(
            decoration: ShapeDecoration(
              color: states.contains(WidgetState.disabled)
                  ? const Color(0xFF5A4A44)
                  : color,
              shape: const StadiumBorder(
                side: BorderSide(color: Color(0x55000000)),
              ),
            ),
            child: child,
          ),
        ),
        child: Text(label),
      );
    }
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: _honey,
        foregroundColor: kHoneyInk,
        // 크기는 팝업 테마(13.5)와 맞춘다 — 굵기만 덮으려다 크기까지 덮여 14px 로 달랐다.
        textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
      ),
      child: Text(label),
    );
  }
  return TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(foregroundColor: const Color(0xCCFFFFFF)),
    child: Text(label),
  );
}

/// 보상(골드 + 재료들)을 종류별로 나열하는 위젯. 팝업 본문에 넣는다.
Widget gameRewardList(
  BuildContext context, {
  int gold = 0,
  int xp = 0,
  Map<MaterialKind, int> materials = const {},
}) {
  final l = AppLocalizations.of(context);
  final rows = <Widget>[];
  if (gold > 0) {
    rows.add(_rewardRow(goldIcon(size: 26), l.curGold, formatCompact(gold)));
  }
  if (xp > 0) {
    rows.add(
      _rewardRow(
        gameImage(
          'assets/images/upgrades/xp.webp',
          width: 26,
          height: 26,
          fallback: const Text('🔷', style: TextStyle(fontSize: 20)),
        ),
        l.offlineXpLabel,
        formatCompact(xp),
      ),
    );
  }
  for (final k in MaterialKind.values) {
    final v = materials[k] ?? 0;
    if (v <= 0) continue;
    rows.add(
      _rewardRow(
        materialImage(k, size: 26, fallback: Icon(materialIcon(k), size: 22)),
        materialLabel(l, k),
        formatCompact(v),
      ),
    );
  }
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < rows.length; i++) ...[
        if (i > 0) const SizedBox(height: 8),
        rows[i],
      ],
    ],
  );
}

Widget _rewardRow(Widget icon, String name, String amount) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
  decoration: BoxDecoration(
    color: const Color(0x22000000),
    borderRadius: BorderRadius.circular(10),
    border: Border.all(color: const Color(0x1AFFFFFF)),
  ),
  child: Row(
    children: [
      SizedBox(width: 26, height: 26, child: Center(child: icon)),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
      Text(
        '+$amount',
        style: const TextStyle(
          color: _honey,
          fontWeight: FontWeight.w900,
          fontSize: 15,
        ),
      ),
    ],
  ),
);

/// 창 제목 글리프 → 그림(`assets/images/` 아래 경로, 2026-11-24 사장님 "창마다 그림이 없다").
/// [showGameDialog] 의 `icon:` 을 여기서 그림으로 바꿔 그린다 — 창마다 고치지 않고 이 표 한 곳.
/// 같은 글리프를 다른 뜻으로 쓰는 창은 호출부에서 `iconWidget:` 으로 따로 준다. 표에 없는 글리프는 예전 원 안 글리프.
final _glyphArt = <IconData, String>{
  Icons.pets_rounded: 'ui/icon/equip.webp', // 펫 장착 안내
  Icons.warning_amber_rounded: 'ui/icon/warning.webp',
  Icons.exit_to_app_rounded: 'ui/icon/game_exit.webp',
  Icons.healing_rounded: 'ui/icon/injury.webp',
  Icons.campaign_rounded: 'ui/icon/home_notice.webp',
  Icons.bug_report_rounded: 'ui/nav/battle.webp',
  Icons.sports_mma_rounded: 'ui/nav/battle.webp',
  Icons.groups_rounded: 'ui/guild/tab_members.webp',
  Icons.help_outline_rounded: 'ui/icon/set_guide.webp',
  Icons.hardware_outlined: 'ui/hammer.webp',
  Icons.tune_rounded: 'ui/dlg/filter.webp',
  Icons.workspace_premium_rounded: 'ui/rank/crown.webp',
  Icons.auto_fix_high_rounded: 'ui/research/starPolish.webp',
  Icons.percent_rounded: 'ui/icon/odds.webp',
  Icons.lock_open_rounded: 'ui/skill/gradeup.webp',
  Icons.auto_awesome_rounded: 'ui/icon/star_up.webp',
  Icons.auto_awesome: 'ui/abyss_emblem.webp',
  Icons.bolt_rounded: 'ui/icon/instant.webp',
  Icons.support_agent_rounded: 'ui/icon/support.webp',
  Icons.flag_rounded: 'ui/icon/flag.webp',
  Icons.delete_outline_rounded: 'ui/icon/trash.webp',
  Icons.delete_forever_rounded: 'ui/icon/trash.webp',
  Icons.block_rounded: 'ui/icon/block.webp',
  Icons.style_rounded: 'ui/cards/vital.webp',
  Icons.emoji_events_rounded: 'ui/rank/trophy.webp',
  Icons.restart_alt_rounded: 'ui/icon/reset.webp',
  Icons.info_outline_rounded: 'ui/icon/set_info.webp',
  Icons.info_rounded: 'ui/icon/set_info.webp',
  Icons.edit_rounded: 'ui/icon/edit.webp',
  Icons.badge_rounded: 'ui/icon/edit.webp',
  Icons.water_drop_rounded: 'materials/jelly.webp',
  Icons.nights_stay_rounded: 'ui/abyss_emblem.webp',
  Icons.star_rounded: 'ui/icon/set_review.webp',
  Icons.trending_up_rounded: 'ui/icon/growth.webp',
  Icons.whatshot_rounded: 'ui/icon/boss_challenge.webp',
  Icons.directions_run_rounded: 'ui/icon/flee.webp',
  Icons.swap_horiz_rounded: 'ui/icon/swap.webp',
  Icons.play_circle_fill_rounded: 'ui/dlg/gift.webp',
  Icons.card_giftcard_rounded: 'ui/dlg/reward.webp',
  Icons.account_circle_rounded: 'ui/icon/set_account.webp',
  Icons.face_rounded: 'ui/icon/set_account.webp',
  Icons.logout_rounded: 'ui/icon/logout.webp',
  Icons.cloud_sync_rounded: 'ui/icon/set_cloud.webp',
  Icons.cloud_off_rounded: 'ui/icon/set_offline.webp',
  Icons.alt_route_rounded: 'ui/research/doctrine_vanguard.webp',
  Icons.science_rounded: 'ui/tab/research.webp',
  Icons.menu_book_rounded: 'ui/dex.webp',
  Icons.blur_on_rounded: 'ui/icon/essence.webp',
  Icons.casino_rounded: 'ui/icon/passive_reroll.webp',
  Icons.straighten_rounded: 'ui/rank_stage.webp',
  Icons.diamond_rounded: 'ui/icon/stone_element.webp',
  Icons.psychology_rounded: 'ui/icon/stone_temperament.webp',
  Icons.call_split: 'ui/icon/disassemble.webp',
  Icons.auto_awesome_motion: 'ui/auto_synth.webp',
  Icons.system_update_rounded: 'ui/icon/update.webp',
  Icons.event_note_rounded: 'ui/icon/attendance.webp',
  Icons.checklist_rounded: 'ui/icon/today.webp',
  Icons.settings_rounded: 'ui/icon/home_settings.webp',
};

/// [icon] 의 창 제목 그림 — 대응표에 없거나 그림 파일이 없으면 예전처럼 원 안 글리프.
Widget dialogGlyphArt(IconData icon, {double size = 40}) {
  final glyph = Container(
    width: 34,
    height: 34,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: const Color(0x33EBA52F),
      shape: BoxShape.circle,
      border: Border.all(color: const Color(0x88EBA52F)),
    ),
    child: Icon(icon, color: _honey, size: 19),
  );
  final path = _glyphArt[icon];
  if (path == null) return glyph;
  return gameImage(
    'assets/images/$path',
    width: size,
    height: size,
    fallback: glyph,
  );
}

/// 보상 획득 결과 팝업(획득한 재화 종류별 나열).
Future<void> showRewardPopup(
  BuildContext context, {
  required String title,
  String? subtitle,
  IconData icon = Icons.card_giftcard_rounded,

  /// 아이콘 대신 그림. [icon] 보다 우선한다(팝업 제목 아트).
  Widget? iconWidget,
  int gold = 0,
  Map<MaterialKind, int> materials = const {},
}) {
  final l = AppLocalizations.of(context);
  AudioService.instance.sfxReward();
  return showGameDialog<void>(
    context,
    title: title,
    iconWidget: iconWidget,
    subtitle: subtitle,
    icon: icon,
    content: gameRewardList(context, gold: gold, materials: materials),
    actions: [gameDialogButton(l.actionClose, popOnTap(context))],
  );
}
