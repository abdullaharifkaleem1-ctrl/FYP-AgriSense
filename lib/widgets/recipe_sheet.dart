import 'dart:ui';

import 'package:flutter/material.dart' hide Text;

import 'tr_text.dart';

import '../data/produce_data.dart';
import '../theme.dart';
import 'glass.dart';

/// Bottom sheet with ingredients and steps. Steps are a real sequence, so
/// they are numbered.
Future<void> showRecipeSheet(BuildContext context, Recipe r) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x99000000),
    builder: (context) => DraggableScrollableSheet(
      initialChildSize: .78,
      minChildSize: .45,
      maxChildSize: .94,
      expand: false,
      builder: (context, controller) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xEE12382C), Color(0xF50A2119)],
              ),
              border: Border(top: BorderSide(color: Color(0x44FFFFFF))),
            ),
            child: ListView(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 40),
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
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: const Color(0x1AFFFFFF),
                        border: Border.all(color: const Color(0x33FFFFFF)),
                      ),
                      child: Text(
                        r.emoji,
                        style: const TextStyle(fontSize: 34),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.title, style: AppText.display(21)),
                          const SizedBox(height: 4),
                          Text(
                            '${r.minutes} min · ${r.meal} · ${r.tags.join(', ')}',
                            style: AppText.body(12.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                Text('Ingredients', style: AppText.display(17)),
                const SizedBox(height: 12),
                for (final i in r.ingredients)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Icon(
                            Icons.check_circle_rounded,
                            size: 18,
                            color: AppColors.mint,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            i,
                            style: AppText.body(14, color: AppColors.text),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 14),
                Text('Method', style: AppText.display(17)),
                const SizedBox(height: 12),
                for (var s = 0; s < r.steps.length; s++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0x337EE8B1),
                          ),
                          child: Text(
                            '${s + 1}',
                            style: AppText.display(12, color: AppColors.mint),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            r.steps[s],
                            style: AppText.body(
                              14,
                              height: 1.45,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
