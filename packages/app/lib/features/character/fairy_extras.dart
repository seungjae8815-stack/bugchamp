part of 'fairy_panel.dart';

// 요정 재미 요소 화면(2026-12-28) — 도우미 · 심부름 · 찾는 요정 · 유대 · 이름.
// 규칙은 core_save `fairy_progress.dart`, 수치는 fairies.json.

/// 요정 이름 — 지어 준 이름이 있으면 그것.
String _fairyNameText(Fairy f, FairyConfig cfg, String locale) =>
    f.name.isNotEmpty
    ? f.name
    : cfg.byId(f.kind)?.name.resolve(locale) ?? f.kind;

/// 칸 띠 글자 — 동행 중 · 도우미 · 심부름. 쉬는 요정이면 null.
String? _fairyBusyTag(AppLocalizations l, FairyState fs, String id) =>
    id == fs.companionId
    ? l.fairyIsCompanion
    : id == fs.helperId
    ? l.fairyIsHelper
    : fs.isBusy(id)
    ? l.fairyErrand
    : null;

/// 직접 누를 때의 보너스 한 줄.
Widget _tapBonusLine(AppLocalizations l, FairyKindDef? def, FairyConfig cfg) {
  if (def == null || def.skill.timing.isEmpty || cfg.tapMult <= 1) {
    return const SizedBox.shrink();
  }
  return Padding(
    padding: const EdgeInsets.only(top: 3),
    child: Text(
      l.fairyTapBonus(
        fairyNum(cfg.tapMult),
        fairyTimingText(l, def.skill.timing),
      ),
      textAlign: TextAlign.center,
      style: const TextStyle(color: _honey, fontSize: 11),
    ),
  );
}

/// 동행 카드 아래 두 칸 — 도우미 · 심부름.
class _SideCards extends ConsumerWidget {
  const _SideCards({required this.save, required this.cfg, required this.open});
  final SaveGame save;
  final FairyConfig cfg;
  final Future<void> Function(Widget dialog) open;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final fs = save.fairy;
    final now = ref.read(clockProvider).now().toUtc();
    final helperOpen = cfg.helperOpen(save.maxTierReached);
    final helper = helperOpen ? fs.helper : null;
    final errand = fs.errand;
    final back = errand != null && !now.isBefore(errand.endsAt);
    final lead = errand == null
        ? null
        : fs.fairyById(errand.fairyIds.firstOrNull ?? '');
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _card(
              art: helper != null
                  ? fairyGlow(helper, size: 36)
                  : const _DimFairy(kind: 'titania'),
              title: l.fairyHelper,
              text: !helperOpen
                  ? l.fairyHelperLocked(tierName(l, cfg.helperFromTier))
                  : helper == null
                  ? l.fairyHelperEmpty
                  : _fairyNameText(helper, cfg, locale),
              color: helper == null ? null : fairyGradeColor(helper.grade),
              onTap: () => helperOpen
                  ? open(const _HelperDialog())
                  : showCenterToast(
                      context,
                      '${l.fairyHelperLocked(tierName(l, cfg.helperFromTier))}\n'
                      '${l.fairyHelperHint(_pct0(cfg.helperSkillMult))}',
                    ),
            ),
          ),
          if (cfg.errands.isNotEmpty) ...[
            const SizedBox(width: 6),
            Expanded(
              child: RedDotBadge(
                show: back,
                child: _card(
                  art: lead != null
                      ? fairyGlow(lead, size: 36)
                      : const _DimFairy(kind: 'sylphid'),
                  title: errand == null
                      ? l.fairyErrand
                      : cfg.errandById(errand.id)?.name.resolve(locale) ??
                            l.fairyErrand,
                  text: errand == null
                      ? l.fairyErrandSend
                      : back
                      ? l.fairyErrandBack
                      : l.fairyNestLeft(
                          formatShortDuration(
                            errand.endsAt.difference(now),
                            l.localeName,
                          ),
                        ),
                  color: back ? _honey : null,
                  onTap: () => open(const _ErrandDialog()),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _card({
    required Widget art,
    required String title,
    required String text,
    required Color? color,
    required VoidCallback onTap,
  }) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0x33121A10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color ?? const Color(0x22FFFFFF)),
      ),
      child: Row(
        children: [
          SizedBox(width: 36, height: 36, child: Center(child: art)),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: _honey, fontSize: 10.5),
                ),
                Text(
                  text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color ?? Colors.white70,
                    fontSize: 12,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// 빈자리 그림 — 요정 그림을 흐리게.
class _DimFairy extends StatelessWidget {
  const _DimFairy({required this.kind});
  final String kind;

  @override
  Widget build(BuildContext context) =>
      Opacity(opacity: 0.35, child: fairyPortrait(kind, size: 32));
}

/// 요정 고르기 격자(도우미·심부름 공용).
Widget _fairyPickGrid(
  List<Fairy> list, {
  required bool Function(Fairy) selected,
  required bool Function(Fairy) dim,
  required String? Function(Fairy) tag,
  required void Function(Fairy) onTap,
}) => SizedBox(
  width: 300,
  height: 210,
  child: GridView(
    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 72,
      mainAxisSpacing: 5,
      crossAxisSpacing: 5,
      childAspectRatio: 0.72,
    ),
    children: [
      for (final x in list)
        _FairyCell(
          fairy: x,
          companion: tag(x) != null,
          companionLabel: tag(x),
          selected: selected(x),
          dim: dim(x),
          onTap: () => onTap(x),
        ),
    ],
  ),
);

const _hintStyle = TextStyle(color: Colors.white70, fontSize: 12, height: 1.35);

/// 도우미 고르기 — 누르면 바로 정해지고, 지금 도우미를 누르면 비운다.
class _HelperDialog extends ConsumerWidget {
  const _HelperDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final fs = ref.watch(saveControllerProvider).requireValue.fairy;
    final cfg = ref.watch(gameDataProvider).value!.fairyConfig!;
    final list = [...fs.fairies]..sort(_fairyOrder);
    return GameDialog(
      title: l.fairyHelper,
      actions: [
        TextButton(onPressed: popOnTap(context), child: Text(l.actionClose)),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l.fairyHelperHint(_pct0(cfg.helperSkillMult)),
            textAlign: TextAlign.center,
            style: _hintStyle,
          ),
          const SizedBox(height: 8),
          if (list.isEmpty)
            Text(l.fairyEmptyBox, style: _hintStyle)
          else
            _fairyPickGrid(
              list,
              selected: (x) => x.id == fs.helperId,
              dim: (x) => fs.isBusy(x.id) && x.id != fs.helperId,
              tag: (x) => _fairyBusyTag(l, fs, x.id),
              onTap: (x) async {
                final r = await ref
                    .read(saveControllerProvider.notifier)
                    .fairySetHelper(x.id == fs.helperId ? null : x.id);
                if (!r.isOk && context.mounted) {
                  showCenterToast(context, _err(l, r.error));
                }
              },
            ),
        ],
      ),
    );
  }
}

