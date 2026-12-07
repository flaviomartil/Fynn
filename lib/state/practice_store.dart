import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PracticeStore extends ChangeNotifier {
  PracticeStore._();
  static final instance = PracticeStore._();

  static const _bookmarksKey = 'fynn_bookmarks_v1';
  static const _doneKey = 'fynn_done_v1';
  static const _reviseKey = 'fynn_revise_v1';
  static const _activityKey = 'fynn_activity_v1';

  final Set<String> bookmarks = {};
  final Set<String> done = {};
  final Set<String> revise = {};
  // Days the app was opened, stored as 'yyyy-MM-dd' keys.
  // Drives the daily activity graph on the home screen.
  final Set<String> activityDays = {};

  static String dateKey(DateTime day) =>
      '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

  static DateTime? parseKey(String key) => DateTime.tryParse(key);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    bookmarks
      ..clear()
      ..addAll(prefs.getStringList(_bookmarksKey) ?? const []);
    done
      ..clear()
      ..addAll(prefs.getStringList(_doneKey) ?? const []);
    revise
      ..clear()
      ..addAll(prefs.getStringList(_reviseKey) ?? const []);
    activityDays
      ..clear()
      ..addAll(prefs.getStringList(_activityKey) ?? const []);
  }

  bool openedOn(DateTime day) => activityDays.contains(dateKey(day));

  /// Record today's app open. Returns true when today was added.
  Future<bool> recordAppOpen() async {
    final key = dateKey(DateTime.now());
    if (!activityDays.add(key)) return false;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_activityKey, activityDays.toList());
    return true;
  }

  DateTime? get lastOpenDate {
    DateTime? last;
    for (final key in activityDays) {
      final day = parseKey(key);
      if (day != null && (last == null || day.isAfter(last))) last = day;
    }
    return last;
  }

  int get daysSinceLastOpen {
    final last = lastOpenDate;
    if (last == null) return 0;
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day)
        .difference(DateTime(last.year, last.month, last.day))
        .inDays;
  }

  int openedCountInMonth(int year, int month) {
    var count = 0;
    for (final key in activityDays) {
      final day = parseKey(key);
      if (day != null && day.year == year && day.month == month) count++;
    }
    return count;
  }

  int openedCountBetween(DateTime from, DateTime to) {
    final start = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day);
    var count = 0;
    for (final key in activityDays) {
      final day = parseKey(key);
      if (day != null && !day.isBefore(start) && !day.isAfter(end)) count++;
    }
    return count;
  }

  /// Consecutive-day streak ending today (or yesterday, when today is not opened yet).
  int get currentStreak {
    var streak = 0;
    var day = DateTime.now();
    if (!openedOn(day)) day = day.subtract(const Duration(days: 1));
    while (openedOn(day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  static int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

  Future<void> toggleBookmark(String id) async {
    bookmarks.contains(id) ? bookmarks.remove(id) : bookmarks.add(id);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_bookmarksKey, bookmarks.toList());
  }

  Future<void> toggleDone(String id) async {
    done.contains(id) ? done.remove(id) : done.add(id);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_doneKey, done.toList());
  }

  Future<void> toggleRevise(String id) async {
    revise.contains(id) ? revise.remove(id) : revise.add(id);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_reviseKey, revise.toList());
  }

  Future<void> resetProgress() async {
    done.clear();
    revise.clear();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_doneKey);
    await prefs.remove(_reviseKey);
  }
}
