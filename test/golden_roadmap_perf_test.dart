import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynn_placement_prep/app.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _loadFonts() async {
  final roboto = FontLoader('Roboto')
    ..addFont(Future.value(ByteData.sublistView(File(
            '${Platform.environment['FLUTTER_ROOT'] ?? '${Platform.environment['HOME']}/workspace/flutter-sdk'}/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf')
        .readAsBytesSync())))
    ..addFont(Future.value(ByteData.sublistView(File(
            '${Platform.environment['FLUTTER_ROOT'] ?? '${Platform.environment['HOME']}/workspace/flutter-sdk'}/bin/cache/artifacts/material_fonts/Roboto-Bold.ttf')
        .readAsBytesSync())));
  await roboto.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.sublistView(File(
            '${Platform.environment['FLUTTER_ROOT'] ?? '${Platform.environment['HOME']}/workspace/flutter-sdk'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf')
        .readAsBytesSync())));
  await icons.load();
}

void main() {
  setUpAll(_loadFonts);

  Future<void> pumpApp(WidgetTester tester) async {
    final now = DateTime.now();
    final todayKey =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    SharedPreferences.setMockInitialValues({
      'fynn_username_v1': 'Rishabh',
      'fynn_streak_shown_v1': todayKey,
      'fynn_activity_v1': [todayKey],
    });
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlacementPrepApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    // Let reveal-on-scroll animations finish.
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 700));
  }

  testWidgets('golden home perf (design unchanged, 5-tab nav)', (tester) async {
    await pumpApp(tester);
    expect(find.text('Roadmap'), findsOneWidget);
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/home-perf-2320.png'));
  });

  testWidgets('golden roadmap zip (empty cards, Coming soon)', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Roadmap'));
    await tester.pumpAndSettle();
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
    expect(find.text('Roadmaps'), findsOneWidget);
    expect(find.text('0 / 86 steps'), findsOneWidget);
    expect(find.text('All (12)'), findsOneWidget);
    expect(find.text('Core CS'), findsOneWidget);
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/roadmap-zip-2320.png'));
    // First empty card (top-left of the grid) -> Coming soon toast.
    await tester.tapAt(const Offset(104, 360));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Coming soon'), findsOneWidget);
  });
}
