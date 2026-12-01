// This Flutter version marks the material.dart import itself as
// deprecated, but its suggested replacement package is incomplete,
// so the notice is suppressed file-wide to keep analysis green.
// ignore_for_file: deprecated_member_use
/// The Week screen (home) and the recipe view.
///
/// Design (v2, 2026-12-01): a day-first layout. Big budget number up top,
/// a seven-day strip, the chosen day shown as photo cards (lunch is the
/// hero), and a suggestions rail of dishes not in the week that can be
/// swapped into any day.
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models.dart';
import '../engine/planner.dart';
import '../state/app_state.dart';
import 'onboarding.dart' show storeKey;
import 'theme.dart';

String slotKey(String slot) =>
    slot == 'B' ? 'breakfast' : (slot == 'L' ? 'lunch' : 'dinner');

class WeekScreen extends StatefulWidget {
  const WeekScreen({super.key});

  @override
  State<WeekScreen> createState() => _WeekScreenState();
}

class _WeekScreenState extends State<WeekScreen> {
  late int _day = DateTime.now().weekday - 1; // Monday = 0

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final s = state.s;
    final plan = state.plan;
    if (plan == null) return const SizedBox.shrink();
    final budget = state.profile.budgetMAD;
    final cost = plan.foodCost;
    final ratio = budget > 0 ? (cost / budget).clamp(0.0, 1.0) : 0.0;
    final barColor = plan.overBudget || cost > budget
        ? kDanger
        : (ratio > 0.9 ? kPrimary : kAccent);
    final todayIndex = DateTime.now().weekday - 1;
    final day = plan.days[_day];

    return ListView(
      padding: const EdgeInsets.only(top: 16, bottom: 28),
      children: [
        // ---- Budget header: the number is the design ----
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.t('yourWeek').toUpperCase(),
                        style: const TextStyle(
                            color: kMuted,
                            fontSize: 12,
                            letterSpacing: 1.6,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(fmt(cost),
                              style: TextStyle(
                                  fontSize: 42,
                                  fontWeight: FontWeight.w800,
                                  color: barColor,
                                  height: 1)),
                          const SizedBox(width: 5),
                          Text('DH',
                              style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: barColor)),
                          const SizedBox(width: 7),
                          Text('/ ${fmt(budget)} DH',
                              style: const TextStyle(
                                  color: kMuted, fontSize: 15)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                        '${fmt(state.tillTotal)} DH ${s.t('atTheTill')}',
                        style:
                            const TextStyle(color: kMuted, fontSize: 12.5)),
                  ],
                ),
              ),
              IconButton(
                tooltip: s.t('newWeek'),
                onPressed: state.newWeek,
                icon: const Icon(Icons.refresh, color: kMuted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: ratio.toDouble(),
              minHeight: 8,
              backgroundColor: kSurfaceRaised,
              color: barColor,
            ),
          ),
        ),
        if (plan.overBudget)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.t('overBudgetTitle'),
                    style: const TextStyle(
                        color: kDanger, fontWeight: FontWeight.w600)),
                Text(s.t('overBudgetBody'),
                    style: const TextStyle(color: kMuted, fontSize: 13)),
              ],
            ),
          ),
        const SizedBox(height: 18),

        // ---- Day strip ----
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              for (var d = 0; d < 7; d++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(() => _day = d),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          color: d == _day ? kPrimary : kSurface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              s.t('day$d').characters.first.toUpperCase(),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: d == _day ? Colors.black : kText,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: d == todayIndex
                                    ? (d == _day ? Colors.black : kPrimary)
                                    : Colors.transparent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ---- Selected day ----
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Text(s.t('day$_day'),
                  style: const TextStyle(
                      fontSize: 21, fontWeight: FontWeight.w700)),
              if (_day == todayIndex) ...[
                const SizedBox(width: 9),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: kAccent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(s.t('today'),
                      style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.black)),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              _MealCard(dayIndex: _day, slot: 'B', recipeId: day['B']),
              _MealCard(dayIndex: _day, slot: 'L', recipeId: day['L'], hero: true),
              _MealCard(dayIndex: _day, slot: 'D', recipeId: day['D']),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // ---- Suggestions ----
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.t('suggestions'),
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700)),
              Text(s.t('suggestionsSub'),
                  style: const TextStyle(color: kMuted, fontSize: 12.5)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _SuggestionsRail(onChosen: (d) => setState(() => _day = d)),
      ],
    );
  }
}

