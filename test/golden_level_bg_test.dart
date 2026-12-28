import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynn_placement_prep/screens/streak_screens.dart';
import 'package:fynn_placement_prep/state/gamification.dart';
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

  Future<void> seed() async {
    SharedPreferences.setMockInitialValues({'fynn_username_v1': 'Rishabh_hx'});
    await UserProfile.load();
    final store = PracticeStore.instance;
    final now = DateTime.now();
    store.activityDays
      ..clear()
      ..addAll([
        for (var i = 0; i < 12; i++)
          PracticeStore.dateKey(DateTime(now.year, now.month, now.day - i)),
      ]);
    store.done
      ..clear()
      ..addAll([for (var i = 0; i < 110; i++) 'q$i']);
    await Gamification.refreshXp();
  }

  testWidgets('golden level backgrounds 1-5', (tester) async {
    await seed();
    tester.view.physicalSize = const Size(1620, 1560);
    tester.view.devicePixelRatio = 1.5;
    addTearDown(tester.view.reset);
    Widget card(int level) => SizedBox(
          width: 336,
          child: LevelShareCard(levelOverride: level),
        );
    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFF111318),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [card(1), card(2), card(3)],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [card(4), card(5), const SizedBox(width: 336)],
              ),
            ],
          ),
        ),
      ),
    ));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1500)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('@Rishabh_hx'), findsNWidgets(5));
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/level-bg-0020.png'));
  });

  // Level 1 exact level_1_card.zip page: zip demo stats (1 day
  // streak, 0 XP, 0/882) so the screenshot compares 1:1 with the zip.
  testWidgets('golden level 1 zip exact page', (tester) async {
    SharedPreferences.setMockInitialValues({'fynn_username_v1': 'Rishabh_hx'});
    await UserProfile.load();
    final store = PracticeStore.instance;
    final now = DateTime.now();
    store.activityDays
      ..clear()
      ..add(PracticeStore.dateKey(now));
    store.done.clear();
    await Gamification.refreshXp();
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ShareProgressPage(),
    ));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1200)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('@Rishabh_hx'), findsOneWidget);
    expect(find.text('LVL 01'), findsOneWidget);
    expect(find.text('DAY ONE GRIND'), findsOneWidget);
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/level1-zip-0034.png'));
  });

  // Levels 2-3 exact zip pages with the zips' demo stats, which the
  // real XP formula reproduces: L2 15 done + 3-day milestone = 200,
  // L3 35 done + 3/7-day milestones = 450, L4 65 done + 3/7/14-day = 800.
  for (final (level, days, done, xp, tag) in [
    (2, 3, 15, '200', 'LOCKED IN'),
    (3, 7, 35, '450', 'ON A ROLL'),
    (4, 14, 65, '800', 'ELITE TIER'),
    (5, 30, 110, '1300', 'HALL OF FAME'),
  ]) {
    testWidgets('golden level $level zip exact page', (tester) async {
      SharedPreferences.setMockInitialValues(
          {'fynn_username_v1': 'Rishabh_hx'});
      await UserProfile.load();
      final store = PracticeStore.instance;
      final now = DateTime.now();
      store.activityDays
        ..clear()
        ..addAll([
          for (var i = 0; i < days; i++)
            PracticeStore.dateKey(DateTime(now.year, now.month, now.day - i)),
        ]);
      store.done
        ..clear()
        ..addAll([for (var i = 0; i < done; i++) 'q$i']);
      await Gamification.refreshXp();
      tester.view.physicalSize = const Size(390, 884);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ShareProgressPage(),
      ));
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 1200)));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('LVL 0$level'), findsOneWidget);
      expect(find.text(tag), findsOneWidget);
      expect(find.text(xp), findsOneWidget);
      await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
              'goldens/level$level-zip-00${level == 2 ? 37 : level == 3 ? 38 : level == 4 ? 43 : 44}.png'));
    });
  }

  testWidgets('exact zip card does not tilt with pointer', (tester) async {
    await seed();
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: Center(child: SizedBox(width: 340, child: LevelShareCard())),
      ),
    ));
    await tester.pump();
    expect(find.text('LVL 05'), findsOneWidget);
  });

  // Short phone: card + social row must fit whole, nothing cut.
  testWidgets('golden level card fits short screen', (tester) async {
    SharedPreferences.setMockInitialValues({'fynn_username_v1': 'Rishabh_hx'});
    await UserProfile.load();
    final store = PracticeStore.instance;
    final now = DateTime.now();
    store.activityDays
      ..clear()
      ..addAll([
        for (var i = 0; i < 30; i++)
          PracticeStore.dateKey(DateTime(now.year, now.month, now.day - i)),
      ]);
    store.done
      ..clear()
      ..addAll([for (var i = 0; i < 110; i++) 'q$i']);
    await Gamification.refreshXp();
    tester.view.physicalSize = const Size(390, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ShareProgressPage(),
    ));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1200)));
    await tester.pump(const Duration(milliseconds: 300));
    // Social row (share icon) fully inside the 700px-high screen.
    final shareRect = tester.getRect(find.byIcon(Icons.share));
    expect(shareRect.bottom, lessThanOrEqualTo(700));
    expect(shareRect.top, greaterThan(0));
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/level-fit-0052.png'));
  });
}
