import 'package:flutter/material.dart';

// Same palette as lib/app.dart — copied so the card matches the app
// without importing its private constants.
const _surface = Color(0xFF111113);
const _raised = Color(0xFF19191C);
const _border = Color(0xFF303034);
const _silver = Color(0xFFD8D8DC);
const _muted = Color(0xFF99999F);
const _white = Color(0xFFF6F6F7);
const _green = Color(0xFF3FB950);

/// Shareable progress card. Pure widget — takes plain ints, no store access,
/// no share logic — so it can be rendered in a [RepaintBoundary] and
/// captured as a PNG, and pumped directly in widget tests.
class ProgressShareCard extends StatelessWidget {
  const ProgressShareCard({
    super.key,
    required this.completed,
    required this.total,
    required this.streak,
    required this.daysThisMonth,
  });

  final int completed;
  final int total;
  final int streak;
  final int daysThisMonth;

  @override
  Widget build(BuildContext context) {
    final progress = total <= 0 ? 0.0 : (completed / total).clamp(0.0, 1.0);
    final percent = (progress * 100).round();
    return Container(
      width: 340,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [_raised, _surface]),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const SizedBox(width: 40, height: 40, child: CustomPaint(painter: _FynnMarkPainter(1))),
            const SizedBox(width: 12),
            const Text('Fynn', style: TextStyle(color: _white, fontSize: 21, fontWeight: FontWeight.w600, letterSpacing: 1.1)),
            const Spacer(),
            const Text('PLACEMENT PREP', style: TextStyle(color: _muted, fontSize: 8, letterSpacing: 1.2, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 28),
          Text('$percent%', style: const TextStyle(color: _white, fontSize: 56, height: 1, fontWeight: FontWeight.w600, letterSpacing: -1.5)),
          const SizedBox(height: 8),
          Text('$completed of $total questions completed', style: const TextStyle(color: _muted, fontSize: 13)),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: const Color(0xFF343438),
              valueColor: const AlwaysStoppedAnimation<Color>(_silver),
            ),
          ),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: _ShareStat(icon: Icons.local_fire_department_rounded, label: '$streak-day streak')),
            const SizedBox(width: 10),
            Expanded(child: _ShareStat(icon: Icons.calendar_month_rounded, label: daysThisMonth == 1 ? '1 day active this month' : '$daysThisMonth days active this month')),
          ]),
          const SizedBox(height: 24),
          const Divider(color: _border, height: 1),
          const SizedBox(height: 14),
          const Text('Fynn — placement prep', style: TextStyle(color: _muted, fontSize: 11)),
        ],
      ),
    );
  }
}

class _ShareStat extends StatelessWidget {
  const _ShareStat({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: _border)),
        child: Row(children: [
          Icon(icon, color: _green, size: 17),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: const TextStyle(color: _silver, fontSize: 11, fontWeight: FontWeight.w600, height: 1.3))),
        ]),
      );
}

/// Silver steps F, copied from lib/app.dart's _FynnMarkPainter.
/// progress 1 draws the mark fully — the share card is a static image.
class _FynnMarkPainter extends CustomPainter {
  const _FynnMarkPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paths = <Path>[
      Path()..moveTo(size.width * .30, size.height * .82)..lineTo(size.width * .30, size.height * .18)..lineTo(size.width * .75, size.height * .18),
      Path()..moveTo(size.width * .30, size.height * .47)..lineTo(size.width * .59, size.height * .47),
      Path()..moveTo(size.width * .36, size.height * .72)..lineTo(size.width * .71, size.height * .37),
      Path()..moveTo(size.width * .56, size.height * .37)..lineTo(size.width * .71, size.height * .37)..lineTo(size.width * .71, size.height * .52),
    ];
    final metrics = paths.expand((path) => path.computeMetrics()).toList();
    var remaining = metrics.fold<double>(0, (sum, metric) => sum + metric.length) * progress.clamp(0.0, 1.0).toDouble();
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * .075
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = _silver.withValues(alpha: .17)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 13);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * .046
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = const LinearGradient(colors: [Colors.white, Color(0xFFBEBEC3), Color(0xFF77777D)]).createShader(Offset.zero & size);
    for (final metric in metrics) {
      final length = remaining.clamp(0.0, metric.length).toDouble();
      if (length > 0) {
        final segment = metric.extractPath(0, length);
        canvas.drawPath(segment, glow);
        canvas.drawPath(segment, stroke);
      }
      remaining -= length;
    }
    if (progress > .86) {
      final fade = ((progress - .86) / .14).clamp(0.0, 1.0).toDouble();
      final point = Offset(size.width * .71, size.height * .37);
      canvas.drawCircle(point, size.width * .09, Paint()..color = _white.withValues(alpha: .2 * fade)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9));
      canvas.drawCircle(point, size.width * .027, Paint()..color = _white.withValues(alpha: fade));
    }
  }

  @override
  bool shouldRepaint(covariant _FynnMarkPainter oldDelegate) => oldDelegate.progress != progress;
}
