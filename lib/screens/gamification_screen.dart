import 'package:flutter/material.dart';

import '../state/gamification.dart';
import '../state/practice_store.dart';

const _background = Color(0xFF050505);
const _surface = Color(0xFF111113);
const _raised = Color(0xFF19191C);
const _border = Color(0xFF303034);
const _silver = Color(0xFFD8D8DC);
const _muted = Color(0xFF99999F);
const _white = Color(0xFFF6F6F7);
const _green = Color(0xFF3FB950);

class _GamificationData {
  const _GamificationData(
      {required this.xp,
      required this.level,
      required this.intoLevel,
      required this.toNext,
      required this.span,
      required this.badges,
      required this.doneCount,
      required this.quizzesDone,
      required this.mocksDone});
  final int xp;
  final int level;
  final int intoLevel;
  final int toNext;
  final int span;
  final List<GamificationBadge> badges;
  final int doneCount;
  final int quizzesDone;
  final int mocksDone;
}

/// Level, XP and badges — all computed from stored progress.
class GamificationScreen extends StatefulWidget {
  const GamificationScreen({super.key});

  @override
  State<GamificationScreen> createState() => _GamificationScreenState();
}

class _GamificationScreenState extends State<GamificationScreen> {
  late final Future<_GamificationData> _data;

  @override
  void initState() {
    super.initState();
    _data = _load();
  }

  Future<_GamificationData> _load() async {
    final xp = await Gamification.totalXp();
    final level = Gamification.levelForXp(xp);
    final badges = await Gamification.badges();
    return _GamificationData(
      xp: xp,
      level: level,
      intoLevel: Gamification.xpIntoLevel(xp),
      toNext: Gamification.xpForNextLevel(xp),
      span: Gamification.levelSpan(level),
      badges: badges,
      doneCount: PracticeStore.instance.done.length,
      quizzesDone: await Gamification.quizzesDone(),
      mocksDone: await Gamification.mocksDone(),
    );
  }