/// 심부름 — 보내기 / 기다리기 / 받기.
class _ErrandDialog extends ConsumerStatefulWidget {
  const _ErrandDialog();

  @override
  ConsumerState<_ErrandDialog> createState() => _ErrandDialogState();
}

class _ErrandDialogState extends ConsumerState<_ErrandDialog> {
  String? _id;
  final Set<String> _team = {};
  bool _busy = false;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  String _items(AppLocalizations l, FairyErrandDef d, List<Fairy> team) {
    final cfg = ref.read(gameDataProvider).value!.fairyConfig!;
    final r = cfg.errandReward(d, team);
    final accel = cfg.accelById(d.accelId ?? '');
    return [
      if (r.dust > 0) l.fairyErrandDust('${r.dust}'),
      if (r.stones > 0) l.fairyErrandStone('${r.stones}'),
      if (r.accels > 0 && accel != null)
        l.fairyErrandAccel(
          formatShortDuration(Duration(minutes: accel.minutes), l.localeName),
          '${r.accels}',
        ),
    ].join(' · ');
  }

  Widget _errandArt(FairyErrandDef d, double size) => d.accelId != null
      ? fairyAccelImage(d.accelId!, size: size)
      : d.stones > 0
      ? fairyStoneImage('attack', size: size)
      : fairyDustImage(size: size);

