import 'package:flutter/material.dart' hide Text;

import '../widgets/tr_text.dart';

import '../data/scan_history.dart';
import '../theme.dart';
import '../widgets/glass.dart';

/// Timeline of comparison: every saved scan of one fruit or vegetable,
/// newest first, each compared with the scan before it.
class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key});
  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  String? _selected;

  static const _rank = {'Fresh': 0, 'Semi-fresh': 1, 'Rotten': 2};

  static Color _color(String label) => label == 'Fresh'
      ? AppColors.mint
      : (label == 'Semi-fresh' ? AppColors.mango : AppColors.coral);

  static String _date(BuildContext context, DateTime t) =>
      '${t.day}/${t.month}/${t.year}, ${TimeOfDay.fromDateTime(t).format(context)}';

  static (String, IconData) _change(ScanRecord now, ScanRecord? before) {
    if (before == null) return ('First scan', Icons.flag_outlined);
    final d = (_rank[now.label] ?? 0) - (_rank[before.label] ?? 0);
    if (d > 0) return ('Less fresh than before', Icons.trending_down_rounded);
    if (d < 0) return ('Fresher than before', Icons.trending_up_rounded);
    return ('Same as before', Icons.trending_flat_rounded);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: AuroraBackground(
      child: SafeArea(
        child: ListenableBuilder(
          listenable: ScanHistory.instance,
          builder: (context, _) {
            // Scans whose item was not identified cannot be compared.
            final named = ScanHistory.instance.items
                .where((s) => s.name != null)
                .toList();
            final names = {for (final s in named) s.name!}.toList();
            final name = names.contains(_selected)
                ? _selected
                : (names.isEmpty ? null : names.first);
            final scans = named.where((s) => s.name == name).toList();
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                const ScreenHeader(title: 'Comparison Timeline'),
                const SizedBox(height: 18),
                if (name == null)
                  Padding(
                    padding: const EdgeInsets.only(top: 80),
                    child: Text(
                      'No scans to compare yet.',
                      textAlign: TextAlign.center,
                      style: AppText.body(13),
                    ),
                  )
                else ...[
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final n in names)
                        ChoiceChip(
                          label: Text(n),
                          selected: n == name,
                          onSelected: (_) => setState(() => _selected = n),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  for (var i = 0; i < scans.length; i++)
                    _entry(
                      context,
                      scans[i],
                      i + 1 < scans.length ? scans[i + 1] : null,
                    ),
                ],
              ],
            );
          },
        ),
      ),
    ),
  );

  Widget _entry(BuildContext context, ScanRecord s, ScanRecord? before) {
    final c = _color(s.label);
    final (text, icon) = _change(s, before);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        radius: 22,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            if (s.thumb != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.memory(
                  s.thumb!,
                  width: 52,
                  height: 52,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                ),
              ),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_date(context, s.time), style: AppText.body(12)),
                  const SizedBox(height: 6),
                  StatusChip(s.label, c),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(icon, size: 16, color: AppColors.muted),
                      const SizedBox(width: 6),
                      Flexible(child: Text(text, style: AppText.body(12))),
                    ],
                  ),
                ],
              ),
            ),
            ConfidenceRing(percent: s.confidence, color: c),
          ],
        ),
      ),
    );
  }
}
