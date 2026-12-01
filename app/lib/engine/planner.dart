/// The budget engine. Pure Dart, deterministic: same inputs + same seed
/// produce the same week. See docs/03-architecture.md §4.
library;

import 'dart:math';

import '../data/models.dart';

/// Resolves ingredient prices for one store, with user overrides on top.
/// A price is always per pack; per-unit is derived.
class PriceBook {
  final Map<String, Ingredient> ingredients;
  final Map<String, Map<String, double>> seedPrices; // id -> store -> MAD/pack
  final Map<String, double> overrides; // id -> MAD/pack (the user's real prices)
  final String store;
  final String checkedOn;
  const PriceBook({
    required this.ingredients,
    required this.seedPrices,
    required this.overrides,
    required this.store,
    required this.checkedOn,
  });

  PriceBook withStore(String s) => PriceBook(
        ingredients: ingredients,
        seedPrices: seedPrices,
        overrides: overrides,
        store: s,
        checkedOn: checkedOn,
      );

  bool isUserPriced(String ingredientId) => overrides.containsKey(ingredientId);

  double pricePerPack(String ingredientId) {
    final o = overrides[ingredientId];
    if (o != null) return o;
    final byStore = seedPrices[ingredientId];
    if (byStore == null) return 0;
    return byStore[store] ?? byStore['marjane'] ?? byStore.values.first;
  }

  double pricePerUnit(String ingredientId) {
    final ing = ingredients[ingredientId];
    if (ing == null) return 0;
    return pricePerPack(ingredientId) / ing.packSize;
  }
}

/// What one cooking of [r] costs in food terms (fractional packs), scaled
/// to [people] eaters.
double recipeFoodCost(Recipe r, PriceBook pb, int people) {
  var total = 0.0;
  for (final item in r.items) {
    total += item.qty * pb.pricePerUnit(item.id);
  }
  return total / r.servings * people;
}

const List<String> _slots = ['B', 'L', 'D'];

WeekPlan generatePlan({
  required List<Recipe> recipes,
  required PriceBook pb,
  required Profile profile,
  required int seed,
}) {
  final rng = Random(seed);

  List<Recipe> pool(String slot) {
    final p = recipes
        .where((r) =>
            r.slot == slot && !r.tags.any(profile.excludes.contains))
        .toList();
    p.sort((a, b) => recipeFoodCost(a, pb, profile.people)
        .compareTo(recipeFoodCost(b, pb, profile.people)));
    return p;
  }

  final pools = {for (final s in _slots) s: pool(s)};
  final costs = {
    for (final r in recipes) r.id: recipeFoodCost(r, pb, profile.people)
  };

  int capFor(String slot) => slot == 'B' ? 3 : 2;
  final useCount = <String, int>{};
  bool underCap(Recipe r) => (useCount[r.id] ?? 0) < capFor(r.slot);

  Recipe? cheapest(String slot, {bool Function(Recipe)? also}) {
    for (final r in pools[slot]!) {
      if (underCap(r) && (also == null || also(r))) return r;
    }
    // Cap exhausted: allow the cheapest anyway rather than leaving a hole.
    return pools[slot]!.isEmpty ? null : pools[slot]!.first;
  }

  final days = List<DayPlan>.generate(7, (_) => const DayPlan());

  // 1) Rhythm first: Friday lunch is couscous when the pool allows it.
  final fridayPool = pools['L']!.where((r) => r.friday).toList();
  if (fridayPool.isNotEmpty) {
    final f = fridayPool.first;
    days[4] = days[4].withSlot('L', f.id);
    useCount[f.id] = 1;
  }

  // 2) Fill every remaining slot with the cheapest valid recipe.
  for (var d = 0; d < 7; d++) {
    for (final slot in _slots) {
      if (days[d][slot] != null) continue;
      final pick = cheapest(slot);
      if (pick == null) continue;
      days[d] = days[d].withSlot(slot, pick.id);
      useCount[pick.id] = (useCount[pick.id] ?? 0) + 1;
    }
  }

  double weekCost() {
    var t = 0.0;
    for (final day in days) {
      for (final slot in _slots) {
        final id = day[slot];
        if (id != null) t += costs[id] ?? 0;
      }
    }
    return t;
  }

  var total = weekCost();
  final overBudget = total > profile.budgetMAD;

  // 3) Spend the leftover: swap in pricier meals while the week stays
  //    inside the budget, preferring recipes not already in the week
  //    (variety per dirham), in a seeded order so weeks differ per seed.
  if (!overBudget) {
    final order = [for (var d = 0; d < 7; d++) d]..shuffle(rng);
    var improved = true;
    var guard = 0;
    while (improved && total < profile.budgetMAD * 0.97 && guard++ < 60) {
      improved = false;
      for (final d in order) {
        for (final slot in _slots) {
          // Friday couscous is identity, not a slot to upgrade away from.
          if (d == 4 && slot == 'L' && fridayPool.isNotEmpty) continue;
          final currentId = days[d][slot];
          if (currentId == null) continue;
          // Candidates pricier than current, cheapest first among the
          // not-yet-used, so variety grows before repetition does.
          final candidates = pools[slot]!
              .where((r) =>
                  r.id != currentId &&
                  (costs[r.id] ?? 0) > (costs[currentId] ?? 0))
              .toList()
            ..sort((a, b) {
              final au = useCount[a.id] ?? 0;
              final bu = useCount[b.id] ?? 0;
              if (au != bu) return au.compareTo(bu);
              return (costs[a.id] ?? 0).compareTo(costs[b.id] ?? 0);
            });
          for (final cand in candidates) {
            final delta = (costs[cand.id] ?? 0) - (costs[currentId] ?? 0);
            if (total + delta > profile.budgetMAD) continue;
            if ((useCount[cand.id] ?? 0) >= capFor(slot) &&
                cand.id != currentId) {
              continue;
            }
            days[d] = days[d].withSlot(slot, cand.id);
            useCount[currentId] = (useCount[currentId] ?? 1) - 1;
            useCount[cand.id] = (useCount[cand.id] ?? 0) + 1;
            total += delta;
            improved = true;
            break;
          }
          if (total >= profile.budgetMAD * 0.97) break;
        }
        if (total >= profile.budgetMAD * 0.97) break;
      }
    }
  }

  return WeekPlan(
    seed: seed,
    days: days,
    outSlots: const {},
    foodCost: total,
    overBudget: overBudget,
  );
}

