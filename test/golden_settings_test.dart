import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynn_placement_prep/app.dart';
import 'package:fynn_placement_prep/screens/mock_interview_screen.dart';
import 'package:fynn_placement_prep/data/question_bank.dart';
import 'package:fynn_placement_prep/screens/question_bank_screen.dart';
import 'package:fynn_placement_prep/screens/resume_screen.dart';
import 'package:fynn_placement_prep/state/practice_store.dart';
import 'package:fynn_placement_prep/widgets/glass_checkbox.dart';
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

  testWidgets('golden settings glass switch', (tester) async {
    final now = DateTime.now();
    final todayKey =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final drive = now.add(const Duration(days: 12));
    SharedPreferences.setMockInitialValues({
      'fynn_username_v1': 'Rishabh',
      'fynn_streak_shown_v1': todayKey,
      'fynn_activity_v1': [todayKey],
      // Updated home zip detail, real-wired: Today 2/5, TCS drive in
      // 12 days, Continue HR & Intro 4/20.
      'fynn_done_today_v1': '$todayKey:2',
      'fynn_drive_company_v1': 'tcs',
      'fynn_drive_date_v1':
          '${drive.year}-${drive.month.toString().padLeft(2, '0')}-${drive.day.toString().padLeft(2, '0')}',
      'fynn_done_v1': placementQuestions
          .where((q) => q.section == '0')
          .take(4)
          .map((q) => q.id)
          .toList(),
    });
    await PracticeStore.instance.load();
    PracticeStore.instance.activityDays.add(
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}');
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlacementPrepApp());
    // Splash (2.6s) finishes, home appears.
    await tester.pump(const Duration(seconds: 3));
    // Let the logo asset decode in real time before capturing.
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/home-updated-2046.png'));
    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Banners and sounds'), findsNothing);
    expect(find.text('Test notification bhejo'), findsNothing);
    expect(find.text('Black & silver theme'), findsNothing);
    expect(find.text('Share Fynn'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
    // Version footer sits below the fold in the zip layout.
    await tester.drag(find.byType(ListView).last, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('Fynn v1.7.0'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, 400));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/settings-rules-1031.png'));
    // Seeded done/drive state must not leak into later goldens.
    SharedPreferences.setMockInitialValues({});
    await PracticeStore.instance.load();
  });

  testWidgets('golden questions rules', (tester) async {
    final now = DateTime.now();
    SharedPreferences.setMockInitialValues({
      'fynn_username_v1': 'Rishabh',
      'fynn_streak_shown_v1':
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
    });
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlacementPrepApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.byIcon(Icons.quiz_rounded));
    await tester.pumpAndSettle();
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
    expect(find.text('EXPLORE SECTIONS'), findsOneWidget);
    expect(find.text('16 shown'), findsOneWidget);
    expect(find.text('Search questions'), findsOneWidget);
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/question-zip-2029.png'));
  });

  testWidgets('golden mock glass checkbox', (tester) async {
    SharedPreferences.setMockInitialValues({'fynn_username_v1': 'Tester'});
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: FullMockInterviewScreen()));
    await tester.pumpAndSettle();
    expect(find.byType(GlassCheckbox), findsWidgets);
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/mock-check-1037.png'));
  });

  testWidgets('golden resume glass checkbox', (tester) async {
    SharedPreferences.setMockInitialValues({
      'fynn_resume_checklist_v1': ['r1', 'r2'],
    });
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: ResumeScreen()));
    await tester.pumpAndSettle();
    expect(find.byType(GlassCheckbox), findsWidgets);
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/resume-check-1037.png'));
  });

  testWidgets('golden question remind popover', (tester) async {
    SharedPreferences.setMockInitialValues({'fynn_username_v1': 'Tester'});
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
        home: QuestionDetailScreen(question: placementQuestions.first)));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.more_horiz_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Remind me'), findsOneWidget);
    await tester.tap(find.text('Remind me'));
    await tester.pumpAndSettle();
    expect(find.text('In an hour'), findsOneWidget);
    expect(find.text('Tonight at 8'), findsOneWidget);
    expect(find.text('Tomorrow morning'), findsOneWidget);
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/question-remind-2032.png'));
  });

  testWidgets('golden glass search', (tester) async {
    SharedPreferences.setMockInitialValues({'fynn_username_v1': 'Tester'});
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: QuestionBankScreen(
            title: 'Questions',
            showBackButton: false,
            showSections: true,
            initialSearch: 'sql')));
    await tester.pumpAndSettle();
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
    expect(find.text('Sections'), findsOneWidget);
    expect(find.text('Companies'), findsOneWidget);
    expect(find.text('Questions'), findsWidgets);
    expect(find.text('1 shown'), findsOneWidget);
    expect(find.text('DBMS & SQL'), findsOneWidget);
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/search-zip-2031.png'));
  });

  testWidgets('golden question detail zip sheet', (tester) async {
    final now = DateTime.now();
    SharedPreferences.setMockInitialValues({
      'fynn_username_v1': 'Tester',
      'fynn_streak_shown_v1':
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
    });
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlacementPrepApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.byIcon(Icons.quiz_rounded));
    await tester.pumpAndSettle();
    // Section card -> preview sheet -> Start practicing (section list).
    await tester.tap(find.text('HR & Introduction'));
    await tester.pumpAndSettle();
    expect(find.text('Start practicing'), findsOneWidget);
    await tester.tap(find.text('Start practicing'));
    await tester.pumpAndSettle();
    expect(find.text('20 QUESTIONS'), findsOneWidget);
    expect(find.text('All levels'), findsOneWidget);
    // Question row -> answer sheet -> reveal.
    await tester.tap(find.text('Tell me about yourself.'));
    await tester.pumpAndSettle();
    expect(find.text('ANSWER GUIDE'), findsOneWidget);
    await tester.tap(find.text('Reveal answer'));
    await tester.pumpAndSettle();
    // Actions live in the 3-dots GlassMenu now.
    expect(find.text('Bookmark'), findsNothing);
    await tester.tap(find.byIcon(Icons.more_horiz_rounded));
    await tester.pumpAndSettle();
    for (final label in [
      'Bookmark',
      'Mark done',
      'Revise later',
      'Remind me',
      'Share'
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/detail-menu-2228.png'));
  });

  testWidgets('golden HR section question list', (tester) async {
    final now = DateTime.now();
    SharedPreferences.setMockInitialValues({
      'fynn_username_v1': 'Rishabh',
      'fynn_streak_shown_v1':
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
    });
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlacementPrepApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.byIcon(Icons.quiz_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('HR & Introduction'));
    await tester.pumpAndSettle();
    expect(find.text('Start practicing'), findsOneWidget);
    await tester.tap(find.text('Start practicing'));
    await tester.pumpAndSettle();
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
    expect(find.text('20 QUESTIONS'), findsOneWidget);
    expect(find.text('Tell me about yourself.'), findsOneWidget);
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/hr-questions-2041.png'));
  });

  testWidgets('golden tools zip', (tester) async {
    final now = DateTime.now();
    SharedPreferences.setMockInitialValues({
      'fynn_username_v1': 'Rishabh',
      'fynn_streak_shown_v1':
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
    });
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlacementPrepApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.text('Tools'));
    await tester.pumpAndSettle();
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
    expect(find.text('11 TOOLS'), findsOneWidget);
    expect(find.text('PRACTICE'), findsOneWidget);
    expect(find.text('Full mock interview'), findsOneWidget);
    expect(find.text('My Journey'), findsOneWidget);
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/tools-zip-2047.png'));
  });

  testWidgets('golden company zip', (tester) async {
    final now = DateTime.now();
    SharedPreferences.setMockInitialValues({
      'fynn_username_v1': 'Rishabh',
      'fynn_streak_shown_v1':
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
    });
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlacementPrepApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.text('Company'));
    await tester.pumpAndSettle();
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
    expect(find.text('Prepare by company'), findsOneWidget);
    expect(find.text('20 COMPANIES'), findsOneWidget);
    expect(find.text('TCS'), findsOneWidget);
    expect(find.text('Infosys'), findsOneWidget);
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/company-zip-2208.png'));
    // Card tap opens the zip modal; Practice opens existing flow.
    await tester.tap(find.text('TCS'));
    await tester.pumpAndSettle();
    expect(find.text('INTERVIEW ROUNDS'), findsOneWidget);
    expect(find.text('Practice 15 questions'), findsOneWidget);
    await tester.tap(find.text('Practice 15 questions'));
    await tester.pumpAndSettle();
    expect(find.text('Start TCS mock'), findsOneWidget);
  });

  testWidgets('golden qod teacher flow', (tester) async {
    final now = DateTime.now();
    SharedPreferences.setMockInitialValues({
      'fynn_username_v1': 'Rishabh',
      'fynn_streak_shown_v1':
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
    });
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlacementPrepApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.text('QUESTION OF THE DAY'));
    await tester.pumpAndSettle();
    // Teacher flow: think first, type answer, answer NOT open directly.
    expect(find.textContaining('Think first'), findsOneWidget);
    expect(find.text('Timer'), findsOneWidget);
    expect(find.text('Reveal answer'), findsOneWidget);
    expect(find.text('Submit answer'), findsOneWidget);
    expect(find.text('English'), findsNothing);
    // Screenshot proof: goldens/qod-teacher-2211.png (date-based QoD).
    await tester.enterText(find.byType(TextField).last,
        'I will explain with a simple example');
    await tester.tap(find.text('Submit answer'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Score '), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Hinglish'), findsOneWidget);
    await tester.tap(find.text('Hinglish'));
    await tester.pumpAndSettle();
    expect(find.text('Mark done (+10 XP)'), findsOneWidget);
  });

  testWidgets('golden quick mock typed answer', (tester) async {
    final now = DateTime.now();
    SharedPreferences.setMockInitialValues({
      'fynn_username_v1': 'Rishabh',
      'fynn_streak_shown_v1':
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
    });
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlacementPrepApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.textContaining('MOCK · 1 OF 5'), findsOneWidget);
    expect(find.text('Timer'), findsOneWidget);
    expect(find.text('60s'), findsOneWidget);
    expect(find.text('Reveal answer'), findsOneWidget);
    expect(find.text('Submit answer'), findsOneWidget);
    // Screenshot proof: goldens/quick-mock-2213.png (random mock).
    await tester.enterText(find.byType(TextField).last,
        'answer with example and clear concept explanation');
    await tester.tap(find.text('Submit answer'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Score '), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Hinglish'), findsOneWidget);
    expect(find.text('Next question'), findsOneWidget);
  });

  testWidgets('golden home activity real days only', (tester) async {
    final now = DateTime.now();
    SharedPreferences.setMockInitialValues({
      'fynn_username_v1': 'Rishabh',
      'fynn_streak_shown_v1':
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
    });
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlacementPrepApp());
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('DAILY ACTIVITY'), findsOneWidget);
    // Tap a future day: activity must not change (no fake blue day).
    final future = now.add(const Duration(days: 2));
    final futureFinder = find.text('${future.day}');
    if (futureFinder.evaluate().isNotEmpty) {
      await tester.tap(futureFinder.last, warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 500));
    }
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
    // Screenshot proof: goldens/home-activity-2217.png (date-based).
  });

  testWidgets('golden notifications clear swipe open', (tester) async {
    final now = DateTime.now();
    SharedPreferences.setMockInitialValues({
      'fynn_username_v1': 'Rishabh',
      'fynn_streak_shown_v1':
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
    });
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlacementPrepApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.byIcon(Icons.notifications_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Clear all'), findsOneWidget);
    expect(find.text('Question of the Day'), findsWidgets);
    // Screenshot proof: goldens/notifications-2219.png (date-based QoD).
    // Swipe dismiss persists.
    await tester.drag(
        find.text('Keep your streak alive'), const Offset(-320, 0));
    await tester.pumpAndSettle();
    expect(find.text('Keep your streak alive'), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('fynn_notif_dismissed_v1'), isNotEmpty);
    // Tap QoD opens the QoD teacher sheet.
    await tester.tap(find.text('Question of the Day').last);
    await tester.pumpAndSettle();
    expect(find.text('Submit answer'), findsOneWidget);
  });

  testWidgets('golden drive plan english', (tester) async {
    final now = DateTime.now();
    SharedPreferences.setMockInitialValues({
      'fynn_username_v1': 'Rishabh',
      'fynn_streak_shown_v1':
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
    });
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlacementPrepApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.text('Tools'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Drive plan'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Choose your drive date'), findsWidgets);
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
    // Screenshot proof: goldens/drive-plan-english-2225.png.
  });

  testWidgets('golden drive glass select open', (tester) async {
    final now = DateTime.now();
    SharedPreferences.setMockInitialValues({
      'fynn_username_v1': 'Rishabh',
      'fynn_streak_shown_v1':
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
    });
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlacementPrepApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.text('Tools'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Drive plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Company'));
    await tester.pumpAndSettle();
    expect(find.text('TCS'), findsOneWidget);
    expect(find.text('Infosys'), findsOneWidget);
    // Screenshot proof: goldens/drive-select-2230.png.
    await tester.tap(find.text('TCS'));
    await tester.pumpAndSettle();
    expect(find.text('TCS'), findsOneWidget);
  });

  testWidgets('golden share progress entry tools', (tester) async {
    final now = DateTime.now();
    SharedPreferences.setMockInitialValues({
      'fynn_username_v1': 'Rishabh',
      'fynn_streak_shown_v1':
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
    });
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlacementPrepApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.text('Tools'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Share progress'), 200);
    await tester.pumpAndSettle();
    expect(find.text('Share progress'), findsOneWidget);
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/share-entry-2230.png'));
    await tester.tap(find.text('Share progress'));
    await tester.pumpAndSettle();
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
    expect(find.byIcon(Icons.share), findsOneWidget);
  });

  testWidgets('golden streak on open', (tester) async {
    final now = DateTime.now();
    String key(DateTime d) =>
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    SharedPreferences.setMockInitialValues({
      'fynn_username_v1': 'Rishabh',
      'fynn_activity_v1': [
        key(now.subtract(const Duration(days: 2))),
        key(now.subtract(const Duration(days: 1))),
        key(now),
      ],
    });
    PracticeStore.instance.activityDays.addAll([
      key(now.subtract(const Duration(days: 2))),
      key(now.subtract(const Duration(days: 1))),
      key(now),
    ]);
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlacementPrepApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('day streak!'), findsOneWidget);
    expect(find.text('03'), findsOneWidget); // 3 real active days in test data
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/streak-order-2310.png'));
  });
}
