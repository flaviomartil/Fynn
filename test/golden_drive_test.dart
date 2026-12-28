import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynn_placement_prep/screens/plan_screen.dart';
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

  testWidgets('golden drive plan zip exact, English only', (tester) async {
    final drive = DateTime.now().add(const Duration(days: 6));
    SharedPreferences.setMockInitialValues({
      'fynn_drive_company_v1': 'tcs',
      'fynn_drive_date_v1': PracticeStore.dateKey(drive),
    });
    final store = PracticeStore.instance;
    store.revise
      ..clear()
      ..addAll(['q1', 'q2', 'q3']);
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: DrivePlanScreen(),
    ));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Drive plan'), findsOneWidget);
    expect(find.text('PLAN ACTIVE'), findsOneWidget);
    expect(find.textContaining('Day-wise Plan'), findsOneWidget);
    expect(find.text('7/3/1 REMINDER ON'), findsOneWidget);
    // No Hinglish UI copy anywhere on this screen.
    for (final bad in ['bhai', 'chun', 'atke', 'TERE', 'Din-wise', 'sawal']) {
      expect(find.textContaining(bad), findsNothing, reason: bad);
    }
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/drive-exact-0109.png'));
  });
}