/// Recompute the food cost of an existing plan (after swaps / eating out).
double planFoodCost(WeekPlan plan, Map<String, Recipe> byId, PriceBook pb,
    int people) {
  var t = 0.0;
  for (var d = 0; d < plan.days.length; d++) {
    for (final slot in _slots) {
      if (plan.outSlots.contains('$d-$slot')) continue;
      final id = plan.days[d][slot];
      final r = id == null ? null : byId[id];
      if (r != null) t += recipeFoodCost(r, pb, people);
    }
  }
  return t;
}

/// Merge the whole week into one shopping list, rounded up to whole packs,
/// grouped later by aisle. Eating-out slots are excluded.
List<ShoppingLine> buildShoppingList({
  required WeekPlan plan,
  required Map<String, Recipe> recipesById,
  required PriceBook pb,
  required int people,
}) {
  final qty = <String, double>{};
  for (var d = 0; d < plan.days.length; d++) {
    for (final slot in _slots) {
      if (plan.outSlots.contains('$d-$slot')) continue;
      final id = plan.days[d][slot];
      final r = id == null ? null : recipesById[id];
      if (r == null) continue;
      final scale = people / r.servings;
      for (final item in r.items) {
        qty[item.id] = (qty[item.id] ?? 0) + item.qty * scale;
      }
    }
  }
  final lines = <ShoppingLine>[];
  qty.forEach((ingredientId, totalQty) {
    final ing = pb.ingredients[ingredientId];
    if (ing == null) return;
    final packs = max(1, (totalQty / ing.packSize - 1e-9).ceil());
    lines.add(ShoppingLine(
      ingredient: ing,
      totalQty: totalQty,
      packs: packs,
      lineCost: packs * pb.pricePerPack(ingredientId),
      userPriced: pb.isUserPriced(ingredientId),
    ));
  });
  lines.sort((a, b) {
    final aisleCmp = a.ingredient.aisle.compareTo(b.ingredient.aisle);
    if (aisleCmp != 0) return aisleCmp;
    return a.ingredient.nameFor('en').compareTo(b.ingredient.nameFor('en'));
  });
  return lines;
}
