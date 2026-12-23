import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';
import 'mango_art.dart';

/// A cluster of fruit and vegetables bobbing gently around a mango.
class FloatingProduce extends StatefulWidget {
  const FloatingProduce({super.key, this.height = 300});
  final double height;
  @override
  State<FloatingProduce> createState() => _FloatingProduceState();
}

class _Item {
  const _Item(this.emoji, this.dx, this.dy, this.size, this.phase);
  final String emoji;
  final double dx,
      dy,
      size,
      phase; // dx -1..1 across width, dy 0..1 down height
}

class _FloatingProduceState extends State<FloatingProduce>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  )..repeat();

  static const _back = [
    _Item('🥬', -.92, .50, 46, 1.0),
    _Item('🍌', .94, .52, 48, 2.2),
    _Item('🍉', -.34, .02, 42, 3.1),
    _Item('🍐', .36, .0, 42, 4.0),
  ];
  static const _front = [
    _Item('🍅', -.70, .22, 54, 0.3),
    _Item('🥕', .72, .20, 56, 1.7),
    _Item('🍊', -.58, .84, 48, 2.9),
    _Item('🍎', .60, .86, 50, 3.8),
    _Item('🫑', .02, .98, 38, 5.0),
  ];

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _place(_Item it, double w, double h) => Positioned(
    left: w / 2 + it.dx * (w / 2 - it.size / 2) - it.size / 2,
    top: it.dy * (h - it.size),
    child: AnimatedBuilder(
      animation: _c,
      // The emoji is rasterised once; only a transform changes per frame.
      child: RepaintBoundary(
        child: Text(it.emoji, style: TextStyle(fontSize: it.size * .85)),
      ),
      builder: (context, child) {
        final t = _c.value * 2 * math.pi;
        return Transform.translate(
          offset: Offset(
            5 * math.sin(t + it.phase),
            8 * math.cos(t + it.phase),
          ),
          child: Transform.rotate(
            angle: .14 * math.sin(t + it.phase),
            child: child,
          ),
        );
      },
    ),
  );

  @override
  Widget build(BuildContext context) {
    final h = widget.height;
    return SizedBox(
      height: h,
      child: LayoutBuilder(
        builder: (context, box) {
          final w = math.min(box.maxWidth, 440.0);
          return Center(
            child: SizedBox(
              width: w,
              height: h,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Center(
                    child: Container(
                      width: h * .9,
                      height: h * .9,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.mango.withAlpha(60),
                            AppColors.mango.withAlpha(0),
                          ],
                        ),
                      ),
                    ),
                  ),
                  for (final it in _back) _place(it, w, h),
                  Center(child: MangoArt(size: h * .74)),
                  for (final it in _front) _place(it, w, h),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
