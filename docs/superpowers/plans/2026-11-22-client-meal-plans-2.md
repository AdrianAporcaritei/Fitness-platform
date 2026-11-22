# Nutrition 6b-2 (edits in client meal plans) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The client edits their own meal plan to record what they actually eat:
- change grams, portions or servings;
- remove a planned item or ingredient, and restore it;
- add foods, recipes and recipe ingredients;
- create a new food on the way.

The coach sees every change as a marker ("~~150 g~~ 120 g", "Added by client", "Removed by client"). The coach edits today and future days, which also moves the planned values, and adds, renames and deletes meals. Old days are locked (`DAY_LOCKED`).

**Architecture:**
- **Data:** no migration. V20 already holds `original_*`, `added_by_client`, `is_removed`, `modified_by` and `modified_at`.
- **Backend:**
  - **Day response:** `ClientMealDay` gains `editable`. Items and ingredients gain their markers.
  - **Edit services:** one guard, `ClientMealEditGuard`, does access, lock and edit window for every edit. Two services apply the edits: `ClientMealItemService` for items and ingredients, and `ClientMealService` for meals.
  - **Every edit returns the edited day.** The app never does nutrition maths.
- **App:**
  - `MealDayScreen` gets an `asCoach` flag. It shows the markers and a lock note, opens an item edit sheet on tap, and offers **+ Add** on each meal: a two-tab picker (Foods | Recipes) plus **New food**.
  - The coach also gets meal add / edit / delete.

**Tech Stack:** Spring Boot 4.1.1 / Java 21, JPA, Testcontainers + MockMvc; Flutter web, Riverpod, go_router, swagger_parser/freezed generated client. No new dependencies.

