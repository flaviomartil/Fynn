import 'package:flutter/material.dart';

/// Lenis-style smooth scrolling, Flutter-native equivalent (Lenis is a
/// web library): gentle bouncing physics with a softer spring so
/// flings glide and settle instead of stopping abruptly.
class SmoothScrollPhysics extends BouncingScrollPhysics {
  const SmoothScrollPhysics({super.parent});

  @override
  SmoothScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      SmoothScrollPhysics(parent: buildParent(ancestor));

  @override
  SpringDescription get spring => const SpringDescription(
        mass: 0.8,
        stiffness: 90,
        damping: 16,
      );

  // Slightly longer glide on fling, like Lenis lerp smoothing.
  @override
  double carriedMomentum(double existingVelocity) =>
      super.carriedMomentum(existingVelocity) * 1.15;
}

/// Reveal-on-scroll: fades + slides the child up the first time it
/// enters the viewport while scrolling. Runs once, then stays put.
/// Respects reduced motion (MediaQuery.disableAnimations): shows the
/// child immediately with no animation.
class RevealOnScroll extends StatefulWidget {
  const RevealOnScroll({super.key, required this.child, this.delayMs = 0});
  final Widget child;

  /// Small stagger between neighbouring sections (capped by caller).
  final int delayMs;

  @override
  State<RevealOnScroll> createState() => _RevealOnScrollState();
}

class _RevealOnScrollState extends State<RevealOnScroll>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  ScrollPosition? _position;
  bool _revealed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _revealed = true;
      _controller.value = 1;
      return;
    }
    final position = Scrollable.maybeOf(context)?.position;
    if (position != _position) {
      _position?.removeListener(_checkVisible);
      _position = position;
      _position?.addListener(_checkVisible);
    }
    // Check after first layout so on-screen sections reveal on open.
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkVisible());
  }

  void _checkVisible() {
    if (_revealed || !mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final screenHeight = MediaQuery.sizeOf(context).height;
    // Reveal when the top edge is inside the lower 92% of the screen.
    if (top < screenHeight * 0.92) {
      _revealed = true;
      _position?.removeListener(_checkVisible);
      if (widget.delayMs > 0) {
        Future<void>.delayed(Duration(milliseconds: widget.delayMs), () {
          if (mounted) _controller.forward();
        });
      } else {
        _controller.forward();
      }
    }
  }

  @override
  void dispose() {
    _position?.removeListener(_checkVisible);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved =
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.045),
          end: Offset.zero,
        ).animate(curved),
        child: widget.child,
      ),
    );
  }
}
