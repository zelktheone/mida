# Mida — Research Study
*Why this app, what exists, what is missing, and what we build instead.*
Prepared 2026-12-01. All prices in MAD (dirhams). Sources checked live on 2026-12-01 unless dated otherwise.

---

## 1. The reference product: NeatEat (teardown)

NeatEat (Neat Builds / Streamline Merch LLC, launched July 2026, iOS + Android) is a
**budget-first meal planner**:

1. You pick your supermarket and set a weekly food budget.
2. It generates a week of everyday meals that fit the budget.
3. It produces **one priced shopping list**, duplicates merged, priced from the chosen
   store's real prices.
4. Premium extras: fridge scan (photo → meal ideas from what you have), recipe import
   from web/social, cookbooks, allergy and preference filters, meal-prep mode,
   calorie/macro targets (added late 2026).

**Business model:** hard paywall. ~$7.99/week or $9.99/month or $49.99/year; the core
plan itself is a Premium feature. Estimated ~$21k/month revenue within months of launch,
driven by short-form video marketing waves in the US and Latin America.

**Weaknesses (from its own store reviews and comparisons):**
- "Garbage AI slop hidden behind a paywall", recipes "clearly AI generated", AI food
  photos instead of real ones. Trust problem: the plans look confident but are not
  grounded in real cooking.
- Aggressive subscription tactics: complaints about charges around "free trials".
- The priced list only works where it has supermarket price tables: ~15 countries
  (US, Spain, Latin America, Italy...). **Morocco is not covered. No Moroccan store
  (Marjane, Carrefour Maroc, BIM, Aswak Assalam) exists in it.**

## 2. The closest competitors

| App | What it does well | Why it fails for Morocco |
|---|---|---|
| **Mealbird** | Same budget→week→priced-list flow; prices checked by arithmetic; protein/calorie floors per day; honest about estimates | Local price tables in 33 countries, Morocco not one of them; elsewhere it falls back to **US average prices converted to your currency** — numbers that are wrong at a Marjane till. No Arabic. $29.99/yr, no free trial |
| **Savlo** | Grocery list + budget tracker that **learns the prices you actually pay**; offline, no account, FR/EN/ES/AR | No meal planning; you bring the recipes yourself |
| **Samsung Food** | Free meal planner, big recipe base | No Moroccan store prices or delivery; generic |
| **Marjane app / Bringo by Carrefour** | Real Moroccan prices, online ordering | A shop, not a planner: no budget, no week of meals, no list built from recipes |

**The gap is exact:** nobody combines (a) a week of meals built around a budget,
(b) priced from Moroccan stores, (c) in the languages people here use.

## 3. Morocco: the ground truth

- **Stores that matter:** Marjane / Marjane Market (leader, Al Mada group), Carrefour
  and Carrefour Market (LabelVie franchise), Atacadao and Supeco (LabelVie discount),
  BIM (933 small discount shops end of 2025), Aswak Assalam, plus the souk and the
  hanout (corner shop) — for many households the souk is the real "store" for produce
  and meat, and it is cheaper than any supermarket.
- **No public price APIs.** Marjane sells online (app + site, ~6,000 food products) and
  Carrefour sells via Bringo, but neither publishes an API a small app can use.
- **Published price evidence exists and is usable as a seed:**
  - Retailer catalogues (Marjane "Made in Morocco", 26 Nov – 13 Dec 2026): table oil
    5 L = 80.95 DH; UHT milk Jaouda 1 L ≈ 9.66 DH; finot flour 10 kg = 75.95 DH;
    farm chicken 59.90 DH/kg (premium label); beef merguez 79.90 DH/kg;
    clementines 6.95 DH/kg; butter ≈ 83–98 DH/kg.
  - Bringo by Carrefour listings (via world-prices.com, checked Aug 2026): eggs ×30 =
    38 DH (≈1.27 DH/egg); white sugar 10.3 DH/kg; sunflower oil ≈ 18.9 DH/L;
    sliced bread 520 g = 14 DH; butter 200 g = 19.5 DH.
  - Community-observed prices (prixo.ma, Marrakech, Oct 2026): couscous 14.56 DH/kg;
    wheat flour 4.50 DH/kg; cooking oil 19.44 DH/L; olive oil 64.42 DH/L;
    lentils 23.14 DH/kg; bread 1.20 DH/piece; eggs 1.55 DH/piece (souk-level).
- **Cooking reality:** the week turns on a small set of dishes — couscous (Friday),
  tagines, harira and other soups, rfissa, lentils/chickpeas, eggs, msemen and baghrir
  breakfasts, mint tea. A planner stocked with quinoa bowls and kale would be dead on
  arrival. Recipes must be Moroccan first, everyday second, international third.
- **Money reality:** the target user counts in dirhams per week, shops between the
  supermarket, BIM and the souk, and has no patience for a $7.99/week paywall
  (≈ 80 DH/week — more than a day of food). The app must be free to use at its core.

## 4. What we take, what we refuse, what we invent

**Take from NeatEat:** budget first, week second, one merged priced list; store choice
at onboarding; fridge-first thinking (use what you have before buying more).

**Refuse:** the hard paywall in front of the core plan; AI-generated recipes presented
as real; fake food photos; dark-pattern trials. Mida's recipes are a curated,
hand-written set; every price is labelled an estimate with its source and date.

**Invent for Morocco:**
1. **Souk as a store.** Price tables for "Supermarket", "BIM / discount" and "Souk"
   price levels, because the same tomato has three prices in Agadir.
2. **Learning prices (the Savlo lesson).** Every price is editable in one tap; the app
   remembers what you actually paid and plans with *your* prices from then on.
3. **Languages from day one:** English default, French, Arabic (with RTL), and
   Tamazight in Tifinagh — the language that is always forgotten goes in at v1, not v3.
4. **Halal by construction:** no pork, no alcohol anywhere in the recipe base. Filters
   for eggs/dairy/gluten and dislikes on top.
5. **Friday couscous rule:** the planner knows the week's rhythm (couscous Friday,
   soup-and-light evenings, batch cooking on one day) instead of treating seven days
   as identical slots.

## 5. Name

**Mida** (ميدة) — in Darija, the round table and the food spread laid on it; the place
where the family eats together. Short, sayable in Arabic, French and English, and it
means the thing the app is about. Working package id: `me.zelk.mida`.
*Before store submission: trademark and store-name conflict checks (open task, § roadmap).*

## 6. Risks named honestly

- **Price freshness:** seeded prices age. Mitigation: dated estimates, one-tap user
  correction, catalogue refresh each month, community model later (prixo.ma proves
  Moroccans will report prices).
- **Recipe quality is the product.** 40 real recipes at v1 beats 4,000 AI ones.
- **Store fees:** Google Play $25 once; Apple $99/year. Android first, iOS when the
  project can pay for itself (builds are possible without owning a Mac — see
  architecture doc).
- **Scope discipline:** v1 is plan + list + prices. Delivery, accounts and social are
  explicitly out (see architecture doc, roadmap).
