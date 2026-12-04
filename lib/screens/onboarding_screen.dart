import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/auth_service.dart';
import '../theme.dart';
import '../widgets/glass.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;
  String _lang = AuthService.instance.language;

  static const _languages = ['English', 'اردو (Urdu)'];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await AuthService.instance.setOnboarded();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/signup');
  }

  void _next() {
    if (_page == 2) {
      _finish();
    } else {
      _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  Widget _title(String t, String sub) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t, style: GoogleFonts.spaceGrotesk(fontSize: 28, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(sub, style: const TextStyle(color: AppColors.muted, fontSize: 15)),
          const SizedBox(height: 24),
        ],
      );

  Widget _scanPage() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(child: Padding(padding: EdgeInsets.only(bottom: 22), child: EmojiOrb('📸'))),
          _title('Scan your produce', 'Take a photo of a fruit or vegetable and AgriSense tells you what it is and how fresh it looks.'),
          const GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Bullet(Icons.search, 'Identifies the produce and local varieties'),
                SizedBox(height: 14),
                _Bullet(Icons.eco_outlined, 'Fresh, Good, Ripe, Overripe or Visible Defect'),
                SizedBox(height: 14),
                _Bullet(Icons.percent, 'Shows how confident the result is'),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text('Language', style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final l in _languages)
                ChoiceChip(
                  label: Text(l),
                  selected: _lang == l,
                  selectedColor: const Color(0x667CE23B),
                  onSelected: (_) {
                    setState(() => _lang = l);
                    AuthService.instance.setLanguage(l);
                  },
                ),
            ],
          ),
        ],
      );

  Widget _nutritionPage() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(child: Padding(padding: EdgeInsets.only(bottom: 22), child: EmojiOrb('🥗'))),
          _title('Know what you eat', 'Find nutrition details for each item and ask the AI Expert follow-up questions.'),
          const GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Bullet(Icons.local_fire_department_outlined, 'Calories, carbs, fibre and vitamins'),
                SizedBox(height: 14),
                _Bullet(Icons.restaurant_outlined, 'Recipes and storage tips'),
                SizedBox(height: 14),
                _Bullet(Icons.chat_bubble_outline, 'Ask the AI Expert about ripeness and use'),
              ],
            ),
          ),
        ],
      );

  Widget _cameraPage() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(child: Padding(padding: EdgeInsets.only(bottom: 22), child: EmojiOrb('♻️'))),
          _title('Waste less food', 'Track what you have at home and use it before it spoils. To scan, AgriSense needs your camera.'),
          const GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Bullet(Icons.kitchen_outlined, 'Inventory with use-by reminders'),
                SizedBox(height: 14),
                _Bullet(Icons.photo_camera_outlined, 'Camera is used only to scan produce photos'),
                SizedBox(height: 14),
                _Bullet(Icons.lock_outline, 'We ask permission when you first scan. You can turn it off any time.'),
              ],
            ),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        body: AuroraBackground(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _finish,
                      child: const Text('Skip', style: TextStyle(color: AppColors.muted)),
                    ),
                  ),
                  Expanded(
                    child: PageView(
                      controller: _controller,
                      onPageChanged: (i) => setState(() => _page = i),
                      children: [
                        SingleChildScrollView(child: _scanPage()),
                        SingleChildScrollView(child: _nutritionPage()),
                        SingleChildScrollView(child: _cameraPage()),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < 3; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _page == i ? 22 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: _page == i ? AppColors.lime : const Color(0x4DFFFFFF),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  GlowButton(label: _page == 2 ? 'Allow & Continue' : 'Next', onPressed: _next),
                ],
              ),
            ),
          ),
        ),
      );
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.icon, this.text);
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, color: AppColors.lime),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
        ],
      );
}
