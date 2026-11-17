# Nutrition 6a (meal-plan templates) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A coach builds meal-plan templates: a cycle of 1–14 days, each with up to 8 meals (type, optional name and time) holding foods and recipes. The server computes the totals per item, meal and day. Coaches create, rename, duplicate and delete templates, and add, duplicate and delete days. The coach's Nutrition section gets a **Meal plans** tab with a list, a plan page and a day editor.

**Architecture:**
- **Data:** V20 creates the full meal-plan tables from the spec, including the client-copy columns that 6b will use. Templates are rows with `client_id IS NULL`.
- **Backend:** JPA entities hold the plan → days → meals → items → ingredients tree.
  - Saving a day (`PUT …/days/{i}`) replaces that day's meals. It takes a fresh snapshot of every item from the current foods and recipes through `MealPlanCalculator`, which builds on `NutritionMath`.
  - Totals per meal and per day are computed when a response is built; they are not stored.
  - Removing a day shifts the later days with one SQL `UPDATE`, which needs a DEFERRABLE unique key.
- **App:** a meal-plans repository, a list page, a plan page and a day editor page.
  - The day editor reuses the food picker and adds a new recipe picker.
  - The recipe editor's amount control is extracted into a shared `FoodAmountInput`.
  - The editors' unsaved-changes reporting moves into a shared mixin.

**Tech Stack:** Spring Boot 4.1.1 / Java 21, JPA (`ddl-auto=validate`), Flyway, PostgreSQL, Testcontainers + MockMvc; Flutter web, Riverpod, go_router, swagger_parser/freezed generated client. No new dependencies.

