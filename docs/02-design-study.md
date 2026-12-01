# Mida — Design Study
*Who it is for, how it flows, how it looks and speaks.*
Prepared 2026-12-01. Companion to 01-research-study.md and 03-architecture.md.

---

## 1. People first

**Persona A — "Yassine, 24, Agadir" (the launch user).** Works or looks for work,
cooks for himself in a small kitchen, budget 250–400 DH/week for food. Shops Marjane
Market for packaged goods, BIM for basics, the souk for vegetables. Phone is a
mid-range Android. Kills apps that ask for an account before showing anything.

**Persona B — "Salma, 34, Casablanca".** Feeds four, plans the week on Sunday, hates
deciding "what do we eat" daily. Budget 700–900 DH/week. Wants one shopping trip,
a list sorted the way the store is laid out, and no surprises at the till.

**Persona C — "Omar, 41, Marrakech".** Diabetic father, watches carbs; wants the plan
to respect a medical constraint without becoming a medical app.

Design for A first: if it works one-handed, offline, in a souk with bad signal, it
works for everyone.

## 2. Design principles

1. **Budget is the headline.** Every screen answers "how much does this cost me?"
   before "what is it?".
2. **No account, no paywall, no waiting.** First plan within two minutes of install.
3. **Honest numbers.** A price is an estimate and says so, with its date. A total is
   a range when the inputs are ranges, never false precision.
4. **One thumb, one trip.** The shopping list is the most-used screen: big targets,
   aisle order, check-off that survives a locked phone and a dead connection.
5. **Moroccan before generic.** Friday couscous, souk prices, Darija words where they
   are the real words (with French/English beside them), mint tea is a food group.

## 3. Core flows

### 3.1 Onboarding (target: under 2 minutes, 5 screens, all skippable)
1. Language: English / Français / العربية / ⵜⴰⵎⴰⵣⵉⵖⵜ
2. Who eats: just me / + stepper for adults and children
3. Weekly budget: slider in DH (100–2,000), with a plain-language anchor
   ("about what a careful week costs for one in Agadir: ~300 DH")
4. Where you shop: Marjane / Carrefour / BIM / Aswak Assalam / Souk (multi-select;
   prices follow the cheapest of your stores per ingredient in v1.1, primary store in v1)
5. Never in my food: eggs, dairy, gluten, fish, spicy... (halal is built in, not a toggle)
→ **Your week is built.** First plan appears immediately. No email. No card.

### 3.2 The Week (home)
- Seven day cards, today expanded. Each day: breakfast, lunch, dinner; each meal
  shows its cost. Week header: **total vs budget**, a single bar, green inside budget.
- Swap any meal (two alternatives, same budget class). Mark "eating out" — the day
  rebalances. Cook-once badges where one batch covers several meals.

### 3.3 Shopping list
- One merged list from the week, grouped by aisle (Produce, Meat & fish, Dairy & eggs,
  Bakery, Dry goods, Frozen, Household-not-in-v1).
- Each line: item, quantity in real pack terms ("2 × 1 kg", "×12 eggs"), estimated
  price, and the price you last paid if you corrected it.
- Check off in-store; running "in basket" total vs list total.
- Share as text (WhatsApp) — because the person shopping is not always the person planning.

### 3.4 Prices (trust screen)
- Every ingredient shows: current estimate, store, "checked <date>", and
  **"I paid…"** — one tap sets your real price. Your prices win over seed prices
  everywhere, forever, on your phone only.

### 3.5 Recipe view
- Photo-free at v1 by design (no fake AI food photos — a simple, honest illustration
  style comes in v1.1). Ingredients in grams with cost per ingredient, steps in plain
  language, time, and "covers N meals" when it is a batch dish.

## 4. Visual system — "Night kitchen"

Warm dark glass: a kitchen at night, amber light over the table. (Matches the house
style ZELK chose for his other products: dark, rich, glassy, layered.)

