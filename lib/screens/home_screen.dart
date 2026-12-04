import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/sample_data.dart';
import '../services/auth_service.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/glass.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [const _HomeTab(), const _InventoryTab(), const _SettingsTab()];
    return Scaffold(
      body: AuroraBackground(
        showFruits: false,
        child: Stack(
          children: [
            SafeArea(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: KeyedSubtree(key: ValueKey(_tab), child: pages[_tab]),
              ),
            ),
            Positioned(
              left: 18,
              right: 18,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GlassNavBar(
                    items: const [
                      NavItem(Icons.home_rounded, 'Home'),
                      NavItem(Icons.kitchen_rounded, 'Inventory'),
                      NavItem(Icons.settings_rounded, 'Settings'),
                    ],
                    selected: _tab,
                    onSelect: (i) => setState(() => _tab = i),
                    onScan: () => showMsg(context, 'Scanning comes in a later sprint.'),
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

TextStyle _h(double size) => GoogleFonts.spaceGrotesk(fontSize: size, fontWeight: FontWeight.w700);

String _greeting() {
  final h = DateTime.now().hour;
  if (h < 12) return 'Good morning';
  if (h < 17) return 'Good afternoon';
  return 'Good evening';
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.t, {this.trailing});
  final String t;
  final String? trailing;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 26, bottom: 12),
        child: Row(
          children: [
            Expanded(child: Text(t, style: _h(19))),
            if (trailing != null)
              Text(trailing!, style: const TextStyle(color: AppColors.lime, fontSize: 13, fontWeight: FontWeight.w600)),
          ],
        ),
      );
}

class _StatTile extends StatelessWidget {
  const _StatTile(this.icon, this.value, this.label, this.color);
  final IconData icon;
  final String value, label;
  final Color color;
  @override
  Widget build(BuildContext context) => Expanded(
        child: GlassCard(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
          radius: 22,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(height: 10),
              Text(value, style: _h(24)),
              Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            ],
          ),
        ),
      );
}

class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    final auth = AuthService.instance;
    final name = (auth.user?['name'] as String?) ?? 'Guest';
    final initial = name.isEmpty ? 'G' : name[0].toUpperCase();
    final useSoon = sampleInventory.where((i) => i.daysLeft <= 2).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
      children: [
        FadeSlide(
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0x73FFFFFF)),
                  gradient: const LinearGradient(colors: [Color(0xFFAAFF64), Color(0xFF28BE50)]),
                ),
                child: Text(initial, style: _h(20).copyWith(color: const Color(0xFF032410))),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_greeting(), style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                    Text(name, style: _h(22)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => showMsg(context, 'Notifications are coming soon.'),
                child: const LogoBadge(size: 46, icon: Icons.notifications_none_rounded),
              ),
            ],
          ),
        ),
        if (auth.isGuest) ...[
          const SizedBox(height: 16),
          FadeSlide(
            delay: 80,
            child: GlassCard(
              padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
              radius: 20,
              child: Row(
                children: [
                  const Icon(Icons.visibility_outlined, color: AppColors.lime, size: 20),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text('Demo mode: sample data only, nothing is saved.',
                        style: TextStyle(fontSize: 13)),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, '/signup'),
                    child: const Text('Sign up', style: TextStyle(color: AppColors.lime, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 18),
        FadeSlide(
          delay: 140,
          child: GlassCard(
            padding: const EdgeInsets.fromLTRB(22, 22, 12, 22),
            radius: 30,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Check your\nproduce', style: _h(26).copyWith(height: 1.1)),
                      const SizedBox(height: 8),
                      const Text('Freshness, nutrition and\nstorage tips in seconds.',
                          style: TextStyle(color: AppColors.muted, fontSize: 13, height: 1.35)),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: 150,
                        child: GlowButton(
                          label: 'Start scan',
                          onPressed: () => showMsg(context, 'Scanning comes in a later sprint.'),
                        ),
                      ),
                    ],
                  ),
                ),
                const EmojiOrb('🥭', size: 108),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        FadeSlide(
          delay: 200,
          child: Row(
            children: [
              _StatTile(Icons.kitchen_rounded, '${sampleInventory.length}', 'Items tracked', AppColors.lime),
              const SizedBox(width: 10),
              _StatTile(Icons.timer_outlined, '$useSoon', 'Use soon', const Color(0xFFFF8A6B)),
              const SizedBox(width: 10),
              _StatTile(Icons.photo_camera_outlined, '${sampleScans.length}', 'Recent scans', const Color(0xFFFFC85C)),
            ],
          ),
        ),
        const _SectionTitle('Recent scans'),
        for (var i = 0; i < sampleScans.length; i++)
          FadeSlide(
            delay: 260 + i * 60,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ScanCard(sampleScans[i]),
            ),
          ),
        const _SectionTitle('Nutrition per 100 g'),
        SizedBox(
          height: 168,
          child: ListView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            children: [for (final n in sampleNutrition) _NutritionCard(n)],
          ),
        ),
        const _SectionTitle('Reduce food waste'),
        GlassCard(
          padding: const EdgeInsets.all(18),
          radius: 26,
          child: Column(
            children: [
              for (var i = 0; i < wasteTips.length; i++) ...[
                if (i > 0) const Divider(height: 22, color: Color(0x26FFFFFF)),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0x407CE23B)),
                      child: Text('${i + 1}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(wasteTips[i], style: const TextStyle(fontSize: 14, height: 1.35))),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ScanCard extends StatelessWidget {
  const _ScanCard(this.s);
  final ScanSample s;
  @override
  Widget build(BuildContext context) {
    final c = conditionColor(s.condition);
    return GlassCard(
      padding: const EdgeInsets.all(14),
      radius: 24,
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: c.withAlpha(34),
              border: Border.all(color: c.withAlpha(90)),
            ),
            child: Text(s.emoji, style: const TextStyle(fontSize: 30)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.produce, style: _h(16)),
                const SizedBox(height: 2),
                Text('${s.variety} · ${s.when}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                const SizedBox(height: 8),
                StatusChip(s.condition, c),
              ],
            ),
          ),
          ConfidenceRing(percent: s.confidence, color: c),
        ],
      ),
    );
  }
}

