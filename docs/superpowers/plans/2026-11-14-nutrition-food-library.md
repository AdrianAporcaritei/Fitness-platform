# Food library Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ship ~165 built-in, read-only foods (English + Romanian names) visible to every coach and client, with list filters and "Copy to my foods".

**Architecture:** Library foods are `food` rows with `source = 'SYSTEM'`, `owner_id = NULL`, seeded by a Flyway data migration; Romanian names live in a new `food_translation` table read through the existing JDBC `FoodListQuery` (no JPA entity for it). The list endpoint gains `scope=LIBRARY`, `owner=LIBRARY` and caller-language names; a new `POST /foods/{id}/copy` creates an own food. The app adds a scope filter and a copy action to the two existing food pages.

**Tech Stack:** Spring Boot 4.1.1 / Java 21 / PostgreSQL / Flyway / JDBC; Flutter web, Riverpod, go_router, generated swagger_parser client; JUnit 5 + Testcontainers, flutter_test.

**Spec:** `docs/superpowers/specs/2026-11-14-nutrition-food-library-design.md` (domain model v0.21, decision #45)

## Global Constraints

- Contract first: `docs/api/openapi.yaml` changes before backend code; regenerate with `cd app && dart run swagger_parser && dart run build_runner build -d`; never hand-edit `app/lib/core/api/generated/` or `app/lib/core/l10n/app_localizations*.dart`.
- Schema only through new Flyway migrations: `V17__food_translation.sql`, `V18__seed_food_library.sql`. Never edit V1–V16.
- Library food = `source = 'SYSTEM'`, `owner_id IS NULL`, `deleted_at IS NULL`; never written by the service (only copied from).
- `food.name` / `food.portion_name` are English; `food_translation` (`locale = 'ro'`) holds the Romanian name and portion name.
- Content language = `RequestLocaleResolver.resolveContentLanguage(request).getLanguage()` (the request's `Accept-Language`, which the app sets to its UI language, else the user's saved locale, else `en`; error messages keep `resolve`); only `ro` reads translations, anything else gets the base English values.
- Carbs exclude fibre (EU label convention): seed `carbs = USDA carbohydrate by difference − USDA fibre`.
- Search (`q`) matches the base English name OR the Romanian name, case-insensitive substring, regardless of caller language.
- Library foods are read-only: `PUT` / `DELETE /foods/{id}` on one → 404 `FOOD_NOT_FOUND`.
- Copy: library foods only; the copy keeps the caller-language name and portion name, no "(copy)" suffix; `source` from the caller's role; 201 with `owner = OWN`.
- Roles: COACH and CLIENT only (ADMIN 403 by the existing `/foods/**` matcher).
- No new dependencies.
- Commits end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Never `git add -A` / `git add .` (untracked `docs/design/*` folders belong to the user).

## Review Focus

1. **Existing 5a tests break once the library is seeded** (lists suddenly hold 165 extra foods): `FoodsTest` must remove library rows in its own `@BeforeEach`; library behaviour lives in `FoodLibraryTest` (Task 2 and Task 4).
2. **Romanian user, English search word** ("chicken") must still find "Piept de pui, crud" — `searchMatchesEitherLanguage` (Task 4).
3. **`scope=LIBRARY` with no owners** must not produce `IN ()` SQL — `libraryScopeListsOnlyLibrary` for a coach with no foods (Task 4).
4. **A typo in a seed value** (e.g. 31.0 instead of 3.1) must fail the build — energy-consistency test (Task 3).
5. **Copy then edit** must change only the copy, never the library row — `copyIsIndependent` (Task 4).

---

### Task 1: Contract and generated client

**Files:**
- Modify: `docs/api/openapi.yaml`, regenerated `app/lib/core/api/generated/`

**Interfaces:**
- Produces (OpenAPI):
  - `FoodOwner` enum adds `LIBRARY`; description: "… `LIBRARY` = a built-in food (read-only, name in the caller's language)".
  - `FoodListScope` enum becomes `ALL`, `MINE`, `LIBRARY`; description: "`ALL` = own, coach's / client's and library foods; `MINE` = own only; `LIBRARY` = built-in only".
  - `listFoods` description: library foods are included in `ALL`; `name` and `portionName` of library foods are in the caller's language; `q` matches the English or the Romanian name; order without `q`: non-library foods newest first, then library foods by name.
  - `updateFood` / `deleteFood` 404 description: "FOOD_NOT_FOUND (unknown, not the caller's, or a library food)".
  - New `copyFood` `POST /foods/{id}/copy` (tag `nutrition`, bearerAuth): no body → 201 `Food` (`owner = OWN`); 400 `MALFORMED_REQUEST` (id not a UUID); 401; 403 (ADMIN); 404 `FOOD_NOT_FOUND` (not a library food). Summary: "Copy a built-in food into the caller's own foods."
- Generated Dart: `FoodOwner.library`, `FoodListScope.library`, `openapi.copyFood(id: …)`.

- [ ] **Step 1:** Edit `openapi.yaml` as above.
- [ ] **Step 2:** Regenerate the client; `cd app && flutter analyze` → "No issues found!"; `flutter test` → all pass.
- [ ] **Step 3:** Commit `feat(api): food library contract`.

### Task 2: `food_translation` schema and test isolation

**Files:**
- Create: `backend/src/main/resources/db/migration/V17__food_translation.sql`
- Modify: `backend/src/test/java/com/anafitlab/backend/SchemaConstraintsTest.java`, `backend/src/test/java/com/anafitlab/backend/nutrition/FoodsTest.java`

**Interfaces:**
- Produces: table `food_translation (food_id uuid NOT NULL REFERENCES food (id) ON DELETE CASCADE, locale varchar(2) NOT NULL, name varchar(120) NOT NULL, portion_name varchar(30), CONSTRAINT pk_food_translation PRIMARY KEY (food_id, locale), CONSTRAINT ck_food_translation_locale CHECK (locale IN ('ro', 'en')))`.
- Produces: `FoodsTest` has a `@BeforeEach void withoutLibrary()` running `DELETE FROM food WHERE source = 'SYSTEM'` (runs after the base class reset; harmless before V18 exists).

- [ ] **Step 1: Failing tests** in `SchemaConstraintsTest`: `foodTranslationLocaleCheck` (insert a SYSTEM food, then a translation with `locale = 'de'` → `DataIntegrityViolationException`), `foodTranslationPrimaryKey` (two `ro` rows for one food → violation), `foodTranslationCascades` (delete the food → `SELECT count(*) FROM food_translation WHERE food_id = ?` is 0).
- [ ] **Step 2:** `cd backend && ./mvnw test -Dtest=SchemaConstraintsTest` → FAIL (relation does not exist).
- [ ] **Step 3:** Write V17; add `withoutLibrary()` to `FoodsTest`.
- [ ] **Step 4:** `./mvnw test -Dtest='SchemaConstraintsTest,FoodsTest'` → PASS.
- [ ] **Step 5:** Commit `feat(backend): food translation table`.

### Task 3: Seed the library

**Files:**
- Create: `backend/src/main/resources/db/migration/V18__seed_food_library.sql`, `backend/src/test/java/com/anafitlab/backend/nutrition/FoodLibrarySeedTest.java`
- Modify: `backend/src/test/java/com/anafitlab/backend/support/IntegrationTestBase.java` (after the V5 re-run, also run `db/migration/V18__seed_food_library.sql`; `TRUNCATE … food CASCADE` already empties `food_translation`)

**Interfaces:**
- Consumes: Task 2 table.
- Produces: one SYSTEM food per row of the list below, with English `name` / `portion_name`, and one `food_translation` row (`locale = 'ro'`) with the Romanian name and portion name.

SQL shape (no hard-coded UUIDs): `INSERT INTO food (name, kcal_100g, protein_100g, carbs_100g, fat_100g, fibre_100g, portion_name, portion_g, source) VALUES (…, 'SYSTEM'), …;` then `INSERT INTO food_translation (food_id, locale, name, portion_name) SELECT f.id, 'ro', v.ro_name, v.ro_portion FROM (VALUES ('<en name>', '<ro name>', '<ro portion or NULL>'), …) AS v(en_name, ro_name, ro_portion) JOIN food f ON f.name = v.en_name AND f.source = 'SYSTEM';`. Group rows with a `-- Meat and poultry` style comment per category. Header comment: source (USDA FoodData Central SR Legacy / Foundation, CC0; Romanian specialities from typical labels) and the carbs-exclude-fibre rule.

Values: per 100 g of the food as described (raw unless the name says otherwise), one decimal, from USDA FoodData Central (SR Legacy or Foundation); `carbs = carbohydrate by difference − total dietary fibre` (floor 0); `fibre_100g` set for every food (0.0 where USDA reports none or 0; NULL is not used in the library). Rows marked † have no USDA entry: use typical Romanian label values. Values must satisfy the V16 CHECKs.

| # | English name | Romanian name | Portion EN / RO = g |
|---|---|---|---|
| | **Meat and poultry** | | |
| 1 | Chicken breast, raw | Piept de pui, crud | |
| 2 | Chicken breast, roasted | Piept de pui, la cuptor | |
| 3 | Chicken thigh, skinless, raw | Pulpă superioară de pui fără piele, crudă | |
| 4 | Chicken drumstick, skinless, raw | Pulpă inferioară de pui fără piele, crudă | |
| 5 | Chicken liver, raw | Ficat de pui, crud | |
| 6 | Turkey breast, raw | Piept de curcan, crud | |
| 7 | Ground beef 5% fat, raw | Carne tocată de vită 5% grăsime, crudă | |
| 8 | Ground beef 15% fat, raw | Carne tocată de vită 15% grăsime, crudă | |
| 9 | Beef sirloin, raw | Mușchi de vită, crud | |
| 10 | Pork tenderloin, raw | Mușchiuleț de porc, crud | |
| 11 | Pork loin, raw | Cotlet de porc, crud | |
| 12 | Pork neck, raw | Ceafă de porc, crudă | |
| 13 | Ground pork, raw | Carne tocată de porc, crudă | |
| 14 | Lamb, raw | Carne de miel, crudă | |
| 15 | Cooked ham | Șuncă presată | slice / felie = 20 |
| 16 | Sliced turkey breast | Piept de curcan feliat | slice / felie = 20 |
| 17 | Bacon, raw | Bacon, crud | slice / felie = 15 |
| 18 | Dry salami | Salam uscat | slice / felie = 10 |
| 19 | Frankfurters | Crenvurști | piece / bucată = 50 |
| 20 | Mici, grilled † | Mici, la grătar | piece / bucată = 50 |
| | **Fish and seafood** | | |
| 21 | Salmon, raw | Somon, crud | |
| 22 | Smoked salmon | Somon afumat | |
| 23 | Tuna in water, canned, drained | Ton în apă, conservă, scurs | |
| 24 | Tuna in oil, canned, drained | Ton în ulei, conservă, scurs | |
| 25 | Cod, raw | Cod, crud | |
| 26 | Hake, raw | Merluciu, crud | |
| 27 | Mackerel, raw | Macrou, crud | |
| 28 | Trout, raw | Păstrăv, crud | |
| 29 | Sardines in oil, canned, drained | Sardine în ulei, conservă, scurse | |
| 30 | Shrimp, raw | Creveți, cruzi | |
| | **Eggs** | | |
| 31 | Whole egg | Ou întreg | egg / ou = 50 |
| 32 | Egg white | Albuș de ou | egg white / albuș = 33 |
| 33 | Egg yolk | Gălbenuș de ou | egg yolk / gălbenuș = 17 |
| | **Dairy** | | |
| 34 | Milk 1.5% fat | Lapte 1,5% grăsime | cup / cană = 250 |
| 35 | Milk 3.5% fat | Lapte 3,5% grăsime | cup / cană = 250 |
| 36 | Skim milk | Lapte degresat | cup / cană = 250 |
| 37 | Plain yogurt 3.5% fat | Iaurt natural 3,5% grăsime | |
| 38 | Greek yogurt 0% fat | Iaurt grecesc 0% grăsime | |
| 39 | Greek yogurt 10% fat | Iaurt grecesc 10% grăsime | |
| 40 | Kefir | Chefir | cup / cană = 250 |
| 41 | Cottage cheese | Brânză cottage | |
| 42 | Quark, low fat † | Brânză de vaci slabă | |
| 43 | Telemea, cow's milk † | Telemea de vacă | |
| 44 | Cașcaval cheese † | Cașcaval | slice / felie = 20 |
| 45 | Mozzarella | Mozzarella | |
| 46 | Parmesan | Parmezan | |
| 47 | Feta cheese | Brânză feta | |
| 48 | Ricotta | Ricotta | |
| 49 | Cream cheese | Cremă de brânză | |
| 50 | Sour cream 20% fat | Smântână 20% grăsime | |
| 51 | Butter | Unt | teaspoon / linguriță = 5 |
| 52 | Whey protein powder | Proteină din zer, pudră | scoop / măsură = 30 |
| | **Grains and bakery** | | |
| 53 | Rolled oats | Fulgi de ovăz | |
| 54 | White rice, raw | Orez alb, crud | |
| 55 | White rice, cooked | Orez alb, fiert | |
| 56 | Brown rice, raw | Orez brun, crud | |
| 57 | Brown rice, cooked | Orez brun, fiert | |
| 58 | Basmati rice, raw | Orez basmati, crud | |
| 59 | Pasta, raw | Paste, crude | |
| 60 | Pasta, cooked | Paste, fierte | |
| 61 | Wholewheat pasta, raw | Paste integrale, crude | |
| 62 | Cornmeal | Mălai | |
| 63 | Polenta, cooked | Mămăligă | |
| 64 | White bread | Pâine albă | slice / felie = 30 |
| 65 | Wholemeal bread | Pâine integrală | slice / felie = 30 |
| 66 | Rye bread | Pâine de secară | slice / felie = 30 |
| 67 | Wheat tortilla | Lipie din grâu (tortilla) | tortilla / lipie = 60 |
| 68 | Covrig (pretzel ring) † | Covrig | piece / bucată = 80 |
| 69 | Croissant | Croissant | piece / bucată = 60 |
| 70 | Cozonac † | Cozonac | slice / felie = 50 |
| 71 | Quinoa, raw | Quinoa, crudă | |
| 72 | Quinoa, cooked | Quinoa, fiartă | |
| 73 | Couscous, raw | Cușcuș, crud | |
| 74 | Buckwheat, raw | Hrișcă, crudă | |
| 75 | Bulgur, raw | Bulgur, crud | |
| 76 | Corn flakes | Fulgi de porumb | |
| 77 | Muesli | Musli | |
| 78 | Rice cakes | Rondele de orez | cake / rondea = 8 |
| 79 | Wheat flour | Făină albă de grâu | |
| | **Legumes and soy** | | |
| 80 | Lentils, raw | Linte, crudă | |
| 81 | Lentils, cooked | Linte, fiartă | |
| 82 | Chickpeas, canned, drained | Năut, conservă, scurs | |
| 83 | Red kidney beans, canned, drained | Fasole roșie, conservă, scursă | |
| 84 | White beans, cooked | Fasole albă, fiartă | |
| 85 | Green peas, frozen | Mazăre verde, congelată | |
| 86 | Tofu | Tofu | |
| 87 | Hummus | Hummus | |
| | **Vegetables** | | |
| 88 | Potato, raw | Cartof, crud | medium potato / cartof mediu = 170 |
| 89 | Potato, boiled | Cartof, fiert | |
| 90 | Sweet potato, raw | Cartof dulce, crud | |
| 91 | Carrot | Morcov | medium carrot / morcov mediu = 60 |
| 92 | Tomato | Roșie | medium tomato / roșie medie = 120 |
| 93 | Cucumber | Castravete | |
| 94 | Red bell pepper | Ardei gras roșu | |
| 95 | Onion | Ceapă | medium onion / ceapă medie = 110 |
| 96 | Garlic | Usturoi | clove / cățel = 3 |
| 97 | Broccoli | Broccoli | |
| 98 | Cauliflower | Conopidă | |
| 99 | Spinach | Spanac | |
| 100 | Lettuce | Salată verde | |
| 101 | White cabbage | Varză albă | |
| 102 | Zucchini | Dovlecel | |
| 103 | Eggplant | Vânătă | |
| 104 | Mushrooms | Ciuperci | |
| 105 | Green beans | Fasole verde | |
| 106 | Sweet corn, canned, drained | Porumb dulce, conservă, scurs | |
| 107 | Beetroot | Sfeclă roșie | |
| 108 | Celeriac | Țelină (rădăcină) | |
| 109 | Leek | Praz | |
| 110 | Radish | Ridiche | |
| 111 | Pickled cucumbers | Castraveți murați | |
| 112 | Zacuscă † | Zacuscă | |
| 113 | Eggplant salad † | Salată de vinete | |
| 114 | Tomato paste | Pastă de tomate | |
| | **Fruit** | | |
| 115 | Apple | Măr | medium apple / măr mediu = 180 |
| 116 | Banana | Banană | medium banana / banană medie = 120 |
| 117 | Orange | Portocală | medium orange / portocală medie = 130 |
| 118 | Pear | Pară | |
| 119 | Grapes | Struguri | |
| 120 | Strawberries | Căpșuni | |
| 121 | Blueberries | Afine | |
| 122 | Raspberries | Zmeură | |
| 123 | Kiwi | Kiwi | piece / bucată = 75 |
| 124 | Peach | Piersică | |
| 125 | Plum | Prună | |
| 126 | Apricot | Caisă | |
| 127 | Cherries | Cireșe | |
| 128 | Watermelon | Pepene roșu | |
| 129 | Melon | Pepene galben | |
| 130 | Pineapple | Ananas | |
| 131 | Mango | Mango | |
| 132 | Lemon | Lămâie | |
| 133 | Grapefruit | Grepfrut | |
| 134 | Avocado | Avocado | |
| 135 | Dates, dried | Curmale uscate | |
| 136 | Raisins | Stafide | |
| | **Nuts and seeds** | | |
| 137 | Almonds | Migdale | |
| 138 | Walnuts | Nuci | |
| 139 | Hazelnuts | Alune de pădure | |
| 140 | Peanuts, roasted | Arahide prăjite | |
| 141 | Cashews | Caju | |
| 142 | Peanut butter | Unt de arahide | tablespoon / lingură = 16 |
| 143 | Sunflower seeds | Semințe de floarea-soarelui | |
| 144 | Pumpkin seeds | Semințe de dovleac | |
| 145 | Chia seeds | Semințe de chia | |
| 146 | Flaxseed | Semințe de in | |
| | **Fats and oils** | | |
| 147 | Olive oil | Ulei de măsline | tablespoon / lingură = 14 |
| 148 | Sunflower oil | Ulei de floarea-soarelui | tablespoon / lingură = 14 |
| 149 | Coconut oil | Ulei de cocos | |
| 150 | Mayonnaise | Maioneză | tablespoon / lingură = 14 |
| | **Sweets** | | |
| 151 | Honey | Miere | teaspoon / linguriță = 7 |
| 152 | Sugar | Zahăr | teaspoon / linguriță = 4 |
| 153 | Dark chocolate 70% | Ciocolată neagră 70% | |
| 154 | Milk chocolate | Ciocolată cu lapte | |
| 155 | Jam | Gem | |
| 156 | Plain biscuits | Biscuiți simpli | |
| 157 | Vanilla ice cream | Înghețată de vanilie | |
| | **Drinks** | | |
| 158 | Orange juice | Suc de portocale | glass / pahar = 250 |
| 159 | Cola | Cola | can / doză = 330 |
| 160 | Beer | Bere | bottle / sticlă = 500 |
| 161 | Red wine | Vin roșu | glass / pahar = 150 |
| 162 | Almond drink, unsweetened | Băutură de migdale, neîndulcită | |
| 163 | Oat drink | Băutură de ovăz | |
| | **Sauces** | | |
| 164 | Ketchup | Ketchup | tablespoon / lingură = 15 |
| 165 | Mustard | Muștar | |
| 166 | Soy sauce | Sos de soia | |

Implementer note: if a single SR Legacy value set plainly contradicts the row's description, choose the closest USDA entry and say which in the report.

- [ ] **Step 1: Failing tests** `FoodLibrarySeedTest` (JDBC, extends `IntegrationTestBase`):
  - `seedsAllLibraryFoods`: `SELECT count(*) FROM food WHERE source = 'SYSTEM' AND owner_id IS NULL AND deleted_at IS NULL` = 166.
  - `everyFoodHasRomanianTranslation`: SYSTEM foods without a `ro` row = 0; `food_translation` rows with `locale <> 'ro'` = 0.
  - `namesAreUnique`: `count(DISTINCT lower(name))` = `count(*)` for SYSTEM foods; same for `ro` translation names.
  - `portionTranslatedExactlyWhenPresent`: rows where `(f.portion_name IS NULL) <> (t.portion_name IS NULL)` = 0.
  - `fibreAlwaysSet`: SYSTEM foods with `fibre_100g IS NULL` = 0.
  - `energyMatchesMacros`: for every SYSTEM food except `Beer` and `Red wine`, `|kcal − (4·P + 4·C + 9·F + 2·Fib)| ≤ max(20, 0.12·kcal)`; the failure message lists every offending name with both numbers.
  - `knownValues`: `Whole egg` has `portion_g` 50.0 and Romanian name `Ou întreg` / portion `ou`; `Olive oil` has `fat_100g` ≥ 99.0 and `carbs_100g` 0.0.
- [ ] **Step 2:** `./mvnw test -Dtest=FoodLibrarySeedTest` → FAIL (count 0).
- [ ] **Step 3:** Write V18; add the V18 re-run to `IntegrationTestBase`.
- [ ] **Step 4:** `./mvnw test -Dtest='FoodLibrarySeedTest,FoodsTest,SchemaConstraintsTest'` → PASS; then `./mvnw test` → 0 failures, 0 errors.
- [ ] **Step 5:** In the report, list these 20 rows with their values for the user's spot-check: Chicken breast raw, Ground beef 5% fat raw, Salmon raw, Tuna in water, Whole egg, Milk 1.5% fat, Greek yogurt 0% fat, Quark low fat, Telemea, Rolled oats, White rice raw, White rice cooked, Pasta raw, White bread, Lentils raw, Potato raw, Apple, Banana, Almonds, Olive oil.
- [ ] **Step 6:** Commit `feat(backend): seed the food library`.

### Task 4: Library in the foods API, and copy

**Files:**
- Modify: `backend/src/main/java/com/anafitlab/backend/nutrition/dto/FoodOwner.java` (add `LIBRARY`), `dto/FoodListScope.java` (add `LIBRARY`), `repository/FoodListQuery.java`, `service/FoodService.java`, `controller/FoodController.java`
- Create: `backend/src/test/java/com/anafitlab/backend/nutrition/FoodLibraryTest.java`

**Interfaces:**
- Consumes: Tasks 1–3; `RequestLocaleResolver.resolve(HttpServletRequest): Locale` (`common.error`).
- Produces:
  - `FoodListQuery.Result find(Set<UUID> ownerIds, boolean includeLibrary, String language, String search, int page, int size)` (replaces the old `find`); rows carry the display name / portion name (`COALESCE(t.name, f.name)`, `COALESCE(t.portion_name, f.portion_name)` with `t` = the `food_translation` row for `language`) and `ownerId` null for library foods. An empty `ownerIds` contributes no `IN` clause.
  - `Optional<FoodListQuery.Row> findLibraryFood(UUID id, String language)` in `FoodListQuery`: the SYSTEM food with display name / portion name, or empty.
  - `FoodService.list(CurrentUser, String q, UUID clientId, FoodListScope scope, String language, int page, int size)`, `FoodService.copy(CurrentUser, UUID id, String language): FoodResponse`.
  - `FoodController`: `list` and new `@PostMapping("/foods/{id}/copy") @ResponseStatus(CREATED) copy(...)` take `HttpServletRequest` and pass `localeResolver.resolve(request).getLanguage()`.

Behaviour:
- Owners as in 5a; `includeLibrary` = scope `ALL` or `LIBRARY`; scope `LIBRARY` uses an empty owner set. `clientId` still goes through `requireReadAccess` first, whatever the scope.
- Search: `lower(f.name) LIKE :pattern` OR `EXISTS (SELECT 1 FROM food_translation x WHERE x.food_id = f.id AND lower(x.name) LIKE :pattern)`, both `ESCAPE '\'`.
- Order with search: `lower(display name), f.id`. Without: non-library first by `created_at DESC`, then library by `lower(display name)`, then `f.id`.
- `owner`: `ownerId == null` → `LIBRARY`; else as in 5a.
- `copy`: `findLibraryFood` or 404 `FOOD_NOT_FOUND`; new `Food` with the row's display name, portion name, values; `ownerId` / `source` exactly as `create`; returns `FoodResponse.of(saved, OWN)`.

- [ ] **Step 1: Failing tests** `FoodLibraryTest` (seeded library present; use `fixtures.setLocale(user, "ro")` for Romanian users):
  - `allScopeIncludesLibraryForCoachAndClient`: `q=Whole egg` → 1 item, `owner` `LIBRARY`, for a coach and for a client.
  - `coachWithClientIdStillSeesLibrary`: linked coach, `clientId` + `q=Whole egg` → 1 item.
  - `mineScopeExcludesLibrary`: `scope=MINE&q=egg` → 0 items.
  - `libraryScopeListsOnlyLibrary`: coach with one own food "Egg muffin", `scope=LIBRARY&q=egg` → only LIBRARY items, "Egg muffin" absent; a coach with no foods and `scope=LIBRARY&size=100` → `totalItems` 166.
  - `romanianUserSeesRomanianNames`: ro user, `q=Whole egg` → `name` `Ou întreg`, `portionName` `ou`; en user → `Whole egg` / `egg`.
  - `savedLocaleWinsOverAcceptLanguage`: ro user sending `Accept-Language: en` → `name` `Ou întreg` (the resolver's own fallback is already covered by its tests).
  - `searchMatchesEitherLanguage`: ro user `q=chicken breast, raw` → `Piept de pui, crud`; en user `q=piept de pui, crud` → `Chicken breast, raw`.
  - `orderWithoutSearchPutsOwnFirstThenLibraryByName`: coach with foods "Zebra bar" then "Alpha bar" (created in that order) → first two items `Alpha bar`, `Zebra bar` (newest first), third item is the alphabetically first library name for `en`.
  - `orderWithSearchByDisplayName`: ro user `q=ou` → names sorted case-insensitively.
  - `libraryFoodCannotBeUpdatedOrDeleted`: PUT and DELETE on a library id → 404 `FOOD_NOT_FOUND`; row unchanged.
  - `coachCopiesLibraryFood`: ro coach copies Whole egg → 201, `owner` `OWN`, `name` `Ou întreg`, `portionName` `ou`, `portionG` 50.0, DB row `source` COACH, `owner_id` coach.
  - `clientCopiesLibraryFood`: en client → 201, `name` `Whole egg`, DB `source` CLIENT.
  - `copyIsIndependent`: PUT the copy with new kcal → library row's `kcal_100g` unchanged.
  - `copyOfNonLibraryFoodNotFound`: copy a coach's own food, a client's food (by its linked coach), a random UUID → 404 `FOOD_NOT_FOUND`.
  - `adminCannotCopy`: ADMIN → 403; no auth → 401.
- [ ] **Step 2:** `./mvnw test -Dtest=FoodLibraryTest` → FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** `./mvnw test -Dtest='FoodLibraryTest,FoodsTest'` → PASS; `./mvnw test` → 0 failures, 0 errors.
- [ ] **Step 5:** Commit `feat(backend): food library in the foods API and copy`.

### Task 5: App: Library label, scope filter, copy

**Files:**
- Create: `app/lib/features/nutrition/foods/food_scope_filter.dart`, test `app/test/features/nutrition/food_scope_filter_test.dart`
- Modify: `app/lib/features/nutrition/foods/food_tile.dart`, `food_list_query.dart`, `foods_repository.dart`, `app/lib/features/nutrition/coach/coach_foods_page.dart`, `app/lib/features/nutrition/client/my_foods_page.dart`, `app/lib/core/l10n/app_en.arb`, `app_ro.arb` (then `flutter gen-l10n`), tests `coach_foods_page_test.dart`, `my_foods_page_test.dart`

**Interfaces:**
- Consumes: Task 1 generated `FoodOwner.library`, `FoodListScope.library`, `copyFood`.
- Produces:
  - `FoodsRepository.copy(String id): Future<Food>`.
  - `FoodListQuery`: `fromUri` reads `scope=mine|library` (anything else → all); `toQueryParameters` writes `scope` (lowercase) only when not `all`; `withScope(FoodListScope)` keeps search and clientId, resets page to 0.
  - `FoodScopeFilter({required FoodListScope value, required List<FoodListScope> options, required ValueChanged<FoodListScope> onChanged})`: a `SegmentedButton<FoodListScope>` (single select, `showSelectedIcon: false`) labelled with `foodScopeAll` / `foodScopeMine` / `foodScopeLibrary`.
- Strings (en / ro): `foodOwnerLibrary` "Library" / "Bibliotecă"; `foodScopeAll` "All" / "Toate"; `foodScopeMine` "Mine" / "Ale mele"; `foodScopeLibrary` "Library" / "Bibliotecă"; `foodCopyToMine` "Copy to my foods" / "Copiază în alimentele mele"; `foodCopied` "Copied to your foods" / "Copiat în alimentele tale".

Behaviour:
- `FoodTile`: owner label `foodOwnerLibrary` for `FoodOwner.library` (shown wherever `showOwner` is true).
- Coach page: `FoodScopeFilter` with All / Mine / Library under the search field; changing it navigates with `widget.query.withScope(…)`; tiles keep `showOwner: true`.
- Client My foods: `FoodScopeFilter` with Mine / Library (local state, default Mine); Library tiles show the owner label.
- Library tile (both pages): `onTap: null`; the menu has only **Copy to my foods** → `copy(id)`, snackbar `foodCopied`, invalidate `foodListProvider`; `FOOD_NOT_FOUND` → invalidate; other errors → the existing error snackbar.

- [ ] **Step 1: Failing tests:**
  - `food_scope_filter_test.dart`: `showsGivenOptions` (Mine/Library only → no "All"), `tapCallsOnChanged`, `fitsAt390InRomanian` (three options, `ro`, width 390 → no overflow exception, all three labels found).
  - `coach_foods_page_test.dart`: `libraryFilterRequestsLibraryScope` (tap Library → request `scope=LIBRARY`, URL has `scope=library`), `scopeFromUrl` (`/coach/nutrition/foods?scope=mine` → request `scope=MINE`), `libraryTileShowsLabelAndCopyOnly` (owner LIBRARY → "Library" chip; menu has "Copy to my foods", no Edit/Delete; tap opens no dialog), `copyCallsEndpointAndReloads` (POST `/foods/f1/copy` → snackbar "Copied to your foods", list requested again).
  - `my_foods_page_test.dart`: `defaultsToMine` (request `scope=MINE`), `libraryFilterShowsLibrary` (tap Library → `scope=LIBRARY`), `copyFromLibrary` (copy → snackbar, reload).
  - A `FoodListQuery` unit test group in `coach_foods_page_test.dart` or its own file: `withScopeResetsPage`, `toQueryParametersOmitsAll`.
- [ ] **Step 2:** `cd app && flutter test test/features/nutrition` → FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Same command PASS; `flutter analyze` → "No issues found!"; `flutter test` → all pass.
- [ ] **Step 5:** Commit `feat(app): food library filter and copy`.

### Task 6: Verification

- [ ] **Step 1:** `cd backend && ./mvnw test` and `cd app && flutter analyze && flutter test`, all green; note the counts.
- [ ] **Step 2:** Start DB, backend (`local` profile; Flyway reaches v18) and Flutter web. The user checks: coach Foods → Library filter, search "ou" in RO and "egg" in EN, copy a food then edit the copy (the library row stays the same), library foods have no Edit/Delete; client My foods → Library filter and copy; RO and EN; 390 px and desktop; spot-check the 20 values from the Task 3 report.
- [ ] **Step 3:** Append "Verification (date)" notes to this plan (counts, browser findings, value corrections, rulings), commit `docs: food library verification notes`.

## Verification (2026-11-15)

- Executed subagent-driven, one commit per task (bd53f87, 8a53fff, 9cc0d34, 8829d98, 46e6ed6), each with a task review; final whole-branch review run before the browser check, its fix wave applied (6e9bd01, 50bbd8f, f28bcd3) and re-checked.
- Head f28bcd3: backend `./mvnw test` 691 tests, 0 failures, 0 errors; `flutter analyze` clean; `flutter test` 802 passed.
- Browser check by the user (local profile, Flutter web :5173, Flyway v18 applied to the local DB): library filter, bilingual and diacritic-free search, EN/RO name switching, copy then edit, coach and client pages — "it works". No seed value or name changes requested; the regional variants flagged in review (kefir, pork neck, lamb, biscuits, melon, tofu, "Beef sirloin" ↔ "Mușchi de vită") stay as seeded. Any later change ships as a new migration (V18 has run on the local DB).
- Rulings:
  - Generated Dart enum members are `FoodOwner.valueLibrary` / `FoodListScope.valueLibrary` (swagger_parser renames the keyword `library`).
  - `OpenApiContractCoverageTest` was expected to fail between Task 1 (contract) and Task 4 (copy endpoint).
  - Food names (list and copy) follow the request's `Accept-Language` (the app's UI language), else the saved locale, else English; error messages keep their existing rule (`RequestLocaleResolver.resolveContentLanguage`). Spec decision 1, the plan's Global Constraints, the contract and domain decision #45 were updated.
  - Search folds Romanian diacritics (ă â î ș ş ț ţ → a a i s s t t) on both sides.
- Deferred: `_copy` duplicated in the two food pages (extract a shared foods list view with 6b's add-food picker); copying twice gives two identical foods (a "View" snackbar action could help); V17 column alignment; order-by-display-name test compares Java order with DB collation; the count query joins `food_translation` needlessly.
