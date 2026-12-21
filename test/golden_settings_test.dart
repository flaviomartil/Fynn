import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynn_placement_prep/app.dart';
import 'package:fynn_placement_prep/screens/mock_interview_screen.dart';
import 'package:fynn_placement_prep/data/question_bank.dart';
import 'package:fynn_placement_prep/screens/question_bank_screen.dart';
import 'package:fynn_placement_prep/screens/resume_screen.dart';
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
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlacementPrepApp());
    // Splash (2.6s) finishes, home appears.
    await tester.pump(const Duration(seconds: 3));
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/home-rules-1033.png'));
    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Banners and sounds'), findsNothing);
    expect(find.text('Test notification bhejo'), findsNothing);
    expect(find.text('Black & silver theme'), findsNothing);
    expect(find.text('Share Fynn'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('Fynn v1.5.0'), findsOneWidget);
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/settings-rules-1031.png'));
  });

  testWidgets('golden questions rules', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlacementPrepApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.byIcon(Icons.quiz_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Explore sections'), findsOneWidget);
    expect(find.text('Search questions'), findsOneWidget);
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/questions-rules-1035.png'));
  });

  testWidgets('golden mock glass checkbox', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
        const MaterialApp(home: FullMockInterviewScreen()));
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
    SharedPreferences.setMockInitialValues({});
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
        matchesGoldenFile('goldens/question-remind-1042.png'));
  });

  testWidgets('golden glass search', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(
        home: QuestionBankScreen(
            title: 'Questions',
            showBackButton: false,
            showSections: true,
            initialSearch: 'sql')));
    await tester.pumpAndSettle();
    expect(find.text('Sections'), findsOneWidget);
    expect(find.text('Companies'), findsOneWidget);
    expect(find.text('Questions'), findsWidgets);
    expect(find.text('BEST MATCH'), findsOneWidget);
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/search-glass-1043.png'));
  });
}