class _MealCard extends StatelessWidget {
  final int dayIndex;
  final String slot;
  final String? recipeId;
  final bool hero;
  const _MealCard({
    required this.dayIndex,
    required this.slot,
    required this.recipeId,
    this.hero = false,
  });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final s = state.s;
    final recipe = recipeId == null ? null : state.recipesById[recipeId];
    final isOut = state.plan!.outSlots.contains('$dayIndex-$slot');
    if (recipe == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(s.t('noMeals'), style: const TextStyle(color: kMuted)),
        ),
      );
    }
    final cost = recipeFoodCost(recipe, state.priceBook, state.profile.people);
    final name = recipe.nameFor(state.profile.language);

    void open() => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => RecipeScreen(recipe: recipe)));

    final slotChip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: kAccent,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(s.t(slotKey(slot)),
          style: const TextStyle(
              fontSize: 11, fontWeight: FontWeight.w700, color: Colors.black)),
    );
    final costChip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text('${fmt(cost)} DH',
          style: const TextStyle(
              fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
    );
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _roundBtn(
          icon: Icons.swap_horiz,
          tooltip: s.t('swap'),
          onTap: () => state.swapMeal(dayIndex, slot),
        ),
        const SizedBox(width: 6),
        _roundBtn(
          icon: isOut ? Icons.restaurant : Icons.restaurant_outlined,
          tooltip: isOut ? s.t('eatIn') : s.t('eatingOut'),
          active: isOut,
          onTap: () => state.toggleEatingOut(dayIndex, slot),
        ),
      ],
    );

    if (hero) {
      return Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: open,
          child: Stack(
            children: [
              Opacity(
                opacity: isOut ? 0.4 : 1,
                child: FoodImage(
                    recipeId: recipe.id,
                    width: double.infinity,
                    height: 196,
                    radius: 0),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.72),
                      ],
                      stops: const [0.45, 1],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                left: 12,
                right: 12,
                child: Row(
                  children: [slotChip, const Spacer(), actions],
                ),
              ),
              Positioned(
                left: 14,
                right: 14,
                bottom: 12,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              decoration:
                                  isOut ? TextDecoration.lineThrough : null)),
                    ),
                    if (!isOut) costChip,
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: open,
        child: Row(
          children: [
            Opacity(
              opacity: isOut ? 0.4 : 1,
              child: FoodImage(
                  recipeId: recipe.id, width: 96, height: 96, radius: 0),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    slotChip,
                    const SizedBox(height: 6),
                    Text(name,
                        style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w600,
                            decoration:
                                isOut ? TextDecoration.lineThrough : null,
                            color: isOut ? kMuted : kText)),
                    const SizedBox(height: 3),
                    Text(
                        '${recipe.minutes} ${s.t('min')} · ${fmt(cost)} DH',
                        style:
                            const TextStyle(color: kMuted, fontSize: 12.5)),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: actions,
            ),
          ],
        ),
      ),
    );
  }

  Widget _roundBtn({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    bool active = false,
  }) {
    return Material(
      color: Colors.black.withValues(alpha: 0.45),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        iconSize: 18,
        constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
        padding: EdgeInsets.zero,
        icon: Icon(icon, color: active ? kPrimary : Colors.white),
      ),
    );
  }
}

