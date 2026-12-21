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
            '${Platform.environment['HOME']}/workspace/flutter-sdk/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf')
        .readAsBytesSync())))
    ..addFont(Future.value(ByteData.sublistView(File(
            '${Platform.environment['HOME']}/workspace/flutter-sdk/bin/cache/artifacts/material_fonts/Roboto-Bold.ttf')
        .readAsBytesSync())));
  await roboto.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.sublistView(File(
            '${Platform.environment['HOME']}/workspace/flutter-sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf')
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
    expect(find.text('Fynn v1.6.0'), findsOneWidget);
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
    expect(find.text('Bookmark'), findsOneWidget);
    expect(find.text('Mark done'), findsOneWidget);
    expect(find.text('Revise later'), findsOneWidget);
    expect(find.text('Remind me'), findsOneWidget);
    // Two columns: every button same width and height, aligned.
    final sizes = [
      for (final label in [
        'Bookmark',
        'Mark done',
        'Revise later',
        'Remind me'
      ])
        tester.getSize(find.byKey(ValueKey('detail-button-$label'))),
    ];
    expect(sizes.toSet(), hasLength(1));
    expect(sizes.first.height, 36);
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/detail-buttons-2042.png'));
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
    expect(find.text('10 TOOLS'), findsOneWidget);
    expect(find.text('PRACTICE'), findsOneWidget);
    expect(find.text('Full mock interview'), findsOneWidget);
    expect(find.text('Goals & streak'), findsOneWidget);
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/tools-zip-2047.png'));
  });
}
