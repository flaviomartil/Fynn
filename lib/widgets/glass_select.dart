import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'scroll_reveal.dart';

const _onSurface = Color(0xFFE2E2E9);
const _variant = Color(0xFFC1C6D7);
const _primary = Color(0xFFADC6FF);

/// GlassSelect recreated natively: the glass button swells into the
/// option list — same morph animation/theme as GlassMenu, options
/// fade/slide in one by one, outside tap or Escape closes.
class GlassSelect<T> extends StatefulWidget {
  const GlassSelect({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });
  final String label;
  final T? value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  @override
  State<GlassSelect<T>> createState() => _GlassSelectState<T>();
}

class _GlassSelectState<T> extends State<GlassSelect<T>>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  OverlayEntry? _overlay;
  bool _open = false;

  static const _buttonHeight = 40.0;
  double get _listHeight =>
      (widget.options.length * 44.0 + 16).clamp(0, 336);

  String get _selectedLabel {
    for (final (value, label) in widget.options) {
      if (value == widget.value) return label;
    }
    return widget.label;
  }

  void _openList() {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final origin = box.localToGlobal(Offset.zero);
    final width = box.size.width;
    setState(() => _open = true);
    _controller.forward();
    _overlay = OverlayEntry(
      builder: (overlayContext) => Stack(children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _close,
          ),
        ),
        Positioned(
          top: origin.dy,
          left: origin.dx,
          width: width,
          child: Material(
            color: Colors.transparent,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => _morphingList(context, width),
            ),
          ),
        ),
      ]),
    );
    Overlay.of(context).insert(_overlay!);
  }

  void _close() {
    _controller.reverse().whenComplete(() {
      _overlay?.remove();
      _overlay = null;
      if (mounted) setState(() => _open = false);
    });
  }

  @override
  void dispose() {
    _overlay?.remove();
    _controller.dispose();
    super.dispose();
  }

  BoxDecoration _glass(double radius) => BoxDecoration(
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
              color: Color(0x42000000), blurRadius: 18, offset: Offset(0, 6)),
        ],
      );

  Widget _morphingList(BuildContext context, double width) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final t = reduceMotion
        ? 1.0
        : Curves.easeOutBack.transform(_controller.value.clamp(0, 1));
    final height = _buttonHeight + (_listHeight - _buttonHeight) * t;
    final radius = 18 + (24 - 18) * t;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          width: width,
          height: height,
          decoration: _glass(radius),
          child: Stack(children: [
            if (t < 0.6)
              Positioned.fill(
                child: Opacity(
                  opacity: (1 - t / 0.6).clamp(0, 1),
                  child: _buttonContent(),
                ),
              ),
            if (t > 0.3)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: _listHeight,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: ListView.builder(
                    physics: const SmoothScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: widget.options.length,
                    itemBuilder: (context, i) {
                      final (value, label) = widget.options[i];
                      final start = 0.3 + (i % 8) * 0.05;
                      final itemT = ((t - start) / 0.4).clamp(0.0, 1.0);
                      final selected = value == widget.value;
                      return Opacity(
                        opacity: itemT,
                        child: Transform.translate(
                          offset: Offset(0, 8 * (1 - itemT)),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              _close();
                              widget.onChanged(value);
                            },
                            child: Container(
                              height: 44,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: Row(children: [
                                Expanded(
                                  child: Text(label,
                                      style: TextStyle(
                                          color: selected
                                              ? _primary
                                              : _onSurface,
                                          fontSize: 15,
                                          fontWeight: selected
                                              ? FontWeight.w600
                                              : FontWeight.w500)),
                                ),
                                if (selected)
                                  const Icon(Icons.check_rounded,
                                      color: _primary, size: 18),
                              ]),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }

  // Zip drive row: building icon, one line of text, expand chevron.
  Widget _buttonContent() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(children: [
          const Icon(Icons.corporate_fare_outlined,
              color: _primary, size: 15),
          const SizedBox(width: 8),
          Expanded(
            child: Text(_selectedLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: _onSurface, fontSize: 14, height: 20 / 14)),
          ),
          const Icon(Icons.expand_more_rounded, color: _variant, size: 15),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return Focus(
      onKeyEvent: (node, event) {
        if (_open &&
            event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.escape) {
          _close();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: InkWell(
        onTap: _open ? _close : _openList,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: _buttonHeight,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: const Alignment(-0.6, -1),
              end: const Alignment(0.6, 1),
              colors: [
                Colors.white.withValues(alpha: 0.09),
                Colors.white.withValues(alpha: 0.03),
              ],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
          ),
          child: Opacity(opacity: _open ? 0 : 1, child: _buttonContent()),
        ),
      ),
    );
  }
}
