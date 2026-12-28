import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynn_placement_prep/screens/streak_screens.dart';
import 'package:fynn_placement_prep/state/practice_store.dart';
import 'package:fynn_placement_prep/state/user_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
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
  });

  // (level, questions done -> XP x10, streak days)
  const seeds = <(int, int, int)>[
    (1, 0, 1),
    (2, 15, 3),
    (3, 35, 7),
    (4, 65, 14),
    (5, 110, 30),
  ];

  for (final (level, done, streakDays) in seeds) {
    testWidgets('golden share level $level', (tester) async {
      SharedPreferences.setMockInitialValues({'fynn_username_v1': 'rishabh_hx'});
      await UserProfile.load();
      final store = PracticeStore.instance;
      final now = DateTime.now();
      store.activityDays
        ..clear()
        ..addAll([
          for (var i = 0; i < streakDays; i++)
            PracticeStore.dateKey(
                DateTime(now.year, now.month, now.day - i)),
        ]);
      store.done
        ..clear()
        ..addAll([for (var i = 0; i < done; i++) 'q$i']);
      tester.view.physicalSize = const Size(756, 1344);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ShareProgressPage(),
      ));
      await tester
          .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 1500)));
      await tester.pump();
      // Image decode starts after the XP future resolves; give it real time.
      await tester
          .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 1500)));
      await tester.pump();
      expect(find.text('@rishabh_hx'), findsOneWidget);
      const suffix = {2: '1913', 3: '1914', 4: '1914', 5: '1915'};
      await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
              'goldens/share-level$level-${suffix[level] ?? '1908'}.png'));
    });
  }
}
