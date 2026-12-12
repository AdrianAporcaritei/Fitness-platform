# Client overview — design

First of two dashboard slices. Domain model v0.27 → v0.28, decision #52 (no entity change). Brainstormed 2026-12-11, approved section by section. Visual reference: the user's "Fitness App Dashboards" demo, Overview board (layout idea only; the app keeps its own theme from the theme pass).

## 1. Goal

One screen per client that answers "how is this client doing?" from data the app already stores: today's (or a chosen day's) nutrition against target, the day's meals and workout, the week's calories and training, and weight.

- **Client:** Home becomes the overview.
- **Coach:** the same overview is the first card on the client's page, read-only.
- The second slice (later, its own spec) is the coach's home across all clients.

Out of scope: water, burned calories, rest timer, weekly volume, personal records, the coach cross-client dashboard, notifications, any new tracking or schema change.

## 2. Time window

- Everything uses the **client's** today and week (Monday–Sunday), in the client's time zone (`ClientToday`), also when a coach is looking.
- The screen shows one **week** and one **chosen day** inside it.
- ‹ › arrows move a week at a time. › is disabled on the current week; there is no limit going back.
- The week chart is the day picker: tapping a day's bar makes it the chosen day. Future days cannot be picked.
- The current week opens on today; a past week opens on its Sunday.
- Day blocks (calories, macros, meals, workout) show the chosen day. The Workouts tile and the chart show its week. The Weight tile shows the latest weigh-in on or before the chosen day.

## 3. Screen

Wide layout; at 390 px every row stacks into one column.

```
[ ‹  Week of 7–13 Dec  › ]
Wednesday, 9 December                                  (chosen day)

[ Calories ] [ Macros ] [ Workouts this week ] [ Weight ]
[ Meals of the day       ] [ Workout of the day        ]
[ Week chart: 7 kcal bars + target line + workout dots ]
```

- **Calories:** ring of eaten / target kcal, with "N left" or "N over". Success colour when eaten is within ±10 % of the target kcal, warning (amber) otherwise — the diary's on-target rule. No target that day: eaten kcal only and a "No target set" line.
- **Macros:** protein, carbs, fat bars, "g eaten / g target", in the diary's macro colours. No target: grams only.
- **Workouts this week:** completed / scheduled in the week, as segment bars; below, "Next: ‹name› · ‹day›" (first PLANNED workout from the client's today on, any week) or "None planned".
- **Weight:** latest weigh-in on or before the chosen day, its date, and the change against the latest weigh-in at least 30 days before it, with that weigh-in's date ("−1.2 kg since Nov 9"). No weigh-in: "No weigh-ins yet". Tap opens Progress.
- **Meals of the day:** each meal with its name, the first 3 food names ("+N more"), kcal and an eaten tick; then one row "Extras · N items · kcal". Nothing at all: "Nothing logged". "Open day" goes to the diary day (client's own, or the coach's read-only view).
- **Workout of the day:** the existing workout card with its status badge, up to 3 exercise lines ("Back squat · 4 × 6 · 90 kg") and "+N more". No workout: "Rest day". Several workouts: one card each, by start time (untimed last), then creation order.
  - Client: today's cards keep today's Home actions (Start / Continue / Do it now / Skip) under the current rules, and today keeps the missed list (the existing Home window, `MISSED_DAYS` = 14 days) under the block. Other days are view-only.
  - Coach: view-only; the card opens the booking view (as in the calendar); back returns to the client page.
- **Week chart:** one bar per day of eaten kcal, each day with its own target line (the line can step when the target changes); bars success/warning by the ±10 % rule, neutral without a target; a dot on days with a completed workout; the chosen day highlighted; future days empty.
- **Client Home:** the overview, opening on today. A workout in progress keeps its "Continue" banner at the very top.
- **Coach client page:** an "Overview" card above Profile, opening on the client's today.

## 4. API (contract first: `docs/api/openapi.yaml`)

`GET /clients/{clientId}/overview?date=yyyy-MM-dd` — operationId `getClientOverview`, tag `overview`.

- `date` optional, default the client's today. After the client's today → 400 VALIDATION_FAILED (`date` OUT_OF_RANGE). Not yyyy-MM-dd or clientId not a UUID → 400 MALFORMED_REQUEST.
- Access through `ClientAccessPolicy` read checks: the client, or a coach with an ACTIVE or PAUSED relationship; otherwise 404 CLIENT_NOT_FOUND. ADMIN → 403 FORBIDDEN. 401 when not authenticated.

Response `ClientOverview`:

```
date: date                     the chosen day
today: date                    the client's today
weekStart: date                Monday of the chosen day's week
canAct: boolean                viewer is the client AND has an ACTIVE relationship
inProgress: ClientWorkoutSummary | null   client viewer only: the current coach's workout in progress, any date
day:
  eaten:  Nutrients            existing schema (kcal, proteinG, carbsG, fatG, …)
  target: DayTarget | null     existing schema; the target valid on that day (#50)
  meals:  [ OverviewMeal ]
  extras: {count: int, kcal}
  workouts: [ OverviewWorkout ] the day's workouts (the client viewer's list leaves out the one in progress, shown as inProgress)
  missed:   [ OverviewWorkout ] empty unless viewer is the client and date = today
week:
  days: [ 7 × {date, eatenKcal | null, targetKcal | null, workoutCompleted: boolean} ]
  workoutsCompleted: int
  workoutsScheduled: int        all workouts in the week, any status
  next: {id, name, date} | null
weight: {kg, measuredOn, changeKg | null, comparedOn | null} | null

OverviewMeal:    {name: string | null, mealType: MealType, foods: [string ≤ 3], moreFoods: int,
                  kcal, eaten: boolean}
OverviewWorkout: {workout: ClientWorkoutSummary, exercises: [ExerciseLine ≤ 3], moreExercises: int}
ExerciseLine:    {name, sets: int, reps: int | null, kg: number | null}
```

- **Meals:** on a day with a plan, one `OverviewMeal` per plan meal (its name, its non-removed items, `eaten` = ticked) and `extras` = all diary entries. On a day without a plan, one `OverviewMeal` per meal type that has entries (`name` null, the app shows the meal-type label, `eaten` true) and `extras` = {0, 0}.
- `ClientWorkoutSummary` is the existing schema, so the app reuses `ClientWorkoutCard` and today's Home actions unchanged.
- `eatenKcal` is null for days after the client's today; 0 for past days with nothing eaten.
- Eaten totals and meals use the diary's rule (#51): ticked plan meals (with the client's edits) + extras; meals come from the client's plan copy for that day, or the diary's meal types on a day without a plan.
- Exercise line: the server sends `reps` (and `kg`) only when every set of the exercise shares them, else null. The app shows "‹exercise› · ‹sets› × ‹reps› · ‹kg› kg" (kg part omitted when `kg` is null), or "‹exercise› · ‹sets› sets" when `reps` is null. A COMPLETED workout uses the actual values of its logged sets (`sets` = logged sets).
- **Which workouts:** client viewer → the current coach's workouts, or all of them without a coach (same as Home / Upcoming / History, #40). Coach viewer → only workouts that coach created for the client (same set as their calendar).
- `missed` uses the computed "missed" of #40 (PLANNED in the past).

