import 'package:app/ui/format.dart';
import 'package:app/ui/labels.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('긴 곤충 이름은 낱말에서 두 줄로 나뉜다(이음 문자가 있어도)', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: fitWord(keepWords('헤라클레스장수풍뎅이'), maxLines: 2)),
    );
    expect(find.text('헤라클레스\n장수풍뎅이'), findsOneWidget);
  });
}
