import 'package:flutter/material.dart';

/// Black tinted liquid-glass button, recreated natively from the
/// liquid-glass demo's black variant: dark pill, glass highlight
/// along the top edge, refraction rim, and a pull effect — hold
/// and drag and it follows the pointer a little, swelling like
/// a lens. Same height as the buttons it replaces (49).
class GlassButton extends StatefulWidget {
  const GlassButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.style,
    this.height = 49,
    this.fontSize = 15,
    this.horizontalPadding = 20,
  })  : icon = null,
        label = null;

  const GlassButton.icon({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.label,
    this.style,
    this.height = 49,
    this.fontSize = 15,
    this.horizontalPadding = 20,
  }) : child = null;

  final VoidCallback? onPressed;
  final Widget? child;
  final Widget? icon;
  final Widget? label;

  /// Accepted so existing call sites keep compiling; the glass
  /// design owns its own colours.
  final Object? style;
  final double height;
  final double fontSize;
  final double horizontalPadding;

  @override
  State<GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<GlassButton> {
  Offset _pull = Offset.zero;
  bool _down = false;

  void _reset() => setState(() {
        _pull = Offset.zero;
        _down = false;
      });

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final content = widget.child ??
        Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.icon != null) ...[
              widget.icon!,
              const SizedBox(width: 8),
            ],
            if (widget.label != null) Flexible(fit: FlexFit.loose, child: widget.label!),
          ],
        );
    return GestureDetector(
      onTap: widget.onPressed,
      onTapDown: enabled ? (_) => setState(() => _down = true) : null,
      onTapUp: enabled ? (_) => _reset() : null,
      onTapCancel: enabled ? _reset : null,
      onPanUpdate: enabled
          ? (d) => setState(() {
                // Pull: follow the pointer, capped, like the demo.
                final next = _pull + d.delta * 0.35;
                _pull = Offset(
                  next.dx.clamp(-10.0, 10.0),
                  next.dy.clamp(-6.0, 6.0),
                );
              })
          : null,
      onPanEnd: enabled ? (_) => _reset() : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(_pull.dx, _pull.dy, 0),
        transformAlignment: Alignment.center,
        height: widget.height,
        padding: EdgeInsets.symmetric(horizontal: widget.horizontalPadding),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.height / 2),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: enabled
                ? const [
                    Color(0xFF3A3A3E),
                    Color(0xFF17171A),
                    Color(0xFF0A0A0C),
                  ]
                : const [
                    Color(0xFF26262A),
                    Color(0xFF1A1A1D),
                    Color(0xFF141416),
                  ],
            stops: const [0, 0.45, 1],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: enabled ? 0.28 : 0.12),
            width: 0.8,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: _down ? 14 : 8,
              offset: const Offset(0, 4),
            ),
            // Glass rim light along the bottom edge.
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.10),
              blurRadius: 1,
              offset: const Offset(0, -1),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            IconTheme(
              data: IconThemeData(
                color: enabled ? Colors.white : Colors.white38,
                size: 19,
              ),
              child: DefaultTextStyle(
                style: TextStyle(
                  color: enabled ? Colors.white : Colors.white38,
                  fontSize: widget.fontSize,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Roboto',
                ),
                child: content,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
