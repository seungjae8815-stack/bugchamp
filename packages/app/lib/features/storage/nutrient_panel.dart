import 'package:core_models/core_models.dart';
import 'package:core_save/core_save.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/game_data.dart';
import '../../domain/audio_service.dart';
import '../../domain/save_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/art.dart';
import '../../ui/bug_grade.dart';
import '../../ui/game_dialog.dart';
import '../../ui/labels.dart';
import '../../ui/toast.dart';
import 'grade_panel.dart';

/// 추출 · 양분 통(2026-11-14 사장님 확정, 1.0.29) — 곤충 상세의 "올리기" 버튼(등급·희귀도 줄 옆)과 추출·분해 확인 창.
/// 곤충을 추출하면 그 종 **양분 통**(희귀도용)과 **정수 통**(등급용)에 함께 들어가고, 올리기 창이 통에서 꺼내 쓴다.
/// 규칙은 core_save `extractBugs`·`rarityFeed(bagUse:)`·`gradeUp`(서버 검사와 같은 함수).

const _warn = Color(0xFFFF8A65);

Widget _chip(Key key, String label, bool ready, VoidCallback onTap) => InkWell(
  key: key,
  borderRadius: BorderRadius.circular(10),
  onTap: onTap,
  child: Container(
    margin: const EdgeInsets.only(left: 4),
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: ready ? const Color(0x33EBA52F) : const Color(0x22FFFFFF),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(
        color: ready ? const Color(0xFFEBA52F) : const Color(0x44FFFFFF),
      ),
    ),
    child: Text(
      label,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: ready ? const Color(0xFFFFD27A) : const Color(0xAAFFFFFF),
        fontSize: 11,
        fontWeight: FontWeight.w800,
      ),
    ),
  ),
);

Text _line(
  String s, {
  Color color = const Color(0xDDFFFFFF),
  bool bold = false,
}) => Text(
  s,
  style: TextStyle(
    color: color,
    fontSize: 13,
    height: 1.45,
    fontWeight: bold ? FontWeight.w800 : FontWeight.w400,
  ),
);

/// 지금 등급을 올릴 수 있나(정수 충분 · 알 아님 · 전설 전).
bool canGradeUp(GameData data, SaveGame save, IndividualBug bug) {
  final cfg = data.petConfig?.individualGrade;
  return cfg != null &&
      cfg.enabled &&
      bug.potential < kPotentialMax &&
      bug.stage != LifeStage.egg &&
      gradeFundsOf(save, bug) >= cfg.upgradeCost(bug.potential);
}

/// 등급 줄 옆 "올리기" — 정수가 넉넉하면 등급 올리기 창, 모자라면 필요·보유와 얻는 법을 보여 준다.
Widget gradeUpChip(
  BuildContext ctx,
  WidgetRef r,
  GameData data,
  SaveGame save,
  IndividualBug bug,
) {
  final l = AppLocalizations.of(ctx);
  final cfg = data.petConfig!.individualGrade;
  final maxed = bug.potential >= kPotentialMax;
  final need = cfg.upgradeCost(bug.potential);
  final have = gradeFundsOf(save, bug);
  final ready = canGradeUp(data, save, bug);
  return _chip(
    const ValueKey('gradeUpChip'),
    maxed ? l.bugUpChipMax : l.bugUpChip,
    ready,
    () async {
      if (bug.stage == LifeStage.egg) {
        showCenterToast(ctx, l.igGradeUpEgg);
        return;
      }
      if (maxed) {
        showCenterToast(ctx, l.igGradeUpMax);
        return;
      }
      if (have >= need) {
        await openGradeUp(ctx, r, data, bug.id);
        return;
      }
      await showGameDialog<void>(
        ctx,
        title: l.igGradeUp,
        icon: Icons.trending_up_rounded,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _line(l.nutGradeNeed(need, have), color: _warn, bold: true),
            const SizedBox(height: 6),
            _line(l.nutGradeShort),
          ],
        ),
        actions: [gameDialogButton(l.actionClose, popOnTap(ctx))],
      );
    },
  );
}

