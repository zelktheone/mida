# Mida — ميدة

**Your week of meals, inside your budget — priced for Moroccan stores.**

NeatEat plans a week of meals around your supermarket budget, but it has no
Moroccan stores and no Moroccan prices. Mida is the same idea built for here:
pick your store (Marjane, Carrefour, BIM, or souk prices), set a weekly budget
in dirhams, and get a week of real Moroccan meals plus one shopping list priced
from that store — with Friday couscous on Friday.

- **Local-first.** No account, no backend, no tracking. Everything lives on
  your phone and works offline.
- **Honest prices.** Every price is a dated estimate; tap any price, tell the
  app what you really paid, and your price wins from then on.
- **Halal by construction.** No pork, no alcohol, anywhere in the recipe base.
- **Languages from day one.** English (default), French, Arabic with full RTL,
  and Tamazight in Tifinagh — not as an afterthought.
- **Free core.** The week plan and the priced list are the product, not a
  paywall teaser.

## Status

v1 in testing. Web preview and Android APK are built from this repo by CI.
Google Play and App Store releases come when the project takes its store
accounts (Play: $25 once; Apple: $99/year — see `docs/03-architecture.md`).

## Read the studies first

- [`docs/01-research-study.md`](docs/01-research-study.md) — NeatEat teardown,
  competitors, Moroccan price sources, the gap.
- [`docs/02-design-study.md`](docs/02-design-study.md) — personas, flows,
  screens, the "Night kitchen" design system.
- [`docs/03-architecture.md`](docs/03-architecture.md) — Flutter, the budget
  engine, the price strategy, release costs.

## Build it

```bash
cd app
flutter pub get
flutter test          # engine tests: budget, exclusions, Friday couscous
flutter run           # on a device or emulator
flutter build apk --release
flutter build web
```

The iOS build needs no Mac on your desk: it runs on GitHub Actions macOS
runners (`.github/workflows/build.yml`); signing for the App Store needs an
Apple Developer account.

## Data

Seed data lives in `app/assets/seed/`:

- `ingredients.json` — 72 ingredients, EN/FR/AR names, pack sizes, aisles.
- `prices.json` — per-pack MAD prices for Marjane, Carrefour, BIM and souk
  price levels, with a `checkedOn` date. Seeded from retailer catalogues and
  observed prices (sources in the research study). Estimates, labelled as such.
- `recipes.json` — 35 hand-written Moroccan-first recipes with ingredients in
  grams and steps in EN/FR/AR. No AI-generated recipes.

## License

MIT. The dirham prices and recipes are data contributions — corrections
welcome, with a source.
