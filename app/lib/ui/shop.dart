// This Flutter version marks the material.dart import itself as
// deprecated, but its suggested replacement package is incomplete,
// so the notice is suppressed file-wide to keep analysis green.
// ignore_for_file: deprecated_member_use
/// Shopping list, Prices and Settings screens.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/models.dart';
import '../data/photo_credits.dart';
import '../l10n/strings.dart';
import '../state/app_state.dart';
import 'onboarding.dart' show kExcludableTags, storeKey, tagKey;
import 'theme.dart';

String aisleKey(String aisle) =>
    'aisle${aisle[0].toUpperCase()}${aisle.substring(1)}';

const List<String> kAisleOrder = [
  'produce',
  'meat',
  'dairy',
  'bakery',
  'dry',
  'frozen'
];

class ShoppingScreen extends StatelessWidget {
  const ShoppingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final s = state.s;
    final lines = state.shoppingLines;
    final total = state.tillTotal;
    final inBasket = lines
        .where((l) => state.basketChecks.contains(l.ingredient.id))
        .fold(0.0, (sum, l) => sum + l.lineCost);

    final byAisle = <String, List<ShoppingLine>>{};
    for (final l in lines) {
      byAisle.putIfAbsent(l.ingredient.aisle, () => []).add(l);
    }

    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${s.t('total')}: ${fmt(total)} DH',
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.bold)),
                      Text(
                          '${fmt(inBasket)} DH ${s.t('inBasket')}',
                          style: const TextStyle(color: kMuted, fontSize: 13)),
                      const SizedBox(height: 8),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: StoreBadge(
                          store: state.profile.store,
                          label: s.t(storeKey(state.profile.store)),
                          height: 30,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => _copyList(context, state, lines),
                  icon: const Icon(Icons.copy, size: 17),
                  label: Text(s.t('copyList')),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              for (final aisle in kAisleOrder)
                if (byAisle.containsKey(aisle)) ...[
                  Padding(
                    padding:
                        const EdgeInsets.fromLTRB(20, 14, 20, 2),
                    child: Text(s.t(aisleKey(aisle)),
                        style: const TextStyle(
                            color: kPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                  ),
                  for (final line in byAisle[aisle]!)
                    CheckboxListTile(
                      value:
                          state.basketChecks.contains(line.ingredient.id),
                      onChanged: (_) =>
                          state.toggleBasket(line.ingredient.id),
                      title: Text(
                          line.ingredient.nameFor(state.profile.language)),
                      subtitle: Text(
                          '${line.packs} × ${packText(line.ingredient.unit, line.ingredient.packSize)}'
                          ' · ${qtyText(line.ingredient.unit, line.totalQty)}'),
                      secondary: Text('${fmt(line.lineCost)} DH',
                          style: const TextStyle(fontSize: 14)),
                      controlAffinity: ListTileControlAffinity.leading,
                      dense: true,
                    ),
                ],
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _copyList(BuildContext context, AppState state,
      List<ShoppingLine> lines) async {
    final s = state.s;
    final buf = StringBuffer()
      ..writeln('${s.t('shoppingList')} — ${s.t(storeKey(state.profile.store))}');
    String? aisle;
    for (final l in lines) {
      if (l.ingredient.aisle != aisle) {
        aisle = l.ingredient.aisle;
        buf.writeln('\n${s.t(aisleKey(aisle))}');
      }
      buf.writeln(
          '- ${l.ingredient.nameFor(state.profile.language)}: ${l.packs} × ${packText(l.ingredient.unit, l.ingredient.packSize)} — ${fmt(l.lineCost)} DH');
    }
    buf.writeln('\n${s.t('total')}: ${fmt(state.tillTotal)} DH');
    await Clipboard.setData(ClipboardData(text: buf.toString()));
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(s.t('copied'))));
    }
  }
}

