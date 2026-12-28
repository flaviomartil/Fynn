import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynn_placement_prep/data/question_bank.dart';
import 'package:fynn_placement_prep/screens/question_bank_screen.dart';
import 'package:fynn_placement_prep/screens/voice_mock_screen.dart';
import 'package:fynn_placement_prep/state/practice_store.dart';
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

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('golden bookmark zip exact empty page', (tester) async {
    SharedPreferences.setMockInitialValues({});
    PracticeStore.instance.bookmarks.clear();
    phone(tester);
    await tester.pumpWidget(const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: QuestionBankScreen(title: 'Bookmarks', onlyBookmarks: true),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Bookmarks'), findsOneWidget);
    expect(find.text('0 QUESTIONS'), findsOneWidget);
    expect(find.text('No matching questions'), findsOneWidget);
    expect(find.text('Reset filters'), findsOneWidget);
    expect(find.text('Browse questions'), findsOneWidget);
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/bookmark-zip-0037.png'));
  });

  testWidgets('bookmarks list real data, search and difficulty filter',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = PracticeStore.instance;
    final picked = [
      placementQuestions.firstWhere((q) => q.difficulty == 'easy'),
      placementQuestions.firstWhere((q) => q.difficulty == 'hard'),
    ];
    store.bookmarks
      ..clear()
      ..addAll(picked.map((q) => q.id));
    addTearDown(store.bookmarks.clear);
    phone(tester);
    await tester.pumpWidget(const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: QuestionBankScreen(title: 'Bookmarks', onlyBookmarks: true),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('2 QUESTIONS'), findsOneWidget);
    expect(find.text(picked[0].question), findsOneWidget);
    expect(find.text(picked[1].question), findsOneWidget);
    // Difficulty chip filters to the hard bookmark only.
    await tester.tap(find.text('Hard'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(picked[0].question), findsNothing);
    expect(find.text(picked[1].question), findsOneWidget);
    // Search with no match shows the zip empty card; reset restores.
    await tester.enterText(find.byType(TextField), 'zzz-no-match');
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('No matching questions'), findsOneWidget);
    await tester.tap(find.text('Reset filters'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(picked[0].question), findsOneWidget);
  });

  testWidgets('golden voice mock zip exact page', (tester) async {
    phone(tester);
    final question = placementQuestions.firstWhere((q) =>
        q.question == 'How does the frontend communicate with the backend?');
    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      home: VoiceMockScreen(initialQuestion: question),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Voice mock'), findsOneWidget);
    expect(find.text('Projects & Resume'), findsOneWidget);
    expect(find.text('medium'), findsOneWidget);
    expect(find.text(question.question), findsOneWidget);
    expect(find.text('00:00 / 01:30'), findsOneWidget);
    expect(find.text('Tap the mic and answer out loud (aim: 60–90 sec)'),
        findsOneWidget);
    expect(find.text('Reveal model answer'), findsOneWidget);
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/voice-zip-0037.png'));
    // Reveal shows the real model answer with language toggle.
    await tester.tap(find.text('Reveal model answer'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('MODEL ANSWER'), findsOneWidget);
    expect(find.text('Hide model answer'), findsOneWidget);
    expect(find.textContaining('REST API'), findsWidgets);
  });
}
