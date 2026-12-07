import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'package:fynn_placement_prep/app.dart';

void main() {
  testWidgets('Home renders with the new tool cards', (WidgetTester tester) async {
    // Tall viewport so the whole scrollable Home builds at once.
    tester.view.physicalSize = const Size(390, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const PlacementPrepApp());
    await tester.pumpAndSettle();
    expect(find.text('Fynn'), findsWidgets);
    expect(find.text('MORE TOOLS'), findsOneWidget);
    expect(find.text('Full mock interview'), findsOneWidget);
    expect(find.text('Prepare by company'), findsOneWidget);
    expect(find.text('Aptitude quiz'), findsOneWidget);
    expect(find.text('Interview experiences'), findsOneWidget);
    expect(find.text('Share progress'), findsOneWidget);
  });
}
