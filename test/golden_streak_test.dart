import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynn_placement_prep/screens/streak_screens.dart';
import 'package:fynn_placement_prep/state/practice_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _loadFonts() async {
  final roboto = FontLoader('Roboto')
    ..addFont(Future.value(
        ByteData.sublistView(File('${Platform.environment['FLUTTER_ROOT'] ?? '${Platform.environment['HOME']}/workspace/flutter-sdk'}/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf').readAsBytesSync())))
    ..addFont(Future.value(
        ByteData.sublistView(File('${Platform.environment['FLUTTER_ROOT'] ?? '${Platform.environment['HOME']}/workspace/flutter-sdk'}/bin/cache/artifacts/material_fonts/Roboto-Bold.ttf').readAsBytesSync())));
  await roboto.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.sublistView(File(
            '${Platform.environment['FLUTTER_ROOT'] ?? '${Platform.environment['HOME']}/workspace/flutter-sdk'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf')
        .readAsBytesSync())));
  await icons.load();
}

void main() {
  final store = PracticeStore.instance;
  final now = DateTime.now();
  String key(int daysAgo) =>
      PracticeStore.dateKey(now.subtract(Duration(days: daysAgo)));

  setUpAll(_loadFonts);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    store.activityDays
      ..clear()
      ..addAll([key(0), key(1), key(2), key(3), key(4)]);
    store.done
      ..clear()
      ..addAll([for (var i = 1; i <= 20; i++) 'q$i']);
  });

  Future<void> shot(WidgetTester tester, Widget screen, String name) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Roboto', brightness: Brightness.dark),
      home: screen,
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
  }

  testWidgets('golden streak', (t) => shot(t, const StreakCelebrationScreen(), 'streak'));
  testWidgets('golden quests', (t) => shot(t, const QuestsScreen(), 'goals-clean-2311'));
  testWidgets('golden journey level card',
      (t) => shot(t, const QuestsScreen(), 'journey-card-2312'));
  testWidgets('golden share', (t) => shot(t, const ShareProgressPage(), 'share-reverted-1022'));
}
