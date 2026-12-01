/// Mida data models. Plain Dart, no codegen, JSON in / JSON out.
library;

class Ingredient {
  final String id;
  final Map<String, String> name; // en, fr, ar
  final String unit; // g | ml | pc
  final double packSize; // in unit
  final String aisle; // produce | meat | dairy | dry | bakery | frozen
  const Ingredient({
    required this.id,
    required this.name,
    required this.unit,
    required this.packSize,
    required this.aisle,
  });
  factory Ingredient.fromJson(Map<String, dynamic> j) => Ingredient(
        id: j['id'] as String,
        name: (j['name'] as Map).cast<String, String>(),
        unit: j['unit'] as String,
        packSize: (j['packSize'] as num).toDouble(),
        aisle: j['aisle'] as String,
      );
  String nameFor(String lang) => name[lang] ?? name['en'] ?? id;
}

class RecipeItem {
  final String id; // ingredient id
  final double qty; // in ingredient unit, for the whole recipe at base servings
  const RecipeItem({required this.id, required this.qty});
  factory RecipeItem.fromJson(Map<String, dynamic> j) => RecipeItem(
        id: j['id'] as String,
        qty: (j['qty'] as num).toDouble(),
      );
}

class Recipe {
  final String id;
  final Map<String, String> name;
  final String slot; // B | L | D
  final int servings;
  final int minutes;
  final List<String> tags;
  final List<RecipeItem> items;
  final Map<String, List<String>> steps;
  final bool friday;
  const Recipe({
    required this.id,
    required this.name,
    required this.slot,
    required this.servings,
    required this.minutes,
    required this.tags,
    required this.items,
    required this.steps,
    this.friday = false,
  });
  factory Recipe.fromJson(Map<String, dynamic> j) => Recipe(
        id: j['id'] as String,
        name: (j['name'] as Map).cast<String, String>(),
        slot: j['slot'] as String,
        servings: j['servings'] as int,
        minutes: j['minutes'] as int,
        tags: (j['tags'] as List).cast<String>(),
        items: (j['items'] as List)
            .map((e) => RecipeItem.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        steps: (j['steps'] as Map).map(
          (k, v) => MapEntry(k as String, (v as List).cast<String>()),
        ),
        friday: j['friday'] == true,
      );
  String nameFor(String lang) => name[lang] ?? name['en'] ?? id;
  List<String> stepsFor(String lang) => steps[lang] ?? steps['en'] ?? const [];
}

/// Stores the app knows. `souk` is a price level, not a chain.
const List<String> kStores = ['marjane', 'carrefour', 'bim', 'souk'];

class Profile {
  final int people;
  final double budgetMAD;
  final String store;
  final Set<String> excludes; // recipe tags to exclude
  final String language; // en | fr | ar | zgh
  final bool onboarded;
  const Profile({
    this.people = 1,
    this.budgetMAD = 350,
    this.store = 'marjane',
    this.excludes = const {},
    this.language = 'en',
    this.onboarded = false,
  });
  Profile copyWith({
    int? people,
    double? budgetMAD,
    String? store,
    Set<String>? excludes,
    String? language,
    bool? onboarded,
  }) =>
      Profile(
        people: people ?? this.people,
        budgetMAD: budgetMAD ?? this.budgetMAD,
        store: store ?? this.store,
        excludes: excludes ?? this.excludes,
        language: language ?? this.language,
        onboarded: onboarded ?? this.onboarded,
      );
  Map<String, dynamic> toJson() => {
        'people': people,
        'budgetMAD': budgetMAD,
        'store': store,
        'excludes': excludes.toList(),
        'language': language,
        'onboarded': onboarded,
      };
  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
        people: j['people'] as int? ?? 1,
        budgetMAD: (j['budgetMAD'] as num?)?.toDouble() ?? 350,
        store: j['store'] as String? ?? 'marjane',
        excludes: ((j['excludes'] as List?) ?? const []).cast<String>().toSet(),
        language: j['language'] as String? ?? 'en',
        onboarded: j['onboarded'] as bool? ?? false,
      );
}

class DayPlan {
  final String? breakfast;
  final String? lunch;
  final String? dinner;
  const DayPlan({this.breakfast, this.lunch, this.dinner});
  String? operator [](String slot) =>
      slot == 'B' ? breakfast : (slot == 'L' ? lunch : dinner);
  DayPlan withSlot(String slot, String? recipeId) => DayPlan(
        breakfast: slot == 'B' ? recipeId : breakfast,
        lunch: slot == 'L' ? recipeId : lunch,
        dinner: slot == 'D' ? recipeId : dinner,
      );
  Map<String, dynamic> toJson() =>
      {'B': breakfast, 'L': lunch, 'D': dinner};
  factory DayPlan.fromJson(Map<String, dynamic> j) => DayPlan(
        breakfast: j['B'] as String?,
        lunch: j['L'] as String?,
        dinner: j['D'] as String?,
      );
}

class WeekPlan {
  final int seed;
  final List<DayPlan> days; // 7, Monday first; index 4 is Friday
  final Set<String> outSlots; // "dayIndex-slot", e.g. "2-D" = eating out
  final double foodCost; // what the week eats, MAD
  final bool overBudget; // even the cheapest valid week exceeded the budget
  const WeekPlan({
    required this.seed,
    required this.days,
    required this.outSlots,
    required this.foodCost,
    required this.overBudget,
  });
  Map<String, dynamic> toJson() => {
        'seed': seed,
        'days': days.map((d) => d.toJson()).toList(),
        'outSlots': outSlots.toList(),
        'foodCost': foodCost,
        'overBudget': overBudget,
      };
  factory WeekPlan.fromJson(Map<String, dynamic> j) => WeekPlan(
        seed: j['seed'] as int? ?? 0,
        days: ((j['days'] as List?) ?? const [])
            .map((e) => DayPlan.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        outSlots: ((j['outSlots'] as List?) ?? const []).cast<String>().toSet(),
        foodCost: (j['foodCost'] as num?)?.toDouble() ?? 0,
        overBudget: j['overBudget'] as bool? ?? false,
      );
}

class ShoppingLine {
  final Ingredient ingredient;
  final double totalQty; // in ingredient unit, for the whole week
  final int packs;
  final double lineCost; // packs * price per pack
  final bool userPriced;
  const ShoppingLine({
    required this.ingredient,
    required this.totalQty,
    required this.packs,
    required this.lineCost,
    required this.userPriced,
  });
}
