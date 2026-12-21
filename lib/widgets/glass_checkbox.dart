import 'package:flutter/material.dart';

/// Liquid-glass checkbox, recreated natively: rounded square (or
/// circle variant), translucent glass rim when empty, blue glass
/// fill with a white check when ticked, and a small lens swell
/// while it changes. Sizes follow the kit: 18 / 22 / 28.
class GlassCheckbox extends StatelessWidget {
  const GlassCheckbox({
    super.key,
    required this.checked,
    this.size = 22,
    this.circle = false,
  });

  final bool checked;
  final double size;

  /// Circle variant for single-choice rows (mock setup).
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final radius = circle ? size / 2 : size * 0.32;
    return AnimatedScale(
      scale: checked ? 1.0 : 0.96,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutBack,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: checked
                ? const [
                    Color(0xFF4DA3FF),
                    Color(0xFF0A84FF),
                    Color(0xFF0066D6)
                  ]
                : const [
                    Color(0x2EFFFFFF),
                    Color(0x14FFFFFF),
                    Color(0x0AFFFFFF),
                  ],
          ),
          border: Border.all(
            color: checked
                ? Colors.white.withValues(alpha: 0.35)
                : Colors.white.withValues(alpha: 0.28),
            width: 0.8,
          ),
          boxShadow: checked
              ? [
                  BoxShadow(
                    color: const Color(0xFF0A84FF).withValues(alpha: 0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : const [],
        ),
        child: AnimatedOpacity(
          opacity: checked ? 1 : 0,
          duration: const Duration(milliseconds: 160),
          child: Icon(
            Icons.check_rounded,
            color: Colors.white,
            size: size * 0.72,
          ),
        ),
      ),
    );
  }
}
