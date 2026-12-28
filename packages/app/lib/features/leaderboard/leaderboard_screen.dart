import 'dart:async';

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../battle/league_board_screen.dart';

import '../../domain/auth_service.dart';
import '../../domain/combat_power.dart';
import '../../domain/providers.dart';
import '../../domain/pvp_backend.dart';
import '../../domain/save_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/art.dart';
import '../../ui/format.dart';
import '../../ui/labels.dart';
import '../../ui/event_badge.dart';
import '../../ui/tier_label.dart';
import '../../ui/colors.dart';
import '../../ui/rank_popup.dart';
import '../../ui/avatar.dart';

const _honey = kHoney;

/// 로그인(비익명) 시 내 현재 랭킹. 미로그인·실패·미확정이면 null.
/// 트로피/닉네임이 바뀔 때만 재조회(select) — 매 세이브마다 네트워크 호출 방지.
///
/// ⚠️ **레벨·진행도까지 넘겨야 한다.** `leaderboard()` 는 조회 전에 내 프로필을
/// upsert 하는데, 여기서 안 넘기면 `PvpProfile` 기본값(레벨 1·스테이지 1·회차 0)이
/// 그대로 서버를 덮어쓴다. 랭킹 화면을 여는 것만으로 자기 진행도가 1 로
/// 지워져서, 채팅에는 있는 사람이 진행도 랭킹에서는 사라졌다(2026-09-09 제보).
final myRankProvider = FutureProvider<int?>((ref) async {
  final auth = ref.watch(authServiceProvider);
  if (!auth.available || !auth.isSignedIn) return null;
  final trophies = ref.watch(
    saveControllerProvider.select((s) => s.asData?.value.pvpTrophies ?? 0),
  );
  final nickname = ref.watch(
    saveControllerProvider.select((s) => s.asData?.value.nickname ?? ''),
  );
  final save = ref.read(saveControllerProvider).value;
  final backend = ref.watch(pvpBackendProvider);
  try {
    final board = await backend.leaderboard(
      me: save == null
          ? PvpProfile(id: 'me', nickname: nickname, trophies: trophies)
          : PvpProfile.me(
              save,
              power: displayCombatPower(
                save,
                ref.read(gameDataProvider).value,
                ref.read(clockProvider).now().toUtc(),
              ),
              now: ref.read(clockProvider).now().toUtc(),
              battle: ref.read(gameDataProvider).value?.battleConfig,
            ),
      limit: 50,
    );
    if (!board.live) return null; // 폴백(NPC)은 순위로 쓰지 않는다
    for (final e in board.entries) {
      if (e.isMe) return e.rank;
    }
  } catch (_) {}
  return null;
});

/// 랭킹(리더보드) 화면. [PvpBackend] 를 통해 순위를 가져온다(로컬→추후 Supabase).
///
/// 축이 셋이다(트로피/레벨/진행도). 트로피 하나만 두면 **결투를 안 하는
/// 유저에겐 랭킹이 없다** — 이 게임의 주된 플레이는 방치 런이다.
class LeaderboardScreen extends ConsumerStatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  ConsumerState<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends ConsumerState<LeaderboardScreen> {
  RankingKind _kind = RankingKind.level;

