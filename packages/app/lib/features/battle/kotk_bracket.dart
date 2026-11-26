import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/art.dart';
import '../../ui/game_dialog.dart' show rankImageDlg;

const _gold = Color(0xFFFFD977);
const _line = Color(0xFF8A6A2A);

/// 왕중왕전 대진표 — **가지 모양 그림**(2026-11-24 사장님: 글 목록은 누가 누구를 이겼는지 따라가기 어려웠다).
///
/// 왼쪽 첫 라운드에서 오른쪽 결승·우승까지. 칸마다 곤충 그림 · 닉네임 · 이긴 판 수, 이긴 쪽은 금색 · 진 쪽은 흐리게,
/// 내 곤충이 지나간 경기는 테두리를 밝게. 손가락으로 밀어 옮기고 두 손가락으로 확대·축소한다.
/// [data] = 서버 `/kotk` 의 한 주 대진(`entrants` · `rounds`).
class KotkBracketPage extends ConsumerStatefulWidget {
  const KotkBracketPage({super.key, required this.title, required this.data});

  final String title;
  final Map data;

  @override
  ConsumerState<KotkBracketPage> createState() => _KotkBracketPageState();
}

class _KotkBracketPageState extends ConsumerState<KotkBracketPage> {
  final _view = TransformationController();
  bool _whole = false;

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  static const _colW = 176.0;
  static const _gap = 30.0;
  static const _matchH = 76.0;
  static const _slot = 92.0;
  static const _headH = 40.0;
  static const _champW = 150.0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final title = widget.title;
    final data = widget.data;
    final locale = Localizations.localeOf(context).languageCode;
    final species = ref.watch(gameDataProvider).value?.speciesById ?? const {};
    final ents = (data['entrants'] as List? ?? const []).cast<Map>();
    final rounds = [
      for (final r in data['rounds'] as List? ?? const [])
        (r as List).cast<Map>(),
    ];
    final first = rounds.isEmpty ? 0 : rounds.first.length;
    final width = rounds.length * (_colW + _gap) + _champW + 24;
    final height = _headH + first * _slot + 24;
    double cy(int r, int i) => _headH + (i + 0.5) * _slot * (1 << r);
    double left(int r) => 12 + r * (_colW + _gap);
    final champ = ents.where((e) => e['place'] == 1).firstOrNull;

    Widget bug(Map? e, double size) {
      final sp = species[e?['species']];
      if (sp == null) return SizedBox(width: size, height: size);
      return bugStageImage(
        sp.id,
        LifeStage.adult,
        size: size,
        sex: Sex.male,
        fallback: bugAvatar(sp, size: size * 0.85),
      );
    }

    String speciesName(Map e) =>
        species[e['species']]?.name.resolve(locale) ?? '';

