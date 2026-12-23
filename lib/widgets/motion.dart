import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

/// Shared motion tokens so every screen moves the same way.
class Motion {
  Motion._();
  static const fast = Duration(milliseconds: 180);
  static const base = Duration(milliseconds: 320);
  static const slow = Duration(milliseconds: 560);
  static const out = Curves.easeOutQuart;
  static const spring = SpringDescription(mass: 1, stiffness: 520, damping: 26);
}

/// Tap target with a spring "press" (scales down, then springs back).
/// Spring physics keep the motion smooth at 90/120 Hz because it is driven by
/// the frame clock, not by fixed-length tweens.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.96,
    this.haptic = true,
    this.glow = false,
    this.glowRadius = 18,
  });
  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final bool haptic;

  /// Adds a soft white highlight that fades in while pressed, shaped by
  /// [glowRadius] so it follows rounded buttons.
  final bool glow;
  final double glowRadius;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );

  void _to(double target) {
    _c.animateWith(
      SpringSimulation(Motion.spring, _c.value, target, _c.velocity),
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.onTap == null) return widget.child;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _to(widget.scale),
      onTapUp: (_) => _to(1),
      onTapCancel: () => _to(1),
      onTap: () {
        if (widget.haptic) HapticFeedback.selectionClick();
        widget.onTap!();
      },
      child: AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (context, child) {
          final v = _c.value;
          Widget out = child!;
          if (widget.glow && widget.scale < 1) {
            final t = ((1 - v) / (1 - widget.scale)).clamp(0.0, 1.0).toDouble();
            out = DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.glowRadius),
                color: Color.fromARGB((t * 46).round(), 255, 255, 255),
              ),
              child: out,
            );
          }
          return Transform.scale(scale: v, child: out);
        },
      ),
    );
  }
}

/// Fades and slides its child up when first shown. Use [delay] (ms) to stagger.
///
/// Driven by one controller + FadeTransition, so each frame only repaints:
/// the child subtree is never rebuilt while animating. Respects the system
/// "reduce motion" setting.
class FadeSlide extends StatefulWidget {
  const FadeSlide({
    super.key,
    required this.child,
    this.delay = 0,
    this.dy = 24,
  });
  final Widget child;
  final int delay;
  final double dy;

  @override
  State<FadeSlide> createState() => _FadeSlideState();
}

class _FadeSlideState extends State<FadeSlide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _t;

  @override
  void initState() {
    super.initState();
    final total = 650 + widget.delay;
    _c = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: total),
    );
    _t = CurvedAnimation(
      parent: _c,
      curve: Interval(widget.delay / total, 1, curve: Motion.out),
    );
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return FadeTransition(
      opacity: _t,
      child: AnimatedBuilder(
        animation: _t,
        child: widget.child,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, widget.dy * (1 - _t.value)),
          child: child,
        ),
      ),
    );
  }
}

/// Number that counts up when first shown.
class CountUp extends StatelessWidget {
  const CountUp(
    this.value, {
    super.key,
    this.decimals = 0,
    this.suffix = '',
    this.style,
    this.duration = const Duration(milliseconds: 1100),
  });
  final double value;
  final int decimals;
  final String suffix;
  final TextStyle? style;
  final Duration duration;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: value),
    duration: duration,
    curve: Curves.easeOutCubic,
    builder: (context, v, _) =>
        Text('${v.toStringAsFixed(decimals)}$suffix', style: style),
  );
}

/// Route with a soft fade + horizontal glide, and a parallax on the page below.
class AppRoute<T> extends PageRouteBuilder<T> {
  AppRoute({required WidgetBuilder builder, super.settings, bool rise = false})
    : super(
        // Opaque: once a page fully covers the one below, Flutter stops
        // painting (and ticking) the covered page. State is still kept.
        opaque: true,
        transitionDuration: const Duration(milliseconds: 480),
        reverseTransitionDuration: const Duration(milliseconds: 380),
        pageBuilder: (context, a, s) => builder(context),
        transitionsBuilder: (context, a, s, child) {
          final curved = a.drive(CurveTween(curve: Motion.out));
          final back = s.drive(CurveTween(curve: Motion.out));
          final enter = rise
              ? Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
              : Tween<Offset>(begin: const Offset(0.07, 0), end: Offset.zero);
          return SlideTransition(
            position: back.drive(
              Tween<Offset>(begin: Offset.zero, end: const Offset(-0.05, 0)),
            ),
            child: FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: curved.drive(enter),
                // One cached texture is moved/faded instead of repainting the
                // whole page every frame of the transition.
                child: RepaintBoundary(child: child),
              ),
            ),
          );
        },
      );
}

/// Bouncy iOS-style physics everywhere + drag with every pointer type.
class SmoothScroll extends MaterialScrollBehavior {
  const SmoothScroll();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.trackpad,
  };
}
