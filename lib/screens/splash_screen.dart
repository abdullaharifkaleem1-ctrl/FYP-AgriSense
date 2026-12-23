import 'package:flutter/material.dart' hide Text;

import '../widgets/tr_text.dart';

import '../services/auth_service.dart';
import '../theme.dart';
import '../widgets/glass.dart';
import '../widgets/mango_art.dart';

/// Brand moment: logo springs in, the mango floats, the three promises fade up.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..forward();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2600), () {
      if (!mounted) return;
      final a = AuthService.instance;
      Navigator.pushReplacementNamed(
        context,
        (a.isLoggedIn || a.isGuest) ? '/home' : '/welcome',
      );
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Animation<double> _iv(
    double a,
    double b, [
    Curve curve = Curves.easeOutCubic,
  ]) => CurvedAnimation(
    parent: _c,
    curve: Interval(a, b, curve: curve),
  );

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final logo = _iv(0, .55, Curves.elasticOut);
    final title = _iv(.25, .7);
    final sub = _iv(.4, .85);
    final pillars = _iv(.55, 1);
    return Scaffold(
      body: AuroraBackground(
        child: Stack(
          children: [
            Positioned(
              right: -size.width * .18,
              top: size.height * .06,
              child: FadeTransition(
                opacity: _iv(0, .6),
                child: MangoArt(size: size.width * .72, rotate: .35),
              ),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ScaleTransition(
                    scale: logo,
                    child: const LogoBadge(size: 92),
                  ),
                  const SizedBox(height: 20),
                  FadeTransition(
                    opacity: title,
                    child: SlideTransition(
                      position: title.drive(
                        Tween(begin: const Offset(0, .3), end: Offset.zero),
                      ),
                      child: Text(
                        'AgriSense',
                        style: AppText.display(38, letterSpacing: -1),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FadeTransition(
                    opacity: sub,
                    child: Text(
                      'Small choices make a big difference',
                      style: AppText.body(14),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 56,
              child: FadeTransition(
                opacity: pillars,
                child: SlideTransition(
                  position: pillars.drive(
                    Tween(begin: const Offset(0, .4), end: Offset.zero),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _Pillar(Icons.favorite_border_rounded, 'Healthy Food'),
                      _Pillar(Icons.spa_outlined, 'Healthy You'),
                      _Pillar(Icons.public_rounded, 'A Greener Future'),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pillar extends StatelessWidget {
  const _Pillar(this.icon, this.label);
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Icon(icon, color: AppColors.mint, size: 26),
      const SizedBox(height: 8),
      Text(
        label,
        style: AppText.body(
          11.5,
          weight: FontWeight.w600,
          color: AppColors.text,
        ),
      ),
    ],
  );
}
