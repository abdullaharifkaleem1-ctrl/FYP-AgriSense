/// Demo data for guest mode. Matches the AgriSense scan result categories:
/// Fresh, Good, Ripe, Overripe, Visible Defect.
class ScanSample {
  const ScanSample(this.produce, this.variety, this.condition, this.confidence, this.when, this.emoji);
  final String produce, variety, condition, when, emoji;
  final int confidence; // %
}

class InventorySample {
  const InventorySample(this.produce, this.quantity, this.storage, this.daysLeft, this.emoji);
  final String produce, quantity, storage, emoji;
  final int daysLeft;
}

class NutritionSample {
  const NutritionSample(this.produce, this.emoji, this.calories, this.carbs, this.fibre, this.vitamin);
  final String produce, emoji, vitamin;
  final int calories; // kcal per 100 g
  final double carbs, fibre; // g per 100 g
}

const sampleScans = [
  ScanSample('Tomato', 'Salad tomato', 'Fresh', 94, 'Today, 9:15 AM', '🍅'),
  ScanSample('Mango', 'Chaunsa', 'Ripe', 88, 'Today, 8:40 AM', '🥭'),
  ScanSample('Banana', 'Cavendish', 'Overripe', 91, 'Yesterday', '🍌'),
  ScanSample('Apple', 'Kala Kulu', 'Good', 86, 'Yesterday', '🍎'),
  ScanSample('Potato', 'Table potato', 'Visible Defect', 79, '2 days ago', '🥔'),
];

const sampleInventory = [
  InventorySample('Banana', '6 pieces', 'Counter', 1, '🍌'),
  InventorySample('Spinach', '1 bunch', 'Fridge', 2, '🥬'),
  InventorySample('Tomato', '1 kg', 'Fridge', 4, '🍅'),
  InventorySample('Kinnow', '8 pieces', 'Fridge', 7, '🍊'),
  InventorySample('Potato', '2 kg', 'Pantry', 14, '🥔'),
];

const sampleNutrition = [
  NutritionSample('Mango', '🥭', 60, 15, 1.6, 'Vitamin C, A'),
  NutritionSample('Banana', '🍌', 89, 23, 2.6, 'Potassium, B6'),
  NutritionSample('Spinach', '🥬', 23, 3.6, 2.2, 'Iron, Vitamin K'),
];

const wasteTips = [
  'Ripe bananas? Mash them into pancakes or freeze them for smoothies.',
  'Store tomatoes at room temperature until ripe, then move them to the fridge.',
  'Keep spinach dry in a paper-lined box to make it last longer.',
];
