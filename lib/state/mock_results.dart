import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Tiny store for finished full-mock results. No ChangeNotifier: the
/// scorecard reads the last results once via [lastResults].
class MockResults {
  MockResults._();

  static const _resultsKey = 'fynn_mock_results_v1';

  /// Saves one finished mock. [average] is the mean of the rated answers
  /// (skipped questions are not counted), [total] is the question count,
  /// [mode] is 'Mixed' or the section name.
  static Future<void> recordResult({
    required double average,
    required int total,
    required String mode,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final entries = prefs.getStringList(_resultsKey) ?? const <String>[];
    final updated = <String>[
      ...entries,
      jsonEncode(<String, dynamic>{
        'date': DateTime.now().toIso8601String(),
        'mode': mode,
        'average': average,
        'total': total,
      }),
    ];
    await prefs.setStringList(_resultsKey, updated);
  }

  /// Newest first, at most [limit] entries. Each entry has keys
  /// 'date' (ISO string), 'mode', 'average', 'total'.
  static Future<List<Map<String, dynamic>>> lastResults({int limit = 5}) async {
    final prefs = await SharedPreferences.getInstance();
    final entries = prefs.getStringList(_resultsKey) ?? const <String>[];
    final results = <Map<String, dynamic>>[];
    for (final entry in entries.reversed) {
      final decoded = jsonDecode(entry);
      if (decoded is Map<String, dynamic>) results.add(decoded);
      if (results.length >= limit) break;
    }
    return results;
  }
}
