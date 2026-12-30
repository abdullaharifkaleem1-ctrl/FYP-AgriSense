import 'package:flutter/material.dart' hide Text;

import '../widgets/tr_text.dart';

import '../data/scan_history.dart';
import '../l10n.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/glass.dart';
import '../widgets/scan_dialogs.dart' show matchProduce;
import 'details_screen.dart';
import 'timeline_screen.dart';

/// Past scans, saved on this device.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _history = ScanHistory.instance;

  /// Cards that are fading out before they are removed.
  final Set<String> _leaving = {};
  static const _exit = Duration(milliseconds: 320);

  @override
  void initState() {
    super.initState();
    _history.load();
  }

  void _open(ScanRecord s) {
    final match = matchProduce(s.name);
    if (match == null) {
      showMsg(context, 'No detail page for this item yet.');
      return;
    }
    Navigator.pushNamed(context, '/details', arguments: DetailsArgs(match));
  }

  Future<bool> _confirm(String title, String message) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF0C241C),
          title: Text(title, style: AppText.display(18)),
          content: Text(message, style: AppText.body(13.5, height: 1.5)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(foregroundColor: AppColors.coral),
              child: const Text('Delete'),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _delete(ScanRecord s) async {
    if (await _confirm(
      'Delete this scan?',
      'It will be removed from your history.',
    )) {
      if (mounted) setState(() => _leaving.add(s.id));
    }
  }

  Future<void> _clear() async {
    if (await _confirm(
      'Delete all scans?',
      'Your whole scan history will be removed. This cannot be undone.',
    )) {
      if (mounted) {
        setState(() => _leaving.addAll(_history.items.map((s) => s.id)));
      }
      await Future<void>.delayed(_exit);
      await _history.clear();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: AuroraBackground(
      child: SafeArea(
        child: ListenableBuilder(
          listenable: _history,
          builder: (context, _) {
            final items = _history.items;
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              itemCount: items.isEmpty ? 2 : items.length + 1,
              // Keeps each card's state when one above it is removed.
              findChildIndexCallback: (key) {
                final i = items.indexWhere((s) => ValueKey(s.id) == key);
                return i < 0 ? null : i + 1;
              },
              itemBuilder: (context, i) {
                if (i == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: ScreenHeader(
                      title: 'Scan History',
                      trailing: items.isEmpty
                          ? null
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                GlassIconButton(
                                  Icons.timeline_rounded,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const TimelineScreen(),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GlassIconButton(
                                  Icons.delete_sweep_outlined,
                                  color: AppColors.coral,
                                  onTap: _clear,
                                ),
                              ],
                            ),
                    ),
                  );
                }
                if (items.isEmpty) return const FadeSlide(child: _Empty());
                final s = items[i - 1];
                // Fades and folds away when deleted; the rest slide up.
                return TweenAnimationBuilder<double>(
                  key: ValueKey(s.id),
                  tween: Tween(end: _leaving.contains(s.id) ? 0.0 : 1.0),
                  duration: _exit,
                  curve: Curves.easeInOutCubic,
                  onEnd: () {
                    if (_leaving.contains(s.id)) _history.remove(s.id);
                  },
                  builder: (context, v, child) => ClipRect(
                    child: Align(
                      alignment: Alignment.topCenter,
                      heightFactor: v,
                      child: Opacity(opacity: v, child: child),
                    ),
                  ),
                  child: FadeSlide(
                    delay: i < 8 ? (i - 1) * 55 : 0,
                    dy: 16,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Pressable(
                        onTap: () => _open(s),
                        child: _ScanCard(s, onDelete: () => _delete(s)),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    ),
  );
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 80),
    child: Column(
      children: [
        const Icon(Icons.history_rounded, size: 52, color: AppColors.hint),
        const SizedBox(height: 14),
        Text('No scans yet', style: AppText.display(18)),
        const SizedBox(height: 6),
        Text(
          'Fruits and vegetables you scan will appear here.',
          textAlign: TextAlign.center,
          style: AppText.body(12.5),
        ),
      ],
    ),
  );
}

String _when(BuildContext context, DateTime t) {
  final now = DateTime.now();
  final days = DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime.utc(t.year, t.month, t.day)).inDays;
  final time = TimeOfDay.fromDateTime(t).format(context);
  final day = days == 0
      ? tr('Today')
      : days == 1
      ? tr('Yesterday')
      : '${t.day}/${t.month}/${t.year}';
  return '$day, $time';
}

class _ScanCard extends StatelessWidget {
  const _ScanCard(this.s, {required this.onDelete});
  final ScanRecord s;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = s.label == 'Fresh'
        ? AppColors.mint
        : (s.label == 'Semi-fresh' ? AppColors.mango : AppColors.coral);
    final thumb = s.thumb;
    return GlassCard(
      radius: 24,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: c.withAlpha(34),
            ),
            child: thumb == null
                ? Icon(Icons.eco_rounded, color: c, size: 30)
                : Image.memory(thumb, fit: BoxFit.cover, gaplessPlayback: true),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.name ?? 'Unknown item',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.display(16),
                ),
                const SizedBox(height: 2),
                Text(
                  _when(context, s.time),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(12),
                ),
                const SizedBox(height: 8),
                StatusChip(s.label, c),
              ],
            ),
          ),
          ConfidenceRing(percent: s.confidence, color: c),
          const SizedBox(width: 4),
          IconButton(
            tooltip: tr('Delete'),
            onPressed: onDelete,
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.coral,
            ),
          ),
        ],
      ),
    );
  }
}
