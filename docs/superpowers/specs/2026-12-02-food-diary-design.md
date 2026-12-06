# Food diary — design

Slice after 7 (nutrition targets). Domain model v0.27, decision #51. Brainstormed 2026-11-25, approved section by section.

## 1. Goal

The client records what they actually ate each day, and both client and coach see it against the day's nutrition target.

The diary **completes** the meal plan, it does not replace it (#44 still holds):

- On a day with a plan, the client's plan copy stays the record of what was eaten. The client ticks each planned meal **Eaten**, and adds **extras** for anything eaten off-plan.
- On a day without a plan, the client logs extras freely, grouped by meal type.
- Day total **eaten** = the non-removed items of ticked meals (with the client's edits, following later edits) + all extras. Shown against the target (#50), with the planned total as a second line.

Out of scope: barcode lookup, client-created foods beyond 5a, notifications, audit log, quick kcal entries.

## 2. Data (Flyway V22)

- `meal.eaten_at timestamptz null` — set only on meals of client plan copies (`meal_plan.client_id` not null). Null = not ticked.
- `food_diary` — one per client per day, created on the first write of that day:
  - `id uuid pk`, `client_id uuid not null → app_user ON DELETE CASCADE`, `date date not null`, `notes varchar(1000) null`;
  - `UNIQUE (client_id, date)`.
- `food_diary_entry` — one extra:
  - `id uuid pk`, `diary_id uuid not null → food_diary ON DELETE CASCADE`;
  - `meal_type varchar(10)` CHECK in `BREAKFAST`, `LUNCH`, `DINNER`, `SNACK`; `position smallint` (order inside the meal type);
  - `kind varchar(10)` CHECK in `FOOD`, `RECIPE`;
  - `food_id uuid null → food ON DELETE SET NULL`, `recipe_id uuid null → recipe ON DELETE SET NULL` (links are informative; null after the source is deleted);
  - `name varchar(120) not null` — snapshot of the food/recipe name in the client's language at logging;
  - `quantity_g numeric(6,1) null` (FOOD 1–5000), `portion_count numeric(4,2) null` (FOOD 0.25–50), `servings numeric(4,2) null` (RECIPE 0.25–20);
  - `kcal, protein_g, carbs_g, fat_g, fibre_g numeric(6,1) not null` — snapshot;
  - `logged_at timestamptz not null`;
  - CHECKs: `kind = FOOD` ⇒ `quantity_g` not null and `servings` null; `kind = RECIPE` ⇒ `servings` not null and `quantity_g`, `portion_count` null; ranges as above; nutrients ≥ 0;
  - index on `(diary_id, meal_type, position)`.
- Foods deleted while used in a diary are not blocked (no FOOD_IN_USE from the diary): the link becomes null, name and values stay.
- Account deletion: the diary goes with the client (`ON DELETE CASCADE`); section 8.2 already lists it.

## 3. API (contract first in `docs/api/openapi.yaml`, tag `food-diary`)

All dates are `yyyy-MM-dd` path or query strings. Writes answer with the whole `DiaryDay`.

| Method | Path | Who |
|---|---|---|
| GET | `/clients/{clientId}/diary/{date}` | client; coach ACTIVE or PAUSED |
| GET | `/clients/{clientId}/diary?from&to` | client; coach ACTIVE or PAUSED |
| PUT | `/clients/{clientId}/meal-days/{date}/meals/{mealId}/eaten` body `{eaten: boolean}` | client |
| POST | `/clients/{clientId}/diary/{date}/entries` | client |
| PATCH | `/clients/{clientId}/diary/{date}/entries/{entryId}` | client |
| DELETE | `/clients/{clientId}/diary/{date}/entries/{entryId}` | client |
| PUT | `/clients/{clientId}/diary/{date}/notes` body `{notes: string|null}` | client |

`DiaryDay` (all fields required, nullable where noted):

- `date`, `today` (client's today), `loggable` (caller is the client and `today − 7 ≤ date ≤ today`), `mealsTickable` (caller is the client, the date is loggable, the day has a plan, and the client's current relationship is ACTIVE with that plan's coach);
- `mealDay`: the existing `ClientMealDay` or null when no plan day is visible on that date;
- `extras`: list of `DiaryEntry`, ordered by meal type (BREAKFAST, LUNCH, DINNER, SNACK) then `position`;
- `notes`: string or null;
- `totals`: `{eaten: Nutrients, planned: Nutrients | null}` (`planned` null without a plan day);
- `target`: `DayTarget` or null (the target in effect on the date, as on the meal day).

`DiaryEntry`: `id`, `mealType`, `kind`, `foodId|null`, `recipeId|null`, `name`, `quantityG|null`, `portionCount|null`, `servings|null`, `nutrients` (`Nutrients`), `editable` (false when the source is gone or no longer allowed — see §4), `loggedAt`.

Create body `DiaryEntryRequest`: `mealType` (required), `foodId` or `recipeId` (exactly one), and for a food `quantityG` or `portionCount` (exactly one), for a recipe `servings` (required).
Patch body `DiaryEntryPatchRequest`: any of `mealType`, `quantityG`, `portionCount`, `servings` (at least one; amount fields must match the entry kind, and grams/portions are mutually exclusive).

Range `GET /diary?from&to` → `DiaryRange { from, to, days: [{date, eaten: Nutrients, target: DayTarget|null}] }`: only dates that have a diary row or a ticked meal; neither param = Monday–Sunday of the client's today; only one = 400 REQUIRED on the other; `to` before `from` or more than 62 days = 400 OUT_OF_RANGE.

Meal replies (`Meal` in `ClientMealDay`) gain `eatenAt: date-time|null` (required, nullable).

Errors:

- 400 `VALIDATION_FAILED`: REQUIRED / OUT_OF_RANGE per field; both `foodId` and `recipeId` (`foodId` ONE_FIELD), neither (`foodId` REQUIRED); both amounts (`portionCount` ONE_AMOUNT), no food amount (`quantityG` REQUIRED); `portionCount` on a food without a portion size (`portionCount` NO_PORTION); an amount field of the wrong kind (that field NOT_ALLOWED); a food or recipe the client may not use (`foodId` FOOD_NOT_ALLOWED / `recipeId` RECIPE_NOT_ALLOWED, the 6b field codes); notes over 1000 (`notes` OUT_OF_RANGE); empty patch (`mealType` REQUIRED). MALFORMED_REQUEST for a bad UUID/date.
- 403 `FORBIDDEN`: a coach or admin writes; admin reads.
- 404: `CLIENT_NOT_FOUND` (no access), `DIARY_ENTRY_NOT_FOUND` (not on that client and date), `MEAL_NOT_FOUND` (not a meal of the client's plan copy on that date).
- 409: `DAY_NOT_LOGGABLE` (date outside today−7…today), `RELATIONSHIP_NOT_ACTIVE` (tick without ACTIVE relationship with the plan's coach), `DIARY_DAY_FULL` (61st extra), `DIARY_ENTRY_LOCKED` (amount change on an entry whose source is gone or not allowed).

## 4. Rules

- **Reads**: client own; coach with ACTIVE or PAUSED relationship (`ClientAccessPolicy` read check); others 404 CLIENT_NOT_FOUND; admin 403. Reads work for any date.
- **Writes**: client only. Extras and notes need no coach (an ENDED client keeps a diary). Ticking needs the client's current relationship ACTIVE with the plan's coach (same check as 6b, `ClientMealEditGuard`), else 409.
- **Window**: `ClientToday`/`ClientDates.today(client)`; writes need `today − 7 ≤ date ≤ today`, else 409 DAY_NOT_LOGGABLE. Ticks ignore the 6b DAY_LOCKED window (a tick is diary data); plan item edits keep 6b's window.
- **Allowed sources** (create, and amount change on an existing entry):
  - foods: live library foods (`SYSTEM`, no owner), the client's own live foods, and live foods of the **current coach** (coach of the client's current link, ACTIVE or PAUSED);
  - recipes: live `SHARED_WITH_CLIENTS` recipes of the current coach;
  - no current coach (none or ENDED) → library and own foods only; anything else is 400 with the field code.
- **Values**: food = per-100 g × grams / 100; portions set grams = portions × portion grams (5a `FoodAmounts`); recipe = per-serving values × servings. Rounded HALF_UP to 1 decimal. Name snapshot in the client's language (`Accept-Language`, else saved language), like 5a/6b names.
- **Amount change** recalculates from the current source; if it is deleted or no longer allowed → 409 DIARY_ENTRY_LOCKED; moving to another meal type always works (appends at the end of the new type).
- **Position**: new entries go last in their meal type; deleting does not renumber (order by position, then logged_at).
- **Totals**: eaten = Σ non-removed items of meals with `eaten_at` on that date, on ANY of the client's plans (a previous coach's too; for every caller who can read the diary, while `mealDay`, `planned` and `mealsTickable` stay limited to the caller's visible plan) + Σ extras; planned = existing meal-day totals. Computed on the server per request.
- **Limits**: 60 extras per day (409 DIARY_DAY_FULL). Notes trimmed; blank → null.
- **Concurrency**: the diary row is created under a pessimistic lock on the client's `app_user` row (`SELECT … FOR UPDATE`), so two first writes create one row; entry writes lock the diary row.
- Plans: ending/deleting a plan deletes days after today with their ticks; extras are unaffected.
- No notifications, no audit log.

## 5. App

- **Meals tab = diary.** `ClientMealsPage` and `CoachClientMealsPage` render a new `DiaryDayScreen` (replaces `MealDayScreen` there). Every day opens, with or without a plan. Coach route unchanged (`/coach/clients/:id/meals`).
- **Week strip**: unchanged for the client; the coach strip shows a dot per day from `GET /diary`: green when eaten kcal is within ±10 % of the target kcal, amber otherwise, none without target or without data.
- **Summary**: `DaySummaryCard` shows eaten vs target; when the day has a plan, a muted line "Planned {kcal} kcal".
- **Sections** BREAKFAST, LUNCH, DINNER, SNACK, in order. Each shows:
  - the day's planned meals of that type (existing `ClientMealCard` with all 6b editing as today), with an **Eaten** checkbox in the header (client, `loggable`, relationship ACTIVE); the coach sees a read-only ✓ when ticked;
  - the extras of that type: name, amount ("150 g", "2 portions · 100 g", "1.5 servings"), kcal, and a ⋮ menu for the client (Change amount, Move to…, Delete); Change amount disabled when `editable` is false;
  - **+ Add** (client, `loggable`): `showAddToMealSheet` → `showFoodAmountDialog` or `showServingsDialog` → POST.
  - Empty sections show only + Add on loggable days, and are hidden on other days when empty and no planned meal of that type exists.
- **Tick**: optimistic; on error rolls back and shows a snackbar.
- **Not loggable** (client, outside the window): no ticks/+ Add/⋮, a muted line "This day can no longer be changed" (future days: "You can log this day once it starts").
- **Day note** at the bottom: client edits a text field (max 1000) saved on focus loss when changed; coach sees the text read-only (hidden when empty).
- **Errors**: write errors as snackbars (6b style); DAY_NOT_LOGGABLE refreshes the day; the amount dialogs validate ranges locally; server field errors after the dialog closes show as snackbars, as in 6b.
- **Data**: `DiaryRepository` (`day`, `range`, `setEaten`, `addEntry`, `patchEntry`, `deleteEntry`, `saveNotes`), `diaryDayProvider(clientId, date)` family; writes put the returned `DiaryDay` into the provider; the meal-day writes of 6b (inside planned meal cards) also invalidate `diaryDayProvider`.
- **Strings**: every new label in `app_en.arb` and `app_ro.arb`.

## 6. Testing

Backend (`DiaryTest`, `DiaryEatenTest`, unit `DiaryTotalsTest`; `SchemaConstraintsTest`):

- access matrix (client, ACTIVE/PAUSED coach read, coach writes 403, ENDED/other 404, admin 403); ENDED client writes extras + notes, tick 409;
- window: today, today−7 ok; today−8, tomorrow 409; client timezone near midnight; reads outside window ok;
- extras: grams, portions, recipe servings, rounding; both/neither 400s; portion without portion size; range edges; not-allowed food/recipe 400 FOOD_NOT_ALLOWED / RECIPE_NOT_ALLOWED (other coach, deleted, unshared, no coach); 61st 409; amount change recalculates; locked entry 409 but move works; delete; deleting a used food succeeds and the entry keeps name and values;
- ticks: tick/untick; meal of another day/client/template 404; eaten total follows a later client edit and ignores removed items;
- totals: plan day, no plan, plan with nothing ticked, target of the date, `planned` null without plan;
- range: default week, one param 400, over 62 days 400;
- notes: save, blank clears, 1001 chars 400;
- concurrency: two parallel first writes → one diary row;
- constraints in `SchemaConstraintsTest`; client deletion cascades.

App (widget tests): plan day with sections, ticks, extras and summary; no-plan day with four + Add; add food grams/portions and recipe servings; change amount, move, delete; locked entry; optimistic tick rollback; no ACTIVE coach disables tick; locked past and future day lines; DAY_NOT_LOGGABLE reload; coach read-only and week dots; note save on blur and error; one Romanian render.

Finish: full suites, whole-branch review, user browser check, verification notes.
