import 'package:flutter/material.dart';

import '../theme.dart';

/// One vitamin or mineral row. Values are per 100 g (approximate, USDA-style).
class Nutrient {
  const Nutrient(this.name, this.amount, this.note, this.icon, this.color);
  final String name, amount, note;
  final IconData icon;
  final Color color;
}

class Benefit {
  const Benefit(this.icon, this.title, this.text);
  final IconData icon;
  final String title, text;
}

class Produce {
  const Produce({
    required this.id,
    required this.name,
    required this.local,
    required this.kind,
    required this.emoji,
    required this.accent,
    required this.months,
    required this.about,
    required this.kcal,
    required this.carbs,
    required this.protein,
    required this.fat,
    required this.fiber,
    required this.vitamins,
    required this.minerals,
    required this.benefits,
    required this.storage,
    required this.caution,
    this.freshness = 'Very Fresh',
    this.ripeness = 'Ripe',
    this.quality = 'Excellent',
    this.confidence = 96,
  });

  final String id, name, local, kind, emoji, about, storage, caution;
  final String freshness, ripeness, quality;
  final int confidence;
  final Color accent;

  /// Months (1-12) when it is in season locally. Empty = available all year.
  final List<int> months;
  final int kcal;
  final double carbs, protein, fat, fiber;
  final List<Nutrient> vitamins, minerals;
  final List<Benefit> benefits;

  bool get isMango => id.contains('mango');
  bool get inSeason => months.isEmpty || months.contains(DateTime.now().month);
  String get seasonLabel => months.isEmpty
      ? 'Year-round'
      : (months.contains(DateTime.now().month) ? 'In season' : 'Off season');
}

const _c = AppColors.sky;
const _a = AppColors.mango;
const _g = AppColors.mint;
const _p = AppColors.violet;

const sindhriMango = Produce(
  id: 'sindhri-mango',
  name: 'Sindhri Mango',
  local: 'Local Variety',
  kind: 'Fruit',
  emoji: '🥭',
  accent: AppColors.mango,
  months: [5, 6, 7, 8],
  about: 'Sindhri is a popular Pakistani mango variety known for its sweet taste, rich aroma and soft texture.',
  kcal: 60,
  carbs: 15,
  protein: 0.8,
  fat: 0.4,
  fiber: 1.6,
  vitamins: [
    Nutrient('Vitamin C', '36 mg', 'Immune support', Icons.shield_outlined, _a),
    Nutrient(
      'Vitamin A',
      '54 µg',
      'Good for vision',
      Icons.visibility_outlined,
      Color(0xFFFFD84D),
    ),
    Nutrient(
      'Vitamin E',
      '0.9 mg',
      'Antioxidant',
      Icons.auto_awesome_outlined,
      _g,
    ),
    Nutrient('Folate', '43 µg', 'Cell growth', Icons.spa_outlined, _p),
  ],
  minerals: [
    Nutrient(
      'Potassium',
      '168 mg',
      'Heart health',
      Icons.favorite_border_rounded,
      _g,
    ),
    Nutrient(
      'Magnesium',
      '10 mg',
      'Muscle function',
      Icons.fitness_center_rounded,
      _c,
    ),
    Nutrient('Calcium', '11 mg', 'Bone health', Icons.straighten_rounded, _c),
    Nutrient('Copper', '0.1 mg', 'Enzyme function', Icons.bolt_outlined, _a),
  ],
  benefits: [
    Benefit(
      Icons.face_retouching_natural_rounded,
      'Skin',
      'Vitamin C supports collagen production and gives skin a natural glow.',
    ),
    Benefit(
      Icons.restaurant_rounded,
      'Gut Health',
      'Contains fibre that supports digestion and regularity.',
    ),
    Benefit(
      Icons.shield_outlined,
      'Immunity',
      'Vitamin C and vitamin A support normal immune function.',
    ),
    Benefit(
      Icons.air_rounded,
      'Hair',
      'Provides vitamins and antioxidants that support a healthy scalp and hair.',
    ),
    Benefit(
      Icons.straighten_rounded,
      'Bones',
      'Has vitamin K, magnesium and a little calcium for bone health.',
    ),
  ],
  storage: 'Ripen at room temperature. Once soft and fragrant, keep in the fridge for up to 5 days.',
  caution:
      'Naturally sweet. If you manage blood sugar, keep to a small portion.',
);

