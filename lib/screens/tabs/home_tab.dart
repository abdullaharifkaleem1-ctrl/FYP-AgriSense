import 'package:flutter/material.dart' hide Text;

import '../../widgets/tr_text.dart';

import '../../data/produce_data.dart';
import '../../l10n.dart';
import '../../services/auth_service.dart';
import '../../theme.dart';
import '../../utils.dart';
import '../../widgets/glass.dart';
import '../details_screen.dart';

String _greeting() {
  final h = DateTime.now().hour;
  if (h < 12) return 'Good Morning,';
  if (h < 17) return 'Good Afternoon,';
  return 'Good Evening,';
}

class HomeTab extends StatefulWidget {
  const HomeTab({super.key, required this.onTab});
  final ValueChanged<int> onTab;
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final _search = TextEditingController();
  String _q = '';
  bool _all = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Produce> _results() {
    final q = _q.toLowerCase();
    return allProduce.where((p) {
      if (p.name.toLowerCase().contains(q) ||
          p.local.toLowerCase().contains(q) ||
          p.kind.toLowerCase().contains(q)) {
        return true;
      }
      return [
        ...p.vitamins,
        ...p.minerals,
      ].any((n) => n.name.toLowerCase().contains(q));
    }).toList();
  }

  void _open(Produce p) =>
      Navigator.pushNamed(context, '/details', arguments: DetailsArgs(p));

