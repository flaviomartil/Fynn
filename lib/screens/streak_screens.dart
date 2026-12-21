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
import '../state/user_data.dart';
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

/// Share progress page — exact recreation of Rishabh's reference design
/// (21 Dec), themed per level: the card gets richer as the level rises.
/// L1 Beginner warm orange (reference), L2 Learner gold+silver,
/// L3 Achiever emerald, L4 Pro royal violet, L5 Legend black+gold.
/// Picked automatically from the user's XP level.
class ShareProgressPage extends StatefulWidget {
  const ShareProgressPage({super.key});

  @override
  State<ShareProgressPage> createState() => _ShareProgressPageState();
}

class _CardTheme {
  const _CardTheme({
    required this.pageBg,
    required this.glow,
    required this.closeBg,
    required this.closeBorder,
    required this.subtitle,
    required this.cardColors,
    required this.cardBorder,
    required this.borderWidth,
    required this.shadow,
    required this.shadowAlpha,
    required this.shadowBlur,
    required this.pillBorder,
    required this.pillBg,
    required this.pillText,
    required this.catGlow,
    required this.catGlowAlpha,
    required this.yearColors,
    required this.levelColor,
    required this.levelIcon,
    required this.tileBg,
    required this.tileBorder,
    required this.tiles,
    required this.buttonColors,
    required this.buttonBorder,
    required this.buttonText,
    required this.socialBg,
    required this.socialBorder,
    required this.starColor,
    required this.stars,
    this.catAsset = 'assets/cat.webp',
  });

  final Color pageBg;
  final List<Color> glow;
  final Color closeBg;
  final Color closeBorder;
  final Color subtitle;
  final List<Color> cardColors;
  final Color cardBorder;
  final double borderWidth;
  final Color shadow;
  final double shadowAlpha;
  final double shadowBlur;
  final Color pillBorder;
  final Color pillBg;
  final Color pillText;
  final Color catGlow;
  final double catGlowAlpha;
  final List<Color> yearColors;
  final Color levelColor;
  final IconData levelIcon;
  final Color tileBg;
  final Color tileBorder;
  // (icon, label) colours for the 4 stat tiles, in order.
  final List<(Color, Color)> tiles;
  final List<Color> buttonColors;
  final Color buttonBorder;
  final Color buttonText;
  final Color socialBg;
  final Color socialBorder;
  final Color starColor;
  final int stars;
  final String catAsset;

  static const _orange = Color(0xFFFF8A00);