/// 희귀도 줄 옆 "올리기" — 통의 양분으로 넣거나, 모자라면 같은 종 곤충을 추출해 바로 넣는다.
Widget rarityUpChip(
  BuildContext ctx,
  WidgetRef r,
  GameData data,
  SaveGame save,
  IndividualBug bug,
  Species sp,
) {
  final l = AppLocalizations.of(ctx);
  final pet = data.petConfig!;
  final cfg = pet.bugRarity;
  final cur = bugRarityOf(data, bug, sp);
  final maxed = cur == Grade.legendary;
  final egg = bug.stage == LifeStage.egg;
  // 다음 희귀도까지 바로 되나(통 먼저, 모자라면 같은 종 곤충) — 화면 표시용, 실제 올리기와 같은 함수.
  final up = maxed || egg
      ? const GradeOp.fail('max')
      : rarityUp(save, bug.id, pet, data.speciesById);
  return _chip(
    const ValueKey('rarityUpBtn'),
    maxed ? l.bugUpChipMax : l.bugUpChip,
    up.isOk,
    () async {
      if (egg) {
        showCenterToast(ctx, l.rarityUpEgg);
        return;
      }
      if (maxed) {
        showCenterToast(ctx, l.rarityUpMax);
        return;
      }
      final locale = Localizations.localeOf(ctx).languageCode;
      final next = Grade.values[cur.index + 1];
      final worth = bugRarityWorth(bug, cfg);
      final goal = cfg.worthOfRarity(next);
      final need = goal - worth;
      final bag = save.nutrients[bug.speciesId] ?? 0;
      final room = nutrientRoom(save, bug, pet);
      final fodderIds = up.isOk
          ? (up.extra['fodder'] as List).cast<String>()
          : const <String>[];
      final fodder = [
        for (final b in save.bugs)
          if (fodderIds.contains(b.id)) b,
      ];
      final go = await showGameDialog<String>(
        ctx,
        title: l.rarityUpTitle,
        iconWidget: gameIcon(
          'nutrient',
          size: 40,
          fallback: Icons.auto_awesome_rounded,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _line(
              l.rarityFeedGauge(worth, goal, gradeLabel(l, next)),
              color: const Color(0xFFFFD27A),
              bold: true,
            ),
            const SizedBox(height: 4),
            _line(
              l.nutRarityNeed(need, bag),
              color: bag >= need ? Colors.white : _warn,
            ),
            if (bag < need && fodder.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                l.nutExtractFillHead,
                style: const TextStyle(
                  color: Color(0x99FFFFFF),
                  fontSize: 11.5,
                ),
              ),
              for (final f in fodder.take(8))
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(
                    '${sp.name.resolve(locale)} Lv.${f.level} · '
                    '${gradeLabel(l, bugRarityOf(data, f, sp))} · '
                    '+${bugFeedValue(f, cfg)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              if (fodder.length > 8)
                Text(
                  '… +${fodder.length - 8}',
                  style: const TextStyle(
                    color: Color(0x99FFFFFF),
                    fontSize: 12,
                  ),
                ),
            ] else if (bag < need) ...[
              const SizedBox(height: 6),
              _line(l.nutRarityShort),
            ],
          ],
        ),
        actions: [
          gameDialogButton(
            l.actionClose,
            () => Navigator.pop(ctx),
            primary: false,
          ),
          if (bag > 0 && room > need)
            gameDialogButton(
              l.nutPutAll(room),
              () => Navigator.pop(ctx, 'all'),
              primary: false,
            )
          else if (bag > 0 && bag < need)
            gameDialogButton(
              l.nutPutAll(bag),
              () => Navigator.pop(ctx, 'all'),
              primary: fodder.isEmpty,
            ),
          if (bag >= need)
            gameDialogButton(
              l.nutPutToNext(need, gradeLabel(l, next)),
              () => Navigator.pop(ctx, 'next'),
            )
          else if (fodder.isNotEmpty)
            gameDialogButton(
              l.nutExtractFill(fodder.length, gradeLabel(l, next)),
              () => Navigator.pop(ctx, 'fill'),
            ),
        ],
      );
      if (go == null || !ctx.mounted) return;
      final ctl = r.read(saveControllerProvider.notifier);
      final put = switch (go) {
        'next' => need,
        'all' => bag < room ? bag : room,
        _ => 0,
      };
      final res = go == 'fill'
          ? await ctl.rarityUpBug(bug.id)
          : await ctl.nutrientFeedBug(bug.id, put);
      if (!ctx.mounted) return;
      if (!res.isOk) {
        showCenterToast(
          ctx,
          res.error == 'offline' ? l.rarityNeedOnline : l.igGradeFailed,
        );
        return;
      }
      final to = Grade.fromKeyOrNull(res.extra['to'] as String? ?? '') ?? cur;
      if (to.index > cur.index) {
        AudioService.instance.sfxRare();
        showCenterToast(ctx, l.rarityUpDone(gradeLabel(l, to)));
      } else {
        showCenterToast(ctx, l.nutPutDone(put));
      }
    },
  );
}

