# Nutrition targets and BMR calculation (slice 7): Design

**Date:** 2026-11-22
**Status:** design approved section by section in chat; written spec awaiting review.
**Domain model:** v0.26 (decision **#50**; `nutrition_target` and `calculation` refined).
**Scope:**
- The coach calculates a daily kcal and macro target for a client from the client's data, with the formula chosen in the client's profile, and may adjust the numbers by hand.
- The history of targets is kept.
- The client and the coach see the current target on the client's profile.
- The Meals day summary compares the planned totals with the target valid on that day.

Backend + Flutter. One slice: branch `feature/nutrition-targets`, migration **V21**.

**Not in this slice:**
- A client-side calculator or client-set targets.
- A fibre target.
- Targets dated in the future.
- Deleting targets (only with the account).
- Targets in the week strip or in `GET …/meal-days`.
- Notifications.

---

## 1. Goal and success criteria

Coaches want a defensible daily target for each client. Clients want to see how their planned day compares with it.

**Success:**
- On the client's page, the coach opens **Calculate** and sees the inputs the server will use: latest weight and its date, height, age, sex, activity, and body fat % with its date when the formula needs it. The coach sees BMR, TDEE, the goal adjustment and the resulting kcal / protein / carbs / fat update as they change the adjustment and the g/kg values. They then save. They can change the final numbers before saving, or set a target by hand.
- Missing data (no profile, no weight, no body fat for Katch-McArdle / Cunningham) gives a clear message naming what to add.
- The new target is in force from the client's today. The previous one ends yesterday, and the history shows both.
- The client sees the current target on their profile, read-only.
- In **Meals**, the day summary reads "1850 / 2100 kcal" and "120 / 150 g" per macro, using the target valid on that date. Planned values above the target use the error text colour (`AppTokens.errorText`; there is no warning token).

## 2. Decisions (user's answers, 2026-11-22)

| # | Question | Decision |
|---|---|---|
| 1 | Who uses the target | **The coach sets it; both see it.** The client sees it on their profile and in the Meals day summary. The client never calculates or edits. |
| 2 | Deficit / surplus | **The coach picks a percentage of TDEE** (−40 … +40), prefilled from the client's newest ACTIVE goal: `WEIGHT_LOSS` −20, `MUSCLE_GAIN` +10, otherwise 0. It is stored in the calculation. |
| 3 | Macro split | **Protein and fat in g per kg of body weight** (defaults 1.8 and 0.8, editable). Carbs get the remaining kcal. |
| A | Approach | **The server calculates, with a preview endpoint** that saves nothing; saving recalculates and stores the calculation. Rejected: calculate only on save (no preview, a noisy history) and calculate in the app (breaks "the app never does nutrition maths", no traceability). |

## 3. Data model (V21)

### 3.1 `nutrition_target`

| Column | Type | Notes |
|---|---|---|
| id | uuid PK | |
| client_id | uuid not null FK → app_user `ON DELETE CASCADE` | |
| valid_from | date not null | the client's today when saved |
| valid_to | date null | null = in force; set when a later target replaces it |
| kcal | int not null | 800–6000 |
| protein_g, carbs_g, fat_g | numeric(5,1) not null | 0–1000; whole grams in practice |
| origin | varchar not null | CHECK `CALCULATED`, `MANUAL_OVERRIDE` |
| set_by | uuid null FK → app_user `ON DELETE SET NULL` | the coach; null after their account is deleted |
| created_at | timestamptz not null | |

CHECK `valid_to IS NULL OR valid_to >= valid_from`. A partial unique index on `(client_id) WHERE valid_to IS NULL` allows at most one current target per client. UNIQUE `(client_id, valid_from)` allows one target per day.

### 3.2 `calculation`

| Column | Type | Notes |
|---|---|---|
| id | uuid PK | |
| nutrition_target_id | uuid not null UNIQUE FK → nutrition_target `ON DELETE CASCADE` | at most one per target; none for a hand-typed target |
| formula | varchar not null | the 7 values of `client_profile.bmr_formula` |
| inputs | jsonb not null | `weightKg`, `weightMeasuredOn`, `heightCm`, `ageYears`, `sex`, `activityLevel`, `bodyFatPct` (null if unused), `bodyFatMeasuredOn` (null), `adjustmentPct`, `proteinGPerKg`, `fatGPerKg` |
| bmr, tdee | numeric(6,1) not null | |
| goal_adjustment_kcal | int not null | |
| macro_split | jsonb not null | the calculated `kcal`, `proteinG`, `carbsG`, `fatG` (they can differ from the saved target when it was overridden) |
| calculated_at | timestamptz not null | |

## 4. Calculation (`nutrition/service/NutritionCalculator`, pure, unit-tested)

Symbols:
- **W:** weight in kg, from the latest `progress_measurement` with `weight_kg`, `measured_on ≤` the client's today, newest `measured_on` then newest `created_at`.
- **H:** `height_cm`.
- **A:** age in full years on the client's today.
- **BF:** `body_fat_pct`, from the latest measurement that has it, picked the same way.
- **LBM:** `W × (1 − BF/100)`.

BMR in kcal/day:

| Formula | Men | Women |
|---|---|---|
| `MIFFLIN_ST_JEOR` | 10W + 6.25H − 5A + 5 | 10W + 6.25H − 5A − 161 |
| `HARRIS_BENEDICT_ORIGINAL` (1919) | 66.473 + 13.7516W + 5.0033H − 6.755A | 655.0955 + 9.5634W + 1.8496H − 4.6756A |
| `HARRIS_BENEDICT_REVISED` (Roza & Shizgal 1984) | 88.362 + 13.397W + 4.799H − 5.677A | 447.593 + 9.247W + 3.098H − 4.330A |
| `KATCH_MCARDLE` | 370 + 21.6·LBM | same |
| `CUNNINGHAM` (1980) | 500 + 22·LBM | same |
| `SCHOFIELD` (1985), by age band | 10–17: 17.686W + 658.2 · 18–29: 15.057W + 692.2 · 30–59: 11.472W + 873.1 · 60+: 11.711W + 587.7 | 10–17: 13.384W + 692.6 · 18–29: 14.818W + 486.6 · 30–59: 8.126W + 845.6 · 60+: 9.082W + 658.5 |
| `OXFORD` (Henry 2005, weight only), by age band | 10–17: 18.4W + 581 · 18–29: 16.0W + 545 · 30–59: 14.2W + 593 · 60–69: 13.0W + 567 · 70+: 13.7W + 481 | 10–17: 11.1W + 761 · 18–29: 13.1W + 558 · 30–59: 9.74W + 694 · 60–69: 10.2W + 572 · 70+: 10.0W + 577 |

The coefficients are checked against the cited sources while implementing; each formula's unit test cites its source and a worked example. Client ages are 14–100 (profile rule), so every age falls in a band.

**Activity factors:**

| Level | Factor |
|---|---|
| `SEDENTARY` | 1.2 |
| `LIGHT` | 1.375 |
| `MODERATE` | 1.55 |
| `ACTIVE` | 1.725 |
| `VERY_ACTIVE` | 1.9 |

**Steps:**
1. `bmr` = formula, rounded to 1 decimal HALF_UP.
2. `tdee` = `bmr × factor`, rounded to 1 decimal.
3. `adjustmentKcal` = round(`tdee × adjustmentPct / 100`) to a whole number.
4. `kcal` = round(`tdee`) + `adjustmentKcal`.
5. `proteinG` = round(`proteinGPerKg × W`) and `fatG` = round(`fatGPerKg × W`), whole grams.
6. `carbsG` = round((`kcal − 4·proteinG − 9·fatG`) / 4). If that is below 0 → 400 field `kcal` `MACROS_EXCEED_KCAL`.

**Parameters:**

| Parameter | Range | Default when absent |
|---|---|---|
| `adjustmentPct` | integer −40 … 40 | from the newest ACTIVE goal of type `WEIGHT_LOSS` (−20), `MUSCLE_GAIN` (+10) or `MAINTENANCE` (0); else 0 |
| `proteinGPerKg` | 0.5–4.0, one decimal | 1.8 |
| `fatGPerKg` | 0.3–2.0, one decimal | 0.8 |

The response always returns the values it used.

**Missing data, 409, checked in this order:**
1. **`PROFILE_REQUIRED`:** no `client_profile` row.
2. **`WEIGHT_REQUIRED`:** no measurement with a weight on or before today.
3. **`BODY_FAT_REQUIRED`:** `KATCH_MCARDLE` or `CUNNINGHAM` without a measurement with body fat on or before today.

The profile's own columns are already NOT NULL.

## 5. API

Under `/api/v1/clients/{clientId}/nutrition-targets`, tag `nutrition-targets`, defined in `docs/api/openapi.yaml` first.

- **`POST …/preview`** (COACH, ACTIVE link)
  - Body `{adjustmentPct?, proteinGPerKg?, fatGPerKg?}`.
  - → 200 `NutritionCalculation {formula, inputs{…as §3.2}, bmr, tdee, adjustmentKcal, kcal, proteinG, carbsG, fatG}`. Nothing is saved.
- **`POST …`** (COACH, ACTIVE link) → 201 `NutritionTarget`.
  - Body `{kcal, proteinG, carbsG, fatG, calculation?: {adjustmentPct, proteinGPerKg, fatGPerKg}}`.
  - With `calculation`: the server recalculates (same errors as the preview) and stores the `calculation` row. `origin` is `CALCULATED` when kcal, protein, carbs and fat equal the calculated values, otherwise `MANUAL_OVERRIDE`.
  - Without it: `MANUAL_OVERRIDE`, no calculation.
  - **Saving is locked on the coach–client link row,** so concurrent saves queue:
    - A current target with `valid_from` = today is **replaced**. Its row is deleted (cascade removes its calculation) and the new one is inserted.
    - A current target from an earlier day gets `valid_to = today − 1`.
    - The new target gets `valid_from = today`, `valid_to = null`, `set_by = caller`.
- **`GET …`** (COACH with ACTIVE/PAUSED link, or the CLIENT) → 200 `NutritionTarget[]`, newest `valid_from` first, all of the client's targets whoever set them.
  - `NutritionTarget`: `{id, validFrom, validTo, kcal, proteinG, carbsG, fatG, origin, setByName (null if deleted), createdAt, calculation: NutritionCalculation | null}`.
- **`GET /clients/{clientId}/meal-days/{date}`:** `ClientMealDay` gains `target: {kcal, proteinG, carbsG, fatG} | null`, the target whose range covers `date`.

**Access:**
- `ClientAccessPolicy`: reads with `requireReadAccess`; writes with `requireWriteAccess`, plus the role COACH.
- Failures → 404 `CLIENT_NOT_FOUND`.
- Security matchers: `POST /clients/*/nutrition-targets/**` and `POST /clients/*/nutrition-targets` are COACH; `GET` is COACH or CLIENT. ADMIN gets 403.

**Validation:**
- Bean ranges as §3.1 and §4 → 400 `OUT_OF_RANGE` / `REQUIRED`.
- `MACROS_EXCEED_KCAL` applies to the calculation only. Hand-typed numbers need not satisfy 4P + 4C + 9F = kcal.

**Errors:**
- New codes: `PROFILE_REQUIRED`, `WEIGHT_REQUIRED`, `BODY_FAT_REQUIRED` (409) and the field code `MACROS_EXCEED_KCAL`.
- Each gets texts in `messages*.properties`, both arb files and `error_messages.dart`.
- EN / RO:
  - `PROFILE_REQUIRED`: "Fill in the client's profile first (birth date, sex, height, activity)." / "Completează mai întâi profilul clientului (data nașterii, sexul, înălțimea, activitatea)."
  - `WEIGHT_REQUIRED`: "Add a measurement with the client's weight first." / "Adaugă mai întâi o măsurătoare cu greutatea clientului."
  - `BODY_FAT_REQUIRED`: "This formula needs body fat %. Add it in a measurement or choose another formula." / "Această formulă are nevoie de procentul de grăsime. Adaugă-l într-o măsurătoare sau alege altă formulă."
  - `MACROS_EXCEED_KCAL`: "Protein and fat already exceed these kcal. Lower them or raise the kcal." / "Proteinele și grăsimile depășesc deja aceste kcal. Scade-le sau mărește caloriile."

## 6. Business rules

- A target belongs to the client's data. A new coach sees the previous coach's targets (as #34). An ENDED link sees nothing.
- Saving never changes earlier days' targets except closing the current one. History rows are never edited.
- Later measurements or profile changes never change a saved target; the coach recalculates.
- "Today" is always the client's today (`ClientDates.today`).
- **Account deletion:** cascades from `app_user` (§8.2 already lists `nutrition_target` + `calculation`).
- **Audit:** none (not among the 2c categories).

## 7. App

New code in `app/lib/features/nutrition/targets/`.

- **Coach, client page:** a **Nutrition target** `SectionCard` after Progress.
  - The current target: kcal, P / C / F grams, "since d MMM yyyy", and a chip: Calculated or Set manually.
  - Up to 5 history rows, with "Show all" expanding the rest.
  - With an ACTIVE link: **Calculate** and **Set manually**. PAUSED: read-only. No target: an empty state with the two actions.
- **Calculator** (a dialog ≥ the list breakpoint, full screen below):
  1. The formula name, with "Change in profile" scrolling to / opening the profile form. Then the inputs used, with their dates.
  2. **Adjustment %**, **Protein g/kg** and **Fat g/kg**, prefilled from the first preview (server defaults). The preview runs 400 ms after the last change.
  3. The result: BMR, TDEE, the adjustment in kcal, then the target.
  4. **Final** kcal / protein / carbs / fat fields, prefilled from the result and following it until the coach edits one. After that a note says "Saved as set manually", and a "Reset to calculated" action restores them.
  5. **Save** → POST with `calculation`.
  - A 409 missing-data error replaces the result with its message and a pointer: the profile form, or Progress → add measurement.
- **Set manually:** a dialog with the four numbers → POST without `calculation`.
- **Client:** their own profile page shows the current target in a read-only card (no history, no actions). With no target, the card is hidden.
- **Meals day summary (`DaySummaryCard`):** when `target` is set:
  - "1850 / 2100 kcal" with a thin bar;
  - each macro reads "120 / 150 g", with its bar = planned ÷ target, capped at full;
  - planned values above the target use `AppTokens.errorText`.
  - Without a target it is unchanged.
- **Shared:** RO / EN strings, decimal comma in Romanian (`nutritionNumber`), 390 px to desktop, colours from `AppTokens`.

## 8. Testing

**Backend:**
- **Unit, `NutritionCalculatorTest`:**
  - each formula for both sexes, with a worked example from its source;
  - every Schofield and Oxford age band edge (17 / 18, 29 / 30, 59 / 60, 69 / 70);
  - the activity factors;
  - rounding;
  - default parameters from goals;
  - carbs below zero.
- **Integration (Testcontainers + MockMvc), `NutritionTargetsTest`:**
  - preview returns the inputs and dates and saves nothing;
  - `CALCULATED` vs `MANUAL_OVERRIDE`;
  - hand-typed save;
  - the previous target closes at yesterday;
  - a second save the same day replaces;
  - the client's today near midnight (`Pacific/Auckland`);
  - the three 409s in order;
  - `MACROS_EXCEED_KCAL`;
  - parameter ranges;
  - access: client GET only (POST 403), PAUSED coach read-only, ENDED 404, new coach reads the old targets, ADMIN 403;
  - `ClientMealDay.target` per date across two targets, and null before the first.

**App (flutter_test):**
- the card states (none, current + history, read-only);
- the calculator: the debounced preview request, the missing-data messages, the manual edit switching the label, reset, and the save body;
- the manual dialog;
- the client card;
- `DaySummaryCard` with and without a target, including over-target colouring and RO decimal comma.

**Done when:**
- V21 is applied, and both suites are green.
- `openapi.yaml` and domain model v0.26 match the code.
- The user has checked it in the browser.
- The plan has verification notes.