const chaunsaMango = Produce(
  id: 'chaunsa-mango',
  name: 'Chaunsa Mango',
  local: 'Local Variety',
  kind: 'Fruit',
  emoji: '🥭',
  accent: AppColors.mango,
  months: [6, 7, 8, 9],
  about: 'Chaunsa is prized for its honey-sweet flavour and smooth, fibre-free pulp.',
  kcal: 60,
  carbs: 15,
  protein: 0.8,
  fat: 0.4,
  fiber: 1.6,
  freshness: 'Fresh',
  confidence: 92,
  vitamins: [
    Nutrient('Vitamin C', '36 mg', 'Immune support', Icons.shield_outlined, _a),
    Nutrient(
      'Vitamin A',
      '54 µg',
      'Good for vision',
      Icons.visibility_outlined,
      Color(0xFFFFD84D),
    ),
    Nutrient('Folate', '43 µg', 'Cell growth', Icons.spa_outlined, _p),
  ],
  minerals: [
    Nutrient(
      'Potassium',
      '168 mg',
      'Heart health',
      Icons.favorite_border_rounded,
      _g,
    ),
    Nutrient(
      'Magnesium',
      '10 mg',
      'Muscle function',
      Icons.fitness_center_rounded,
      _c,
    ),
  ],
  benefits: [
    Benefit(
      Icons.shield_outlined,
      'Immunity',
      'Vitamin C and vitamin A support normal immune function.',
    ),
    Benefit(
      Icons.restaurant_rounded,
      'Digestion',
      'Fibre and natural enzymes make it easy on the stomach.',
    ),
    Benefit(
      Icons.bolt_rounded,
      'Energy',
      'Natural sugars give quick, usable energy.',
    ),
  ],
  storage: 'Keep at room temperature until ripe, then refrigerate.',
  caution: 'Naturally sweet. Watch the portion if you track sugar.',
);

const banana = Produce(
  id: 'banana',
  name: 'Banana',
  local: 'Cavendish',
  kind: 'Fruit',
  emoji: '🍌',
  accent: Color(0xFFFFD84D),
  months: [],
  about: 'An easy, portable fruit with steady energy and plenty of potassium.',
  kcal: 89,
  carbs: 23,
  protein: 1.1,
  fat: 0.3,
  fiber: 2.6,
  freshness: 'Good',
  quality: 'Good',
  confidence: 91,
  vitamins: [
    Nutrient(
      'Vitamin B6',
      '0.4 mg',
      'Energy metabolism',
      Icons.bolt_outlined,
      _a,
    ),
    Nutrient('Vitamin C', '9 mg', 'Immune support', Icons.shield_outlined, _g),
    Nutrient('Folate', '20 µg', 'Cell growth', Icons.spa_outlined, _p),
  ],
  minerals: [
    Nutrient(
      'Potassium',
      '358 mg',
      'Heart health',
      Icons.favorite_border_rounded,
      _g,
    ),
    Nutrient(
      'Magnesium',
      '27 mg',
      'Muscle function',
      Icons.fitness_center_rounded,
      _c,
    ),
  ],
  benefits: [
    Benefit(
      Icons.favorite_border_rounded,
      'Heart',
      'Potassium supports normal blood pressure.',
    ),
    Benefit(
      Icons.bolt_rounded,
      'Energy',
      'A good pre-workout or school snack.',
    ),
    Benefit(
      Icons.restaurant_rounded,
      'Digestion',
      'Fibre and resistant starch (when less ripe) help digestion.',
    ),
  ],
  storage:
      'Keep on the counter. Freeze very ripe bananas for smoothies and baking.',
  caution: 'Riper bananas contain more sugar.',
);

