import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart' hide Text;
import 'package:shared_preferences/shared_preferences.dart';

import '../data/storage_tips.dart';
import '../data/produce_data.dart';
import '../services/freshness_classifier.dart';
import '../theme.dart';
import 'glass.dart';
import 'photo_provider.dart';
import 'tr_text.dart';

/// Remembers that the person accepted the scan terms.
class ScanConsent {
  ScanConsent._();
  static const _key = 'scan_terms_v1';

  static Future<bool> isAccepted() async {
    try {
      return (await SharedPreferences.getInstance()).getBool(_key) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> accept() async {
    try {
      await (await SharedPreferences.getInstance()).setBool(_key, true);
    } catch (_) {}
  }
}

Future<T?> _showCentered<T>(
  BuildContext context,
  Widget child, {
  bool dismissible = true,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: dismissible,
    barrierLabel: 'Close',
    barrierColor: const Color(0xCC000000),
    transitionDuration: const Duration(milliseconds: 380),
    pageBuilder: (context, a, s) => SafeArea(
      child: Center(
        child: Padding(padding: const EdgeInsets.all(20), child: child),
      ),
    ),
    transitionBuilder: (context, a, s, child) => FadeTransition(
      opacity: a.drive(CurveTween(curve: Curves.easeOut)),
      child: ScaleTransition(
        scale: a
            .drive(CurveTween(curve: Curves.easeOutBack))
            .drive(Tween(begin: .9, end: 1.0)),
        child: child,
      ),
    ),
  );
}

/// Solid (not see-through) card used by both dialogs.
class _Shell extends StatelessWidget {
  const _Shell({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * .86;
    return Material(
      type: MaterialType.transparency,
      child: Container(
        constraints: BoxConstraints(maxWidth: 420, maxHeight: maxH),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF15463A), Color(0xFF0A2119)],
          ),
          border: Border.all(color: const Color(0x4D7EE8B1)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x99000000),
              blurRadius: 40,
              offset: Offset(0, 20),
            ),
          ],
        ),
        child: ClipRRect(borderRadius: BorderRadius.circular(30), child: child),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Consent / accuracy notice
// ---------------------------------------------------------------------------

/// Returns true when the person accepts. With [readOnly] it is just an info
/// sheet with a single "Got it" button.
// SPRINT2-11: safety popup shown before scanning.
Future<bool?> showScanConsent(BuildContext context, {bool readOnly = false}) =>
    _showCentered<bool>(
      context,
      _ConsentCard(readOnly: readOnly),
      dismissible: readOnly,
    );

class _ConsentCard extends StatefulWidget {
  const _ConsentCard({required this.readOnly});
  final bool readOnly;
  @override
  State<_ConsentCard> createState() => _ConsentCardState();
}

class _ConsentCardState extends State<_ConsentCard> {
  bool _agree = false;

  static const _tips = [
    'Scan one item at a time',
    'Use daylight and avoid heavy shadows',
    'Fill the frame and keep the camera steady',
    'Skip filters and busy backgrounds',
  ];

