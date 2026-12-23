import 'package:flutter/material.dart' hide Text;

import '../l10n.dart';
import '../services/auth_service.dart';
import '../theme.dart';
import '../widgets/floating_produce.dart';
import '../widgets/glass.dart';
import '../widgets/tr_text.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final urdu = AppLang.instance.isUrdu;
    return Scaffold(
      body: AuroraBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(26, 8, 26, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Pressable(
                        onTap: () async {
                          await AppLang.instance.set(
                            urdu ? AppLang.english : AppLang.urdu,
                          );
                          if (mounted) setState(() {});
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            color: const Color(0x1AFFFFFF),
                            border: Border.all(color: const Color(0x33FFFFFF)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.language_rounded,
                                size: 16,
                                color: AppColors.mint,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                urdu ? 'English' : 'اردو',
                                style: AppText.body(
                                  13,
                                  weight: FontWeight.w600,
                                  color: AppColors.text,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: size.height * .02),
                    FadeSlide(
                      child: FloatingProduce(
                        height: (size.height * .36).clamp(230.0, 340.0),
                      ),
                    ),
                    const SizedBox(height: 6),
                    FadeSlide(
                      delay: 120,
                      child: Text(
                        'AgriSense',
                        style: AppText.display(
                          38,
                          letterSpacing: urdu ? 0 : -1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    FadeSlide(
                      delay: 180,
                      child: Text(
                        'Smarter Choices\nHealthier You',
                        textAlign: TextAlign.center,
                        style: AppText.body(
                          16,
                          height: 1.45,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    FadeSlide(
                      delay: 260,
                      child: GlowButton(
                        label: 'Get Started',
                        icon: Icons.arrow_forward_rounded,
                        shimmer: true,
                        onPressed: () => Navigator.pushNamed(
                          context,
                          AuthService.instance.onboarded
                              ? '/signup'
                              : '/onboarding',
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FadeSlide(
                      delay: 320,
                      child: GlassButton(
                        onPressed: () => Navigator.pushNamed(context, '/login'),
                        child: Text('Log In', style: AppText.display(15)),
                      ),
                    ),
                    const SizedBox(height: 18),
                    FadeSlide(
                      delay: 380,
                      child: Text(
                        'Scan  ·  Learn  ·  Eat  ·  Live Better',
                        style: AppText.body(12, color: AppColors.hint),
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
}
