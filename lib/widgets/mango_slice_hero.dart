import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A giant mango that is sliced into horizontal slabs, floats apart to show
/// its golden flesh and stone, then snaps back together. Loops forever.
/// Pure Flutter (CustomPainter) – no packages, assets or WebView needed.
class MangoSliceHero extends StatefulWidget {
  const MangoSliceHero({super.key, this.period = const Duration(seconds: 9)});
  final Duration period;

  @override
  State<MangoSliceHero> createState() => _MangoSliceHeroState();
}

class _MangoSliceHeroState extends State<MangoSliceHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.period,
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _MangoPainter(_c, widget.period.inMilliseconds / 1000.0),
      size: Size.infinite,
    ),
  );
}

double _ss(double x) {
  x = x.clamp(0.0, 1.0);
  return x * x * (3 - 2 * x);
}

class _MangoPainter extends CustomPainter {
  _MangoPainter(this.anim, this.seconds) : super(repaint: anim);
  final Animation<double> anim;
  final double seconds;

  // cut positions along the fruit, 0 = tip (top) … 1 = base (bottom)
  static const _cuts = [0.0, 0.26, 0.52, 0.76, 1.0];
  static const _tilt = [-0.20, 0.14, -0.10, 0.0];
  static const _pit = [0.0, 0.30, 0.62, 0.36];

  // layout, set per paint
  late double _hm, _w, _yTop, _xc;

  double _half(double t) {
    final u = 1 - t.clamp(0.0, 1.0);
    return _w *
        math.pow(math.sin(math.pi * math.pow(u, 0.85)), 0.62).toDouble();
  }

  double _cx(double t) => _xc - _w * 0.12 * (1 - t) * (1 - t);
  double _y(double t) => _yTop + t * _hm;
  double _ry(double t) => _half(t) * 0.26;

