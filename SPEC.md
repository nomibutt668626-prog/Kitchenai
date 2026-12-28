# KitchenAI — Phase 1 Specification

Local-first Flutter mobile app for daily home cooking, life hacks, and grocery
management. All data lives on the device in SQLite; there is no account, no
backend, and no external API usage in Phase 1.

## Goals & non-goals

**Goals**
- Help a household turn what is already in the fridge into meals ("Fridge-to-Recipe").
- Provide quick, practical kitchen/life hacks with favorites and a daily pick.
- Track a monthly grocery list with a simple budget and an easy WhatsApp-friendly share text.
- Big-text, high-contrast Material 3 cards that are comfortable for all ages, with light/dark support.

**Non-goals (Phase 1)**
- No user authentication, cloud sync, or remote database.
- No Vision / ML / calorie-scanning API calls or API keys.
- No barcode scanning, push notifications, or payments.

## Architecture & tech stack

| Layer | Choice |
| --- | --- |
| UI | Flutter, Material 3 (`useMaterial3: true`), light/dark themes from `ThemeMode.system` |
| Navigation | `NavigationBar` with 4 tabs |
| Local DB | `sqflite` + `path`; DB opened via `KitchenDatabase.open()` with an optional `DatabaseFactory` so tests can use `sqflite_common_ffi` with `:memory:` |
| Sharing | `share_plus` system share sheet (plain text) |
| State | `AppState` (`ChangeNotifier`) loaded from repositories; all mutations persist to SQLite then refresh the in-memory lists |

```text
lib/
├── main.dart                     # WidgetsFlutterBinding, open DB, runApp
├── app.dart                      # Theme, 4-tab NavigationBar, AppState holder
├── state/app_state.dart          # Shared app state + mutation methods
├── data/
│   ├── db/schema.dart            # kSchemaSql, kSeedSql, splitSqlStatements()
│   ├── db/database.dart          # openKitchenDatabase(), KitchenDatabase
│   ├── models/models.dart        # FridgeItem, Recipe, LifeHack, GroceryItem
│   └── repositories/             # Thin CRUD, no business rules
├── services/
│   ├── recipe_matcher.dart       # Pure ingredient normalization + matching
│   ├── grocery_budget.dart       # Pure budget totals
│   └── share_text.dart           # Plain-text grocery list formatter
├── screens/
│   ├── home_screen.dart          # Tab 1: Fridge-to-Recipe
│   ├── hacks_screen.dart         # Tab 2: Life Hacks
│   ├── grocery_screen.dart       # Tab 3: Grocery & Budget
│   └── ai_scan_screen.dart       # Tab 4: Phase 2 placeholder
└── widgets/cards.dart            # Shared big-text cards, section headers, empty states
```

`SCHEMA.sql` at the repo root is the canonical schema and seed dataset.
`lib/data/db/schema.dart` mirrors it verbatim (DDL in `kSchemaSql`, seed inserts in
`kSeedSql`), and `test/schema_parity_test.dart` asserts they stay identical.

## Data model

See `SCHEMA.sql` for exact DDL, constraints, and indexes. Summary:

| Table | Columns | Notes |
| --- | --- | --- |
| `fridge_items` | id, name, category, quantity, updated_at | User's current fridge inventory |
| `recipes` | id, title, category, prep_minutes, ingredients_json, steps_json, health_note, is_favorite | `ingredients_json` / `steps_json` are JSON arrays of strings; 10 seeded rows |
| `life_hacks` | id, title, category, tip_body, is_saved | Categories: Kitchen, Cleaning, Storage, Money Saving; 10 seeded rows |
| `grocery_items` | id, name, qty_label, estimated_price, is_purchased, month_key, updated_at | Grouped by `month_key` (`YYYY-MM`) |

Timestamps are ISO-8601 UTC strings. Boolean flags are `0`/`1` with CHECK constraints.
Seeding happens once inside `onCreate` when the database is first created.

