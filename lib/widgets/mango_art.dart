import 'package:flutter/material.dart';

/// A glossy, dew-covered mango drawn with pure Flutter (no image assets).
/// It gently floats and tilts. The painted layer is cached in a
/// RepaintBoundary, so the float animation only moves a texture on the GPU.
class MangoArt extends StatefulWidget {
  const MangoArt({
    super.key,
    this.size = 240,
    this.float = true,
    this.rotate = 0,
  });
  final double size;
  final bool float;
  final double rotate; // radians

  @override
  State<MangoArt> createState() => _MangoArtState();
}

class _MangoArtState extends State<MangoArt>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  );

  @override
  void initState() {
    super.initState();
    if (widget.float) _c.repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return SizedBox(
      width: s,
      height: s,
      child: AnimatedBuilder(
        animation: _c,
        child: RepaintBoundary(
          child: CustomPaint(painter: _MangoPainter(), size: Size(s, s)),
        ),
        builder: (context, child) {
          final t = Curves.easeInOut.transform(_c.value);
          return Transform.translate(
            offset: Offset(0, s * 0.03 * (0.5 - t)),
            child: Transform.rotate(
              angle: widget.rotate + (t - 0.5) * 0.05,
              child: child,
            ),
          );
        },
      ),
    );
  }
}

class _MangoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final bounds = Offset.zero & size;
    Offset pt(double x, double y) => Offset(x * w, y * h);

    final body = Path()
      ..moveTo(.40 * w, .11 * h)
      ..cubicTo(.62 * w, .04 * h, .93 * w, .18 * h, .96 * w, .47 * h)
      ..cubicTo(.99 * w, .74 * h, .80 * w, .97 * h, .58 * w, .97 * h)
      ..cubicTo(.34 * w, .98 * h, .10 * w, .82 * h, .07 * w, .56 * h)
      ..cubicTo(.05 * w, .32 * h, .18 * w, .16 * h, .40 * w, .11 * h)
      ..close();

    // soft ground shadow
    canvas.drawOval(
      Rect.fromCenter(center: pt(.52, .985), width: .66 * w, height: .06 * h),
      Paint()
        ..color = const Color(0x66000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * .03),
    );

    canvas.save();
    canvas.clipPath(body);
    Paint shader(Gradient g) => Paint()..shader = g.createShader(bounds);
    canvas.drawRect(
      bounds,
      shader(
        const RadialGradient(
          center: Alignment(-.35, -.45),
          radius: 1.05,
          colors: [Color(0xFFFFE680), Color(0xFFFFB92E), Color(0xFFEF7B1C)],
          stops: [0, .55, 1],
        ),
      ),
    );
    canvas.drawRect(
      bounds,
      shader(
        const RadialGradient(
          center: Alignment(-.55, -.9),
          radius: .75,
          colors: [Color(0xAA8DB83A), Color(0x008DB83A)],
        ),
      ),
    );
    canvas.drawRect(
      bounds,
      shader(
        const RadialGradient(
          center: Alignment(.75, .7),
          radius: .8,
          colors: [Color(0xAAD8432A), Color(0x00D8432A)],
        ),
      ),
    );
    canvas.drawRect(
      bounds,
      shader(
        const RadialGradient(
          center: Alignment(-.1, -.1),
          radius: 1.0,
          colors: [Color(0x00000000), Color(0x00000000), Color(0x55000000)],
          stops: [0, .72, 1],
        ),
      ),
    );

    // glossy highlight
    canvas.save();
    canvas.translate(.30 * w, .29 * h);
    canvas.rotate(-.6);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: .30 * w, height: .12 * h),
      Paint()
        ..color = const Color(0x66FFFFFF)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * .025),
    );
    canvas.restore();

    // dew drops
    const drops = <List<double>>[
      [.30, .46, .022],
      [.52, .36, .016],
      [.66, .58, .020],
      [.42, .70, .018],
      [.78, .40, .014],
      [.25, .64, .015],
      [.58, .80, .017],
      [.48, .54, .012],
    ];
    for (final d in drops) {
      final c = pt(d[0], d[1]);
      final r = d[2] * w;
      canvas.drawCircle(
        c.translate(r * .25, r * .35),
        r,
        Paint()..color = const Color(0x33000000),
      );
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-.4, -.5),
            colors: [Color(0xBBFFFFFF), Color(0x22FFFFFF)],
          ).createShader(Rect.fromCircle(center: c, radius: r)),
      );
      canvas.drawCircle(
        c.translate(-r * .3, -r * .35),
        r * .28,
        Paint()..color = const Color(0xEEFFFFFF),
      );
    }
    canvas.restore();

    // stem
    final stem = Path()
      ..moveTo(.38 * w, .125 * h)
      ..quadraticBezierTo(.37 * w, .06 * h, .42 * w, .035 * h)
      ..lineTo(.465 * w, .05 * h)
      ..quadraticBezierTo(.43 * w, .08 * h, .45 * w, .125 * h)
      ..close();
    canvas.drawPath(stem, Paint()..color = const Color(0xFF5B6B1F));

    // leaf
    final leaf = Path()
      ..moveTo(.45 * w, .055 * h)
      ..cubicTo(.55 * w, .02 * h, .78 * w, .02 * h, .92 * w, .11 * h)
      ..cubicTo(.78 * w, .16 * h, .56 * w, .14 * h, .45 * w, .055 * h)
      ..close();
    canvas.drawPath(
      leaf,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF63C26A), Color(0xFF1E6B3A)],
        ).createShader(Rect.fromLTWH(.45 * w, .02 * h, .47 * w, .14 * h)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(.47 * w, .06 * h)
        ..quadraticBezierTo(.68 * w, .07 * h, .88 * w, .10 * h),
      Paint()
        ..color = const Color(0x55FFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * .006,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
