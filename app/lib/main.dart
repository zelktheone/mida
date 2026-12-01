// This Flutter version marks the material.dart import itself as
// deprecated, but its suggested replacement package is incomplete,
// so the notice is suppressed file-wide to keep analysis green.
// ignore_for_file: deprecated_member_use
/// Mida — your week of meals, inside your budget.
/// Local-first meal planner priced for Moroccan stores.
/// See docs/01-research-study.md, 02-design-study.md, 03-architecture.md.
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'state/app_state.dart';
import 'ui/onboarding.dart';
import 'ui/shop.dart';
import 'ui/theme.dart';
import 'ui/week.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState()..load(),
      child: const MidaApp(),
    ),
  );
}

class MidaApp extends StatelessWidget {
  const MidaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final lang = state.profile.language;
    return MaterialApp(
      title: 'Mida',
      debugShowCheckedModeBanner: false,
      theme: midaTheme(),
      // zgh has no Material localisations; keep the framework locale at en
      // and drive direction + strings from our own tables.
      locale: Locale(lang == 'zgh' ? 'en' : lang),
      home: Directionality(
        textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        child: !state.ready
            ? const Scaffold(
                body: Center(child: CircularProgressIndicator()))
            : state.profile.onboarded
                ? const HomeShell()
                : const OnboardingScreen(),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final s = state.s;
    final pages = [
      const WeekScreen(),
      const ShoppingScreen(),
      const PricesScreen(),
      const SettingsScreen(),
    ];
    final titles = [
      s.t('week'),
      s.t('shoppingList'),
      s.t('prices'),
      s.t('settings'),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const MidaMark(size: 24),
            const SizedBox(width: 7),
            const Text('Mida',
                style: TextStyle(
                    color: kPrimary, fontWeight: FontWeight.bold)),
            const SizedBox(width: 10),
            Text(titles[_tab],
                style: const TextStyle(fontSize: 17, color: kMuted)),
          ],
        ),
      ),
      body: pages[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.calendar_view_week), label: s.t('week')),
          NavigationDestination(
              icon: const Icon(Icons.shopping_basket_outlined),
              label: s.t('shoppingList')),
          NavigationDestination(
              icon: const Icon(Icons.sell_outlined), label: s.t('prices')),
          NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              label: s.t('settings')),
        ],
      ),
    );
  }
}