const tomato = Produce(
  id: 'tomato',
  name: 'Tomato',
  local: 'Salad tomato',
  kind: 'Vegetable',
  emoji: '🍅',
  accent: Color(0xFFFF6B5B),
  months: [],
  about: 'Juicy and tangy, tomatoes are rich in lycopene, which gives them their red colour.',
  kcal: 18,
  carbs: 3.9,
  protein: 0.9,
  fat: 0.2,
  fiber: 1.2,
  vitamins: [
    Nutrient('Vitamin C', '14 mg', 'Immune support', Icons.shield_outlined, _a),
    Nutrient(
      'Vitamin A',
      '42 µg',
      'Good for vision',
      Icons.visibility_outlined,
      Color(0xFFFFD84D),
    ),
    Nutrient('Folate', '15 µg', 'Cell growth', Icons.spa_outlined, _p),
  ],
  minerals: [
    Nutrient(
      'Potassium',
      '237 mg',
      'Heart health',
      Icons.favorite_border_rounded,
      _g,
    ),
    Nutrient(
      'Magnesium',
      '11 mg',
      'Muscle function',
      Icons.fitness_center_rounded,
      _c,
    ),
    Nutrient('Calcium', '10 mg', 'Bone health', Icons.straighten_rounded, _c),
  ],
  benefits: [
    Benefit(
      Icons.favorite_border_rounded,
      'Heart',
      'Potassium and lycopene fit well in a heart-friendly diet.',
    ),
    Benefit(
      Icons.face_retouching_natural_rounded,
      'Skin',
      'Vitamin C and antioxidants support healthy skin.',
    ),
    Benefit(Icons.water_drop_outlined, 'Hydration', 'About 95% water.'),
  ],
  storage: 'Store at room temperature until ripe, then move to the fridge.',
  caution: 'Acidic. Can trigger reflux in some people.',
);

const spinach = Produce(
  id: 'spinach',
  name: 'Spinach',
  local: 'Palak',
  kind: 'Vegetable',
  emoji: '🥬',
  accent: Color(0xFF4CC36A),
  months: [10, 11, 12, 1, 2, 3],
  about: 'A leafy green packed with vitamin K, folate and iron. Great in curries, soups and salads.',
  kcal: 23,
  carbs: 3.6,
  protein: 2.9,
  fat: 0.4,
  fiber: 2.2,
  freshness: 'Fresh',
  ripeness: 'Ready to eat',
  quality: 'Good',
  confidence: 89,
  vitamins: [
    Nutrient(
      'Vitamin K',
      '483 µg',
      'Blood & bones',
      Icons.bloodtype_outlined,
      _g,
    ),
    Nutrient(
      'Vitamin A',
      '469 µg',
      'Good for vision',
      Icons.visibility_outlined,
      Color(0xFFFFD84D),
    ),
    Nutrient('Folate', '194 µg', 'Cell growth', Icons.spa_outlined, _p),
    Nutrient('Vitamin C', '28 mg', 'Immune support', Icons.shield_outlined, _a),
  ],
  minerals: [
    Nutrient('Iron', '2.7 mg', 'Oxygen transport', Icons.bolt_outlined, _a),
    Nutrient(
      'Magnesium',
      '79 mg',
      'Muscle function',
      Icons.fitness_center_rounded,
      _c,
    ),
    Nutrient('Calcium', '99 mg', 'Bone health', Icons.straighten_rounded, _c),
  ],
  benefits: [
    Benefit(
      Icons.straighten_rounded,
      'Bones',
      'Vitamin K supports normal bone health.',
    ),
    Benefit(
      Icons.bloodtype_outlined,
      'Blood',
      'Iron and folate help the body make red blood cells.',
    ),
    Benefit(
      Icons.visibility_outlined,
      'Eyes',
      'Vitamin A contributes to normal vision.',
    ),
  ],
  storage:
      'Keep dry in a paper-lined box in the fridge. Use within 3 to 4 days.',
  caution: 'High in vitamin K. If you take blood thinners, keep your intake consistent.',
);

