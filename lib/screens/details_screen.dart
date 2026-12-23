import 'dart:math' as math;

import 'package:flutter/material.dart' hide Text;

import '../widgets/tr_text.dart';

import '../data/produce_data.dart';
import '../data/stores.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/glass.dart';
import '../widgets/recipe_sheet.dart';

class DetailsArgs {
  const DetailsArgs(this.produce, {this.tab = 0});
  final Produce produce;
  final int tab;
}

class DetailsScreen extends StatefulWidget {
  const DetailsScreen({super.key, required this.args});
  final DetailsArgs args;
  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  late int _tab = widget.args.tab;

  Produce get p => widget.args.produce;

  Widget _content() {
    switch (_tab) {
      case 1:
        return _NutritionView(p);
      case 2:
        return _HealthView(p);
      case 3:
        return _RecipesView(p);
      default:
        return _OverviewView(p);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: AuroraBackground(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: ScreenHeader(
                title: '${p.kind} Details',
                trailing: AnimatedBuilder(
                  animation: FavoritesStore.instance,
                  builder: (context, _) {
                    final fav = FavoritesStore.instance.has(p.id);
                    return GlassIconButton(
                      fav
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: fav ? AppColors.rose : AppColors.text,
                      onTap: () => FavoritesStore.instance.toggle(p.id),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: PillTabs(
                labels: const ['Overview', 'Nutrition', 'Health', 'Recipes'],
                selected: _tab,
                onChanged: (i) => setState(() => _tab = i),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GlassCard(
                radius: 24,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    ProduceThumb(p, size: 76, radius: 18, hero: true),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.name, style: AppText.display(19)),
                          const SizedBox(height: 2),
                          Text(
                            '(${p.local})',
                            style: AppText.body(12.5, color: AppColors.mint),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: [
                              StatusChip(p.kind, AppColors.mint),
                              StatusChip(
                                p.seasonLabel,
                                p.inSeason ? AppColors.mango : AppColors.hint,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 380),
                switchInCurve: Motion.out,
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: anim.drive(
                      Tween(begin: const Offset(.04, 0), end: Offset.zero),
                    ),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(
                  key: ValueKey('${p.id}-$_tab'),
                  child: _content(),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------

class _OverviewView extends StatelessWidget {
  const _OverviewView(this.p);
  final Produce p;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
    children: [
      FadeSlide(child: Text(p.about, style: AppText.body(14, height: 1.5))),
      const SizedBox(height: 22),
      const FadeSlide(delay: 40, child: SectionHeader('Health Benefits')),
      const SizedBox(height: 12),
      for (var i = 0; i < p.benefits.length; i++)
        FadeSlide(
          delay: 80 + i * 60,
          dy: 18,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GlassCard(
              radius: 22,
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: p.accent.withAlpha(46),
                      border: Border.all(color: p.accent.withAlpha(110)),
                    ),
                    child: Icon(p.benefits[i].icon, size: 22, color: p.accent),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.benefits[i].title, style: AppText.display(15)),
                        const SizedBox(height: 3),
                        Text(
                          p.benefits[i].text,
                          style: AppText.body(12.5, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}

// ---------------------------------------------------------------------------

class _NutritionView extends StatelessWidget {
  const _NutritionView(this.p);
  final Produce p;

  // Daily values used for the %DV bars (US FDA reference).
  static const _dv = {
    'Carbs': 275.0,
    'Protein': 50.0,
    'Fat': 78.0,
    'Fiber': 28.0,
  };

  Widget _grid(List<Nutrient> list) => LayoutBuilder(
    builder: (context, box) {
      final w = (box.maxWidth - 12) / 2;
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (var i = 0; i < list.length; i++)
            SizedBox(
              width: w,
              child: FadeSlide(
                delay: 120 + i * 50,
                dy: 16,
                child: GlassCard(
                  radius: 20,
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          color: list[i].color.withAlpha(46),
                        ),
                        child: Icon(
                          list[i].icon,
                          size: 21,
                          color: list[i].color,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              list[i].name,
                              style: AppText.display(12.5),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              list[i].amount,
                              style: AppText.body(
                                12.5,
                                weight: FontWeight.w600,
                                color: AppColors.text,
                              ),
                            ),
                            Text(
                              list[i].note,
                              style: AppText.body(10.5),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final macros = <(String, double, Color)>[
      ('Carbs', p.carbs, AppColors.mango),
      ('Protein', p.protein, AppColors.sky),
      ('Fat', p.fat, AppColors.rose),
      ('Fiber', p.fiber, AppColors.mint),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
      children: [
        FadeSlide(
          child: GlassCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                SizedBox(
                  width: 156,
                  height: 156,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 1200),
                        curve: Curves.easeOutCubic,
                        builder: (context, v, _) => CustomPaint(
                          size: const Size(156, 156),
                          painter: _RingPainter(
                            [p.carbs * 4, p.protein * 4, p.fat * 9],
                            const [
                              AppColors.mango,
                              AppColors.sky,
                              AppColors.rose,
                            ],
                            v,
                          ),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CountUp(
                            p.kcal.toDouble(),
                            style: AppText.display(34),
                          ),
                          Text('kcal', style: AppText.body(12)),
                          Text(
                            'per 100 g',
                            style: AppText.body(11, color: AppColors.hint),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                for (final m in macros)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: m.$3,
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          width: 58,
                          child: Text(
                            m.$1,
                            style: AppText.body(13, color: AppColors.text),
                          ),
                        ),
                        SizedBox(
                          width: 54,
                          child: Text(
                            '${m.$2 % 1 == 0 ? m.$2.toInt() : m.$2} g',
                            style: AppText.body(
                              13,
                              weight: FontWeight.w600,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                        Expanded(
                          child: SlimBar(value: m.$2 / _dv[m.$1]!, color: m.$3),
                        ),
                        SizedBox(
                          width: 48,
                          child: Text(
                            '${(m.$2 / _dv[m.$1]! * 100).round()}% DV',
                            textAlign: TextAlign.right,
                            style: AppText.body(11),
                          ),
                        ),
                      ],
                    ),
                  ),
                Text(
                  'DV = share of the recommended daily value. Figures are approximate.',
                  style: AppText.body(10.5, color: AppColors.hint),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        const FadeSlide(delay: 80, child: SectionHeader('Vitamins')),
        const SizedBox(height: 12),
        _grid(p.vitamins),
        const SizedBox(height: 22),
        const FadeSlide(delay: 160, child: SectionHeader('Minerals')),
        const SizedBox(height: 12),
        _grid(p.minerals),
        const SizedBox(height: 22),
        FadeSlide(
          delay: 260,
          child: GlassCard(
            radius: 24,
            tint: const Color(0x26FFB23E),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.lightbulb_outline_rounded,
                  color: AppColors.mango,
                  size: 26,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Did you know?', style: AppText.display(14)),
                      const SizedBox(height: 4),
                      Text(
                        p.benefits.first.text,
                        style: AppText.body(12.5, height: 1.45),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.parts, this.colors, this.progress);
  final List<double> parts;
  final List<Color> colors;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 14.0;
    final rect =
        Offset(stroke / 2, stroke / 2) &
        Size(size.width - stroke, size.height - stroke);
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = const Color(0x1AFFFFFF),
    );
    final total = parts.fold<double>(0, (a, b) => a + b);
    if (total <= 0) return;
    const gap = .09;
    var start = -math.pi / 2;
    for (var i = 0; i < parts.length; i++) {
      final full = parts[i] / total * math.pi * 2;
      final sweep = math.max(0.0, full - gap) * progress;
      canvas.drawArc(
        rect,
        start + gap / 2,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round
          ..color = colors[i],
      );
      start += full;
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.progress != progress;
}

// ---------------------------------------------------------------------------

class _HealthView extends StatelessWidget {
  const _HealthView(this.p);
  final Produce p;

  Widget _note(IconData icon, Color color, String title, String text) =>
      GlassCard(
        radius: 22,
        tint: color.withAlpha(34),
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.display(14.5)),
                  const SizedBox(height: 4),
                  Text(text, style: AppText.body(13, height: 1.45)),
                ],
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
    children: [
      FadeSlide(
        child: _note(
          Icons.kitchen_outlined,
          AppColors.mint,
          'Storage',
          p.storage,
        ),
      ),
      const SizedBox(height: 12),
      FadeSlide(
        delay: 70,
        child: _note(
          Icons.info_outline_rounded,
          AppColors.mango,
          'Good to know',
          p.caution,
        ),
      ),
      const SizedBox(height: 12),
      FadeSlide(
        delay: 140,
        child: _note(
          Icons.eco_outlined,
          AppColors.sky,
          'Right now',
          '${p.seasonLabel} locally. ${p.inSeason ? 'Good time to buy it fresh.' : 'Check freshness and origin when buying.'}',
        ),
      ),
      const SizedBox(height: 22),
      FadeSlide(
        delay: 220,
        child: GlowButton(
          label: 'Add to inventory',
          icon: Icons.add_rounded,
          onPressed: () {
            InventoryStore.instance.add(InventoryItem(p, '1 pc', 5));
            showMsg(context, '${p.name} added to your inventory.');
          },
        ),
      ),
    ],
  );
}

class _RecipesView extends StatelessWidget {
  const _RecipesView(this.p);
  final Produce p;

  @override
  Widget build(BuildContext context) {
    final list = recipesFor(p);
    if (list.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'No recipes with ${p.name.toLowerCase()} yet. Check the Recipes tab for more ideas.',
            textAlign: TextAlign.center,
            style: AppText.body(14),
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
      children: [
        for (var i = 0; i < list.length; i++)
          FadeSlide(
            delay: i * 60,
            dy: 16,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: RecipeTile(
                list[i],
                onTap: () => showRecipeSheet(context, list[i]),
              ),
            ),
          ),
      ],
    );
  }
}

/// Compact recipe row used in several places.
class RecipeTile extends StatelessWidget {
  const RecipeTile(this.r, {super.key, required this.onTap});
  final Recipe r;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: GlassCard(
      radius: 22,
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const RadialGradient(
                center: Alignment(-.3, -.4),
                colors: [Color(0x66FFB23E), Color(0x330B2A20)],
              ),
            ),
            child: Text(r.emoji, style: const TextStyle(fontSize: 32)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.title, style: AppText.display(14.5)),
                const SizedBox(height: 3),
                Text(
                  '${r.minutes} min · ${r.tags.first}',
                  style: AppText.body(12),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        ],
      ),
    ),
  );
}
