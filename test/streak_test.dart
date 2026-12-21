import 'package:flutter_test/flutter_test.dart';
import 'package:fynn_placement_prep/state/practice_store.dart';

void main() {
  final store = PracticeStore.instance;
  final now = DateTime.now();
  String key(int daysAgo) =>
      PracticeStore.dateKey(now.subtract(Duration(days: daysAgo)));

  setUp(() => store.activityDays.clear());
  tearDown(() => store.activityDays.clear());

  test('streak counts consecutive days ending today', () {
    store.activityDays.addAll([key(0), key(1)]);
    expect(store.currentStreak, 2);
  });

  test('streak is 1 when only yesterday was opened', () {
    store.activityDays.add(key(1));
    expect(store.currentStreak, 1);
  });

  test('streak breaks when a day is missed', () {
    store.activityDays.addAll([key(0), key(2)]);
    expect(store.currentStreak, 1);
  });

  test('streak is 0 with no activity', () {
    expect(store.currentStreak, 0);
  });

  group('accurate streak edge cases', () {
    String k(DateTime d) => PracticeStore.dateKey(d);

    test('month boundary: Jan 31 + Feb 1 = 2', () {
      store.activityDays.addAll([k(DateTime(2026, 1, 31)), k(DateTime(2026, 2, 1))]);
      expect(store.streakOn(DateTime(2026, 2, 1, 9)), 2);
    });

    test('year boundary: Dec 31 + Jan 1 = 2', () {
      store.activityDays.addAll([k(DateTime(2025, 12, 31)), k(DateTime(2026, 1, 1))]);
      expect(store.streakOn(DateTime(2026, 1, 1)), 2);
    });

    test('leap day counts as a real day', () {
      store.activityDays.addAll(
          [k(DateTime(2028, 2, 28)), k(DateTime(2028, 2, 29)), k(DateTime(2028, 3, 1))]);
      expect(store.streakOn(DateTime(2028, 3, 1)), 3);
    });

    test('missed day resets, old run does not carry', () {
      store.activityDays.addAll([
        k(DateTime(2026, 12, 18)), k(DateTime(2026, 12, 19)),
        k(DateTime(2026, 12, 21)),
      ]);
      expect(store.streakOn(DateTime(2026, 12, 21)), 1);
      expect(store.longestStreak, 2);
    });

    test('yesterday-only streak still alive, day-before-yesterday dead', () {
      store.activityDays.add(k(DateTime(2026, 12, 20)));
      expect(store.streakOn(DateTime(2026, 12, 21, 23, 59)), 1);
      expect(store.streakOn(DateTime(2026, 12, 22)), 0);
    });

    test('future-dated activity never counts', () {
      store.activityDays.addAll(
          [k(DateTime(2026, 12, 21)), k(DateTime(2026, 12, 22)), k(DateTime(2027, 1, 5))]);
      expect(store.streakOn(DateTime(2026, 12, 21)), 1);
    });

    test('same day opened many times counts once', () {
      store.activityDays.addAll(
          [k(DateTime(2026, 12, 21)), k(DateTime(2026, 12, 21))]);
      expect(store.streakOn(DateTime(2026, 12, 21)), 1);
    });

    test('long run exact count', () {
      for (var i = 0; i < 30; i++) {
        store.activityDays.add(k(DateTime(2026, 12, 21 - i)));
      }
      expect(store.streakOn(DateTime(2026, 12, 21)), 30);
      expect(store.longestStreak, 30);
    });
  });
}
