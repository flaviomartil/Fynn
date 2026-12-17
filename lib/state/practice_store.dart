import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/question_bank.dart';
import 'mock_results.dart';

class PracticeStore extends ChangeNotifier {
  PracticeStore._();
  static final instance = PracticeStore._();

  static const _bookmarksKey = 'fynn_bookmarks_v1';
  static const _doneKey = 'fynn_done_v1';
  static const _reviseKey = 'fynn_revise_v1';
  static const _activityKey = 'fynn_activity_v1';
  static const _revisionKey = 'fynn_revision_v1';

  final Set<String> bookmarks = {};
  final Set<String> done = {};
  final Set<String> revise = {};
  // Days the app was opened, stored as 'yyyy-MM-dd' keys.
  // Drives the daily activity graph on the home screen.
  final Set<String> activityDays = {};

  // Spaced-repetition-lite queue: question id -> entry. Wrong/skipped in
  // mock or quiz, or manually marked revise, lands here due tomorrow.
  // Reviewed right: +3 days, then +7 days, then it leaves the queue.
  final Map<String, RevisionEntry> revisionQueue = {};

  static String dateKey(DateTime day) =>
      '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

  static DateTime? parseKey(String key) => DateTime.tryParse(key);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    // Drop stale IDs (bank edits, downgrades) so counts can never
    // exceed the bank size.
    final validIds = placementQuestions.map((q) => q.id).toSet();
    bookmarks
      ..clear()
      ..addAll((prefs.getStringList(_bookmarksKey) ?? const [])
          .where(validIds.contains));
    done
      ..clear()
      ..addAll(
          (prefs.getStringList(_doneKey) ?? const []).where(validIds.contains));
    revise
      ..clear()
      ..addAll((prefs.getStringList(_reviseKey) ?? const [])
          .where(validIds.contains));
    activityDays
      ..clear()
      ..addAll(prefs.getStringList(_activityKey) ?? const []);
    revisionQueue.clear();
    final rawRevision = prefs.getString(_revisionKey);
    if (rawRevision != null) {
      try {
        final decoded = jsonDecode(rawRevision) as Map<String, dynamic>;
        decoded.forEach((id, value) {
          final entry = value as Map<String, dynamic>;
          revisionQueue[id] = RevisionEntry(
            dueKey: entry['due'] as String,
            stage: entry['stage'] as int,
          );
        });
      } catch (_) {
        // Corrupt queue data must never block app start.
        revisionQueue.clear();
      }
    }
  }

  Future<void> _saveRevision() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _revisionKey,
      jsonEncode({
        for (final e in revisionQueue.entries)
          e.key: {'due': e.value.dueKey, 'stage': e.value.stage},
      }),
    );
  }

  /// Days until the next review after a correct revision at [stage].
  /// Stage 0 (just added) -> 3, stage 1 -> 7, stage 2 -> done (null).
  static int? revisionGapDays(int stage) =>
      stage == 0 ? 3 : stage == 1 ? 7 : null;

  static String _dayKey(DateTime day, int addDays) =>
      dateKey(DateTime(day.year, day.month, day.day + addDays));

  /// Add (or reset) a question in the revision queue, due tomorrow.
  Future<void> enqueueRevision(String id, {DateTime? now}) async {
    revisionQueue[id] =
        RevisionEntry(dueKey: _dayKey(now ?? DateTime.now(), 1), stage: 0);
    notifyListeners();
    await _saveRevision();
  }

  Future<void> removeRevision(String id) async {
    if (revisionQueue.remove(id) == null) return;
    notifyListeners();
    await _saveRevision();
  }

  /// Ids due today or overdue, oldest due first.
  List<String> dueRevisionIds({DateTime? now}) {
    final today = dateKey(now ?? DateTime.now());
    final due = revisionQueue.entries
        .where((e) => e.value.dueKey.compareTo(today) <= 0)
        .toList()
      ..sort((a, b) => a.value.dueKey.compareTo(b.value.dueKey));
    return due.map((e) => e.key).toList(growable: false);
  }

  int get dueRevisionCount => dueRevisionIds().length;

  /// Reviewed correctly: push to the next stage, or finish the queue.
  Future<void> markRevisionGotIt(String id, {DateTime? now}) async {
    final entry = revisionQueue[id];
    if (entry == null) return;
    final gap = revisionGapDays(entry.stage);
    if (gap == null) {
      revisionQueue.remove(id);
      revise.remove(id);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_reviseKey, revise.toList());
    } else {
      revisionQueue[id] = RevisionEntry(
        dueKey: _dayKey(now ?? DateTime.now(), gap),
        stage: entry.stage + 1,
      );
    }
    notifyListeners();
    await _saveRevision();
  }

  /// Still weak: back to stage 0, due tomorrow.
  Future<void> markRevisionStillWeak(String id, {DateTime? now}) =>
      enqueueRevision(id, now: now);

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
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    for (final key in activityDays) {
      final day = parseKey(key);
      if (day != null &&
          day.year == year &&
          day.month == month &&
          !day.isAfter(today)) {
        count++;
      }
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
    final now = DateTime.now();
    // Calendar-date steps, not 24h steps, so DST can never skip a date.
    var day = DateTime(now.year, now.month, now.day);
    if (!openedOn(day)) day = DateTime(day.year, day.month, day.day - 1);
    while (openedOn(day)) {
      streak++;
      day = DateTime(day.year, day.month, day.day - 1);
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
    final marking = !revise.contains(id);
    marking ? revise.add(id) : revise.remove(id);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_reviseKey, revise.toList());
    // Manually marked revise questions join the spaced queue; unmarking
    // takes them out again.
    if (marking) {
      await enqueueRevision(id);
    } else {
      await removeRevision(id);
    }
  }

  Future<void> resetProgress() async {
    done.clear();
    revise.clear();
    revisionQueue.clear();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_doneKey);
    await prefs.remove(_reviseKey);
    await prefs.remove(_revisionKey);
    // XP counters reset with progress, else level survives a "reset".
    await prefs.remove('fynn_quiz_done_v1');
    await MockResults.clearAll();
  }
}

class RevisionEntry {
  const RevisionEntry({required this.dueKey, required this.stage});

  /// 'yyyy-MM-dd' day this question is next due.
  final String dueKey;

  /// 0 = newly queued, 1 = passed once (+3d), 2 = passed twice (+7d).
  final int stage;
}
