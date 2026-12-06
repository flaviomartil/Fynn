import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PracticeStore extends ChangeNotifier {
  PracticeStore._();
  static final instance = PracticeStore._();

  static const _bookmarksKey = 'fynn_bookmarks_v1';
  static const _doneKey = 'fynn_done_v1';
  static const _reviseKey = 'fynn_revise_v1';

  final Set<String> bookmarks = {};
  final Set<String> done = {};
  final Set<String> revise = {};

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
  }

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
