part of 'research_screen.dart';

/// 연구소 다양화 3·4단계(2026-11-16 사장님 확정, 제안서 `docs/_proposal_research_variety.md` 제안 1·2·6) —
/// 트리 아래에 이 가지의 **갈림길 교리 · 공명 · 키스톤**. 규칙은 core_run `ResearchConfig`·core_save `chooseDoctrine`,
/// 교리 선택은 서버가 바꾼다([SaveController.chooseResearchDoctrine]).
extension _ResearchExtras on _ResearchScreenState {
  List<Widget> _branchExtras(
    AppLocalizations l,
    String locale,
    SaveGame save,
    ResearchConfig cfg,
    DateTime now,
  ) {
    final pairs = [
      for (final p in cfg.doctrines)
        if (p.branch == _branch) p,
    ];
    final reson = [
      for (final r in cfg.resonances)
        if (r.needs.any((id) => cfg.byId(id)?.branch == _branch)) r,
    ];
    final key = cfg.keystoneLevel > 0 ? cfg.keystoneOf(_branch) : null;
    return [
      if (pairs.isNotEmpty) ...[
        _extrasTitle(l.researchDoctrineTitle),
        Text(
          l.researchDoctrineHint(_hoursText(cfg.doctrineRespecSeconds)),
          style: const TextStyle(color: Colors.white60, fontSize: 10.5),
        ),
        const SizedBox(height: 6),
        for (final p in pairs) _doctrinePair(l, locale, save, cfg, p, now),
      ],
      if (reson.isNotEmpty) ...[
        _extrasTitle(l.researchResonanceTitle),
        for (final r in reson) _resonanceRow(l, locale, save, cfg, r),
      ],
      if (key != null) ...[
        _extrasTitle(l.researchKeystoneTitle),
        _keystoneCard(l, locale, save, cfg, key),
      ],
    ];
  }

  static String _hoursText(int seconds) {
    final h = seconds / 3600;
    return h == h.roundToDouble() ? h.toStringAsFixed(0) : h.toStringAsFixed(1);
  }

