import 'package:flutter/material.dart' hide Text;

import '../widgets/tr_text.dart';

import '../widgets/glass.dart';
import 'tabs/health_tab.dart';
import 'tabs/home_tab.dart';
import 'tabs/profile_tab.dart';
import 'tabs/recipes_tab.dart';

/// App shell: animated tab content + glass navigation bar.
/// Tabs: 0 Home, 1 Scan (opens the scanner), 2 Health, 3 Recipes, 4 Profile.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  void _go(int i) {
    if (i == 1) {
      Navigator.pushNamed(context, '/scan');
      return;
    }
    if (i != _tab) setState(() => _tab = i);
  }

  Widget _page() {
    switch (_tab) {
      case 2:
        return const HealthTab();
      case 3:
        return const RecipesTab();
      case 4:
        return ProfileTab(onTab: _go);
      default:
        return HomeTab(onTab: _go);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    body: AuroraBackground(
      child: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 420),
              switchInCurve: Motion.out,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: anim.drive(
                    Tween(begin: const Offset(0, .02), end: Offset.zero),
                  ),
                  child: child,
                ),
              ),
              child: KeyedSubtree(key: ValueKey(_tab), child: _page()),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GlassNavBar(
                  items: const [
                    NavItem(Icons.home_rounded, 'Home'),
                    NavItem(Icons.document_scanner_outlined, 'Scan'),
                    NavItem(Icons.favorite_border_rounded, 'Health'),
                    NavItem(Icons.restaurant_menu_rounded, 'Recipes'),
                    NavItem(Icons.person_outline_rounded, 'Profile'),
                  ],
                  selected: _tab,
                  onSelect: _go,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
