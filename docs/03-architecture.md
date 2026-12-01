# Mida — Architecture
*How it is built, and why. The short version: Flutter, local-first, no backend,
a deterministic budget engine, and prices that learn.*
Prepared 2026-12-01. Companion to 01-research-study.md and 02-design-study.md.

---

## 1. Stack decision

**Flutter (Dart), one codebase → Android, iOS, and a web test build.**

Why:
- **No Mac required.** Xcode only runs on macOS; ZELK has no Mac and this project is
  built on Linux. Flutter builds Android entirely on Linux. For iOS, the build runs
  on **GitHub Actions macOS runners** (free tier) or Codemagic — the standard free
  route to App Store builds without owning a Mac. Local Xcode is never needed.
- One language, one UI codebase for Play Store + App Store + the web preview testers
  open on any phone.
- Compiles to native ARM; small APK; works offline by default; no runtime fees,
  open source (BSD). Alternatives considered: React Native/Expo (heavier JS runtime,
  EAS build queues), Kotlin Multiplatform (iOS story weaker), PWA only (no real
  store presence, which the project explicitly wants).

**v1 dependency discipline:** Flutter SDK + `shared_preferences` only. No code
generation, no backend SDKs, no analytics. Every added package must argue its way in.

## 2. System shape

```
┌──────────────────────────────────────────────┐
│  Flutter app (Android / iOS / Web)           │
│                                              │
│  UI (screens) ──► Planner engine (pure Dart) │
│       │                  │                   │
│       ▼                  ▼                   │
│  Local store      Seed data (bundled JSON)   │
│  (prefs: profile, recipes.json, prices.json │
│   price overrides, ingredients.json         │
│   plan, checks)                              │
└──────────────────────────────────────────────┘
        No server. No account. No network needed after install.
```

## 3. Data model

```dart
Ingredient { id, name{en,fr,ar,zgh}, unit: g|ml|piece, aisle,
             packSize (in unit), perishable: bool }
StorePrice { ingredientId, store: marjane|carrefour|bim|souk,
             pricePerPack MAD, checkedOn: date, source: catalogue|observed|estimate }
Recipe     { id, name{...}, slot: breakfast|lunch|dinner|soup,
             servings, minutes, batchCovers (meals), fridayCouscous: bool,
             tags: [egg, dairy, gluten, fish, meat, chicken, legume, veg],
             items: [{ingredientId, qty per recipe}], steps{en,fr,ar} }
Profile    { people, adults, children, budgetMAD, stores[], primaryStore,
             excludes: Set<tag>, language }
WeekPlan   { seed, days: [ { breakfast, lunch, dinner: recipeIds,
             eatingOut: bool } ], generatedFor: profileHash }
```

Seed data at v1: **~36 recipes** (Moroccan-first, hand-written), **~70 ingredients**,
**4 store price tables**. Prices seeded from the checked sources in the research
study (Marjane catalogue Nov–Dec 2026, Bringo/Carrefour listings, prixo.ma observed
prices) and stored per pack with `checkedOn` — the UI shows that date. Estimates are
labelled estimates; nothing pretends to be a live price.

## 4. The budget engine (the heart)

Pure Dart, deterministic, fully unit-tested. Same inputs + same seed → same week.

1. **Cost every recipe** at the user's primary store:
   `foodCost = Σ (qtyNeeded / packSize) × pricePerPack` per serving × people.
   Separately, the **till cost** buys whole packs: `ceil(qtyTotal / packSize) × price`.
   The app shows both: what the week *eats* and what the trip *costs*.
2. **Filter** recipes by exclusions and slot.
3. **Lay the rhythm:** Friday lunch = couscous; one batch dish covers 2–3 slots;
   soups land on light evenings; no main repeats more than twice in the week.
4. **Start cheapest-valid**, then **spend the leftover**: repeatedly upgrade the
   slot where swapping in a better meal adds the most variety per dirham, until the
   week's food cost is within 92–100% of budget. If even the cheapest valid week
   exceeds the budget, the engine says so plainly and shows the cheapest week it
   found — it never silently breaks the number.
5. **Shopping list** = merge all recipe items across the week, subtract nothing
   (v1 has no pantry), round up to packs, group by aisle, price at the same store.

Properties the tests pin down: budget respected or honestly reported; exclusions
never violated; Friday rule holds; list total equals the sum of its lines.

## 5. Prices that learn

- Seed price → shown as "estimate, checked <date>".
- User taps "I paid…" on any ingredient → override stored on-device, used by the
  engine and the list from then on, marked "your price".
- Overrides are never uploaded anywhere in v1. (A future opt-in community price
  pool is a v3 conversation, with consent designed first — prixo.ma is the proof
  the behaviour exists in Morocco.)

## 6. Localisation

Hand-rolled string tables in Dart (`en`, `fr`, `ar`, `zgh`) for the app's small,
controlled string set — no codegen, no ARB toolchain friction at v1. Arabic gets a
real RTL layout via `Directionality`; prices always render "142 DH" style with
Western digits, as in Moroccan stores. Recipe content ships in en/fr/ar at v1;
Tifinagh covers navigation and core screens at v1, recipe text follows in v1.1.

## 7. Repo & CI

```
mida/
  docs/            research, design, architecture (this set)
  app/             Flutter project (package: me.zelk.mida)
    lib/  main.dart, data/, engine/, screens/, l10n/
    assets/seed/   recipes.json, ingredients.json, prices.json
    test/          engine tests
  .github/workflows/build.yml
```

GitHub Actions on every push: `flutter analyze`, `flutter test`,
`flutter build apk --release`, `flutter build web`, artifacts attached to the run.
A second workflow (macos-latest) builds the iOS app unsigned for simulator checks;
signed App Store builds wait for the Apple account (§8).

## 8. Release path & costs (named, not hidden)

| Step | Cost | When |
|---|---|---|
| GitHub public repo | free | v1, now |
| Web preview (Cloudflare Pages) | free | v1, now — this is what testers open |
| Android APK via GitHub Releases | free | v1, now |
| Google Play Console | $25 once | when ZELK says go |
| Apple Developer Program | $99/year | when the project can carry it |
| iOS build | free via Actions macOS runners | signing needs the Apple account |

## 9. Roadmap

- **v1 (this build):** onboarding, week planner + engine, priced list, price
  overrides, EN/FR/AR + Tifinagh core, offline, web + APK test builds.
- **v1.1:** light theme, recipe photos (real, shot or licensed — never AI),
  cheapest-of-my-stores pricing, Tamazight recipe text, light-theme tokens.
- **v2:** pantry ("what I already have" subtracts from the list), fridge scan
  (on-device first), Ramadan mode (ftour/s'hour rhythm), catalogue refresh tooling.
- **v3 (only with consent designed first):** opt-in community prices, family sync.

## 10. Non-goals

No backend, no accounts, no ads SDK, no AI-generated recipes, no delivery
integration, no health claims. The app plans food inside a budget; that is the
whole promise, kept well.
