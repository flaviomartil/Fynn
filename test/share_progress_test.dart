import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynn_placement_prep/share/progress_card.dart';

void main() {
  testWidgets('progress card renders percent, streak and monthly days', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ProgressShareCard(completed: 123, total: 882, streak: 7, daysThisMonth: 12),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('14%'), findsOneWidget);
    expect(find.text('123 of 882 questions completed'), findsOneWidget);
    expect(find.text('7-day streak'), findsOneWidget);
    expect(find.text('12 days active this month'), findsOneWidget);
    expect(find.text('Fynn — placement prep'), findsOneWidget);
  });
}