    // 대진 한 칸의 한 줄 — 곤충 · 닉네임 · 이긴 판 수.
    Widget side(int idx, int wins, bool won, bool played) {
      final e = idx >= 0 && idx < ents.length ? ents[idx] : null;
      if (e == null) {
        return Expanded(
          child: Center(
            child: Text(
              l.kotkBye,
              style: const TextStyle(color: Colors.white38, fontSize: 11.5),
            ),
          ),
        );
      }
      return Expanded(
        child: Opacity(
          opacity: won ? 1 : 0.6,
          child: Container(
            color: won ? const Color(0x33FFD977) : null,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              children: [
                bug(e, 30),
                const SizedBox(width: 5),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${e['nickname']}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: e['me'] == true
                              ? const Color(0xFF9CE5FF)
                              : won
                              ? _gold
                              : Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        speciesName(e),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 10,
                          height: 1.1,
                        ),
                      ),
                    ],
                  ),
                ),
                if (played)
                  Text(
                    '$wins',
                    style: TextStyle(
                      color: won ? _gold : Colors.white70,
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    Widget match(Map m) {
      final a = (m['a'] as num).toInt();
      final b = (m['b'] as num).toInt();
      final w = (m['w'] as num).toInt();
      final played = a >= 0 && b >= 0;
      bool me(int i) => i >= 0 && i < ents.length && ents[i]['me'] == true;
      return Container(
        height: _matchH,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xF21E160C),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: me(a) || me(b) ? const Color(0xFF9CE5FF) : _line,
            width: me(a) || me(b) ? 1.8 : 1.2,
          ),
        ),
        child: Column(
          children: [
            side(a, (m['wa'] as num?)?.toInt() ?? 0, w == a, played),
            Container(height: 1, color: _line),
            side(b, (m['wb'] as num?)?.toInt() ?? 0, w == b, played),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF120E08),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A130A),
        foregroundColor: Colors.white,
        title: Text(
          title,
          style: const TextStyle(color: _gold, fontWeight: FontWeight.w900),
        ),
      ),
      // 아래 시스템 내비게이션 바에 버튼이 가리지 않게(2026-11-26 사장님 폰).
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                l.kotkBracketHint,
                style: const TextStyle(color: Colors.white60, fontSize: 11.5),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) => Stack(
                  children: [
                    Positioned.fill(
                      child: InteractiveViewer(
                        transformationController: _view,
                        constrained: false,
                        minScale: 0.3,
                        maxScale: 2.5,
                        boundaryMargin: const EdgeInsets.all(80),
                        child: SizedBox(
                          width: width,
                          height: height,
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: _BracketLines(
                                    counts: [for (final r in rounds) r.length],
                                    cy: cy,
                                    left: left,
                                    colW: _colW,
                                  ),
                                ),
                              ),
                              for (var r = 0; r < rounds.length; r++) ...[
                                Positioned(
                                  left: left(r),
                                  top: 4,
                                  width: _colW,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF3A2A12),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      rounds[r].length == 1
                                          ? l.kotkFinal
                                          : l.kotkPlaceN(
                                              '${rounds[r].length * 2}',
                                            ),
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: _gold,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ),
                                for (var i = 0; i < rounds[r].length; i++)
                                  Positioned(
                                    left: left(r),
                                    top: cy(r, i) - _matchH / 2,
                                    width: _colW,
                                    child: match(rounds[r][i]),
                                  ),
                              ],
                              // 우승 — 결승 오른쪽에 크게.
                              if (champ != null && rounds.isNotEmpty)
                                Positioned(
                                  left: left(rounds.length),
                                  top: cy(rounds.length - 1, 0) - 80,
                                  width: _champW,
                                  height: 160,
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Color(0xFF5A3F12),
                                          Color(0xFF2A1D0A),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: _gold,
                                        width: 2,
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            rankImageDlg('crown', size: 22),
                                            const SizedBox(width: 4),
                                            Text(
                                              l.kotkPlace1,
                                              style: const TextStyle(
                                                color: _gold,
                                                fontWeight: FontWeight.w900,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                        bug(champ, 72),
                                        Text(
                                          '${champ['nickname']}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w900,
                                            fontSize: 13,
                                          ),
                                        ),
                                        Text(
                                          speciesName(champ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // 전체 보기 ↔ 크게 보기 — 한눈에 본 뒤 다시 읽을 크기로.
                    Positioned(
                      right: 12,
                      bottom: 16,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: _gold,
                          foregroundColor: const Color(0xFF2A1D0A),
                        ),
                        onPressed: () {
                          final k = _whole
                              ? 1.0
                              : (box.maxWidth / width)
                                    .clamp(0.0, box.maxHeight / height)
                                    .clamp(0.3, 1.0);
                          _view.value = Matrix4.diagonal3Values(k, k, 1);
                          setState(() => _whole = !_whole);
                        },
                        child: Text(
                          _whole ? l.kotkBracketZoom : l.kotkBracketWhole,
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 경기 칸을 잇는 가지 선 — 두 경기의 오른쪽에서 나와 다음 라운드 칸의 왼쪽으로.
class _BracketLines extends CustomPainter {
  _BracketLines({
    required this.counts,
    required this.cy,
    required this.left,
    required this.colW,
  });

  final List<int> counts;
  final double Function(int r, int i) cy;
  final double Function(int r) left;
  final double colW;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = _line
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    for (var r = 0; r < counts.length; r++) {
      final x0 = left(r) + colW;
      final x1 = left(r + 1);
      final mid = (x0 + x1) / 2;
      for (var i = 0; i < counts[r]; i++) {
        final y0 = cy(r, i);
        // 마지막 라운드(결승)는 우승 칸으로 곧게.
        final y1 = r + 1 < counts.length ? cy(r + 1, i ~/ 2) : y0;
        canvas.drawPath(
          Path()
            ..moveTo(x0, y0)
            ..lineTo(mid, y0)
            ..lineTo(mid, y1)
            ..lineTo(x1, y1),
          p,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BracketLines old) => old.counts != counts;
}
