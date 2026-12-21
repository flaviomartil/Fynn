import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'features/question_packs.dart';
import 'state/cloud_backup.dart';
import 'state/notifications.dart';
import 'state/practice_store.dart';
import 'state/question_of_day.dart';
import 'state/user_data.dart';

// Firebase config arrives as --dart-define values from CI secrets.
// Empty defines (local builds, tests) mean no analytics — the app must
// never crash or block startup when they are absent.
const _firebaseApiKey = String.fromEnvironment('FIREBASE_API_KEY');
const _firebaseAppId = String.fromEnvironment('FIREBASE_APP_ID');
const _firebaseMessagingSenderId =
    String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
const _firebaseProjectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
const _firebaseStorageBucket =
    String.fromEnvironment('FIREBASE_STORAGE_BUCKET');

/// Initializes Firebase Analytics from --dart-define config and returns a
/// navigator observer for automatic screen tracking. Returns null when no
/// config is present or init fails. Never throws, never blocks startup.
/// Same Firebase app also powers optional Google login + cloud
/// backup (lib/state/cloud_backup.dart); without config both stay off.
Future<FirebaseAnalyticsObserver?> _setupAnalytics() async {
  if (_firebaseApiKey.isEmpty) return null;
  try {
    await Firebase.initializeApp(
      options: FirebaseOptions(
        apiKey: _firebaseApiKey,
        appId: _firebaseAppId,
        messagingSenderId: _firebaseMessagingSenderId,
        projectId: _firebaseProjectId,
        storageBucket:
            _firebaseStorageBucket.isEmpty ? null : _firebaseStorageBucket,
      ),
    );
    // The home screen is the initial route, never pushed, so the observer
    // never sees it — log it once here so it appears in Analytics too.
    final analytics = FirebaseAnalytics.instance;
    await analytics.logScreenView(screenName: 'home');
    return FirebaseAnalyticsObserver(analytics: analytics);
  } catch (_) {
    return null;
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Analytics must never delay first frame; store load must never
  // black-screen the app if prefs fail.
  final analyticsObserver = await _setupAnalytics()
      .timeout(const Duration(seconds: 3), onTimeout: () => null);
  // Optional cloud backup account state (no-op without Firebase config).
  CloudBackup.refreshStatus();
  try {
    // Update safety: restore any user key an update dropped, snapshot
    // the rest. Runs before anything reads user data.
    await DataGuard.guardOnStartup();
    await UserProfile.load();
    await QuestionPackStore.instance.load();
    await PracticeStore.instance.load();
    await PracticeStore.instance.recordAppOpen();
  } catch (_) {}
  await scheduleQuestionOfDayNotifications();
  await scheduleEngagementNotifications();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Color(0xFF050505),
    systemNavigationBarColor: Color(0xFF050505),
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(PlacementPrepApp(analyticsObserver: analyticsObserver));
}
