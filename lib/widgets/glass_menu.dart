import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const _onSurface = Color(0xFFE2E2E9);

class GlassMenuItem {
  const GlassMenuItem(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

/// GlassMenu recreated natively: a small 3-dots glass button that
/// swells into the menu itself — dots fade away, the glass container
/// springs open to menu size, items fade/slide in staggered. Tap
/// outside or press Escape to close with the reverse morph.
class GlassMenuButton extends StatefulWidget {
  const GlassMenuButton({super.key, required this.items});
  final List<GlassMenuItem> items;

  @override
  State<GlassMenuButton> createState() => _GlassMenuButtonState();
}

class _GlassMenuButtonState extends State<GlassMenuButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  OverlayEntry? _barrier;
  bool _open = false;

  static const _closedSize = 36.0;
  static const _menuWidth = 224.0;
  double get _menuHeight => widget.items.length * 44.0 + 24;

  void _toggle() => _open ? _close() : _openMenu();

  void _openMenu() {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final origin = box.localToGlobal(Offset.zero);
    setState(() => _open = true);
    _controller.forward();
    _barrier = OverlayEntry(
      builder: (overlayContext) => Stack(children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _close,
          ),
        ),
        Positioned(
          top: origin.dy,
          right: MediaQuery.sizeOf(overlayContext).width -
              origin.dx -
              _closedSize,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => Material(
                color: Colors.transparent, child: _morphingGlass(context)),
          ),
        ),
      ]),
    );
    Overlay.of(context).insert(_barrier!);
  }

  void _close() {
    _controller.reverse().whenComplete(() {
      _barrier?.remove();
      _barrier = null;
      if (mounted) setState(() => _open = false);
    });
  }

  @override
  void dispose() {
    _barrier?.remove();
    _controller.dispose();
    super.dispose();
  }

  Widget _morphingGlass(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final t = reduceMotion
        ? 1.0
        : Curves.easeOutBack.transform(_controller.value.clamp(0, 1));
    final width = _closedSize + (_menuWidth - _closedSize) * t;
    final height = _closedSize + (_menuHeight - _closedSize) * t;
    final radius = 999 - (999 - 24) * t;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: const Alignment(-0.6, -1),
              end: const Alignment(0.6, 1),
              colors: [
                Colors.white.withValues(alpha: 0.20),
                Colors.white.withValues(alpha: 0.08),
              ],
            ),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x42000000),
                  blurRadius: 18,
                  offset: Offset(0, 6)),
            ],
          ),
          child: Stack(children: [
            if (t < 0.6)
              Positioned.fill(
                child: Opacity(
                  opacity: (1 - t / 0.6).clamp(0, 1),
                  child: const Icon(Icons.more_horiz_rounded,
                      color: _onSurface, size: 20),
                ),
              ),
            if (t > 0.35)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: _menuHeight,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < widget.items.length; i++)
                        _item(widget.items[i], i, t),
                    ],
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: false,
      onKeyEvent: (node, event) {
        if (_open &&
            event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.escape) {
          _close();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: InkWell(
            onTap: _toggle,
            borderRadius: BorderRadius.circular(999),
            child: Container(
              width: _closedSize,
              height: _closedSize,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.20),
                    Colors.white.withValues(alpha: 0.08),
                  ],
                ),
                borderRadius: BorderRadius.circular(999),
                border:
                    Border.all(color: Colors.white.withValues(alpha: 0.28)),
              ),
              child: Opacity(
                opacity: _open ? 0 : 1,
                child: const Icon(Icons.more_horiz_rounded,
                    color: _onSurface, size: 20),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(GlassMenuItem item, int index, double t) {
    final start = 0.35 + index * 0.08;
    final itemT = ((t - start) / 0.4).clamp(0.0, 1.0);
    return Opacity(
      opacity: itemT,
      child: Transform.translate(
        offset: Offset(0, 8 * (1 - itemT)),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            _close();
            item.onTap();
          },
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(children: [
              Icon(item.icon, color: _onSurface, size: 18),
              const SizedBox(width: 12),
              Expanded(
                child: Text(item.label,
                    style: const TextStyle(
                        color: _onSurface,
                        fontSize: 15,
                        fontWeight: FontWeight.w500)),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