  Future<void> _run(Future<FairyOp> Function() op, String? done) async {
    setState(() => _busy = true);
    final r = await op();
    if (!mounted) return;
    setState(() => _busy = false);
    if (!r.isOk) {
      showCenterToast(context, _err(AppLocalizations.of(context), r.error));
    } else if (done != null) {
      showCenterToast(context, done);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final fs = ref.watch(saveControllerProvider).requireValue.fairy;
    final cfg = ref.watch(gameDataProvider).value!.fairyConfig!;
    final ctrl = ref.read(saveControllerProvider.notifier);
    final close = TextButton(
      onPressed: popOnTap(context),
      child: Text(l.actionClose),
    );
    final out = fs.errand;
    if (out != null) {
      final d = cfg.errandById(out.id);
      final team = [for (final id in out.fairyIds) ?fs.fairyById(id)];
      final left = out.endsAt.difference(ref.read(clockProvider).now().toUtc());
      final ready = left <= Duration.zero;
      final items = d == null ? '' : _items(l, d, team);
      return GameDialog(
        title: d?.name.resolve(locale) ?? l.fairyErrand,
        actions: [
          close,
          if (ready)
            FilledButton(
              onPressed: _busy
                  ? null
                  : () => _run(ctrl.fairyClaimErrand, l.fairyErrandGot(items)),
              child: Text(l.fairyErrandClaim),
            ),
        ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              children: [for (final f in team) fairyGlow(f, size: 74)],
            ),
            const SizedBox(height: 6),
            Text(
              ready
                  ? l.fairyErrandBack
                  : l.fairyNestLeft(formatShortDuration(left, l.localeName)),
              style: TextStyle(
                color: ready ? _honey : Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l.fairyErrandReward(items),
              textAlign: TextAlign.center,
              style: _hintStyle,
            ),
          ],
        ),
      );
    }

    final d = cfg.errandById(_id ?? '') ?? cfg.errands.first;
    final idle = [
      for (final f in fs.fairies)
        if (!fs.isBusy(f.id)) f,
    ];
    // 잘하는 요정 먼저, 그다음 힘이 센 요정.
    idle.sort((a, b) {
      final ga = d.good.contains(a.kind), gb = d.good.contains(b.kind);
      return ga != gb ? (ga ? -1 : 1) : _fairyOrder(a, b);
    });
    _team.retainWhere((id) => idle.any((f) => f.id == id));
    final team = [
      for (final f in idle)
        if (_team.contains(f.id)) f,
    ];
    final enough = idle.length >= cfg.errandTeam;
    return GameDialog(
      title: l.fairyErrand,
      actions: [
        close,
        if (enough)
          FilledButton(
            onPressed: _busy
                ? null
                : team.length < cfg.errandTeam
                // 다 안 골랐으면 알아서 채운다 — 꺼진 버튼은 왜 안 되는지 모른다.
                ? () => setState(
                    () => _team
                      ..clear()
                      ..addAll([
                        for (final f in idle.take(cfg.errandTeam)) f.id,
                      ]),
                  )
                : () => _run(
                    () => ctrl.fairySendErrand(d.id, [
                      for (final f in team) f.id,
                    ]),
                    null,
                  ),
            child: Text(
              team.length < cfg.errandTeam
                  ? l.fairyErrandAuto
                  : l.fairyErrandGo,
            ),
          ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l.fairyErrandHint('${cfg.errandTeam}'),
            textAlign: TextAlign.center,
            style: _hintStyle,
          ),
          const SizedBox(height: 8),
          for (final e in cfg.errands)
            _fairyStoneRow(
              selected: e.id == d.id,
              icon: _errandArt(e, 28),
              name: e.name.resolve(locale),
              effect:
                  '${l.fairyErrandGood} · '
                  '${[for (final k in e.good) cfg.byId(k)?.name.resolve(locale) ?? k].join(', ')}',
              trailing: Text(
                formatShortDuration(Duration(hours: e.hours), l.localeName),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
              onTap: () => setState(() {
                _id = e.id;
                _team.clear();
              }),
            ),
          const SizedBox(height: 4),
          if (!enough)
            Text(
              l.fairyErrandNeed('${cfg.errandTeam}'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFFFF8A80), fontSize: 12.5),
            )
          else ...[
            Text(
              team.length < cfg.errandTeam
                  ? l.fairyErrandPick('${team.length}', '${cfg.errandTeam}')
                  : l.fairyErrandReward(_items(l, d, team)),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _honey,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            _fairyPickGrid(
              idle,
              selected: (x) => _team.contains(x.id),
              dim: (_) => false,
              tag: (x) => d.good.contains(x.kind) ? l.fairyErrandGood : null,
              onTap: (x) => setState(() {
                if (_team.remove(x.id)) return;
                if (_team.length < cfg.errandTeam) _team.add(x.id);
              }),
            ),
          ],
        ],
      ),
    );
  }
}

