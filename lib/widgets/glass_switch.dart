import 'dart:math';

import 'package:flutter/material.dart';

/// Liquid-glass style notification switch, recreated natively:
/// blue pill track, white glass knob that swells into a clear
/// lens while crossing. Tap to flip, or drag the knob across.
class GlassSwitch extends StatefulWidget {
  const GlassSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String? label;

  @override
  State<GlassSwitch> createState() => _GlassSwitchState();
}

class _GlassSwitchState extends State<GlassSwitch>
    with SingleTickerProviderStateMixin {
  static const _trackW = 48.0;
  static const _trackH = 28.0;
  static const _knob = 22.0;
  static const _pad = 3.0;
  static const _blue = Color(0xFF0A84FF);
  static const _offTrack = Color(0xFF3A3A3E);

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: widget.value ? 1 : 0,
  );
  bool _dragging = false;

  @override
  void didUpdateWidget(GlassSwitch old) {
    super.didUpdateWidget(old);
    if (!_dragging && old.value != widget.value) {
      _c.animateTo(widget.value ? 1 : 0, curve: Curves.easeOutCubic);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _commit(bool v) {
    _c.animateTo(v ? 1 : 0, curve: Curves.easeOutCubic);
    if (v != widget.value) widget.onChanged(v);
  }

  Widget _control() => Semantics(
        toggled: widget.value,
        button: true,
        label: widget.label,
        child: GestureDetector(
          onTap: () => _commit(!widget.value),
          onHorizontalDragStart: (_) => setState(() => _dragging = true),
          onHorizontalDragUpdate: (d) {
            final travel = _trackW - _knob - _pad * 2;
            _c.value = (_c.value + d.delta.dx / travel).clamp(0.0, 1.0);
          },
          onHorizontalDragEnd: (_) {
            setState(() => _dragging = false);
            _commit(_c.value >= 0.5);
          },
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final t = _c.value;
              // Lens swell peaks mid-crossing, settles at both ends.
              final swell = sin(pi * t) * (_dragging || _c.isAnimating ? 1 : 0);
              final knobW = _knob * (1 + 0.5 * swell);
              final knobH = _knob * (1 + 0.16 * swell);
              final travel = _trackW - _knob - _pad * 2;
              return Container(
                width: _trackW,
                height: _trackH,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(_trackH / 2),
                  color: Color.lerp(_offTrack, _blue, t),
                  border: Border.all(
                      color: Colors.white.withValues(alpha: 0.14)),
                  boxShadow: [
                    BoxShadow(
                      color: _blue.withValues(alpha: 0.35 * t),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Stack(children: [
                  Positioned(
                    left: _pad + travel * t - (knobW - _knob) / 2,
                    top: (_trackH - knobH) / 2,
                    child: Container(
                      width: knobW,
                      height: knobH,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(knobH / 2),
                        // Glassier (clearer) while swollen mid-crossing.
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white
                                .withValues(alpha: 1 - 0.35 * swell),
                            Colors.white
                                .withValues(alpha: 0.92 - 0.45 * swell),
                          ],
                        ),
                        border: Border.all(
                            color: Colors.white
                                .withValues(alpha: 0.65 * swell)),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x40000000),
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Align(
                        alignment: const Alignment(0, -0.55),
                        child: Container(
                          width: knobW * 0.55,
                          height: knobH * 0.28,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(99),
                            color:
                                Colors.white.withValues(alpha: 0.55),
                          ),
                        ),
                      ),
                    ),
                  ),
                ]),
              );
            },
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (widget.label == null) return _control();
    return Row(children: [
      Expanded(
        child: Text(widget.label!,
            style: const TextStyle(color: Color(0xFFF6F6F7), fontSize: 14)),
      ),
      const SizedBox(width: 8),
      _control(),
    ]);
  }
}
