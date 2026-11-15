# Nutrition 5b (recipes) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A coach builds recipes from their own foods and library foods (title, servings, times, description, instructions, visibility, 1–50 ingredients in grams or portions). The server stores the per-serving kcal, protein, carbs, fat and fibre and recalculates them when a used food changes. A client can read their current coach's shared recipes through the API. The coach's Nutrition section gets a **Recipes** tab with a list and an editor.

**Architecture:** New `recipe` + `recipe_ingredient` tables (V19). JPA entities hold a recipe and its ordered ingredients; full replacement on PUT. A pure `NutritionMath` holds the arithmetic. `RecipeCalculator` fills ingredient values and per-serving totals and is used both on save and when `FoodService.update` changes a food. Lists use a JDBC query (pattern of `FoodListQuery`). Ingredient food names come localized from a new `FoodListQuery.findRefs`. The app adds a recipes repository, a list page, a reusable food picker sheet (6a/6b reuse it) and a recipe editor page that uses the workout editor's unsaved-changes guard.

**Tech Stack:** Spring Boot 4.1.1 / Java 21, JPA (`ddl-auto=validate`), Flyway, PostgreSQL, Testcontainers + MockMvc; Flutter web, Riverpod, go_router, swagger_parser/freezed generated client. No new dependencies.