| Token | Value | Use |
|---|---|---|
| `bg` | #171310 (deep espresso) | app background |
| `surface` | #241D17, 72% + blur | cards, glass panels |
| `surface-raised` | #2E251D | sheets, dialogs |
| `primary` | #F2A93B (saffron amber) | actions, budget bar fill |
| `accent` | #37BFA0 (mint) | under-budget, success, tea |
| `danger` | #E4572E (harissa) | over-budget, warnings |
| `text` | #F5EDE3 (warm white) | primary text |
| `text-muted` | #B8A893 | secondary text |
| `radius` | 18 dp cards, 14 dp chips | — |
| `type` | System sans (Roboto / SF) + Noto Naskh Arabic & Noto Sans Tifinagh fallbacks | no webfonts, offline-safe |

Budget bar states: mint under 90% of budget → amber 90–100% → harissa over.
Light theme: designed later from the same tokens (v1.1); dark ships first.

## 5. Language & tone

- English is the default and the source language. French and Arabic ship in v1;
  Tamazight (Tifinagh) ships in v1 for navigation and core screens, recipe names
  follow in v1.1. Arabic is full RTL, layout mirrored, numbers stay Western digits
  for prices (that is how prices are written in Moroccan stores).
- Tone: plain, warm, zero marketing voice. "Your week: 342 DH of 350 DH" beats
  "Great job staying on track, superstar!".
- Darija flavour words are allowed where they are the real name of the thing
  (msemen, baghrir, harira, lben) — with the French/English name beside them once.

## 6. Accessibility & constraints

- Min touch target 48 dp; list usable one-handed; works fully offline after install;
  APK size target < 40 MB; Android 8+ (covers the phones people actually have);
  no analytics SDKs in v1 — nothing to consent to, nothing to leak.

## 7. What v1 deliberately does not have

Accounts, cloud sync, delivery buttons, social sharing inside the app, AI recipe
generation, fridge photo scan (v2 candidate), push notifications. Each is a sentence
in the roadmap (03-architecture.md §8), not a missing feature.

## Update 2026-12-01 (ZELK's call, same evening)

ZELK asked for food images, market logos, and a design identity beyond
colour. Shipped in the v1.1 preview the same night:
- One generated photo per recipe (35), consistent overhead style on a
  dark rustic table to match Night kitchen; compressed to ~110 KB each.
  Labelled in Settings as illustrative. This supersedes the research
  doc's "no food photos at v1" line, at ZELK's explicit request.
- Real retailer logos (Marjane, Carrefour, BIM) on white chips wherever
  a store is picked or shown; the souk, having no logo, uses Mida's own
  basket mark.
- Signature elements in pure code: the Mida bowl mark (app bar,
  onboarding, image fallbacks) and a zellige eight-pointed-star band
  under headers and the recipe hero.

## Update 2026-12-01, later (ZELK's corrections, v2)

ZELK's feedback on the v1.1 preview, applied the same night:
1. **Real photos, not generated ones.** All 35 AI food photos were
   replaced with real photographs from Wikimedia Commons / Wikipedia /
   Openverse (CC licences). Every photo was visually checked against
   its dish by Nyx (contact-sheet review, four sourcing rounds);
   wrong or off-topic candidates (a wine glass in frame, a city
   square, a branded watermark) were rejected. Credits live in the
   app: Settings -> Photo credits (author + licence per dish), from
   `lib/data/photo_credits.dart`, generated by `tools/gen_credits.py`.
   Two honest compromises: kefta-with-eggs uses a shakshuka pan photo
   (same dish family, eggs in tomato sauce), and zaalouk-with-bread
   shows the zaalouk itself.
2. **The zellige band is gone** (widget and painter deleted).
3. **Whole-app redesign, day-first:** the Week screen now opens on a
   big budget number, a seven-day strip, and the selected day as
   photo cards (lunch is a full-width hero with overlaid name/cost).
   Recipe pages get a full-bleed photo header with the title and
   meta chips overlaid. Onboarding opens with a photo hero.
4. **Suggestions:** a rail under the day view offers dishes not in
   the current week (cheapest first, exclusions respected); tapping
   one opens a day picker that swaps it into that day's matching
   slot via `AppState.setMeal`.
5. **Store logos normalized:** transparent margins trimmed and even
   padding applied to the Marjane / Carrefour / BIM PNGs so all
   three render at a consistent, visible size in the white chips.
