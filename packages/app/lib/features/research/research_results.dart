part of 'research_screen.dart';

/// 연구 결과 창 · 목표 · 빈 칸 추천 · 연구 방법(2026-12-28 사장님 확정).
extension _ResearchResults on _ResearchScreenState {
  /// 저절로 적용된 연구가 있으면 결과 창 하나로 모아 보여 준다 — 연구소를 보고 있을 때만.
  void _maybeShowResults() {
    if (!mounted ||
        _resultsOpen ||
        PlayPrefs.instance.researchUnseen.value.isEmpty ||
        ref.read(tabIndexProvider) != kResearchTabIndex) {
      return;
    }
    _resultsOpen = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        // 창이 떠 있는 동안 끝난 연구는 닫은 뒤 이어서 보여 준다.
        while (mounted &&
            ref.read(tabIndexProvider) == kResearchTabIndex &&
            PlayPrefs.instance.researchUnseen.value.isNotEmpty) {
          final seen = PlayPrefs.instance.researchUnseen.value;
          final data = ref.read(gameDataProvider).value;
          final save = ref.read(saveControllerProvider).value;
          final cfg = data?.researchConfig;
          if (save == null || cfg == null) return;
          unawaited(PlayPrefs.instance.clearResearchUnseen());
          await _showResults(save, cfg, seen);
        }
      } finally {
        _resultsOpen = false;
      }
    });
  }

  Future<void> _showResults(
    SaveGame save,
    ResearchConfig cfg,
    List<String> seen,
  ) async {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    // 연구마다 처음 → 마지막 레벨. 서버가 되돌린 기록(지금 레벨보다 높음)은 보여 주지 않는다.
    final from = <String, int>{}, to = <String, int>{};
    for (final k in seen) {
      final parts = k.split(':');
      final lv = parts.length == 2 ? int.tryParse(parts[1]) : null;
      if (lv == null) continue;
      final id = parts[0];
      final now = save.researchLevels[id] ?? save.abyssLabLevels[id] ?? 0;
      if (lv > now) continue;
      from[id] = math.min(from[id] ?? lv - 1, lv - 1);
      to[id] = math.max(to[id] ?? lv, lv);
    }
    if (to.isEmpty) return;
    final before = {
      ...save.researchLevels,
      for (final e in from.entries)
        if (cfg.byId(e.key) != null) e.key: e.value,
    };
    final stepUps = [
      for (final b in ResearchBranch.values)
        if (cfg.branchBonusOf(b, save.researchLevels) case final s1
            when s1.step > cfg.branchBonusOf(b, before).step)
          l.researchBranchStepUp(
            _branchLabel(l, b),
            cfg.branchBonusLevels[s1.step - 1],
            _ResearchScreenState._pct(s1.mult),
          ),
    ];
    final opened = [
      for (final p in openDoctrines(save, cfg))
        if (!p.unlocked(before))
          l.researchDoctrineNew(_branchLabel(l, p.branch)),
    ];
    if (stepUps.isNotEmpty || opened.isNotEmpty) {
      AudioService.instance.sfxRare();
    }
    await showGameDialog<void>(
      context,
      title: l.researchDoneTitle,
      icon: Icons.science_rounded,
      content: Consumer(
        builder: (ctx, ref, _) {
          final now = ref.watch(saveControllerProvider).value ?? save;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final id in to.keys)
                _resultRow(l, locale, now, cfg, id, before, to[id]!),
              for (final t in {...stepUps, ...opened})
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    t,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: kHoney,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      actions: [gameDialogButton(l.actionClose, popOnTap(context))],
    );
  }

  /// 결과 한 줄 — 이름·레벨·효과 전 → 후 + "다음 레벨 이어서".
  Widget _resultRow(
    AppLocalizations l,
    String locale,
    SaveGame save,
    ResearchConfig cfg,
    String id,
    Map<String, int> before,
    int level,
  ) {
    final lab = cfg.byId(id) == null;
    final def = cfg.byId(id) ?? cfg.abyssLab.byId(id);
    if (def == null) return const SizedBox.shrink();
    double at(int lv, Map<String, int> levels) =>
        cfg.effectAt(def, lv) *
        (1 + (lab ? 0 : _ResearchScreenState._bonusOf(cfg, def, levels)));
    final fx = _fxLabel(l, def.effect);
    final running =
        save.abyssLabSlot?.id == id ||
        save.researchSlots.any((r) => r.id == id);
    final now = (lab ? save.abyssLabLevels : save.researchLevels)[id] ?? level;
    final inspired =
        !lab &&
        level < def.maxLevel &&
        cfg.inspiredAt(seed: researchSeedOf(save), id: id, level: level + 1);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          _researchIcon(def, 34),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.researchDoneLevel(_name(def, locale), level),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  '$fx ${_fxValue(l, def.effect, at(before[id] ?? level - 1, before))}'
                  ' → ${_fxValue(l, def.effect, at(level, save.researchLevels))}',
                  style: const TextStyle(
                    color: Color(0xFFB9F6CA),
                    fontSize: 12,
                  ),
                ),
                if (inspired)
                  Text(
                    l.researchInspiredDone(
                      level + 1,
                      _ResearchScreenState._pct(cfg.inspireCut),
                    ),
                    key: const Key('researchDoneInspired'),
                    style: const TextStyle(
                      color: Color(0xFFFFE082),
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          if (now < def.maxLevel)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 92),
              child: _smallButton(
                key: Key('researchNext_$id'),
                compact: true,
                // 방금 끝낸 연구와 같은 방법으로 잇는다.
                onPressed: running
                    ? null
                    : () =>
                          _startNext(l, id, lab, researchModeOf(save, id, now)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    running
                        ? l.researchNextRunning
                        : l.researchNextLevel('${now + 1}'),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _startNext(
    AppLocalizations l,
    String id,
    bool lab,
    ResearchMode mode,
  ) async {
    final save = ref.read(saveControllerProvider).value;
    final price = lab ? null : _ctrl.researchPriceNow(id, mode: mode);
    final err = lab
        ? await _ctrl.startAbyssLabNow(id)
        : await _ctrl.startResearchNow(id, mode: mode);
    if (err == null || !mounted) return;
    showCenterToast(
      context,
      err == 'not_enough' && save != null && price != null
          ? l.researchShort(_shortList(l, save, price))
          : _errText(l, err),
    );
  }

  /// 모자란 재화 이름과 모자란 양 — "연구 샘플 12 · 미네랄 340".
  String _shortList(AppLocalizations l, SaveGame save, ResearchPrice p) {
    final short = <(String, int)>[
      (l.researchSamples, p.samples - save.researchSamples),
      (l.curGold, p.gold - save.gold),
      for (final m in kRegularMaterials)
        (materialLabel(l, m), p.materialsEach - save.materialCount(m)),
      (
        materialLabel(l, MaterialKind.fossil),
        p.fossil - save.materialCount(MaterialKind.fossil),
      ),
    ];
    return [
      for (final (name, n) in short)
        if (n > 0) '$name ${formatCompact(n)}',
    ].join(' · ');
  }

  // ── 연구 방법 ──

  double _modeTimeOf(ResearchConfig cfg, ResearchSlot r) {
    final save = ref.read(saveControllerProvider).value;
    return save == null
        ? 1
        : cfg.modeMult(researchModeOf(save, r.id, r.level)).time;
  }

  Widget _modePicker(AppLocalizations l, ResearchConfig cfg, ResearchMode now) {
    String times(double v) => '×${fmtResearchPct(v / 100)}';
    return Row(
      children: [
        for (final m in ResearchMode.values)
          if (m == ResearchMode.normal || cfg.modes.containsKey(m))
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(left: m.index == 0 ? 0 : 6),
                child: InkWell(
                  key: Key('researchMode_${m.key}'),
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => _mode.value = m,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: m == now ? const Color(0x33EBA52F) : null,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: m == now ? kHoney : const Color(0x33FFFFFF),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          switch (m) {
                            ResearchMode.normal => l.researchModeNormal,
                            ResearchMode.rush => l.researchModeRush,
                            ResearchMode.careful => l.researchModeCareful,
                          },
                          maxLines: 1,
                          style: TextStyle(
                            color: m == now ? kHoney : Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            l.researchModeHint(
                              times(cfg.modeMult(m).time),
                              times(cfg.modeMult(m).samples),
                            ),
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
      ],
    );
  }

  // ── 빈 칸 추천 · 목표 ──

  /// 빈 칸 — 누르면 지금 권할 연구가 열린다([recommendResearch], 목표가 있으면 그 길에서).
  Widget _emptySlot(
    AppLocalizations l,
    SaveGame save,
    ResearchConfig cfg,
    Map<String, _Status> status,
    int index,
  ) => InkWell(
    borderRadius: BorderRadius.circular(8),
    onTap: () => _openPick(
      recommendResearch(
        save,
        cfg,
        goal: PlayPrefs.instance.researchGoal.value,
        canAfford: (id) => status[id]?.error == null,
      ),
      cfg,
    ),
    child: _slotFrame(
      key: Key('researchSlot$index'),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            l.researchSlotEmpty,
            style: const TextStyle(color: Colors.white54, fontSize: 11),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              l.researchSlotPick,
              style: const TextStyle(
                color: kHoney,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  void _openPick(String? id, ResearchConfig cfg) {
    final def = id == null ? null : cfg.byId(id);
    if (def == null) return;
    _showBranch(def.branch);
    _openSheet(def.id);
  }

  /// 목표 줄 — 앞으로 몇 레벨 · 다음 연구. 누르면 그 연구가 열린다. 목표가 없으면 null.
  Widget? _goalBar(
    AppLocalizations l,
    String locale,
    SaveGame save,
    ResearchConfig cfg,
  ) {
    final goal = PlayPrefs.instance.researchGoal.value;
    if (goal == null || cfg.goalTargets(goal).isEmpty) return null;
    final pair = cfg.doctrinePair(goal);
    final branch =
        pair?.branch ?? ResearchBranch.values.firstWhere((b) => b.key == goal);
    final key = cfg.keystoneOf(branch);
    final name = pair == null
        ? (key?.name[locale] ?? key?.name['ko'] ?? goal)
        : '${pair.a.name[locale] ?? pair.a.name['ko']} / '
              '${pair.b.name[locale] ?? pair.b.name['ko']}';
    final left = cfg.goalLeft(goal, save.researchLevels);
    // 목표 길의 연구만 — 길 밖 추천으로 새지 않게 남은 목표에 드는지 본다.
    final next = recommendResearch(save, cfg, goal: goal);
    final nextDef = cfg.goalTargets(goal).containsKey(next)
        ? cfg.byId(next!)
        : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        key: const Key('researchGoal'),
        borderRadius: BorderRadius.circular(10),
        onTap: left <= 0
            ? () {
                _showBranch(branch);
                unawaited(PlayPrefs.instance.setResearchGoal(null));
              }
            : () => _openPick(nextDef?.id, cfg),
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 4, 2, 4),
          decoration: _box(border: const Color(0x66EBA52F)),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.researchGoalName(name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: kHoney,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      left <= 0
                          ? l.researchGoalReached
                          : nextDef == null
                          ? l.researchGoalWait('$left')
                          : l.researchGoalNext('$left', _name(nextDef, locale)),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const Key('researchGoalClear'),
                tooltip: l.researchGoalClear,
                visualDensity: VisualDensity.compact,
                onPressed: () => PlayPrefs.instance.setResearchGoal(null),
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: Colors.white54,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 교리·키스톤 카드의 "목표로 정하기" — 이미 이 목표면 지우기.
  Widget _goalButton(AppLocalizations l, String goal, {String? name}) {
    final on = PlayPrefs.instance.researchGoal.value == goal;
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton(
        key: Key('researchGoalSet_$goal'),
        style: TextButton.styleFrom(
          foregroundColor: on ? Colors.white54 : kHoney,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          minimumSize: const Size(0, 30),
          textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
        ),
        onPressed: () => PlayPrefs.instance.setResearchGoal(on ? null : goal),
        child: Text(
          [
            on ? l.researchGoalClear : l.researchGoalSet,
            // 교리는 짝마다 버튼이 있어 어느 짝인지 적는다.
            ?name,
          ].join(' · '),
        ),
      ),
    );
  }
}
