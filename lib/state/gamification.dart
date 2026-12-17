import 'package:shared_preferences/shared_preferences.dart';

import 'mock_results.dart';
import 'practice_store.dart';

/// Gamification: XP, levels and badges — all computed from stored state,
/// never incremented on tap, so nothing can be double-counted.
///
/// XP formula: questions done x 10 + quizzes finished x 20 + mocks done x 30.
/// Levels: 1 Beginner (0-99), 2 Learner (100-299), 3 Practitioner (300-599),
/// 4 Pro (600-999), 5 Interview Ready (1000+).
class Gamification {
  Gamification._();

  static const _quizzesDoneKey = 'fynn_quiz_done_v1';
  static const _bestKey = 'fynn_aptitude_best_v1';

  // XP at which each level starts (index = level - 1).
  static const _levelStarts = <int>[0, 100, 300, 600, 1000];
  static const _levelNames = <String>['Beginner', 'Learner', 'Practitioner', 'Pro', 'Interview Ready'];

  /// XP rule: a mock/quiz counts only when at least half was actually
  /// answered (rated in mock, correct in quiz). Skip-all earns nothing.
  static bool countsForXp(int answered, int total) =>
      total > 0 && answered * 2 >= total;

  static Future<int> quizzesDone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_quizzesDoneKey) ?? 0;
  }

  static Future<int> mocksDone() => MockResults.lifetimeMocksDone();

  static Future<int> totalXp() async {
    final done = PracticeStore.instance.done.length;
    final quizzes = await quizzesDone();
    final mocks = await mocksDone();
    return done * 10 + quizzes * 20 + mocks * 30;
  }

  static int levelForXp(int xp) {
    if (xp >= 1000) return 5;
    if (xp >= 600) return 4;
    if (xp >= 300) return 3;
    if (xp >= 100) return 2;
    return 1;
  }

  static String levelName(int level) => _levelNames[(level - 1).clamp(0, _levelNames.length - 1)];

  /// XP earned inside the current level (0 at the level's start).
  static int xpIntoLevel(int xp) => xp - _levelStarts[levelForXp(xp) - 1];

  /// XP still needed to reach the next level (0 at max level 5).
  static int xpForNextLevel(int xp) {
    final level = levelForXp(xp);
    if (level >= 5) return 0;
    return _levelStarts[level] - xp;
  }

  /// Total XP span of a level (0 at max level 5). Progress bar denominator.
  static int levelSpan(int level) {
    if (level >= 5) return 0;
    return _levelStarts[level] - _levelStarts[level - 1];
  }

  static Future<List<GamificationBadge>> badges() async {
    final store = PracticeStore.instance;
    final prefs = await SharedPreferences.getInstance();
    final best = _parseBest(prefs.getStringList(_bestKey) ?? const []);
    final mocks = await MockResults.lifetimeMocksDone();
    final mockStar = await MockResults.bestMockAverage() >= 4.5;
    return <GamificationBadge>[
      GamificationBadge(id: 'streak7', name: '7-Day Streak', howToUnlock: 'Open the app 7 days in a row', icon: 'flame', unlocked: store.currentStreak >= 7),
      GamificationBadge(id: 'streak30', name: '30-Day Streak', howToUnlock: 'Open the app 30 days in a row', icon: 'flame', unlocked: store.currentStreak >= 30),
      GamificationBadge(id: 'questions100', name: 'Century', howToUnlock: 'Mark 100 questions done', icon: 'target', unlocked: store.done.length >= 100),
      GamificationBadge(id: 'firstMock', name: 'First Mock', howToUnlock: 'Finish your first full mock interview', icon: 'mic', unlocked: mocks > 0),
      GamificationBadge(id: 'mockStar', name: 'Mock Star', howToUnlock: 'Score 4.5 or more in a full mock', icon: 'star', unlocked: mockStar),
      GamificationBadge(id: 'quizPerfect', name: 'Perfect 10', howToUnlock: 'Score 10/10 in any aptitude quiz', icon: 'trophy', unlocked: best.values.any((score) => score == 10)),
    ];
  }

  static Map<String, int> _parseBest(List<String> entries) {
    final best = <String, int>{};
    for (final entry in entries) {
      final parts = entry.split(':');
      if (parts.length != 2) continue;
      final score = int.tryParse(parts[1]);
      if (score != null) best[parts[0]] = score;
    }
    return best;
  }
}

class GamificationBadge {
  const GamificationBadge({required this.id, required this.name, required this.howToUnlock, required this.icon, required this.unlocked});
  final String id;
  final String name;
  final String howToUnlock;
  // Icon key the screen maps to an IconData: 'flame' | 'target' | 'mic' | 'star' | 'trophy'.
  final String icon;
  final bool unlocked;
}