  @override
  Widget build(BuildContext context) {
    final auth = AuthService.instance;
    final name = ((auth.user?['name'] as String?) ?? 'Guest').trim();
    final first = name.isEmpty ? 'Guest' : name.split(' ').first;
    final initial = first[0].toUpperCase();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 130),
      children: [
        FadeSlide(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _greeting(),
                      style: AppText.body(14, color: AppColors.muted),
                    ),
                    const SizedBox(height: 2),
                    Text(first, style: AppText.display(32, letterSpacing: -.6)),
                    const SizedBox(height: 4),
                    Text(
                      'Better Food. Better Health.',
                      style: AppText.body(13),
                    ),
                  ],
                ),
              ),
              Pressable(
                onTap: () => widget.onTab(4),
                child: Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF9CF2C4), Color(0xFF2FB98A)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.mint.withAlpha(70),
                        blurRadius: 18,
                      ),
                    ],
                  ),
                  child: Text(
                    initial,
                    style: AppText.display(21, color: AppColors.ink),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        FadeSlide(
          delay: 60,
          child: GlassCard(
            radius: 22,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Icon(
                  Icons.search_rounded,
                  color: AppColors.muted,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _search,
                    onChanged: (v) => setState(() => _q = v.trim()),
                    style: const TextStyle(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: tr('Search fruits, vegetables, nutrients…'),
                      hintStyle: AppText.body(13.5, color: AppColors.hint),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding: const EdgeInsets.symmetric(vertical: 17),
                    ),
                  ),
                ),
                if (_q.isNotEmpty)
                  Pressable(
                    onTap: () => setState(() {
                      _search.clear();
                      _q = '';
                    }),
                    child: const Icon(
                      Icons.close_rounded,
                      color: AppColors.muted,
                      size: 20,
                    ),
                  )
                else
                  Pressable(
                    onTap: () =>
                        showMsg(context, 'Voice search is coming soon.'),
                    child: const Icon(
                      Icons.mic_none_rounded,
                      color: AppColors.muted,
                      size: 22,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 360),
          switchInCurve: Motion.out,
          transitionBuilder: (c, a) => FadeTransition(opacity: a, child: c),
          child: _q.isNotEmpty ? _searchResults() : _dashboard(),
        ),
      ],
    );
  }

  Widget _searchResults() {
    final res = _results();
    if (res.isEmpty) {
      return Padding(
        key: const ValueKey('none'),
        padding: const EdgeInsets.only(top: 40),
        child: Column(
          children: [
            const Icon(
              Icons.search_off_rounded,
              size: 44,
              color: AppColors.hint,
            ),
            const SizedBox(height: 10),
            Text('No match for “$_q”', style: AppText.display(16)),
            const SizedBox(height: 4),
            Text(
              'Try a fruit, a vegetable or a nutrient like “vitamin C”.',
              textAlign: TextAlign.center,
              style: AppText.body(13),
            ),
          ],
        ),
      );
    }
    return Column(
      key: const ValueKey('results'),
      children: [
        for (var i = 0; i < res.length; i++)
          FadeSlide(
            delay: i * 40,
            dy: 14,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Pressable(
                onTap: () => _open(res[i]),
                child: GlassCard(
                  radius: 22,
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      ProduceThumb(res[i], size: 56, radius: 16),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(res[i].name, style: AppText.display(15.5)),
                            const SizedBox(height: 2),
                            Text(
                              '${res[i].local} · ${res[i].kcal} kcal per 100 g',
                              style: AppText.body(12),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.muted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _dashboard() {
    final picks = freshPicks();
    return Column(
      key: const ValueKey('dash'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FadeSlide(
          delay: 100,
          child: Row(
            children: [
              Expanded(
                child: _FeatureTile(
                  icon: Icons.center_focus_strong_rounded,
                  color: AppColors.mint,
                  title: 'Scan',
                  sub: 'Fruit & Veg',
                  onTap: () => Navigator.pushNamed(context, '/scan'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _FeatureTile(
                  icon: Icons.favorite_border_rounded,
                  color: AppColors.sky,
                  title: 'Nutrition',
                  sub: '& Health',
                  onTap: () => widget.onTab(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _FeatureTile(
                  icon: Icons.restaurant_menu_rounded,
                  color: AppColors.coral,
                  title: 'Recipes',
                  sub: '& Meal Ideas',
                  onTap: () => widget.onTab(3),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        FadeSlide(
          delay: 160,
          child: Pressable(
            onTap: () => Navigator.pushNamed(context, '/scan'),
            child: GlassCard(
              radius: 28,
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  const _Breathe(child: _CameraBadge()),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Scan Your Produce', style: AppText.display(18)),
                        const SizedBox(height: 4),
                        Text(
                          'Get instant identification, nutrition & health insights',
                          style: AppText.body(12.5, height: 1.35),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.muted,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 26),
        FadeSlide(
          delay: 200,
          child: Text('Quick Access', style: AppText.display(18)),
        ),
        const SizedBox(height: 14),
        FadeSlide(
          delay: 240,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _Quick(
                Icons.inventory_2_outlined,
                'Inventory',
                () => Navigator.pushNamed(context, '/inventory'),
              ),
              _Quick(
                Icons.history_rounded,
                'History',
                () => Navigator.pushNamed(context, '/history'),
              ),
              _Quick(
                Icons.smart_toy_outlined,
                'Expert',
                () => Navigator.pushNamed(context, '/expert'),
              ),
              _Quick(Icons.grid_view_rounded, 'More', () => widget.onTab(4)),
            ],
          ),
        ),
        const SizedBox(height: 26),
        FadeSlide(
          delay: 280,
          child: SectionHeader(
            'Today’s Fresh Picks',
            action: _all ? 'Show less' : 'View All',
            onAction: () => setState(() => _all = !_all),
          ),
        ),
        const SizedBox(height: 2),
        FadeSlide(
          delay: 300,
          child: Text(
            'Seasonal · Local · Healthy',
            style: AppText.body(12, color: AppColors.hint),
          ),
        ),
        const SizedBox(height: 14),
        if (_all)
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final p in picks)
                _PickCard(p, onTap: () => _open(p), hero: false),
            ],
          )
        else
          SizedBox(
            height: 196,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: picks.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, i) => FadeSlide(
                delay: 320 + i * 50,
                dy: 18,
                child: _PickCard(picks[i], onTap: () => _open(picks[i])),
              ),
            ),
          ),
      ],
    );
  }
}

class _CameraBadge extends StatelessWidget {
  const _CameraBadge();
  @override
  Widget build(BuildContext context) => Container(
    width: 62,
    height: 62,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF9CF2C4), Color(0xFF2FB98A)],
      ),
      boxShadow: [
        BoxShadow(color: AppColors.mint.withAlpha(90), blurRadius: 22),
      ],
    ),
    child: const Icon(
      Icons.photo_camera_rounded,
      color: AppColors.ink,
      size: 30,
    ),
  );
}

/// Slow breathing scale for attention-worthy icons.
class _Breathe extends StatefulWidget {
  const _Breathe({required this.child});
  final Widget child;
  @override
  State<_Breathe> createState() => _BreatheState();
}

class _BreatheState extends State<_Breathe>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (context, child) => Transform.scale(
      scale: 1 + .05 * Curves.easeInOut.transform(_c.value),
      child: child,
    ),
  );
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.sub,
    required this.onTap,
  });
  final IconData icon;
  final Color color;
  final String title, sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: GlassCard(
      radius: 22,
      padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              color: color.withAlpha(40),
              border: Border.all(color: color.withAlpha(90)),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(height: 12),
          Text(title, style: AppText.display(14)),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.body(11.5),
          ),
        ],
      ),
    ),
  );
}

class _Quick extends StatelessWidget {
  const _Quick(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: SizedBox(
      width: 72,
      child: Column(
        children: [
          GlassCard(
            radius: 22,
            padding: EdgeInsets.zero,
            child: SizedBox(
              width: 62,
              height: 62,
              child: Icon(icon, color: AppColors.text, size: 26),
            ),
          ),
          const SizedBox(height: 8),
          Text(label, style: AppText.body(12, weight: FontWeight.w500)),
        ],
      ),
    ),
  );
}

class _PickCard extends StatelessWidget {
  const _PickCard(this.p, {required this.onTap, this.hero = true});
  final Produce p;
  final VoidCallback onTap;
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final seasonColor = p.months.isEmpty
        ? AppColors.muted
        : (p.inSeason ? AppColors.mint : AppColors.hint);
    return Pressable(
      onTap: onTap,
      child: SizedBox(
        width: 136,
        child: GlassCard(
          radius: 24,
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProduceThumb(p, size: 120, radius: 18, hero: hero),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.display(13.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      p.seasonLabel,
                      style: AppText.body(
                        11.5,
                        weight: FontWeight.w600,
                        color: seasonColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
