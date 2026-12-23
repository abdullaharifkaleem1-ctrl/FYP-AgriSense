import 'package:flutter/material.dart' hide Text;

import '../widgets/tr_text.dart';

import '../data/produce_data.dart';
import '../theme.dart';
import '../widgets/glass.dart';
import '../widgets/photo_provider.dart';
import 'details_screen.dart';

class ResultArgs {
  const ResultArgs(this.produce, {this.photoPath, this.demo = true});
  final Produce produce;
  final String? photoPath;

  /// True while no vision API is connected: the identification is a sample.
  final bool demo;
}

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, this.args});
  final ResultArgs? args;

  @override
  Widget build(BuildContext context) {
    final a = args ?? const ResultArgs(sindhriMango);
    final p = a.produce;
    final path = a.photoPath;
    final ImageProvider<Object>? photo = photoProvider(path);

    return Scaffold(
      body: AuroraBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              const ScreenHeader(title: 'Scan Result'),
              const SizedBox(height: 18),
              FadeSlide(
                child: Stack(
                  children: [
                    ProduceHero(p, height: 230, photo: photo),
                    Positioned(
                      right: 12,
                      top: 12,
                      child: _ConfidencePill(p.confidence),
                    ),
                    if (a.demo)
                      const Positioned(
                        left: 12,
                        top: 12,
                        child: StatusChip('Demo result', AppColors.mango),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              FadeSlide(
                delay: 60,
                child: Text(
                  p.name,
                  style: AppText.display(28, letterSpacing: -.5),
                ),
              ),
              const SizedBox(height: 2),
              FadeSlide(
                delay: 90,
                child: Row(
                  children: [
                    Text(
                      '(${p.local})',
                      style: AppText.body(13.5, color: AppColors.mint),
                    ),
                    const SizedBox(width: 10),
                    StatusChip(p.kind, AppColors.mint),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FadeSlide(
                delay: 120,
                child: Text(p.about, style: AppText.body(13.5, height: 1.5)),
              ),
              const SizedBox(height: 18),
              FadeSlide(
                delay: 160,
                child: Row(
                  children: [
                    Expanded(
                      child: _Trait(
                        Icons.eco_outlined,
                        'Freshness',
                        p.freshness,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _Trait(
                        Icons.local_florist_outlined,
                        'Ripeness',
                        p.ripeness,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _Trait(
                        Icons.verified_outlined,
                        'Quality',
                        p.quality,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              FadeSlide(
                delay: 220,
                child: GlassCard(
                  radius: 24,
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Nutrition (per 100 g)',
                        style: AppText.display(14.5),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _Stat('Calories', p.kcal.toDouble(), ' kcal', 0),
                          _Stat(
                            'Carbs',
                            p.carbs,
                            ' g',
                            p.carbs % 1 == 0 ? 0 : 1,
                          ),
                          _Stat('Protein', p.protein, ' g', 1),
                          _Stat('Fat', p.fat, ' g', 1),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (a.demo) ...[
                const SizedBox(height: 12),
                FadeSlide(
                  delay: 260,
                  child: Text(
                    'AI identification isn’t connected yet, so this screen shows a sample result. Nutrition values are typical figures for this produce.',
                    style: AppText.body(
                      11.5,
                      height: 1.45,
                      color: AppColors.hint,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 22),
              FadeSlide(
                delay: 300,
                child: GlowButton(
                  label: 'View Full Details',
                  icon: Icons.arrow_forward_rounded,
                  shimmer: true,
                  onPressed: () => Navigator.pushNamed(
                    context,
                    '/details',
                    arguments: DetailsArgs(p),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConfidencePill extends StatelessWidget {
  const _ConfidencePill(this.percent);
  final int percent;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      color: const Color(0xCC0A2119),
      border: Border.all(color: const Color(0x667EE8B1)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.check_circle_rounded, size: 15, color: AppColors.mint),
        const SizedBox(width: 6),
        Text(
          'High Confidence',
          style: AppText.body(
            11.5,
            weight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
        const SizedBox(width: 8),
        CountUp(
          percent.toDouble(),
          suffix: '%',
          style: AppText.display(13, color: AppColors.mint),
        ),
      ],
    ),
  );
}

class _Trait extends StatelessWidget {
  const _Trait(this.icon, this.label, this.value);
  final IconData icon;
  final String label, value;

  @override
  Widget build(BuildContext context) {
    final c = conditionColor(value);
    return GlassCard(
      radius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: c.withAlpha(40),
            ),
            child: Icon(icon, size: 19, color: c),
          ),
          const SizedBox(height: 8),
          Text(label, style: AppText.body(11)),
          const SizedBox(height: 2),
          Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.display(12.5, color: c),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value, this.suffix, this.decimals);
  final String label, suffix;
  final double value;
  final int decimals;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: AppText.body(11.5)),
      const SizedBox(height: 4),
      CountUp(
        value,
        decimals: decimals,
        suffix: suffix,
        style: AppText.display(16),
      ),
    ],
  );
}