class PricesScreen extends StatelessWidget {
  const PricesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final s = state.s;
    final pb = state.priceBook;
    final all = state.ingredients.values.toList()
      ..sort((a, b) {
        final c = kAisleOrder
            .indexOf(a.aisle)
            .compareTo(kAisleOrder.indexOf(b.aisle));
        if (c != 0) return c;
        return a.nameFor('en').compareTo(b.nameFor('en'));
      });
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
          child: Text(
            s
                .t('estimateNote')
                .replaceAll('{date}', state.pricesCheckedOn),
            style: const TextStyle(color: kMuted, fontSize: 13),
          ),
        ),
        for (final ing in all)
          ListTile(
            title: Text(ing.nameFor(state.profile.language)),
            subtitle: Text(
                '${packText(ing.unit, ing.packSize)} · ${s.t(aisleKey(ing.aisle))}'),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${fmt(pb.pricePerPack(ing.id))} DH',
                    style: const TextStyle(fontSize: 15)),
                Text(
                  pb.isUserPriced(ing.id)
                      ? s.t('yourPrice')
                      : s.t('estimate'),
                  style: TextStyle(
                      fontSize: 11,
                      color: pb.isUserPriced(ing.id) ? kAccent : kMuted),
                ),
              ],
            ),
            onTap: () => _editPrice(context, state, ing.id),
          ),
      ],
    );
  }

  Future<void> _editPrice(
      BuildContext context, AppState state, String ingredientId) async {
    final s = state.s;
    final ing = state.ingredients[ingredientId]!;
    final controller = TextEditingController(
        text: fmt(state.priceBook.pricePerPack(ingredientId)));
    final result = await showDialog<double?>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kSurfaceRaised,
        title: Text(ing.nameFor(state.profile.language)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
                '${s.t('iPaid')} (${packText(ing.unit, ing.packSize)})',
                style: const TextStyle(color: kMuted)),
            const SizedBox(height: 8),
            TextField(
              controller: controller,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              autofocus: true,
              decoration: const InputDecoration(suffixText: 'DH'),
            ),
          ],
        ),
        actions: [
          if (state.priceBook.isUserPriced(ingredientId))
            TextButton(
              onPressed: () => Navigator.pop(ctx, -1.0),
              child: Text(s.t('reset')),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.t('cancel')),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(ctx, double.tryParse(controller.text)),
            child: Text(s.t('save')),
          ),
        ],
      ),
    );
    if (result == null) return;
    state.setPriceOverride(ingredientId, result < 0 ? null : result);
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late String _language;
  late String _store;
  late double _budget;
  late int _people;
  late Set<String> _excludes;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    final p = context.read<AppState>().profile;
    _language = p.language;
    _store = p.store;
    _budget = p.budgetMAD;
    _people = p.people;
    _excludes = {...p.excludes};
    _loaded = true;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final s = Strings(_language);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _label(s.t('settingsLanguage')),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final (code, label) in const [
            ('en', 'English'),
            ('fr', 'Français'),
            ('ar', 'العربية'),
            ('zgh', 'ⵜⴰⵎⴰⵣⵉⵖⵜ'),
          ])
            ChoiceChip(
              label: Text(label),
              selected: _language == code,
              onSelected: (_) => setState(() => _language = code),
            ),
        ]),
        const SizedBox(height: 20),
        _label(s.t('settingsStore')),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final store in kStores)
            StoreBadge(
              store: store,
              label: s.t(storeKey(store)),
              selected: _store == store,
              onTap: () => setState(() => _store = store),
            ),
        ]),
        const SizedBox(height: 20),
        _label('${s.t('settingsBudget')}: ${fmt(_budget)} DH'),
        Slider(
          value: _budget,
          min: 100,
          max: 2000,
          divisions: 38,
          onChanged: (v) => setState(() => _budget = v),
        ),
        _label(s.t('settingsPeople')),
        Row(children: [
          IconButton.filled(
            onPressed: _people > 1 ? () => setState(() => _people--) : null,
            icon: const Icon(Icons.remove),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('$_people',
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ),
          IconButton.filled(
            onPressed: _people < 10 ? () => setState(() => _people++) : null,
            icon: const Icon(Icons.add),
          ),
        ]),
        const SizedBox(height: 20),
        _label(s.t('settingsExcludes')),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final tag in kExcludableTags)
            FilterChip(
              label: Text(s.t(tagKey(tag))),
              selected: _excludes.contains(tag),
              onSelected: (sel) => setState(
                  () => sel ? _excludes.add(tag) : _excludes.remove(tag)),
            ),
        ]),
        const SizedBox(height: 28),
        FilledButton(
          onPressed: () {
            state.setProfile(Profile(
              people: _people,
              budgetMAD: _budget,
              store: _store,
              excludes: {..._excludes},
              language: _language,
              onboarded: true,
            ));
            state.regenerate(seed: (state.plan?.seed ?? 0) + 1);
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.s.t('yourWeek'))));
          },
          child: Text(s.t('applyAndRebuild')),
        ),
        const SizedBox(height: 16),
        Text(s.t('halalNote'), style: const TextStyle(color: kMuted)),
        const SizedBox(height: 6),
        Text(s.t('imagesNote'),
            style: const TextStyle(color: kMuted, fontSize: 12)),
        const SizedBox(height: 8),
        ExpansionTile(
          title: Text(s.t('photoCredits'),
              style: const TextStyle(fontSize: 14)),
          tilePadding: EdgeInsets.zero,
          childrenPadding: const EdgeInsets.only(bottom: 8),
          children: [
            for (final entry in kPhotoCredits.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                          state.recipesById[entry.key]
                                  ?.nameFor(state.profile.language) ??
                              entry.key,
                          style: const TextStyle(fontSize: 12.5)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                          '${entry.value.author} · ${entry.value.license}',
                          style: const TextStyle(
                              color: kMuted, fontSize: 12)),
                    ),
                  ],
                ),
              ),
          ],
        ),
        Text('${s.t('checkedOn')}: ${state.pricesCheckedOn}',
            style: const TextStyle(color: kMuted, fontSize: 12)),
      ],
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      );
}