/// 추출 확인 창 — 받을 양분·정수를 보여 주고, 키운 곤충이면 잃는 것을 적고, 이색이면 한 번 더 묻는다.
/// 성공하면 [ctx] 의 창(곤충 상세)을 닫는다 — 곤충이 사라졌다.
Future<void> confirmExtract(
  BuildContext ctx,
  WidgetRef r,
  GameData data,
  IndividualBug bug,
) async {
  final l = AppLocalizations.of(ctx);
  final save = r.read(saveControllerProvider).requireValue;
  if (bug.stage == LifeStage.egg) {
    showCenterToast(ctx, l.extractEgg);
    return;
  }
  if (save.pinnedBugIds.contains(bug.id)) {
    showCenterToast(ctx, l.extractPinned);
    return;
  }
  final pet = data.petConfig!;
  final sp = data.species(bug.speciesId);
  final name = sp.name.resolve(Localizations.localeOf(ctx).languageCode);
  final v = extractValueOf(bug, pet, sp);
  final reasons = preciousReasons(l, bug);
  final precious = reasons.isNotEmpty;
  // 결과 알림은 앱 화면 기준으로 — 곤충이 사라지면 이 창도 닫힌다(분해와 같은 이유).
  final host = Navigator.of(ctx).context;
  // 키스톤 "일괄 추출"(2026-11-16) — 먹이 재료와 같은 규칙([rarityUpFodder]) + 이 곤충. 이 곤충이 아끼는 곤충이면
  // (이색·키운) 버튼을 내지 않는다 — 한 마리 추출의 이색 두 번 확인을 건너뛰지 않게.
  final bulk =
      !precious &&
          r.read(saveControllerProvider.notifier).keystoneOn('bulkExtract')
      ? [
          bug.id,
          for (final f in rarityUpFodder(save, bug, pet, data.speciesById))
            f.id,
        ]
      : const <String>[];
  final go = await showGameDialog<Object>(
    ctx,
    title: l.extractTitle,
    iconWidget: gameIcon('extract', size: 40, fallback: Icons.science_rounded),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _line(l.extractBody(name)),
        const SizedBox(height: 8),
        _line(
          l.extractGainNut(v.nutrient),
          color: const Color(0xFFFFD27A),
          bold: true,
        ),
        _line(
          l.extractGainEss(v.essence),
          color: const Color(0xFFB39DDB),
          bold: true,
        ),
        if (precious) ...[
          const SizedBox(height: 10),
          _line(l.extractWarnHead, color: _warn, bold: true),
          for (final s in reasons) _line('· $s', color: _warn),
        ],
      ],
    ),
    actions: [
      gameDialogButton(
        l.actionCancel,
        () => Navigator.pop(ctx, false),
        primary: false,
      ),
      if (bulk.length > 1)
        gameDialogButton(
          l.extractAllSame(bulk.length),
          () => Navigator.pop(ctx, 'all'),
          primary: false,
        ),
      gameDialogButton(
        l.extractAction,
        () => Navigator.pop(ctx, true),
        color: precious ? const Color(0xFFB3452F) : null,
      ),
    ],
  );
  if (go == 'all' && ctx.mounted) {
    await _confirmBulkExtract(ctx, r, host, name, bulk);
    return;
  }
  if (go != true || !ctx.mounted) return;
  // 이색은 반드시 한 번 더 — 되찾을 수 없는 1/300 개체다.
  if (bug.variant != BugVariant.none) {
    final again = await showGameDialog<bool>(
      ctx,
      title: l.extractTitle,
      iconWidget: gameIcon(
        'extract',
        size: 40,
        fallback: Icons.science_rounded,
      ),
      content: _line(l.extractVariantAgain(name), color: _warn, bold: true),
      actions: [
        gameDialogButton(
          l.actionCancel,
          () => Navigator.pop(ctx, false),
          primary: false,
        ),
        gameDialogButton(
          l.extractAction,
          () => Navigator.pop(ctx, true),
          color: const Color(0xFFB3452F),
        ),
      ],
    );
    if (again != true || !ctx.mounted) return;
  }
  final res = await r.read(saveControllerProvider.notifier).extractBugsTo([
    bug.id,
  ]);
  if (!ctx.mounted) return;
  if (!res.isOk) {
    showCenterToast(ctx, switch (res.error) {
      'egg' => l.extractEgg,
      'pinned' => l.extractPinned,
      'offline' => l.rarityNeedOnline,
      _ => l.igGradeFailed,
    });
    return;
  }
  Navigator.pop(ctx); // 곤충 상세(바텀시트) 닫기
  if (host.mounted) {
    showCenterToast(host, l.extractDone(v.nutrient, v.essence));
  }
}