  static const levels = <_CardTheme>[
    // L1 Beginner — the reference card, unchanged.
    _CardTheme(
      pageBg: Color(0xFF0B0A08),
      glow: [Color(0xFF4A2A0E), Color(0xFF17100A), Color(0xFF0B0A08)],
      closeBg: Color(0xFF241B12),
      closeBorder: Color(0xFF4A3A28),
      subtitle: Color(0xFFB3A08A),
      cardColors: [Color(0xFF2A2925), Color(0xFF1C1B17)],
      cardBorder: Color(0xFFB18B4D),
      borderWidth: 1,
      shadow: _orange,
      shadowAlpha: 0.18,
      shadowBlur: 18,
      pillBorder: Color(0xFFD97A1E),
      pillBg: Color(0xFF2E1D0D),
      pillText: Color(0xFFFFD8A4),
      catGlow: _orange,
      catGlowAlpha: 0.34,
      yearColors: [Color(0xFFFFFFFD), Color(0xFFF0D29C)],
      levelColor: Color(0xFFF2D695),
      levelIcon: Icons.workspace_premium_outlined,
      tileBg: Color(0xFF322F2A),
      tileBorder: Color(0xFF4A4034),
      tiles: [
        (Color(0xFFFF7A2F), Color(0xFFD98A4C)),
        (Color(0xFFF2B53A), Color(0xFFD9A94E)),
        (Color(0xFFFFA02E), Color(0xFFD9A94E)),
        (Color(0xFFF08A6B), Color(0xFFE08A6B)),
      ],
      buttonColors: [Color(0xFFFE6F01), Color(0xFFFF8F02), Color(0xFFFFB005)],
      buttonBorder: Color(0xFFFFC46B),
      buttonText: Color(0xFF2A1602),
      socialBg: Color(0xFF241C14),
      socialBorder: Color(0xFF4A3A28),
      starColor: Color(0xFFF2D695),
      stars: 0,
    ),
    // L2 Learner — richer gold, silver accents, brighter glow.
    _CardTheme(
      pageBg: Color(0xFF0D0B06),
      glow: [Color(0xFF6B4510), Color(0xFF211708), Color(0xFF0D0B06)],
      closeBg: Color(0xFF2B2113),
      closeBorder: Color(0xFF6B5A34),
      subtitle: Color(0xFFC9B18C),
      cardColors: [Color(0xFF33302A), Color(0xFF211E18)],
      cardBorder: Color(0xFFD9B45C),
      borderWidth: 1.2,
      shadow: Color(0xFFFFB81F),
      shadowAlpha: 0.28,
      shadowBlur: 22,
      pillBorder: Color(0xFFD8D8DC),
      pillBg: Color(0xFF33270F),
      pillText: Color(0xFFFFE3A3),
      catGlow: Color(0xFFFFB81F),
      catGlowAlpha: 0.42,
      yearColors: [Colors.white, Color(0xFFF5C95C)],
      levelColor: Color(0xFFF5D67B),
      levelIcon: Icons.workspace_premium_outlined,
      tileBg: Color(0xFF3A352B),
      tileBorder: Color(0xFF6B5A34),
      tiles: [
        (Color(0xFFFF8A3D), Color(0xFFE8A45C)),
        (Color(0xFFFFC93A), Color(0xFFE8BC5E)),
        (Color(0xFFFFB02E), Color(0xFFE8BC5E)),
        (Color(0xFFD8D8DC), Color(0xFFC9C9CF)),
      ],
      buttonColors: [Color(0xFFE8930C), Color(0xFFFFB81F), Color(0xFFFFD23F)],
      buttonBorder: Color(0xFFFFE08A),
      buttonText: Color(0xFF2A1A02),
      socialBg: Color(0xFF2B2113),
      socialBorder: Color(0xFF6B5A34),
      starColor: Color(0xFFD8D8DC),
      stars: 2,
      catAsset: 'assets/cat-level2.webp',
    ),
    // L3 Achiever — emerald premium, matching the logo green.
    _CardTheme(
      pageBg: Color(0xFF04100A),
      glow: [Color(0xFF0E5C36), Color(0xFF07251A), Color(0xFF04100A)],
      closeBg: Color(0xFF0B2A1B),
      closeBorder: Color(0xFF1F6B45),
      subtitle: Color(0xFF9FD8B4),
      cardColors: [Color(0xFF10281E), Color(0xFF0A1B13)],
      cardBorder: Color(0xFF19E68C),
      borderWidth: 1.3,
      shadow: Color(0xFF19E68C),
      shadowAlpha: 0.32,
      shadowBlur: 24,
      pillBorder: Color(0xFF19E68C),
      pillBg: Color(0xFF06301D),
      pillText: Color(0xFFB8FFD9),
      catGlow: Color(0xFF19E68C),
      catGlowAlpha: 0.45,
      yearColors: [Colors.white, Color(0xFF7DFFB2)],
      levelColor: Color(0xFF7DFFB2),
      levelIcon: Icons.workspace_premium,
      tileBg: Color(0xFF173528),
      tileBorder: Color(0xFF1F6B45),
      tiles: [
        (Color(0xFFFF8A3D), Color(0xFFE8A45C)),
        (Color(0xFFFFC93A), Color(0xFFE8BC5E)),
        (Color(0xFF19E68C), Color(0xFF7DFFB2)),
        (Color(0xFF7DFFB2), Color(0xFF9FD8B4)),
      ],
      buttonColors: [Color(0xFF00B36B), Color(0xFF19E68C), Color(0xFF7DFFB2)],
      buttonBorder: Color(0xFFB8FFD9),
      buttonText: Color(0xFF03240F),
      socialBg: Color(0xFF0B2A1B),
      socialBorder: Color(0xFF1F6B45),
      starColor: Color(0xFF19E68C),
      stars: 3,
      catAsset: 'assets/cat-level3.webp',
    ),
    // L4 Pro — royal blue/violet, premium badge, star accents.
    _CardTheme(
      pageBg: Color(0xFF070716),
      glow: [Color(0xFF3B2A8F), Color(0xFF171233), Color(0xFF070716)],
      closeBg: Color(0xFF1B1740),
      closeBorder: Color(0xFF4A3FA3),
      subtitle: Color(0xFFBDB2F2),
      cardColors: [Color(0xFF211D42), Color(0xFF141126)],
      cardBorder: Color(0xFF8B7CFF),
      borderWidth: 1.4,
      shadow: Color(0xFF7C4DFF),
      shadowAlpha: 0.38,
      shadowBlur: 26,
      pillBorder: Color(0xFF8B7CFF),
      pillBg: Color(0xFF241B52),
      pillText: Color(0xFFE2DBFF),
      catGlow: Color(0xFF7C4DFF),
      catGlowAlpha: 0.5,
      yearColors: [Colors.white, Color(0xFFB7A6FF)],
      levelColor: Color(0xFFCFC4FF),
      levelIcon: Icons.workspace_premium,
      tileBg: Color(0xFF2A2450),
      tileBorder: Color(0xFF4A3FA3),
      tiles: [
        (Color(0xFFFF8A3D), Color(0xFFE8A45C)),
        (Color(0xFFFFC93A), Color(0xFFE8BC5E)),
        (Color(0xFFB7A6FF), Color(0xFFCFC4FF)),
        (Color(0xFF8B7CFF), Color(0xFFBDB2F2)),
      ],
      buttonColors: [Color(0xFF3D5AFE), Color(0xFF7C4DFF), Color(0xFFB388FF)],
      buttonBorder: Color(0xFFD1C4FF),
      buttonText: Colors.white,
      socialBg: Color(0xFF1B1740),
      socialBorder: Color(0xFF4A3FA3),
      starColor: Color(0xFFFFC93A),
      stars: 4,
      catAsset: 'assets/cat-level4.webp',
    ),
    // L5 Legend — black + gold ultimate, brightest glow, double border.
    _CardTheme(
      pageBg: Color(0xFF050403),
      glow: [Color(0xFF8A5A00), Color(0xFF2E1F04), Color(0xFF050403)],
      closeBg: Color(0xFF2B2113),
      closeBorder: Color(0xFF8A6A1F),
      subtitle: Color(0xFFE8C87A),
      cardColors: [Color(0xFF1F1A10), Color(0xFF0A0906)],
      cardBorder: Color(0xFFFFC21C),
      borderWidth: 2,
      shadow: Color(0xFFFFC21C),
      shadowAlpha: 0.5,
      shadowBlur: 30,
      pillBorder: Color(0xFFFFE08A),
      pillBg: Color(0xFFFFC21C),
      pillText: Color(0xFF1A1202),
      catGlow: Color(0xFFFFC21C),
      catGlowAlpha: 0.6,
      yearColors: [Color(0xFFFFF6D5), Color(0xFFFFC21C)],
      levelColor: Color(0xFFFFD75E),
      levelIcon: Icons.workspace_premium,
      tileBg: Color(0xFF2B2413),
      tileBorder: Color(0xFF8A6A1F),
      tiles: [
        (Color(0xFFFF8A3D), Color(0xFFE8A45C)),
        (Color(0xFFFFC21C), Color(0xFFFFD75E)),
        (Color(0xFFFFD75E), Color(0xFFE8C87A)),
        (Color(0xFFFFE873), Color(0xFFFFD75E)),
      ],
      buttonColors: [Color(0xFFB97E04), Color(0xFFFFC21C), Color(0xFFFFE873)],
      buttonBorder: Color(0xFFFFF6D5),
      buttonText: Color(0xFF1A1202),
      socialBg: Color(0xFF2B2113),
      socialBorder: Color(0xFF8A6A1F),
      starColor: Color(0xFFFFC21C),
      stars: 5,
      catAsset: 'assets/cat-level5.webp',
    ),
  ];

