# Nutrition 5a (foods) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Coaches and clients create, search, edit and delete their own foods (kcal, protein, carbs, fat and optional fibre per 100 g, an optional named portion); a client sees their coach's foods next to their own; the coach gets a Nutrition section with a Foods tab, the client a Meals entry with "My foods".

**Architecture:** New backend feature package `nutrition/` (layered as CLAUDE.md) with one endpoint set `/api/v1/foods` for both roles. Writes are owner-only through JPA; the list is a JDBC query (pattern of `ExerciseListQuery`) whose visibility follows the caller's role and `ClientAccessPolicy`. The Flutter app gets `features/nutrition/` with a shared repository, number formatting and food form dialog used by the coach Foods tab and the client My foods page.

**Tech Stack:** Spring Boot 4.1.1 / Java 21, JPA (`ddl-auto=validate`), Flyway, PostgreSQL, Testcontainers + MockMvc; Flutter web, Riverpod, go_router, swagger_parser/freezed generated client. No new dependencies.

**Spec:** `docs/superpowers/specs/2026-11-13-nutrition-meal-plans-design.md` (§3.1, §5.1, §7, §8 row 5a; domain model v0.20, decision #44)

## Global Constraints

- Branch `feature/nutrition-foods` (master 8629c8f + spec commit d0f3e8f). Next migration is `V16__food.sql`.
- `docs/api/openapi.yaml` changes before code; regenerate with `cd app && dart run swagger_parser && dart run build_runner build -d`. Never hand-edit or `dart format` `app/lib/core/api/generated/` or `app/lib/core/l10n/app_localizations*.dart` (`flutter gen-l10n` regenerates them). `dart format` only files you changed.
- Backend code in `com.anafitlab.backend.nutrition` (`controller/`, `service/`, `repository/`, `entity/`, `dto/`); tests in `backend/src/test/java/com/anafitlab/backend/nutrition/`.
- Ranges (inclusive): `kcal100g` 0–900; `protein100g`, `carbs100g`, `fat100g` 0–100 each, required; `fibre100g` 0–100 or null; protein + carbs + fat ≤ 100; `portionName` 1–30 chars after strip, `portionG` 1–2000, both or neither; `name` 1–120 chars after strip. All numbers rounded `setScale(1, HALF_UP)` in the request's compact constructor (as `SaveMeasurementRequest`); `name` / `portionName` stripped, blank `portionName` → null.
- Validation codes: `REQUIRED`, `TOO_LONG`, `OUT_OF_RANGE`; new `MACROS_OVER_100` (field `fat100g`); portion half missing → `REQUIRED` on the missing field (`portionG` or `portionName`).
- New error codes `FOOD_NOT_FOUND` (404) and `FOOD_IN_USE` (409), and the field code `MACROS_OVER_100`. Each gets `error.<CODE>` in `messages.properties` / `messages_ro.properties`, `error_<CODE>` in `app_en.arb` / `app_ro.arb`, and an entry in `app/lib/core/errors/error_messages.dart`. Texts:
  - `FOOD_NOT_FOUND`: "Food not found." / "Alimentul nu a fost găsit."
  - `FOOD_IN_USE`: "This food is used in a meal plan, so it can't be deleted." / "Alimentul este folosit într-un plan alimentar, deci nu poate fi șters."
  - `MACROS_OVER_100`: "Protein, carbs and fat together can't exceed 100 g per 100 g." / "Proteinele, carbohidrații și grăsimile nu pot depăși împreună 100 g la 100 g."
- Visibility (§5.1): a CLIENT sees own foods + foods of their current coach (relationship ACTIVE or PAUSED), never deleted ones; a COACH sees own non-deleted foods, and with `clientId` (via `ClientAccessPolicy.requireReadAccess`, i.e. ACTIVE or PAUSED) also that client's foods. ADMIN: 403 (security matcher). Writes: only the owner, otherwise 404 `FOOD_NOT_FOUND` (also for a coach's deleted food).
- Delete: COACH food → soft (`deleted_at = clock.instant()`); CLIENT food → hard, 409 `FOOD_IN_USE` when a foreign key refuses it.
- Romanian decimal comma in input and display (use `parseDecimal` from `app/lib/core/util/decimal.dart` and `NumberFormat` with the current locale, as Progress). Macro letters: EN "P C F Fib", RO "P C G Fib".
- Every new UI string in `app_en.arb` and `app_ro.arb` (texts in the tasks).
- Never `git add -A` / `git add .`: the untracked `docs/design/exercices-example/`, `docs/design/meal-plan/`, `docs/design/workout-dashboard/` belong to the user. Commit trailer: `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Tests: backend `cd backend && ./mvnw test` (Task 2 may run `-Dtest='!OpenApiContractCoverageTest'`; from Task 3 the full suite must pass); app `cd app && flutter analyze` (clean) and `flutter test`.

## Review Focus

1. **Client whose coach relationship ended.** The client still sees and edits their own foods; the former coach's foods disappear from their search; the former coach gets 404 `CLIENT_NOT_FOUND` with `clientId`. Pinned by `endedRelationshipHidesCoachFoods` and `endedCoachCannotListClientFoods` (Task 3).
2. **A coach deletes a food.** It vanishes from the coach's and the clients' lists, PUT/DELETE on it answer 404, and the row stays (later recipes and plans keep pointing at it). Pinned by `coachDeleteIsSoft` (Task 3).
3. **Decimal comma and rounding.** "12,85" typed in Romanian is sent as 12.85 and stored as 12.9; a list shows "12,9" in RO and "12.9" in EN. Pinned by `formAcceptsDecimalComma` and `formatsRomanianComma` (Task 4) and `roundsToOneDecimal` (Task 3).
4. **Macros over 100 g.** P 60 + C 30 + F 15 is refused by the dialog before sending and by the server (`MACROS_OVER_100` on `fat100g`) if sent anyway. Pinned by `macrosOver100Refused` (Task 3) and `formRefusesMacrosOver100` (Task 4).
5. **Search with LIKE characters.** Searching "50%" or "a_b" matches literally (uses `LikePatterns.contains` + `ESCAPE`). Pinned by `searchEscapesLikeCharacters` (Task 3).

---

### Task 1: Contract and generated client

**Files:**
- Modify: `docs/api/openapi.yaml`, regenerated `app/lib/core/api/generated/`, `app/test/support/fixtures.dart`

**Interfaces:**
- Produces (OpenAPI, new tag `nutrition`):
  - `listFoods` `GET /foods`, query `q` (string, maxLength 100), `clientId` (uuid), `scope` (`FoodListScope`, default `ALL`), `page` (≥ 0, default 0), `size` (1–100, default 20) → 200 `FoodPage`. Description: visibility rules from Global Constraints; `scope=MINE` returns only the caller's own foods; order: name (case-insensitive) then id when `q` is set, newest `createdAt` first otherwise. 404 `CLIENT_NOT_FOUND` for a `clientId` the caller can't read.
  - `createFood` `POST /foods` body `FoodRequest` → 201 `Food`.
  - `updateFood` `PUT /foods/{id}` body `FoodRequest` → 200 `Food`; 404 `FOOD_NOT_FOUND`.
  - `deleteFood` `DELETE /foods/{id}` → 204; 404 `FOOD_NOT_FOUND`; 409 `FOOD_IN_USE`.
  - All: 400 (validation codes from Global Constraints), 401, 403 (ADMIN).
- Schemas: `FoodRequest` {`name` (string, maxLength 120, required), `kcal100g`, `protein100g`, `carbs100g`, `fat100g` (number, required, min/max), `fibre100g` (number | null, 0–100), `portionName` (string | null, maxLength 30), `portionG` (number | null, 1–2000)}; `Food` {`id` uuid, `name`, the five nutrient fields, `portionName`, `portionG`, `owner` (`FoodOwner`), `createdAt`, `updatedAt` (date-time)} all required (nullable ones as `type: [number, 'null']` / `[string, 'null']`); `FoodOwner` enum `OWN`, `COACH`, `CLIENT` (description: `OWN` = the caller's, `COACH` = the client's coach's, `CLIENT` = the client's, seen by their coach); `FoodListScope` enum `ALL`, `MINE`; `FoodPage` {`items`: `Food[]`, `page`, `size`, `totalItems`, `totalPages`} all required.
- Fixtures: `foodJson({String id = 'f1', String name = 'Oats', double kcal100g = 389, double protein100g = 16.9, double carbs100g = 66.3, double fat100g = 6.9, double? fibre100g = 10.6, String? portionName, double? portionG, String owner = 'OWN'})`, `foodPageJson(List<Map<String, dynamic>> items, {int page = 0, int totalPages = 1})`.

- [ ] **Step 1:** Edit `openapi.yaml` as above.
- [ ] **Step 2:** Regenerate the client; `cd app && flutter analyze` clean.
- [ ] **Step 3:** Add the fixtures; `flutter test` PASS.
- [ ] **Step 4:** Commit `feat(api): foods contract`.

### Task 2: Schema and entity

**Files:**
- Create: `backend/src/main/resources/db/migration/V16__food.sql`, `nutrition/entity/Food.java`, `nutrition/entity/FoodSource.java`, `nutrition/repository/FoodRepository.java`
- Modify: `backend/src/test/java/com/anafitlab/backend/support/IntegrationTestBase.java` (add `food` to the TRUNCATE list), `SchemaConstraintsTest.java`

**Interfaces:**
- Produces: `enum FoodSource { SYSTEM, COACH, IMPORT, CLIENT }`; entity `Food` (fields mirror the table, `BigDecimal` nutrients, `UUID ownerId`, `@Enumerated(STRING) FoodSource source`, `Instant deletedAt`, `@CreationTimestamp createdAt`, `@UpdateTimestamp updatedAt`); `FoodRepository extends JpaRepository<Food, UUID>`.

Migration (the values are the spec's):

```sql
CREATE TABLE food (
    id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    name         varchar(120)  NOT NULL,
    kcal_100g    numeric(5, 1) NOT NULL,
    protein_100g numeric(4, 1) NOT NULL,
    carbs_100g   numeric(4, 1) NOT NULL,
    fat_100g     numeric(4, 1) NOT NULL,
    fibre_100g   numeric(4, 1),
    portion_name varchar(30),
    portion_g    numeric(5, 1),
    source       varchar(10)   NOT NULL,
    owner_id     uuid REFERENCES app_user (id) ON DELETE CASCADE,
    deleted_at   timestamptz,
    created_at   timestamptz   NOT NULL DEFAULT now(),
    updated_at   timestamptz   NOT NULL DEFAULT now(),
    CONSTRAINT ck_food_kcal CHECK (kcal_100g BETWEEN 0 AND 900),
    CONSTRAINT ck_food_macros CHECK (protein_100g BETWEEN 0 AND 100 AND carbs_100g BETWEEN 0 AND 100
        AND fat_100g BETWEEN 0 AND 100 AND protein_100g + carbs_100g + fat_100g <= 100),
    CONSTRAINT ck_food_fibre CHECK (fibre_100g IS NULL OR fibre_100g BETWEEN 0 AND 100),
    CONSTRAINT ck_food_portion CHECK ((portion_name IS NULL) = (portion_g IS NULL)),
    CONSTRAINT ck_food_portion_g CHECK (portion_g IS NULL OR portion_g BETWEEN 1 AND 2000),
    CONSTRAINT ck_food_source CHECK (source IN ('SYSTEM', 'COACH', 'IMPORT', 'CLIENT')),
    CONSTRAINT ck_food_owner CHECK ((source IN ('SYSTEM', 'IMPORT')) = (owner_id IS NULL)),
    CONSTRAINT ck_food_client_hard_delete CHECK (source <> 'CLIENT' OR deleted_at IS NULL)
);

