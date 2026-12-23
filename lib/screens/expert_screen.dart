import 'dart:math' as math;

import 'package:flutter/material.dart' hide Text;

import '../widgets/tr_text.dart';

import '../data/produce_data.dart';
import '../theme.dart';
import '../widgets/glass.dart';

class _Msg {
  const _Msg(this.text, {this.user = false, this.points = const []});
  final String text;
  final bool user;
  final List<Benefit> points;
}

/// Chat UI for the AgriSense AI Expert.
/// Answers come from the built-in produce data (see [_answer]); replace that
/// method with a call to your LLM backend when it is ready.
class ExpertScreen extends StatefulWidget {
  const ExpertScreen({super.key});
  @override
  State<ExpertScreen> createState() => _ExpertScreenState();
}

class _ExpertScreenState extends State<ExpertScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _msgs = <_Msg>[
    const _Msg(
      'Hi! Ask me about any fruit or vegetable: benefits, nutrition, storage or recipes. '
      'If you don’t name one, I’ll talk about the last item you looked at.',
    ),
  ];
  Produce _ctx = sindhriMango;
  bool _typing = false;

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    });
  }

  Future<void> _send(String text) async {
    final q = text.trim();
    if (q.isEmpty || _typing) return;
    _input.clear();
    setState(() {
      _msgs.add(_Msg(q, user: true));
      _typing = true;
    });
    _toBottom();
    await Future.delayed(
      Duration(milliseconds: 700 + math.Random().nextInt(500)),
    );
    if (!mounted) return;
    final reply = _answer(q);
    setState(() {
      _typing = false;
      _msgs.add(reply);
    });
    _toBottom();
  }

  _Msg _answer(String q) {
    final s = q.toLowerCase();
    for (final p in allProduce) {
      if (s.contains(p.name.toLowerCase()) ||
          s.contains(p.local.toLowerCase().split(' ').first) ||
          s.contains(p.name.toLowerCase().split(' ').first)) {
        _ctx = p;
        break;
      }
    }
    final p = _ctx;
    final n = p.name;

    if (RegExp(r'hair|skin|gut|digest|immun|bone|benefit|good for|healthy')
        .hasMatch(s)) {
      final keys = <String, String>{
        'hair': 'hair',
        'skin': 'skin',
        'gut': 'gut',
        'digest': 'digest',
        'immun': 'immun',
        'bone': 'bone',
      };
      final hit = keys.entries
          .where((e) => s.contains(e.key))
          .map((e) => e.value)
          .toList();
      final matches = hit.isEmpty
          ? p.benefits
          : p.benefits
                .where((b) => hit.any((k) => b.title.toLowerCase().contains(k)))
                .toList();
      if (matches.isEmpty) {
        return _Msg(
          'I don’t have a specific note on that for ${n.toLowerCase()}. Here is what it’s best known for:',
          points: p.benefits.take(3).toList(),
        );
      }
      return _Msg('$n is a good pick. Key benefits:', points: matches);
    }
    if (RegExp(r'best time|when (should|to)|time to eat').hasMatch(s)) {
      return _Msg(
        'There’s no single best time for $n. Eat it when it’s ripe and fresh, as a snack or with breakfast. '
        'Pairing it with protein such as yogurt or nuts helps you feel full for longer.',
      );
    }
    if (RegExp(r'store|keep|last|fridge|ripen').hasMatch(s)) {
      return _Msg(p.storage);
    }
    if (RegExp(r'calor|kcal|nutri|vitamin|mineral|fib').hasMatch(s)) {
      final v = p.vitamins
          .take(2)
          .map((e) => '${e.name} ${e.amount}')
          .join(', ');
      return _Msg(
        'Per 100 g, $n has about ${p.kcal} kcal, ${p.carbs} g carbs, ${p.protein} g protein, '
        '${p.fat} g fat and ${p.fiber} g fibre. Highlights: $v.',
      );
    }
    if (RegExp(r'diabet|sugar|glucose|allerg|safe').hasMatch(s)) {
      return _Msg(
        '${p.caution} For personal medical advice, check with your doctor or a dietitian.',
      );
    }
    if (RegExp(r'recipe|cook|make|eat with|pair').hasMatch(s)) {
      final r = recipesFor(p);
      if (r.isEmpty)
        return _Msg(
          'Try $n raw, in a salad or blended into a smoothie. More ideas are in the Recipes tab.',
        );
      return _Msg(
        'Ideas for $n: ${r.take(3).map((e) => '${e.title} (${e.minutes} min)').join(', ')}. Open the Recipes tab for steps.',
      );
    }
    return _Msg(
      'I can help with $n: benefits for skin, gut, hair or immunity, nutrition, storage and recipes. What would you like to know?',
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    resizeToAvoidBottomInset: true,
    body: AuroraBackground(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Row(
                children: [
                  GlassIconButton(
                    Icons.arrow_back_ios_new_rounded,
                    onTap: () => Navigator.maybePop(context),
                  ),
                  const SizedBox(width: 14),
                  const LogoBadge(size: 44, icon: Icons.smart_toy_outlined),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AgriSense AI Expert',
                          style: AppText.display(16.5),
                        ),
                        Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.mint,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Built-in knowledge',
                              style: AppText.body(11.5, color: AppColors.mint),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
                itemCount: _msgs.length + (_typing ? 1 : 0),
                itemBuilder: (context, i) {
                  if (i == _msgs.length) return const _TypingBubble();
                  return FadeSlide(
                    key: ValueKey('m$i'),
                    dy: 14,
                    child: _Bubble(_msgs[i]),
                  );
                },
              ),
            ),
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  for (final c in const [
                    'What are the benefits?',
                    'What about hair?',
                    'Best time to eat?',
                    'How do I store it?',
                    'Nutrition facts',
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: Pressable(
                        onTap: () => _send(c),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: const Color(0x1AFFFFFF),
                            border: Border.all(color: const Color(0x33FFFFFF)),
                          ),
                          child: Text(
                            c,
                            style: AppText.body(
                              12.5,
                              weight: FontWeight.w500,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
              child: GlassCard(
                radius: 28,
                padding: const EdgeInsets.fromLTRB(18, 4, 6, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _input,
                        onSubmitted: _send,
                        textInputAction: TextInputAction.send,
                        style: const TextStyle(fontSize: 14.5),
                        decoration: InputDecoration(
                          hintText: 'Ask anything…',
                          hintStyle: AppText.body(14, color: AppColors.hint),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                        ),
                      ),
                    ),
                    Pressable(
                      onTap: () => _send(_input.text),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFF9CF2C4), Color(0xFF34C48F)],
                          ),
                        ),
                        child: const Icon(
                          Icons.arrow_upward_rounded,
                          color: AppColors.ink,
                          size: 22,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.m);
  final _Msg m;

  @override
  Widget build(BuildContext context) {
    final maxW = MediaQuery.sizeOf(context).width * .82;
    if (m.user) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          constraints: BoxConstraints(maxWidth: maxW),
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(6),
            ),
            gradient: LinearGradient(
              colors: [Color(0xFF9CF2C4), Color(0xFF34C48F)],
            ),
          ),
          child: Text(
            m.text,
            style: AppText.body(
              14,
              weight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
        ),
      );
    }
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: maxW),
        margin: const EdgeInsets.only(bottom: 12),
        child: GlassCard(
          radius: 20,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                m.text,
                style: AppText.body(14, height: 1.5, color: AppColors.text),
              ),
              if (m.points.isNotEmpty) ...[
                const SizedBox(height: 12),
                for (final b in m.points)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            color: const Color(0x267EE8B1),
                          ),
                          child: Icon(b.icon, size: 15, color: AppColors.mint),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: '${b.title}: ',
                                  style: AppText.body(
                                    13,
                                    weight: FontWeight.w700,
                                    color: AppColors.text,
                                  ),
                                ),
                                TextSpan(
                                  text: b.text,
                                  style: AppText.body(13, height: 1.4),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatefulWidget {
  const _TypingBubble();
  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        radius: 20,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 3; i++)
                Container(
                  width: 8,
                  height: 8,
                  margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
                  transform: Matrix4.translationValues(
                    0,
                    -4 *
                        math.max(
                          0,
                          math.sin((_c.value * 2 - i * .25) * math.pi),
                        ),
                    0,
                  ),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.mint,
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