## Feature rules

### 1. Home / Fridge-to-Recipe
- Add a fridge item with name, category, and optional quantity; remove items with one tap.
- Ingredient names are normalized (lowercase, collapsed whitespace, common plural forms)
  on both sides before matching.
- Each recipe shows **matched ingredients**, **missing ingredients**, and a
  **"N missing ingredients"** badge. Recipes are sorted by fewest missing first,
  then highest match ratio, then title.
- "Match my fridge only" switch hides recipes that need anything missing; favorites
  can be pinned/filtered.
- "Add N missing to Grocery" writes every missing ingredient into `grocery_items`
  for the current `YYYY-MM`, skipping names already on that month's list
  (case-insensitive). A confirmation snackbar reports how many were added.
- Steps are revealed inside an expandable section; health note is always visible.

### 2. Life Hacks
- **Daily Hack** card at the top, chosen deterministically by day-of-year modulo
  the hack count (same hack all day, rotates daily).
- Category filter chips: All, Kitchen, Cleaning, Storage, Money Saving, Saved.
- Filtered hacks are presented as swipeable `PageView` micro-cards with a save
  (bookmark) button on each; saved state persists in `life_hacks.is_saved`.

### 3. Grocery & Budget
- Shows the current `month_key` (`YYYY-MM`) list.
- Add an item with name, optional quantity label, and optional estimated price (default `0`).
- Check off purchased items; delete items; totals update immediately.
- Budget summary:
  - **Budget** = sum of `estimated_price` for all items in the month
  - **Purchased** = sum of `estimated_price` where `is_purchased = 1`
  - **Remaining** = Budget − Purchased (rounded to 2 decimals)
- "Share List" formats the list as WhatsApp-friendly plain text (bold headers,
  checkmarks for purchased items, and the three totals) and opens the system share sheet.

### 4. AI Scan (Phase 2 placeholder)
- Static card with the message:
  **"AI Photo Calorie & Ingredient Scanner — Coming in Phase 2"**
- Mock sample preview card showing dish name, calories, protein/carbs/fat,
  ingredients, and benefits, clearly labeled as mock data. No camera, Vision API,
  network call, or API key.

## Verification

Local setup (once, if `android/` is not present):

```bash
flutter create --platforms=android .
flutter pub get
flutter analyze
flutter test
flutter run
```

- `flutter analyze` — zero issues.
- `flutter test`:
  - `test/recipe_matcher_test.dart` — normalization, missing counts, sorting.
  - `test/grocery_budget_test.dart` — budget/purchased/remaining totals and rounding.
  - `test/database_test.dart` — in-memory SQLite: seeding (10 recipes, 10 hacks),
    fridge CRUD, favorites/saved toggles, grocery month isolation, duplicate-safe
    "add missing ingredients".
  - `test/schema_parity_test.dart` — `SCHEMA.sql` matches the Dart constants.
- `.github/workflows/build_apk.yml` runs on push to `main` and `workflow_dispatch`:
  Java 17, Flutter stable, `flutter create --platforms=android .` (generates the
  Android scaffold if absent), `flutter pub get`, `flutter analyze`, `flutter test`,
  `flutter build apk --debug`, and uploads the APK via `actions/upload-artifact@v4`.
  `--debug` is used because there is no release signing config; switch to
  `--release` once a keystore is configured.

## Manual smoke test checklist

1. First launch shows 10 recipes and 10 hacks (verify in the UI by browsing).
2. Add "eggs", "tomatoes", "milk" to the fridge; Egg & Tomato Stir-Fry shows 3 missing.
3. Tap "Add missing to Grocery", switch to Grocery & Budget; onion, oil, salt appear.
4. Enter an estimated price and check off one item; totals update.
5. Tap "Share List" and confirm readable plain text in the share sheet.
6. Save a life hack and verify it appears under the "Saved" filter after restart.
7. Open AI Scan; confirm placeholder text and mock preview, with no network activity.