  @override
  Widget build(BuildContext context) {
    final privacy = kIsWeb
        ? 'In the web version your photo is sent to the AgriSense server only to get this result, and the server does not save it. A small copy stays in your Scan History on this device until you delete it.'
        : 'On the phone app your photo is analysed on your device and is not uploaded. A small copy stays in your Scan History on this device until you delete it.';
    return _Shell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: LogoBadge(
                      size: 60,
                      icon: Icons.verified_user_outlined,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text('Before you scan', style: AppText.display(22)),
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: Text(
                      'About result accuracy and detection',
                      style: AppText.body(12.5),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _P(
                    'AgriSense looks at a photo of your fruit or vegetable, tries to recognise what it is, and estimates how fresh it is. It labels the item Fresh, Semi-fresh or Rotten and shows how confident the AI is in each label.',
                  ),
                  _P(
                    'These results are estimates, not guarantees. Accuracy depends on lighting, camera quality, angle, background and how clearly the item fills the frame. The AI can be wrong on unusual varieties, partly hidden items, or photos that are not produce. A high percentage means the AI is more sure, not that the food is definitely safe or unsafe.',
                  ),
                  _P(
                    'AgriSense cannot detect bacteria, mould inside the item, pesticides or other contamination, so it is a helpful guide and never a food-safety check. Always use your own judgement: check the smell, texture and appearance, and throw away food you are unsure about.',
                  ),
                  _P(privacy),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: const Color(0x1A7EE8B1),
                      border: Border.all(color: const Color(0x337EE8B1)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'For best results',
                          style: AppText.display(13.5, color: AppColors.mint),
                        ),
                        const SizedBox(height: 8),
                        for (final t in _tips)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 2),
                                  child: Icon(
                                    Icons.check_circle_rounded,
                                    size: 16,
                                    color: AppColors.mint,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    t,
                                    style: AppText.body(
                                      12.5,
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
                  if (!widget.readOnly) ...[
                    const SizedBox(height: 16),
                    Pressable(
                      scale: .98,
                      onTap: () => setState(() => _agree = !_agree),
                      child: Row(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: _agree
                                  ? AppColors.mint
                                  : const Color(0x1AFFFFFF),
                              border: Border.all(
                                color: _agree
                                    ? AppColors.mint
                                    : const Color(0x66FFFFFF),
                              ),
                            ),
                            child: AnimatedScale(
                              scale: _agree ? 1 : 0,
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutBack,
                              child: const Icon(
                                Icons.check_rounded,
                                size: 18,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'I understand that results are estimates and not food-safety advice.',
                              style: AppText.body(
                                12.5,
                                height: 1.4,
                                color: AppColors.text,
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
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 22),
            child: widget.readOnly
                ? GlowButton(
                    label: 'Got it',
                    height: 52,
                    onPressed: () => Navigator.pop(context, true),
                  )
                : Row(
                    children: [
                      Expanded(
                        child: GlassButton(
                          height: 52,
                          onPressed: () => Navigator.pop(context, false),
                          child: Text('Cancel', style: AppText.display(14.5)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: GlowButton(
                          label: 'Accept & Scan',
                          height: 52,
                          onPressed: _agree
                              ? () => Navigator.pop(context, true)
                              : null,
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _P extends StatelessWidget {
  const _P(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(text, style: AppText.body(13.5, height: 1.55)),
  );
}

// ---------------------------------------------------------------------------
// Freshness result
// ---------------------------------------------------------------------------

Color _labelColor(String l) => l == 'Fresh'
    ? AppColors.mint
    : (l == 'Semi-fresh' ? AppColors.mango : AppColors.coral);

IconData _labelIcon(String l) => l == 'Fresh'
    ? Icons.eco_rounded
    : (l == 'Semi-fresh'
          ? Icons.hourglass_bottom_rounded
          : Icons.warning_amber_rounded);

String _advice(String l) => l == 'Fresh'
    ? 'Looks fresh. Store it properly and enjoy it soon.'
    : (l == 'Semi-fresh'
          ? 'Starting to age. Best used soon: cooking, juicing or blending works well. Check the smell and texture first.'
          : 'Signs of spoilage. If it smells off or you can see mould, do not eat it.');

/// Finds the produce entry (for the details page) that matches a model label.
Produce? matchProduce(String? label) {
  if (label == null) return null;
  final l = label.trim().toLowerCase();
  if (l.isEmpty) return null;
  for (final p in allProduce) {
    final n = p.name.toLowerCase();
    if (p.id == l.replaceAll(' ', '-') || n == l || n.contains(l)) return p;
  }
  return null;
}

/// Centered result card. Returns 'again' when the person taps Scan again.
Future<String?> showFreshnessResult(
  BuildContext context,
  FreshnessResult r, {
  String? photoPath,
}) => _showCentered<String>(context, _ResultCard(r, photoPath));

class _ResultCard extends StatelessWidget {
  const _ResultCard(this.r, this.photoPath);
  final FreshnessResult r;
  final String? photoPath;

  @override
  Widget build(BuildContext context) {
    final color = _labelColor(r.label);
    final photo = photoProvider(photoPath);
    final top = r.confidence[r.label] ?? 0;
    final match = matchProduce(r.produceLabel);
    return _Shell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 8),
              child: Column(
                children: [
                  if (photo != null)
                    Container(
                      height: 200,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        color: const Color(0xFF081A14),
                      ),
                      // contain: the whole fruit is always visible, never cropped
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: Image(
                          image: photo,
                          fit: BoxFit.contain,
                          gaplessPlayback: true,
                        ),
                      ),
                    ),
                  const SizedBox(height: 14),
                  if (r.produceLabel != null)
                    _DetectedRow(r)
                  else
                    const _NoName(),
                  const SizedBox(height: 16),
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color.withAlpha(40),
                      border: Border.all(color: color.withAlpha(150)),
                    ),
                    child: Icon(_labelIcon(r.label), color: color, size: 28),
                  ),
                  const SizedBox(height: 12),
                  Text('Freshness result', style: AppText.body(12.5)),
                  const SizedBox(height: 2),
                  Text(r.label, style: AppText.display(30, color: color)),
                  const SizedBox(height: 4),
                  Text(
                    '${top.toStringAsFixed(1)}% - ${top >= 80 ? 'High' : top >= 50 ? 'Medium' : 'Low'} confidence',
                    style: AppText.body(
                      13,
                      weight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 18),
                  for (final e in r.confidence.entries)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 84,
                            child: Text(
                              e.key,
                              style: AppText.body(
                                13,
                                weight: e.key == r.label
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: AppColors.text,
                              ),
                            ),
                          ),
                          Expanded(
                            child: SlimBar(
                              value: e.value / 100,
                              color: _labelColor(e.key),
                              height: 8,
                            ),
                          ),
                          SizedBox(
                            width: 56,
                            child: Text(
                              '${e.value.toStringAsFixed(1)}%',
                              textAlign: TextAlign.end,
                              style: AppText.body(
                                12.5,
                                weight: FontWeight.w600,
                                color: AppColors.text,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: color.withAlpha(30),
                      border: Border.all(color: color.withAlpha(90)),
                    ),
                    child: Text(
                      _advice(r.label),
                      style: AppText.body(
                        13,
                        height: 1.45,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'AI estimate only. Always check smell and texture yourself.',
                    textAlign: TextAlign.center,
                    style: AppText.body(11, color: AppColors.hint),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (match != null) ...[
                  GlassButton(
                    height: 48,
                    onPressed: () =>
                        Navigator.pop(context, 'details:${match.id}'),
                    child: Text(
                      'View nutrition details',
                      style: AppText.display(14, color: AppColors.mint),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                Row(
                  children: [
                    Expanded(
                      child: GlassButton(
                        height: 52,
                        onPressed: () => Navigator.pop(context, 'again'),
                        child: Text('Scan again', style: AppText.display(14.5)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GlowButton(
                        label: 'Done',
                        height: 52,
                        onPressed: () => Navigator.pop(context, 'done'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Headline of the result: what the identification model thinks the item is,
/// its confidence, and the next best guesses.
class _DetectedRow extends StatelessWidget {
  const _DetectedRow(this.r);
  final FreshnessResult r;

  @override
  Widget build(BuildContext context) {
    final pct = r.produce[r.produceLabel] ?? 0;
    final sure = pct >= 50;
    final others =
        (r.produce.entries.where((e) => e.key != r.produceLabel).toList()
              ..sort((a, b) => b.value.compareTo(a.value)))
            .take(2)
            .where((e) => e.value >= 1)
            .toList();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x337EE8B1), Color(0x0F7EE8B1)],
        ),
        border: Border.all(color: const Color(0x557EE8B1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.search_rounded, color: AppColors.mint, size: 16),
              const SizedBox(width: 6),
              Text(
                'Detected item',
                style: AppText.body(11.5, color: AppColors.mint),
              ),
              const Spacer(),
              if (sure)
                Text(
                  '${pct.toStringAsFixed(1)}%',
                  style: AppText.display(14, color: AppColors.mint),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            sure ? r.produceLabel! : 'Not sure what this is',
            style: AppText.display(sure ? 26 : 18),
          ),
          if (sure && storageTips[r.produceLabel] != null) ...[
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.kitchen_outlined,
                  size: 16,
                  color: AppColors.mint,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    storageTips[r.produceLabel]!,
                    style: AppText.body(12.5),
                  ),
                ),
              ],
            ),
          ],
          if (others.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final e in others)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: const Color(0x1AFFFFFF),
                    ),
                    child: Text(
                      '${e.key} ${e.value.toStringAsFixed(0)}%',
                      style: AppText.body(11.5),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _NoName extends StatelessWidget {
  const _NoName();
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      color: const Color(0x1AFFFFFF),
      border: Border.all(color: const Color(0x33FFFFFF)),
    ),
    child: Row(
      children: [
        const Icon(Icons.info_outline_rounded, size: 18, color: AppColors.hint),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'Item name unavailable for this scan',
            style: AppText.body(12.5),
          ),
        ),
      ],
    ),
  );
}
