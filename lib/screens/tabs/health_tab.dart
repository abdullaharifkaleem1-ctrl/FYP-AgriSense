import 'dart:math' as math;

import 'package:flutter/material.dart' hide Text;

import '../../widgets/tr_text.dart';

import '../../theme.dart';
import '../../widgets/glass.dart';

class _Goal {
  _Goal(
    this.title,
    this.sub,
    this.icon,
    this.color,
    this.progress, {
    this.on = true,
  });
  final String title, sub;
  final IconData icon;
  final Color color;
  final double progress; // 0..1 (sample values until tracking is connected)
  bool on;
}

/// Health goals. Numbers here are placeholder data: wire them to real tracking
/// (scans, inventory, water log) when those features exist.
class HealthTab extends StatefulWidget {
  const HealthTab({super.key});
  @override
  State<HealthTab> createState() => _HealthTabState();
}

class _HealthTabState extends State<HealthTab> {
  int _tab = 0;
  final _goals = [
    _Goal(
      'Weight Management',
      'Lose 5 kg · 12 weeks',
      Icons.monitor_weight_outlined,
      AppColors.mango,
      .80,
    ),
    _Goal(
      'Better Skin',
      'More fruits & hydration',
      Icons.face_retouching_natural_rounded,
      AppColors.rose,
      .62,
    ),
    _Goal(
      'Gut Health',
      'High fibre foods',
      Icons.restaurant_rounded,
      AppColors.mint,
      .74,
    ),
  ];

  double get _overall {
    final on = _goals.where((g) => g.on).toList();
    if (on.isEmpty) return 0;
    return on.fold<double>(0, (a, g) => a + g.progress) / on.length;
  }

  void _edit() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x99000000),
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) => GlassCard(
          blur: true,
          radius: 32,
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 30),
          tint: const Color(0xCC12382C),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0x44FFFFFF),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text('Edit Goals', style: AppText.display(20)),
              const SizedBox(height: 4),
              Text('Choose which goals to track.', style: AppText.body(13)),
              const SizedBox(height: 10),
              for (final g in _goals)
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppColors.mint,
                  title: Text(g.title, style: AppText.display(15)),
                  subtitle: Text(g.sub, style: AppText.body(12)),
                  value: g.on,
                  onChanged: (v) {
                    setSheet(() => g.on = v);
                    setState(() {});
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 14, 20, 130),
    children: [
      FadeSlide(
        child: Text(
          'Health Goals',
          style: AppText.display(26, letterSpacing: -.4),
        ),
      ),
      const SizedBox(height: 16),
      FadeSlide(
        delay: 50,
        child: PillTabs(
          labels: const ['Overview', 'Goals', 'Progress'],
          selected: _tab,
          onChanged: (i) => setState(() => _tab = i),
        ),
      ),
      const SizedBox(height: 18),
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 380),
        switchInCurve: Motion.out,
        transitionBuilder: (c, a) => FadeTransition(
          opacity: a,
          child: SlideTransition(
            position: a.drive(
              Tween(begin: const Offset(.03, 0), end: Offset.zero),
            ),
            child: c,
          ),
        ),
        child: KeyedSubtree(
          key: ValueKey(_tab),
          child: [_overview(), _goalList(), _progress()][_tab],
        ),
      ),
    ],
  );

  Widget _overview() => Column(
    children: [
      GlassCard(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: SizedBox(
            width: 170,
            height: 170,
            child: Stack(
              alignment: Alignment.center,
              children: [
                TweenAnimationBuilder<double>(
                  key: ValueKey(_overall),
                  tween: Tween(begin: 0, end: _overall),
                  duration: const Duration(milliseconds: 1300),
                  curve: Curves.easeOutCubic,
                  builder: (context, v, _) => CustomPaint(
                    size: const Size(170, 170),
                    painter: _GoalRing(v),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CountUp(
                      _overall * 100,
                      suffix: '%',
                      style: AppText.display(36),
                    ),
                    Text('Weekly Goal', style: AppText.body(12.5)),
                    Text(
                      '4 of 5 days',
                      style: AppText.body(11.5, color: AppColors.hint),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: 22),
      const Align(
        alignment: Alignment.centerLeft,
        child: SectionHeader('Today’s Focus'),
      ),
      const SizedBox(height: 12),
      const Row(
        children: [
          Expanded(
            child: _Focus(
              Icons.apple_rounded,
              'Fruits',
              '5 servings',
              AppColors.coral,
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: _Focus(
              Icons.water_drop_outlined,
              'Water',
              '2.5 L',
              AppColors.sky,
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: _Focus(
              Icons.directions_run_rounded,
              'Activity',
              '30 min',
              AppColors.mint,
            ),
          ),
        ],
      ),
      const SizedBox(height: 22),
      const Align(
        alignment: Alignment.centerLeft,
        child: SectionHeader('Personal Goals'),
      ),
      const SizedBox(height: 12),
      for (var i = 0; i < _goals.length; i++)
        FadeSlide(
          delay: i * 60,
          dy: 14,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _GoalTile(_goals[i]),
          ),
        ),
      const SizedBox(height: 12),
      GlassButton(
        onPressed: _edit,
        child: Text(
          'Edit Goals',
          style: AppText.display(15, color: AppColors.mint),
        ),
      ),
    ],
  );

  Widget _goalList() => Column(
    children: [
      for (var i = 0; i < _goals.length; i++)
        FadeSlide(
          delay: i * 60,
          dy: 14,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GlassCard(
              radius: 24,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _GoalIcon(_goals[i]),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_goals[i].title, style: AppText.display(15)),
                            Text(_goals[i].sub, style: AppText.body(12)),
                          ],
                        ),
                      ),
                      Switch.adaptive(
                        value: _goals[i].on,
                        activeColor: AppColors.mint,
                        onChanged: (v) => setState(() => _goals[i].on = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SlimBar(
                    value: _goals[i].on ? _goals[i].progress : 0,
                    color: _goals[i].color,
                    height: 8,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _goals[i].on
                        ? '${(_goals[i].progress * 100).round()}% on track'
                        : 'Paused',
                    style: AppText.body(11.5),
                  ),
                ],
              ),
            ),
          ),
        ),
    ],
  );

  Widget _progress() {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const servings = [4, 5, 3, 5, 5, 2, 0];
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Fruit & veg servings', style: AppText.display(15)),
          const SizedBox(height: 2),
          Text('Goal: 5 a day', style: AppText.body(12)),
          const SizedBox(height: 18),
          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < days.length; i++)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: servings[i] / 5),
                          duration: Duration(milliseconds: 700 + i * 90),
                          curve: Curves.easeOutCubic,
                          builder: (context, v, _) => Container(
                            width: 22,
                            height: math.max(6.0, 110 * v),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: servings[i] >= 5
                                    ? const [
                                        Color(0xFF9CF2C4),
                                        Color(0xFF2FB98A),
                                      ]
                                    : const [
                                        Color(0x667EE8B1),
                                        Color(0x2A7EE8B1),
                                      ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(days[i], style: AppText.body(11)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Sample data. Connect meal logging to see your real week.',
            style: AppText.body(10.5, color: AppColors.hint),
          ),
        ],
      ),
    );
  }
}