const apple = Produce(
  id: 'apple',
  name: 'Apple',
  local: 'Kala Kulu',
  kind: 'Fruit',
  emoji: '🍎',
  accent: Color(0xFFE5483F),
  months: [8, 9, 10, 11, 12, 1],
  about: 'Crisp, sweet and easy to carry. The skin holds most of the fibre and antioxidants.',
  kcal: 52,
  carbs: 14,
  protein: 0.3,
  fat: 0.2,
  fiber: 2.4,
  freshness: 'Good',
  quality: 'Good',
  confidence: 86,
  vitamins: [
    Nutrient('Vitamin C', '5 mg', 'Immune support', Icons.shield_outlined, _a),
    Nutrient('Folate', '3 µg', 'Cell growth', Icons.spa_outlined, _p),
  ],
  minerals: [
    Nutrient(
      'Potassium',
      '107 mg',
      'Heart health',
      Icons.favorite_border_rounded,
      _g,
    ),
    Nutrient(
      'Magnesium',
      '5 mg',
      'Muscle function',
      Icons.fitness_center_rounded,
      _c,
    ),
  ],
  benefits: [
    Benefit(
      Icons.restaurant_rounded,
      'Digestion',
      'Pectin fibre feeds good gut bacteria.',
    ),
    Benefit(
      Icons.favorite_border_rounded,
      'Heart',
      'Fibre fits well in a heart-healthy diet.',
    ),
    Benefit(
      Icons.hourglass_bottom_rounded,
      'Fullness',
      'Fibre and water help you feel full.',
    ),
  ],
  storage:
      'Apples last longest in the fridge crisper drawer, away from bananas.',
  caution: 'Wash well and eat the skin for the most fibre.',
);

const watermelon = Produce(
  id: 'watermelon',
  name: 'Watermelon',
  local: 'Tarbooz',
  kind: 'Fruit',
  emoji: '🍉',
  accent: Color(0xFFFF5E6C),
  months: [4, 5, 6, 7, 8],
  about: 'Cooling and very hydrating. A summer favourite across Pakistan.',
  kcal: 30,
  carbs: 7.6,
  protein: 0.6,
  fat: 0.2,
  fiber: 0.4,
  vitamins: [
    Nutrient('Vitamin C', '8 mg', 'Immune support', Icons.shield_outlined, _a),
    Nutrient(
      'Vitamin A',
      '28 µg',
      'Good for vision',
      Icons.visibility_outlined,
      Color(0xFFFFD84D),
    ),
  ],
  minerals: [
    Nutrient(
      'Potassium',
      '112 mg',
      'Heart health',
      Icons.favorite_border_rounded,
      _g,
    ),
    Nutrient(
      'Magnesium',
      '10 mg',
      'Muscle function',
      Icons.fitness_center_rounded,
      _c,
    ),
  ],
  benefits: [
    Benefit(
      Icons.water_drop_outlined,
      'Hydration',
      'About 91% water, ideal on hot days.',
    ),
    Benefit(
      Icons.favorite_border_rounded,
      'Heart',
      'Contains lycopene and potassium.',
    ),
    Benefit(
      Icons.local_fire_department_outlined,
      'Light',
      'Low in calories for its volume.',
    ),
  ],
  storage: 'Keep whole fruit at room temperature. Refrigerate cut pieces and eat within 3 days.',
  caution: 'Low in fibre, so pair it with protein if you want to stay full.',
);

