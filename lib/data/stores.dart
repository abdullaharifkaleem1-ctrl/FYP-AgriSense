import 'package:flutter/foundation.dart';

import 'produce_data.dart';

/// In-memory favourites (swap for persistent storage later).
class FavoritesStore extends ChangeNotifier {
  FavoritesStore._();
  static final FavoritesStore instance = FavoritesStore._();

  final Set<String> _ids = {};
  bool has(String id) => _ids.contains(id);
  int get count => _ids.length;

  void toggle(String id) {
    if (!_ids.remove(id)) _ids.add(id);
    notifyListeners();
  }
}

class InventoryItem {
  InventoryItem(this.produce, this.quantity, this.daysLeft);
  final Produce produce;
  String quantity;
  int daysLeft;

  String get condition =>
      daysLeft <= 2 ? 'Use soon' : (daysLeft <= 4 ? 'Fair' : 'Good');
}

/// In-memory pantry list that drives the Inventory screen and Home counters.
class InventoryStore extends ChangeNotifier {
  InventoryStore._();
  static final InventoryStore instance = InventoryStore._();

  final List<InventoryItem> items = [
    InventoryItem(sindhriMango, '5 pcs', 3),
    InventoryItem(banana, '8 pcs', 5),
    InventoryItem(tomato, '6 pcs', 5),
    InventoryItem(spinach, '1 bunch', 4),
    InventoryItem(apple, '4 pcs', 6),
  ];

  int get useSoon => items.where((i) => i.daysLeft <= 2).length;

  void add(InventoryItem item) {
    items.insert(0, item);
    notifyListeners();
  }

  void remove(InventoryItem item) {
    items.remove(item);
    notifyListeners();
  }
}