**Spec:** `docs/superpowers/specs/2026-11-13-nutrition-meal-plans-design.md`: §3.4, §4 (servings rescaling), §5.4 day edits, §5.5, §5.6, §6, §7.1 client page markers, §7.2 items 4–5 and locked days, §8 6b tests. It is amended on 2026-11-17 (#48) and 2026-11-22 (#49). Domain model v0.25 (decision **#49**).

## Global Constraints

- **Branch:** `feature/client-meal-plans-2` from master, after the plan commit. **No migration.** If a task finds it needs one, stop and ask.
- **Contract and generated code:**
  - Contract first, in `docs/api/openapi.yaml`, tag `client-meal-plans`.
  - Regenerate with `cd app && dart run swagger_parser && dart run build_runner build -d`.
  - Never hand-edit or `dart format` `app/lib/core/api/generated/` or `app/lib/core/l10n/app_localizations*.dart`.
- **Backend packages:** `com.anafitlab.backend.nutrition` (controller / service / repository / dto); tests in `backend/src/test/java/com/anafitlab/backend/nutrition/`.
- **Client's today:** `ClientDates.today(AppUser)`. A day's date is `start_date + day_index`.
- **Edit window (spec §6), checked for every edit:**
  - the client edits a date ≥ today − 1;
  - the coach edits a date ≥ today;
  - otherwise 409 **`DAY_LOCKED`**.
- **Write access, in this order; the first failure answers:**
  1. `ClientAccessPolicy.requireWriteAccess(caller, clientId)` → 404 `CLIENT_NOT_FOUND`. A PAUSED coach fails here.
  2. Find the target row (item, ingredient, meal or day) in a plan of this client; for a COACH the plan's `coach_id` must also be the caller. Otherwise 404 `MEAL_ITEM_NOT_FOUND` (items and ingredients), `MEAL_NOT_FOUND` or `MEAL_DAY_NOT_FOUND`.
  3. Lock the plan row (`PESSIMISTIC_WRITE`) **before** loading the target entity. Resolve the plan id with a scalar JPQL query, then lock, then load. Two edits on one plan therefore run one after the other, and a recipe item's sum never reads stale ingredients.
  4. CLIENT only: their current link (`CoachClientRepository.findCurrentByClientId`) must be ACTIVE **and** belong to the plan's coach, else 409 `RELATIONSHIP_NOT_ACTIVE`. A previous coach's plan stays read-only.
  5. Edit window → 409 `DAY_LOCKED`.
- **`editable`** on `ClientMealDay` is the same predicate without throwing:
  - coach: `access.canWrite` and the plan is the caller's and date ≥ today;
  - client: steps 4 and 5 pass.
  - A day of an ENDED plan follows the same date rule.
- **Who changes what (spec §3.4, decision #49):**
  - **Client edit:** changes only the current values (`quantity_g`, `portion_count`, `servings`, `is_removed`, nutrient values). `original_*` stays.
  - **Coach edit on a planned row** (`added_by_client = false`): sets the current values and `original_*` to the same new values.
  - **Coach edit on a client-added row:** changes only the current values. The row stays `added_by_client = true` with `original_*` null.
  - **Client add:** `added_by_client = true` and `original_*` null. **Coach add:** `added_by_client = false` and `original_*` = the values.
  - Every edit sets `modified_by = caller` and `modified_at = clock.instant()` on the row it changes.
- **Remove and delete:**
  - **Client, `removed: true|false`:** allowed only on planned rows; on a client-added row → 400 field `removed` `NOT_ALLOWED`.
  - **Client, DELETE:** allowed only on client-added rows; on a planned row → 409 **`MEAL_ITEM_PLANNED`**.
  - **Coach:** never sends `removed` (400 field `removed` `NOT_ALLOWED`); deletes any row with DELETE.
- **Allowed content (decision #49):**
  - **Foods:** library (`SYSTEM`, no owner), the client's own foods, and the plan coach's live foods (`deleted_at` null).
  - **Recipes:** the plan coach's live recipes. A client may use only `SHARED_WITH_CLIENTS` ones.
  - Otherwise 400 field `foodId` `FOOD_NOT_ALLOWED`, or `recipeId` `RECIPE_NOT_ALLOWED`.
  - Editing the amount of a row whose food or recipe was deleted since is allowed: the values come from the food as it is now (spec §3.4 snapshots).
- **Limits (spec §5.6):**
  - 8 meals per day → 400 field `meals`.
  - 30 items per meal, removed ones counted → 400 field `items`.
  - 50 ingredients per item → 400 field `ingredients`.
  - Each with code `TOO_MANY`.
  - A new row's `position` = the current max + 1 (or 1).
- **Amounts:**
  - Ranges as `MealItemRequest`: grams 1–5000, portions 0.25–50, servings 0.25–20; scale them in the record's compact constructor as `MealItemRequest` does.
  - Grams or portions go through `FoodAmounts.grams`, with codes `ONE_AMOUNT`, `REQUIRED`, `NO_PORTION` and `OUT_OF_RANGE`.
  - A PATCH must carry exactly one field. Zero or several → 400 field `quantityG` code **`ONE_FIELD`**. A field that doesn't fit the kind (servings on FOOD, grams or portions on RECIPE) → 400 `NOT_ALLOWED` on that field.
- **Servings change (spec §4):**
  - Each non-removed ingredient: `q' = q × new / old`, scale 1 HALF_UP (`NutritionMath.rescale`), `portion_count` = null, values re-snapshotted from its food.
  - Removed ingredients keep their grams.
  - The item's values = the sum of its non-removed ingredients (`MealPlanCalculator.applyRecipeSum`).
  - A coach's servings change on a planned item also sets `original_servings` and, on every rescaled planned ingredient, `original_quantity_g = q'`.
- **Errors:**
  - New error codes: `DAY_LOCKED` (409), `MEAL_ITEM_NOT_FOUND` (404), `MEAL_NOT_FOUND` (404), `MEAL_ITEM_PLANNED` (409). New field code: `ONE_FIELD`.
  - Each gets texts in `messages.properties` / `messages_ro.properties` and `error_<CODE>` in both arb files. The error codes also get an entry in `app/lib/core/errors/error_messages.dart`; field codes follow the existing field-code pattern.
  - Texts (EN / RO):
    - `DAY_LOCKED`: "This day can no longer be changed." / "Această zi nu mai poate fi modificată."
    - `MEAL_ITEM_NOT_FOUND`: "This item no longer exists." / "Acest element nu mai există."
    - `MEAL_NOT_FOUND`: "This meal no longer exists." / "Această masă nu mai există."
    - `MEAL_ITEM_PLANNED`: "This is part of the plan. Remove it instead." / "Face parte din plan. Scoate-l în loc să-l ștergi."
    - `ONE_FIELD`: "Change one value at a time." / "Modifică o singură valoare odată."
  - **Reword** `RELATIONSHIP_NOT_ACTIVE` (it now covers meal plans too):
    - "Your coaching relationship is not active, so this can't be changed right now."
    - "Colaborarea cu antrenorul nu este activă, deci acest lucru nu poate fi modificat acum."
    - Fix any test that asserts the old text.
  - `FOOD_IN_USE` stays as it is: only client foods can hit it, and they live only in meal plans.
- **App:**
  - Romanian decimal comma via `nutritionNumber`; every new string in both arb files.
  - 390 px up to desktop; colours from `AppTokens`.
  - Reuse `FoodAmountInput`, `showFoodFormDialog`, `ItemTitle` / `ItemTag`, `showConfirmDialog`, `mealTypeLabel`, and the food and recipe pickers.
  - After every successful edit, call `ref.invalidate(mealDayRangeProvider)` (all weeks). The open sheet shows the returned day; closing it invalidates `clientMealDayProvider(key)`.
  - Errors show in a snackbar via `errorMessage`. On `DAY_LOCKED` or `MEAL_ITEM_NOT_FOUND`, close the sheet and invalidate the day.
- **Git and tests:**
  - Never `git add -A` / `git add .`. The untracked `docs/design/*` folders and the modified `app/test/core/validation/validators_test.dart` belong to the user: never stage them.
  - Commit trailer: `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
  - Backend: `cd backend && ./mvnw test` (Docker running). Task 1 may skip `OpenApiContractCoverageTest`; from Task 3 on, the full suite passes.
  - App: `flutter analyze` must be clean and `flutter test` must pass.

## Review Focus

1. **Edit windows in the client's timezone near midnight.** The client is in `Pacific/Auckland`, and UTC is still the day before:
   - the client edits their yesterday, and gets `DAY_LOCKED` the day before that;
   - the coach edits the client's today, and gets `DAY_LOCKED` on their yesterday;
   - `editable` agrees in each case.
   - Pinned by `editWindowsUseClientTimezone` (Task 2 for `editable`, Task 3 for writes).
2. **Who moves the planned values:**
   - a client grams change keeps `originalQuantityG`;
   - a coach change on the same item moves both;
   - a coach change on a client-added item keeps `addedByClient = true` and `originalQuantityG = null`.
   - Pinned by `clientAndCoachEditSemantics` (Task 3).
3. **Servings rescale with a removed ingredient.** The removed ingredient keeps its grams and stays out of the item's values; the others scale by new/old and lose `portionCount`. Pinned by `servingsRescaleSkipsRemoved` (Task 3; the removal is set up with JDBC).
4. **Read-only plans:**
   - the client of a PAUSED link, or with a previous coach's plan → 409 `RELATIONSHIP_NOT_ACTIVE`;
   - a PAUSED coach → 404 `CLIENT_NOT_FOUND`;
   - `editable = false` in all three.
   - Pinned by `writeAccessRules` (Task 3) and `editableMatrix` (Task 2).
5. **Totals and food usage follow edits:**
   - after a removal and a grams change, the day totals and `GET …/meal-days` sum agree;
   - once the client deletes their added item, their food can be deleted (`FOOD_IN_USE` released).
   - Pinned by `totalsAndUsageFollowEdits` (Task 3).

---

### Task 1: Contract, messages and generated client

**Files:**
- Modify: `docs/api/openapi.yaml`, `backend/src/main/resources/messages.properties`, `messages_ro.properties`, `app/lib/core/l10n/app_en.arb`, `app_ro.arb`, `app/lib/core/errors/error_messages.dart`.
- Regenerate: `app/lib/core/api/generated/`, `app/lib/core/l10n/app_localizations*.dart`.
- Modify: the app test JSON builders that create `MealItem`, `MealItemIngredient` and `ClientMealDay` JSON, so the new required fields are present.

**Interfaces (Produces):**
- Schema changes:
  - `MealItem` + required `originalQuantityG`, `originalPortionCount`, `originalServings` (`[number, 'null']`, null = added by the client; always null in templates), `addedByClient` (boolean), `removed` (boolean).
  - `MealItemIngredient` + required `portionCount` (`[number,'null']`), `originalQuantityG` (`[number,'null']`), `addedByClient`, `removed`.
  - `ClientMealDay` + required `editable` (boolean).
- New request schemas:
  - `MealItemPatch {quantityG?, portionCount?, servings?, removed?}`;
  - `MealItemIngredientPatch {quantityG?, portionCount?, removed?}`;
  - `MealItemIngredientAdd {foodId, quantityG?, portionCount?}`;
  - `ClientMealRequest {mealType, name?, timeOfDay?}`;
  - adding an item reuses `MealItemRequest`.
- Operations (each 200 `ClientMealDay` unless noted; errors as Global Constraints):

  | operationId | Method + path | Who |
  |---|---|---|
  | `patchClientMealItem` | `PATCH /clients/{clientId}/meal-items/{id}` | COACH, CLIENT |
  | `deleteClientMealItem` | `DELETE /clients/{clientId}/meal-items/{id}` | COACH, CLIENT |
  | `addClientMealItem` | `POST /clients/{clientId}/meals/{mealId}/items` → 201 | COACH, CLIENT |
  | `patchClientMealItemIngredient` | `PATCH /clients/{clientId}/meal-item-ingredients/{id}` | COACH, CLIENT |
  | `deleteClientMealItemIngredient` | `DELETE /clients/{clientId}/meal-item-ingredients/{id}` | COACH, CLIENT |
  | `addClientMealItemIngredient` | `POST /clients/{clientId}/meal-items/{id}/ingredients` → 201 | COACH, CLIENT |
  | `addClientMeal` | `POST /clients/{clientId}/meal-days/{date}/meals` → 201 | COACH |
  | `updateClientMeal` | `PATCH /clients/{clientId}/meals/{id}` | COACH |
  | `deleteClientMeal` | `DELETE /clients/{clientId}/meals/{id}` | COACH |

  `{date}` uses the same `string` + `yyyy-MM-dd` pattern as `getClientMealDay`.

- [ ] **Step 1:** Write the contract, the messages and the arb texts. The new codes come from Global Constraints; also reword `RELATIONSHIP_NOT_ACTIVE`.
- [ ] **Step 2:** Regenerate the client. Update the app test JSON builders, giving the new fields `addedByClient: false`, `removed: false`, `editable: false` and the original values equal to the current ones.
- [ ] **Step 3:** `flutter analyze` clean, `flutter test` PASS; `./mvnw test -Dtest='!OpenApiContractCoverageTest'` PASS. Fix any test that asserts the old `RELATIONSHIP_NOT_ACTIVE` text.
- [ ] **Step 4:** Commit `feat(api): client meal plan edits contract (6b-2)`, then `chore(app): regenerate API client` for the generated files.

### Task 2: Day response markers, `editable` and food owners

**Files:**
- Create: `nutrition/service/ClientMealEditGuard.java`.
- Modify: `dto/MealItemResponse.java`, `dto/MealItemIngredientResponse.java`, `dto/ClientMealDayResponse.java`, `dto/FoodOwner.java`, `service/MealPlanResponses.java`, `service/ClientMealDayService.java`.
- Test: `ClientMealDaysTest` (extend).

**Interfaces (Produces):**
- `FoodOwner.relativeTo(boolean library, UUID ownerId, UUID callerId, UUID clientId)` returns, in this order: LIBRARY; OWN when owner = caller; CLIENT when `clientId != null` and owner = clientId; otherwise COACH.
  - Templates pass `clientId = null`. Keep the 3-argument overload delegating with null.
- `MealPlanResponses.meals(MealPlanDay day, String language, UUID callerId, UUID clientId)` fills the new fields from the entities.
- `ClientMealEditGuard`, a `@Component`:
  - `boolean canEdit(CurrentUser caller, MealPlan plan, LocalDate date, LocalDate today)`: the predicate under "`editable`".
  - `MealPlan lockForEdit(CurrentUser caller, UUID clientId, UUID planId, LocalDate date)`: steps 1 and 3–5. Step 2 lives in each service's lookup.
  - New repository methods:
    - `MealPlanRepository.findForUpdateByIdAndClientId(UUID, UUID)` with `@Lock(PESSIMISTIC_WRITE)`;
    - in `MealPlanDayRepository` or a new `ClientMealLookupRepository`, scalar JPQL lookups returning `Optional<UUID>` plan ids: `planIdOfItem(itemId, clientId)`, `planIdOfIngredient(ingredientId, clientId)`, `planIdOfMeal(mealId, clientId)`.

- [ ] **Step 1: Failing tests in `ClientMealDaysTest`:**
  - `dayShowsMarkers`: after JDBC sets an item to `quantity_g = 120` (original 150), `is_removed` on another, and adds a client-added row, `GET …/meal-days/{date}` has `originalQuantityG = 150.0`, `quantityG = 120.0`, `removed = true`, `addedByClient = true`. Removed rows stay out of `totals`.
  - `editableMatrix`, with the client in Europe/Bucharest on 2026-11-18:
    - client: 17th `true`, 16th `false`, 18th and later `true`;
    - coach: 18th `true`, 17th `false`;
    - PAUSED link → `false` for both;
    - a client whose current coach differs from the plan's coach → `false`.
  - `editWindowsUseClientTimezone` (editable half): the client is in `Pacific/Auckland` at `2026-11-17T12:00:00Z` (their 18th). The client's 17th is editable and their 16th is not; the coach's 18th is editable and their 17th is not.
  - `foodOwnerCLIENT`: a client food in the client's plan reads `CLIENT` for the coach and `OWN` for the client; the coach's food reads `COACH` for the client.
- [ ] **Step 2:** Run → FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Full `./mvnw test` → PASS. Template responses are unchanged apart from the new fields.
- [ ] **Step 5:** Commit `feat(backend): client meal day markers and editable flag`.

### Task 3: Item edits (patch, add, delete) with servings rescale

**Files:**
- Create:
  - `nutrition/service/ClientMealItemService.java`;
  - `nutrition/controller/ClientMealEditController.java`, which holds all nine operations from Task 1 and is extended in Tasks 4 and 5;
  - `dto/MealItemPatchRequest.java`.
- Modify:
  - `service/NutritionMath.java` (+ `rescale`);
  - `service/MealPlanCalculator.java` (+ `applyRecipeSum(MealItem)`);
  - `service/MealPlanContentValidator.java`: make one item's resolution public as `ResolvedItem resolveItem(MealItemRequest, Map<UUID,Food>, Set<UUID>, Map<UUID,Recipe>, Set<UUID>)`, with bare field names (`foodId`, `quantityG`, …);
  - `common/security/SecurityConfig.java`.
- Test: `ClientMealItemEditsTest` (new; copy the helpers of `ClientMealDaysTest`), `NutritionMathTest` (extend).

**Interfaces:**
- Consumes: `ClientMealEditGuard` and the lookups from Task 2; `MealPlanCalculator.snapshotFood` / `snapshotRecipe`; `FoodAmounts.grams`.
- Produces:
  - `NutritionMath.rescale(BigDecimal grams, BigDecimal newServings, BigDecimal oldServings) → BigDecimal`, scale 1 HALF_UP.
  - `MealPlanCalculator.applyRecipeSum(MealItem)`: sets the item's values to the sum of its non-removed ingredients.
  - `ClientMealItemService`: `patchItem`, `addItem`, `deleteItem` with `(CurrentUser caller, UUID clientId, UUID id, <request>, String language) → ClientMealDayResponse`. Each returns the edited day through `ClientMealDayService.day(caller, clientId, date, language)` after a flush.
  - `ClientMealItemService.allowedFoods(MealPlan plan, Role callerRole, Collection<Food> loaded) → Set<UUID>` and `allowedRecipes(...)`, for the rules in "Allowed content". Task 4 reuses them.
- Security matchers:
  - `POST /clients/*/meal-days/*/meals`, `PATCH /clients/*/meals/*` and `DELETE /clients/*/meals/*` → COACH;
  - `/clients/*/meal-items/**`, `/clients/*/meal-item-ingredients/**` and `POST /clients/*/meals/*/items` → COACH or CLIENT.
  - Mind matcher order: the `/meals/*/items` rule comes before the coach-only `/meals/*` rules.

- [ ] **Step 1: Failing tests.**
  - `NutritionMathTest.rescale`: 150 g from 2 to 3 servings → 225.0; 33.3 from 3 to 1 → 11.1.
  - `ClientMealItemEditsTest`:
    - `clientAndCoachEditSemantics` (Review Focus 2): also check the snapshot values, e.g. 120 g of a 250 kcal/100 g food → `kcal = 300.0`.
    - `patchPortionsAndValidation`: `portionCount` on a food without a portion → `NO_PORTION`; two fields → `ONE_FIELD`; `servings` on a FOOD item → `NOT_ALLOWED`; `quantityG` 0 → `OUT_OF_RANGE`.
    - `servingsRescaleSkipsRemoved` (Review Focus 3). Also: a coach servings change sets `originalServings` and the rescaled ingredients' `originalQuantityG`.
    - `removeAndRestore`:
      - the client removes a planned item, and day totals drop by its values;
      - `removed:false` restores it;
      - `removed` on a client-added item → `NOT_ALLOWED`;
      - the coach sending `removed` → `NOT_ALLOWED`.
    - `addItems`:
      - the client adds their own food, a library food and a shared coach recipe (201, `addedByClient`, originals null, ingredients copied);
      - a PRIVATE coach recipe → `RECIPE_NOT_ALLOWED`;
      - another coach's food → `FOOD_NOT_ALLOWED`;
      - the coach adds a food (originals = values, `addedByClient = false`);
      - the 31st item → `items` `TOO_MANY`.
    - `deleteItems`: the client deletes a client-added item (200); the client deleting a planned item → 409 `MEAL_ITEM_PLANNED`; the coach deletes a planned item.
    - `editWindowsUseClientTimezone` (write half, Review Focus 1).
    - `writeAccessRules` (Review Focus 4). Also:
      - another client's item id → 404 `MEAL_ITEM_NOT_FOUND`;
      - ADMIN → 403;
      - a coach editing a plan of the client made by another coach → 404 `MEAL_ITEM_NOT_FOUND`.
    - `totalsAndUsageFollowEdits` (Review Focus 5).
- [ ] **Step 2:** Run → FAIL.
- [ ] **Step 3:** Implement. One transaction per call: guard, then lookup, then change, then flush, then `day(...)`.
- [ ] **Step 4:** Full `./mvnw test` → PASS.
- [ ] **Step 5:** Commit `feat(backend): edit items in client meal plans`.

### Task 4: Ingredient edits

**Files:**
- Modify: `ClientMealItemService` (+ `patchIngredient`, `addIngredient`, `deleteIngredient`) and `ClientMealEditController`.
- Create: `dto/MealItemIngredientPatchRequest.java`, `dto/MealItemIngredientAddRequest.java`.
- Test: `ClientMealIngredientEditsTest` (new).

**Interfaces:**
- Consumes: Task 3's guard flow, `allowedFoods`, `applyRecipeSum`, `FoodAmounts.grams`.
- Produces: the three methods, same shape as Task 3.
- Rules:
  - An ingredient's grams and nutrient values come from its food (`NutritionMath.forFood`).
  - After every ingredient change the parent item gets `applyRecipeSum`.
  - Only RECIPE items take ingredients. Adding one to a FOOD item → 404 `MEAL_ITEM_NOT_FOUND`.

- [ ] **Step 1: Failing tests:**
  - `clientChangesIngredient`: grams change, then the item's values = the sum of non-removed ingredients, and `originalQuantityG` is kept.
  - `coachChangesIngredient`: the coach moves both values on a planned ingredient; on a client-added one, only the current value.
  - `removeRestoreDeleteIngredient`: the same rules as items, including `MEAL_ITEM_PLANNED`.
  - `addIngredient`:
    - the client adds a library food in portions (grams = portion × count, `addedByClient`);
    - a disallowed food → `FOOD_NOT_ALLOWED`;
    - the 51st → `ingredients` `TOO_MANY`;
    - adding to a FOOD item → 404.
  - `ingredientEditLocked`: a locked day → `DAY_LOCKED`.
- [ ] **Step 2:** Run → FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Full `./mvnw test` → PASS.
- [ ] **Step 5:** Commit `feat(backend): edit recipe ingredients in client meal plans`.

### Task 5: Coach meal management

**Files:**
- Create: `nutrition/service/ClientMealService.java`, `dto/ClientMealRequest.java` (`mealType` required; `name` ≤ 60, blank → null; `timeOfDay` HH:mm, as `MealRequest` without items).
- Modify: `ClientMealEditController`.
- Test: `ClientMealsEditTest` (new).

**Interfaces:**
- Produces:
  - `ClientMealService.addMeal(CurrentUser coach, UUID clientId, LocalDate date, ClientMealRequest, String language)`: day of a plan of this coach on that date, else 404 `MEAL_DAY_NOT_FOUND`; the 9th meal → `meals` `TOO_MANY`.
  - `updateMeal(coach, clientId, UUID mealId, ClientMealRequest, language)`: replaces type, name and time.
  - `deleteMeal(coach, clientId, UUID mealId, language)`: removes the meal with all its items, including client-added ones.
  - All three return `ClientMealDayResponse` and go through the guard (edit window: coach).

- [ ] **Step 1: Failing tests:**
  - `addUpdateDeleteMeal`: the new meal appears last with no items; update changes type, name and time; delete drops its items from the totals.
  - `mealLimitsAndLocks`: the 9th meal → `TOO_MANY`; yesterday → `DAY_LOCKED`; a date with no plan → 404 `MEAL_DAY_NOT_FOUND`.
  - `clientCannotManageMeals`: the client on all three → 403.
  - `pausedCoachCannot`: PAUSED → 404 `CLIENT_NOT_FOUND`.
- [ ] **Step 2:** Run → FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Full `./mvnw test` → PASS. `OpenApiContractCoverageTest` sees all nine operations.
- [ ] **Step 5:** Commit `feat(backend): coach manages meals in client meal plans`.

### Task 6: App: repository, markers and lock note

**Files:**
- Modify:
  - `client_plans/client_meal_plans_repository.dart` (+ edit methods);
  - `client_plans/meal_day_screen.dart` (+ `asCoach`, lock note, `editable` plumbing);
  - `client_plans/client_meal_card.dart` (markers, tap callback);
  - `meal_plans/meal_day_view.dart` (`MealItemIngredientsList` + `showChanges`);
  - `client/client_meals_page.dart` and `coach/coach_client_meals_page.dart` (pass `asCoach`).
- Test: `client_meal_card_test.dart`, `client_meal_day_screen_test.dart`, `client_meal_plans_repository_test.dart` (extend).

**Interfaces (Produces):**
- `ClientMealPlansRepository` methods, each `Future<ClientMealDay>`:
  - `patchItem(clientId, itemId, MealItemPatch)`, `addItem(clientId, mealId, MealItemRequest)`, `deleteItem(clientId, itemId)`;
  - `patchIngredient(clientId, id, MealItemIngredientPatch)`, `addIngredient(clientId, itemId, MealItemIngredientAdd)`, `deleteIngredient(clientId, id)`;
  - `addMeal(clientId, DateTime date, ClientMealRequest)`, `updateMeal(clientId, mealId, ClientMealRequest)`, `deleteMeal(clientId, mealId)`.
- `MealDayScreen({…, required bool asCoach})`.
- `ClientMealCard({required Meal meal, required bool asCoach, ValueChanged<MealItem>? onItemTap, VoidCallback? onAdd, Widget? menu})`: null callbacks mean read-only.
- Markers on items and ingredients:
  - **Changed amount:** the planned amount struck through, then the current amount.
    - FOOD: `originalQuantityG != quantityG` or `originalPortionCount != portionCount`; the planned amount is formatted like `mealItemAmount`.
    - RECIPE: `originalServings != servings`.
    - Ingredient: `originalQuantityG != quantityG`.
  - **Added:** tag "Added by client" (coach view) or "Added by you" (client view).
  - **Removed:** the row dimmed (opacity 0.5) with its name struck through, and a tag: "Removed by client" (coach view) or "Removed" (client view).
- **Lock note:** when `!editable`, a muted line with a lock icon under the summary: "This day can't be changed." / "Această zi nu mai poate fi modificată."

- [ ] **Step 1: Failing widget tests:**
  - the marker cases above, for both views;
  - the lock note shown only when `editable` is false;
  - item taps call `onItemTap` only when editable;
  - the repository sends the right method and path for three of the nine operations, using the `FakeApi` support.
- [ ] **Step 2:** Run → FAIL.
- [ ] **Step 3:** Implement. Removed rows stay in the card but don't count; the totals come from the server.
- [ ] **Step 4:** `flutter analyze` clean, `flutter test` PASS.
- [ ] **Step 5:** Commit `feat(app): meal plan change markers and locked days`.

### Task 7: App: item edit sheet

**Files:**
- Create: `client_plans/meal_item_sheet.dart`, `client_plans/amount_dialog.dart`.
- Modify: `meal_day_screen.dart` (opens the sheet).
- Test: `meal_item_sheet_test.dart` (new).

**Interfaces:**
- Consumes: the Task 6 repository methods; `FoodAmountInput`; `showFoodPickerSheet` (Task 8 adds a `clientId` argument; until then call it without one).
- Produces:
  - `Future<void> showMealItemSheet(BuildContext context, {required String clientId, required DateTime date, required String itemId, required bool asCoach})`. The sheet reads its item from the latest day it holds: the first from `clientMealDayProvider`, then each response.
  - `Future<({double? quantityG, double? portionCount})?> showFoodAmountDialog(BuildContext, {required String foodName, String? portionName, double? portionG})`: prefilled with 1 portion when the food has one, else 100 g.
  - `Future<double?> showServingsDialog(BuildContext)`: prefilled with 1.
- Sheet content:
  - **FOOD item:** `FoodAmountInput` plus **Save**, which sends grams or portions.
  - **RECIPE item:** a servings field plus **Save**. Then one row per ingredient:
    - an amount field saved on submit or blur when it changed;
    - a remove switch (client, planned) or a delete icon (client-added, or coach);
    - **+ Ingredient**, which opens the food picker, then the amount dialog, then `addIngredient`.
  - **Footer:**
    - **Remove from meal** (client, planned, not removed) sends `removed:true`;
    - **Put back** (client, removed) sends `removed:false`;
    - **Delete** (client-added, or coach) confirms, then deletes.
    - Delete and remove close the sheet.

- [ ] **Step 1: Failing widget tests:**
  - FOOD grams save sends `PATCH {quantityG: 120}`, and the sheet shows the returned kcal;
  - portions save sends `{portionCount: 2}`;
  - recipe servings save;
  - an ingredient grams change sends `patchIngredient`;
  - the ingredient remove switch;
  - + Ingredient flow (picker stubbed);
  - the footer buttons per role and row state;
  - a `DAY_LOCKED` response closes the sheet, shows the message and invalidates the day.
- [ ] **Step 2:** Run → FAIL.
- [ ] **Step 3:** Implement. The full-height sheet on phones and the dialog-sized one on wide screens follow `showPickerSheet`'s breakpoint.
- [ ] **Step 4:** `flutter analyze` clean, `flutter test` PASS.
- [ ] **Step 5:** Commit `feat(app): edit sheet for client meal plan items`.

### Task 8: App: add to meal (Foods | Recipes | New food)

**Files:**
- Create: `client_plans/add_to_meal_sheet.dart`.
- Modify:
  - `foods/food_picker_sheet.dart` and `recipes/recipe_picker_sheet.dart`: extract the private pickers into public `FoodPickerList({String? clientId, required ValueChanged<Food> onPick, Widget? action})` and `RecipePickerList({required ValueChanged<RecipeSummary> onPick})`. `showFoodPickerSheet(context, {String? clientId})` and `showRecipePickerSheet` keep working on top of them.
  - `meal_day_screen.dart`: the **+ Add** button on each editable meal card.
- Test: `add_to_meal_sheet_test.dart` (new); the existing picker tests keep passing.

**Interfaces:**
- Produces:
  - `sealed class AddChoice` with `AddFood(Food food)` and `AddRecipe(RecipeSummary recipe)`;
  - `Future<AddChoice?> showAddToMealSheet(BuildContext, {String? clientId})`: two tabs, Foods and Recipes. **New food** (in the Foods tab's `action` slot) opens `showFoodFormDialog`, and the created food comes back as `AddFood`.
- The coach passes `clientId`, so the client's foods appear (scope All).
- After a choice: a food goes through `showFoodAmountDialog`, then `addItem(FOOD)`; a recipe goes through `showServingsDialog`, then `addItem(RECIPE)`.

- [ ] **Step 1: Failing widget tests:**
  - the Foods tab lists foods with owner tags; picking one returns `AddFood`;
  - the Recipes tab returns `AddRecipe`;
  - New food creates a food (POST /foods stubbed) and returns it;
  - the coach's food query carries `clientId`;
  - the full add flow from the day screen sends `POST …/meals/{id}/items` with the dialog's amount;
  - `items` `TOO_MANY` shows in a snackbar.
- [ ] **Step 2:** Run → FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** `flutter analyze` clean, `flutter test` PASS.
- [ ] **Step 5:** Commit `feat(app): add foods and recipes to client meal plans`.

### Task 9: App: coach meal management

**Files:**
- Create: `client_plans/meal_details_dialog.dart`.
- Modify: `meal_day_screen.dart`, `client_meal_card.dart` (`menu` slot).
- Test: `client_meal_day_screen_test.dart` (extend).

**Interfaces:**
- Produces: `Future<ClientMealRequest?> showMealDetailsDialog(BuildContext, {Meal? initial})`, with type (`mealTypeLabel`), an optional name ≤ 60 and an optional time.
- When `asCoach && editable`:
  - an **Add meal** button under the last meal calls `addMeal`;
  - each card's menu has **Edit**, which calls `updateMeal`, and **Delete**, which confirms (naming the meal) and then calls `deleteMeal`.
- The client never sees these controls.

- [ ] **Step 1: Failing widget tests:**
  - add, edit and delete send the right requests and refresh;
  - the controls are hidden for the client and on locked days;
  - name over 60 → field error in the dialog.
- [ ] **Step 2:** Run → FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** `flutter analyze` clean, `flutter test` PASS.
- [ ] **Step 5:** Commit `feat(app): coach adds and edits meals in client plans`.

### Task 10: Verification

- [x] **Step 1:** `cd backend && ./mvnw test` and `cd app && flutter analyze && flutter test`. All green; note the counts.
- [x] **Step 2:** Restart the backend (`local` profile) and Flutter web. The user checks in the browser:
  - **As the client, today:**
    - change grams, and switch to portions;
    - remove a planned item, then put it back;
    - change a recipe's servings, change one ingredient's grams, remove one ingredient, add one;
    - add their own food, a library food and a shared recipe;
    - **New food** from the add sheet;
    - delete an item they added.
  - **As the client, other days:** yesterday is editable; the day before shows the lock note.
  - **As the coach**, on the client's day:
    - the markers show;
    - edit today: the client's change disappears into the plan;
    - add, rename and delete a meal;
    - yesterday is locked.
  - Do all of this in RO and EN, at 390 px and on desktop.
- [x] **Step 3:** Append "Verification (date)" notes to this plan (counts, browser findings, rulings), then commit `docs: client meal plans 6b-2 verification notes`.

## Verification (2026-11-22)

- Executed subagent-driven. One task needed a fix round: Task 7 (67b226f). The sheet's error snackbar went to the page behind a full-height sheet; Delete closed the sheet twice; a follow-up tap was dropped while a save ran; and the week totals went stale after a close.
- The final whole-branch review found no Critical issues and two Important ones, both in the item sheet:
  - field errors (`VALIDATION_FAILED`) showed the generic message;
  - an ingredient save on blur while the sheet closed raced the reload of the day.
- Fix wave 5182d90 fixed both, plus four minors: a Javadoc on the wrong constant, Enter sending the PATCH twice, a missing message for an invalid ingredient amount, and an unknown meal type in the dialog. The re-review marked all six addressed.
- Head 5182d90: backend `./mvnw test` 839 tests, 0 failures, 0 errors. `flutter analyze` is clean, and `flutter test` 1028 passed.
- Browser: the backend (local profile) and Flutter web (:5173) were restarted. The user checked the client and coach flows and said "looks good, let's continue".
- **Rulings:**
  - **Edit guard:** `requireWriteAccess`, then a scalar plan-id lookup, then `lock`, then load the row, then `checkWindow`; `canEdit` gives `editable`. This replaces `lockForEdit`.
  - **Unknown food or recipe ids** when adding answer 400 `FOOD_NOT_ALLOWED` / `RECIPE_NOT_ALLOWED`, as the 6a day save does. The 404s were removed from the contract.
  - **Recipe ingredients** take the item's markers: a client-added recipe brings client-added ingredients. A coach-added ingredient on a client-added recipe stays planned.
  - **`allowedFoods`** has no role parameter.
  - **Servings rescale over the 100000 g column limit** → 400 `servings` `OUT_OF_RANGE`.
  - **An ingredient added to a FOOD item** → 404 after the window check.
  - **Recipe item tap:** on an editable day, tapping the title opens the sheet, and the chevron still expands it.
  - **Ingredients in the sheet** are edited in grams only; adding one accepts portions.
  - **Coach "+ Ingredient":** the picker gets the coach's client id, so it shows the client's foods.
  - **The lock note** has one wording for an old day and for an inactive relationship.
- **Parked (accepted minors):**
  - `ONE_FIELD` is checked before the access check.
  - A queued edit on a row deleted moments earlier answers "no longer exists".
  - Switching tabs in the add sheet resets its search.
  - Some guard branches are covered by shared tests only (another coach's meal, adding past an ENDED plan's end).
  - Ingredient tags are raw Chips.
  - The non-ApiError branch is not tested directly.
  - Import order and comment widths.
