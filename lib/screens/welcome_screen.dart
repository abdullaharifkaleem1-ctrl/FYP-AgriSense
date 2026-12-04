import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/auth_service.dart';
import '../theme.dart';
import '../widgets/glass.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: AuroraBackground(
          showFruits: false,
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const FadeSlide(child: LogoBadge(size: 64)),
                      const SizedBox(height: 22),
                      FadeSlide(
                        delay: 80,
                        child: Text('Know your\nproduce.',
                            style: GoogleFonts.spaceGrotesk(fontSize: 42, fontWeight: FontWeight.w700, height: 1.05)),
                      ),
                      const SizedBox(height: 12),
                      const FadeSlide(
                        delay: 140,
                        child: Text(
                          'Scan any fruit or vegetable. See how fresh it is, what is in it and how to use it before it goes to waste.',
                          style: TextStyle(color: AppColors.muted, fontSize: 15, height: 1.45),
                        ),
                      ),
                      const SizedBox(height: 28),
                      FadeSlide(
                        delay: 220,
                        child: GlassCard(
                          padding: const EdgeInsets.all(18),
                          radius: 28,
                          child: Row(
                            children: [
                              const EmojiOrb('🥭', size: 70),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Chaunsa mango',
                                        style: GoogleFonts.spaceGrotesk(fontSize: 18, fontWeight: FontWeight.w700)),
                                    const SizedBox(height: 8),
                                    const StatusChip('Ripe', Color(0xFFFFC85C)),
                                  ],
                                ),
                              ),
                              const ConfidenceRing(percent: 88, color: Color(0xFFFFC85C), size: 54),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      FadeSlide(
                        delay: 300,
                        child: GlowButton(
                          label: 'Get Started',
                          onPressed: () => Navigator.pushNamed(
                              context, AuthService.instance.onboarded ? '/signup' : '/onboarding'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FadeSlide(
                        delay: 360,
                        child: GlassButton(
                          onPressed: () => Navigator.pushNamed(context, '/login'),
                          child: const Text('Log In', style: TextStyle(fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