Future<void> _confirmBulkExtract(
  BuildContext ctx,
  WidgetRef r,
  BuildContext host,
  String name,
  List<String> ids,
) async {
  final l = AppLocalizations.of(ctx);
  final ok = await showGameDialog<bool>(
    ctx,
    title: l.extractAllTitle,
    iconWidget: gameIcon('extract', size: 30, fallback: Icons.science_rounded),
    content: _line(l.extractAllBody(name, ids.length)),
    actions: [
      gameDialogButton(
        l.actionCancel,
        () => Navigator.pop(ctx, false),
        primary: false,
      ),
      gameDialogButton(l.extractAction, () => Navigator.pop(ctx, true)),
    ],
  );
  if (ok != true || !ctx.mounted) return;
  final res = await r.read(saveControllerProvider.notifier).extractBugsTo(ids);
  if (!ctx.mounted) return;
  if (!res.isOk) {
    showCenterToast(
      ctx,
      res.error == 'offline' ? l.rarityNeedOnline : l.igGradeFailed,
    );
    return;
  }
  Navigator.pop(ctx); // 곤충 상세 닫기 — 이 곤충도 사라졌다.
  final n = (res.extra['extracted'] as num?)?.toInt() ?? ids.length;
  if (host.mounted) showCenterToast(host, l.extractAllDone(n));
}

/// 분해 확인 창 — 받을 재료·젤리를 보여 주고(늘 묻는다), 키운 곤충이면 잃는 것을 적는다. 진행하면 true.
Future<bool> confirmDisassemble(
  BuildContext ctx,
  WidgetRef r,
  GameData data,
  IndividualBug bug, {
  required bool precious,
}) async {
  final l = AppLocalizations.of(ctx);
  final gain = r.read(saveControllerProvider.notifier).disassembleRewardOf(bug);
  final reasons = preciousReasons(l, bug);
  final go = await showGameDialog<bool>(
    ctx,
    title: l.disassembleAction,
    icon: Icons.call_split,
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _line(l.disassembleBody),
        const SizedBox(height: 8),
        if (gain.material > 0)
          _line(l.disassembleGainMat(gain.material), bold: true),
        if (gain.jelly > 0)
          _line(
            l.disassembleGainJelly(gain.jelly),
            color: const Color(0xFFFFD27A),
            bold: true,
          ),
        if (precious) ...[
          const SizedBox(height: 10),
          _line(l.disassembleConfirm, color: _warn, bold: true),
          for (final s in reasons) _line('· $s', color: _warn),
        ],
        if (essenceAbsorbed(data) && bug.stage != LifeStage.egg) ...[
          const SizedBox(height: 8),
          Text(
            l.disassembleNoEssence,
            style: const TextStyle(color: Color(0xFFB39DDB), fontSize: 12),
          ),
        ],
      ],
    ),
    actions: [
      gameDialogButton(
        l.actionCancel,
        () => Navigator.pop(ctx, false),
        primary: false,
      ),
      gameDialogButton(
        l.disassembleAction,
        () => Navigator.pop(ctx, true),
        color: const Color(0xFFB3452F),
      ),
    ],
  );
  return go == true;
}