  Widget _extrasTitle(String t) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 4),
    child: Text(
      t,
      style: const TextStyle(
        color: kHoney,
        fontSize: 13,
        fontWeight: FontWeight.w900,
      ),
    ),
  );

  /// 효과 줄들(교리·공명 공용) — "보스 피해 +15% · 처치 회복 −10%".
  String _fxLines(AppLocalizations l, Map<ResearchEffect, double> fx) => [
    for (final e in fx.entries)
      '${_fxLabel(l, e.key)} ${_fxValue(l, e.key, e.value)}',
  ].join('\n');

  Widget _doctrinePair(
    AppLocalizations l,
    String locale,
    SaveGame save,
    ResearchConfig cfg,
    DoctrinePair p,
    DateTime now,
  ) {
    final open = p.unlocked(save.researchLevels);
    final req = cfg.byId(p.requires.id);
    Widget side(DoctrineDef d) {
      final on = save.researchDoctrines[p.id] == d.id;
      final waiting = save.researchDoctrinePending[p.id] == d.id;
      final at = save.researchDoctrineAt[p.id] ?? 0;
      final left = Duration(
        milliseconds: math.max(0, at - now.millisecondsSinceEpoch),
      );
      final border = on
          ? kHoney
          : waiting
          ? const Color(0xFF80DEEA)
          : const Color(0x22FFFFFF);
      return Expanded(
        child: InkWell(
          key: Key('doctrine_${d.id}'),
          borderRadius: BorderRadius.circular(10),
          onTap: open ? () => _pickDoctrine(l, locale, save, cfg, p, d) : null,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: _box(border: border),
            child: Column(
              children: [
                gameIcon(
                  'doctrine_${d.id}',
                  size: 40,
                  assetPath: d.image,
                  fallback: Icons.alt_route_rounded,
                  color: _branchColor(p.branch),
                  dim: !open,
                ),
                const SizedBox(height: 4),
                Text(
                  d.name[locale] ?? d.name['ko'] ?? d.id,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: open ? Colors.white : Colors.white38,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _fxLines(l, d.effects),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: open ? Colors.white70 : Colors.white24,
                    fontSize: 10.5,
                  ),
                ),
                const SizedBox(height: 4),
                if (on)
                  Text(
                    l.researchDoctrineOn,
                    style: const TextStyle(
                      color: kHoney,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  )
                else if (waiting)
                  Text(
                    l.researchDoctrineWaiting(
                      formatShortDuration(left, l.localeName),
                    ),
                    style: const TextStyle(
                      color: Color(0xFF80DEEA),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  )
                else if (open)
                  Text(
                    l.researchDoctrinePick,
                    style: const TextStyle(
                      color: kHoney,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!open)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                l.researchDoctrineLocked(
                  req?.name[locale] ?? req?.name['ko'] ?? p.requires.id,
                  p.requires.level,
                ),
                style: const TextStyle(color: Colors.white54, fontSize: 10.5),
              ),
            ),
          if (!open)
            _goalButton(
              l,
              p.id,
              name:
                  '${p.a.name[locale] ?? p.a.name['ko']} / '
                  '${p.b.name[locale] ?? p.b.name['ko']}',
            ),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [side(p.a), const SizedBox(width: 8), side(p.b)],
            ),
          ),
        ],
      ),
    );
  }

  /// 교리 칸을 누름 — 처음이면 바로 켜고, 바꾸는 거면 대기 안내 확인, 대기 중인 쪽이면 젤리로 바로 켜기.
  Future<void> _pickDoctrine(
    AppLocalizations l,
    String locale,
    SaveGame save,
    ResearchConfig cfg,
    DoctrinePair p,
    DoctrineDef d,
  ) async {
    if (save.researchDoctrines[p.id] == d.id) return;
    final name = d.name[locale] ?? d.name['ko'] ?? d.id;
    var instant = false;
    if (save.researchDoctrinePending[p.id] == d.id) {
      final left = Duration(
        milliseconds:
            (save.researchDoctrineAt[p.id] ?? 0) -
            ref.read(clockProvider).now().toUtc().millisecondsSinceEpoch,
      );
      final jelly = cfg.instantJelly(left);
      if (jelly <= 0) return;
      final ok = await confirmJellySpend(
        context,
        title: l.researchDoctrineInstant,
        body: name,
        jelly: jelly,
      );
      if (!ok || !mounted) return;
      instant = true;
    } else if (save.researchDoctrines[p.id] != null ||
        save.researchDoctrinePending[p.id] != null) {
      final ok = await showGameDialog<bool>(
        context,
        title: l.researchDoctrineSwitchTitle,
        icon: Icons.alt_route_rounded,
        content: Text(
          l.researchDoctrineSwitchBody(
            name,
            _hoursText(cfg.doctrineRespecSeconds),
          ),
          style: _dialogText,
        ),
        actions: [
          gameDialogButton(
            l.actionCancel,
            () => Navigator.pop(context, false),
            primary: false,
          ),
          gameDialogButton(
            l.researchDoctrineSwitch,
            () => Navigator.pop(context, true),
          ),
        ],
      );
      if (ok != true || !mounted) return;
    } else {
      // 첫 선택도 한 번 묻는다(2026-11-16 에뮬 점검 — 스크롤하다 스친 카드가 바로 정해지고, 바꾸려면 4시간이었다).
      final ok = await showGameDialog<bool>(
        context,
        title: l.researchDoctrineTitle,
        icon: Icons.alt_route_rounded,
        content: Text(
          l.researchDoctrinePickBody(
            name,
            _hoursText(cfg.doctrineRespecSeconds),
          ),
          style: _dialogText,
        ),
        actions: [
          gameDialogButton(
            l.actionCancel,
            () => Navigator.pop(context, false),
            primary: false,
          ),
          gameDialogButton(
            l.researchDoctrinePick,
            () => Navigator.pop(context, true),
          ),
        ],
      );
      if (ok != true || !mounted) return;
    }
    final err = await _ctrl.chooseResearchDoctrine(
      p.id,
      d.id,
      instant: instant,
    );
    if (err != null && mounted) {
      showCenterToast(
        context,
        err == 'not_enough_jelly' ? l.notEnoughJelly : l.researchDoctrineFailed,
      );
    }
  }

  Widget _resonanceRow(
    AppLocalizations l,
    String locale,
    SaveGame save,
    ResearchConfig cfg,
    ResonanceDef r,
  ) {
    final on = cfg.resonanceOn(r, save.researchLevels);
    String nameOf(String id) {
      final d = cfg.byId(id);
      final lv = save.researchLevels[id] ?? 0;
      return '${d?.name[locale] ?? d?.name['ko'] ?? id}(Lv$lv)';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(8),
      decoration: _box(border: on ? kHoney : const Color(0x22FFFFFF)),
      child: Row(
        children: [
          gameIcon(
            'resonance_${r.id}',
            size: 40,
            assetPath: r.image,
            fallback: Icons.link_rounded,
            color: const Color(0xFF4DB6AC),
            dim: !on,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.name[locale] ?? r.name['ko'] ?? r.id,
                  style: TextStyle(
                    color: on ? kHoney : Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  _fxLines(l, r.effects),
                  style: const TextStyle(color: Colors.white70, fontSize: 10.5),
                ),
                Text(
                  on
                      ? l.researchDoctrineOn
                      : l.researchResonanceNeeds(
                          nameOf(r.needs.first),
                          nameOf(r.needs.last),
                          cfg.resonanceLevel,
                        ),
                  style: TextStyle(
                    color: on ? kHoney : Colors.white54,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _keystoneCard(
    AppLocalizations l,
    String locale,
    SaveGame save,
    ResearchConfig cfg,
    KeystoneDef k,
  ) {
    final on = cfg.keystoneOn(k.id, save.researchLevels);
    final low = cfg.branchMinLevel(k.branch, save.researchLevels);
    final desc = switch (k.id) {
      'autoUpgrade' => l.researchKeyAutoUpgradeDesc,
      'bulkExtract' => l.researchKeyBulkExtractDesc,
      'duelPresets' => l.researchKeyDuelPresetsDesc,
      'autoStar' => l.researchKeyAutoStarDesc,
      'autoDaily' => l.researchKeyAutoDailyDesc,
      _ => '',
    };
    final toggle = switch (k.id) {
      'autoUpgrade' => save.autoUpgradeOn,
      'autoStar' => save.autoStarOn,
      'autoDaily' => save.autoDailyOn,
      _ => null,
    };
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: _box(border: on ? kHoney : const Color(0x22FFFFFF)),
      child: Row(
        children: [
          gameIcon(
            'keystone_${k.branch.key}',
            size: 48,
            assetPath: k.image,
            fallback: Icons.hexagon_rounded,
            color: _branchColor(k.branch),
            dim: !on,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  k.name[locale] ?? k.name['ko'] ?? k.id,
                  style: TextStyle(
                    color: on ? kHoney : Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  desc,
                  style: const TextStyle(color: Colors.white70, fontSize: 10.5),
                ),
                Text(
                  on
                      ? l.researchKeystoneOpen
                      : l.researchKeystoneNeed(cfg.keystoneLevel, low),
                  style: TextStyle(
                    color: on ? kHoney : Colors.white54,
                    fontSize: 10.5,
                    fontWeight: on ? FontWeight.w800 : FontWeight.w400,
                  ),
                ),
                if (!on) _goalButton(l, k.branch.key),
              ],
            ),
          ),
          if (on && toggle != null)
            Column(
              children: [
                Switch(
                  key: Key('keystone_${k.id}'),
                  value: toggle,
                  activeThumbColor: kHoney,
                  onChanged: (v) => _ctrl.setKeystoneToggle(k.id, v),
                ),
                Text(
                  l.researchKeystoneOnLabel,
                  style: const TextStyle(color: Colors.white54, fontSize: 10),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// 게임 창 본문 글씨 — 창 바탕이 어두워 기본 글씨색(검정)이면 안 보였다(2026-11-16 에뮬).
const _dialogText = TextStyle(
  color: Color(0xDDFFFFFF),
  fontSize: 13,
  height: 1.45,
);
