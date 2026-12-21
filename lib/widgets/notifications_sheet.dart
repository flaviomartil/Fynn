import 'dart:ui';

import 'package:flutter/material.dart';

import 'perf_glass.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/question_bank.dart';
import '../screens/plan_screen.dart';
import '../screens/question_bank_screen.dart';
import '../screens/streak_screens.dart';
import '../state/question_of_day.dart';
import '../state/study_plan.dart';
import 'scroll_reveal.dart';

const _onSurface = Color(0xFFE2E2E9);
const _variant = Color(0xFFC1C6D7);
const _primary = Color(0xFFADC6FF);
const _secondary = Color(0xFF47E266);
const _tertiary = Color(0xFFFFB595);

const _dismissedKey = 'fynn_notif_dismissed_v1';
const _readKey = 'fynn_notif_read_v1';

class _Notif {
  const _Notif(this.id, this.icon, this.color, this.title, this.time, this.body,
      this.open);
  final String id;
  final IconData icon;
  final Color color;
  final String title;
  final String time;
  final String body;
  final VoidCallback open;
}

/// Shared notifications sheet for every tab: Clear all, swipe to
/// dismiss (persisted), tap opens the exact thing the notification
/// is about — QoD, streak/quests, drive plan, or the reminded
/// question. [onOpenQod] lets Home open its QoD teacher sheet;
/// other tabs route to the question detail.
Future<void> showNotificationsSheet(BuildContext context,
    {VoidCallback? onOpenQod}) async {
  final prefs = await SharedPreferences.getInstance();
  final dismissed = (prefs.getStringList(_dismissedKey) ?? []).toSet();
  final read = (prefs.getStringList(_readKey) ?? []).toSet();
  final drive = await DriveTargetStore.load();
  final remindIds = prefs.getStringList('fynn_remind_ids_v1') ?? [];
  if (!context.mounted) return;

  final now = DateTime.now();
  final dayKey = '${now.year}-${now.month}-${now.day}';
  final qod = questionOfTheDay();

  void push(String name, Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute<void>(
          settings: RouteSettings(name: name), builder: (_) => screen));

  final items = <_Notif>[
    _Notif(
      'qod-$dayKey',
      Icons.campaign_rounded,
      _primary,
      'Question of the Day',
      'Today',
      qod.question,
      () {
        Navigator.of(context).pop();
        if (onOpenQod != null) {
          onOpenQod();
        } else {
          push('question_detail', QuestionDetailScreen(question: qod));
        }
      },
    ),
    _Notif(
      'streak-$dayKey',
      Icons.local_fire_department_rounded,
      _secondary,
      'Keep your streak alive',
      'Today',
      'Solve 1 Question of the Day to earn +25 XP.',
      () {
        Navigator.of(context).pop();
        push('quests', const QuestsScreen());
      },
    ),
    if (drive != null)
      _Notif(
        'drive-${drive.companyId}-${drive.date.toIso8601String()}',
        Icons.calendar_month_rounded,
        _tertiary,
        'Drive countdown',
        'Plan',
        '${drive.company?.name ?? 'Your drive'} — open your day-wise plan.',
        () {
          Navigator.of(context).pop();
          push('drive_plan', const DrivePlanScreen());
        },
      ),
    for (final rawId in remindIds)
      if (int.tryParse(rawId) != null)
        for (final q in placementQuestions
            .where((q) => q.id == 'q${int.parse(rawId) - 1000}'))
          _Notif(
            'reminder-${q.id}',
            Icons.alarm_rounded,
            _primary,
            'Revise this question',
            'Reminder',
            q.question,
            () {
              Navigator.of(context).pop();
              push('question_detail', QuestionDetailScreen(question: q));
            },
          ),
    _Notif(
      'bank-ready',
      Icons.quiz_rounded,
      _tertiary,
      'Interview questions',
      'Offline',
      '${placementQuestions.length} questions ready on your phone.',
      () {
        Navigator.of(context).pop();
        push(
            'questions',
            const QuestionBankScreen(
                title: 'Questions', showBackButton: true, showSections: true));
      },
    ),
  ].where((n) => !dismissed.contains(n.id)).toList();

  await showModalBottomSheet<void>(
    context: context,
    sheetAnimationStyle: fynnSheetAnimation,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.6),
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, setSheetState) {
        final unread = items.where((n) => !read.contains(n.id)).length;
        Future<void> persistDismissed() async {
          final p = await SharedPreferences.getInstance();
          await p.setStringList(_dismissedKey, dismissed.toList());
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: const Alignment(-0.6, -1),
                    end: const Alignment(0.6, 1),
                    colors: [
                      Colors.white.withValues(alpha: 0.13),
                      Colors.white.withValues(alpha: 0.04),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border:
                      Border.all(color: Colors.white.withValues(alpha: 0.20)),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Row(children: [
                    const Text('Notifications',
                        style: TextStyle(
                            color: _onSurface,
                            fontSize: 17,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(unread > 0 ? '$unread new' : 'All read',
                          style:
                              const TextStyle(color: _primary, fontSize: 12)),
                    ),
                    const Spacer(),
                    if (items.isNotEmpty)
                      InkWell(
                        onTap: () async {
                          for (final n in items) {
                            dismissed.add(n.id);
                          }
                          await persistDismissed();
                          setSheetState(items.clear);
                        },
                        child: const Text('Clear all',
                            style: TextStyle(color: _tertiary, fontSize: 12)),
                      ),
                    const SizedBox(width: 12),
                    InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      child: const Icon(Icons.close_rounded,
                          color: _variant, size: 18),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  if (items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Text('No notifications',
                          style: TextStyle(color: _variant, fontSize: 14)),
                    )
                  else
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 420),
                      // shrinkWrap stays here on purpose: the sheet
                      // sizes to its content (max 420) and the list
                      // is tiny (a handful of notifications); a
                      // fixed height would leave dead space.
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const SmoothScrollPhysics(),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, i) {
                          final n = items[i];
                          return Dismissible(
                            key: ValueKey(n.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              decoration: BoxDecoration(
                                color: _tertiary.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(24),
                              ),
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              child: const Icon(Icons.delete_outline_rounded,
                                  color: _tertiary, size: 22),
                            ),
                            onDismissed: (_) async {
                              dismissed.add(n.id);
                              await persistDismissed();
                              setSheetState(() => items.remove(n));
                            },
                            child: InkWell(
                              borderRadius: BorderRadius.circular(24),
                              onTap: () async {
                                read.add(n.id);
                                final p = await SharedPreferences.getInstance();
                                await p.setStringList(_readKey, read.toList());
                                n.open();
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.12)),
                                ),
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.only(top: 2),
                                        child: Icon(n.icon,
                                            color: n.color, size: 18),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(children: [
                                                Expanded(
                                                  child: Text(n.title,
                                                      style: const TextStyle(
                                                          color: _onSurface,
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w600)),
                                                ),
                                                Text(n.time,
                                                    style: const TextStyle(
                                                        color: _variant,
                                                        fontSize: 12)),
                                                if (!read.contains(n.id)) ...[
                                                  const SizedBox(width: 6),
                                                  Container(
                                                    width: 8,
                                                    height: 8,
                                                    decoration:
                                                        const BoxDecoration(
                                                            color: _primary,
                                                            shape: BoxShape
                                                                .circle),
                                                  ),
                                                ],
                                              ]),
                                              const SizedBox(height: 2),
                                              Text(n.body,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                      color: _variant,
                                                      fontSize: 12,
                                                      height: 1.4)),
                                            ]),
                                      ),
                                    ]),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ]),
              ),
            ),
          ),
        );
      },
    ),
  );
}
