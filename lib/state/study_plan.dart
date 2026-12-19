import 'package:shared_preferences/shared_preferences.dart';

import '../data/companies.dart';
import '../data/question_bank.dart';
import 'practice_store.dart';

/// Weak-topic detection + drive plan. Fully offline, on-device only.
///
/// Weak score per section = revise marks x2 + revision-queue entries x3
/// - done questions. Sections never touched score 0 and are not "weak",
/// they are just unstarted — only sections with real struggle signals
/// (revise/queue) can rank as weak.
class WeakTopic {
  const WeakTopic(this.sectionIndex, this.score, this.struggling);
  final int sectionIndex;
  final int score;

  /// Questions currently marked revise or sitting in the revision queue.
  final int struggling;
  String get name => placementSections[sectionIndex].name;
}

List<WeakTopic> weakTopics(PracticeStore store, {int limit = 3}) {
  final byId = {for (final q in placementQuestions) q.id: q};
  final scores = <int, int>{};
  final struggling = <int, int>{};
  void bump(String id, int points, bool isStruggle) {
    final q = byId[id];
    if (q == null) return;
    final section = int.parse(q.section);
    scores[section] = (scores[section] ?? 0) + points;
    if (isStruggle) struggling[section] = (struggling[section] ?? 0) + 1;
  }

  for (final id in store.revise) {
    bump(id, 2, true);
  }
  for (final id in store.revisionQueue.keys) {
    bump(id, 3, true);
  }
  for (final id in store.done) {
    bump(id, -1, false);
  }
  final topics = [
    for (final e in scores.entries)
      if ((struggling[e.key] ?? 0) > 0 && e.value > 0)
        WeakTopic(e.key, e.value, struggling[e.key]!),
  ]..sort((a, b) => b.score.compareTo(a.score));
  return topics.take(limit).toList(growable: false);
}

class PlanDay {
  const PlanDay(this.date, this.questionIds, this.focus);
  final DateTime date;
  final List<String> questionIds;

  /// Short label: company set, weak topic name, or 'Revision'.
  final String focus;
}

/// Day-wise plan from today until [driveDate] (exclusive of drive day,
/// which is for rest + HR basics). Company questions first, then weak
/// sections, then revision-queue questions. Deterministic, no repeats,
/// already-done questions skipped. Caps at 15 questions/day; extra
/// questions roll into earlier days only if the window is short.
List<PlanDay> buildDrivePlan({
  required CompanyPrep company,
  required DateTime driveDate,
  required PracticeStore store,
  DateTime? now,
}) {
  final today = now ?? DateTime.now();
  final start = DateTime(today.year, today.month, today.day);
  final drive = DateTime(driveDate.year, driveDate.month, driveDate.day);
  var days = drive.difference(start).inDays;
  if (days < 1) days = 1;
  if (days > 60) days = 60;

  final seen = <String>{};
  final pool = <(String, String)>[]; // (id, focus)
  void add(String id, String focus) {
    if (store.done.contains(id) || !seen.add(id)) return;
    pool.add((id, focus));
  }

  for (final id in company.questionIds) {
    add(id, company.name);
  }
  final byId = {for (final q in placementQuestions) q.id: q};
  for (final topic in weakTopics(store, limit: 3)) {
    for (final q in placementQuestions) {
      if (int.parse(q.section) == topic.sectionIndex &&
          q.difficulty != 'hard') {
        add(q.id, topic.name);
      }
    }
  }
  for (final id in store.dueRevisionIds(now: today)) {
    if (byId.containsKey(id)) add(id, 'Revision');
  }
  // Fill remaining room with easy/medium HR + basics so short plans
  // still have a full day, never inventing questions.
  for (final q in placementQuestions) {
    if (pool.length >= days * 15) break;
    if (q.difficulty == 'easy') add(q.id, 'Basics');
  }

  final perDay = (pool.length / days).ceil().clamp(1, 15);
  final plan = <PlanDay>[];
  var cursor = 0;
  for (var d = 0; d < days && cursor < pool.length; d++) {
    final slice = pool.skip(cursor).take(perDay).toList();
    cursor += slice.length;
    plan.add(PlanDay(
      DateTime(start.year, start.month, start.day + d),
      slice.map((e) => e.$1).toList(growable: false),
      slice.first.$2,
    ));
  }
  return plan;
}

/// Saved drive target (company + date) driving the plan screen and
/// countdown notifications.
class DriveTarget {
  const DriveTarget(this.companyId, this.date);
  final String companyId;
  final DateTime date;
  CompanyPrep? get company {
    for (final c in companyPreps) {
      if (c.id == companyId) return c;
    }
    return null;
  }

  int daysLeft({DateTime? now}) {
    final today = now ?? DateTime.now();
    return DateTime(date.year, date.month, date.day)
        .difference(DateTime(today.year, today.month, today.day))
        .inDays;
  }
}

class DriveTargetStore {
  DriveTargetStore._();
  static const _companyKey = 'fynn_drive_company_v1';
  static const _dateKey = 'fynn_drive_date_v1';

  static Future<DriveTarget?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final companyId = prefs.getString(_companyKey);
    final date = DateTime.tryParse(prefs.getString(_dateKey) ?? '');
    if (companyId == null || date == null) return null;
    return DriveTarget(companyId, date);
  }

  static Future<void> save(DriveTarget target) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_companyKey, target.companyId);
    await prefs.setString(_dateKey, PracticeStore.dateKey(target.date));
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_companyKey);
    await prefs.remove(_dateKey);
  }
}
