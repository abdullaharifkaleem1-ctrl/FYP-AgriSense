import 'package:flutter/material.dart' hide Text;

import '../widgets/tr_text.dart';

import '../data/produce_data.dart';
import '../data/stores.dart';
import '../theme.dart';
import '../widgets/glass.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});
  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  static const _filters = ['All', 'Fruits', 'Vegetables'];
  int _f = 0;
  final _store = InventoryStore.instance;

  Future<void> _add() async {
    var picked = sindhriMango;
    var qty = 1;
    var days = 5;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x99000000),
      builder: (context) => StatefulBuilder(
        builder: (context, set) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: GlassCard(
            blur: true,
            radius: 32,
            tint: const Color(0xCC12382C),
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 30),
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
                Text('Add item', style: AppText.display(20)),
                const SizedBox(height: 14),
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: allProduce.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final p = allProduce[i];
                      final on = p.id == picked.id;
                      return Pressable(
                        onTap: () => set(() => picked = p),
                        child: AnimatedContainer(
                          duration: Motion.base,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: on
                                ? AppColors.mint
                                : const Color(0x1AFFFFFF),
                            border: Border.all(
                              color: on
                                  ? AppColors.mint
                                  : const Color(0x33FFFFFF),
                            ),
                          ),
                          child: Text(
                            '${p.emoji} ${p.name}',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: on ? AppColors.ink : AppColors.muted,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 18),
                _Stepper(
                  'Quantity',
                  '$qty pcs',
                  () => set(() => qty = (qty - 1).clamp(1, 99)),
                  () => set(() => qty = (qty + 1).clamp(1, 99)),
                ),
                const SizedBox(height: 12),
                _Stepper(
                  'Days until it goes off',
                  '$days days',
                  () => set(() => days = (days - 1).clamp(1, 30)),
                  () => set(() => days = (days + 1).clamp(1, 30)),
                ),
                const SizedBox(height: 22),
                GlowButton(
                  label: 'Add Item',
                  icon: Icons.add_rounded,
                  onPressed: () {
                    _store.add(InventoryItem(picked, '$qty pcs', days));
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: AuroraBackground(
      child: SafeArea(
        child: AnimatedBuilder(
          animation: _store,
          builder: (context, _) {
            final items = _store.items.where((i) {
              if (_f == 1) return i.produce.kind == 'Fruit';
              if (_f == 2) return i.produce.kind == 'Vegetable';
              return true;
            }).toList();
            return Column(
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: ScreenHeader(title: 'Inventory'),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: FilterChips(
                    labels: _filters,
                    selected: _f,
                    onChanged: (i) => setState(() => _f = i),
                  ),
                ),
                if (_store.useSoon > 0) ...[
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: GlassCard(
                      radius: 18,
                      tint: const Color(0x30FF8A6B),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.hourglass_bottom_rounded,
                            size: 18,
                            color: AppColors.coral,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '${_store.useSoon} item${_store.useSoon == 1 ? '' : 's'} to use soon',
                            style: AppText.body(
                              13,
                              weight: FontWeight.w600,
                              color: AppColors.text,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Expanded(
                  child: items.isEmpty
                      ? Center(
                          child: Text(
                            'Nothing here yet. Tap Add Item.',
                            style: AppText.body(14),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                          itemCount: items.length,
                          itemBuilder: (context, i) {
                            final it = items[i];
                            return FadeSlide(
                              key: ObjectKey(it),
                              delay: i * 45,
                              dy: 14,
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Dismissible(
                                  key: ObjectKey(it),
                                  direction: DismissDirection.endToStart,
                                  onDismissed: (_) => _store.remove(it),
                                  background: Container(
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.only(right: 24),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(22),
                                      color: const Color(0x44FF8A6B),
                                    ),
                                    child: const Icon(
                                      Icons.delete_outline_rounded,
                                      color: AppColors.coral,
                                    ),
                                  ),
                                  child: _ItemCard(it),
                                ),
                              ),
                            );
                          },
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: GlowButton(
                    label: 'Add Item',
                    icon: Icons.add_rounded,
                    onPressed: _add,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

class _Stepper extends StatelessWidget {
  const _Stepper(this.label, this.value, this.onMinus, this.onPlus);
  final String label, value;
  final VoidCallback onMinus, onPlus;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(label, style: AppText.body(14, color: AppColors.text)),
      ),
      GlassIconButton(Icons.remove_rounded, size: 38, onTap: onMinus),
      SizedBox(
        width: 82,
        child: Text(
          value,
          textAlign: TextAlign.center,
          style: AppText.display(14.5),
        ),
      ),
      GlassIconButton(Icons.add_rounded, size: 38, onTap: onPlus),
    ],
  );
}

class _ItemCard extends StatelessWidget {
  const _ItemCard(this.it);
  final InventoryItem it;

  @override
  Widget build(BuildContext context) {
    final c = conditionColor(it.condition);
    return GlassCard(
      radius: 22,
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          ProduceThumb(it.produce, size: 56, radius: 16),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(it.produce.name, style: AppText.display(15)),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Text('${it.quantity} · ', style: AppText.body(12)),
                    Text(
                      it.condition,
                      style: AppText.body(
                        12,
                        weight: FontWeight.w600,
                        color: c,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.schedule_rounded, size: 13, color: c),
                    const SizedBox(width: 4),
                    Text(
                      'Expires in ${it.daysLeft} day${it.daysLeft == 1 ? '' : 's'}',
                      style: AppText.body(11.5, color: c),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        ],
      ),
    );
  }
}
