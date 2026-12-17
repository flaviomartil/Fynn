import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Tiny store for finished full-mock results. No ChangeNotifier: the
/// scorecard reads the last results once via [lastResults].
class MockResults {
  MockResults._();

  static const _resultsKey = 'fynn_mock_results_v1';
  static const _lifetimeDoneKey = 'fynn_mocks_done_v1';
  static const _bestAverageKey = 'fynn_mock_best_v1';

  /// Saves one finished mock. [average] is the mean of the rated answers
  /// (skipped questions are not counted), [total] is the question count,
  /// [mode] is 'Mixed' or the section name.
  /// [counted] is false for skip-heavy mocks (under half rated): the
  /// result still shows in history but earns no XP or badges.
  static Future<void> recordResult({
    required double average,
    required int total,
    required String mode,
    bool counted = true,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await _ensureLifetimeCounters(prefs);
    final entries = prefs.getStringList(_resultsKey) ?? const <String>[];
    final updated = <String>[
      ...entries,
      jsonEncode(<String, dynamic>{
        'date': DateTime.now().toIso8601String(),
        'mode': mode,
        'average': average,
        'total': total,
        'counted': counted,
      }),
    ];
    await prefs.setStringList(_resultsKey, updated);
    if (counted) {
      await prefs.setInt(
          _lifetimeDoneKey, (prefs.getInt(_lifetimeDoneKey) ?? 0) + 1);
      final best = prefs.getDouble(_bestAverageKey) ?? 0;
      if (average > best) await prefs.setDouble(_bestAverageKey, average);
    }
  }

  /// Lifetime counters live outside the history list so XP/badges never
  /// cap or re-lock when old results age out. First load migrates from
  /// the existing history (every old result counted).
  static Future<void> _ensureLifetimeCounters(SharedPreferences prefs) async {
    if (prefs.containsKey(_lifetimeDoneKey)) return;
    final entries = prefs.getStringList(_resultsKey) ?? const <String>[];
    var done = 0;
    var best = 0.0;
    for (final entry in entries) {
      final decoded = _tryDecode(entry);
      if (decoded == null) continue;
      if (decoded['counted'] == false) continue;
      done++;
      final average = (decoded['average'] as num? ?? 0).toDouble();
      if (average > best) best = average;
    }
    await prefs.setInt(_lifetimeDoneKey, done);
    await prefs.setDouble(_bestAverageKey, best);
  }

  static Map<String, dynamic>? _tryDecode(String entry) {
    try {
      final decoded = jsonDecode(entry);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null; // One corrupt entry must never break the level screen.
    }
  }

  static Future<int> lifetimeMocksDone() async {
    final prefs = await SharedPreferences.getInstance();
    await _ensureLifetimeCounters(prefs);
    return prefs.getInt(_lifetimeDoneKey) ?? 0;
  }

  static Future<double> bestMockAverage() async {
    final prefs = await SharedPreferences.getInstance();
    await _ensureLifetimeCounters(prefs);
    return prefs.getDouble(_bestAverageKey) ?? 0;
  }

  /// Progress reset: history and lifetime counters go together.
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_resultsKey);
    await prefs.remove(_lifetimeDoneKey);
    await prefs.remove(_bestAverageKey);
  }

  /// Newest first, at most [limit] entries. Each entry has keys
  /// 'date' (ISO string), 'mode', 'average', 'total'.
  static Future<List<Map<String, dynamic>>> lastResults({int limit = 5}) async {
    final prefs = await SharedPreferences.getInstance();
    final entries = prefs.getStringList(_resultsKey) ?? const <String>[];
    final results = <Map<String, dynamic>>[];
    for (final entry in entries.reversed) {
      final decoded = _tryDecode(entry);
      if (decoded != null) results.add(decoded);
      if (results.length >= limit) break;
    }
    return results;
  }
}
