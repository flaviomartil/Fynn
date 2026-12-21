import 'package:flutter_test/flutter_test.dart';
import 'package:fynn_placement_prep/data/companies.dart';
import 'package:fynn_placement_prep/data/question_bank.dart';
import 'package:fynn_placement_prep/state/notifications.dart';
import 'package:fynn_placement_prep/state/practice_store.dart';
import 'package:fynn_placement_prep/state/study_plan.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final store = PracticeStore.instance;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    store.bookmarks.clear();
    store.done.clear();
    store.revise.clear();
    store.revisionQueue.clear();
    store.activityDays.clear();
  });

  group('weak topics', () {
    test('revise-heavy section ranks weak, untouched does not', () {
      final sql = placementQuestions.where((q) => q.section == '6').take(3);
      for (final q in sql) {
        store.revise.add(q.id);
      }
      final weak = weakTopics(store);
      expect(weak, isNotEmpty);
      expect(weak.first.sectionIndex, 6);
      expect(weak.first.struggling, 3);
    });

    test('done questions cancel weakness', () {
      final q = placementQuestions.firstWhere((q) => q.section == '6');
      store.revise.add(q.id);
      for (final d
          in placementQuestions.where((q) => q.section == '6').take(5)) {
        store.done.add(d.id);
      }
      expect(weakTopics(store).where((w) => w.sectionIndex == 6), isEmpty);
    });
  });

  group('drive plan', () {
    test('day-wise, no repeats, company questions first, done skipped', () {
      final company = companyPreps.first;
      store.done.add(company.questionIds.first);
      final now = DateTime(2026, 12, 19);
      final plan = buildDrivePlan(
        company: company,
        driveDate: DateTime(2026, 12, 31),
        store: store,
        now: now,
      );
      expect(plan.length, 12);
      final all = plan.expand((d) => d.questionIds).toList();
      expect(all.toSet().length, all.length);
      expect(all.contains(company.questionIds.first), isFalse);
      expect(plan.first.date, now);
      for (final day in plan) {
        expect(day.questionIds.length, lessThanOrEqualTo(15));
      }
    });

    test('past drive date still yields one day', () {
      final plan = buildDrivePlan(
        company: companyPreps.first,
        driveDate: DateTime(2026, 12, 1),
        store: store,
        now: DateTime(2026, 12, 19),
      );
      expect(plan.length, 1);
    });
  });

  group('notification planning', () {
    final now = DateTime(2026, 12, 19, 12); // Saturday

    test('inactivity at +2/+4/+6, streak tomorrow 20:00', () {
      final planned = planEngagementNotifications(
        now: now,
        streak: 5,
        openedToday: true,
        questionsDone: 42,
      );
      final inactivity = planned.where((n) => n.id >= 20 && n.id <= 22);
      expect(inactivity.length, 3);
      expect(inactivity.first.when, DateTime(2026, 12, 21, 10));
      final streakN = planned.firstWhere((n) => n.id == 10);
      expect(streakN.when, DateTime(2026, 12, 20, 20));
    });

    test('no streak notification when streak is 0', () {
      final planned = planEngagementNotifications(
          now: now, streak: 0, openedToday: true, questionsDone: 0);
      expect(planned.where((n) => n.id == 10), isEmpty);
    });

    test('cap 2 per day including Question of the Day, quiet hours safe',
        () {
      final qod = {
        for (var i = 0; i < 10; i++)
          PracticeStore.dateKey(DateTime(2026, 12, 19 + i)),
      };
      final planned = planEngagementNotifications(
        now: now,
        streak: 3,
        openedToday: true,
        drive: DriveTarget('tcs', DateTime(2026, 12, 22)),
        weakTopicName: 'DBMS & SQL',
        questionsDone: 10,
        qodDays: qod,
      );
      final perDay = <String, int>{};
      for (final n in planned) {
        expect(n.when.hour, inInclusiveRange(7, 22));
        final key = PracticeStore.dateKey(n.when);
        perDay[key] = (perDay[key] ?? 0) + 1;
        // QoD already occupies one slot each day.
        expect(perDay[key], lessThanOrEqualTo(1));
      }
    });

    test('drive countdown at 7/3/1 days, past ones dropped', () {
      final planned = planEngagementNotifications(
        now: now,
        streak: 0,
        openedToday: true,
        drive: DriveTarget('tcs', DateTime(2026, 12, 23)),
        questionsDone: 0,
      );
      final drive = planned.where((n) => n.id >= 30 && n.id <= 32).toList();
      // 7-days-before is past; 3 and 1 remain.
      expect(drive.length, 2);
      expect(drive.first.body, contains('TCS'));
    });

    test('weekly summary carries real numbers', () {
      final planned = planEngagementNotifications(
          now: now, streak: 4, openedToday: true, questionsDone: 123);
      final weekly = planned.firstWhere((n) => n.id == 50);
      expect(weekly.body, contains('123'));
      expect(weekly.when.weekday, DateTime.sunday);
    });
  });

  group('remind me times', () {
    test('tonight rolls to tomorrow after 8pm', () {
      expect(remindTime(RemindChoice.tonight, DateTime(2026, 12, 21, 10)),
          DateTime(2026, 12, 21, 20));
      expect(remindTime(RemindChoice.tonight, DateTime(2026, 12, 21, 21)),
          DateTime(2026, 12, 22, 20));
    });
    test('in an hour waits out quiet hours', () {
      expect(remindTime(RemindChoice.inAnHour, DateTime(2026, 12, 21, 10)),
          DateTime(2026, 12, 21, 11));
      expect(remindTime(RemindChoice.inAnHour, DateTime(2026, 12, 21, 23, 30)),
          DateTime(2026, 12, 22, 7));
      expect(remindTime(RemindChoice.inAnHour, DateTime(2026, 12, 21, 5, 30)),
          DateTime(2026, 12, 21, 7));
    });
    test('tomorrow morning is 9am next day', () {
      expect(
          remindTime(RemindChoice.tomorrowMorning, DateTime(2026, 12, 21, 23)),
          DateTime(2026, 12, 22, 9));
    });
  });
}
