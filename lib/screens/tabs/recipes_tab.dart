import 'package:flutter/material.dart' hide Text;

import '../../widgets/tr_text.dart';

import '../../data/produce_data.dart';
import '../../theme.dart';
import '../../widgets/glass.dart';
import '../../widgets/recipe_sheet.dart';
import '../details_screen.dart' show RecipeTile;

class RecipesTab extends StatefulWidget {
  const RecipesTab({super.key});
  @override
  State<RecipesTab> createState() => _RecipesTabState();
}

class _RecipesTabState extends State<RecipesTab> {
  static const _filters = ['All', 'Breakfast', 'Lunch', 'Dinner', 'Snack'];
  int _f = 0;
  final _liked = <String>{};

  List<Recipe> get _list => _f == 0
      ? allRecipes
      : allRecipes.where((r) => r.meal == _filters[_f]).toList();

  @override
  Widget build(BuildContext context) {
    final list = _list;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 130),
      children: [
        FadeSlide(
          child: Text(
            'Recipes & Food Pairing',
            style: AppText.display(24, letterSpacing: -.4),
          ),
        ),
        const SizedBox(height: 16),
        FadeSlide(
          delay: 50,
          child: FilterChips(
            labels: _filters,
            selected: _f,
            onChanged: (i) => setState(() => _f = i),
          ),
        ),
        const SizedBox(height: 18),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 360),
          switchInCurve: Motion.out,
          transitionBuilder: (c, a) => FadeTransition(opacity: a, child: c),
          child: list.isEmpty
              ? Padding(
                  key: ValueKey('empty$_f'),
                  padding: const EdgeInsets.only(top: 50),
                  child: Center(
                    child: Text(
                      'No ${_filters[_f].toLowerCase()} recipes yet.',
                      style: AppText.body(14),
                    ),
                  ),
                )
              : Column(
                  key: ValueKey(_f),
                  children: [
                    _Featured(
                      list.first,
                      liked: _liked.contains(list.first.title),
                      onLike: () => setState(() {
                        if (!_liked.remove(list.first.title))
                          _liked.add(list.first.title);
                      }),
                    ),
                    const SizedBox(height: 14),
                    for (var i = 1; i < list.length; i++)
                      FadeSlide(
                        delay: i * 50,
                        dy: 14,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: RecipeTile(
                            list[i],
                            onTap: () => showRecipeSheet(context, list[i]),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _Featured extends StatelessWidget {
  const _Featured(this.r, {required this.liked, required this.onLike});
  final Recipe r;
  final bool liked;
  final VoidCallback onLike;

  @override
  Widget build(BuildContext context) => FadeSlide(
    child: Pressable(
      onTap: () => showRecipeSheet(context, r),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Container(
          height: 200,
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(.5, -.3),
              radius: 1.1,
              colors: [Color(0xFFB8741F), Color(0xFF4A3410), Color(0xFF0B2A20)],
              stops: [0, .5, 1],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -10,
                top: 12,
                child: Text(r.emoji, style: const TextStyle(fontSize: 120)),
              ),
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00000000), Color(0xCC03120D)],
                      stops: [.35, 1],
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 14,
                top: 14,
                child: GlassIconButton(
                  liked
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  size: 40,
                  color: liked ? AppColors.rose : AppColors.text,
                  onTap: onLike,
                ),
              ),
              Positioned(
                left: 18,
                right: 18,
                bottom: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.title, style: AppText.display(21)),
                    const SizedBox(height: 4),
                    Text(
                      '${r.minutes} min · ${r.tags.join(' · ')}',
                      style: AppText.body(12.5, color: AppColors.text),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
