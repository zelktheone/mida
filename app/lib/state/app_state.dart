/// App state: loads seed data once, holds the profile, the current week,
/// price overrides and shopping checks. Persists to shared_preferences.
/// No backend, no account — everything lives on the phone.
library;

import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models.dart';
import '../engine/planner.dart';
import '../l10n/strings.dart';

class AppState extends ChangeNotifier {
  bool ready = false;

  Map<String, Ingredient> ingredients = {};
  List<Recipe> recipes = [];
  Map<String, Recipe> recipesById = {};
  Map<String, Map<String, double>> seedPrices = {};
  String pricesCheckedOn = '';

  Profile profile = const Profile();
  Map<String, double> priceOverrides = {};
  WeekPlan? plan;
  Set<String> basketChecks = {}; // ingredient ids ticked in the shop

  Strings get s => Strings(profile.language);
  PriceBook get priceBook => PriceBook(
        ingredients: ingredients,
        seedPrices: seedPrices,
        overrides: priceOverrides,
        store: profile.store,
        checkedOn: pricesCheckedOn,
      );

  Future<void> load() async {
    final ingRaw = await rootBundle.loadString('assets/seed/ingredients.json');
    final ingJson = jsonDecode(ingRaw) as Map<String, dynamic>;
    ingredients = {
      for (final j in (ingJson['ingredients'] as List))
        (j['id'] as String):
            Ingredient.fromJson((j as Map).cast<String, dynamic>())
    };
    final priceRaw = await rootBundle.loadString('assets/seed/prices.json');
    final priceJson = jsonDecode(priceRaw) as Map<String, dynamic>;
    pricesCheckedOn = priceJson['checkedOn'] as String? ?? '';
    seedPrices = (priceJson['prices'] as Map).map((k, v) => MapEntry(
        k as String,
        (v as Map)
            .map((sk, sv) => MapEntry(sk as String, (sv as num).toDouble()))));
    final recRaw = await rootBundle.loadString('assets/seed/recipes.json');
    final recJson = jsonDecode(recRaw) as Map<String, dynamic>;
    recipes = (recJson['recipes'] as List)
        .map((j) => Recipe.fromJson((j as Map).cast<String, dynamic>()))
        .toList();
    recipesById = {for (final r in recipes) r.id: r};

    final prefs = await SharedPreferences.getInstance();
    final profileRaw = prefs.getString('profile');
    if (profileRaw != null) {
      profile = Profile.fromJson(
          (jsonDecode(profileRaw) as Map).cast<String, dynamic>());
    }
    final overridesRaw = prefs.getString('priceOverrides');
    if (overridesRaw != null) {
      priceOverrides = (jsonDecode(overridesRaw) as Map)
          .map((k, v) => MapEntry(k as String, (v as num).toDouble()));
    }
    final planRaw = prefs.getString('plan');
    if (planRaw != null) {
      plan = WeekPlan.fromJson(
          (jsonDecode(planRaw) as Map).cast<String, dynamic>());
    }
    basketChecks =
        (prefs.getStringList('basketChecks') ?? const []).toSet();

    if (profile.onboarded && plan == null) {
      regenerate(seed: 1);
    }
    ready = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile', jsonEncode(profile.toJson()));
    await prefs.setString('priceOverrides', jsonEncode(priceOverrides));
    if (plan != null) {
      await prefs.setString('plan', jsonEncode(plan!.toJson()));
    }
    await prefs.setStringList('basketChecks', basketChecks.toList());
  }

  void setProfile(Profile p, {bool rebuild = false}) {
    profile = p;
    if (rebuild) {
      regenerate(seed: (plan?.seed ?? 0) + 1);
    }
    _persist();
    notifyListeners();
  }

  void regenerate({required int seed}) {
    plan = generatePlan(
      recipes: recipes,
      pb: priceBook,
      profile: profile,
      seed: seed,
    );
    basketChecks = {};
    _persist();
    notifyListeners();
  }

