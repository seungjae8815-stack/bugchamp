import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/chat_service.dart';
import '../../domain/providers.dart';
import '../../domain/save_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/art.dart';
import '../../ui/game_dialog.dart';
import '../../ui/toast.dart';

/// 차단 해제 — 확인 후 바로 풀린다(설정의 차단 목록 · 채팅의 가려진 글 공용).
Future<void> confirmUnblock(
  BuildContext context,
  WidgetRef ref,
  String userId,
  String name,
) async {
  final l = AppLocalizations.of(context);
  final ok = await showGameDialog<bool>(
    context,
    title: l.chatUnblockTitle(name),
    iconWidget: gameIcon('block', size: 34),
    content: Text(
      l.chatUnblockBody,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: Color(0xD9FFFFFF),
        fontSize: 13,
        height: 1.4,
      ),
    ),
    actions: [
      gameDialogButton(l.actionClose, popOnTap(context, false), primary: false),
      gameDialogButton(l.chatUnblock, popOnTap(context, true)),
    ],
  );
  if (ok != true || !context.mounted) return;
  await ref.read(saveControllerProvider.notifier).setUserBlocked(userId, false);
  if (!context.mounted) return;
  showCenterToast(context, l.chatUnblockedUser(name));
}

/// 설정 → 차단한 사용자 목록(2027-01-01 — 차단 창이 "설정에서 해제"라고 안내하는데 그 자리가 없었다).
Future<void> showBlockedUsers(BuildContext context) {
  final l = AppLocalizations.of(context);
  return showGameDialog<void>(
    context,
    title: l.chatBlockedList,
    iconWidget: gameIcon('block', size: 34),
    content: const _BlockedList(),
    actions: [
      gameDialogButton(l.actionClose, popOnTap(context), primary: false),
    ],
  );
}

class _BlockedList extends ConsumerStatefulWidget {
  const _BlockedList();

  @override
  ConsumerState<_BlockedList> createState() => _BlockedListState();
}

class _BlockedListState extends ConsumerState<_BlockedList> {
  /// 세이브에는 계정 id 만 있다 — 닉네임은 마지막 채팅 글에서 읽는다.
  Map<String, String> _names = const {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final ids = ref.read(saveControllerProvider).requireValue.blockedUserIds;
    final names = await ref.read(chatServiceProvider).nicknamesOf(ids);
    if (mounted) setState(() => _names = names);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ids = ref.watch(
      saveControllerProvider.select((s) => s.requireValue.blockedUserIds),
    );
    final rules =
        ref.watch(gameDataProvider).value?.chatRules ?? const ChatRules();
    if (ids.isEmpty) {
      return Text(
        l.chatBlockedListEmpty,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Color(0xB3FFFFFF), fontSize: 13),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final id in ids)
          () {
            final name = rules.maskNickname(
              _names[id] ?? '',
              fallback: l.nicknameFallback,
            );
            return Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ),
                TextButton(
                  onPressed: () => confirmUnblock(context, ref, id, name),
                  child: Text(l.chatUnblock),
                ),
              ],
            );
          }(),
      ],
    );
  }
}
