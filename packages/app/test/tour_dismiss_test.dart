import 'package:app/l10n/app_localizations.dart';
import 'package:app/ui/tour.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('뒤로 가기(dismissTour)는 둘러보기를 닫고, 없으면 false', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Center(child: tourMark('t', const Text('here'))),
      ),
    );
    expect(dismissTour(), isFalse);
    var done = false;
    showTour(tester.element(find.text('here')), [
      (key: TourKeys.named('t'), text: 'guide'),
    ]).then((_) => done = true);
    await tester.pump();
    expect(find.text('guide'), findsOneWidget);
    expect(dismissTour(), isTrue);
    await tester.pump();
    expect(find.text('guide'), findsNothing);
    expect(done, isTrue);
    expect(tourShowing, isFalse);
    expect(dismissTour(), isFalse);
  });
}
