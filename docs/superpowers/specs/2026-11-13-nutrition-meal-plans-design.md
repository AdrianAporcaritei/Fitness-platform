# Nutrition, first release (5a foods, 5b recipes, 6a meal-plan templates, 6b client meal plans): Design

**Date:** 2026-11-13
**Status:** design approved section by section; written spec awaiting review
**Domain model:** v0.20 (decision #8 changed, #44 added)
**Scope:** the first usable nutrition release, built before slice 4 (user's choice, 2026-11-12). Coaches and clients add foods; coaches build recipes and meal-plan templates as a cycle of days; a template is assigned to a client as dated, editable days; the client sees each day as meal cards with kcal, macros and fibre, and edits their own copy to record what they eat; the coach sees the client's changes. Backend + Flutter.
**Not in this release:** global food seed, `food_product` / `barcode` / Open Food Facts import, `food_translation`, food diary (`food_diary`, `food_diary_entry`), nutrition targets and BMR (slice 7), notifications (slice 8, including `RECIPE_CUSTOMIZED`), client-created recipes.
**Delivery:** four sub-slices, each with its own plan, branch, migration and browser check, merged in order: 5a → 5b → 6a → 6b (§8).
**Reference screens:** `docs/design/meal-plan/day-summary.png`, `docs/design/meal-plan/meals.png` (Eat & Track "Today" journal; layout reference only).

---

## 1. Goal and success criteria

Coaches want to prescribe what a client eats; clients want a simple daily view of their meals with kcal and macros, and to record what they actually ate by adjusting it.

Success:
- A coach adds foods (macros + fibre per 100 g, optional named portion) and recipes, and builds a template of N days (meals with foods and recipes) with totals per meal and per day.
- The coach assigns the template to a client from a start date for a number of days; the cycle repeats to fill them.
- The client opens **Meals**, picks a day in the week strip and sees the day's meal cards like the reference screens: portions, kcal, protein / carbs / fat / fibre, totals.
- The client changes grams, removes items, or adds their own foods and the coach's foods and recipes; the edited plan is their record of what they ate.
- The coach sees exactly what the client changed (planned → actual, added, removed) and can adjust today and future days.
- Old days cannot be rewritten: the client edits from yesterday on, the coach from today on.

## 2. Decisions

| # | Question | Decision |
|---|---|---|
| 1 | First usable result | Template → assign → client sees daily meals with kcal and macros. Recipes from the start. |
| 2 | Where foods come from | **No global seed.** Coaches and clients add their own foods (client foods = domain `source = CLIENT`, brought into this release). |
| 3 | What the client's screen is | **The plan**, in the reference layout. The client **edits their own copy** (grams, remove, add) and that edited plan **is** what they eat. No separate food diary in this release. Consumed vs target waits for the diary and targets slices. |
| 4 | What a meal contains | **Recipes and plain foods** (domain change: `meal_item` replaces `meal_recipe`). |
| 5 | Fibre | **Added.** Decision #8 becomes "macros + fibre". |
| 6 | Amounts | **Grams, plus one optional named portion per food** ("1 bar = 50 g"); entered in grams or portions, stored in grams (+ portion count), shown "1 bar (50 g)" or "65 g". |
| 7 | Template shape | **A cycle of N days (1–14)**, repeated over the assignment length. |
| 8 | Who sees whose foods and recipes | A coach's foods and `SHARED_WITH_CLIENTS` recipes are available to all their current clients; a client's foods only to the client and their current coach. Clients don't create recipes. |
| 9 | Edit windows | Client edits **yesterday, today and future** days; coach edits **today and future**; earlier days are read-only for both (client's timezone). Last change wins. |
| A | Approach | **Full copy per dated day** at assignment (as client workout plans, #39). Rejected: template + per-day differences (merge on every read, template edits would leak), copy on first touch (two read paths, races). |

## 3. Data model

Changes to `docs/domain-model.md` (v0.20): §4 `food`, `recipe`, `recipe_ingredient`; §6 replaced; decision #8 changed; new decision #44. Migrations: V16 (5a), V17 (5b), V18 (6a), V19 only if 6b needs extra indexes or constraints.

### 3.1 `food` (V16)

| Column | Type | Notes |
|---|---|---|
| id | uuid PK | |
| name | varchar(120) not null | trimmed, 1–120 chars |
| kcal_100g | numeric(5,1) not null | 0–900 |
| protein_100g, carbs_100g, fat_100g | numeric(4,1) not null | 0–100 each; protein + carbs + fat ≤ 100 (CHECK) |
| fibre_100g | numeric(4,1) null | 0–100 |
| portion_name | varchar(30) null | e.g. "bar", "egg", "slice" |
| portion_g | numeric(5,1) null | 1–2000; set together with `portion_name` (both or neither, CHECK) |
| source | varchar not null | CHECK `SYSTEM`, `COACH`, `IMPORT`, `CLIENT`; this release creates only `COACH` and `CLIENT` |
| owner_id | uuid null FK → app_user `ON DELETE CASCADE` | CHECK: `SYSTEM`/`IMPORT` ⇔ null; `COACH`/`CLIENT` ⇒ not null |
| deleted_at | timestamptz null | coach foods only (soft delete); CHECK `source <> 'CLIENT' OR deleted_at IS NULL` |
| created_at, updated_at | timestamptz | |

Index on `(owner_id, lower(name))` for search. Domain changes: `serving_g` → `portion_name` + `portion_g`; `category` dropped; `fibre_100g` added.

### 3.2 `recipe`, `recipe_ingredient` (V17)

`recipe`: `id`, `owner_id` (coach, FK cascade), `title` varchar(120), `language` (`ro`/`en`, default the coach's locale), `description` text null, `instructions` text null, `servings` smallint 1–50, `prep_minutes` / `cook_minutes` smallint null 0–1440, `visibility` (`PRIVATE`, `SHARED_WITH_CLIENTS`), per-serving `kcal`, `protein_g`, `carbs_g`, `fat_g`, `fibre_g` (stored), `deleted_at`, `created_at`, `updated_at`.

`recipe_ingredient`: `id`, `recipe_id` (FK cascade), `food_id` (FK, restrict), `quantity_g` numeric(6,1) 1–5000, `portion_count` numeric(4,2) null 0.25–50, `position` smallint, `kcal`, `protein_g`, `carbs_g`, `fat_g`, `fibre_g` (values for this amount). 1–50 ingredients per recipe.

Per-serving totals are recalculated when the recipe is saved and when one of its foods changes (in the same transaction as the food update). A recipe never uses a `CLIENT` food.

### 3.3 Meal plans (V18)

`meal_plan`:

| Column | Type | Notes |
|---|---|---|
| id | uuid PK | |
| coach_id | uuid FK → app_user cascade | owner |
| name | varchar(120) not null | |
| description | text null | |
| cycle_days | smallint not null | templates: 1–14 |
| client_id | uuid null FK → app_user cascade | null = template |
| source_template_id | uuid null FK → meal_plan `ON DELETE SET NULL` | client copies only |
| start_date | date null | client copies only |
| length_days | smallint null | client copies only, 1–90 |
| status | varchar null | `ACTIVE`, `ENDED`; client copies only |
| ended_at | timestamptz null | set iff `status = ENDED` |
| created_at, updated_at | timestamptz | |

CHECK: `client_id`, `start_date`, `length_days`, `status` all set or all null. No `is_template` (template = `client_id IS NULL`), no `end_date` (= `start_date + length_days − 1`), no `DRAFT`/`COMPLETED`/`ARCHIVED`, `nutrition_target_id` deferred to slice 7. A client copy keeps its `cycle_days` for display.

`meal_plan_day`: `id`, `meal_plan_id` (cascade), `day_index` smallint, `notes` text null; UNIQUE (`meal_plan_id`, `day_index`). Template: `0 ≤ day_index < cycle_days`. Client copy: `0 ≤ day_index < length_days`, date = `start_date + day_index`.

`meal`: `id`, `meal_plan_day_id` (cascade), `meal_type` (`BREAKFAST`, `LUNCH`, `DINNER`, `SNACK`), `name` varchar(60) null, `time_of_day` time null, `position` smallint. At most 8 per day.

`meal_item` (replaces the domain's `meal_recipe`):

| Column | Type | Notes |
|---|---|---|
| id | uuid PK | |
| meal_id | uuid FK cascade | |
| kind | varchar not null | `FOOD`, `RECIPE` |
| position | smallint | |
| food_id | uuid null FK → food | set iff `kind = FOOD` |
| quantity_g | numeric(6,1) null | `FOOD`: 1–5000 |
| portion_count | numeric(4,2) null | `FOOD`: when entered in portions, 0.25–50 |
| recipe_id | uuid null FK → recipe | set iff `kind = RECIPE`; the original, never changed |
| servings | numeric(4,2) null | `RECIPE`: 0.25–20 |
| kcal, protein_g, carbs_g, fat_g, fibre_g | numeric | current values (`RECIPE`: sum of its non-removed ingredients) |
| original_quantity_g, original_portion_count, original_servings | numeric null | planned values; null = added by the client |
| added_by_client | boolean not null default false | |
| is_removed | boolean not null default false | |
| modified_by | uuid null FK → app_user `ON DELETE SET NULL` | |
| modified_at | timestamptz null | |

At most 30 items per meal.

`meal_item_ingredient` (replaces `meal_recipe_ingredient`): `id`, `meal_item_id` (cascade), `food_id`, `source_recipe_ingredient_id` null (`ON DELETE SET NULL`), `quantity_g`, `portion_count` null, `original_quantity_g` null, `added_by_client`, `is_removed`, `kcal`, `protein_g`, `carbs_g`, `fat_g`, `fibre_g`, `modified_by`, `modified_at`, `position`.

### 3.4 Rules carried by the model

- **Snapshots.** Every item and ingredient stores its nutrient values when it is added or its amount changes, computed from the food at that moment. Editing a food later does not change existing meal plans (recipes, unlike plans, are recalculated, §3.2).
- **Client edits** change only the current values (`quantity_g`, `servings`, `is_removed`, …); `original_*` keeps the planned value, so the difference is exactly what the client changed.
- **Coach edits** in a client copy change current **and** original values: they are the plan, not deviations. A coach-added item has `added_by_client = false` and `original_* =` its values.
- **Template edits never change copies; copy edits never change templates** (as #39).

## 4. Nutrition maths (`nutrition/service/NutritionMath`)

Pure functions with unit tests:
- value for an amount = `per100g × grams / 100`, rounded to 1 decimal (kcal 1 decimal too; the UI rounds kcal to whole numbers for display).
- grams from portions = `portion_g × portion_count`, rounded to 1 decimal.
- recipe item copy: ingredient grams = `recipe_ingredient.quantity_g × servings / recipe.servings`.
- changing a recipe item's servings rescales every non-removed ingredient by `newServings / oldServings`.
- totals (recipe per serving, recipe item, meal, day) = sums of non-removed rows, rounded to 1 decimal after summing.
- A missing `fibre_100g` counts as 0 in sums; the API returns `fibreKnown: false` on a food so the UI can show "–" for that food alone.

## 5. API

All under `/api/v1`, defined in `docs/api/openapi.yaml` before code. Errors use the existing problem format; new codes listed in §5.6.

### 5.1 Foods (5a)

- `GET /foods?q=&clientId=&page=&size=`: search by name (case-insensitive, contains), newest first when `q` is empty.
  - Client: own foods + current coach's (ACTIVE or PAUSED) non-deleted foods; each result has `owner: OWN | COACH | CLIENT`.
  - Coach: own non-deleted foods; with `clientId` (ACTIVE or PAUSED client) also that client's foods.
- `POST /foods`, `PUT /foods/{id}`, `DELETE /foods/{id}`: owner only, else 404 `FOOD_NOT_FOUND`. Coach delete = soft. Client delete = hard, or 409 `FOOD_IN_USE` when used in any meal item or ingredient.
- Body: `name`, `kcal100g`, `protein100g`, `carbs100g`, `fat100g`, `fibre100g` (null), `portionName` + `portionG` (both or neither).

### 5.2 Recipes (5b)

- `GET /recipes?q=&page=&size=`: coach: own non-deleted; client: current coach's `SHARED_WITH_CLIENTS` non-deleted.
- `GET /recipes/{id}`: as above, else 404 `RECIPE_NOT_FOUND`.
- `POST /recipes`, `PUT /recipes/{id}` (full replacement incl. ingredients), `DELETE /recipes/{id}` (soft): coach owner only. An ingredient food must be the coach's own non-deleted food, else `VALIDATION_FAILED` on `ingredients[i].foodId` (`FOOD_NOT_ALLOWED`).
- **Amended 2026-11-15 (decision #46, after the food library):** an ingredient may also be a library (`SYSTEM`) food, used directly; a coach food deleted after it was put in the recipe may stay in it (`foodDeleted: true`) but cannot be added again; `language` is set at creation from the request language and has no editor field. Migration number is V19 (V17/V18 went to the food library).

### 5.3 Templates (6a), coach only

- `GET /meal-plans` (templates, newest first), `POST /meal-plans` (`name`, `description`, `cycleDays`), `GET /meal-plans/{id}` (with days → meals → items → ingredients and totals), `PUT /meal-plans/{id}` (name, description, `cycleDays`; shortening deletes the removed days), `DELETE /meal-plans/{id}` (hard; copies keep their content, `source_template_id` set null), `POST /meal-plans/{id}/duplicate`.
- `PUT /meal-plans/{id}/days/{dayIndex}`: replaces the day's meals and items. A recipe item copies the recipe's ingredients (scaled to `servings`); the request may carry adjusted ingredients for an existing recipe item. Foods: the coach's own; recipes: the coach's own.
- **Amended 2026-11-15 (decision #47, user's answers):** foods may also be library foods; a deleted own food or recipe already in the day may stay. A template recipe item has servings only; its copied ingredients are read-only in the template (no adjusted ingredients in the request). Saving a day re-snapshots every item from the current foods and recipes. Days are managed like workout-plan weeks: `POST /meal-plans/{id}/days` (append an empty day, max 14), `POST /meal-plans/{id}/days/{dayIndex}/duplicate` (append a copy), `DELETE /meal-plans/{id}/days/{dayIndex}` (later days shift down; the last remaining day cannot be deleted); `PUT /meal-plans/{id}` changes only name and description; `POST /meal-plans` takes `cycleDays` 1–14 and creates that many empty days. Migration number is V20.

### 5.4 Client plans (6b)

- `POST /meal-plans/{id}/assign` `{clientId, startDate, lengthDays}`: ACTIVE relationship; `startDate` not before the client's today (`IN_PAST`); its range `startDate … startDate + lengthDays − 1` must not overlap the range of any other plan of the client, ACTIVE or ENDED (409 `MEAL_PLAN_OVERLAP`, checked under a lock on the client's plans). Copies day `i` from template day `i mod cycle_days`.
- `GET /clients/{clientId}/meal-plans`: the client's plans (name, dates, status, template name). Client: own; coach: ACTIVE/PAUSED and only plans they own.
- `GET /clients/{clientId}/meal-days?from&to` (max 62 days): per date in range that has a plan day: `date`, `planId`, totals.
- `GET /clients/{clientId}/meal-days/{date}`: the day with meals, items, ingredients, all `original_*`, `addedByClient`, `removed`, totals per meal and day, and `editable` (for the caller, per §6).
- Day edits (both roles, same endpoints; the server sets current vs original values by caller role):
  - `PATCH /clients/{c}/meal-items/{id}` `{quantityG | portionCount | servings | removed}` (one field).
  - `POST /clients/{c}/meals/{mealId}/items` `{kind, foodId, quantityG | portionCount}` or `{kind, recipeId, servings}`.
  - `DELETE /clients/{c}/meal-items/{id}`: client: only items they added (planned ones are removed via `removed: true`); coach: any.
  - `PATCH /clients/{c}/meal-item-ingredients/{id}` `{quantityG | portionCount | removed}`; `POST /clients/{c}/meal-items/{id}/ingredients` `{foodId, quantityG | portionCount}`; `DELETE` as for items.
  - Coach only: `POST /clients/{c}/meal-days/{date}/meals`, `PATCH /clients/{c}/meals/{id}` (type, name, time), `DELETE /clients/{c}/meals/{id}`.
  - Foods allowed in a client copy: the client's own foods, their coach's foods. Recipes: the coach's (client: only shared ones).
- `POST /clients/{c}/meal-plans/{id}/end`: coach, only once the plan has started (before that, delete it); deletes days after the client's today and shortens `length_days` to end today, so the stored range stays exact; `status = ENDED`, `ended_at`. `DELETE /clients/{c}/meal-plans/{id}`: coach, only before `start_date` (else 409 `PLAN_STARTED`).
- **Amended 2026-11-17 (decision #48, user's answers):** 6b ships in two slices. 6b-1 (`feature/client-meal-plans-1`, plan `docs/superpowers/plans/2026-11-17-client-meal-plans-1.md`): assign, plan list, day range and day detail (read-only), end and delete, the client's Meals day screen and the coach's view of it. 6b-2: every day edit above, markers, `editable`, `DAY_LOCKED`. Library (`SYSTEM`) foods may also be added to a client copy. `GET …/meal-days` without `from`/`to` returns the week of the client's today and includes `today`; a date without a plan day → 404 `MEAL_DAY_NOT_FOUND`; ending before the start → 409 `PLAN_NOT_STARTED`. No migration (V20 already has the columns).
- **Amended 2026-11-22 (decision #49, user's answers):** 6b-2 (`feature/client-meal-plans-2`, plan `docs/superpowers/plans/2026-11-22-client-meal-plans-2.md`). Allowed in a client copy: library foods, the client's foods and the plan coach's live foods; the plan coach's live recipes (client: shared ones only). The client edits only plans of their current coach with an ACTIVE link. A coach edit on a row the client added changes only its current values; the row stays "added by client". The client can't delete a planned row (409 `MEAL_ITEM_PLANNED`) and may restore one they removed; the coach never sends `removed` and deletes instead. Changing a recipe item's servings clears the rescaled ingredients' `portion_count`. Every edit endpoint returns the edited `ClientMealDay`; `PATCH /clients/{c}/meals/{id}` replaces type, name and time. The add sheet (§7.2 item 5) reuses the existing food and recipe pickers as two tabs plus **New food**, instead of grouped sections.

### 5.5 Access

- As #31 / #40: client acts on their own plan only with an ACTIVE relationship (PAUSED / ENDED / no coach: read-only, writes 409 `RELATIONSHIP_NOT_ACTIVE`); coach writes with ACTIVE, reads with PAUSED, nothing with ENDED (404 `CLIENT_NOT_FOUND`).
- A coach sees only client plans they own (a new coach does not see the previous coach's meal plans; the client still sees them, read-only).
- ADMIN: no access.

### 5.6 Validation and error codes

- Ranges as §3 (`OUT_OF_RANGE`), names (`REQUIRED`, `TOO_LONG`), limits: 8 meals per day, 30 items per meal, 50 ingredients (`TOO_MANY`).
- New codes: `FOOD_NOT_FOUND`, `FOOD_IN_USE`, `FOOD_NOT_ALLOWED`, `RECIPE_NOT_FOUND`, `MEAL_PLAN_NOT_FOUND`, `MEAL_PLAN_OVERLAP`, `MEAL_ITEM_NOT_FOUND`, `MEAL_NOT_FOUND`, `DAY_LOCKED`, `PLAN_STARTED` (delete after start). Each gets `messages*.properties` (en/ro) and app `.arb` texts.

## 6. Business rules

- **Edit windows** (client's timezone, `ClientToday`): client edits days `≥ today − 1`; coach edits days `≥ today`; otherwise 409 `DAY_LOCKED`. Ending a plan affects only days after today.
- **Client removal** of a planned item or ingredient sets `is_removed = true` (it stays visible to the coach); of their own added one deletes it.
- **Totals** are computed on the server (§4); the app never does nutrition maths.
- **Coach visibility**: client changes are shown as markers; no notification until slice 8.
- **Assignment** never changes the template; template changes never reach copies.
- **Audit**: none (not among the 2c categories).

## 7. App

New code in `app/lib/features/nutrition/` (`client/`, `coach/`, shared widgets in the feature root).

### 7.1 Coach

- Coach navigation gets **Nutrition** next to Workouts, with tabs **Foods**, **Recipes**, **Meal plans**.
- Foods: searchable list; form with name, kcal / protein / carbs / fat / fibre per 100 g, optional portion name + grams.
- Recipes: list; editor with title, servings, visibility, description, instructions, ingredients (via the food search sheet, grams or portions); per-serving totals from the server after save.
- Meal plans: template list (new, duplicate, delete); builder shows Day 1…Day N (add / remove day); day editor with meal cards (type, optional name and time) and items added through the shared search sheet (foods + recipes); totals per meal and per day; **Assign to client** dialog (client, start date, length in days) with clear overlap / past-date errors.
- Client page: a **Meal plan** entry next to Progress opens the client day screen in coach mode: markers ("150 g → 120 g" with the planned value struck through, "Added by client", "Removed by client" dimmed), editing today and future days, meal add / remove / rename, "End plan", "Delete" before the start.

### 7.2 Client

- Navigation: Home · Workouts · **Meals** · Progress · Profile (`/meals`).
- Day screen (reference: `docs/design/meal-plan/*.png`):
  1. Week strip Monday–Sunday with previous / next week; days with a plan have a dot; today highlighted; a calendar icon picks any date.
  2. Day summary card: total kcal; protein, carbs, fat, fibre in grams with bars for the split. No target / consumed / remaining (later slices).
  3. Meal cards: type or name and time; kcal ring with protein / carbs / fat percentages; items with portion ("1 bar (50 g)" / "65 g"), kcal and "P 12.8g C 15.9g F 8.6g Fib 2.7g" (RO: "P … C … G … Fib …").
  4. Tap an item → edit sheet: grams or portions, or servings for a recipe; a recipe's ingredients with editable grams and remove switches; "+ ingredient"; "Remove from meal".
  5. "+ Add food" on each meal → search sheet grouped: My foods, Coach's foods, Coach's recipes; **New food** creates a private food and adds it.
  6. Page menu → **My foods**: list, edit, delete (blocked when in use, with the message).
- Locked days are read-only with a lock note; a day without a plan says so; the client's own changes are tagged discreetly.

### 7.3 Shared

ro / en strings; decimal comma in Romanian (as Progress); 390 px up to desktop (centred column, max width ~720 px); colours from `AppTokens`, with distinct macro colours readable on the dark theme.

## 8. Delivery and testing

| Sub-slice | Branch | Migration | Usable result |
|---|---|---|---|
| 5a Foods | `feature/nutrition-foods` | V16 | coach and client create, search, edit, delete foods; client "My foods"; coach Nutrition → Foods |
| 5b Recipes | `feature/nutrition-recipes` | V17 | coach builds recipes; client can read shared ones (API) |
| 6a Templates | `feature/meal-plan-templates` | V18 | coach builds cycle templates with totals |
| 6b Client plans | `feature/client-meal-plans` | V19 if needed | assign; client day screen with edits; coach view with markers |

Backend (JUnit 5 + Testcontainers through the HTTP endpoints):
- Schema: ranges, portion both-or-neither, source/owner, client foods never soft-deleted, cascades.
- Unit: `NutritionMath` (amount values, portions → grams, servings rescaling, totals skipping removed rows, rounding, missing fibre).
- 5a: visibility matrix (client, coach, coach with `clientId`, stranger 404, ENDED coach); owner-only writes; soft vs hard delete; `FOOD_IN_USE`.
- 5b: totals stored and recalculated when a food changes; client food refused; client sees only the current coach's shared recipes.
- 6a: day save replaces content; cycle shortening; duplicate independent; recipe item ingredients copied and scaled.
- 6b: cycle repetition (7-day cycle over 10 days: day 8 = cycle day 1); overlap 409; start in the past 400; template edits don't reach copies; `DAY_LOCKED` at both roles' boundaries in the client's timezone near midnight; client edits keep `original_*`, coach edits move both; removing planned vs client-added; PAUSED / ENDED read-only; end and delete rules; a new coach doesn't see the old coach's plans.

App (flutter_test): portion and number formatting (decimal comma); day screen renders server totals, markers, locked day; week strip navigation; item edit sheet requests; add-food sheet groups and New food; coach template builder add / remove day; assign dialog errors.

**Done when:** all four sub-slices are merged with both suites green, the user has checked each in the browser, domain model v0.20 (#8 changed, #44) and `openapi.yaml` match the code, and each plan has verification notes.