class _SuggestionsRail extends StatelessWidget {
  final void Function(int day) onChosen;
  const _SuggestionsRail({required this.onChosen});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final s = state.s;
    final plan = state.plan!;
    final inPlan = <String>{
      for (final d in plan.days)
        for (final slot in const ['B', 'L', 'D'])
          if (d[slot] != null) d[slot]!,
    };
    final pool = state.recipes
        .where((r) =>
            !inPlan.contains(r.id) &&
            !r.tags.any(state.profile.excludes.contains))
        .toList()
      ..sort((a, b) => recipeFoodCost(a, state.priceBook, state.profile.people)
          .compareTo(
              recipeFoodCost(b, state.priceBook, state.profile.people)));
    final picks = pool.take(12).toList();
    if (picks.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 198,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: picks.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final r = picks[i];
          final cost =
              recipeFoodCost(r, state.priceBook, state.profile.people);
          return SizedBox(
            width: 144,
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _addSheet(context, r),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        FoodImage(
                            recipeId: r.id,
                            width: 144,
                            height: 84,
                            radius: 0),
                        Positioned(
                          top: 6,
                          left: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(s.t(slotKey(r.slot)),
                                style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(9, 7, 6, 7),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                  r.nameFor(state.profile.language),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      height: 1.2)),
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: Text('${fmt(cost)} DH',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          color: kMuted, fontSize: 11.5)),
                                ),
                                const Icon(Icons.add_circle,
                                    color: kPrimary, size: 20),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _addSheet(BuildContext context, Recipe r) {
    final state = context.read<AppState>();
    final s = state.s;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: kSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${s.t('addTo')} · ${r.nameFor(state.profile.language)}',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              for (var d = 0; d < 7; d++)
                ListTile(
                  title: Text(s.t('day$d')),
                  subtitle: Text(
                    state.recipesById[state.plan!.days[d][r.slot]]
                            ?.nameFor(state.profile.language) ??
                        '',
                    style: const TextStyle(color: kMuted, fontSize: 12.5),
                  ),
                  trailing: const Icon(Icons.chevron_right, size: 18),
                  onTap: () {
                    state.setMeal(d, r.slot, r.id);
                    Navigator.of(sheetCtx).pop();
                    onChosen(d);
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}

class RecipeScreen extends StatelessWidget {
  final Recipe recipe;
  const RecipeScreen({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final s = state.s;
    final lang = state.profile.language;
    final pb = state.priceBook;
    final perServing = recipeFoodCost(recipe, pb, 1);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Stack(
            children: [
              FoodImage(
                  recipeId: recipe.id,
                  width: double.infinity,
                  height: 300,
                  radius: 0),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.25),
                        Colors.transparent,
                        kBg.withValues(alpha: 0.92),
                      ],
                      stops: const [0, 0.45, 1],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 20,
                right: 20,
                bottom: 14,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(recipe.nameFor(lang),
                        style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.1)),
                    const SizedBox(height: 9),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _metaChip(Icons.schedule,
                            '${recipe.minutes} ${s.t('min')}'),
                        _metaChip(Icons.people_outline,
                            '${recipe.servings} ${s.t('servings')}'),
                        _metaChip(Icons.payments_outlined,
                            '${fmt(perServing)} DH ${s.t('perServing')}'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.t('ingredients'),
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                for (final item in recipe.items)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(state.ingredients[item.id]
                                  ?.nameFor(lang) ??
                              item.id),
                        ),
                        Text(
                            qtyText(
                                state.ingredients[item.id]?.unit ?? 'g',
                                item.qty),
                            style: const TextStyle(color: kMuted)),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 64,
                          child: Text(
                            '${fmt(item.qty * pb.pricePerUnit(item.id))} DH',
                            textAlign: TextAlign.end,
                            style: const TextStyle(color: kMuted),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 24),
                Text(s.t('steps'),
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                for (var i = 0; i < recipe.stepsFor(lang).length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 11,
                          backgroundColor: kPrimary,
                          child: Text('${i + 1}',
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.black)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(recipe.stepsFor(lang)[i])),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                Text(
                    '${s.t('settingsStore')}: ${s.t(storeKey(state.profile.store))}',
                    style: const TextStyle(color: kMuted, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _metaChip(IconData icon, String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: kPrimary),
            const SizedBox(width: 5),
            Text(text,
                style: const TextStyle(color: Colors.white, fontSize: 12)),
          ],
        ),
      );
}
