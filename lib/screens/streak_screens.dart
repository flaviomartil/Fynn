import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/question_bank.dart';
import '../state/gamification.dart';
import '../state/practice_store.dart';
import '../widgets/glass_button.dart';

// Fynn app theme (lib/app.dart): black & silver — near-black
// background, silver primary, green only as the streak accent.
const _bg = Color(0xFF050505);
const _bgTop = Color(0xFF111113);
const _card = Color(0xFF111113);
const _cardEdge = Color(0xFF303034);
const _silver = Color(0xFFD8D8DC);
const _green = Color(0xFF3FB950);
const _ink = Color(0xFF050505);
const _white = Color(0xFFF6F6F7);
const _muted = Color(0xFF99999F);

BoxDecoration _glowBg() => const BoxDecoration(
      gradient: RadialGradient(
        center: Alignment(0, -0.55),
        radius: 1.15,
        colors: [_bgTop, _bg],
      ),
    );

/// Fynn's own mascot: a silver fox, drawn in code so it needs no asset.
/// [sunglasses] is the streak-celebration variant.
class FynnMascot extends StatelessWidget {
  const FynnMascot({super.key, this.size = 160, this.sunglasses = false});
  final double size;
  final bool sunglasses;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _MascotPainter(sunglasses: sunglasses)),
      );
}

class _MascotPainter extends CustomPainter {
  const _MascotPainter({required this.sunglasses});
  final bool sunglasses;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    Offset p(double x, double y) => Offset(w * x, h * y);
    final fur = Paint()..color = const Color(0xFFD8D8DC);
    final furDark = Paint()..color = const Color(0xFF77777D);
    final cream = Paint()..color = const Color(0xFFF6F6F7);
    final dark = Paint()..color = const Color(0xFF111113);

    // Ears
    for (final flip in [1.0, -1.0]) {
      final ear = Path()
        ..moveTo(p(0.5 + flip * 0.13, 0.30).dx, p(0, 0.30).dy)
        ..lineTo(p(0.5 + flip * 0.34, 0.04).dx, p(0, 0.04).dy)
        ..lineTo(p(0.5 + flip * 0.40, 0.34).dx, p(0, 0.34).dy)
        ..close();
      canvas.drawPath(ear, fur);
      final inner = Path()
        ..moveTo(p(0.5 + flip * 0.22, 0.28).dx, p(0, 0.28).dy)
        ..lineTo(p(0.5 + flip * 0.33, 0.13).dx, p(0, 0.13).dy)
        ..lineTo(p(0.5 + flip * 0.36, 0.30).dx, p(0, 0.30).dy)
        ..close();
      canvas.drawPath(inner, Paint()..color = const Color(0xFF99999F));
    }
    // Head tuft
    canvas.drawCircle(p(0.5, 0.20), w * 0.09, fur);
    canvas.drawCircle(p(0.41, 0.24), w * 0.07, fur);
    canvas.drawCircle(p(0.59, 0.24), w * 0.07, fur);
    // Head
    canvas.drawOval(
        Rect.fromCenter(center: p(0.5, 0.55), width: w * 0.78, height: h * 0.72),
        fur);
    // Cheek shading
    canvas.drawOval(
        Rect.fromCenter(center: p(0.5, 0.66), width: w * 0.62, height: h * 0.5),
        Paint()..color = furDark.color.withValues(alpha: 0.25));
    // Muzzle
    canvas.drawOval(
        Rect.fromCenter(center: p(0.5, 0.72), width: w * 0.44, height: h * 0.34),
        cream);
    // Nose + smile
    canvas.drawOval(
        Rect.fromCenter(center: p(0.5, 0.66), width: w * 0.13, height: h * 0.08),
        dark);
    final smile = Path()
      ..moveTo(p(0.5, 0.70).dx, p(0, 0.70).dy)
      ..quadraticBezierTo(p(0.5, 0.79).dx, p(0, 0.79).dy, p(0.40, 0.76).dx,
          p(0, 0.76).dy)
      ..moveTo(p(0.5, 0.70).dx, p(0, 0.70).dy)
      ..quadraticBezierTo(p(0.5, 0.79).dx, p(0, 0.79).dy, p(0.60, 0.76).dx,
          p(0, 0.76).dy);
    canvas.drawPath(
        smile,
        Paint()
          ..color = dark.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.022
          ..strokeCap = StrokeCap.round);
    // Blush
    for (final x in [0.24, 0.76]) {
      canvas.drawOval(
          Rect.fromCenter(center: p(x, 0.66), width: w * 0.13, height: h * 0.07),
          Paint()..color = const Color(0xFF3FB950).withValues(alpha: 0.35));
    }
    if (sunglasses) {
      final glass = Paint()..color = const Color(0xFF141414);
      for (final x in [0.345, 0.655]) {
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromCenter(
                    center: p(x, 0.47), width: w * 0.27, height: h * 0.17),
                Radius.circular(w * 0.06)),
            glass);
        // shine
        canvas.drawLine(
            p(x - 0.07, 0.52),
            p(x + 0.02, 0.42),
            Paint()
              ..color = Colors.white.withValues(alpha: 0.5)
              ..strokeWidth = w * 0.03
              ..strokeCap = StrokeCap.round);
      }
      canvas.drawRect(
          Rect.fromCenter(center: p(0.5, 0.45), width: w * 0.08, height: h * 0.035),
          glass);
    } else {
      for (final x in [0.36, 0.64]) {
        canvas.drawCircle(p(x, 0.48), w * 0.045, dark);
        canvas.drawCircle(p(x + 0.018, 0.462), w * 0.016,
            Paint()..color = Colors.white);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MascotPainter old) =>
      old.sunglasses != sunglasses;
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onTap, this.icon});
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 56,
        width: double.infinity,
        child: GlassButton.icon(
          onPressed: onTap,
          icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 19),
          label: Text(label,
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: 0.6)),
          style: FilledButton.styleFrom(
            backgroundColor: _silver,
            foregroundColor: _ink,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
          ),
        ),
      );
}

