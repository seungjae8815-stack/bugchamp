import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'popup_gate.dart';

/// 홈 확성기 버튼 뒤에서 기다리는 소식(업데이트 내용 · 지난주 기록) — 이름 → 창을 띄우는 함수.
///
/// 앱을 켜면 창이 4개까지 연달아 떠서, 시작할 때는 방치 보상만 띄우고 나머지는 버튼의 빨간 점으로 알린다
/// (2026-12-28 사장님 확정). 이름으로 담아 타이틀에서 다시 들어와도 겹치지 않는다.
class HomeNews
    extends Notifier<Map<String, Future<void> Function(BuildContext)>> {
  @override
  Map<String, Future<void> Function(BuildContext)> build() => const {};

  void add(String id, Future<void> Function(BuildContext) show) =>
      state = {...state, id: show};

  /// 기다리던 소식을 차례로 보여 주고 비운다.
  Future<void> showAll(BuildContext context) async {
    final all = state.values.toList();
    state = const {};
    StartupPopupGate.hold();
    try {
      for (final show in all) {
        if (!context.mounted) return;
        await show(context);
      }
    } finally {
      StartupPopupGate.release();
    }
  }
}

final homeNewsProvider =
    NotifierProvider<
      HomeNews,
      Map<String, Future<void> Function(BuildContext)>
    >(HomeNews.new);
