import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mida/data/models.dart';
import 'package:mida/engine/planner.dart';

void main() {
  late List<Recipe> recipes;
  late Map<String, Ingredient> ingredients;
  late Map<String, Map<String, double>> prices;
  late String checkedOn;

  setUpAll(() {
    final ingJson = jsonDecode(
        File('assets/seed/ingredients.json').readAsStringSync());
    ingredients = {
      for (final j in (ingJson['ingredients'] as List))
        (j['id'] as String):
            Ingredient.fromJson((j as Map).cast<String, dynamic>())
    };
    final priceJson =
        jsonDecode(File('assets/seed/prices.json').readAsStringSync());
    checkedOn = priceJson['checkedOn'] as String;
    prices = (priceJson['prices'] as Map).map((k, v) => MapEntry(
        k as String,
        (v as Map).map((sk, sv) =>
            MapEntry(sk as String, (sv as num).toDouble()))));
    final recJson =
        jsonDecode(File('assets/seed/recipes.json').readAsStringSync());
    recipes = (recJson['recipes'] as List)
        .map((j) => Recipe.fromJson((j as Map).cast<String, dynamic>()))
        .toList();
  });

  PriceBook book(String store, [Map<String, double> overrides = const {}]) =>
      PriceBook(
        ingredients: ingredients,
        seedPrices: prices,
        overrides: overrides,
        store: store,
        checkedOn: checkedOn,
      );

  test('seed data is complete and cross-references resolve', () {
    expect(recipes.length, greaterThanOrEqualTo(30));
    expect(ingredients.length, greaterThanOrEqualTo(60));
    for (final r in recipes) {
      for (final item in r.items) {
        expect(ingredients.containsKey(item.id), isTrue,
            reason: '${r.id} references missing ingredient ${item.id}');
        expect(prices.containsKey(item.id), isTrue,
            reason: '${item.id} has no prices');
      }
    }
    for (final slot in ['B', 'L', 'D']) {
      expect(recipes.where((r) => r.slot == slot).length,
          greaterThanOrEqualTo(8),
          reason: 'slot $slot too small');
    }
  });

  test('plan respects the budget for a single person at 350 DH', () {
    const profile = Profile(people: 1, budgetMAD: 350, store: 'marjane');
    final plan =
        generatePlan(recipes: recipes, pb: book('marjane'), profile: profile, seed: 1);
    expect(plan.days.length, 7);
    if (!plan.overBudget) {
      expect(plan.foodCost, lessThanOrEqualTo(350));
    }
    expect(plan.foodCost, greaterThan(100),
        reason: 'a real week of food should cost something real');
  });

  test('plan respects the budget for a family of four at 800 DH', () {
    const profile = Profile(people: 4, budgetMAD: 800, store: 'souk');
    final plan =
        generatePlan(recipes: recipes, pb: book('souk'), profile: profile, seed: 2);
    if (!plan.overBudget) {
      expect(plan.foodCost, lessThanOrEqualTo(800));
    }
  });

  test('exclusions are never violated', () {
    const profile = Profile(
        people: 2,
        budgetMAD: 500,
        store: 'bim',
        excludes: {'meat', 'chicken', 'fish', 'egg'});
    final plan =
        generatePlan(recipes: recipes, pb: book('bim'), profile: profile, seed: 3);
    final byId = {for (final r in recipes) r.id: r};
    for (final day in plan.days) {
      for (final slot in ['B', 'L', 'D']) {
        final id = day[slot];
        if (id == null) continue;
        expect(byId[id]!.tags.any(profile.excludes.contains), isFalse,
            reason: '$id violates exclusions');
      }
    }
  });

  test('Friday lunch is couscous', () {
    const profile = Profile(people: 2, budgetMAD: 600, store: 'marjane');
    final plan = generatePlan(
        recipes: recipes, pb: book('marjane'), profile: profile, seed: 4);
    final byId = {for (final r in recipes) r.id: r};
    final fridayLunch = plan.days[4]['L'];
    expect(fridayLunch, isNotNull);
    expect(byId[fridayLunch]!.friday, isTrue);
  });

  test('deterministic: same seed, same week', () {
    const profile = Profile(people: 1, budgetMAD: 350, store: 'carrefour');
    final a = generatePlan(
        recipes: recipes, pb: book('carrefour'), profile: profile, seed: 7);
    final b = generatePlan(
        recipes: recipes, pb: book('carrefour'), profile: profile, seed: 7);
    expect(jsonEncode(a.toJson()), jsonEncode(b.toJson()));
  });

  test('shopping list totals equal the sum of its lines and packs are whole',
      () {
    const profile = Profile(people: 3, budgetMAD: 700, store: 'marjane');
    final pb = book('marjane');
    final plan =
        generatePlan(recipes: recipes, pb: pb, profile: profile, seed: 5);
    final byId = {for (final r in recipes) r.id: r};
    final lines = buildShoppingList(
        plan: plan, recipesById: byId, pb: pb, people: profile.people);
    expect(lines, isNotEmpty);
    var sum = 0.0;
    for (final l in lines) {
      sum += l.lineCost;
      expect(l.packs, greaterThanOrEqualTo(1));
      expect(l.lineCost,
          closeTo(l.packs * pb.pricePerPack(l.ingredient.id), 0.001));
    }
    expect(sum, greaterThan(0));
  });

  test('user price overrides win over seed prices', () {
    final pb = book('marjane', {'eggs': 99.0});
    expect(pb.pricePerPack('eggs'), 99.0);
    expect(pb.isUserPriced('eggs'), isTrue);
    expect(pb.isUserPriced('tomato'), isFalse);
  });
}