/// 찾는 요정 고르기.
class _WishDialog extends ConsumerWidget {
  const _WishDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final fs = ref.watch(saveControllerProvider).requireValue.fairy;
    final cfg = ref.watch(gameDataProvider).value!.fairyConfig!;
    Future<void> pick(String? kind) async {
      await ref.read(saveControllerProvider.notifier).fairySetWish(kind);
      if (context.mounted) Navigator.of(context).pop();
    }

    return GameDialog(
      title: l.fairyWish,
      actions: [
        TextButton(onPressed: popOnTap(context), child: Text(l.actionClose)),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l.fairyWishHint(
              _pct0(cfg.wishChance),
              fairyNum(100 / cfg.kinds.length),
            ),
            textAlign: TextAlign.center,
            style: _hintStyle,
          ),
          const SizedBox(height: 8),
          for (final k in cfg.kinds)
            _fairyStoneRow(
              selected: fs.wishKind == k.id,
              icon: fairyPortrait(k.id, size: 30),
              name: k.name.resolve(locale),
              // 값은 등급마다 달라 종류의 성격(칭호·올려 주는 능력치)만 보여 준다.
              effect:
                  '${k.title.resolve(locale)} · '
                  '${[for (final s in k.stats.keys) fairyStatLabel(l, s)].join(', ')}',
              trailing: const SizedBox.shrink(),
              onTap: () => pick(k.id),
            ),
          _fairyStoneRow(
            selected: fs.wishKind == null,
            icon: const Icon(
              Icons.block_rounded,
              size: 22,
              color: Colors.white38,
            ),
            name: l.fairyWishNone,
            effect: '${fairyNum(100 / cfg.kinds.length)}%',
            trailing: const SizedBox.shrink(),
            onTap: () => pick(null),
          ),
        ],
      ),
    );
  }
}

/// 유대 — 단계 막대 · 다음까지 남은 시간 · (끝까지 가면) 이름 지어 주기.
class _BondBox extends ConsumerWidget {
  const _BondBox({required this.fairy, required this.cfg});
  final Fairy fairy;
  final FairyConfig cfg;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (cfg.bondMax == 0) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final lv = cfg.bondLevel(fairy.bond);
    final full = lv >= cfg.bondMax;
    final from = lv == 0 ? 0 : cfg.bondMinutes[lv - 1];
    final to = full ? from : cfg.bondMinutes[lv];
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0x22000000),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            '${l.fairyBond('$lv', '${cfg.bondMax}')} · '
            '${full ? l.fairyBondFull : l.fairyBondNext(formatShortDuration(Duration(minutes: to - fairy.bond), l.localeName))}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFFF9EBB),
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: full ? 1 : (fairy.bond - from) / (to - from),
              minHeight: 6,
              backgroundColor: const Color(0x33FFFFFF),
              color: const Color(0xFFFF7FA8),
            ),
          ),
          const SizedBox(height: 5),
          if (full)
            OutlinedButton(
              onPressed: () => _askName(context, ref),
              child: Text(l.fairyNameGive),
            )
          else
            Text(
              l.fairyBondHint,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white54, fontSize: 10.5),
            ),
        ],
      ),
    );
  }

  Future<void> _askName(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    var text = fairy.name;
    final ok = await showGameDialog<bool>(
      context,
      title: l.fairyNameGive,
      iconWidget: fairyPortrait(fairy.kind, size: 44),
      content: TextFormField(
        initialValue: text,
        autofocus: true,
        maxLength: kFairyNameMax,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          helperText: l.fairyNameHint('$kFairyNameMax'),
          helperMaxLines: 2,
          helperStyle: const TextStyle(color: Colors.white60),
          counterStyle: const TextStyle(color: Colors.white60),
        ),
        onChanged: (v) => text = v,
      ),
      actions: [
        gameDialogButton(
          l.actionCancel,
          () => Navigator.of(context, rootNavigator: true).pop(false),
          primary: false,
        ),
        gameDialogButton(
          l.mailConfirm,
          () => Navigator.of(context, rootNavigator: true).pop(true),
        ),
      ],
    );
    if (ok != true) return;
    await ref.read(saveControllerProvider.notifier).fairyName(fairy.id, text);
  }
}

String _pct0(double v) => '${(v * 100).round()}';

/// 글 옆에 스위치 하나.
Widget _fairySwitch(
  String text,
  bool value,
  ValueChanged<bool> onChanged, {
  String? hint,
}) => Row(
  children: [
    Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (hint != null)
            Text(
              hint,
              style: const TextStyle(color: Colors.white54, fontSize: 10.5),
            ),
        ],
      ),
    ),
    Switch(value: value, onChanged: onChanged),
  ],
);