CREATE INDEX ix_food_owner_name ON food (owner_id, lower(name)) WHERE deleted_at IS NULL;
```

- [ ] **Step 1: Failing tests** in `SchemaConstraintsTest`: `foodRanges` (kcal −0.1 and 900.1, protein 100.1, fibre 100.1, portion_g 0.9 and 2000.1 rejected by their named CHECK; 0 / 900 / 100 / 1 / 2000 accepted), `foodMacrosSumAtMost100` (60 + 30 + 15 → `ck_food_macros`; 50 + 30 + 20 accepted), `foodPortionBothOrNeither` (name without grams and grams without name → `ck_food_portion`), `foodOwnerMatchesSource` (COACH without owner, SYSTEM with owner → `ck_food_owner`), `clientFoodNeverSoftDeleted` (CLIENT row with `deleted_at` → `ck_food_client_hard_delete`), `foodCascadesWithOwner` (delete the owner `app_user` → row gone).
- [ ] **Step 2:** `cd backend && ./mvnw test -Dtest=SchemaConstraintsTest` → FAIL.
- [ ] **Step 3:** Migration, enum, entity, repository.
- [ ] **Step 4:** Same command → PASS; `./mvnw test -Dtest='!OpenApiContractCoverageTest'` PASS.
- [ ] **Step 5:** Commit `feat(backend): food schema`.

### Task 3: Food endpoints

**Files:**
- Create: `nutrition/dto/FoodRequest.java`, `FoodResponse.java`, `FoodOwner.java`, `FoodListScope.java`, `FoodPage.java`; `nutrition/repository/FoodListQuery.java`; `nutrition/service/FoodService.java`; `nutrition/controller/FoodController.java`; test `backend/src/test/java/com/anafitlab/backend/nutrition/FoodsTest.java`
- Modify: `common/security/SecurityConfig.java` (`requestMatchers(API + "/foods", API + "/foods/**").hasAnyRole("COACH", "CLIENT")`), `messages.properties`, `messages_ro.properties`

**Interfaces:**
- Consumes: `Food`, `FoodSource`, `FoodRepository` (Task 2); `ClientAccessPolicy.requireReadAccess`, `CoachClientRepository.findCurrentByClientId` (returns the ACTIVE or PAUSED link); `LikePatterns.contains`; `FieldValidationException.of(field, code)`; `ApiException(HttpStatus, code)`.
- Produces:
  - `record FoodRequest(String name, BigDecimal kcal100g, BigDecimal protein100g, BigDecimal carbs100g, BigDecimal fat100g, BigDecimal fibre100g, String portionName, BigDecimal portionG)` with bean validation from Global Constraints.
  - `record FoodResponse(UUID id, String name, BigDecimal kcal100g, BigDecimal protein100g, BigDecimal carbs100g, BigDecimal fat100g, BigDecimal fibre100g, String portionName, BigDecimal portionG, FoodOwner owner, Instant createdAt, Instant updatedAt)`, `static FoodResponse of(Food food, FoodOwner owner)`.
  - `FoodListQuery`: `record Row(UUID id, String name, BigDecimal kcal100g, BigDecimal protein100g, BigDecimal carbs100g, BigDecimal fat100g, BigDecimal fibre100g, String portionName, BigDecimal portionG, UUID ownerId, Instant createdAt, Instant updatedAt)`, `record Result(List<Row> rows, long total)`, `Result find(Set<UUID> ownerIds, String search, int page, int size)`: rows of `food` with `owner_id IN (:ownerIds) AND deleted_at IS NULL`, ordering as in Task 1. `FoodResponse` gets a second factory `of(Row row, FoodOwner owner)`.
  - `FoodService`: `FoodPage list(CurrentUser, String q, UUID clientId, FoodListScope scope, int page, int size)`, `FoodResponse create(CurrentUser, FoodRequest)`, `FoodResponse update(CurrentUser, UUID id, FoodRequest)`, `void delete(CurrentUser, UUID id)`.

Behaviour:
- `list` builds the owner set: caller's id; with `scope = ALL`, a CLIENT adds their current coach's id (if any), and a COACH with `clientId` adds that client after `requireReadAccess`. A CLIENT passing `clientId` goes through the same `requireReadAccess`, so only their own id passes. `owner` in each item: caller's id → `OWN`; otherwise the role of the owner relative to the caller (`COACH` for a client, `CLIENT` for a coach).
- `create`: `source` = `COACH` or `CLIENT` from the caller's role, `ownerId` = caller.
- Cross-field checks in the service before saving: macro sum > 100 → `MACROS_OVER_100` on `fat100g`; portion half missing → `REQUIRED` on the missing field.
- `delete` of a CLIENT food: `foods.delete(food); foods.flush();` and translate `DataIntegrityViolationException` to 409 `FOOD_IN_USE`. In 5a nothing references `food` yet; 6b adds the test with a meal item.

- [ ] **Step 1: Failing tests** in `FoodsTest` (MockMvc, `TestFixtures`):
  - `requiresAuthentication` (401), `adminForbidden` (403 on GET and POST).
  - `coachCreatesFood` (201; body echoes values; `owner` = `OWN`; DB row has `source = COACH`), `clientCreatesFood` (`source = CLIENT`).
  - `roundsToOneDecimal` (`protein100g: 12.85` → `12.9` in response and DB).
  - `validationCodes` (blank name `REQUIRED`; 121-char name `TOO_LONG`; `kcal100g: 900.1` `OUT_OF_RANGE`; missing `fat100g` `REQUIRED`; `portionName` without `portionG` → `REQUIRED` on `portionG`; `portionG` without `portionName` → `REQUIRED` on `portionName`).
  - `macrosOver100Refused` (60 / 30 / 15 → 400 `VALIDATION_FAILED`, field `fat100g`, code `MACROS_OVER_100`).
  - `clientSeesOwnAndCoachFoods` (ACTIVE link; client list has own `OWN` + coach's `COACH`; another coach's food absent), `pausedCoachFoodsStillVisible`, `endedRelationshipHidesCoachFoods`.
  - `scopeMineReturnsOnlyOwn` (client with coach, `scope=MINE` → only own).
  - `coachSeesOwnFoods` (no client foods without `clientId`), `coachWithClientIdSeesClientFoods` (`owner` = `CLIENT`), `endedCoachCannotListClientFoods` (404 `CLIENT_NOT_FOUND`), `strangerCoachCannotListClientFoods` (404).
  - `searchIsCaseInsensitiveContains` ("OAT" finds "Rolled oats"), `searchEscapesLikeCharacters` ("50%" matches "Cocoa 50%" only, not "Cocoa 500"), `orderNewestFirstWithoutQuery`, `orderByNameWithQuery`, `pagination` (25 foods, `size=20` → 20 items, `totalItems` 25, `totalPages` 2).
  - `onlyOwnerUpdates` (coach's food, PUT by the client → 404 `FOOD_NOT_FOUND`; by another coach → 404), `ownerUpdates` (200, values changed).
  - `coachDeleteIsSoft` (204; row kept with `deleted_at`; gone from coach and client lists; PUT and DELETE again → 404).
  - `clientDeleteIsHard` (204; row gone), `clientCannotDeleteCoachFood` (404).
- [ ] **Step 2:** `cd backend && ./mvnw test -Dtest=FoodsTest` → FAIL.
- [ ] **Step 3:** DTOs, query, service, controller, security matcher, messages (Global Constraints texts).
- [ ] **Step 4:** `./mvnw test -Dtest=FoodsTest` PASS; full `./mvnw test` PASS (incl. `OpenApiContractCoverageTest`).
- [ ] **Step 5:** Commit `feat(backend): food endpoints`.

### Task 4: App shared nutrition pieces

**Files:**
- Create: `app/lib/features/nutrition/foods/foods_repository.dart`, `food_list_query.dart`, `nutrition_format.dart`, `food_form_dialog.dart`, `food_tile.dart`; tests `app/test/features/nutrition/nutrition_format_test.dart`, `food_form_dialog_test.dart`
- Modify: `app/lib/core/l10n/app_en.arb`, `app_ro.arb` (+ `flutter gen-l10n`), `app/lib/core/errors/error_messages.dart`

**Interfaces:**
- Consumes: generated `listFoods`, `createFood`, `updateFood`, `deleteFood`, `Food`, `FoodRequest`, `FoodPage`, `FoodListScope`, `FoodOwner`; `apiCall`, `ApiError`; `parseDecimal`; `showConfirmDialog`.
- Produces:
  - `class FoodListQuery { final String search; final int page; final String? clientId; final FoodListScope scope; static const pageSize = 20; }` (value equality, as `ExerciseListQuery`).
  - `FoodsRepository` with `Future<FoodPage> list(FoodListQuery)`, `Future<Food> create(FoodRequest)`, `Future<Food> update(String id, FoodRequest)`, `Future<void> delete(String id)`; `foodsRepositoryProvider`; `foodListProvider` (`FutureProvider.autoDispose.family<FoodPage, FoodListQuery>`, no retry).
  - `nutrition_format.dart`: `NumberFormat nutritionNumber(BuildContext)` (locale, 0–1 decimals); `String macroLine(AppLocalizations l, NumberFormat n, {required double protein, required double carbs, required double fat, double? fibre})` → EN "P 12.8g C 15.9g F 8.6g Fib 2.7g", RO "P 12,8g C 15,9g G 8,6g Fib 2,7g", fibre part omitted when null; `String portionLabel(NumberFormat n, String name, double grams)` → "1 bar = 50 g" (the name as the owner typed it, in both languages).
  - `Future<Food?> showFoodFormDialog(BuildContext, {Food? initial})`: fields Name, kcal, Protein, Carbs, Fat, Fibre (optional), Portion name + Portion grams (optional, one row); client-side checks mirror Global Constraints (incl. `MACROS_OVER_100` under Fat and portion both-or-neither); server field errors shown under their fields, other errors in a `FormErrorBanner`; saves through `FoodsRepository` and pops the saved `Food`.
  - `FoodTile({required Food food, VoidCallback? onTap, Widget? trailing, bool showOwner = false})`: name; "per 100 g · 389 kcal" + `macroLine`; `portionLabel` when set; owner chip ("Coach" / "Client") when `showOwner` and `owner != OWN`.
- Strings (EN / RO): `foodsTitle` "Foods" / "Alimente"; `myFoodsTitle` "My foods" / "Alimentele mele"; `foodNew` "New food" / "Aliment nou"; `foodEdit` "Edit food" / "Editează alimentul"; `foodName` "Name" / "Nume"; `foodPer100g` "per 100 g" / "la 100 g"; `foodKcal` "Calories (kcal)" / "Calorii (kcal)"; `foodProtein` "Protein (g)" / "Proteine (g)"; `foodCarbs` "Carbs (g)" / "Carbohidrați (g)"; `foodFat` "Fat (g)" / "Grăsimi (g)"; `foodFibre` "Fibre (g, optional)" / "Fibre (g, opțional)"; `foodPortionName` "Portion name (optional)" / "Nume porție (opțional)"; `foodPortionHint` "e.g. bar, egg, slice" / "ex. baton, ou, felie"; `foodPortionGrams` "Grams per portion" / "Grame per porție"; `foodDelete` "Delete food" / "Șterge alimentul"; `foodDeleteConfirm` "Delete {name}?" / "Ștergi {name}?"; `foodOwnerCoach` "Coach" / "Coach"; `foodOwnerClient` "Client" / "Client"; `foodSearch` "Search foods" / "Caută alimente"; `foodsEmpty` "No foods yet. Add the foods you use most." / "Niciun aliment încă. Adaugă alimentele pe care le folosești cel mai des."; `foodsNoMatch` "No food matches your search." / "Niciun aliment nu se potrivește căutării."; `macroP` "P", `macroC` "C", `macroF` "F" / "G", `macroFib` "Fib"; plus the three error texts.

- [ ] **Step 1: Failing tests:** `nutrition_format_test.dart`: `formatsRomanianComma` (RO `macroLine` 12.8 / 15.9 / 8.6 / 2.7 → "P 12,8g C 15,9g G 8,6g Fib 2,7g"), `formatsEnglish`, `omitsMissingFibre`, `portionLabelFormat` (`portionLabel(n, 'bar', 50)` → "1 bar = 50 g"). `food_form_dialog_test.dart`: `formAcceptsDecimalComma` (RO, protein "12,85" → request body `protein100g: 12.85`), `formRefusesMacrosOver100` (no request sent, error under Fat), `formNeedsBothPortionFields`, `formShowsServerFieldError` (400 `OUT_OF_RANGE` on `kcal100g` shown under kcal), `editPrefillsAndPuts` (initial food → PUT `/foods/f1`).
- [ ] **Step 2:** `cd app && flutter test test/features/nutrition` → FAIL.
- [ ] **Step 3:** Implement; arb entries; `flutter gen-l10n`; error codes.
- [ ] **Step 4:** Same command PASS; `flutter analyze` clean; `flutter test` PASS.
- [ ] **Step 5:** Commit `feat(app): food form and nutrition formatting`.

### Task 5: Coach Nutrition section with Foods tab

**Files:**
- Create: `app/lib/features/nutrition/coach/nutrition_tabs.dart`, `coach_foods_page.dart`; test `app/test/features/nutrition/coach_foods_page_test.dart`
- Modify: `app/lib/core/routing/router.dart` (`Routes.coachNutrition = '/coach/nutrition'` redirecting to `Routes.coachFoods = '/coach/nutrition/foods'`; query `q`, `page`), `app/lib/features/coach/shell/coach_shell.dart` (the disabled Meal plans item becomes enabled **Nutrition**, `selected` on `location.startsWith(Routes.coachNutrition)`, `onTap` → `Routes.coachFoods`), arb files (`navNutrition` "Nutrition" / "Nutriție", `nutritionTabFoods` "Foods" / "Alimente"; remove `navMealPlans` if unused elsewhere), `app/test/features/coach/coach_shell_test.dart`

**Interfaces:**
- Consumes: Task 4 (`FoodsRepository`, `foodListProvider`, `FoodListQuery`, `showFoodFormDialog`, `FoodTile`).
- Produces: `NutritionTabs({required String location})` (5a: one tab, Foods; 5b adds Recipes, 6a Meal plans); `CoachFoodsPage({required FoodListQuery query})`.

Page as `ExercisesPage`: search field with the same debounce writing `q` to the URL, list of `FoodTile`s, pager, "New food" button, row tap → edit dialog, row menu → Delete with `showConfirmDialog`, then `ref.invalidate(foodListProvider)`. Empty state `foodsEmpty`, no match `foodsNoMatch`, error with Retry. Content column max width 720.

- [ ] **Step 1: Failing tests:** `coach_foods_page_test.dart`: `listsFoods` (two foods with macro lines), `searchUpdatesQuery` (typing "oat" → request `q=oat` after the debounce), `newFoodOpensDialogAndRefreshes`, `deleteAsksAndRefreshes` (confirm → DELETE `/foods/f1` then list reloaded), `showsEmptyState`. `coach_shell_test.dart`: `nutritionItemNavigatesToFoods`.
- [ ] **Step 2:** `cd app && flutter test test/features/nutrition test/features/coach/coach_shell_test.dart` → FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Same command PASS; `flutter analyze` clean; `flutter test` PASS.
- [ ] **Step 5:** Commit `feat(app): coach nutrition section with foods`.

### Task 6: Client Meals entry and My foods

**Files:**
- Create: `app/lib/features/nutrition/client/client_meals_page.dart`, `my_foods_page.dart`; test `app/test/features/nutrition/my_foods_page_test.dart`
- Modify: `app/lib/core/routing/router.dart` (`Routes.meals = '/meals'`, child `foods` → `Routes.myFoods = '/meals/foods'`), `app/lib/features/client/client_shell.dart` (destinations Home · Workouts · **Meals** (`Icons.restaurant_menu`) · Progress · Profile, on both the rail and the bottom bar), arb files (`clientNavMeals` "Meals" / "Mese", `mealsNoPlan` "Your meal plan will appear here once your coach assigns one." / "Planul tău alimentar va apărea aici după ce coach-ul ți-l atribuie."), client shell tests

**Interfaces:**
- Consumes: Task 4.
- Produces: `ClientMealsPage()` (5a: the `mealsNoPlan` message and an app-bar action "My foods" → `Routes.myFoods`; 6b replaces the body with the day screen); `MyFoodsPage()`.

My foods: search (debounced, local state), `scope: MINE` list of `FoodTile`s, "New food", tap → edit, menu → Delete with confirm; `FOOD_IN_USE` shown as a snackbar with its message, the list unchanged.

- [ ] **Step 1: Failing tests:** `my_foods_page_test.dart`: `listsOnlyOwnFoods` (request carries `scope=MINE`), `createsFood`, `deleteInUseShowsMessage` (409 `FOOD_IN_USE` → snackbar text), `deleteRefreshes`. Client shell test: `mealsDestinationBetweenWorkoutsAndProgress` (order and navigation to `/meals`), `mealsPageLinksToMyFoods`.
- [ ] **Step 2:** `cd app && flutter test test/features/nutrition test/features/client` → FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Same command PASS; `flutter analyze` clean; `flutter test` PASS.
- [ ] **Step 5:** Commit `feat(app): client meals entry and my foods`.

### Task 7: Verification

- [ ] **Step 1:** `cd backend && ./mvnw test` and `cd app && flutter analyze && flutter test`, all green; note the counts.
- [ ] **Step 2:** Start DB, backend (`local` profile) and Flutter web; the user checks in the browser: coach Nutrition → Foods (create with comma decimals, portion, search, edit, delete), client Meals → My foods (create, edit, delete, search; only the client's own foods are listed, the coach's foods show up in the add-food sheet in 6b), RO and EN, 390 px and desktop.
- [ ] **Step 3:** Append "Verification (date)" notes to this plan (counts, browser findings, rulings), commit `docs: nutrition foods verification notes`.

## Verification (2026-11-14)

- Executed subagent-driven, one commit (or fix commit) per task; final whole-branch review run before the browser check, its fix wave applied (27f5455, be22e0d) and re-reviewed 7/7.
- Head be22e0d: backend `./mvnw test` 660 tests, 0 failures, 0 errors; `flutter analyze` clean; `flutter test` 787 passed.
- Browser check by the user (local profile, Flutter web :5173): coach Nutrition → Foods and client Meals → My foods work as expected — "looks good".
- Rulings: `fibreKnown` dropped from `Food` (null `fibre100g` says the same); `scope=ALL|MINE` added to GET /foods; final review before the browser check.
- Parked (accepted): form rounding differs from HALF_UP only for negative input (rejected by the server anyway); the portion "Name" label repeats the food name label for screen readers; the macros error line is not announced as a field error.
- For 6b: `meal_item` / `meal_item_ingredient` food FKs must not be DEFERRABLE (or `FOOD_IN_USE` turns into a 500); decide what coach-account deletion does to coach foods used in clients' plans; extract a shared foods list view for the add-food picker.
- Follow-up agreed with the user: a separate food-library slice (≈150 built-in SYSTEM foods, RO + EN via `food_translation`, read-only + "Copy to my foods").
