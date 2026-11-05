# Workouts 3b-2 – Workout Plans: Design

**Date:** 2026-11-05
**Status:** design approved section by section; written spec awaiting review
**Scope:** sub-slice **3b-2** of slice 3 (Workouts, `docs/domain-model.md` §11), after 3b-cal-2. The coach builds plan templates: a grid of weeks × weekdays holding copies of library workouts. Assigning a plan to a client is 3b-3. Backend + Flutter.
**Branch:** `feature/workout-plans` (from `feature/workout-times` 4ff4fe4, which is not merged yet; rebase on master once it is)

---

## 1. Goal and success criteria

The coach wants to build multi-week programmes ("3×/week for 8 weeks") once and reuse them. A plan places copies of library workouts on weekdays of numbered weeks; each copy can be edited for progression (a lighter week 5) without touching the library.

Done when:
1. A **Plans** tab lists the coach's plans (search by name, duplicate, delete) and creates a new plan (name, optional description).
2. The plan page shows a weeks × Mon–Sun grid (wide) or week sections with day lines (narrow).
3. "+" in a day copies a chosen library workout into it; a card can be opened in the workout editor, moved to another day, or removed.
4. Weeks can be added, duplicated (to the end) and deleted (later weeks shift up); limits 1–52 weeks and 5 workouts per day.
5. Editing a copy never changes the library workout, and editing the library never changes copies already in plans.
6. Library endpoints and screens never show plan copies; the calendar is unchanged.
7. All new strings exist in English and Romanian.
8. Backend tests (`./mvnw test`) and Flutter tests (`flutter test`) pass; `flutter analyze` is clean.
9. The user checks the running app and approves it.

## 2. Decisions

| # | Decision |
|---|---|
| P1 | Grid = **weeks × weekdays** (Mon–Sun), stored as `day_index` = (week − 1) × 7 + weekday (0 = Monday of week 1). Several workouts per day. Real dates come in 3b-3 (start Monday at assignment). |
| P2 | A cell gets a **copy** of a library workout (picked from the library); the copy can be edited with the 3b-1 editor and changes only itself. No building new workouts inside a plan. |
| P3 | Grid actions: **Move to…** (week + weekday dialog; no drag and drop), **Add week**, **Duplicate week** (copy appended at the end), **Delete week** (later weeks shift up). |
| P4 | A plan has **name + optional description** only; lives in a new **Plans** tab; 3b-2 plans are templates only (no status, dates or client). |
| P5 | **Each action saves immediately** through its own endpoint (approach 1); the grid reloads after each action. A copy is saved from the editor with one whole-workout PUT, as in 3b-1. |
| P6 | Limits: 1–52 weeks, at most 5 workouts per day. Order within a day = `created_at`, then `id`; a moved workout goes to the end of its new day. |
| P7 | Concurrency: last write wins (no version check), as in the library. |

## 3. Data model

### 3.1 Migration `V10__workout_plan.sql`

```sql
CREATE TABLE workout_plan (
    id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    coach_id    uuid         NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    name        varchar(120) NOT NULL,
    description text,
    weeks       smallint     NOT NULL DEFAULT 1,
    created_at  timestamptz  NOT NULL DEFAULT now(),
    updated_at  timestamptz  NOT NULL DEFAULT now(),
    CONSTRAINT ck_workout_plan_weeks CHECK (weeks BETWEEN 1 AND 52)
);

CREATE INDEX ix_workout_plan_coach ON workout_plan (coach_id);

ALTER TABLE workout
    ADD COLUMN workout_plan_id uuid REFERENCES workout_plan (id) ON DELETE CASCADE,
    ADD COLUMN day_index       int,
    ADD CONSTRAINT ck_workout_plan_day CHECK ((workout_plan_id IS NULL) = (day_index IS NULL)),
    ADD CONSTRAINT ck_workout_day_index CHECK (day_index IS NULL OR day_index BETWEEN 0 AND 363),
    ADD CONSTRAINT ck_workout_plan_not_booking CHECK (workout_plan_id IS NULL OR client_id IS NULL);

CREATE INDEX ix_workout_plan_day ON workout (workout_plan_id, day_index) WHERE workout_plan_id IS NOT NULL;
```

