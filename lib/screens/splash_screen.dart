import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/auth_service.dart';
import '../theme.dart';
import '../widgets/glass.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      final a = AuthService.instance;
      Navigator.pushReplacementNamed(context, (a.isLoggedIn || a.isGuest) ? '/home' : '/welcome');
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: AuroraBackground(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const LogoBadge(size: 110),
                const SizedBox(height: 14),
                Text('AgriSense',
                    style: GoogleFonts.spaceGrotesk(fontSize: 32, fontWeight: FontWeight.w700)),
                const SizedBox(height: 24),
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.lime),
                ),
              ],
            ),
          ),
        ),
      );
}