  @override
  void paint(Canvas canvas, Size size) {
    final p = anim.value * seconds;
    _hm = math.min(size.height * 0.50, size.width * 0.95);
    _w = _hm * 0.37;
    _xc = size.width / 2;
    final gap = _hm * 0.15;

    // timeline (9 s): whole → slice → hold → rejoin → whole
    double open(int k) {
      final o = _ss((p - 1.3 - 0.16 * k) / 1.7);
      final c = _ss((p - 6.0 - 0.16 * (3 - k)) / 1.6);
      return o * (1 - c);
    }

    final overall = open(0);
    final sway = math.sin(p / seconds * 2 * math.pi * 2);
    _yTop = size.height * 0.5 - _hm / 2 + sway * _hm * 0.012;

    // ground shadow
    final shadowW = _w * (1.0 + 0.5 * overall);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(_xc, _y(1) + gap * 1.5 * overall + _hm * 0.02),
        width: shadowW * 2.0,
        height: _w * 0.32,
      ),
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, 0.35 - 0.12 * overall)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );

    // draw from the bottom piece upwards so upper slabs overlap lower ones
    for (var k = 3; k >= 0; k--) {
      final o = open(k);
      final dy =
          ((k - 3) + 1.5) * gap * o + math.sin(p * 2.2 + k) * _hm * 0.008 * o;
      final dx =
          (k == 0
              ? -1
              : k == 1
              ? 1
              : 0) *
          _w *
          0.10 *
          o;
      final t0 = _cuts[k], t1 = _cuts[k + 1];
      final pivot = Offset(_cx((t0 + t1) / 2), _y((t0 + t1) / 2));
      canvas.save();
      canvas.translate(dx, dy);
      canvas.translate(pivot.dx, pivot.dy);
      canvas.rotate(_tilt[k] * o + sway * 0.015 * (1 - overall));
      canvas.translate(-pivot.dx, -pivot.dy);
      _piece(canvas, k, t0, t1, o);
      canvas.restore();
    }
  }

  Path _piecePath(int k, double t0, double t1) {
    const n = 22;
    final path = Path();
    final first = k == 0, last = k == 3;
    // left edge, top → bottom
    for (var i = 0; i <= n; i++) {
      final t = t0 + (t1 - t0) * i / n;
      final pt = Offset(_cx(t) - _half(t), _y(t));
      i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
    }
    if (!last) {
      // front half of the bottom cut ellipse: left → right via the bottom
      path.arcTo(
        Rect.fromCenter(
          center: Offset(_cx(t1), _y(t1)),
          width: _half(t1) * 2,
          height: _ry(t1) * 2,
        ),
        math.pi,
        -math.pi,
        false,
      );
    }
    // right edge, bottom → top
    for (var i = n; i >= 0; i--) {
      final t = t0 + (t1 - t0) * i / n;
      path.lineTo(_cx(t) + _half(t), _y(t));
    }
    if (!first) {
      // back half of the top cut ellipse: right → left via the top
      path.arcTo(
        Rect.fromCenter(
          center: Offset(_cx(t0), _y(t0)),
          width: _half(t0) * 2,
          height: _ry(t0) * 2,
        ),
        0,
        -math.pi,
        false,
      );
    }
    path.close();
    return path;
  }

  void _piece(Canvas canvas, int k, double t0, double t1, double o) {
    final path = _piecePath(k, t0, t1);
    final whole = Rect.fromLTWH(_xc - _w, _yTop, _w * 2, _hm);

    // 1) skin colour – one gradient across the whole fruit so slabs line up
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF8DB02A),
            Color(0xFFE6B422),
            Color(0xFFF08A1C),
            Color(0xFFE0562A),
          ],
          stops: [0.0, 0.33, 0.68, 1.0],
        ).createShader(whole),
    );
    canvas.save();
    canvas.clipPath(path);
    // red blush on the right-hand side
    canvas.drawRect(
      whole.inflate(4),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0x00D62F1F), Color(0x00D62F1F), Color(0x88D62F1F)],
          stops: [0.0, 0.45, 1.0],
        ).createShader(whole),
    );
    // cylindrical shading (dark edges, soft light on the left)
    canvas.drawRect(
      whole.inflate(4),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0x66000000),
            Color(0x00000000),
            Color(0x00000000),
            Color(0x77000000),
          ],
          stops: [0.0, 0.28, 0.62, 1.0],
        ).createShader(whole),
    );
    // specular highlight
    final mid = (t0 + t1) / 2;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(_cx(mid) - _half(mid) * 0.52, _y(mid)),
        width: _w * 0.22,
        height: (t1 - t0) * _hm * 0.62,
      ),
      Paint()
        ..color = const Color(0x55FFFFFF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.restore();

    // 2) cut face (flesh) on the top of every slab except the tip
    if (k > 0 && o > 0.02) _face(canvas, k, t0);

    // 3) stem on the tip
    if (k == 0) {
      final top = Offset(_cx(0), _y(0));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: top.translate(0, -_hm * 0.005),
            width: _w * 0.12,
            height: _hm * 0.06,
          ),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFF5B3A17),
      );
    }
  }

  void _face(Canvas canvas, int k, double t) {
    final c = Offset(_cx(t), _y(t));
    final hw = _half(t), hh = _ry(t);
    final outer = Rect.fromCenter(center: c, width: hw * 2, height: hh * 2);
    // pith / skin rim
    canvas.drawOval(outer, Paint()..color = const Color(0xFFF1D77C));
    final flesh = Rect.fromCenter(center: c, width: hw * 1.9, height: hh * 1.9);
    canvas.drawOval(
      flesh,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.2, -0.3),
          radius: 0.95,
          colors: [Color(0xFFFFD34E), Color(0xFFFFB014), Color(0xFFF08800)],
          stops: [0.0, 0.62, 1.0],
        ).createShader(flesh),
    );
    canvas.save();
    canvas.clipPath(Path()..addOval(flesh));
    // fibres
    final fib = Paint()
      ..color = const Color(0x33B85F00)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < 16; i++) {
      final a = i / 16 * 2 * math.pi + k;
      canvas.drawLine(c, c + Offset(math.cos(a) * hw, math.sin(a) * hh), fib);
    }
    // stone
    final ps = _pit[k];
    if (ps > 0) {
      final stone = Rect.fromCenter(
        center: c,
        width: hw * 1.1 * ps,
        height: hh * 1.5 * ps,
      );
      canvas.drawOval(
        stone.inflate(3),
        Paint()
          ..color = const Color(0x55A85A00)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawOval(stone, Paint()..color = const Color(0xFFFBE9B0));
    }
    // juicy sheen
    canvas.drawOval(
      Rect.fromCenter(
        center: c.translate(-hw * 0.35, -hh * 0.35),
        width: hw * 0.7,
        height: hh * 0.38,
      ),
      Paint()
        ..color = const Color(0x66FFFFFF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MangoPainter old) => false; // driven by [anim]
}