  void newWeek() => regenerate(seed: (plan?.seed ?? 0) + 1);

  /// Swap one meal for the next alternative in the same slot that keeps
  /// the week inside the budget when possible.
  void swapMeal(int day, String slot) {
    final p = plan;
    if (p == null) return;
    final currentId = p.days[day][slot];
    final pool = recipes
        .where((r) =>
            r.slot == slot && !r.tags.any(profile.excludes.contains))
        .toList();
    if (pool.length < 2) return;
    final idx = pool.indexWhere((r) => r.id == currentId);
    // Try alternatives in order, preferring ones that keep us in budget.
    for (var step = 1; step < pool.length; step++) {
      final cand = pool[(idx + step) % pool.length];
      final days = [...p.days];
      days[day] = days[day].withSlot(slot, cand.id);
      final trial = WeekPlan(
        seed: p.seed,
        days: days,
        outSlots: p.outSlots,
        foodCost: 0,
        overBudget: p.overBudget,
      );
      final cost =
          planFoodCost(trial, recipesById, priceBook, profile.people);
      if (cost <= profile.budgetMAD || p.overBudget) {
        plan = WeekPlan(
          seed: p.seed,
          days: days,
          outSlots: p.outSlots,
          foodCost: cost,
          overBudget: p.overBudget,
        );
        _persist();
        notifyListeners();
        return;
      }
    }
  }

  /// Set a specific recipe into a day/slot (used by Suggestions).
  void setMeal(int day, String slot, String recipeId) {
    final p = plan;
    if (p == null) return;
    final days = [...p.days];
    days[day] = days[day].withSlot(slot, recipeId);
    final trial = WeekPlan(
      seed: p.seed,
      days: days,
      outSlots: p.outSlots,
      foodCost: 0,
      overBudget: p.overBudget,
    );
    final cost = planFoodCost(trial, recipesById, priceBook, profile.people);
    plan = WeekPlan(
      seed: p.seed,
      days: days,
      outSlots: p.outSlots,
      foodCost: cost,
      overBudget: cost > profile.budgetMAD,
    );
    _persist();
    notifyListeners();
  }

  void toggleEatingOut(int day, String slot) {
    final p = plan;
    if (p == null) return;
    final key = '$day-$slot';
    final out = {...p.outSlots};
    if (!out.remove(key)) out.add(key);
    plan = WeekPlan(
      seed: p.seed,
      days: p.days,
      outSlots: out,
      foodCost: planFoodCost(
          WeekPlan(
              seed: p.seed,
              days: p.days,
              outSlots: out,
              foodCost: 0,
              overBudget: p.overBudget),
          recipesById,
          priceBook,
          profile.people),
      overBudget: p.overBudget,
    );
    _persist();
    notifyListeners();
  }

  void setPriceOverride(String ingredientId, double? pricePerPack) {
    if (pricePerPack == null) {
      priceOverrides.remove(ingredientId);
    } else {
      priceOverrides[ingredientId] = pricePerPack;
    }
    // The plan's food cost depends on prices; recompute it in place.
    final p = plan;
    if (p != null) {
      plan = WeekPlan(
        seed: p.seed,
        days: p.days,
        outSlots: p.outSlots,
        foodCost:
            planFoodCost(p, recipesById, priceBook, profile.people),
        overBudget: p.overBudget,
      );
    }
    _persist();
    notifyListeners();
  }

  void toggleBasket(String ingredientId) {
    if (!basketChecks.remove(ingredientId)) basketChecks.add(ingredientId);
    _persist();
    notifyListeners();
  }

  List<ShoppingLine> get shoppingLines {
    final p = plan;
    if (p == null) return const [];
    return buildShoppingList(
      plan: p,
      recipesById: recipesById,
      pb: priceBook,
      people: profile.people,
    );
  }

  double get tillTotal =>
      shoppingLines.fold(0.0, (sum, l) => sum + l.lineCost);
}