class _GoalRing extends CustomPainter {
  _GoalRing(this.value);
  final double value;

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
        ..color = const Color(0x1FFFFFFF),
    );
    if (value <= 0) return;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * value,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          startAngle: -math.pi / 2,
          endAngle: -math.pi / 2 + math.pi * 2,
          colors: const [Color(0xFF2FB98A), Color(0xFF9CF2C4)],
          transform: const GradientRotation(-math.pi / 2),
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(covariant _GoalRing old) => old.value != value;
}

class _Focus extends StatelessWidget {
  const _Focus(this.icon, this.label, this.value, this.color);
  final IconData icon;
  final String label, value;
  final Color color;

  @override
  Widget build(BuildContext context) => GlassCard(
    radius: 20,
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
    child: Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(label, style: AppText.body(11.5)),
        const SizedBox(height: 2),
        Text(value, style: AppText.display(12.5)),
      ],
    ),
  );
}

class _GoalIcon extends StatelessWidget {
  const _GoalIcon(this.g);
  final _Goal g;
  @override
  Widget build(BuildContext context) => Container(
    width: 46,
    height: 46,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(15),
      color: g.color.withAlpha(44),
      border: Border.all(color: g.color.withAlpha(100)),
    ),
    child: Icon(g.icon, color: g.color, size: 22),
  );
}

class _GoalTile extends StatelessWidget {
  const _GoalTile(this.g);
  final _Goal g;

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    duration: Motion.base,
    opacity: g.on ? 1 : .45,
    child: GlassCard(
      radius: 22,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          _GoalIcon(g),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(g.title, style: AppText.display(14.5)),
                const SizedBox(height: 2),
                Text(g.sub, style: AppText.body(12)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        ],
      ),
    ),
  );
}