const kinnow = Produce(
  id: 'kinnow',
  name: 'Kinnow',
  local: 'Punjab citrus',
  kind: 'Fruit',
  emoji: '🍊',
  accent: Color(0xFFFF9A2E),
  months: [12, 1, 2],
  about:
      'Kinnow is Punjab’s winter citrus. Juicy, tangy and full of vitamin C.',
  kcal: 53,
  carbs: 13.3,
  protein: 0.8,
  fat: 0.3,
  fiber: 1.8,
  vitamins: [
    Nutrient('Vitamin C', '27 mg', 'Immune support', Icons.shield_outlined, _a),
    Nutrient(
      'Vitamin A',
      '34 µg',
      'Good for vision',
      Icons.visibility_outlined,
      Color(0xFFFFD84D),
    ),
    Nutrient('Folate', '16 µg', 'Cell growth', Icons.spa_outlined, _p),
  ],
  minerals: [
    Nutrient(
      'Potassium',
      '166 mg',
      'Heart health',
      Icons.favorite_border_rounded,
      _g,
    ),
    Nutrient('Calcium', '37 mg', 'Bone health', Icons.straighten_rounded, _c),
  ],
  benefits: [
    Benefit(
      Icons.shield_outlined,
      'Immunity',
      'Vitamin C supports normal immune function in winter.',
    ),
    Benefit(
      Icons.face_retouching_natural_rounded,
      'Skin',
      'Vitamin C is needed for collagen formation.',
    ),
    Benefit(
      Icons.water_drop_outlined,
      'Hydration',
      'Juicy segments add to daily fluid intake.',
    ),
  ],
  storage: 'Keeps about a week on the counter, up to 3 weeks in the fridge.',
  caution: 'Eat the whole fruit rather than only the juice to keep the fibre.',
);

const guava = Produce(
  id: 'guava',
  name: 'Guava',
  local: 'Amrood',
  kind: 'Fruit',
  emoji: '🍐',
  accent: Color(0xFF9BD65B),
  months: [10, 11, 12, 1, 2],
  about: 'One of the richest everyday sources of vitamin C and fibre.',
  kcal: 68,
  carbs: 14.3,
  protein: 2.6,
  fat: 1,
  fiber: 5.4,
  vitamins: [
    Nutrient(
      'Vitamin C',
      '228 mg',
      'Immune support',
      Icons.shield_outlined,
      _a,
    ),
    Nutrient('Folate', '49 µg', 'Cell growth', Icons.spa_outlined, _p),
    Nutrient(
      'Vitamin A',
      '31 µg',
      'Good for vision',
      Icons.visibility_outlined,
      Color(0xFFFFD84D),
    ),
  ],
  minerals: [
    Nutrient(
      'Potassium',
      '417 mg',
      'Heart health',
      Icons.favorite_border_rounded,
      _g,
    ),
    Nutrient(
      'Magnesium',
      '22 mg',
      'Muscle function',
      Icons.fitness_center_rounded,
      _c,
    ),
  ],
  benefits: [
    Benefit(Icons.shield_outlined, 'Immunity', 'Very high in vitamin C.'),
    Benefit(
      Icons.restaurant_rounded,
      'Gut Health',
      'About 5 g of fibre per 100 g.',
    ),
    Benefit(
      Icons.favorite_border_rounded,
      'Heart',
      'Potassium and fibre support heart health.',
    ),
  ],
  storage: 'Ripen on the counter, then refrigerate for 2 to 3 days.',
  caution: 'The seeds are hard. Chew well or remove for children.',
);

const carrot = Produce(
  id: 'carrot',
  name: 'Carrot',
  local: 'Gajar',
  kind: 'Vegetable',
  emoji: '🥕',
  accent: Color(0xFFFF8A2B),
  months: [11, 12, 1, 2, 3],
  about: 'Sweet, crunchy and loaded with beta-carotene. Delicious raw, cooked or in gajar ka halwa.',
  kcal: 41,
  carbs: 9.6,
  protein: 0.9,
  fat: 0.2,
  fiber: 2.8,
  vitamins: [
    Nutrient(
      'Vitamin A',
      '835 µg',
      'Good for vision',
      Icons.visibility_outlined,
      Color(0xFFFFD84D),
    ),
    Nutrient(
      'Vitamin K',
      '13 µg',
      'Blood & bones',
      Icons.bloodtype_outlined,
      _g,
    ),
    Nutrient('Vitamin C', '6 mg', 'Immune support', Icons.shield_outlined, _a),
  ],
  minerals: [
    Nutrient(
      'Potassium',
      '320 mg',
      'Heart health',
      Icons.favorite_border_rounded,
      _g,
    ),
    Nutrient('Calcium', '33 mg', 'Bone health', Icons.straighten_rounded, _c),
  ],
  benefits: [
    Benefit(
      Icons.visibility_outlined,
      'Eyes',
      'Beta-carotene becomes vitamin A, which supports vision.',
    ),
    Benefit(
      Icons.face_retouching_natural_rounded,
      'Skin',
      'Vitamin A supports normal skin.',
    ),
    Benefit(
      Icons.restaurant_rounded,
      'Digestion',
      'Provides fibre for regularity.',
    ),
  ],
  storage:
      'Remove leafy tops and keep in the fridge in a bag. Lasts 2 to 3 weeks.',
  caution: 'Cooking with a little oil helps absorb the beta-carotene.',
);