**Spec:** `docs/superpowers/specs/2026-11-13-nutrition-meal-plans-design.md` (§3.3, §3.4, §4, §5.3 with its 2026-11-15 amendment, §5.6, §7.1 Meal plans, §8 row 6a); domain model v0.23 (decisions #44, #46, **#47**).

## Global Constraints

- **Branch and migration:** branch `feature/meal-plan-templates` from master, after the plan commit. The next migration is **`V20__meal_plan.sql`**. Integer columns are `int`, as in V7 and V19 (the domain model's `smallint` maps the same way under `validate`).
- **Contract and generated code:**
  - Contract first, in `docs/api/openapi.yaml`, tag `meal-plans`. Regenerate with `cd app && dart run swagger_parser && dart run build_runner build -d`.
  - Never hand-edit or `dart format` `app/lib/core/api/generated/` or `app/lib/core/l10n/app_localizations*.dart`. Run `dart format` only on files you changed.
- **Backend packages:** code goes in `com.anafitlab.backend.nutrition` (`controller/`, `service/`, `repository/`, `entity/`, `dto/`). Tests go in `backend/src/test/java/com/anafitlab/backend/nutrition/`.
- **Access:** `/meal-plans` and `/meal-plans/**` are COACH only (security matcher); CLIENT and ADMIN get 403. A coach reaches only their own templates (`coach_id` = caller, `client_id IS NULL`). Anything else, including a `dayIndex` outside `0 … cycleDays − 1`, gets 404 `MEAL_PLAN_NOT_FOUND`.
- **Template fields:** `name` 1–120 characters after strip; `description` ≤ 2000 characters, with blank → null; `cycleDays` 1–14 on create (default 7), and afterwards changed only by the day endpoints. Day `notes` ≤ 2000 characters, with blank → null.
- **Meals:** at most **8 per day** (`TOO_MANY` on `meals`); `mealType` is `BREAKFAST`, `LUNCH`, `DINNER` or `SNACK`, required; `name` ≤ 60 characters after strip, with blank → null; `timeOfDay` is `HH:mm` or null; the order is the request's order (`position` = index + 1).
- **Items:**
  - At most **30 per meal** (`TOO_MANY` on `meals[m].items`). A meal with no items is allowed.
  - A `FOOD` item takes `foodId` plus exactly one of `quantityG` (1–5000) or `portionCount` (0.25–50). The amount rules and codes are the same as recipe ingredients: `REQUIRED` on `quantityG`, `ONE_AMOUNT` and `NO_PORTION` on `portionCount`, and portion grams outside 1–5000 → `OUT_OF_RANGE` on `portionCount`.
  - A `RECIPE` item takes `recipeId` plus `servings` (0.25–20; rounded with `setScale(2, HALF_UP)`). Fields of the other kind must be null; otherwise `NOT_ALLOWED` on that field.
  - Field paths: `meals[m].items[k].foodId`, and so on. All errors in one request are collected into one response (as in `RecipeContentValidator`); Bean-validation errors come first, as in 5b.
- **Allowed content (decision #47):**
  - Foods: the coach's own non-deleted foods, library foods (`source = 'SYSTEM'`), and any food already used by a `FOOD` item of **this day**. Anything else → `FOOD_NOT_ALLOWED` on `…foodId`.
  - Recipes: the coach's own non-deleted recipes, and any recipe already used by a `RECIPE` item of this day. Anything else → new field code `RECIPE_NOT_ALLOWED` on `…recipeId`.
  - A recipe's ingredient foods are never checked.
- **Snapshot maths (spec §4, `NutritionMath`):**
  - `FOOD` item values = `forFood(food, grams)`.
  - A `RECIPE` item copies every ingredient of the recipe (in the recipe's order) into `meal_item_ingredient`:
    - `quantity_g = recipeIngredient.quantityG × servings / recipe.servings`, rounded to 1 decimal `HALF_UP`;
    - its values = `forFood(food, quantity_g)`;
    - `portion_count` = null;
    - `source_recipe_ingredient_id` = the recipe ingredient's id.

    The item's values are the sum of its ingredients' values (not rounded again).
  - Meal totals = the sum of its items' values; day totals = the sum of its meals' totals. Totals are computed when a response is built and never stored.
  - Template rows have `original_*` = null, `added_by_client` = false, `is_removed` = false, and `modified_by` / `modified_at` = null. 6b fills those columns.
- **Day save** (`PUT /meal-plans/{id}/days/{dayIndex}`): a full replacement. Every item gets a fresh snapshot from the current food or recipe. Editing a food or recipe later does **not** change templates until the day is saved again. Template recalculation is not hooked into `FoodService` or `RecipeService`.
- **Days (decision #47):**
  - `POST …/days` appends one empty day; when `cycleDays` is already 14 → 409 `MEAL_PLAN_MAX_DAYS`.
  - `POST …/days/{i}/duplicate` appends a deep copy of day `i` (notes, meals, items, ingredients, with the stored values) and also returns 409 `MEAL_PLAN_MAX_DAYS` when full.
  - `DELETE …/days/{i}` deletes day `i` and shifts the later days down by one (a single `UPDATE meal_plan_day SET day_index = day_index - 1 … WHERE day_index > :i`). When it is the last remaining day → 409 `MEAL_PLAN_LAST_DAY`.
  - Each of these changes `cycle_days` and returns the full `MealPlan`.
- **Duplicate template:** the copy's name is `"<name> (copy)"`, cut so the whole name is at most 120 characters (same as workout plans). It copies the description and every day with its stored values, gives new ids and timestamps, and keeps `client_id` null.
- **Delete template:** hard delete. The cascade removes days, meals, items and ingredients. 6b's client copies keep their content (`source_template_id ON DELETE SET NULL`).
- **FKs (decision #47):**
  - `meal_item.food_id`, `meal_item.recipe_id` and `meal_item_ingredient.food_id` are `DEFERRABLE INITIALLY DEFERRED`, for the same reason as `recipe_ingredient.food_id`.
  - `uq_meal_plan_day (meal_plan_id, day_index)` is `DEFERRABLE INITIALLY IMMEDIATE`, so the shift `UPDATE` is checked at the end of the statement.
  - Because food FKs are deferred, `FoodService.delete` must check for a client food in use **explicitly**, before the hard delete. The food counts as in use if any `recipe_ingredient`, `meal_item` or `meal_item_ingredient` row references it. The answer is 409 `FOOD_IN_USE`; the code must not rely on catching a flush-time violation, because with deferred FKs that would surface as a 500 at commit.
- **Response language:** food names and portion names follow the request language (`FoodListQuery.findRefs`). Recipe titles are returned as written.
- **Errors:**
  - New error codes: `MEAL_PLAN_NOT_FOUND` (404), `MEAL_PLAN_MAX_DAYS` (409), `MEAL_PLAN_LAST_DAY` (409).
  - New field codes: `RECIPE_NOT_ALLOWED`, `NOT_ALLOWED`.
  - Each gets `error.<CODE>` in `messages.properties` and `messages_ro.properties`, `error_<CODE>` in `app_en.arb` and `app_ro.arb`, and an entry in `app/lib/core/errors/error_messages.dart`.
  - Texts (EN / RO):
    - `MEAL_PLAN_NOT_FOUND`: "Meal plan not found." / "Planul alimentar nu a fost găsit."
    - `MEAL_PLAN_MAX_DAYS`: "A meal plan can have at most 14 days." / "Un plan alimentar poate avea cel mult 14 zile."
    - `MEAL_PLAN_LAST_DAY`: "A meal plan needs at least one day." / "Un plan alimentar trebuie să aibă cel puțin o zi."
    - `RECIPE_NOT_ALLOWED`: "This recipe can't be used here." / "Această rețetă nu poate fi folosită aici."
    - `NOT_ALLOWED`: "This field isn't allowed here." / "Acest câmp nu este permis aici."
- **App:**
  - Romanian decimal comma (`parseDecimal`, `nutritionNumber`). Every new UI string goes in both arb files, with the texts given in the tasks.
  - Pages work from 390 px up, with a centred column of max width 720.
  - Reuse `list_page_parts.dart` (`ListSearchField`, `ListPagination`, `ListMessage`, `ListCentered`). Never copy a shared widget's block: the 5b reviews rejected that.
- **Git and tests:**
  - Never run `git add -A` or `git add .`. The untracked `docs/design/exercices-example/`, `docs/design/meal-plan/` and `docs/design/workout-dashboard/` belong to the user.
  - Commit trailer: `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
  - Backend: `cd backend && ./mvnw test`. Task 2 may run with `-Dtest='!OpenApiContractCoverageTest'`; from Task 4 on, the full suite must pass.
  - App: `cd app && flutter analyze` must be clean and `flutter test` must pass.
  - Docker Desktop must be running.
  - **Stop any running dev backend (`spring-boot:run`) before Task 2.** Devtools would apply a draft V20 to the local database.

## Review Focus

1. **A client food in use is deleted.** With deferred FKs, a client deleting a food used in a meal item must get 409 `FOOD_IN_USE`, not a 500 at commit. Pinned by `clientFoodInMealPlanIsInUse` (Task 2).
2. **Deleting a middle day.** Deleting day 2 of 4 leaves days 0, 1, 2 (the old 3 becomes 2), with their content intact and `cycleDays` 3. Deleting the only day → 409. Pinned by `deleteMiddleDayShiftsLaterDays` and `cannotDeleteLastDay` (Task 4).
3. **Recipe scaling and rounding.** 1.5 servings of a 2-serving recipe with 80 g oats → 60.0 g oats, item values = the sum of the scaled ingredients. A later recipe edit does not change the saved day until it is saved again. Pinned by `recipeItemCopiesScaledIngredients` and `recipeEditDoesNotReachSavedDay` (Task 3).
4. **The coach deletes a food or recipe used in a template.** The day still loads (`foodDeleted` / `recipeDeleted` true), saving it unchanged works, and adding that food or recipe to another day → `FOOD_NOT_ALLOWED` / `RECIPE_NOT_ALLOWED`. Pinned by `deletedFoodAndRecipeStayInDay` (Task 3).
5. **A coach account is deleted** while its templates use its own foods and recipes plus library foods. The cascade succeeds, and the library foods remain. Pinned by `coachDeletionRemovesMealPlans` (Task 2).

---

### Task 1: Contract and generated client

**Files:**
- Modify: `docs/api/openapi.yaml`, regenerated `app/lib/core/api/generated/`, `app/test/support/fixtures.dart`

**Interfaces:**
- Produces (OpenAPI, tag `meal-plans`). Every operation answers 401, 403 (CLIENT, ADMIN) and 400 where it has a body.
  - `listMealPlans` `GET /meal-plans`, query `q` (maxLength 100), `page`, `size` (as `listRecipes`) → `MealPlanPage`. Order: name (case-insensitive) then id with `q`; newest `updatedAt` first without it.
  - `createMealPlan` `POST /meal-plans`, body `MealPlanCreateRequest` → 201 `MealPlan`.
  - `getMealPlan` `GET /meal-plans/{id}` → `MealPlan`; 404.
  - `updateMealPlan` `PUT /meal-plans/{id}`, body `MealPlanDetailsRequest` → `MealPlan`; 404.
  - `deleteMealPlan` `DELETE /meal-plans/{id}` → 204; 404.
  - `duplicateMealPlan` `POST /meal-plans/{id}/duplicate` → 201 `MealPlan`; 404.
  - `addMealPlanDay` `POST /meal-plans/{id}/days` → `MealPlan`; 404; 409 `MEAL_PLAN_MAX_DAYS`.
  - `duplicateMealPlanDay` `POST /meal-plans/{id}/days/{dayIndex}/duplicate` → `MealPlan`; 404; 409 `MEAL_PLAN_MAX_DAYS`.
  - `deleteMealPlanDay` `DELETE /meal-plans/{id}/days/{dayIndex}` → `MealPlan`; 404; 409 `MEAL_PLAN_LAST_DAY`.
  - `saveMealPlanDay` `PUT /meal-plans/{id}/days/{dayIndex}`, body `MealPlanDayRequest` → `MealPlan`; 404. Description: full replacement and fresh snapshots.
  - `dayIndex`: integer, minimum 0, zero-based.
- Schemas (required everywhere, with nullable fields marked as such):
  - `MealType` enum: `BREAKFAST`, `LUNCH`, `DINNER`, `SNACK`. `MealItemKind` enum: `FOOD`, `RECIPE`.
  - `MealPlanCreateRequest` {`name`, `description` | null, `cycleDays` integer 1–14 (default 7)}.
  - `MealPlanDetailsRequest` {`name`, `description` | null}.
  - `MealPlanDayRequest` {`notes` | null (maxLength 2000), `meals` `MealRequest[]` (maxItems 8)}.
  - `MealRequest` {`mealType`, `name` | null (maxLength 60), `timeOfDay` string | null (pattern `^([01]\d|2[0-3]):[0-5]\d$`), `items` `MealItemRequest[]` (maxItems 30)}.
  - `MealItemRequest` {`kind`, `foodId` | null, `quantityG` | null, `portionCount` | null, `recipeId` | null, `servings` | null (0.25–20)}.
  - `Nutrients` {`kcal`, `proteinG`, `carbsG`, `fatG`, `fibreG`}.
  - `MealItemIngredient` {`id`, `foodId`, `foodName`, `foodOwner` (`FoodOwner`), `foodDeleted`, `quantityG`, `nutrients` `Nutrients`}.
  - `MealItem` {`id`, `kind`, `foodId` | null, `foodName` | null, `foodOwner` | null, `foodDeleted` | null, `portionName` | null, `portionG` | null, `quantityG` | null, `portionCount` | null, `recipeId` | null, `recipeTitle` | null, `recipeDeleted` | null, `servings` | null, `nutrients`, `ingredients` `MealItemIngredient[]` (empty for `FOOD`)}.
  - `Meal` {`id`, `mealType`, `name` | null, `timeOfDay` | null, `items`, `totals` `Nutrients`}.
  - `MealPlanDay` {`dayIndex`, `notes` | null, `meals`, `totals` `Nutrients`}.
  - `MealPlan` {`id`, `name`, `description` | null, `cycleDays`, `days` (ordered by `dayIndex`), `createdAt`, `updatedAt`}.
  - `MealPlanSummary` {`id`, `name`, `description` | null, `cycleDays`, `updatedAt`}.
  - `MealPlanPage` {`items`, `page`, `size`, `totalItems`, `totalPages`}.
- Fixtures in `app/test/support/fixtures.dart`:
  - `nutrientsJson({double kcal = 0, proteinG = 0, carbsG = 0, fatG = 0, fibreG = 0})`;
  - `mealItemJson({String id = 'mi1', String kind = 'FOOD', String? foodId = 'f1', String? foodName = 'Oats', double? quantityG = 80, String? recipeId, String? recipeTitle, double? servings, Map<String, dynamic>? nutrients, List<Map<String, dynamic>> ingredients = const []})` (`foodOwner` 'OWN' and `foodDeleted` false for FOOD; the recipe fields null; for RECIPE, the food fields null and `recipeDeleted` false);
  - `mealJson({String id = 'm1', String mealType = 'BREAKFAST', String? name, String? timeOfDay, List<Map<String, dynamic>>? items, Map<String, dynamic>? totals})`;
  - `mealPlanDayJson({int dayIndex = 0, String? notes, List<Map<String, dynamic>> meals = const [], Map<String, dynamic>? totals})`;
  - `mealPlanJson({String id = 'mp1', String name = 'Cut 2000', String? description, int cycleDays = 1, List<Map<String, dynamic>>? days})` (days default to `cycleDays` empty days);
  - `mealPlanSummaryJson(...)` and `mealPlanPageJson(items, {page = 0, totalPages = 1})`.

- [ ] **Step 1:** Edit `openapi.yaml` as above.
- [ ] **Step 2:** Regenerate the client. `cd app && flutter analyze` must be clean. Note the generated Dart names in the report.
- [ ] **Step 3:** Add the fixtures. `flutter test` must pass.
- [ ] **Step 4:** Commit `feat(api): meal-plan templates contract`. `OpenApiContractCoverageTest` stays red until Task 4.

### Task 2: Schema, entities and the explicit FOOD_IN_USE check

**Files:**
- Create:
  - `backend/src/main/resources/db/migration/V20__meal_plan.sql`
  - `nutrition/entity/MealPlan.java`, `MealPlanDay.java`, `Meal.java`, `MealItem.java`, `MealItemIngredient.java`, `MealType.java`, `MealItemKind.java`, `MealPlanStatus.java`
  - `nutrition/repository/MealPlanRepository.java`, `FoodUsageQuery.java`
- Modify: `IntegrationTestBase.java` (TRUNCATE adds `meal_plan, meal_plan_day, meal, meal_item, meal_item_ingredient`), `SchemaConstraintsTest.java`, `nutrition/service/FoodService.java`, `FoodsTest.java`

**Interfaces:**
- Produces:
  - Entities mirror the tables. The tree is held by `@OneToMany(mappedBy, cascade = ALL, orphanRemoval = true)` collections:
    - `MealPlan.days` with `@OrderBy("dayIndex")`;
    - `MealPlanDay.meals`, `Meal.items` and `MealItem.ingredients`, each with `@OrderBy("position")`.
    - Back references are `@ManyToOne(fetch = LAZY, optional = false)`.
    - `MealPlan` has `touch(Instant)` (as `Recipe.touch`).
  - `MealPlanStatus { ACTIVE, ENDED }`.
  - `MealPlanRepository extends JpaRepository<MealPlan, UUID>` with `Optional<MealPlan> findByIdAndCoachIdAndClientIdIsNull(UUID id, UUID coachId)`.
  - `FoodUsageQuery.isUsed(UUID foodId)` → boolean: one `SELECT EXISTS` over `recipe_ingredient`, `meal_item` and `meal_item_ingredient`.
  - `FoodService.delete` for a CLIENT food: `if (usage.isUsed(id)) throw 409 FOOD_IN_USE`, then delete. Keep the existing catch as a fallback.

Migration:

```sql
CREATE TABLE meal_plan (
    id                 uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    coach_id           uuid         NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    name               varchar(120) NOT NULL,
    description        text,
    cycle_days         int          NOT NULL,
    client_id          uuid REFERENCES app_user (id) ON DELETE CASCADE,
    source_template_id uuid REFERENCES meal_plan (id) ON DELETE SET NULL,
    start_date         date,
    length_days        int,
    status             varchar(10),
    ended_at           timestamptz,
    created_at         timestamptz  NOT NULL DEFAULT now(),
    updated_at         timestamptz  NOT NULL DEFAULT now(),
    CONSTRAINT ck_meal_plan_cycle CHECK (cycle_days BETWEEN 1 AND 14),
    CONSTRAINT ck_meal_plan_length CHECK (length_days IS NULL OR length_days BETWEEN 1 AND 90),
    CONSTRAINT ck_meal_plan_status CHECK (status IS NULL OR status IN ('ACTIVE', 'ENDED')),
    CONSTRAINT ck_meal_plan_copy CHECK ((client_id IS NULL) = (start_date IS NULL)
        AND (client_id IS NULL) = (length_days IS NULL) AND (client_id IS NULL) = (status IS NULL)),
    CONSTRAINT ck_meal_plan_ended CHECK ((status IS NULL AND ended_at IS NULL) OR (status = 'ACTIVE' AND ended_at IS NULL)
        OR (status = 'ENDED' AND ended_at IS NOT NULL))
);

CREATE INDEX ix_meal_plan_coach_templates ON meal_plan (coach_id, lower(name)) WHERE client_id IS NULL;
CREATE INDEX ix_meal_plan_client ON meal_plan (client_id, start_date) WHERE client_id IS NOT NULL;

CREATE TABLE meal_plan_day (
    id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    meal_plan_id uuid NOT NULL REFERENCES meal_plan (id) ON DELETE CASCADE,
    day_index    int  NOT NULL,
    notes        text,
    CONSTRAINT ck_meal_plan_day_index CHECK (day_index BETWEEN 0 AND 89),
    -- Deleting a day shifts the later ones with one UPDATE; a deferrable key is checked at the end of the statement.
    CONSTRAINT uq_meal_plan_day UNIQUE (meal_plan_id, day_index) DEFERRABLE INITIALLY IMMEDIATE
);

CREATE TABLE meal (
    id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    meal_plan_day_id uuid        NOT NULL REFERENCES meal_plan_day (id) ON DELETE CASCADE,
    meal_type        varchar(10) NOT NULL,
    name             varchar(60),
    time_of_day      time,
    position         int         NOT NULL,
    CONSTRAINT ck_meal_type CHECK (meal_type IN ('BREAKFAST', 'LUNCH', 'DINNER', 'SNACK')),
    CONSTRAINT ck_meal_position CHECK (position >= 1)
);

CREATE INDEX ix_meal_day ON meal (meal_plan_day_id);

-- food / recipe FKs are deferred so deleting an account can remove its plans, foods and recipes in one cascade
-- (each cascade runs as its own inner statement). Hard deletes of foods are guarded in FoodService instead.
CREATE TABLE meal_item (
    id                     uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    meal_id                uuid           NOT NULL REFERENCES meal (id) ON DELETE CASCADE,
    kind                   varchar(6)     NOT NULL,
    position               int            NOT NULL,
    food_id                uuid REFERENCES food (id) DEFERRABLE INITIALLY DEFERRED,
    quantity_g             numeric(6, 1),
    portion_count          numeric(4, 2),
    recipe_id              uuid REFERENCES recipe (id) DEFERRABLE INITIALLY DEFERRED,
    servings               numeric(4, 2),
    kcal                   numeric(10, 1) NOT NULL,
    protein_g              numeric(10, 1) NOT NULL,
    carbs_g                numeric(10, 1) NOT NULL,
    fat_g                  numeric(10, 1) NOT NULL,
    fibre_g                numeric(10, 1) NOT NULL,
    original_quantity_g    numeric(6, 1),
    original_portion_count numeric(4, 2),
    original_servings      numeric(4, 2),
    added_by_client        boolean        NOT NULL DEFAULT false,
    is_removed             boolean        NOT NULL DEFAULT false,
    modified_by            uuid REFERENCES app_user (id) ON DELETE SET NULL,
    modified_at            timestamptz,
    CONSTRAINT ck_meal_item_kind CHECK (
        (kind = 'FOOD' AND food_id IS NOT NULL AND quantity_g IS NOT NULL AND recipe_id IS NULL AND servings IS NULL)
        OR (kind = 'RECIPE' AND recipe_id IS NOT NULL AND servings IS NOT NULL AND food_id IS NULL
            AND quantity_g IS NULL AND portion_count IS NULL)),
    CONSTRAINT ck_meal_item_quantity CHECK (quantity_g IS NULL OR quantity_g BETWEEN 1 AND 5000),
    CONSTRAINT ck_meal_item_portions CHECK (portion_count IS NULL OR portion_count BETWEEN 0.25 AND 50),
    CONSTRAINT ck_meal_item_servings CHECK (servings IS NULL OR servings BETWEEN 0.25 AND 20),
    CONSTRAINT ck_meal_item_position CHECK (position >= 1)
);

CREATE INDEX ix_meal_item_meal ON meal_item (meal_id);
CREATE INDEX ix_meal_item_food ON meal_item (food_id) WHERE food_id IS NOT NULL;
CREATE INDEX ix_meal_item_recipe ON meal_item (recipe_id) WHERE recipe_id IS NOT NULL;

CREATE TABLE meal_item_ingredient (
    id                          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    meal_item_id                uuid          NOT NULL REFERENCES meal_item (id) ON DELETE CASCADE,
    food_id                     uuid          NOT NULL REFERENCES food (id) DEFERRABLE INITIALLY DEFERRED,
    source_recipe_ingredient_id uuid REFERENCES recipe_ingredient (id) ON DELETE SET NULL,
    quantity_g                  numeric(8, 1) NOT NULL,
    portion_count               numeric(4, 2),
    original_quantity_g         numeric(8, 1),
    added_by_client             boolean       NOT NULL DEFAULT false,
    is_removed                  boolean       NOT NULL DEFAULT false,
    kcal                        numeric(8, 1) NOT NULL,
    protein_g                   numeric(8, 1) NOT NULL,
    carbs_g                     numeric(8, 1) NOT NULL,
    fat_g                       numeric(8, 1) NOT NULL,
    fibre_g                     numeric(8, 1) NOT NULL,
    modified_by                 uuid REFERENCES app_user (id) ON DELETE SET NULL,
    modified_at                 timestamptz,
    position                    int           NOT NULL,
    CONSTRAINT ck_meal_item_ingredient_quantity CHECK (quantity_g BETWEEN 0 AND 100000),
    CONSTRAINT ck_meal_item_ingredient_portions CHECK (portion_count IS NULL OR portion_count BETWEEN 0.25 AND 50),
    CONSTRAINT ck_meal_item_ingredient_position CHECK (position >= 1)
);

CREATE INDEX ix_meal_item_ingredient_item ON meal_item_ingredient (meal_item_id);
CREATE INDEX ix_meal_item_ingredient_food ON meal_item_ingredient (food_id);
```

- [ ] **Step 1: Failing tests.**
  - `SchemaConstraintsTest`:
    - `mealPlanCopyColumnsAllOrNone`: `client_id` without `start_date` → `ck_meal_plan_copy`.
    - `mealPlanRanges`: cycle 0 and 15 → `ck_meal_plan_cycle`; status 'DRAFT' → `ck_meal_plan_status`; ENDED without `ended_at`, and a template (no status) with `ended_at` → `ck_meal_plan_ended`.
    - `mealPlanDayUniqueButShiftable`: a duplicate `(plan, index)` → `uq_meal_plan_day`, while the shift `UPDATE` of days 2 and 3 to 1 and 2 after deleting day 1 succeeds.
    - `mealItemKindShape`: FOOD without `quantity_g`, RECIPE with `food_id`, FOOD with `servings` → `ck_meal_item_kind`; valid rows of each kind are accepted.
    - `mealItemRanges`: servings 0.24 and 20.01 → `ck_meal_item_servings`; quantity 5000.1 → `ck_meal_item_quantity`.
    - `mealTreeCascades`: deleting the plan removes days, meals, items and ingredients.
    - `coachDeletionRemovesMealPlans`: a coach owns a food, a recipe using it, and a template with a FOOD item (own food), a FOOD item (library) and a RECIPE item with an ingredient row. Delete the `app_user` → all gone; the library food remains.
  - `FoodsTest.clientFoodInMealPlanIsInUse`: a client food referenced by a `meal_item` inserted by JDBC (in a template row of the client's coach) → DELETE `/foods/{id}` answers 409 `FOOD_IN_USE` and the food still exists. The same for a `meal_item_ingredient` reference.
- [ ] **Step 2:** `cd backend && ./mvnw test -Dtest='SchemaConstraintsTest,FoodsTest'` → FAIL.
- [ ] **Step 3:** Implement the migration, entities, repository, `FoodUsageQuery` and the `FoodService` check.
- [ ] **Step 4:** Run the same command → PASS. Then `./mvnw test -Dtest='!OpenApiContractCoverageTest'` → PASS.
- [ ] **Step 5:** Commit `feat(backend): meal-plan schema; explicit FOOD_IN_USE check`.

### Task 3: Create, read and save a day

**Files:**
- Create:
  - `nutrition/dto/`: `MealPlanCreateRequest`, `MealPlanDetailsRequest`, `MealPlanDayRequest`, `MealRequest`, `MealItemRequest`, `MealPlanResponse`, `MealPlanDayResponse`, `MealResponse`, `MealItemResponse`, `MealItemIngredientResponse`, `NutrientsResponse` (records)
  - `nutrition/service/MealPlanService.java`, `MealPlanCalculator.java`, `MealPlanContentValidator.java`, `MealPlanResponses.java` (assembles the response)
  - `nutrition/controller/MealPlanController.java`
  - Test: `backend/src/test/java/com/anafitlab/backend/nutrition/MealPlanDaysTest.java`
- Modify: `common/security/SecurityConfig.java` (`/meal-plans`, `/meal-plans/**` → `hasRole("COACH")`), `messages*.properties` (all five codes)

**Interfaces:**
- Consumes:
  - `NutritionMath.forFood`, `Nutrients` (`plus`; the response uses unrounded sums of already rounded rows, so no extra rounding is needed);
  - `FoodListQuery.findRefs`;
  - `FoodRepository`, `RecipeRepository`;
  - `RequestLocaleResolver.resolveContentLanguage`;
  - the Task 2 entities.
- Produces:
  - `MealPlanCalculator`:
    - `void snapshotFood(MealItem item, Food food, BigDecimal grams)`;
    - `void snapshotRecipe(MealItem item, Recipe recipe, Map<UUID, Food> ingredientFoods, BigDecimal servings)`. It clears and rebuilds `item.ingredients`, then sets the item values to their sum.
    - `static Nutrients totals(Collection<MealItem>)` and `static Nutrients dayTotals(MealPlanDay)`.
  - `MealPlanContentValidator`:
    - `void checkShape(MealPlanDayRequest)` (meal and item counts);
    - `List<ResolvedMeal> resolve(MealPlanDayRequest, Map<UUID, Food>, Set<UUID> allowedFoodIds, Map<UUID, Recipe>, Set<UUID> allowedRecipeIds)`;
    - records `ResolvedMeal(MealType type, String name, LocalTime time, List<ResolvedItem> items)` and `ResolvedItem(MealItemKind kind, Food food, BigDecimal quantityG, BigDecimal portionCount, Recipe recipe, BigDecimal servings)`.
  - `MealPlanService`:
    - `MealPlanResponse create(CurrentUser, MealPlanCreateRequest, String language)` creates `cycleDays` empty days;
    - `MealPlanResponse get(CurrentUser, UUID, String language)`;
    - `MealPlanResponse saveDay(CurrentUser, UUID, int dayIndex, MealPlanDayRequest, String language)`;
    - `MealPlan loadOwn(CurrentUser, UUID)` and `MealPlanDay requireDay(MealPlan, int)` (404 `MEAL_PLAN_NOT_FOUND`), both for Task 4.
  - `MealPlanResponses.of(MealPlan, String language, UUID callerId)` → `MealPlanResponse`. It makes one `findRefs` call for every food id in the tree and one `findAllById` for the recipe ids.
  - `MealPlanController`: create, get and saveDay only (Task 4 adds the rest).

`saveDay` steps:
1. Load the plan and require the day.
2. Run `checkShape`.
3. Load the requested foods and recipes. Also load the ingredient foods of the requested recipes: one `findAllById` over all their `recipe_ingredient.food_id`s.
4. Build the allowed sets: the global rules plus the ids already used in this day.
5. Run `resolve`.
6. Set the day's `notes` and clear its `meals`. Then build meals and items with positions, `snapshotFood` / `snapshotRecipe` each item, and call `plan.touch(clock.instant())`.
7. `saveAndFlush`, then return the response.

- [ ] **Step 1: Failing tests** in `MealPlanDaysTest` (MockMvc, `TestFixtures`, foods and recipes created through the API, library foods from the V18 seed):
  - **Access:**
    - `requiresAuthentication` (401);
    - `clientAndAdminForbidden` (403 on POST `/meal-plans`);
    - `otherCoachGets404` (GET and PUT day);
    - `dayIndexOutOfRange404` (PUT day 7 on a 7-day plan).
  - **Create and save:**
    - `createMakesEmptyDays`: `cycleDays: 3` → 201 with 3 days (`dayIndex` 0–2), empty meals and zero totals. A default with no `cycleDays` gives 7.
    - `saveDayWithFoodItems`: breakfast with 80 g own oats and 2 portions of library `Whole egg`, lunch with 150 g library food. Item values = `forFood`. The meal totals and day totals are the sums. The egg's `portionCount` is 2.00, `quantityG` 100.0, and `foodOwner` LIBRARY. Names are in RO with `Accept-Language: ro`.
  - **Recipes:**
    - `recipeItemCopiesScaledIngredients`: a recipe with 2 servings (80 g oats, 200 g milk), item servings 1.5 → ingredients 60.0 g and 150.0 g, the values per ingredient, the item values = their sum, and `recipeTitle` set.
    - `recipeEditDoesNotReachSavedDay`: save a day with the recipe, PUT the recipe with 100 g oats → GET the plan still shows 60.0 g. Saving the day again (same body) → 75.0 g.
  - **Replacement:**
    - `saveReplacesDay`: a second PUT with one meal → only that meal remains, with new item ids.
  - **Validation:**
    - `validationCodes`, one case per code:
      - 9 meals → `TOO_MANY` on `meals`;
      - 31 items → `TOO_MANY` on `meals[0].items`;
      - FOOD without an amount → `REQUIRED` on `meals[0].items[0].quantityG`;
      - FOOD with `servings` → `NOT_ALLOWED` on `meals[0].items[0].servings`;
      - RECIPE without `servings` → `REQUIRED`;
      - servings 20.01 → `OUT_OF_RANGE`;
      - bad `timeOfDay` "25:00" → 400;
      - meal name of 61 characters → `TOO_LONG`.
    - `foodAndRecipeNotAllowed`: a client's food, another coach's food, another coach's recipe and an unknown recipe id, all in one request → `FOOD_NOT_ALLOWED` / `RECIPE_NOT_ALLOWED` at each index, together.
  - **Deleted content:**
    - `deletedFoodAndRecipeStayInDay`: save a day with own food F and recipe R, then delete both.
      - GET → `foodDeleted` and `recipeDeleted` true.
      - PUT the same day body → 200.
      - PUT another day with F → `FOOD_NOT_ALLOWED`; with R → `RECIPE_NOT_ALLOWED`.
  - **Limits:**
    - `largestDayFits`: 8 meals × 30 items of 5000 g of a 900 kcal food → 200; day kcal 10800000.0.
- [ ] **Step 2:** `./mvnw test -Dtest=MealPlanDaysTest` → FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run the same command → PASS. Then `./mvnw test -Dtest='!OpenApiContractCoverageTest'` → PASS.
- [ ] **Step 5:** Commit `feat(backend): create meal-plan templates and save days`.

### Task 4: List, details, delete, duplicate and day management

**Files:**
- Create: `nutrition/repository/MealPlanListQuery.java`, `nutrition/service/MealPlanDays.java` (add, duplicate and delete a day, deep copy helpers); test `MealPlanTemplatesTest.java`
- Modify: `MealPlanService.java`, `MealPlanController.java`

**Interfaces:**
- Consumes: Task 3 (`loadOwn`, `requireDay`, `MealPlanResponses.of`); `DiacriticFolding`; `LikePatterns.contains`.
- Produces:
  - `MealPlanListQuery.find(UUID coachId, String search, int page, int size)` → `Result(List<Row> rows, long total)`, where `Row(UUID id, String name, String description, int cycleDays, Instant updatedAt)`. Templates only; ordering as in Task 1; search on the folded name.
  - `MealPlanService`:
    - `list(CurrentUser, q, page, size)`;
    - `updateDetails(CurrentUser, UUID, MealPlanDetailsRequest, String language)`;
    - `delete(CurrentUser, UUID)`;
    - `duplicate(CurrentUser, UUID, String language)`;
    - `addDay(CurrentUser, UUID, String language)`, `duplicateDay(CurrentUser, UUID, int, String language)`, `deleteDay(CurrentUser, UUID, int, String language)`.
  - `MealPlanDays.copyDay(MealPlanDay source, int newIndex)` → a deep copy (stored values, `source_recipe_ingredient_id` kept). `duplicate` and `duplicateDay` share it.
  - `deleteDay`: remove the day from `plan.days`, flush, run the shift `UPDATE` through `NamedParameterJdbcTemplate`, call `cycle_days - 1` and `touch`, then clear and re-read the persistence context before building the response. The day indexes changed in SQL, under the entities.

- [ ] **Step 1: Failing tests** in `MealPlanTemplatesTest`:
  - **List:**
    - `listsOwnTemplatesOnly`: another coach's template is absent.
    - `searchNameCaseAndDiacriticInsensitive`: "SLABIRE" finds "Slăbire 1800".
    - `orderNewestFirstWithoutQuery`; `orderByNameWithQuery`, which creates "alpha" **before** "Zeta" so that the two orders differ.
    - `pagination`.
  - **Details and delete:**
    - `updateDetails`: name and description change; days are untouched; `updatedAt` moves.
    - `deleteIsHard`: 204; the rows are gone (cascade); GET → 404.
  - **Duplicate:**
    - `duplicateCopiesEverything`: a template with 2 saved days (food and recipe items) → the copy is named "X (copy)", has the same content, totals and `cycleDays`, and new ids.
    - `duplicateNameCutTo120`.
    - `duplicateIsIndependent`: saving a copy's day leaves the original unchanged.
  - **Days:**
    - `addDayAppendsEmpty`: 3 → 4, and the new day 3 is empty.
    - `addDayMax14`: 409 `MEAL_PLAN_MAX_DAYS`.
    - `duplicateDayAppendsCopy`: day 0 copied as the last day, with the same totals.
    - `duplicateDayMax14`.
    - `deleteMiddleDayShiftsLaterDays`: 4 days with distinct notes; delete day 1 → days 0, 1, 2 hold the old 0, 2, 3, and `cycleDays` is 3.
    - `cannotDeleteLastDay`: 409 `MEAL_PLAN_LAST_DAY`.
  - **Access:**
    - `otherCoach404` on every endpoint.
- [ ] **Step 2:** `./mvnw test -Dtest=MealPlanTemplatesTest` → FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run the same command → PASS. Then the full `./mvnw test` → PASS, including `OpenApiContractCoverageTest`.
- [ ] **Step 5:** Commit `feat(backend): meal-plan template list, duplicate and day management`.

### Task 5: App meal-plan list and Meal plans tab

**Files:**
- Create:
  - `app/lib/features/nutrition/meal_plans/meal_plans_repository.dart`, `meal_plan_list_query.dart`, `meal_plan_labels.dart`
  - `app/lib/features/nutrition/coach/meal_plans_page.dart`, `new_meal_plan_dialog.dart`
  - Tests: `app/test/features/nutrition/meal_plans_page_test.dart`, `meal_plan_list_query_test.dart`
- Modify:
  - `nutrition_tabs.dart`: three tabs.
  - `router.dart`:
    - `Routes.coachMealPlans = '/coach/nutrition/meal-plans'`, `static String coachMealPlan(String id)` and `static String coachMealPlanDay(String id, int dayIndex)` (`'$coachMealPlans/$id/days/$dayIndex'`, where `dayIndex` is zero-based in code and the URL shows `dayIndex + 1`);
    - the plan and day routes may point at stubs `MealPlanPage({required String id})` and `MealDayEditorPage({required String id, required int dayIndex})` in `coach/meal_plan_page.dart` and `coach/meal_day_editor_page.dart`;
    - the day route uses `onExit: confirmLeave`;
    - auth guard entries, as for recipes.
  - Arb files and `error_messages.dart` (the five codes).

**Interfaces:**
- Consumes: the generated meal-plan client; `list_page_parts.dart`; `showConfirmDialog`; `FormErrorBanner`.
- Produces:
  - `MealPlanListQuery` (search, page; value equality; the same URL helper names as `RecipeListQuery`).
  - `MealPlansRepository` with `list`, `get`, `create`, `updateDetails`, `delete`, `duplicate`, `addDay`, `duplicateDay`, `deleteDay` and `saveDay`, plus `mealPlansRepositoryProvider`.
  - `mealPlanListProvider` (`autoDispose.family<MealPlanPage, MealPlanListQuery>`).
  - `mealPlanProvider` (`autoDispose.family<MealPlan, String>`, which watches the locale).
  - Neither provider retries.
  - `meal_plan_labels.dart`: `String mealTypeLabel(AppLocalizations l, MealType t)` and `String mealPlanDaysLabel(AppLocalizations l, int n)`.
  - `Future<MealPlan?> showNewMealPlanDialog(BuildContext)` with Name, Description and Cycle length. The cycle length is a dropdown of 1–14 with default 7. Server field errors appear under the fields.
  - `MealPlansPage({required MealPlanListQuery query})`.

The list page works like `CoachRecipesPage`:
- search, list, pager;
- "New meal plan" opens the dialog; on success it goes to `Routes.coachMealPlan(id)`;
- a row shows the name, the description's first line and "7 days";
- tapping a row opens the plan;
- the row menu has **Duplicate** (then reload and a snackbar) and **Delete** (with confirmation, then reload);
- empty, no-match and error states.

**Strings (EN / RO):**
- `nutritionTabMealPlans`: "Meal plans" / "Planuri alimentare"
- `mealPlanNew`: "New meal plan" / "Plan alimentar nou"
- `mealPlanSearch`: "Search meal plans" / "Caută planuri alimentare"
- `mealPlanName`: "Name" / "Nume"
- `mealPlanDescription`: "Description (optional)" / "Descriere (opțional)"
- `mealPlanCycleDays`: "Cycle length" / "Lungimea ciclului"
- `mealPlanDaysCount`: EN `{count, plural, =1{1 day} other{{count} days}}`; RO `{count, plural, =1{1 zi} few{{count} zile} other{{count} de zile}}`
- `mealPlanDuplicate`: "Duplicate" / "Duplică"
- `mealPlanDuplicated`: "Copy created" / "Copie creată"
- `mealPlanDelete`: "Delete meal plan" / "Șterge planul"
- `mealPlanDeleteConfirm`: "Delete {name}?" / "Ștergi {name}?"
- `mealPlansEmpty`: "No meal plans yet. Create a template and assign it to clients later." / "Niciun plan alimentar încă. Creează un șablon și atribuie-l ulterior clienților."
- `mealPlansNoMatch`: "No meal plan matches your search." / "Niciun plan alimentar nu se potrivește căutării."
- `mealPlansLoadError`: "Couldn't load the meal plans." / "Planurile alimentare nu s-au putut încărca."
- Meal types:
  - `mealTypeBreakfast`: "Breakfast" / "Mic dejun"
  - `mealTypeLunch`: "Lunch" / "Prânz"
  - `mealTypeDinner`: "Dinner" / "Cină"
  - `mealTypeSnack`: "Snack" / "Gustare"
- The five error texts.

- [ ] **Step 1: Failing tests:**
  - `meal_plan_list_query_test.dart`: the URL round trip.
  - `meal_plans_page_test.dart`:
    - `listsPlans` (RO: "7 zile", "1 zi");
    - `searchUpdatesQuery`;
    - `newPlanDialogCreatesAndOpens` (POST body `cycleDays` 7 → `/coach/nutrition/meal-plans/mp1`);
    - `duplicateReloads`;
    - `deleteAsksAndReloads`;
    - `showsEmptyState`;
    - `mealPlansTabNavigates`.
- [ ] **Step 2:** `cd app && flutter test test/features/nutrition` → FAIL.
- [ ] **Step 3:** Implement, then add the arb entries and run `flutter gen-l10n`.
- [ ] **Step 4:** Same command → PASS. `flutter analyze` must be clean and `flutter test` must pass.
- [ ] **Step 5:** Commit `feat(app): meal plans tab and list`.

### Task 6: Shared amount input and recipe picker

**Files:**
- Create:
  - `app/lib/features/nutrition/foods/food_amount_input.dart`
  - `app/lib/features/nutrition/recipes/recipe_picker_sheet.dart`
  - Tests: `app/test/features/nutrition/food_amount_input_test.dart`, `recipe_picker_sheet_test.dart`
- Modify: `app/lib/features/nutrition/recipes/ingredient_row.dart` (use `FoodAmountInput`), arb files

**Interfaces:**
- Consumes: `recipeListProvider`, `RecipeListQuery`, `list_page_parts.dart`, `macroLine`, `nutritionNumber`.
- Produces:
  - `FoodAmountInput({required String amountText, required bool inPortions, String? portionName, double? portionG, required ValueChanged<String> onAmountChanged, required ValueChanged<bool> onUnitChanged, String? errorText, bool enabled = true})`.
    - It is the amount field (decimal comma accepted) plus the `g | <portionName>` toggle, which shows only when the food has a portion.
    - It moves out of `IngredientRow` with no visible change: the recipe editor tests stay green unchanged.
  - `Future<RecipeSummary?> showRecipePickerSheet(BuildContext context)`. It is shaped like `showFoodPickerSheet` (same sizing, debounced search, pager) and lists the coach's recipes with title, servings and kcal per serving. Tapping a recipe pops the `RecipeSummary`. Shared layout code with the food picker should be factored (e.g. a `PickerSheetScaffold` in `foods/food_picker_sheet.dart` or `list_page_parts.dart`) rather than copied.

**Strings:** `recipePickerTitle` "Choose a recipe" / "Alege o rețetă".

- [ ] **Step 1: Failing tests:**
  - `food_amount_input_test.dart`:
    - `toggleOnlyWithPortion`;
    - `switchingUnitKeepsText`;
    - `showsError`.
  - `recipe_picker_sheet_test.dart`:
    - `listsRecipes`;
    - `searchSendsQuery`;
    - `tapReturnsRecipe`;
    - `fitsAt390px`.
  - The existing recipe editor tests must still pass.
- [ ] **Step 2:** `cd app && flutter test test/features/nutrition` → FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Same command → PASS. `flutter analyze` must be clean and `flutter test` must pass.
- [ ] **Step 5:** Commit `feat(app): shared food amount input and recipe picker`.

### Task 7: Meal-plan page

**Files:**
- Create:
  - `app/lib/features/nutrition/coach/meal_plan_page.dart` (replaces the Task 5 stub)
  - `app/lib/features/nutrition/meal_plans/meal_day_view.dart` (read-only meal cards with items and totals)
  - `app/lib/features/nutrition/meal_plans/plan_details_dialog.dart`
  - Test: `app/test/features/nutrition/meal_plan_page_test.dart`
- Modify: arb files

**Interfaces:**
- Consumes: Task 5 (`mealPlanProvider`, `MealPlansRepository`, routes, labels); `macroLine`, `nutritionNumber`, `portionLabel`.
- Produces:
  - `MealPlanPage({required String id})`.
  - `MealDayView({required MealPlanDay day})`. Task 8 does not reuse it; 6b may.
  - `Future<bool> showPlanDetailsDialog(BuildContext, MealPlan plan)`: name and description → `updateDetails`.

**Page layout,** top to bottom:
- a header with a back arrow (`Routes.coachMealPlans`), the plan name, and an edit button that opens the details dialog;
- the description;
- a row of day chips "Day 1 … Day N" (`FilterChip`s in a horizontally scrolling `Wrap`/`ListView`), plus an "Add day" chip (disabled at 14). The selected day is page state; it defaults to 0 and is clamped after a delete;
- for the selected day:
  - a totals card: kcal, then `macroLine` of the day totals;
  - the day's notes;
  - `MealDayView`: one card per meal with the type label or name, the time, the meal kcal and macro line, then items. A FOOD item shows the name, the amount ("80 g", or "2 eggs (100 g)" via `portionLabel` style), kcal and the tags (Library / Deleted food). A RECIPE item shows the title, "1,5 portions", kcal and a Deleted tag; its ingredients are listed indented and smaller (name, grams).
  - Empty day: "No meals yet.";
  - actions **Edit day** (→ `Routes.coachMealPlanDay(id, i)`), **Duplicate day** and **Delete day** (with confirmation).
- The server's 409 answers are shown as snackbars with their messages.
- After any change, the page refreshes from the returned `MealPlan`: invalidate `mealPlanProvider(id)` and `mealPlanListProvider`.

**Strings (EN / RO):**
- `mealPlanDayLabel`: "Day {n}" / "Ziua {n}"
- `mealPlanAddDay`: "Add day" / "Adaugă o zi"
- `mealPlanEditDay`: "Edit day" / "Editează ziua"
- `mealPlanDuplicateDay`: "Duplicate day" / "Duplică ziua"
- `mealPlanDeleteDay`: "Delete day" / "Șterge ziua"
- `mealPlanDeleteDayConfirm`: "Delete day {n}? Later days move up." / "Ștergi ziua {n}? Zilele următoare se mută cu o poziție."
- `mealPlanDayEmpty`: "No meals yet." / "Nicio masă încă."
- `mealPlanDayTotal`: "Day total" / "Total zi"
- `mealPlanEditDetails`: "Edit details" / "Editează detaliile"
- `mealItemServings`: EN `{count} servings`; RO `{count} porții` (`count` is a formatted string, so "1,5 porții")
- `mealItemRecipe`: "Recipe" / "Rețetă"

- [ ] **Step 1: Failing tests** in `meal_plan_page_test.dart`:
  - `showsDaysAndSelectedDayTotals` (RO decimal comma, day chips);
  - `switchingDayShowsItsMeals`;
  - `recipeItemShowsIngredients`;
  - `addDayCallsEndpoint` (POST `/meal-plans/mp1/days`; the chip for the new day appears);
  - `addDayDisabledAt14`;
  - `deleteDayAsksAndClampsSelection` (delete the last selected day → the previous day is selected);
  - `lastDayDeleteShowsMessage` (409 → snackbar text);
  - `editDayNavigates`;
  - `editDetailsSaves`;
  - `fitsAt390px` (RO, 14 day chips, a long meal name).
- [ ] **Step 2:** `cd app && flutter test test/features/nutrition/meal_plan_page_test.dart` → FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Same command → PASS. `flutter analyze` must be clean and `flutter test` must pass.
- [ ] **Step 5:** Commit `feat(app): meal plan page`.

### Task 8: Day editor

**Files:**
- Create:
  - `app/lib/features/nutrition/meal_plans/meal_day_draft.dart`
  - `app/lib/features/nutrition/meal_plans/meal_card_editor.dart`
  - `app/lib/features/nutrition/coach/meal_day_editor_page.dart` (replaces the stub)
  - Tests: `app/test/features/nutrition/meal_day_draft_test.dart`, `meal_day_editor_page_test.dart`
- Modify:
  - `app/lib/features/coach/workouts/library/unsaved_changes.dart`: add `mixin UnsavedChangesReporter<T extends ConsumerStatefulWidget> on ConsumerState<T>`, with `bool get hasUnsavedChanges`, `void reportUnsavedChanges()` and the dispose clean-up, moved from `RecipeEditorPage`.
  - `recipe_editor_page.dart`: use the mixin; behaviour unchanged, and its tests stay green.
  - Arb files.

**Interfaces:**
- Consumes:
  - Task 5: repository, `mealPlanProvider`, routes, labels.
  - Task 6: `FoodAmountInput`, `showRecipePickerSheet`.
  - `showFoodPickerSheet`, `DraftTextField`, `parseDecimal`, `FormErrorBanner`, `nutritionNumber`, `macroLine`.
- Produces:
  - `MealDayEditorPage({required String id, required int dayIndex})`.
  - `MealDayDraft` (immutable): `notes` and `List<MealDraft> meals`.
    - `MealDraft`: `key`, `MealType type`, `name`, `time` (`String` `HH:mm` or empty), `List<MealItemDraft> items`.
    - `MealItemDraft`: `key`, `kind`, and either the food fields (`foodId`, `foodName`, `foodOwner`, `foodDeleted`, `portionName`, `portionG`, `amountText`, `inPortions`) or the recipe fields (`recipeId`, `recipeTitle`, `recipeDeleted`, `servingsText`).
    - `MealDayDraft.fromDay(MealPlanDay, {String decimalSeparator})`.
    - `MealPlanDayRequest? toRequest(Map<String, String> errorsOut)`. Its client-side checks mirror the Global Constraints, using the server's field paths.
    - `MealItemDraft.fromFood(Food)` starts at 100 g, or 1 portion when the food has one. `MealItemDraft.fromRecipe(RecipeSummary)` starts at "1" serving.

**Page layout:**
- A header: back (→ `Routes.coachMealPlan(id)`), "Day {n} · {plan name}", and Save.
- `FormErrorBanner`, then Notes.
- One card per meal (`MealCardEditor`):
  - the type dropdown, the optional name field and an optional time field ("HH:mm" text with validation; no time picker needed);
  - a remove-meal button and move up/down buttons;
  - its items:
    - FOOD: name and tags, `FoodAmountInput`, saved kcal (hidden while dirty), remove, up/down;
    - RECIPE: title and tag, a servings field (decimal comma), saved kcal, remove, up/down; the ingredients are shown read-only, as on the plan page;
  - **Add food** (`showFoodPickerSheet`) and **Add recipe** (`showRecipePickerSheet`), both disabled at 30 items.
- **Add meal** (disabled at 8), which defaults its type to the next of Breakfast → Lunch → Dinner → Snack.
- A day totals card from the server, showing "Totals are calculated when you save." while the day is dirty.

**Saving:**
- Save → `saveDay` → stay on the page, refresh the draft from the returned plan's day, show the snackbar "Day saved", invalidate `mealPlanProvider(id)`.
- Any edit marks the day as changed (through the mixin).
- Server errors are mapped by path. Any structural edit (add, remove or move a meal or item) clears the path errors, as in the recipe editor.
- Loading a day index that no longer exists → `MEAL_PLAN_NOT_FOUND` message plus a link back to the plan.

**Strings (EN / RO):**
- `mealDayEditorTitle`: "Day {n} · {plan}" / "Ziua {n} · {plan}"
- `mealDayNotes`: "Notes (optional)" / "Note (opțional)"
- `mealAdd`: "Add meal" / "Adaugă o masă"
- `mealRemove`: "Remove meal" / "Scoate masa"
- `mealType`: "Meal" / "Masa"
- `mealName`: "Name (optional)" / "Nume (opțional)"
- `mealTime`: "Time (HH:mm)" / "Ora (HH:mm)"
- `mealTimeInvalid`: "Use HH:mm, e.g. 08:30" / "Folosește HH:mm, ex. 08:30"
- `mealAddFood`: "Add food" / "Adaugă aliment"
- `mealAddRecipe`: "Add recipe" / "Adaugă rețetă"
- `mealItemRemove`: "Remove" / "Scoate"
- `mealItemServingsField`: "Servings" / "Porții"
- `mealDaySaved`: "Day saved" / "Zi salvată"
- `mealDayTotalsOnSave`: "Totals are calculated when you save." / "Valorile se calculează la salvare."

- [ ] **Step 1: Failing tests.**
  - `meal_day_draft_test.dart`:
    - `toRequestFoodGramsAndPortions` ("12,5" → 12.5; "1,5" portions → `portionCount` 1.5);
    - `toRequestRecipeServings` ("1,5" → 1.5);
    - `toRequestValidates` (9 meals, a 31st item, servings 0, a bad time, each with the right path);
    - `fromDayRoundTrip`.
  - `meal_day_editor_page_test.dart`:
    - `loadsDayAndSaves`: PUT body with meals in order, positions implied, time "08:30"; the totals are refreshed from the response and the snackbar is shown.
    - `addFoodAndRecipe`: the pickers are mocked and both items appear with their inputs.
    - `addMealCyclesTypes`.
    - `removeAndMoveItems`.
    - `serverFieldErrorOnItem` (`meals[0].items[1].recipeId` `RECIPE_NOT_ALLOWED` under that item).
    - `leavingWithChangesAsks`.
    - `fitsAt390px` (RO, a recipe item with ingredients, a portion toggle).
  - The existing `recipe_editor_page_test.dart` must still pass (mixin refactor).
- [ ] **Step 2:** `cd app && flutter test test/features/nutrition` → FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Same command → PASS. `flutter analyze` must be clean and `flutter test` must pass.
- [ ] **Step 5:** Commit `feat(app): meal day editor`.

### Task 9: Verification

- [x] **Step 1:** Run `cd backend && ./mvnw test` and `cd app && flutter analyze && flutter test`. All must be green; note the counts.
- [x] **Step 2:** Restart the backend (`local` profile; Flyway applies V20) and Flutter web. The user checks in the browser:
  - Nutrition → Meal plans: create a 3-day template.
  - Edit day 1 with breakfast (own food in grams, a library food in portions, a recipe at 1.5 servings) and lunch. Save, then check the meal and day totals.
  - Duplicate day 1, delete day 2, add a day.
  - Duplicate the template, rename it, delete it.
  - Do all of this in RO and EN, at 390 px and on desktop.
- [x] **Step 3:** Append "Verification (date)" notes to this plan (counts, browser findings, rulings), then commit `docs: meal-plan templates verification notes`.

## Verification (2026-11-17)

- Executed subagent-driven, one or two commits per task. Fix rounds: Task 5 (shared breakpoint and spinner), Task 7 (duplicate-day selects the last day, "1 serving" label), Task 8 (shared `FoodItemRow`, error clearing, stale ingredient grams).
- The final whole-branch review said "ready after fixes", with two Important issues:
  - I1: `saveDay` and `updateDetails` did not lock the plan and could race a day add or delete, leaving `cycle_days` out of step with the day rows.
  - I2: an item saved in portions got stuck after its food lost its portion size.
- Fix wave 25ca39d (backend) and c839916 (app) fixed I1 (with `RowLockRace` concurrency tests), I2, and M1-M4. The re-review approved it with no findings.
- Head c839916: backend `./mvnw test` 775 tests, 0 failures, 0 errors (re-checked `MealPlanTemplatesTest` 23/23 and `DuplicateNamesTest` 3/3). `flutter analyze` is clean, and `flutter test` 909 passed.
- Browser: the backend (local profile, Flyway applied V20) and Flutter web (:5173) were restarted for the user's check. The user gave the go-ahead to continue ("let's continue").
- **Rulings:**
  - Templates use the coach's own foods plus library foods; recipes must be the coach's own. A recipe item takes servings only. Days can be added, duplicated or deleted; later days shift down, the last day is kept, and a plan holds at most 14 days (decision #47).
  - `duplicateDay` appends the copy as the last day, and the client selects it.
  - The allowed-food rule is shared in `FoodAccess.usableBy`, and `DuplicateNames` moved to `common/util`.
  - A bad `:day` in the URL redirects to the plan page.
  - IMPORT foods are not library foods.
  - Bean validation runs before the caps.
  - Recipe-item kcal follow the spec's rounding.
- **Parked (accepted):**
  - `DuplicateNames` can cut an emoji.
  - The FoodService check-then-delete race.
  - The `errorText: ''` sentinel in `FoodAmountInput`.
  - A shared list-page scaffold for the recipe and meal-plan lists.
- **For 6b:**
  - Revisit the `FOOD_IN_USE` wording (it mentions only meal plans).
  - Client plans are deep copies with `client_id` set. Template endpoints already answer 404 for them (tested).