**Spec:** `docs/superpowers/specs/2026-11-13-nutrition-meal-plans-design.md` (§3.2, §4, §5.2 with its 2026-11-15 amendment, §5.6, §7.1 Recipes, §8 row 5b), domain model v0.22 (decisions #44, #45, **#46**).

## Global Constraints

- Branch `feature/nutrition-recipes` from master (plan commit). Next migration is **`V19__recipe.sql`** (V17/V18 are the food library).
- Contract first in `docs/api/openapi.yaml`. Regenerate with `cd app && dart run swagger_parser && dart run build_runner build -d`. Never hand-edit or `dart format` `app/lib/core/api/generated/` or `app/lib/core/l10n/app_localizations*.dart` (`flutter gen-l10n` regenerates them). `dart format` only files you changed.
- Backend code in `com.anafitlab.backend.nutrition` (`controller/`, `service/`, `repository/`, `entity/`, `dto/`). Tests go in `backend/src/test/java/com/anafitlab/backend/nutrition/`.
- **Recipe ranges (inclusive):**
  - `title`: 1–120 characters after strip.
  - `description`: ≤ 2000 characters, blank → null.
  - `instructions`: ≤ 5000 characters, blank → null.
  - `servings`: 1–50 (integer).
  - `prepMinutes` and `cookMinutes`: 0–1440 or null.
  - `visibility`: `PRIVATE` or `SHARED_WITH_CLIENTS`, required.
  - `ingredients`: 1–50 items. None → `REQUIRED` on `ingredients`; more than 50 → `TOO_MANY`.
- **Ingredient amount:** exactly one of `quantityG` (1–5000) or `portionCount` (0.25–50).
  - Numbers are rounded in the record's compact constructor: `quantityG` with `setScale(1, HALF_UP)`, `portionCount` with `setScale(2, HALF_UP)`.
  - Neither given → `REQUIRED` on `ingredients[i].quantityG`. Both given → `ONE_AMOUNT` on `ingredients[i].portionCount`.
  - `portionCount` for a food without a portion → `NO_PORTION` on `ingredients[i].portionCount`.
  - Grams from portions = `portion_g × portionCount`, rounded to 1 decimal; outside 1–5000 → `OUT_OF_RANGE` on `ingredients[i].portionCount`.
  - With portions, the server stores both `quantity_g` (computed) and `portion_count`.
- **Allowed ingredient foods (decision #46).** The allowed set is:
  - the coach's own non-deleted foods;
  - library foods (`source = 'SYSTEM'`);
  - on PUT, any food already used by this recipe's current ingredients, even if it was deleted since.

  Anything else (a client food, another coach's food, an unknown id, the coach's deleted food not already in this recipe) → `FOOD_NOT_ALLOWED` on `ingredients[i].foodId`. All field errors of one request are collected and returned together, as in `WorkoutContentValidator`.
- **Maths (`NutritionMath`, spec §4):**
  - Ingredient value = `per100g × grams / 100`, rounded to 1 decimal `HALF_UP`. A null `fibre_100g` counts as 0.
  - Per-serving total = (sum of the ingredient values) / `servings`, rounded to 1 decimal `HALF_UP`.
  - The app never does nutrition maths.
- **Column sizes:**
  - Ingredient values are `numeric(6,1)`. The maximum is 900 × 50 = 45000.0.
  - Recipe per-serving values are `numeric(9,1)`. The maximum is 50 × 45000 = 2,250,000.0.
- **`recipe_ingredient.food_id` is `REFERENCES food (id)` with the default `NO ACTION`.** Do not use `RESTRICT` and do not make it `DEFERRABLE`. With `NO ACTION`, deleting a coach account cascades through both `recipe` and `food` and the check runs at the end of the statement.
- **Visibility:**
  - A COACH lists and reads their own non-deleted recipes and writes only those; anything else → 404 `RECIPE_NOT_FOUND`.
  - A CLIENT lists and reads the non-deleted `SHARED_WITH_CLIENTS` recipes of their current coach (`CoachClientRepository.findCurrentByClientId`, i.e. ACTIVE or PAUSED). Anything else → 404 `RECIPE_NOT_FOUND`. A CLIENT gets 403 on POST, PUT and DELETE (security matcher).
  - ADMIN gets 403 on everything.
- **Language:** `recipe.language` is set on create from `RequestLocaleResolver.resolveContentLanguage(request).getLanguage()` (`ro` or `en`) and never changes. The API returns it but there is no editor field.
- **Ingredient food names** follow the request language: the `food_translation` name if one exists, else `food.name` (as `FoodListQuery`).
- **Delete** is soft (`deleted_at = clock.instant()`). The row and its ingredients stay, because 6a will reference recipes.
- **Recalculation (decision #46):** `FoodService.update` recalculates, in the same transaction, every `recipe_ingredient` that uses the food and the totals of those recipes. Deleted recipes are included, which is simpler and harmless.
  - If the food's `portion_g` changed (or the portion was removed), ingredients with a `portion_count` keep their `quantity_g` and get `portion_count = null`.
  - Changing a library food in a later migration must also recalculate recipes. Write this as a comment in `RecipeCalculator`; no code is needed now.
- **New error code** `RECIPE_NOT_FOUND` (404). **New field codes** `FOOD_NOT_ALLOWED`, `ONE_AMOUNT` and `NO_PORTION`. Each gets four entries:
  - `error.<CODE>` in `messages.properties` and in `messages_ro.properties`;
  - `error_<CODE>` in `app_en.arb` and in `app_ro.arb`;
  - an entry in `app/lib/core/errors/error_messages.dart`.

  Texts (EN / RO):
  - `RECIPE_NOT_FOUND`: "Recipe not found." / "Rețeta nu a fost găsită."
  - `FOOD_NOT_ALLOWED`: "This food can't be used in a recipe." / "Acest aliment nu poate fi folosit într-o rețetă."
  - `ONE_AMOUNT`: "Enter grams or portions, not both." / "Introdu fie grame, fie porții, nu ambele."
  - `NO_PORTION`: "This food has no portion; enter grams." / "Acest aliment nu are o porție; introdu gramele."
- **Search** on titles is case-insensitive, matches anywhere in the title, ignores Romanian diacritics and escapes LIKE characters, as for foods. Move `FROM_CHARS` / `TO_CHARS` / `foldDiacritics` out of `FoodListQuery` into `nutrition/repository/DiacriticFolding.java`, which both queries use. Behaviour stays the same.
- **Romanian decimal comma** in input and display: use `parseDecimal` and `nutritionNumber(context)`, as for foods. Every new UI string goes in both `app_en.arb` and `app_ro.arb` (the texts are in the tasks).
- **Git:** never run `git add -A` or `git add .`. The untracked `docs/design/exercices-example/`, `docs/design/meal-plan/` and `docs/design/workout-dashboard/` belong to the user. Commit trailer: `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- **Tests:**
  - Backend: `cd backend && ./mvnw test`. Task 2 may run with `-Dtest='!OpenApiContractCoverageTest'`; from Task 3 on, the full suite must pass.
  - App: `cd app && flutter analyze` must be clean, and `flutter test` must pass.
  - Docker Desktop must be running for Testcontainers.

## Review Focus

1. **A coach edits a food used in a recipe.** The recipe's ingredient values and per-serving totals change at once. If the food's portion grams changed, an ingredient entered as "2 eggs" keeps its 100 g and shows "100 g" from then on. Pinned by `foodUpdateRecalculatesRecipes` and `foodPortionChangeKeepsGrams` (Task 4).
2. **A coach deletes a food that a recipe uses.** The recipe still opens, and the ingredient has `foodDeleted: true` and shows a "Deleted food" tag. Saving the recipe unchanged succeeds. Adding that food to another recipe → `FOOD_NOT_ALLOWED`. Pinned by `deletedFoodStaysInRecipe` (Task 4) and `editorShowsDeletedFoodTag` (Task 7).
3. **Portions that overflow.** A 2000 g portion × 3 = 6000 g → 400 `OUT_OF_RANGE` on `ingredients[0].portionCount`, not a 500. Pinned by `portionGramsOverLimit` (Task 3).
4. **The largest possible recipe.** 50 ingredients × 5000 g of a 900 kcal food, 1 serving, stores 2250000.0 kcal per serving without a numeric overflow. Pinned by `largestRecipeFits` (Task 3).
5. **A coach account is deleted while its recipes use its own foods and library foods.** The cascade removes the recipes, their ingredients and the foods; library foods stay. Pinned by `coachDeletionRemovesRecipesAndFoods` (Task 2).

---

### Task 1: Contract and generated client

**Files:**
- Modify: `docs/api/openapi.yaml`, regenerated `app/lib/core/api/generated/`, `app/test/support/fixtures.dart`

**Interfaces:**
- Produces (OpenAPI, tag `nutrition`):
  - `listRecipes` `GET /recipes`, query `q` (string, maxLength 100), `page` (≥ 0, default 0), `size` (1–100, default 20) → 200 `RecipePage`. Description: the visibility rules from Global Constraints. Order: by title (case-insensitive) then id when `q` is set; newest `updatedAt` first otherwise.
  - `getRecipe` `GET /recipes/{id}` → 200 `Recipe`; 404 `RECIPE_NOT_FOUND`.
  - `createRecipe` `POST /recipes` body `RecipeRequest` → 201 `Recipe`.
  - `updateRecipe` `PUT /recipes/{id}` body `RecipeRequest` → 200 `Recipe`; 404. Description: full replacement including the ingredients.
  - `deleteRecipe` `DELETE /recipes/{id}` → 204; 404.
  - All operations: 400 (the validation codes above), 401, 403 (ADMIN; CLIENT on the writes).
- Schemas:
  - `RecipeVisibility` enum: `PRIVATE`, `SHARED_WITH_CLIENTS`.
  - `RecipeIngredientRequest` {`foodId` uuid required, `quantityG` number | null (1–5000), `portionCount` number | null (0.25–50)}.
  - `RecipeRequest` {`title` (maxLength 120, required), `description` string | null (maxLength 2000), `instructions` string | null (maxLength 5000), `servings` integer 1–50 required, `prepMinutes` and `cookMinutes` integer | null (0–1440), `visibility` required, `ingredients` `RecipeIngredientRequest[]` (minItems 1, maxItems 50) required}.
  - `RecipeIngredient`: every field required, the nullable ones nullable:
    - `id` uuid; `foodId` uuid;
    - `foodName` (in the request language);
    - `foodOwner` `FoodOwner` (relative to the caller: `OWN`, `LIBRARY`, or `COACH` for a client reading a shared recipe);
    - `foodDeleted` boolean;
    - `portionName` string | null and `portionG` number | null (the food's current portion);
    - `quantityG` number; `portionCount` number | null;
    - `kcal`, `proteinG`, `carbsG`, `fatG`, `fibreG` (for this amount).
  - `Recipe`: every field required, the nullable ones nullable:
    - `id`, `title`, `language` (enum `ro`, `en`);
    - `description`, `instructions`;
    - `servings`, `prepMinutes`, `cookMinutes`, `visibility`;
    - `kcal`, `proteinG`, `carbsG`, `fatG`, `fibreG` (per serving);
    - `ingredients` (in order);
    - `createdAt`, `updatedAt`.
  - `RecipeSummary` {`id`, `title`, `servings`, `visibility`, `kcal`, `proteinG`, `carbsG`, `fatG`, `fibreG`, `updatedAt`}, all required.
  - `RecipePage` {`items`, `page`, `size`, `totalItems`, `totalPages`}.
- Fixtures:
  - `recipeIngredientJson({String id = 'ri1', String foodId = 'f1', String foodName = 'Oats', String foodOwner = 'OWN', bool foodDeleted = false, String? portionName, double? portionG, double quantityG = 80, double? portionCount, double kcal = 311.2, double proteinG = 13.5, double carbsG = 53, double fatG = 5.5, double fibreG = 8.5})`.
  - `recipeJson({String id = 'r1', String title = 'Overnight oats', int servings = 2, String visibility = 'PRIVATE', List<Map<String, dynamic>>? ingredients, double kcal = 155.6, double proteinG = 6.8, double carbsG = 26.5, double fatG = 2.8, double fibreG = 4.3})`. `ingredients` defaults to one `recipeIngredientJson()`; `language` is `'en'`; `description`, `instructions`, `prepMinutes` and `cookMinutes` are null.
  - `recipeSummaryJson(...)` and `recipePageJson(List<Map<String, dynamic>> items, {int page = 0, int totalPages = 1})`.

- [ ] **Step 1:** Edit `openapi.yaml` as above.
- [ ] **Step 2:** Regenerate the client. `cd app && flutter analyze` must be clean.
- [ ] **Step 3:** Add the fixtures. `flutter test` must pass.
- [ ] **Step 4:** Commit `feat(api): recipes contract`. `OpenApiContractCoverageTest` is expected to fail until Task 3; this is ruled expected.

### Task 2: Schema, entities and nutrition maths

**Files:**
- Create:
  - `backend/src/main/resources/db/migration/V19__recipe.sql`
  - `nutrition/entity/Recipe.java`, `RecipeIngredient.java`, `RecipeVisibility.java`
  - `nutrition/repository/RecipeRepository.java`, `RecipeIngredientRepository.java`
  - `nutrition/service/NutritionMath.java`, `Nutrients.java`
  - Test: `backend/src/test/java/com/anafitlab/backend/nutrition/NutritionMathTest.java`
- Modify:
  - `IntegrationTestBase.java`: add `recipe, recipe_ingredient` to the TRUNCATE list.
  - `SchemaConstraintsTest.java`

**Interfaces:**
- Produces:
  - `enum RecipeVisibility { PRIVATE, SHARED_WITH_CLIENTS }`.
  - Entity `Recipe`:
    - fields mirror the table: `UUID ownerId`, `String title`, `String language`, `Integer prepMinutes`, `Integer cookMinutes`, `int servings`, `@Enumerated(STRING) visibility`, the five `BigDecimal` totals, `Instant deletedAt`, `@CreationTimestamp createdAt`, `@UpdateTimestamp updatedAt`;
    - `@OneToMany(mappedBy = "recipe", cascade = ALL, orphanRemoval = true) @OrderBy("position") List<RecipeIngredient> ingredients` (as `Workout.exercises`).
  - Entity `RecipeIngredient`: `@ManyToOne(fetch = LAZY) Recipe recipe`, `UUID foodId`, `BigDecimal quantityG`, `BigDecimal portionCount`, `int position`, and the five `BigDecimal` values.
  - `RecipeRepository extends JpaRepository<Recipe, UUID>`.
  - `RecipeIngredientRepository extends JpaRepository<RecipeIngredient, UUID>` with `List<RecipeIngredient> findByFoodId(UUID foodId)`.
  - `record Nutrients(BigDecimal kcal, BigDecimal protein, BigDecimal carbs, BigDecimal fat, BigDecimal fibre)` with `static final Nutrients ZERO`, `Nutrients plus(Nutrients)` (no rounding) and `Nutrients perServing(int servings)` (each value ÷ servings, scale 1 `HALF_UP`).
  - `final class NutritionMath`:
    - `static BigDecimal forAmount(BigDecimal per100g, BigDecimal grams)`: null `per100g` → `0.0`; scale 1 `HALF_UP`.
    - `static Nutrients forAmount(Food food, BigDecimal grams)`.
    - `static BigDecimal gramsFromPortions(BigDecimal portionG, BigDecimal count)`: scale 1 `HALF_UP`.

Migration:

```sql
CREATE TABLE recipe (
    id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    owner_id      uuid          NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    title         varchar(120)  NOT NULL,
    language      varchar(2)    NOT NULL,
    description   text,
    instructions  text,
    servings      int           NOT NULL,
    prep_minutes  int,
    cook_minutes  int,
    visibility    varchar(20)   NOT NULL,
    kcal          numeric(9, 1) NOT NULL,
    protein_g     numeric(9, 1) NOT NULL,
    carbs_g       numeric(9, 1) NOT NULL,
    fat_g         numeric(9, 1) NOT NULL,
    fibre_g       numeric(9, 1) NOT NULL,
    deleted_at    timestamptz,
    created_at    timestamptz   NOT NULL DEFAULT now(),
    updated_at    timestamptz   NOT NULL DEFAULT now(),
    CONSTRAINT ck_recipe_language CHECK (language IN ('ro', 'en')),
    CONSTRAINT ck_recipe_servings CHECK (servings BETWEEN 1 AND 50),
    CONSTRAINT ck_recipe_minutes CHECK ((prep_minutes IS NULL OR prep_minutes BETWEEN 0 AND 1440)
        AND (cook_minutes IS NULL OR cook_minutes BETWEEN 0 AND 1440)),
    CONSTRAINT ck_recipe_visibility CHECK (visibility IN ('PRIVATE', 'SHARED_WITH_CLIENTS'))
);

CREATE INDEX ix_recipe_owner_title ON recipe (owner_id, lower(title)) WHERE deleted_at IS NULL;

CREATE TABLE recipe_ingredient (
    id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    recipe_id     uuid          NOT NULL REFERENCES recipe (id) ON DELETE CASCADE,
    food_id       uuid          NOT NULL REFERENCES food (id),
    quantity_g    numeric(6, 1) NOT NULL,
    portion_count numeric(4, 2),
    position      int           NOT NULL,
    kcal          numeric(6, 1) NOT NULL,
    protein_g     numeric(6, 1) NOT NULL,
    carbs_g       numeric(6, 1) NOT NULL,
    fat_g         numeric(6, 1) NOT NULL,
    fibre_g       numeric(6, 1) NOT NULL,
    CONSTRAINT ck_recipe_ingredient_quantity CHECK (quantity_g BETWEEN 1 AND 5000),
    CONSTRAINT ck_recipe_ingredient_portions CHECK (portion_count IS NULL OR portion_count BETWEEN 0.25 AND 50),
    CONSTRAINT ck_recipe_ingredient_position CHECK (position >= 1)
);

CREATE INDEX ix_recipe_ingredient_recipe ON recipe_ingredient (recipe_id);
CREATE INDEX ix_recipe_ingredient_food ON recipe_ingredient (food_id);
```

Integer columns are `int` (not the domain model's `smallint`), as in `V7__workout.sql`, so they map to `Integer` / `int` under `ddl-auto=validate`; the CHECKs carry the ranges. There is no UNIQUE on `(recipe_id, position)`: Hibernate inserts new rows before it deletes orphans, so a full replacement would collide.

- [ ] **Step 1: Failing tests.**
  - `NutritionMathTest`:
    - `forAmountRoundsHalfUp`: 389 kcal × 80 g → 311.2; 12.85 per 100 × 100 g → 12.9; 1.25 per 100 × 10 g → 0.1 (0.125 → 0.1).
    - `missingFibreIsZero`.
    - `gramsFromPortions`: 50 × 1.5 → 75.0; 33.3 × 0.25 → 8.3.
    - `perServingDividesAndRounds`: 311.2 / 3 → 103.7.
    - `plusDoesNotRound`.
  - `SchemaConstraintsTest`:
    - `recipeRanges`: servings 0 and 51 → `ck_recipe_servings`; prep 1441 → `ck_recipe_minutes`; language 'de' → `ck_recipe_language`; visibility 'PUBLIC' → `ck_recipe_visibility`.
    - `recipeIngredientRanges`: quantity 0.9 and 5000.1 → `ck_recipe_ingredient_quantity`; portion_count 0.24 → `ck_recipe_ingredient_portions`.
    - `recipeIngredientsCascadeWithRecipe`.
    - `coachDeletionRemovesRecipesAndFoods`: a coach with an own food and a recipe using that food plus one library food; delete the `app_user` → recipe, ingredients and own food are gone; the library food remains.
    - `foodInRecipeCannotBeHardDeleted`: `DELETE FROM food` of an ingredient's food → FK violation.
- [ ] **Step 2:** `cd backend && ./mvnw test -Dtest='NutritionMathTest,SchemaConstraintsTest'` → FAIL.
- [ ] **Step 3:** Write the migration, enum, entities, repositories, `Nutrients` and `NutritionMath`.
- [ ] **Step 4:** Run the same command → PASS. Then `./mvnw test -Dtest='!OpenApiContractCoverageTest'` → PASS.
- [ ] **Step 5:** Commit `feat(backend): recipe schema and nutrition maths`.

### Task 3: Recipe endpoints

**Files:**
- Create:
  - `nutrition/dto/`: `RecipeRequest.java`, `RecipeIngredientRequest.java`, `RecipeResponse.java`, `RecipeIngredientResponse.java`, `RecipeSummary.java`, `RecipePage.java`
  - `nutrition/repository/RecipeListQuery.java`, `DiacriticFolding.java`
  - `nutrition/service/RecipeService.java`, `RecipeCalculator.java`, `RecipeContentValidator.java`
  - `nutrition/controller/RecipeController.java`
  - Test: `backend/src/test/java/com/anafitlab/backend/nutrition/RecipesTest.java`
- Modify:
  - `nutrition/repository/FoodListQuery.java`: use `DiacriticFolding`; add `findRefs`.
  - `common/security/SecurityConfig.java`
  - `messages.properties`, `messages_ro.properties`

**Interfaces:**
- Consumes: Task 2; `FoodRepository`; `CoachClientRepository.findCurrentByClientId`; `RequestLocaleResolver.resolveContentLanguage`; `FieldValidationException` / `FieldViolation`; `ApiException`; `LikePatterns.contains`.
- Produces:
  - `DiacriticFolding`:
    - `static String fold(String)` (lower case, then the 7 → 7 character map);
    - `static String sql(String column)`, which returns `translate(lower(<column>), 'ăâîșşțţ', 'aaisstt')`.
  - `FoodListQuery.findRefs(Collection<UUID> ids, String language)` → `Map<UUID, FoodRef>`, where `record FoodRef(UUID id, String name, String portionName, BigDecimal portionG, UUID ownerId, boolean library, boolean deleted)`. It reads every given id, including deleted ones, and returns localized name and portion name.
  - `RecipeListQuery`:
    - `record Row(UUID id, String title, int servings, RecipeVisibility visibility, BigDecimal kcal, BigDecimal proteinG, BigDecimal carbsG, BigDecimal fatG, BigDecimal fibreG, Instant updatedAt)`;
    - `record Result(List<Row> rows, long total)`;
    - `Result find(UUID ownerId, boolean sharedOnly, String search, int page, int size)`: non-deleted rows only, with the order from Task 1.
  - `RecipeContentValidator`:
    - `void checkShape(RecipeRequest)`: ingredient count only, run before any lookup.
    - `List<ResolvedIngredient> resolve(RecipeRequest, Map<UUID, Food> foods, Set<UUID> allowedFoodIds)`. It collects every field error from Global Constraints and throws them all at once.
    - `record ResolvedIngredient(Food food, BigDecimal quantityG, BigDecimal portionCount)`, where `quantityG` is the stored grams, computed from portions when those were given.
  - `RecipeCalculator`:
    - `void applyValues(RecipeIngredient ingredient, Food food)`: sets the five values from `quantityG`.
    - `void applyTotals(Recipe recipe)`: sums the ingredients' values and calls `perServing(recipe.servings)`.
  - `RecipeService`:
    - `RecipePage list(CurrentUser, String q, int page, int size)`
    - `RecipeResponse get(CurrentUser, UUID id, String language)`
    - `RecipeResponse create(CurrentUser, RecipeRequest, String language)`
    - `RecipeResponse update(CurrentUser, UUID id, RecipeRequest, String language)`
    - `void delete(CurrentUser, UUID id)`
  - `RecipeResponse.of(Recipe, Map<UUID, FoodRef>, UUID callerId)`. `foodOwner` is `LIBRARY` if `library`, `OWN` if `ownerId == callerId`, else `COACH`.
  - `SecurityConfig`:
    - `GET` on `API + "/recipes"` and `API + "/recipes/**"` → `hasAnyRole("COACH", "CLIENT")`;
    - every other method on them → `hasRole("COACH")`.

Behaviour:
- `create` and `update`:
  1. `checkShape`.
  2. Load the foods named in the request (`findAllById`).
  3. Build the allowed set from Global Constraints. On update, add the food ids of the recipe's current ingredients.
  4. `resolve`.
  5. Write the scalar fields. On update, `ingredients.clear()` and add the new rows with `position` = index + 1.
  6. Call `applyValues` per ingredient, then `applyTotals`.
  7. `saveAndFlush`, then build the response with `findRefs`.
- On create, `language` comes from the request language. Update leaves it unchanged.

- [ ] **Step 1: Failing tests** in `RecipesTest` (MockMvc, `TestFixtures`; library foods are available from the V18 seed):
  - **Access:**
    - `requiresAuthentication` (401).
    - `adminForbidden` (403 on GET and POST).
    - `clientCannotWrite` (403 on POST, PUT, DELETE).
  - **Create and calculate:**
    - `coachCreatesRecipe` (201): two ingredients, one own food (80 g of 389 kcal / P 16.9 → kcal 311.2, protein 13.5) and one library food (`Whole egg`, 1 portion); `servings: 2`. Per-serving values are the halved sums. `language` is `en`. The DB rows hold the same values.
    - `languageFromRequest`: `Accept-Language: ro` → `language: ro`. A later PUT with `en` keeps `ro`.
    - `ingredientNamesFollowLanguage`: the library egg reads `Ou întreg` with `Accept-Language: ro` and `Whole egg` with `en`; its `foodOwner` is `LIBRARY`.
    - `portionsStoreGrams`: 2 portions of a 50 g food → `quantityG` 100.0, `portionCount` 2.00.
  - **Validation:**
    - `validationCodes`, one case per code:
      - blank title → `REQUIRED`;
      - 121-character title → `TOO_LONG`;
      - servings 0 → `OUT_OF_RANGE`;
      - no ingredients → `REQUIRED` on `ingredients`;
      - 51 ingredients → `TOO_MANY`;
      - neither amount → `REQUIRED` on `ingredients[0].quantityG`;
      - both amounts → `ONE_AMOUNT` on `ingredients[0].portionCount`;
      - `portionCount` on a food without a portion → `NO_PORTION`.
    - `portionGramsOverLimit`: 3 portions of a 2000 g food → `OUT_OF_RANGE` on `ingredients[0].portionCount`.
    - `foodNotAllowed`, three cases, each → `FOOD_NOT_ALLOWED` on `ingredients[i].foodId` with every bad index reported in one response:
      - a client's food (the coach's own client);
      - another coach's food;
      - a random uuid.
  - **Limits:**
    - `largestRecipeFits`: 50 × 5000 g of a 900 / 0 / 0 / 100 food, 1 serving → 201, `kcal` 2250000.0, `fatG` 250000.0.
  - **Visibility and lists:**
    - `coachSeesOnlyOwnRecipes`: another coach's recipe → 404 on GET, PUT, DELETE.
    - `clientSeesCoachSharedRecipes`: ACTIVE link; a shared recipe is listed and readable with `foodOwner` `COACH` for the coach's food; the private one is neither listed nor readable (404).
    - `pausedClientStillReads`.
    - `endedClientSeesNothing`.
    - `clientWithoutCoachSeesNothing`.
    - `otherCoachSharedRecipeHidden`.
  - **Search and paging:**
    - `searchTitleCaseAndDiacriticInsensitive`: "SARMALUTE" and "sărmăluțe" both find "Sărmăluțe cu mămăligă".
    - `searchEscapesLikeCharacters`.
    - `orderNewestFirstWithoutQuery`.
    - `orderByTitleWithQuery`.
    - `pagination` (25 recipes, size 20).
  - **Update and delete:**
    - `updateReplacesIngredients`: 3 ingredients → PUT with 1; the response and the DB hold 1 and the totals are recalculated.
    - `deleteIsSoft`: 204; the row stays with `deleted_at`; it is gone from the coach's and client's lists; GET, PUT and DELETE → 404.
- [ ] **Step 2:** `cd backend && ./mvnw test -Dtest=RecipesTest` → FAIL.
- [ ] **Step 3:** Implement. Also move the diacritic helpers into `DiacriticFolding` and check that the `FoodLibraryTest` search tests still pass.
- [ ] **Step 4:** `./mvnw test -Dtest='RecipesTest,FoodLibraryTest,FoodsTest'` → PASS. Then the full `./mvnw test` → PASS, including `OpenApiContractCoverageTest`.
- [ ] **Step 5:** Commit `feat(backend): recipe endpoints`.

### Task 4: Recalculate recipes when a food changes

**Files:**
- Modify: `nutrition/service/FoodService.java`, `nutrition/service/RecipeCalculator.java`
- Test: `backend/src/test/java/com/anafitlab/backend/nutrition/RecipeRecalculationTest.java`

**Interfaces:**
- Consumes: `RecipeIngredientRepository.findByFoodId`, `RecipeCalculator.applyValues` / `applyTotals` (Tasks 2–3).
- Produces: `RecipeCalculator.foodChanged(Food food, BigDecimal previousPortionG)`.
  - For each ingredient using the food: if `portionCount != null` and `food.portionG` differs from `previousPortionG` (including either one being null), set `portionCount = null`. Then `applyValues`.
  - Then `applyTotals` once per affected recipe.
  - `FoodService.update` captures `portionG` before `apply`, and calls `foodChanged` after `apply` and before `saveAndFlush`.

- [ ] **Step 1: Failing tests** in `RecipeRecalculationTest`:
  - `foodUpdateRecalculatesRecipes`: a recipe uses the coach's oats (80 g). PUT on the food changes kcal 389 → 400. GET on the recipe shows the ingredient kcal 320.0 and the new per-serving totals. A recipe that doesn't use the food keeps its `updatedAt`.
  - `foodPortionChangeKeepsGrams`: the ingredient is 2 portions of a 50 g portion (100 g). The food's portion changes to 60 g → the ingredient stays `quantityG` 100.0 with `portionCount` null. If only kcal changes, `portionCount` stays 2.00.
  - `deletedFoodStaysInRecipe`: the coach deletes a food used in recipe A.
    - GET A → the ingredient still has its values and `foodDeleted: true`.
    - PUT A with the same body → 200.
    - POST recipe B with that food → `FOOD_NOT_ALLOWED`.
    - PUT A with a new body that adds the deleted food twice → 200 (it is already in A).
  - `deletedRecipeAlsoRecalculated`: this is cheap; assert it on the DB row.
- [ ] **Step 2:** `./mvnw test -Dtest=RecipeRecalculationTest` → FAIL (the first two tests; `deletedFoodStaysInRecipe` may already pass after Task 3, which is fine).
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Same command → PASS. Then the full `./mvnw test` → PASS.
- [ ] **Step 5:** Commit `feat(backend): recalculate recipes when a food changes`.

### Task 5: App recipes list and Recipes tab

**Files:**
- Create:
  - `app/lib/features/nutrition/recipes/recipes_repository.dart`, `recipe_list_query.dart`
  - `app/lib/features/nutrition/coach/coach_recipes_page.dart`
  - Tests: `app/test/features/nutrition/coach_recipes_page_test.dart`, `recipe_list_query_test.dart`
- Modify:
  - `app/lib/features/nutrition/coach/nutrition_tabs.dart` (two tabs: Foods, Recipes)
  - `app/lib/core/routing/router.dart`:
    - `Routes.coachRecipes = '/coach/nutrition/recipes'`, `coachRecipeNew = '/coach/nutrition/recipes/new'`, `static String coachRecipe(String id)`;
    - query `q`, `page`;
    - `new` is declared before `:id`;
    - both editor routes use `onExit: (context, _) => confirmLeave(context)`;
    - Task 7 fills the editor page; until then those routes may point at a placeholder `RecipeEditorPage` stub.
  - Arb files and `error_messages.dart` (the four codes)
  - `app/test/features/nutrition/` tab test (if one exists, extend it)

**Interfaces:**
- Consumes: generated `listRecipes`, `getRecipe`, `createRecipe`, `updateRecipe`, `deleteRecipe`; `ListSearchField`, `ListPagination`, `ListMessage` from `features/coach/workouts/list_page_parts.dart`; `macroLine`, `nutritionNumber`; `showConfirmDialog`.
- Produces:
  - `class RecipeListQuery { final String search; final int page; static const pageSize = 20; }` with value equality and `fromUri` / `toUri` (as `FoodListQuery`).
  - `RecipesRepository`: `list(RecipeListQuery)`, `get(String id)`, `create(RecipeRequest)`, `update(String id, RecipeRequest)`, `delete(String id)`.
  - `recipesRepositoryProvider`.
  - `recipeListProvider` (`FutureProvider.autoDispose.family<RecipePage, RecipeListQuery>`, no retry).
  - `recipeProvider` (`FutureProvider.autoDispose.family<Recipe, String>`, no retry).
  - Both providers watch `localeControllerProvider`, because ingredient names follow the UI language.
  - `CoachRecipesPage({required RecipeListQuery query})`.

The page works like `CoachFoodsPage`:
- search field (debounced, `q` in the URL), list, pager, "New recipe" button → `Routes.coachRecipeNew`;
- row tap → `Routes.coachRecipe(id)`;
- row menu → Delete, with confirmation, then reload;
- each row shows the title, a "Shared" chip when shared, the servings count, "{kcal} kcal per serving" and `macroLine`;
- empty / no-match / error states with Retry; max width 720.

**Strings (EN / RO):**
- `nutritionTabRecipes`: "Recipes" / "Rețete"
- `recipeNew`: "New recipe" / "Rețetă nouă"
- `recipeSearch`: "Search recipes" / "Caută rețete"
- `recipeShared`: "Shared" / "Partajată"
- `recipeServingsCount`: EN `{count, plural, =1{1 serving} other{{count} servings}}`; RO `{count, plural, =1{1 porție} few{{count} porții} other{{count} de porții}}`
- `recipeKcalPerServing`: "{kcal} kcal per serving" / "{kcal} kcal pe porție"
- `recipeDelete`: "Delete recipe" / "Șterge rețeta"
- `recipeDeleteConfirm`: "Delete {title}?" / "Ștergi {title}?"
- `recipesEmpty`: "No recipes yet. Build one from your foods and the library." / "Nicio rețetă încă. Creează una din alimentele tale și din bibliotecă."
- `recipesNoMatch`: "No recipe matches your search." / "Nicio rețetă nu se potrivește căutării."
- the four error texts.

- [ ] **Step 1: Failing tests:**
  - `recipe_list_query_test.dart`: URL round-trip.
  - `coach_recipes_page_test.dart`:
    - `listsRecipes` (title, Shared chip, "2 servings", kcal line; RO "2 porții" and decimal comma);
    - `searchUpdatesQuery`;
    - `newRecipeNavigates`;
    - `deleteAsksAndRefreshes`;
    - `showsEmptyState`.
  - Tabs: `recipesTabNavigates` (tapping Recipes → `/coach/nutrition/recipes`; Recipes is selected on `/coach/nutrition/recipes/r1`).
- [ ] **Step 2:** `cd app && flutter test test/features/nutrition` → FAIL.
- [ ] **Step 3:** Implement. Add the arb entries, run `flutter gen-l10n`, and add the error codes.
- [ ] **Step 4:** Same command → PASS. `flutter analyze` must be clean, and `flutter test` must pass.
- [ ] **Step 5:** Commit `feat(app): recipes tab and list`.

### Task 6: Food picker sheet

**Files:**
- Create: `app/lib/features/nutrition/foods/food_picker_sheet.dart`; test `app/test/features/nutrition/food_picker_sheet_test.dart`
- Modify: arb files

**Interfaces:**
- Consumes: `foodListProvider`, `FoodListQuery` (with `scope`), `FoodScopeFilter`, `FoodTile`, `ListSearchField`.
- Produces: `Future<Food?> showFoodPickerSheet(BuildContext context)`.
  - It is a modal bottom sheet (full height below 600 px wide, a dialog-sized sheet above) with a title, a debounced search, `FoodScopeFilter` (All / Mine / Library, default All, local state), the list of `FoodTile`s (`showOwner: true`) and paging by "Load more" or the pager.
  - Tapping a tile pops that `Food`.
  - 6a and 6b reuse it; 6b will add a `clientId` parameter, which is not added now.

**Strings:** `foodPickerTitle` "Choose a food" / "Alege un aliment".

- [ ] **Step 1: Failing tests** in `food_picker_sheet_test.dart`:
  - `listsAllScopeByDefault` (request `scope` absent or `ALL`; own and library tiles, with the Library label on the library one);
  - `filterSwitchesScope` (Library → request `scope=LIBRARY`);
  - `searchSendsQuery`;
  - `tapReturnsFood`;
  - `fitsAt390px` (no overflow, RO labels).
- [ ] **Step 2:** `cd app && flutter test test/features/nutrition/food_picker_sheet_test.dart` → FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Same command → PASS. `flutter analyze` must be clean, and `flutter test` must pass.
- [ ] **Step 5:** Commit `feat(app): food picker sheet`.

### Task 7: Recipe editor

**Files:**
- Create:
  - `app/lib/features/nutrition/recipes/recipe_draft.dart`
  - `app/lib/features/nutrition/coach/recipe_editor_page.dart` (replacing the Task 5 stub)
  - `app/lib/features/nutrition/recipes/ingredient_row.dart`
  - Tests: `app/test/features/nutrition/recipe_editor_page_test.dart`, `recipe_draft_test.dart`
- Modify: arb files, `router.dart` (if the stub's constructor changes)

**Interfaces:**
- Consumes:
  - Task 5: `RecipesRepository`, `recipeProvider`, routes.
  - Task 6: `showFoodPickerSheet`.
  - `unsavedChangesProvider` and `confirmLeave` from `features/coach/workouts/library/unsaved_changes.dart` (reused as-is).
  - `parseDecimal`, `nutritionNumber`, `macroLine`, `portionLabel`, `FormErrorBanner`, `showConfirmDialog`.
- Produces:
  - `RecipeEditorPage({String? id})`: null means a new recipe.
  - `RecipeDraft`, immutable: `title`, `servingsText`, `prepText`, `cookText`, `description`, `instructions`, `shared` (bool), `List<IngredientDraft> ingredients`.
    - `RecipeDraft.fromRecipe(Recipe)`.
    - `RecipeRequest? toRequest(Map<String, String> errorsOut)`: client-side checks mirror the Global Constraints and fill `errorsOut` with field paths; it returns null on error.
  - `IngredientDraft`: `key`, `foodId`, `foodName`, `portionName`, `portionG`, `foodDeleted`, `foodOwner`, `amountText`, `inPortions` (bool).
    - `IngredientDraft.fromFood(Food)` starts at "100" g, or at "1" portion when the food has one.
    - `fromIngredient(RecipeIngredient)` uses portions when `portionCount != null`.

**Page layout,** top to bottom (column max width 720):
- an app bar with a back arrow (`Routes.coachRecipes`) and Save;
- `FormErrorBanner`;
- Title;
- one row with Servings, Prep (min) and Cook (min), which wraps below 390 px;
- a "Visible to my clients" switch;
- Description;
- Instructions (multi-line);
- an "Ingredients" header and the list of `IngredientRow`s;
- "Add ingredient" → `showFoodPickerSheet`, which appends an ingredient;
- a "Per serving" card with the server's kcal and `macroLine`. It shows "Totals are calculated when you save." while the draft differs from the saved recipe, or for a new recipe.

**IngredientRow:**
- the food name, with a "Library" or "Deleted food" tag;
- the amount field (decimal comma accepted);
- a unit toggle: `g` | the food's portion name, shown only when the food has a portion. Switching units keeps the text as it is;
- the server's kcal and `macroLine` for the saved amount (hidden while that row is edited);
- a remove button;
- reorder with up / down buttons (no drag).

**Saving:**
- Any edit sets `unsavedChangesProvider` to true.
- Save on a new recipe calls `createRecipe`, then `context.go(Routes.coachRecipe(id))` with `unsavedChangesProvider` set to false first. Save on an existing recipe calls `updateRecipe` and refreshes from the response.
- After a save: a "Recipe saved" snackbar.
- Server field errors (`title`, `servings`, `ingredients`, `ingredients[i].foodId|quantityG|portionCount`) appear under their field or row. Indexes refer to positions at the time of sending, so any edit to the ingredient list clears the row errors.
- A 404 on load shows the `RECIPE_NOT_FOUND` message and a link back to the list.

**Strings (EN / RO):**
- `recipeEdit`: "Edit recipe" / "Editează rețeta"
- `recipeTitle`: "Title" / "Titlu"
- `recipeServings`: "Servings" / "Număr de porții"
- `recipePrepMinutes`: "Prep (min)" / "Pregătire (min)"
- `recipeCookMinutes`: "Cooking (min)" / "Gătire (min)"
- `recipeDescription`: "Description (optional)" / "Descriere (opțional)"
- `recipeInstructions`: "Instructions (optional)" / "Instrucțiuni (opțional)"
- `recipeSharedSwitch`: "Visible to my clients" / "Vizibilă clienților mei"
- `recipeIngredients`: "Ingredients" / "Ingrediente"
- `recipeAddIngredient`: "Add ingredient" / "Adaugă ingredient"
- `recipePerServing`: "Per serving" / "Pe porție"
- `recipeTotalsOnSave`: "Totals are calculated when you save." / "Valorile se calculează la salvare."
- `recipeFoodDeleted`: "Deleted food" / "Aliment șters"
- `recipeSaved`: "Recipe saved" / "Rețetă salvată"
- `recipeRemoveIngredient`: "Remove ingredient" / "Scoate ingredientul"
- `recipeMoveUp`: "Move up" / "Mută mai sus"
- `recipeMoveDown`: "Move down" / "Mută mai jos"
- `recipeNoIngredients`: "Add at least one ingredient." / "Adaugă cel puțin un ingredient."

- [ ] **Step 1: Failing tests.**
  - `recipe_draft_test.dart`:
    - `toRequestGrams`: "12,5" → `quantityG` 12.5, `portionCount` null.
    - `toRequestPortions`: "1,5" → `portionCount` 1.5, `quantityG` null.
    - `toRequestValidates`: blank title, servings 0, no ingredients and amount 0 each fill `errorsOut` with the right paths; the result is null.
    - `fromRecipeUsesPortions`.
  - `recipe_editor_page_test.dart`:
    - `newRecipeSavesAndNavigates`: fill the form; add a food through the picker (mock list response); POST body with the ingredient → `/coach/nutrition/recipes/r1`; snackbar shown.
    - `editLoadsAndPuts`: the GET prefills the form; change servings; PUT `/recipes/r1`; the per-serving card shows the response's kcal.
    - `unitToggleOnlyWithPortion`.
    - `editorShowsDeletedFoodTag`.
    - `serverFieldErrorShownOnRow`: 400 with `ingredients[1].foodId` `FOOD_NOT_ALLOWED` → the message under the second row.
    - `leavingWithChangesAsks`: edit the title, tap back → "Discard changes?".
    - `fitsAt390px`: RO; servings, prep and cook wrap; an ingredient row has no overflow.
- [ ] **Step 2:** `cd app && flutter test test/features/nutrition` → FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Same command → PASS. `flutter analyze` must be clean, and `flutter test` must pass.
- [ ] **Step 5:** Commit `feat(app): recipe editor`.

### Task 8: Verification

- [ ] **Step 1:** Run `cd backend && ./mvnw test` and `cd app && flutter analyze && flutter test`. All must be green; note the counts.
- [ ] **Step 2:** Restart the backend (`local` profile; Flyway applies V19) and Flutter web. The user checks in the browser:
  - Coach Nutrition → Recipes: create a recipe with an own food in grams, a library food in portions and a decimal comma; save; check the per-serving totals.
  - Edit, reorder and remove ingredients; toggle visibility.
  - Edit a used food on the Foods tab and see the recipe totals change.
  - Delete a used food and see the "Deleted food" tag.
  - Search; delete a recipe.
  - Do all of this in RO and EN, at 390 px and on desktop.
  - The client side is API only in 5b: `GET /recipes` as a client in Swagger UI lists only shared recipes.
- [ ] **Step 3:** Append "Verification (date)" notes to this plan (counts, browser findings, rulings) and commit `docs: nutrition recipes verification notes`.

## Verification (2026-11-15)

- Executed subagent-driven, one commit per task (Task 5 with one fix round: shared `ListPagination` / `ListMessage` instead of copied widgets). The final whole-branch review found no Critical or Important issues ("ready to merge"). Its three cheap minors were fixed in c1de6cf and re-reviewed 3/3.
- Head c1de6cf: backend `./mvnw test` 731 tests, 0 failures, 0 errors. `flutter analyze` is clean, and `flutter test` 846 passed.
- The user checked it in the browser (local profile, Flutter web :5173): coach Nutrition → Recipes (create with own and library foods, grams and portions, decimal comma; edit, reorder, remove, visibility; a food edit updates the recipe totals; a deleted food stays tagged; search; delete), RO and EN, 390 px and desktop. Verdict: "it works".
- **Rulings:**
  - `recipe_ingredient.food_id` is `DEFERRABLE INITIALLY DEFERRED`, not plain NO ACTION. PostgreSQL checks NO ACTION at the end of each cascade's inner statement, so deleting a coach account failed when the account's foods were deleted before its recipes. The domain model was updated to match.
  - `NutritionMath.forFood(Food, BigDecimal)` replaces the plan's `forAmount(Food, …)` overload, which was ambiguous on a null argument.
  - The editor stub path and the `RecipeListQuery` URL helpers follow the existing names (`fromUri`, `toQueryParameters`).
  - `Recipe.touch` moves `updatedAt` on every PUT. Ingredient-only edits did not dirty the row.
- **Local DB:** a devtools backend left running from the previous session auto-applied a draft V19 during Task 2. The empty recipe tables and that V19 history row were dropped, and V19 was re-applied. No other environment ever saw the draft.
- **Parked (accepted):**
  - There is no optimistic locking: a recipe PUT racing a food PUT can leave totals stale until the next save. This matches the project's last-write-wins convention.
  - The client rounds with doubles while the server uses BigDecimal HALF_UP; the server re-validates.
  - Test-strength minors listed in the ledger (ordering tests, picker sizing, error-scroll, dirty check by text).
- **For 6a/6b:**
  - Every recipe PUT re-creates its ingredient rows (new ids). Do not rely on `meal_item_ingredient.source_recipe_ingredient_id` surviving a recipe edit, or switch `RecipeService.fill` to keyed updates first.
  - Deferred food FKs fail at commit, not at flush. Guard hard deletes in the service (`FOOD_IN_USE`), and settle the `meal_item` cascade question the same way.
  - Consider `@Version` once clients edit plans concurrently.
  - Extract a `FoodCard` (the tile wrapper is now in three places) and an unsaved-changes reporter mixin shared by the workout and recipe editors.