## 5. Backend

- New feature package `overview/` with `controller/`, `service/`, `dto/`.
- `ClientOverviewService`, one `@Transactional(readOnly = true)` read. It reuses `ClientToday`, `DiaryService` / `DiaryTotals`, `NutritionTargetService`, the workout queries behind `ClientWorkoutService` and `CalendarService`, and `MeasurementService`.
- A missing read method goes into the owning feature's service or repository, never duplicated in `overview/`.
- Bounded queries: one diary range, one target range, one workout range, one measurement lookup per request — not one call per day.
- No Flyway migration, no entity change.
- `docs/domain-model.md`: decision #52 (client overview, read-only aggregate) and the roadmap line; version note v0.28.

## 6. App

- `app/lib/features/overview/`: repository, a Riverpod provider keyed by `(clientId, date)`, and widgets `OverviewView`, the four tiles, the meals block, the workout block, the week chart.
- `ClientHomePage` and `ClientProfilePage` host `OverviewView`. The client's card actions reuse the current Home actions.
- Regenerate the API client after the contract change.
- Theme: `AppCard`, `StatusBadge`, the type scale and status colours from the theme pass; no hand-built sizes.
- Changing week or day keeps the previous content with a light loading state until the new data arrives.
- Load failure: the overview card shows "Couldn't load the overview" with Retry; on the coach page the other cards still load.
- All new strings in English and Romanian `.arb` files.

## 7. Edge cases

- No plan and no entries: eaten 0, meals empty ("Nothing logged").
- No target: `target` and `targetKcal` null; eaten-only tiles, no target line.
- Target change mid-week: per-day target.
- No weigh-in up to the chosen day: `weight` null. No weigh-in at least 30 days earlier: `changeKg` null.
- PAUSED coach: full read-only overview. ENDED: client page already 404.
- Client without a coach: overview works; workouts read-only, `canAct` false.
- Ticked meals from a plan of a former coach: counted, as in the diary.

## 8. Testing

- **Backend (Testcontainers):** access (client, ACTIVE coach, PAUSED coach, ENDED coach 404, other coach 404, ADMIN 403); future date 400; default date; totals equal the diary's; per-day targets including a mid-week change; workout visibility for client vs coach; `missed` only for client today; `next`; weight change and its null cases; `canAct`.
- **Backend unit:** exercise-line summary (uniform, mixed, no kg, completed actuals); 30-day weight comparison.
- **App (widget):** each tile and block, including no target, no weigh-in, rest day and nothing logged; day picking from the chart; week arrows with › disabled on the current week; client actions only when `canAct`; coach view read-only; no overflow at 390 × 844; existing Home tests updated.
