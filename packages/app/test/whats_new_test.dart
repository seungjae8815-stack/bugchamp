import 'package:app/l10n/app_localizations.dart';
import 'package:app/ui/home_news.dart';
import 'package:app/ui/popup_gate.dart';
import 'package:app/ui/whats_new.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// "업데이트 내용" 창(1.0.18 도입 · 1.0.22 내용) — 기기당 판마다 한 번 · 홈 확성기 버튼에서 연다.
void main() {
  group('막 시작한 세이브에는 띄우지 않는다', () {
    final now = DateTime.utc(2026, 10, 9, 12);
    test('방금 만든 세이브 = 새로 시작', () {
      expect(
        isFreshSave(now.subtract(const Duration(minutes: 2)), now),
        isTrue,
      );
    });
    test('며칠 전 세이브 = 기존 유저', () {
      expect(isFreshSave(now.subtract(const Duration(days: 3)), now), isFalse);
    });
  });

  testWidgets('확성기 버튼 소식 — 차례로 보여 주고 비운다 · 같은 이름은 겹치지 않는다', (tester) async {
    StartupPopupGate.reset();
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(const SizedBox());
    final shown = <String>[];
    final news = c.read(homeNewsProvider.notifier)
      ..add('a', (_) async => shown.add('옛 a'))
      ..add('a', (_) async => shown.add('a'))
      ..add('b', (_) async => shown.add('b'));
    await news.showAll(tester.element(find.byType(SizedBox)));
    expect(shown, ['a', 'b']);
    expect(c.read(homeNewsProvider), isEmpty);
    expect(StartupPopupGate.busy, isFalse);
  });

  group('본문', () {
    Widget host(Locale locale, double width) => MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: SingleChildScrollView(
              child: Builder(
                builder: (context) => WhatsNewBody(
                  items: whatsNewItems(
                    AppLocalizations.of(context),
                    withPrev: true,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    testWidgets('1.0.30 8줄 + 건너뛴 기기는 1.0.29 9줄까지', (tester) async {
      await tester.pumpWidget(host(const Locale('ko'), 300));
      expect(kWhatsNewVersion, '1.0.30');
      expect(kPrevWhatsNewVersion, '1.0.29');
      expect(find.textContaining('갈림길 교리'), findsWidgets);
      expect(find.textContaining('월드 보스'), findsWidgets);
      expect(
        whatsNewItems(lookupAppLocalizations(const Locale('ko'))),
        hasLength(8),
      );
      expect(
        whatsNewItems(
          lookupAppLocalizations(const Locale('ko')),
          withPrev: true,
        ),
        hasLength(17),
      );
      expect(tester.takeException(), isNull);
    });

    for (final lc in const ['en', 'ja']) {
      testWidgets('$lc — 좁은 화면(본문 260px)에서도 넘치지 않는다', (tester) async {
        await tester.pumpWidget(host(Locale(lc), 260));
        expect(tester.takeException(), isNull);
      });
    }
  });
}