const allProduce = <Produce>[
  sindhriMango,
  chaunsaMango,
  watermelon,
  banana,
  tomato,
  spinach,
  apple,
  kinnow,
  guava,
  carrot,
];

Produce produceById(String id) =>
    allProduce.firstWhere((p) => p.id == id, orElse: () => sindhriMango);

/// Fresh picks for today: what's in season now first, then year-round items.
List<Produce> freshPicks() {
  final list = [...allProduce];
  int rank(Produce p) => p.months.isEmpty ? 1 : (p.inSeason ? 0 : 2);
  list.sort((a, b) => rank(a).compareTo(rank(b)));
  return list;
}

class Recipe {
  const Recipe({
    required this.title,
    required this.emoji,
    required this.meal,
    required this.minutes,
    required this.tags,
    required this.uses,
    required this.ingredients,
    required this.steps,
  });
  final String title, emoji, meal;
  final int minutes;
  final List<String> tags, uses, ingredients, steps;
}

const allRecipes = <Recipe>[
  Recipe(
    title: 'Mango Yogurt Bowl',
    emoji: '🥭',
    meal: 'Breakfast',
    minutes: 15,
    tags: ['Healthy', 'High Protein'],
    uses: ['sindhri-mango', 'chaunsa-mango'],
    ingredients: [
      '1 ripe mango, diced',
      '1 cup thick yogurt',
      '2 tbsp granola',
      '1 tbsp pumpkin seeds',
      'Honey, to taste',
    ],
    steps: [
      'Spoon yogurt into a bowl.',
      'Top with diced mango, granola and seeds.',
      'Drizzle with a little honey and serve cold.',
    ],
  ),
  Recipe(
    title: 'Mango Chia Pudding',
    emoji: '🥣',
    meal: 'Breakfast',
    minutes: 10,
    tags: ['High Fiber'],
    uses: ['sindhri-mango', 'chaunsa-mango'],
    ingredients: [
      '3 tbsp chia seeds',
      '1 cup milk of choice',
      '1 mango',
      '1 tsp honey',
    ],
    steps: [
      'Stir chia into the milk and chill 4 hours or overnight.',
      'Blend half the mango and layer it over the pudding.',
      'Top with fresh mango pieces.',
    ],
  ),
  Recipe(
    title: 'Mango Smoothie',
    emoji: '🥤',
    meal: 'Snack',
    minutes: 5,
    tags: ['Energy Boost'],
    uses: ['sindhri-mango', 'chaunsa-mango', 'banana'],
    ingredients: [
      '1 mango',
      '1 banana',
      '1 cup milk or yogurt',
      'Ice, as needed',
    ],
    steps: [
      'Add everything to a blender.',
      'Blend until smooth.',
      'Serve straight away.',
    ],
  ),
  Recipe(
    title: 'Mango Salad',
    emoji: '🥗',
    meal: 'Lunch',
    minutes: 12,
    tags: ['Light', 'Fresh'],
    uses: ['sindhri-mango', 'chaunsa-mango', 'tomato'],
    ingredients: [
      '1 firm mango',
      '1 cucumber',
      '1 tomato',
      'Mint leaves',
      'Lemon juice, chaat masala',
    ],
    steps: [
      'Dice mango, cucumber and tomato.',
      'Toss with lemon juice and chaat masala.',
      'Finish with torn mint.',
    ],
  ),
  Recipe(
    title: 'Banana Oat Pancakes',
    emoji: '🥞',
    meal: 'Breakfast',
    minutes: 15,
    tags: ['No Waste', 'Quick'],
    uses: ['banana'],
    ingredients: [
      '2 ripe bananas',
      '1 cup oats',
      '2 eggs',
      '1 tsp baking powder',
    ],
    steps: [
      'Mash bananas, then mix with oats, eggs and baking powder.',
      'Cook small rounds on a lightly oiled pan, 2 minutes per side.',
    ],
  ),
  Recipe(
    title: 'Tomato Spinach Omelette',
    emoji: '🍳',
    meal: 'Breakfast',
    minutes: 10,
    tags: ['High Protein'],
    uses: ['tomato', 'spinach'],
    ingredients: [
      '2 eggs',
      'Handful of spinach',
      '1 small tomato',
      'Salt, pepper',
    ],
    steps: [
      'Saute spinach and tomato for 2 minutes.',
      'Pour in beaten eggs and cook until set.',
      'Fold and serve.',
    ],
  ),
  Recipe(
    title: 'Palak Chana',
    emoji: '🍛',
    meal: 'Dinner',
    minutes: 30,
    tags: ['Iron Rich', 'Plant Based'],
    uses: ['spinach', 'tomato'],
    ingredients: [
      '1 bunch spinach',
      '1 cup boiled chickpeas',
      '1 tomato',
      'Onion, garlic, ginger',
      'Cumin, coriander, salt',
    ],
    steps: [
      'Fry onion, garlic and ginger with spices.',
      'Add tomato and cook down.',
      'Add chickpeas and blanched, chopped spinach.',
      'Simmer 8 minutes and serve with roti.',
    ],
  ),
  Recipe(
    title: 'Kinnow Carrot Juice',
    emoji: '🧃',
    meal: 'Snack',
    minutes: 8,
    tags: ['Vitamin C', 'Winter'],
    uses: ['kinnow', 'carrot'],
    ingredients: ['4 kinnow', '2 carrots', 'Pinch of black salt'],
    steps: [
      'Juice the kinnow and carrots.',
      'Add black salt, stir and serve over ice.',
    ],
  ),
  Recipe(
    title: 'Guava Chaat',
    emoji: '🍐',
    meal: 'Snack',
    minutes: 7,
    tags: ['High Fiber', 'Desi'],
    uses: ['guava'],
    ingredients: ['2 guavas', 'Lemon juice', 'Chaat masala', 'Pinch of chilli'],
    steps: [
      'Cut guavas into cubes.',
      'Toss with lemon juice and spices. Serve fresh.',
    ],
  ),
  Recipe(
    title: 'Apple Cinnamon Oats',
    emoji: '🍎',
    meal: 'Breakfast',
    minutes: 12,
    tags: ['Warm', 'High Fiber'],
    uses: ['apple'],
    ingredients: ['1 apple, diced', '1/2 cup oats', '1 cup milk', 'Cinnamon'],
    steps: [
      'Simmer oats, milk and apple for 6 to 8 minutes.',
      'Stir in cinnamon and serve warm.',
    ],
  ),
  Recipe(
    title: 'Gajar Soup',
    emoji: '🥕',
    meal: 'Dinner',
    minutes: 25,
    tags: ['Comfort', 'Winter'],
    uses: ['carrot', 'tomato'],
    ingredients: ['4 carrots', '1 tomato', '1 onion', 'Ginger', 'Black pepper'],
    steps: [
      'Saute onion and ginger, add chopped carrots and tomato.',
      'Cover with water and simmer 15 minutes.',
      'Blend smooth and season.',
    ],
  ),
];

List<Recipe> recipesFor(Produce p) =>
    allRecipes.where((r) => r.uses.contains(p.id)).toList();

/// Set to true after adding photos to assets/images/<produce-id>.jpg.
/// (Left off by default: skips asset lookups and keeps lists smooth.)
const bool kUsePhotos = false;