`day_index < weeks × 7` and the 5-per-day limit are checked in the service (they span rows). `ck_workout_plan_not_booking` is replaced in 3b-3, when assigned plan workouts get a client and dates. Plan copies keep `coach_id` (the plan's coach) and `status = PLANNED`.

### 3.2 Existing code

- The library (`WorkoutService`, `WorkoutListService`): list, get, update, delete and duplicate add `workout_plan_id IS NULL` (they already exclude bookings), so a plan copy's id answers 404 there.
- Booking a workout (`ScheduledWorkoutService`) only accepts library workouts as the source; a plan copy's id answers 404.
- The calendar filters on `client_id IS NOT NULL` and is not touched.

### 3.3 Domain model changes (v0.13, decision #38)

`workout_plan` gets `weeks` and real types; `client_id`, `is_template`, `source_template_id`, `start_date`, `end_date`, `status` are marked as 3b-3 columns. `workout.workout_plan_id` and `day_index` documented with their CHECKs; the "three kinds" paragraph says library endpoints never see plan copies; decision #38; §11 updated. CLAUDE.md: library endpoints never see bookings or plan workouts. Committed with this spec.

## 4. API

Added to `docs/api/openapi.yaml` before implementation; tag `workout-plans`; all under `/coach/workout-plans`, role COACH, available to coaches whose email is not yet verified (like the library). A plan the coach does not own answers 404.

| Method + path | Request | Response |
|---|---|---|
| `GET /coach/workout-plans` | `q` (≤ 100, case-insensitive substring of the name), `page`, `size` (1–100, default 20) | page of `WorkoutPlanSummary` (`id`, `name`, `description`, `weeks`, `workoutCount`, `updatedAt`), ordered by `updatedAt` desc, then `id` |
| `POST /coach/workout-plans` | `WorkoutPlanRequest` (`name` 1–120 trimmed, `description` ≤ 2000 or null) | 201 `WorkoutPlan` with `weeks = 1` |
| `GET /coach/workout-plans/{id}` | | `WorkoutPlan`: `id`, `name`, `description`, `weeks`, `createdAt`, `updatedAt`, `workouts[]` of `PlanWorkoutSummary` (`id`, `name`, `dayIndex`, `exerciseCount`) ordered by `dayIndex`, `createdAt`, `id` |
| `PUT /coach/workout-plans/{id}` | `WorkoutPlanRequest` | `WorkoutPlan` |
| `DELETE /coach/workout-plans/{id}` | | 204; deletes the plan and all its copies |
| `POST /coach/workout-plans/{id}/duplicate` | | 201 `WorkoutPlan`: deep copy named with `DuplicateNames.copyOf` ("… (copy)") |
| `POST /coach/workout-plans/{id}/workouts` | `AddPlanWorkoutRequest` (`libraryWorkoutId`, `dayIndex`) | 201 `WorkoutPlan` (the updated plan) |
| `GET /coach/workout-plans/{id}/workouts/{workoutId}` | | `PlanWorkout`: the library `Workout` body plus `planId`, `planName`, `dayIndex` |
| `PUT /coach/workout-plans/{id}/workouts/{workoutId}` | the library `WorkoutRequest` (name, description, exercises, sets) | `PlanWorkout` |
| `POST /coach/workout-plans/{id}/workouts/{workoutId}/move` | `MovePlanWorkoutRequest` (`dayIndex`) | `WorkoutPlan` |
| `DELETE /coach/workout-plans/{id}/workouts/{workoutId}` | | `WorkoutPlan` |
| `POST /coach/workout-plans/{id}/weeks` | | `WorkoutPlan` (`weeks + 1`) |
| `POST /coach/workout-plans/{id}/weeks/{week}/duplicate` | | `WorkoutPlan` |
| `DELETE /coach/workout-plans/{id}/weeks/{week}` | | `WorkoutPlan` |

Grid actions return the updated `WorkoutPlan`, so the page refreshes from the response without a second GET.

**Errors** (existing error format):
- **404:** the plan is not the coach's; `workoutId` is not in that plan; `libraryWorkoutId` is not one of the coach's library workouts (a booking or plan copy counts as not found); `week` is not in `1 … weeks`.
- **400 `VALIDATION_FAILED`:** `dayIndex` missing (`REQUIRED`) or outside `0 … weeks × 7 − 1` (`OUT_OF_RANGE`); `libraryWorkoutId` missing (`REQUIRED`); name/description as for the library (`REQUIRED`, `TOO_LONG`); the workout body on PUT exactly as for the library (field paths like `exercises[2].sets[0].reps`). `MALFORMED_REQUEST` for a non-UUID id.
- **409:** `PLAN_DAY_FULL` (add or move into a day that already has 5 workouts); `PLAN_MAX_WEEKS` (add or duplicate a week when the plan has 52); `PLAN_LAST_WEEK` (delete the only week).

## 5. Backend

New classes in the `workout` package: `WorkoutPlan` entity + `WorkoutPlanRepository`; `WorkoutPlanService` (plan CRUD, duplicate, weeks); `PlanWorkoutService` (add, get, save, move, remove copies); `WorkoutPlanController`; DTO records; a small `PlanDays` util (`dayIndex` ↔ week/weekday, week range) with unit tests. The `Workout` entity gets `workoutPlanId` and `dayIndex`.

Rules:
- **Copy** (add): a deep copy of the library workout (name, description, exercises with position/superset/rest/notes, sets), `coach_id` = coach, `workout_plan_id` + `day_index` set, `client_id` null. Reuse `WorkoutContent.copyContent`, which bookings already use. Soft-deleted own exercises stay in the copy, as for bookings.
- **Save a copy:** the library `WorkoutContentValidator` and whole-content replace; plan and day unchanged.
- **Move:** same day → no-op, 200; otherwise checks range and day capacity; the moved row's `created_at` is set to now so it sorts last.
- **Delete week n** (one transaction): delete workouts with `day_index` in `[(n−1)×7, n×7−1]`, subtract 7 from every `day_index ≥ n×7`, `weeks − 1`.
- **Duplicate week n** (one transaction): deep-copy week n's workouts in their order to `day_index + (weeks − n + 1) × 7`, i.e. the same weekday of the new last week, then `weeks + 1`.
- **Duplicate plan:** new plan with the same description and weeks, every workout deep-copied with the same `day_index`, in order.
- Every action updates the plan's `updated_at`.
- Immutability (7.1): plan copies are always `PLANNED` in 3b-2; the shared COMPLETED guard is still called on save so 3b-3/3c need no change.

## 6. Frontend

**Tabs.** Workouts, **Plans**, Exercises, Calendar. Plans is selected on `/coach/plans` and below.

**Plans list (`/coach/plans`).** Like the workout library: search field, "New plan" button, rows with the name, "{weeks} weeks · {count} workouts" and a menu (Duplicate, Delete with confirmation). Empty state: "You haven't created a plan yet. Plans arrange your workouts over weeks and can later be assigned to clients." "New plan" opens a dialog (name, description); saving creates the plan and opens it.

**Plan page (`/coach/plans/:id`).**
- Header: name, description, pencil → the same dialog to edit them; back to the list.
- **Wide (≥ 700 px):** a grid with one row per week (header "Week 3" with a menu: Duplicate week, Delete week) and columns Mon–Sun. Each cell lists compact cards (workout name, "{n} exercises") and a "+" button. Below the grid, "+ Add week".
- **Narrow (< 700 px):** a section per week (same header and menu) with one line per weekday: day label, cards, "+".
- **"+"** opens a library-workout picker with search (the search list inside the calendar's `BookWorkoutDialog` is extracted into a shared widget used by both); choosing one adds the copy. "+" is disabled when the day has 5 workouts; "Add week" and "Duplicate week" are disabled at 52 weeks; "Delete week" is hidden when the plan has one week. "Delete week" asks for confirmation when the week has workouts.
- **Card:** tap or "Edit" → the editor; "Move to…" → dialog with a week dropdown and weekday chips (current day preselected); "Remove" → confirmation ("Changes made to this copy will be lost").
- Each action shows progress on its control, replaces the plan with the response, and shows server errors in a snackbar (localized for `PLAN_DAY_FULL`, `PLAN_MAX_WEEKS`, `PLAN_LAST_WEEK`).

**Editor (`/coach/plans/:id/workouts/:workoutId`).** The 3b-1 `WorkoutEditorPage`, given a new plan `EditorTarget` (next to the existing library and booking targets). Header: "{plan name} · Week 2, Tue". Save and Cancel return to the plan page; the unsaved-changes guard is unchanged.

**Code.** A new `lib/features/coach/workouts/plans/` folder: repository, list page, plan page, grid (wide/narrow), dialogs (plan details, move), day helpers matching the backend's `PlanDays`.

**Strings (en + ro).** Plans tab, New plan, plan name/description, "{weeks} weeks · {count} workouts", Week {n}, weekday short names (existing ones reused where present), Add week, Duplicate week, Delete week, Move to…, Remove, confirmations, empty states, the three conflict errors.

## 7. Testing

**Backend (Testcontainers):**
- Schema: plan without day / day without plan rejected; `day_index` 364 rejected; plan workout with a client rejected; `weeks` 0 and 53 rejected; deleting a coach removes plans and copies.
- Each endpoint: happy path; another coach → 404; client and anonymous → rejected; the validation and conflict codes in §4.
- Isolation: library list/get/update/delete/duplicate never see plan copies; booking from a plan copy → 404; plan endpoints reject a library or booking id as `workoutId`; the calendar is unchanged.
- Copy semantics: editing the library after adding leaves the copy unchanged and vice versa; duplicating a plan or a week creates new ids down to sets.
- Weeks: delete a middle week (shifted `day_index`, `weeks`); duplicate week (weekday and order kept); move to the same day is a no-op; moved workout sorts last.
- Ordering: the list sorts by `updatedAt`; actions bump `updatedAt`.

**Backend unit:** `PlanDays` (index ↔ week/weekday, week ranges).

**Flutter unit:** day helpers; repository JSON mapping.

**Flutter widget:** Plans list (search, empty state, duplicate, delete confirm); plan page wide grid and narrow sections; "+" → picker → add; Move to… sends the right `dayIndex`; Remove confirmation; week menu actions, "Delete week" hidden for one week; disabled "+" at 5 and "Add week" at 52; editor in plan mode loads/saves through plan endpoints and shows the plan header; the Plans tab is selected on plan routes.

## 8. Delivery order

1. Spec, domain model v0.13, CLAUDE.md rule (this commit).
2. Contract + regenerated client.
3. Migration, entity, library/booking isolation + tests.
4. Plan CRUD, list, duplicate + tests.
5. Plan workouts: add, get, save, move, remove + tests.
6. Weeks: add, duplicate, delete + tests.
7. Flutter: Plans tab, list page, new/edit dialog.
8. Flutter: plan page grid (wide/narrow), picker, card menu, week menu.
9. Flutter: editor in plan mode.
10. Verification notes; merge after the user approves.

## 9. Out of scope

- Assigning a plan to a client, start dates, plan status, editing an assigned copy (3b-3).
- Client logging (3c).
- Drag and drop; inserting a week in the middle; reordering workouts within a day.
- Building a new workout directly inside a plan; "save copy to library".
- Tags, levels or goals on plans.
- Video workouts (media slice).