  @override
  void initState() {
    super.initState();
    // 심연이 아직 안 열렸으면 진행도부터 — 첫 화면이 내가 없는 순위표였다(2026-12-28).
    if (ref.read(saveControllerProvider).value?.abyssUnlocked != true) {
      _abyss = false;
      _kind = RankingKind.stage;
    }
    // 지난번 확인 때와 진행도 순위가 달라졌으면 알려 준다.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(showRankPopup(context, ref));
    });
  }

  /// 첫 탭 = **심연 주간 순위**(2026-09-29 사장님 확정). 결투 트로피 순위는 리그별로 나뉘어
  /// 결투 탭 순위표로 옮겼다 — 전체 트로피 순위는 리그가 섞여 뜻이 없어졌다.
  bool _abyss = true;

  String _kindLabel(AppLocalizations l, RankingKind k) => switch (k) {
    RankingKind.trophies => l.rankKindTrophies,
    RankingKind.level => l.rankKindLevel,
    RankingKind.stage => l.rankKindStage,
  };

  /// 축 아이콘. 애셋이 있으면 그림, 없으면 글리프로 폴백한다(§6 아트 규칙).
  Widget _kindIcon(RankingKind k, {double size = 15}) => switch (k) {
    RankingKind.trophies => Text('🏆', style: TextStyle(fontSize: size)),
    RankingKind.level => Text(
      'Lv',
      style: TextStyle(
        fontSize: size - 2,
        color: _honey,
        fontWeight: FontWeight.w900,
      ),
    ),
    // 진행도(도달 스테이지) — 핀 이모지는 "위치"로 읽혀 진행도로 안 보인다.
    // 애셋을 넣으면 자동으로 그림으로 바뀐다.
    RankingKind.stage => gameImage(
      'assets/images/ui/rank_stage.webp',
      width: size,
      height: size,
      fallback: Icon(Icons.flag_rounded, size: size, color: _honey),
    ),
  };

  /// 축마다 점수 표기가 다르다 — 전부 🏆 로 쓰면 레벨 랭킹이 트로피처럼 보인다.
  /// 진행도 두 열 표기 — 왼쪽 열(난이도 이름).
  String _scoreTierName(AppLocalizations l, PvpProfile p) =>
      tierName(l, p.difficultyTier);

  /// 진행도 표기 — `보통 · 사냥터 3`(사냥터 구조, 2026-09-15).
  ///
  /// 예전엔 `2-001`(월드-스테이지)이었다. 사냥터 구조에서는 스테이지가 사냥터
  /// 시작점으로만 움직여 `-001` 이 늘 붙었고, 무엇을 뜻하는지 읽히지 않았다.
  String _progressText(AppLocalizations l, PvpProfile p) {
    final data = ref.read(gameDataProvider).value;
    // 극한 최종 사냥터 다음은 심연 역대 최고 층(2026-09-29) — `극한 · 심연 67층`.
    if (p.abyssBest > 0) {
      return l.rankProgressAbyss(tierName(l, p.difficultyTier), p.abyssBest);
    }
    return progressLabel(
      l,
      data?.roadmapConfig,
      p.difficultyTier,
      p.stageNumber,
      run: data?.runConfig,
    );
  }

  /// 진행도 둘째 줄 — 전투력. 같은 사냥터끼리는 **이 값으로 순서가 갈린다**
  /// (서버 정렬: 회차 → 사냥터 → 전투력). 모르면(구버전 앱) `—`.
  String _powerText(AppLocalizations l, PvpProfile p) {
    final v = p.power;
    return '${l.combatPowerLabel} ${v == null || v <= 0 ? '—' : formatCompact(v)}';
  }

  /// 레벨 표기 — 스테이지와 같은 이유로 **세 자리로 채운다**
  /// (`Lv100` · `Lv080` · `Lv001`). 자릿수가 줄마다 다르면 어떻게 정렬해도
  /// 삐뚤어 보인다(2026-09-01 지적 — 진행도에서 이미 같은 결론).
  /// 네 자리를 넘으면 채우지 않고 그대로 쓴다.
  String _scoreLevelDigits(PvpProfile p) =>
      'Lv${p.level.toString().padLeft(3, '0')}';

  String _scoreText(AppLocalizations l, PvpProfile p, RankingKind k) =>
      switch (k) {
        RankingKind.trophies => formatCompact(p.trophies),
        // 레벨도 회차를 앞에 붙인다 — `쉬움 Lv70` 과 `보통 Lv1` 이 한눈에
        // 구분돼야 "왜 저 사람이 위에 있지"가 설명된다.
        RankingKind.level =>
          '${tierName(l, p.difficultyTier)} ${_scoreLevelDigits(p)}',
        // 숫자만 보여주면 어느 구간인지 모른다 — `보통 · 사냥터 3`.
        RankingKind.stage => _progressText(l, p),
      };

  /// 점수 칸 — **고정 폭**. 자연 크기로 두면 줄마다 아이콘·숫자 위치가
  /// 제각각이라 "내 순위" 줄과도 안 맞는다(세로로 흐트러져 읽힌다).
  Widget _scoreCell(
    AppLocalizations l,
    PvpProfile p,
    RankingKind k, {
    required bool emphasize,
  }) => SizedBox(
    // 진행도는 두 줄(`보통 · 사냥터 3` / `전투력 1.2M`)이라 칸이 더 넓다.
    width: k == RankingKind.stage ? 128 : 96,
    child: Row(
      children: [
        // 진행도 아이콘은 그림(타일 프레임 포함)이라 글리프보다 여백이 필요하다.
        SizedBox(
          width: 24,
          child: Center(
            child: _kindIcon(k, size: k == RankingKind.stage ? 22 : 15),
          ),
        ),
        const SizedBox(width: 4),
        // 진행도(`쉬움 6-100`)는 자릿수가 줄마다 달라 한 덩어리로는 어떻게
        // 정렬해도 삐뚤어 보인다(2026-09-01 실기 지적 2회). 두 열로 가른다 —
        // 난이도 이름은 왼쪽 열, 숫자는 오른쪽 열에 **같은 폭 숫자**로.
        if (k == RankingKind.stage)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    _progressText(l, p),
                    maxLines: 1,
                    style: TextStyle(
                      color: emphasize ? _honey : const Color(0xCCFFFFFF),
                      fontWeight: emphasize ? FontWeight.w900 : FontWeight.w800,
                      fontSize: emphasize ? 13 : 12.5,
                    ),
                  ),
                ),
                const SizedBox(height: 1),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    _powerText(l, p),
                    maxLines: 1,
                    style: TextStyle(
                      color: emphasize
                          ? _honey.withValues(alpha: 0.85)
                          : const Color(0x88FFFFFF),
                      fontWeight: FontWeight.w700,
                      fontSize: 10.5,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          )
        else if (k == RankingKind.level) ...[
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                _scoreTierName(l, p),
                maxLines: 1,
                style: TextStyle(
                  color: emphasize ? _honey : const Color(0xCCFFFFFF),
                  fontWeight: emphasize ? FontWeight.w900 : FontWeight.w700,
                  fontSize: emphasize ? 13 : 12,
                ),
              ),
            ),
          ),
          SizedBox(
            width: 44,
            child: Text(
              _scoreLevelDigits(p),
              textAlign: TextAlign.right,
              maxLines: 1,
              style: TextStyle(
                color: emphasize ? _honey : const Color(0xCCFFFFFF),
                fontWeight: emphasize ? FontWeight.w900 : FontWeight.w700,
                fontSize: emphasize ? 14 : 12.5,
                // 숫자를 모두 같은 폭으로 — 자릿수가 달라도 세로줄이 맞는다.
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ] else
          Expanded(
            child: Text(
              _scoreText(l, p, k),
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: emphasize ? _honey : const Color(0xCCFFFFFF),
                fontWeight: emphasize ? FontWeight.w900 : FontWeight.w700,
                fontSize: emphasize ? 14 : 12.5,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final save = ref.watch(saveControllerProvider).requireValue;
    final data = ref.watch(gameDataProvider).requireValue;
    final cfg = data.battleConfig ?? const BattleConfig();
    final rules = data.chatRules ?? const ChatRules();
    final backend = ref.watch(pvpBackendProvider);
    final me = PvpProfile.me(
      save,
      power: displayCombatPower(
        save,
        data,
        ref.read(clockProvider).now().toUtc(),
      ),
      // 진행도 내 줄의 심연 값 = 이번 주 층(주가 바뀌고 아직 안 들어갔으면 0 — 서버 값과 같게).
      now: ref.read(clockProvider).now().toUtc(),
      battle: data.battleConfig,
    );

    if (_abyss) {
      return Scaffold(
        appBar: AppBar(title: Text(l.rankingTitle)),
        body: Column(
          children: [
            _kindTabs(l),
            const Expanded(child: LeagueBoardView(abyss: true)),
          ],
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l.rankingTitle)),
      body: FutureBuilder<Leaderboard>(
        // 축을 바꾸면 다시 조회한다 — key 가 없으면 FutureBuilder 가 이전
        // 결과를 그대로 들고 있어 탭만 바뀌고 목록은 그대로다.
        key: ValueKey(_kind),
        future: backend.leaderboard(me: me, limit: 50, kind: _kind),
        builder: (context, snap) {
          if (!snap.hasData) {
            return Column(
              children: [
                _kindTabs(l),
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
            );
          }
          final board = snap.data!;
          // 서버에서 못 받았으면 가짜(NPC) 순위를 진짜처럼 보이지 않고 안내만(2026-11-12 사장님 확정 —
          // 연결이 나쁠 때 한국어 가짜 이름이 영어·일본어 유저에게도 순위로 떴다).
          if (!board.live) {
            return Column(
              children: [
                _kindTabs(l),
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l.leaderboardLoadFail,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => setState(() {}),
                          child: Text(l.retryButton),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }
          return Column(
            children: [
              _kindTabs(l),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 6),
                color: const Color(0x22000000),
                child: Text(
                  // **이번 조회가 실제로 서버에서 왔는지**로 안내한다.
                  // 백엔드 종류로 쓰면 조회 실패로 NPC 를 보여주면서도
                  // "온라인 랭킹"이라고 우기게 된다.
                  board.live ? l.leaderboardOnlineNote : l.leaderboardLocalNote,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0x99FFFFFF),
                    fontSize: 11,
                  ),
                ),
              ),
              Expanded(
                child: Builder(
                  builder: (context) {
                    final entries = board.entries;
                    final myRank = entries
                        .firstWhere(
                          (e) => e.isMe,
                          orElse: () => LeaderboardEntry(
                            rank: 0,
                            profile: me,
                            isMe: true,
                          ),
                        )
                        .rank;
                    return Column(
                      children: [
                        Padding(
                          // 좌우 여백은 **목록 줄과 같은 24**(margin 12 +
                          // padding 12). 다르면 내 점수와 목록 점수가
                          // 세로로 어긋나 보인다.
                          padding: const EdgeInsets.fromLTRB(24, 10, 24, 6),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.emoji_events_rounded,
                                color: _honey,
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  myRank >= 1
                                      ? l.leaderboardMyRank(myRank)
                                      : l.leaderboardUnranked,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              _scoreCell(l, me, _kind, emphasize: true),
                            ],
                          ),
                        ),
                        const Divider(height: 1, color: Color(0x22FFFFFF)),
                        Expanded(
                          child: ListView.builder(
                            // 마지막 줄이 **기기 하단 바에 가려지지 않게** 그만큼 더
                            // 띄운다. 안드로이드 제스처 바·아이폰 홈 인디케이터 높이가
                            // viewPadding.bottom 이다(0인 기기도 있어 그대로 더한다).
                            padding: EdgeInsets.only(
                              top: 6,
                              bottom:
                                  6 + MediaQuery.viewPaddingOf(context).bottom,
                            ),
                            itemCount: entries.length,
                            itemBuilder: (context, i) =>
                                _row(cfg, entries[i], rules, l),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  bool _on(bool abyss, RankingKind k) =>
      abyss ? _abyss : (!_abyss && _kind == k);

  /// 랭킹 축 선택 탭.
  Widget _kindTabs(AppLocalizations l) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
    child: Row(
      children: [
        for (final (abyss, k) in [
          (true, RankingKind.trophies),
          (false, RankingKind.level),
          (false, RankingKind.stage),
        ])
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: GestureDetector(
                onTap: () => setState(() {
                  _abyss = abyss;
                  if (!abyss) _kind = k;
                }),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _on(abyss, k)
                        ? _honey.withValues(alpha: 0.22)
                        : const Color(0x18FFFFFF),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _on(abyss, k) ? _honey : const Color(0x22FFFFFF),
                    ),
                  ),
                  child: Text(
                    abyss ? l.boardTabAbyss : _kindLabel(l, k),
                    style: TextStyle(
                      color: _on(abyss, k) ? _honey : const Color(0x99FFFFFF),
                      fontWeight: FontWeight.w900,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _row(
    BattleConfig cfg,
    LeaderboardEntry e,
    ChatRules rules,
    AppLocalizations l,
  ) {
    final league = cfg.leagueFor(e.profile.trophies);
    final rankColor = switch (e.rank) {
      1 => kHoney,
      2 => const Color(0xFFC0C7D0),
      3 => const Color(0xFFB87333),
      _ => const Color(0x99FFFFFF),
    };
    // 상위 3위는 **줄 자체가 달라야** 한다. 숫자 색만 바꿔서는 스크롤하며
    // 훑을 때 1등이 어디인지 안 보인다 — 순위표의 목적이 "누가 위인가"다.
    // ⚠️ `<= 3` 만 보면 **순위권 밖(0)** 이 1~3위 강조를 뒤집어쓴다.
    final top = e.rank >= 1 && e.rank <= 3;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: top ? 12 : 9),
      decoration: BoxDecoration(
        color: e.isMe
            ? _honey.withValues(alpha: 0.16)
            : (top
                  ? rankColor.withValues(alpha: 0.13)
                  : const Color(0x18000000)),
        borderRadius: BorderRadius.circular(10),
        border: e.isMe
            ? Border.all(color: _honey.withValues(alpha: 0.7))
            : (top
                  ? Border.all(color: rankColor.withValues(alpha: 0.55))
                  : null),
        boxShadow: top
            ? [
                BoxShadow(
                  color: rankColor.withValues(alpha: 0.22),
                  blurRadius: 10,
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text(
              e.rank >= 1 ? '${e.rank}' : '—',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: rankColor,
                fontWeight: FontWeight.w900,
                fontSize: top ? 19 : 15,
                shadows: top
                    ? [
                        Shadow(
                          color: rankColor.withValues(alpha: 0.6),
                          blurRadius: 8,
                        ),
                      ]
                    : null,
              ),
            ),
          ),
          const SizedBox(width: 6),
          // 리그 뱃지는 **트로피 랭킹에서만** 의미가 있다 — 레벨/진행도 줄에
          // 붙이면 그 유저의 결투 등급인 것처럼 읽힌다.
          if (_kind == RankingKind.trophies) ...[
            // 아이콘 **칸**은 고정폭이다. 그림 크기(24/16)만 다르게 두면
            // 닉네임 시작점이 줄마다 어긋나 표 전체가 흐트러져 보인다.
            SizedBox(
              width: 26,
              child: Center(child: leagueIcon(league.id, size: top ? 24 : 16)),
            ),
            const SizedBox(width: 6),
          ],
          // ⚠️ 이름+뱃지를 **하나의 Expanded** 로 묶는다.
          //
          // `Flexible(이름) + Spacer()` 로 두면 둘 다 flex 1 이라 남은 공간을
          // 반씩 나눠 갖는다. 이름이 짧을수록 안 쓴 공간이 **줄 끝에 남아**
          // 점수 칸이 왼쪽으로 딸려온다 — 줄마다 트로피 위치가 달라 보이던
          // 원인이다(2026-08-27 실기). Expanded 하나면 남는 공간이 전부
          // 이름 칸으로 가고 점수는 항상 오른쪽 끝에 붙는다.
          // 프로필 그림(2026-10-10) — 순위 숫자와 이름 사이. 크게(사장님 요청) · 내 줄은 지금 고른 그림.
          AvatarCircle(
            id: e.isMe
                ? (ref.watch(
                        saveControllerProvider.select((s) => s.value?.avatar),
                      ) ??
                      e.profile.avatar)
                : e.profile.avatar,
            size: top ? 50 : 44,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // 대회 회차 뱃지 — 리그 뱃지와 달리 **모든 축**에 붙는다.
                // 결투를 안 하는 유저도 대회에는 나가고, 그게 이 표식의 요지다.
                // ⚠️ 이름 **위**에 둔다. 옆에 두면 `1회차 챔피언` 칩이 폭을
                // 먹어 이름이 잘렸다(2026-09-15 실기 지적).
                EventBadgeChip(
                  id: e.badge,
                  size: top ? 11 : 10,
                  margin: EventBadgeChip.aboveName,
                ),
                Text(
                  // 부적절한 닉네임은 표시 단계에서 대체(채팅과 같은 기준).
                  rules.maskNickname(
                    e.profile.nickname,
                    fallback: l.nicknameFallback,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: (e.isMe || top)
                        ? FontWeight.w900
                        : FontWeight.w600,
                    fontSize: top ? 15 : 13.5,
                  ),
                ),
              ],
            ),
          ),
          _scoreCell(l, e.profile, _kind, emphasize: e.isMe),
        ],
      ),
    );
  }
}
