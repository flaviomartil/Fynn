import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynn_placement_prep/app.dart';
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

  testWidgets('profile icon direct + settings zip exact',
      (tester) async {
    final now = DateTime.now();
    final todayKey =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    SharedPreferences.setMockInitialValues({
      'fynn_username_v1': 'Rishabh_hx',
      'fynn_streak_shown_v1': todayKey,
      'fynn_activity_v1': [todayKey],
    });
    await PracticeStore.instance.load();
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlacementPrepApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 500)));
    await tester.pump();
    // Profile icon/name in header opens Profile directly, no popup.
    await tester.tap(find.text('Rishabh_hx').first);
    await tester.pumpAndSettle();
    expect(find.text('View profile'), findsNothing);
    expect(find.text('Profile'), findsWidgets);
    Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();
    for (final label in [
      'Settings',
      'v1.7.0',
      'APP PREFERENCES',
      'Questions available offline',
      'READY',
      'Daily reminder',
      '20:00',
      'Notifications',
      'Daily goal',
      'Voice mock',
      'Updates',
      'Check for update',
    ]) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/settings-exact-0107.png'));
    // Scroll to bottom sections: reset/share/privacy/version real.
    await tester.drag(find.byType(ListView).last, const Offset(0, -600));
    await tester.pumpAndSettle();
    for (final label in [
      'PROGRESS',
      'Backup & restore',
      'Local JSON progress file',
      'Export',
      'Import',
      'Reset completed and revise marks',
      'ABOUT',
      'Share Fynn',
      'Report a question',
      'Privacy Policy',
      'Fynn v1.7.0',
      'fynn.r1shabh.me',
    ]) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    SharedPreferences.setMockInitialValues({});
    await PracticeStore.instance.load();
  });
}