class _NutritionCard extends StatelessWidget {
  const _NutritionCard(this.n);
  final NutritionSample n;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 12),
        child: SizedBox(
          width: 190,
          child: GlassCard(
            padding: const EdgeInsets.all(16),
            radius: 26,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(n.emoji, style: const TextStyle(fontSize: 26)),
                    const SizedBox(width: 8),
                    Expanded(child: Text(n.produce, style: _h(16))),
                  ],
                ),
                const SizedBox(height: 10),
                Text('${n.calories} kcal', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text('Carbs ${n.carbs} g', style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                const SizedBox(height: 4),
                SlimBar(value: n.carbs / 30, color: const Color(0xFFFFC85C)),
                const SizedBox(height: 8),
                Text('Fibre ${n.fibre} g', style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                const SizedBox(height: 4),
                SlimBar(value: n.fibre / 5, color: AppColors.lime),
              ],
            ),
          ),
        ),
      );
}

class _InventoryTab extends StatelessWidget {
  const _InventoryTab();

  @override
  Widget build(BuildContext context) {
    final urgent = sampleInventory.where((i) => i.daysLeft <= 2).length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
      children: [
        FadeSlide(child: Text('Inventory', style: _h(28))),
        const SizedBox(height: 4),
        const FadeSlide(
          delay: 40,
          child: Text('Use the items that expire first.', style: TextStyle(color: AppColors.muted)),
        ),
        const SizedBox(height: 16),
        FadeSlide(
          delay: 80,
          child: GlassCard(
            padding: const EdgeInsets.all(16),
            radius: 24,
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: Color(0xFFFF8A6B)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text('$urgent items need to be used soon',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < sampleInventory.length; i++)
          FadeSlide(
            delay: 120 + i * 60,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _InventoryCard(sampleInventory[i]),
            ),
          ),
      ],
    );
  }
}

class _InventoryCard extends StatelessWidget {
  const _InventoryCard(this.i);
  final InventorySample i;
  @override
  Widget build(BuildContext context) {
    final soon = i.daysLeft <= 2;
    final c = soon ? const Color(0xFFFF8A6B) : AppColors.lime;
    return GlassCard(
      padding: const EdgeInsets.all(14),
      radius: 24,
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: const Color(0x1AFFFFFF),
              border: Border.all(color: const Color(0x40FFFFFF)),
            ),
            child: Text(i.emoji, style: const TextStyle(fontSize: 28)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(i.produce, style: _h(16))),
                    StatusChip(soon ? 'Use soon' : '${i.daysLeft} days left', c),
                  ],
                ),
                const SizedBox(height: 2),
                Text('${i.quantity} · ${i.storage}',
                    style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                const SizedBox(height: 10),
                SlimBar(value: i.daysLeft / 14, color: c),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsTab extends StatelessWidget {
  const _SettingsTab();

  Future<void> _logout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: const Color(0xFF0B2615),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Log out?'),
        content: const Text('You will return to the welcome screen.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Log out')),
        ],
      ),
    );
    if (ok != true) return;
    await AuthService.instance.logout();
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/welcome', (_) => false);
  }

  Widget _row(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: const Color(0x337CE23B)),
              child: Icon(icon, size: 20, color: AppColors.lime),
            ),
            const SizedBox(width: 14),
            Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
            Text(value, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final auth = AuthService.instance;
    final name = (auth.user?['name'] as String?) ?? 'Guest';
    final email = (auth.user?['email'] as String?) ?? '';
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
      children: [
        FadeSlide(child: Text('Settings', style: _h(28))),
        const SizedBox(height: 18),
        FadeSlide(
          delay: 60,
          child: GlassCard(
            padding: const EdgeInsets.all(20),
            radius: 28,
            child: Row(
              children: [
                const LogoBadge(size: 62, icon: Icons.person_rounded),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: _h(20)),
                      const SizedBox(height: 2),
                      Text(auth.isGuest ? 'Guest (demo mode)' : email,
                          style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        FadeSlide(
          delay: 120,
          child: GlassCard(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            radius: 28,
            child: Column(
              children: [
                _row(Icons.language_rounded, 'Language', auth.language),
                const Divider(color: Color(0x1FFFFFFF)),
                _row(Icons.straighten_rounded, 'Units', 'Metric'),
                const Divider(color: Color(0x1FFFFFFF)),
                _row(Icons.info_outline_rounded, 'Version', '1.0.0'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        if (auth.isGuest) ...[
          GlowButton(label: 'Create an account', onPressed: () => Navigator.pushNamed(context, '/signup')),
          const SizedBox(height: 12),
        ],
        GlassButton(
          onPressed: () => _logout(context),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.logout_rounded, size: 18),
              const SizedBox(width: 8),
              Text(auth.isGuest ? 'Exit demo mode' : 'Log out', style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }
}
