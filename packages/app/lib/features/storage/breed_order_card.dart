import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:flutter/material.dart' hide Element;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/providers.dart';
import '../../domain/save_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/art.dart';
import '../../ui/colors.dart';
import '../../ui/labels.dart';
import '../../ui/toast.dart';

/// 이번 주 짝짓기 주문(2026-12-28) — 짝짓기 시트 맨 위. 규칙·판정은 core_save `breed_order.dart`, 받기는 서버.
class BreedOrderCard extends ConsumerStatefulWidget {
  const BreedOrderCard({super.key});

  @override
  ConsumerState<BreedOrderCard> createState() => _BreedOrderCardState();
}

class _BreedOrderCardState extends ConsumerState<BreedOrderCard> {
  bool _busy = false;

  Future<void> _claim(AppLocalizations l) async {
    setState(() => _busy = true);
    final err = await ref
        .read(saveControllerProvider.notifier)
        .claimOffer('breedOrder');
    if (!mounted) return;
    setState(() => _busy = false);
    showCenterToast(
      context,
      err == null
          ? l.breedOrderGot
          : err == 'nothing_to_claim'
          ? l.todayNothing
          : l.fairyRerollNetwork,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final data = ref.watch(gameDataProvider).value;
    final save = ref.watch(saveControllerProvider).value;
    final pet = data?.petConfig;
    if (data == null || save == null || pet == null) {
      return const SizedBox.shrink();
    }
    final now = ref.read(clockProvider).now().toUtc();
    final o = breedOrderNow(
      pet,
      data.battleConfig ?? const BattleConfig(),
      data.allSpecies,
      now,
    );
    if (o == null) return const SizedBox.shrink();
    final done = breedOrderClaimed(save, o);
    final ready = !done && breedOrderMatch(save, o, pet, now) != null;
    final r = pet.breedOrder;
    Widget goods(Widget icon, int n) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon,
        const SizedBox(width: 3),
        Text(
          '×$n',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
    return Container(
      key: const Key('breedOrder'),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: ready ? const Color(0x33EBA52F) : const Color(0x227E57C2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ready ? kHoney : const Color(0x557E57C2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              bugStageImage(
                o.species.id,
                LifeStage.adult,
                size: 52,
                fallback: bugAvatar(o.species, size: 48),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.breedOrderTitle,
                      style: const TextStyle(
                        color: Color(0xFFCBB6F0),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Row(
                      children: [
                        elementIcon(o.element, size: 18),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            l.breedOrderWant(
                              elementLabel(l, o.element),
                              temperamentLabel(l, o.temperament),
                              o.species.name.resolve(l.localeName),
                            ),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 10,
                      children: [
                        if (r.bossEggs > 0)
                          goods(
                            gameIcon(
                              'egg_place',
                              size: 18,
                              fallback: Icons.egg_rounded,
                            ),
                            r.bossEggs,
                          ),
                        if (r.potions > 0)
                          goods(
                            gameIcon(
                              'potion',
                              size: 18,
                              fallback: Icons.science_rounded,
                            ),
                            r.potions,
                          ),
                        if (r.fossil > 0)
                          goods(
                            materialImage(
                              MaterialKind.fossil,
                              size: 18,
                              fallback: const Icon(Icons.circle, size: 14),
                            ),
                            r.fossil,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (ready) ...[
            const SizedBox(height: 8),
            FilledButton(
              key: const Key('breedOrderClaim'),
              onPressed: _busy ? null : () => _claim(l),
              style: FilledButton.styleFrom(
                backgroundColor: kHoney,
                foregroundColor: kHoneyInk,
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              child: Text(l.breedOrderClaim),
            ),
          ] else ...[
            const SizedBox(height: 6),
            Text(
              done ? l.breedOrderDone : l.breedOrderHint,
              style: TextStyle(
                color: done ? kHoney : Colors.white70,
                fontSize: 11.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
