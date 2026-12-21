import 'package:flutter/material.dart';

// Same palette as lib/app.dart — copied so the card matches the app
// without importing its private constants.
const _surface = Color(0xFF111113);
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
        color: _surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset('assets/fynn-logo.webp',
                    width: 40,
                    height: 40,
                    cacheWidth: 80,
                    cacheHeight: 80,
                    fit: BoxFit.cover)),
            const SizedBox(width: 12),
            const Text('Fynn',
                style: TextStyle(
                    color: _white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Roboto',
                    letterSpacing: 1.1)),
            const Spacer(),
            const Text('PLACEMENT PREP',
                style: TextStyle(
                    color: _muted,
                    fontSize: 8,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 28),
          Text('$percent%',
              style: const TextStyle(
                  color: _white,
                  fontSize: 64,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Roboto',
                  letterSpacing: -1.5)),
          const SizedBox(height: 8),
          Text('$completed of $total questions completed',
              style: const TextStyle(color: _muted, fontSize: 13)),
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
            Expanded(
                child: _ShareStat(
                    icon: Icons.local_fire_department_rounded,
                    label: '$streak-day streak')),
            const SizedBox(width: 10),
            Expanded(
                child: _ShareStat(
                    icon: Icons.calendar_month_rounded,
                    label: daysThisMonth == 1
                        ? '1 day active this month'
                        : '$daysThisMonth days active this month')),
          ]),
          const SizedBox(height: 24),
          const Divider(color: _border, height: 1),
          const SizedBox(height: 14),
          const Text('Fynn — placement prep',
              style: TextStyle(color: _muted, fontSize: 11)),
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
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _border),
        ),
        child: Row(children: [
          Icon(icon, color: _green, size: 17),
          const SizedBox(width: 8),
          Expanded(
              child: Text(label,
                  style: const TextStyle(
                      color: _silver,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Roboto',
                      height: 1.3))),
        ]),
      );
}
