import 'package:flutter/material.dart';

import '../data/question_bank.dart';
import '../screens/plan_screen.dart';
import '../screens/question_bank_screen.dart';
import '../screens/streak_screens.dart';
import 'question_of_day.dart';

/// Global navigator so a tapped system notification can open the
/// exact thing it is about, even from outside the widget tree.
final fynnNavigatorKey = GlobalKey<NavigatorState>();

/// Payload routes: 'qod', 'streak', 'drive', 'reminder:q123',
/// 'weak', 'weekly'. Unknown payloads do nothing.
void openNotificationPayload(String? payload) {
  final navigator = fynnNavigatorKey.currentState;
  if (navigator == null || payload == null) return;
  void push(String name, Widget screen) => navigator.push(
      MaterialPageRoute<void>(
          settings: RouteSettings(name: name), builder: (_) => screen));
  if (payload == 'qod') {
    push('question_detail',
        QuestionDetailScreen(question: questionOfTheDay()));
  } else if (payload == 'streak' || payload == 'weekly') {
    push('quests', const QuestsScreen());
  } else if (payload == 'drive') {
    push('drive_plan', const DrivePlanScreen());
  } else if (payload == 'weak') {
    push(
        'questions',
        const QuestionBankScreen(
            title: 'Questions', showBackButton: true, showSections: true));
  } else if (payload.startsWith('reminder:')) {
    final id = payload.substring('reminder:'.length);
    for (final q in placementQuestions.where((q) => q.id == id)) {
      push('question_detail', QuestionDetailScreen(question: q));
    }
  }
}