  static _CardTheme forLevel(int level) =>
      levels[(level - 1).clamp(0, levels.length - 1)];
}

class _ShareProgressPageState extends State<ShareProgressPage> {
  final _boundaryKey = GlobalKey();
  bool _sharing = false;

  @override
  Widget build(BuildContext context) {
    final store = PracticeStore.instance;
    final year = DateTime.now().year;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => FutureBuilder<int>(
        future: Gamification.totalXp(),
        builder: (context, snapshot) {
          final xp = snapshot.data ?? 0;
          final level = Gamification.levelForXp(xp);
          final t = _CardTheme.forLevel(level);
          final card = Container(
            padding: const EdgeInsets.fromLTRB(18, 17, 18, 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: t.cardColors,
              ),
              borderRadius: BorderRadius.circular(level >= 5 ? 13 : 15),
              border: Border.all(color: t.cardBorder, width: t.borderWidth),
              boxShadow: [
                BoxShadow(
                    color: t.shadow.withValues(alpha: t.shadowAlpha),
                    blurRadius: t.shadowBlur,
                    spreadRadius: 0),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    ClipRRect(
                        borderRadius: BorderRadius.circular(7),
                        child: Image.asset('assets/fynn-logo.webp',
                            width: 26, height: 26, fit: BoxFit.cover)),
                    const SizedBox(width: 8),
                    const Text('fynn',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 13, vertical: 6),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: t.pillBorder, width: 1.2),
                        color: t.pillBg,
                      ),
                      child: Text('$year PROGRESS',
                          style: TextStyle(
                              color: t.pillText,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 140,
                      height: 96,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(colors: [
                          t.catGlow.withValues(alpha: t.catGlowAlpha),
                          t.catGlow.withValues(alpha: 0),
                        ]),
                      ),
                    ),
                    Image.asset(t.catAsset, height: 96),
                    if (t.stars > 0)
                      Positioned(
                        top: 0,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0; i < t.stars; i++) ...[
                              if (i > 0) const SizedBox(width: 4),
                              Icon(Icons.star,
                                  color: t.starColor, size: 13),
                            ],
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                ShaderMask(
                  shaderCallback: (r) => LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: t.yearColors,
                  ).createShader(r),
                  child: Text('$year',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 50,
                          height: 1.05,
                          fontWeight: FontWeight.w900)),
                ),
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(t.levelIcon, color: t.levelColor, size: 16),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        'Level $level · ${Gamification.levelName(level)} on Fynn!',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: t.levelColor, fontSize: 13.5),
                      ),
                    ),
                  ],
                ),
                ValueListenableBuilder<String?>(
                  valueListenable: UserProfile.username,
                  builder: (_, name, __) => (name == null || name.isEmpty)
                      ? const SizedBox(height: 15)
                      : Padding(
                          padding: const EdgeInsets.only(top: 3, bottom: 12),
                          child: Text('@$name',
                              style: TextStyle(
                                  color: t.levelColor.withValues(alpha: 0.85),
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600)),
                        ),
                ),
                Row(
                  children: [
                    Expanded(
                        child: _ShareTile(
                            theme: t,
                            icon: Icons.local_fire_department,
                            iconColor: t.tiles[0].$1,
                            value: '${store.currentStreak}',
                            label: 'day streak',
                            labelColor: t.tiles[0].$2)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _ShareTile(
                            theme: t,
                            icon: Icons.emoji_events,
                            iconColor: t.tiles[1].$1,
                            value: '${store.longestStreak}',
                            label: 'longest streak',
                            labelColor: t.tiles[1].$2)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                        child: _ShareTile(
                            theme: t,
                            icon: Icons.star,
                            iconColor: t.tiles[2].$1,
                            value: '$xp',
                            label: 'Total XP',
                            labelColor: t.tiles[2].$2)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _ShareTile(
                            theme: t,
                            icon: Icons.verified,
                            iconColor: t.tiles[3].$1,
                            value:
                                '${store.done.length}/${placementQuestions.length}',
                            label: 'questions done',
                            labelColor: t.tiles[3].$2)),
                  ],
                ),
              ],
            ),
          );
          return Scaffold(
            backgroundColor: t.pageBg,
            body: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.85, -0.75),
                  radius: 1.15,
                  colors: t.glow,
                  stops: const [0, 0.45, 1],
                ),
              ),
              child: SafeArea(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(17, 12, 17, 8),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: t.closeBg,
                            border: Border.all(color: t.closeBorder),
                          ),
                          child: const Icon(Icons.close_rounded,
                              color: Color(0xFFE8E0D4), size: 19),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Share your progress and keep\npreparing next year!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 20.5,
                          height: 1.28,
                          fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      'Show off your $year prep milestones',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: t.subtitle, fontSize: 13.5),
                    ),
                    const SizedBox(height: 16),
                    RepaintBoundary(
                      key: _boundaryKey,
                      // L5 gets a premium double gold border.
                      child: level >= 5
                          ? Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFFFFE873),
                                    Color(0xFFB97E04),
                                    Color(0xFFFFC21C),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: card,
                            )
                          : card,
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: _sharing ? null : _share,
                      child: Container(
                        height: 41,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomLeft,
                            end: Alignment.topRight,
                            colors: t.buttonColors,
                          ),
                          borderRadius: BorderRadius.circular(21),
                          border: Border.all(color: t.buttonBorder, width: 1),
                          boxShadow: [
                            BoxShadow(
                                color: t.shadow.withValues(
                                    alpha: level == 1 ? 0.16 : t.shadowAlpha),
                                blurRadius: 18,
                                offset: const Offset(0, 2)),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.share_outlined,
                                color: t.buttonText, size: 17),
                            const SizedBox(width: 9),
                            Text(
                                _sharing
                                    ? 'PREPARING…'
                                    : 'SHARE MY PROGRESS',
                                style: TextStyle(
                                    color: t.buttonText,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.2)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _SocialCircle(kind: 'whatsapp', theme: t, onTap: _share),
                        const SizedBox(width: 18),
                        _SocialCircle(kind: 'instagram', theme: t, onTap: _share),
                        const SizedBox(width: 18),
                        _SocialCircle(kind: 'linkedin', theme: t, onTap: _share),
                        const SizedBox(width: 18),
                        _SocialCircle(kind: 'share', theme: t, onTap: _share),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _share() async {
    if (_sharing) return;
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


class _ShareTile extends StatelessWidget {
  const _ShareTile(
      {required this.theme,
      required this.icon,
      required this.iconColor,
      required this.value,
      required this.label,
      required this.labelColor});
  final _CardTheme theme;
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  final Color labelColor;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(13, 9, 8, 9),
        decoration: BoxDecoration(
          color: theme.tileBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.tileBorder),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value,
                      maxLines: 1,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          height: 1.1,
                          fontWeight: FontWeight.w800)),
                  Text(label,
                      maxLines: 1,
                      style: TextStyle(color: labelColor, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      );
}

class _SocialCircle extends StatelessWidget {
  const _SocialCircle(
      {required this.kind, required this.theme, required this.onTap});
  final String kind;
  final _CardTheme theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Widget inner;
    switch (kind) {
      case 'whatsapp':
        inner = Container(
          width: 27,
          height: 27,
          decoration: const BoxDecoration(
              shape: BoxShape.circle, color: Color(0xFF25D366)),
          child: const Stack(alignment: Alignment.center, children: [
            Icon(Icons.chat_bubble, color: Colors.white, size: 19),
            Icon(Icons.call, color: Color(0xFF25D366), size: 10),
          ]),
        );
      case 'instagram':
        inner = Container(
          width: 27,
          height: 27,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: const LinearGradient(
              begin: Alignment.bottomLeft,
              end: Alignment.topRight,
              colors: [
                Color(0xFFFEDA75),
                Color(0xFFFA7E1E),
                Color(0xFFD62976),
                Color(0xFF962FBF),
                Color(0xFF4F5BD5),
              ],
            ),
          ),
          child: const Icon(Icons.camera_alt_outlined,
              color: Colors.white, size: 16),
        );
      case 'linkedin':
        inner = Container(
          width: 27,
          height: 27,
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              color: const Color(0xFF0A66C2)),
          child: const Center(
            child: Text('in',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    height: 1)),
          ),
        );
      default:
        inner = const Icon(Icons.share_outlined,
            color: Color(0xFFD8CFC0), size: 21);
    }
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: theme.socialBg,
          border: Border.all(color: theme.socialBorder),
        ),
        child: Center(child: inner),
      ),
    );
  }
}

