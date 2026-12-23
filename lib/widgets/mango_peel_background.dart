import 'package:flutter/material.dart';

import 'floating_produce.dart';
import 'glass.dart';

/// Auth-screen backdrop: the shared aurora background with a floating cluster
/// of fruit and vegetables on top. (The old hard-edged fade strip that showed
/// as a horizontal line is gone: the aurora is painted as one continuous layer.)
///
/// Put your form in [child]; pad its top with [heroHeight] so the produce
/// stays visible above it.
class MangoPeelBackground extends StatelessWidget {
  const MangoPeelBackground({
    super.key,
    required this.child,
    this.heroFraction = 0.42,
  });

  final Widget child;
  final double heroFraction;

  static double heroHeight(BuildContext context, {double fraction = 0.42}) {
    final h = MediaQuery.sizeOf(context).height;
    return (h * fraction).clamp(220.0, 360.0);
  }

  @override
  Widget build(BuildContext context) {
    final hero = heroHeight(context, fraction: heroFraction);
    return AuroraBackground(
      child: Stack(
        children: [
          Positioned(
            top: MediaQuery.paddingOf(context).top + 8,
            left: 0,
            right: 0,
            height: hero - 30,
            child: IgnorePointer(child: FloatingProduce(height: hero - 30)),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}
