import 'package:flutter/material.dart' hide Text;

import '../../widgets/tr_text.dart';

import '../../data/stores.dart';
import '../../services/auth_service.dart';
import '../../l10n.dart';
import '../../theme.dart';
import '../../utils.dart';
import '../../widgets/glass.dart';
import '../../data/scan_history.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key, required this.onTab});
  final ValueChanged<int> onTab;
  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  static final _prefs = <String>{};
  static final _diet = <String>{};

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: const Color(0xFF0B2A20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Log out?'),
        content: const Text('You will return to the welcome screen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await AuthService.instance.logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/welcome', (_) => false);
  }

  void _sheet(String title, Widget Function(StateSetter) body) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x99000000),
      builder: (context) => StatefulBuilder(
        builder: (context, set) => GlassCard(
          blur: true,
          radius: 32,
          tint: const Color(0xCC12382C),
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 34),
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
              Text(title, style: AppText.display(20)),
              const SizedBox(height: 16),
              body(set),
            ],
          ),
        ),
      ),
    );
  }

  void _chips(String title, List<String> options, Set<String> chosen) {
    _sheet(
      title,
      (set) => Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final o in options)
            Pressable(
              onTap: () {
                set(
                  () => chosen.contains(o) ? chosen.remove(o) : chosen.add(o),
                );
                setState(() {});
              },
              child: AnimatedContainer(
                duration: Motion.base,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: chosen.contains(o)
                      ? AppColors.mint
                      : const Color(0x1AFFFFFF),
                  border: Border.all(
                    color: chosen.contains(o)
                        ? AppColors.mint
                        : const Color(0x33FFFFFF),
                  ),
                ),
                child: Text(
                  o,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: chosen.contains(o) ? AppColors.ink : AppColors.muted,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _language() {
    _sheet(
      'Language',
      (set) => Column(
        children: [
          for (final l in const ['English', 'اردو (Urdu)'])
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l, style: AppText.display(15)),
              trailing: AuthService.instance.language == l
                  ? const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.mint,
                    )
                  : null,
              onTap: () async {
                await AppLang.instance.set(l);
                if (!mounted) return;
                Navigator.pop(context); // close the sheet
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/home',
                  (_) => false,
                );
              },
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthService.instance;
    final name = ((auth.user?['name'] as String?) ?? 'Guest').trim();
    final email = (auth.user?['email'] as String?) ?? '';
    final initial = name.isEmpty ? 'G' : name[0].toUpperCase();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 130),
      children: [
        FadeSlide(
          child: Text(
            'Profile',
            style: AppText.display(26, letterSpacing: -.4),
          ),
        ),
        const SizedBox(height: 16),
        FadeSlide(
          delay: 50,
          child: GlassCard(
            radius: 28,
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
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
                    style: AppText.display(26, color: AppColors.ink),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: AppText.display(19)),
                      const SizedBox(height: 2),
                      Text(
                        auth.isGuest ? 'Guest (demo mode)' : email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(12.5),
                      ),
                      const SizedBox(height: 8),
                      StatusChip(
                        auth.isGuest ? 'Guest' : 'Member',
                        AppColors.mango,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        FadeSlide(
          delay: 100,
          child: AnimatedBuilder(
            animation: Listenable.merge([
              FavoritesStore.instance,
              ScanHistory.instance,
            ]),
            builder: (context, _) => Row(
              children: [
                Expanded(child: _Stat(ScanHistory.instance.count, 'Scans')),
                const SizedBox(width: 10),
                Expanded(
                  child: _Stat(FavoritesStore.instance.count, 'Favorites'),
                ),
                const SizedBox(width: 10),
                const Expanded(child: _Stat(3, 'Goals')),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        FadeSlide(
          delay: 150,
          child: GlassCard(
            radius: 26,
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
            child: Column(
              children: [
                _Row(
                  Icons.favorite_border_rounded,
                  'My Health Goals',
                  null,
                  () => widget.onTab(2),
                ),
                _Row(
                  Icons.eco_outlined,
                  'Nutrition Preferences',
                  _prefs.isEmpty ? null : '${_prefs.length} set',
                  () => _chips('Nutrition Preferences', const [
                    'High protein',
                    'High fibre',
                    'Low sugar',
                    'Low sodium',
                    'Low fat',
                    'More vitamins',
                  ], _prefs),
                ),
                _Row(
                  Icons.block_rounded,
                  'Dietary Restrictions',
                  _diet.isEmpty ? null : '${_diet.length} set',
                  () => _chips('Dietary Restrictions', const [
                    'Vegetarian',
                    'Vegan',
                    'Halal',
                    'Gluten-free',
                    'Dairy-free',
                    'Nut-free',
                  ], _diet),
                ),
                _Row(
                  Icons.language_rounded,
                  'Language',
                  auth.language,
                  _language,
                ),
                _Row(
                  Icons.help_outline_rounded,
                  'Help Center',
                  null,
                  () => showMsg(context, 'Help Center is coming soon.'),
                ),
                _Row(
                  Icons.support_agent_rounded,
                  'Help & Support',
                  null,
                  () => Navigator.pushNamed(context, '/expert'),
                ),
                _Row(Icons.info_outline_rounded, 'Version', '1.02', null),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        if (auth.isGuest) ...[
          FadeSlide(
            delay: 200,
            child: GlowButton(
              label: 'Create an account',
              onPressed: () => Navigator.pushNamed(context, '/signup'),
            ),
          ),
          const SizedBox(height: 12),
        ],
        FadeSlide(
          delay: 240,
          child: GlassButton(
            onPressed: _logout,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.logout_rounded, size: 18),
                const SizedBox(width: 8),
                Text(
                  auth.isGuest ? 'Exit demo mode' : 'Log out',
                  style: AppText.display(14.5),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label);
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) => GlassCard(
    radius: 22,
    padding: const EdgeInsets.symmetric(vertical: 16),
    child: Column(
      children: [
        CountUp(value.toDouble(), style: AppText.display(24)),
        const SizedBox(height: 2),
        Text(label, style: AppText.body(12)),
      ],
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row(this.icon, this.label, this.value, this.onTap);
  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    scale: .98,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: const Color(0x267EE8B1),
            ),
            child: Icon(icon, size: 20, color: AppColors.mint),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: AppText.display(14, weight: FontWeight.w600),
            ),
          ),
          if (value != null) Text(value!, style: AppText.body(12.5)),
          if (onTap != null)
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.muted,
              size: 22,
            ),
        ],
      ),
    ),
  );
}