class _GhostButton extends StatelessWidget {
  const _GhostButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 56,
        width: double.infinity,
        child: OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            foregroundColor: _white,
            side: const BorderSide(color: _cardEdge),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
          ),
          child: Text(label,
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
        ),
      );
}

class _QuestProgress extends StatelessWidget {
  const _QuestProgress({required this.done, required this.goal});
  final int done;
  final int goal;

  @override
  Widget build(BuildContext context) {
    final frac = goal <= 0 ? 0.0 : (done / goal).clamp(0.0, 1.0);
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          height: 26,
          decoration: BoxDecoration(
              color: const Color(0xFF343438),
              borderRadius: BorderRadius.circular(13)),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: frac == 0 ? 0.001 : frac,
            child: Container(
              height: 26,
              decoration: BoxDecoration(
                  color: _green,
                  borderRadius: BorderRadius.circular(13)),
            ),
          ),
        ),
        Text('$done/$goal',
            style: const TextStyle(
                color: _white, fontSize: 12, fontWeight: FontWeight.w800)),
      ],
    );
  }
}

/// Middle reference screen: streak celebration on app open (once a day).
class StreakCelebrationScreen extends StatelessWidget {
  const StreakCelebrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = PracticeStore.instance;
    return Scaffold(
      backgroundColor: _bg,
      body: DecoratedBox(
        decoration: _glowBg(),
        child: SafeArea(
          child: AnimatedBuilder(
            animation: store,
            builder: (context, _) {
              final streak = store.currentStreak;
              final now = DateTime.now();
              final sunday = DateTime(now.year, now.month,
                  now.day - (now.weekday % 7));
              const labels = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
              return LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  child: SizedBox(
                    height: constraints.maxHeight < 640
                        ? 640
                        : constraints.maxHeight,
                    child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
                child: Column(
                  children: [
                    const Spacer(),
                    const FynnMascot(size: 190, sunglasses: true),
                    const SizedBox(height: 10),
                    Text(streak.toString().padLeft(2, '0'),
                        style: const TextStyle(
                            color: _white,
                            fontSize: 92,
                            height: 1,
                            fontWeight: FontWeight.w900)),
                    const Text('day streak!',
                        style: TextStyle(
                            color: _green,
                            fontSize: 22,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    const Text('Kal bhi aana — streak todna mat!',
                        style: TextStyle(color: _muted, fontSize: 13)),
                    const SizedBox(height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (var i = 0; i < 7; i++)
                          _DayDot(
                            label: labels[i],
                            done: store.openedOn(DateTime(sunday.year,
                                sunday.month, sunday.day + i)),
                            isToday: i == now.weekday % 7,
                          ),
                      ],
                    ),
                    const Spacer(),
                    _PrimaryButton(
                      label: 'SHARE MY STREAK',
                      icon: Icons.share_rounded,
                      onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                              settings:
                                  const RouteSettings(name: 'share_progress'),
                              builder: (_) => const ShareProgressPage())),
                    ),
                    const SizedBox(height: 12),
                    _GhostButton(
                        label: 'CONTINUE',
                        onTap: () => Navigator.of(context).pop()),
                  ],
                ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({required this.label, required this.done, required this.isToday});
  final String label;
  final bool done;
  final bool isToday;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(label,
              style: TextStyle(
                  color: isToday ? _white : _muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Container(
            width: 34,
            height: isToday ? 48 : 34,
            decoration: BoxDecoration(
              color: isToday || done ? _green : Colors.transparent,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(
                  color: isToday || done ? _green : _cardEdge, width: 1.4),
            ),
            child: done || isToday
                ? Icon(Icons.check_rounded,
                    size: 17, color: const Color(0xFF06210F))
                : null,
          ),
        ],
      );
}

/// Next question-count milestone for the quest goal (25, 50, 100, ...).
int questGoalFor(int done) {
  for (final goal in const [25, 50, 100, 200, 400, 600, 882]) {
    if (done < goal) return goal;
  }
  return 882;
}

/// Left reference screen, honest local version: quests from real
/// progress only — Fynn has no login, so there are no fake friends.
class QuestsScreen extends StatelessWidget {
  const QuestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = PracticeStore.instance;
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June', 'July',
      'August', 'September', 'October', 'November', 'December'
    ];
    return Scaffold(
      backgroundColor: _bg,
      body: DecoratedBox(
        decoration: _glowBg(),
        child: SafeArea(
          child: AnimatedBuilder(
            animation: store,
            builder: (context, _) {
              final now = DateTime.now();
              final daysLeft =
                  PracticeStore.daysInMonth(now.year, now.month) - now.day;
              const monthGoal = 15;
              final monthDone =
                  min(store.openedCountInMonth(now.year, now.month), monthGoal);
              final done = store.done.length;
              final goal = questGoalFor(done);
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back_rounded,
                            color: _white),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text('${months[now.month - 1]} Quest',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: _white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800)),
                      ),
                      const FynnMascot(size: 54),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 52),
                    child: Text(
                        daysLeft == 0
                            ? 'Last day — aaj ka din count karo!'
                            : '$daysLeft days left',
                        style: const TextStyle(color: _muted, fontSize: 12)),
                  ),
                  const SizedBox(height: 18),
                  _QuestCard(
                    title: monthDone >= monthGoal
                        ? 'Challenge Completed!'
                        : 'Open Fynn on $monthGoal days',
                    child: _QuestProgress(done: monthDone, goal: monthGoal),
                  ),
                  const SizedBox(height: 22),
                  const Text('SOLO QUEST',
                      style: TextStyle(
                          color: _white,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4)),
                  const SizedBox(height: 4),
                  const Text(
                      'No login, no friends list — sirf tum vs kal wala tum.',
                      style: TextStyle(color: _muted, fontSize: 12)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: _card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _cardEdge),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Center(child: FynnMascot(size: 110)),
                        const SizedBox(height: 14),
                        Text('Complete $goal questions',
                            style: const TextStyle(
                                color: _white,
                                fontSize: 18,
                                fontWeight: FontWeight.w800)),
                        const SizedBox(height: 12),
                        _QuestProgress(done: min(done, goal), goal: goal),
                        const SizedBox(height: 16),
                        _VersusRow(
                            dot: _green,
                            name: 'You',
                            value: '${store.currentStreak} day streak'),
                        const SizedBox(height: 8),
                        _VersusRow(
                            dot: _silver,
                            name: 'Your best',
                            value: '${store.longestStreak} day streak'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _GhostButton(
                          label: 'PRACTICE NOW',
                          onTap: () => Navigator.of(context).pop(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _PrimaryButton(
                          label: 'SHARE',
                          icon: Icons.share_rounded,
                          onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                  settings: const RouteSettings(
                                      name: 'share_progress'),
                                  builder: (_) => const ShareProgressPage())),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _QuestCard extends StatelessWidget {
  const _QuestCard({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _cardEdge),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    color: _white, fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            child,
          ],
        ),
      );
}

class _VersusRow extends StatelessWidget {
  const _VersusRow({required this.dot, required this.name, required this.value});
  final Color dot;
  final String name;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
          const SizedBox(width: 10),
          Text(name,
              style: const TextStyle(
                  color: _white, fontSize: 14, fontWeight: FontWeight.w700)),
          const Spacer(),
          Text(value, style: const TextStyle(color: _muted, fontSize: 12)),
        ],
      );
}

/// Right/last reference page: shareable progress card with real stats.
class ShareProgressPage extends StatefulWidget {
  const ShareProgressPage({super.key});

  @override
  State<ShareProgressPage> createState() => _ShareProgressPageState();
}

class _ShareProgressPageState extends State<ShareProgressPage> {
  final _boundaryKey = GlobalKey();
  bool _sharing = false;

  @override
  Widget build(BuildContext context) {
    final store = PracticeStore.instance;
    return Scaffold(
      backgroundColor: _bg,
      body: DecoratedBox(
        decoration: _glowBg(),
        child: SafeArea(
          child: AnimatedBuilder(
            animation: store,
            builder: (context, _) => FutureBuilder<int>(
              future: Gamification.totalXp(),
              builder: (context, snapshot) {
                final xp = snapshot.data ?? 0;
                final level = Gamification.levelForXp(xp);
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded, color: _white),
                      ),
                    ),
                    const Text(
                      'Share your progress and keep\npreparing next year!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: _white,
                          fontSize: 19,
                          height: 1.3,
                          fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 20),
                    RepaintBoundary(
                      key: _boundaryKey,
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
                        decoration: BoxDecoration(
                          color: _card,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: _cardEdge),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                const Text('fynn',
                                    style: TextStyle(
                                        color: _white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w900)),
                                const Spacer(),
                                Text('${DateTime.now().year} PROGRESS',
                                    style: const TextStyle(
                                        color: _muted,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.2)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            const FynnMascot(size: 150, sunglasses: true),
                            Text('${DateTime.now().year}',
                                style: const TextStyle(
                                    color: _white,
                                    fontSize: 64,
                                    height: 1,
                                    fontWeight: FontWeight.w900)),
                            const SizedBox(height: 6),
                            Text(
                              'Level $level · ${Gamification.levelName(level)}\non Fynn!',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: _muted, fontSize: 13, height: 1.4),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                            child: _StatTile(
                                icon: Icons.local_fire_department_rounded,
                                value: '${store.currentStreak}',
                                label: 'day streak')),
                        const SizedBox(width: 12),
                        Expanded(
                            child: _StatTile(
                                icon: Icons.emoji_events_rounded,
                                value: '${store.longestStreak}',
                                label: 'longest streak')),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                            child: _StatTile(
                                icon: Icons.star_rounded,
                                value: '$xp',
                                label: 'Total XP')),
                        const SizedBox(width: 12),
                        Expanded(
                            child: _StatTile(
                                icon: Icons.check_circle_rounded,
                                value:
                                    '${store.done.length}/${placementQuestions.length}',
                                label: 'questions done')),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _PrimaryButton(
                      label: _sharing ? 'PREPARING…' : 'SHARE MY PROGRESS',
                      icon: Icons.share_rounded,
                      onTap: _sharing ? null : _share,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _share() async {
    setState(() => _sharing = true);
    try {
      final boundary = _boundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) throw StateError('Card is not on screen yet.');
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) throw StateError('Could not encode the card.');
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/fynn-progress.png');
      await file.writeAsBytes(byteData.buffer.asUint8List());
      await Share.shareXFiles([XFile(file.path)],
          text: 'My Fynn placement prep progress — join me!');
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not share right now. $error')));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.icon, required this.value, required this.label});
  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _cardEdge),
        ),
        child: Row(
          children: [
            Icon(icon, color: _silver, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: _white,
                          fontSize: 17,
                          fontWeight: FontWeight.w900)),
                  Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: _muted, fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
      );
}
