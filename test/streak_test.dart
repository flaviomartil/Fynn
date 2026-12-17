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
}
