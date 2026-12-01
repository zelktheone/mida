// This Flutter version marks the material.dart import itself as
// deprecated, but its suggested replacement package is incomplete,
// so the notice is suppressed file-wide to keep analysis green.
// ignore_for_file: deprecated_member_use
/// Onboarding: five short steps, all skippable, no account, no card.
/// Under two minutes to a first week. See docs/02-design-study.md §3.1.
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models.dart';
import '../l10n/strings.dart';
import '../state/app_state.dart';
import 'theme.dart';

const List<String> kExcludableTags = [
  'egg',
  'dairy',
  'gluten',
  'fish',
  'meat',
  'chicken'
];

String tagKey(String tag) =>
    'tag${tag[0].toUpperCase()}${tag.substring(1)}';

String storeKey(String store) =>
    'store${store[0].toUpperCase()}${store.substring(1)}';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;
  String _language = 'en';
  int _people = 1;
  double _budget = 350;
  String _store = 'marjane';
  final Set<String> _excludes = {};

  Strings get s => Strings(_language);

  void _next() {
    if (_page < 4) {
      _controller.nextPage(
          duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    }
  }

  void _finish() {
    final state = context.read<AppState>();
    state.setProfile(Profile(
      people: _people,
      budgetMAD: _budget,
      store: _store,
      excludes: {..._excludes},
      language: _language,
      onboarded: true,
    ));
    state.regenerate(seed: 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Directionality(
          textDirection: _language == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          child: Column(
            children: [
              Stack(
                children: [
                  const FoodImage(
                      recipeId: 'couscous_friday',
                      width: double.infinity,
                      height: 168,
                      radius: 0),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.30),
                            Colors.transparent,
                            kBg.withValues(alpha: 0.94),
                          ],
                          stops: const [0, 0.5, 1],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 24,
                    right: 24,
                    bottom: 12,
                    child: Row(
                      children: [
                        const MidaMark(size: 40),
                        const SizedBox(width: 10),
                        Text(s.t('appName'),
                            style: const TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                color: Colors.white)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(s.t('tagline'),
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 13.5)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: (p) => setState(() => _page = p),
                  children: [
                    _step(
                      title: s.t('chooseLanguage'),
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (final (code, label) in const [
                            ('en', 'English'),
                            ('fr', 'Français'),
                            ('ar', 'العربية'),
                            ('zgh', 'ⵜⴰⵎⴰⵣⵉⵖⵜ'),
                          ])
                            ChoiceChip(
                              label: Text(label),
                              selected: _language == code,
                              onSelected: (_) =>
                                  setState(() => _language = code),
                            ),
                        ],
                      ),
                    ),
                    _step(
                      title: s.t('whoEats'),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton.filled(
                            onPressed: _people > 1
                                ? () => setState(() => _people--)
                                : null,
                            icon: const Icon(Icons.remove),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Text('$_people',
                                style: const TextStyle(
                                    fontSize: 44, fontWeight: FontWeight.bold)),
                          ),
                          IconButton.filled(
                            onPressed: _people < 10
                                ? () => setState(() => _people++)
                                : null,
                            icon: const Icon(Icons.add),
                          ),
                          const SizedBox(width: 8),
                          Text(_people == 1 ? s.t('person') : s.t('people')),
                        ],
                      ),
                    ),
                    _step(
                      title: s.t('weeklyBudget'),
                      child: Column(
                        children: [
                          Text('${fmt(_budget)} DH',
                              style: const TextStyle(
                                  fontSize: 40,
                                  fontWeight: FontWeight.bold,
                                  color: kPrimary)),
                          Slider(
                            value: _budget,
                            min: 100,
                            max: 2000,
                            divisions: 38,
                            onChanged: (v) => setState(() => _budget = v),
                          ),
                          const Text('100 DH — 2 000 DH',
                              style: TextStyle(color: kMuted)),
                        ],
                      ),
                    ),
                    _step(
                      title: s.t('whereShop'),
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (final store in kStores)
                            StoreBadge(
                              store: store,
                              label: s.t(storeKey(store)),
                              selected: _store == store,
                              onTap: () => setState(() => _store = store),
                            ),
                        ],
                      ),
                    ),
                    _step(
                      title: s.t('neverInFood'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              for (final tag in kExcludableTags)
                                FilterChip(
                                  label: Text(s.t(tagKey(tag))),
                                  selected: _excludes.contains(tag),
                                  onSelected: (sel) => setState(() => sel
                                      ? _excludes.add(tag)
                                      : _excludes.remove(tag)),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(s.t('halalNote'),
                              style: const TextStyle(color: kMuted)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    if (_page > 0)
                      TextButton(
                        onPressed: () => _controller.previousPage(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOut),
                        child: Text(s.t('back')),
                      ),
                    const Spacer(),
                    if (_page < 4)
                      FilledButton(
                        onPressed: _next,
                        child: Text(s.t('continueBtn')),
                      )
                    else
                      FilledButton(
                        onPressed: _finish,
                        child: Text(s.t('buildMyWeek')),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _step({required String title, required Widget child}) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
          const SizedBox(height: 24),
          child,
        ],
      ),
    );
  }
}
