import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fynn_placement_prep/screens/profile_screen.dart';
import 'package:fynn_placement_prep/state/practice_store.dart';
import 'package:fynn_placement_prep/state/user_data.dart';

Future<void> _loadFonts() async {
  final home = Platform.environment['HOME'];
  final roboto = FontLoader('Roboto')
    ..addFont(Future.value(ByteData.sublistView(File(
            '${Platform.environment['FLUTTER_ROOT'] ?? '$home/workspace/flutter-sdk'}/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf')
        .readAsBytesSync())))
    ..addFont(Future.value(ByteData.sublistView(File(
            '${Platform.environment['FLUTTER_ROOT'] ?? '$home/workspace/flutter-sdk'}/bin/cache/artifacts/material_fonts/Roboto-Bold.ttf')
        .readAsBytesSync())));
  await roboto.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.sublistView(File(
            '${Platform.environment['FLUTTER_ROOT'] ?? '$home/workspace/flutter-sdk'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf')
        .readAsBytesSync())));
  await icons.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_loadFonts);

  testWidgets('profile page golden + fields persist', (tester) async {
    SharedPreferences.setMockInitialValues({
      UserProfile.usernameKey: 'Rishabh',
      UserProfile.emailKey: 'rishabh@example.com',
      UserProfile.collegeKey: 'GLA University',
      UserProfile.branchKey: 'CSE',
      UserProfile.yearKey: '2nd year',
      UserProfile.linkedinKey: 'linkedin.com/in/rishabh',
      UserProfile.githubKey: 'github.com/rishabh',
      UserProfile.memberSinceKey: '2026-12-01T00:00:00.000',
    });
    await UserProfile.load();
    await PracticeStore.instance.load();
    tester.view.physicalSize = const Size(756, 1900);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await tester.pumpWidget(const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ProfileScreen(),
      ));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
    expect(find.text('Profile'), findsOneWidget);
    expect(find.byIcon(Icons.qr_code_2_rounded), findsNothing);
    expect(find.text('Open to Internships'), findsNothing);
    expect(find.text('College'), findsOneWidget);
    expect(find.text('Branch'), findsOneWidget);
    expect(find.text('Details'), findsOneWidget);
    await tester.tap(find.text('Links'));
    await tester.pump();
    expect(find.text('LinkedIn'), findsOneWidget);
    expect(find.text('GitHub'), findsOneWidget);
    await tester.tap(find.text('Details'));
    await tester.pump();
    expect(find.text('Save profile'), findsOneWidget);
    expect(find.byIcon(Icons.edit_outlined), findsNWidgets(4));
    final usernameField = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Rishabh'));
    expect(usernameField.readOnly, isTrue);
    await expectLater(find.byType(ProfileScreen),
        matchesGoldenFile('goldens/profile-noqr-2020.png'));
    await tester.tap(find.byKey(const ValueKey('edit-Username')));
    await tester.pump();
    final editingField = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Rishabh'));
    expect(editingField.readOnly, isFalse);
    expect(editingField.focusNode!.hasFocus, isTrue);
  });

  test('profile fields backup-covered', () async {
    SharedPreferences.setMockInitialValues({
      UserProfile.collegeKey: 'GLA University',
      UserProfile.linkedinKey: 'linkedin.com/in/rishabh',
      UserProfile.githubKey: 'github.com/rishabh',
    });
    await DataGuard.writeBackup();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(UserProfile.collegeKey);
    await prefs.remove(UserProfile.linkedinKey);
    await prefs.remove(UserProfile.githubKey);
    await DataGuard.restoreMissing();
    expect(prefs.getString(UserProfile.collegeKey), 'GLA University');
    expect(prefs.getString(UserProfile.githubKey), 'github.com/rishabh');
  });

  testWidgets('profile avatars 5 selectable + persist', (tester) async {
    SharedPreferences.setMockInitialValues({
      UserProfile.usernameKey: 'Rishabh',
      UserProfile.memberSinceKey: '2026-12-01T00:00:00.000',
    });
    await UserProfile.load();
    await PracticeStore.instance.load();
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await tester.pumpWidget(const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ProfileScreen(),
      ));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
    await tester.tapAt(const Offset(76, 150));
    await tester.pumpAndSettle();
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
    expect(find.text('Choose your avatar'), findsOneWidget);
    for (final label in [
      'Cool Cat',
      'Coder Fox',
      'Grad Owl',
      'Green Cat',
      'Legend Cat'
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/profile-avatars-2209.png'));
    await tester.tap(find.text('Legend Cat'));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(UserProfile.avatarKey), 'cat5');
    expect(UserProfile.avatar.value, 'cat5');
  });
}