  IconData _iconFor(String icon) => switch (icon) {
        'flame' => Icons.local_fire_department_rounded,
        'target' => Icons.track_changes_rounded,
        'mic' => Icons.mic_none_rounded,
        'star' => Icons.star_rounded,
        'trophy' => Icons.emoji_events_rounded,
        _ => Icons.emoji_events_rounded,
      };

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: _background,
        appBar: AppBar(
            title: const Text('Your level'), backgroundColor: _background),
        body: SafeArea(
          child: FutureBuilder<_GamificationData>(
            future: _data,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(
                    child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                            'Level data could not load. Restart the app to try again.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: _muted, fontSize: 13, height: 1.4))));
              }
              if (!snapshot.hasData) {
                return const Center(
                    child: CircularProgressIndicator(color: _silver));
              }
              final data = snapshot.data!;
              final unlockedCount = data.badges.where((b) => b.unlocked).length;
              final progress = data.span == 0
                  ? 1.0
                  : (data.intoLevel / data.span).clamp(0.0, 1.0);
              return CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(21, 12, 21, 0),
                    sliver: SliverToBoxAdapter(
                      child: Column(children: [
                        Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [_raised, _surface]),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: _border)),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  Expanded(
                                      child: Text(
                                          'LEVEL ${data.level} · ${Gamification.levelName(data.level).toUpperCase()}',
                                          style: const TextStyle(
                                              color: _muted,
                                              fontSize: 10,
                                              letterSpacing: 1.7,
                                              fontWeight: FontWeight.w600))),
                                  const Icon(Icons.emoji_events_rounded,
                                      color: _silver, size: 17),
                                ]),
                                const SizedBox(height: 12),
                                Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text('${data.xp}',
                                          style: const TextStyle(
                                              color: _white,
                                              fontSize: 42,
                                              height: 1,
                                              fontWeight: FontWeight.w600,
                                              letterSpacing: -1)),
                                      const SizedBox(width: 9),
                                      const Padding(
                                          padding: EdgeInsets.only(bottom: 5),
                                          child: Text('XP',
                                              style: TextStyle(
                                                  color: _muted,
                                                  fontSize: 13,
                                                  fontWeight:
                                                      FontWeight.w600))),
                                    ]),
                                const SizedBox(height: 15),
                                ClipRRect(
                                    borderRadius: BorderRadius.circular(20),
                                    child: LinearProgressIndicator(
                                        value: progress,
                                        minHeight: 5,
                                        backgroundColor:
                                            const Color(0xFF343438),
                                        valueColor:
                                            const AlwaysStoppedAnimation<Color>(
                                                _green))),
                                const SizedBox(height: 10),
                                Text(
                                  data.level >= 5
                                      ? 'Max level reached — interview ready.'
                                      : '${data.toNext} XP to ${Gamification.levelName(data.level + 1)}',
                                  style: const TextStyle(
                                      color: _silver, fontSize: 11),
                                ),
                              ]),
                        ),
                        const SizedBox(height: 15),
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                              color: _surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: _border)),
                          child: Column(children: [
                            _XpRow(
                                label: 'Questions done',
                                count: data.doneCount,
                                xp: data.doneCount * 10),
                            const SizedBox(height: 12),
                            _XpRow(
                                label: 'Quizzes finished',
                                count: data.quizzesDone,
                                xp: data.quizzesDone * 20),
                            const SizedBox(height: 12),
                            _XpRow(
                                label: 'Mock interviews',
                                count: data.mocksDone,
                                xp: data.mocksDone * 30),
                          ]),
                        ),
                        const SizedBox(height: 26),
                        Row(children: [
                          const Expanded(
                              child: Text('BADGES',
                                  style: TextStyle(
                                      color: _muted,
                                      fontSize: 10,
                                      letterSpacing: 1.7,
                                      fontWeight: FontWeight.w600))),
                          Text(
                              '$unlockedCount of ${data.badges.length} unlocked',
                              style:
                                  const TextStyle(color: _muted, fontSize: 11)),
                        ]),
                        const SizedBox(height: 12),
                      ]),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(21, 0, 21, 28),
                    sliver: SliverGrid.builder(
                      itemCount: data.badges.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 11,
                              mainAxisSpacing: 11,
                              childAspectRatio: 1.15),
                      itemBuilder: (context, index) {
                        final badge = data.badges[index];
                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                              color: _surface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                  color: badge.unlocked ? _green : _border)),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  Container(
                                    width: 37,
                                    height: 37,
                                    decoration: BoxDecoration(
                                        color: _raised,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: _border)),
                                    child: Icon(_iconFor(badge.icon),
                                        color: badge.unlocked ? _green : _muted,
                                        size: 19),
                                  ),
                                  const Spacer(),
                                  Icon(
                                      badge.unlocked
                                          ? Icons.check_circle_rounded
                                          : Icons.lock_rounded,
                                      color: badge.unlocked ? _green : _muted,
                                      size: 17),
                                ]),
                                const Spacer(),
                                Text(badge.name,
                                    style: TextStyle(
                                        color: badge.unlocked ? _white : _muted,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600)),
                                const SizedBox(height: 4),
                                Text(badge.howToUnlock,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        color: _muted,
                                        fontSize: 11,
                                        height: 1.4)),
                              ]),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      );
}

class _XpRow extends StatelessWidget {
  const _XpRow({required this.label, required this.count, required this.xp});
  final String label;
  final int count;
  final int xp;
  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(
            child: Text(label,
                style: const TextStyle(
                    color: _white, fontSize: 13, fontWeight: FontWeight.w500))),
        Text('$count', style: const TextStyle(color: _muted, fontSize: 12)),
        const SizedBox(width: 12),
        Text('+$xp XP',
            style: const TextStyle(
                color: _green, fontSize: 12, fontWeight: FontWeight.w700)),
      ]);
}
