# Workouts 3b-1 – Workout Builder: Design

**Date:** 2026-10-20
**Status:** design approved section by section; written spec awaiting review
**Scope:** sub-slice 3b-1 of slice 3 (Workouts, `docs/domain-model.md` §11). The coach's library of reusable workouts: a list with search, and a full-page editor with exercises from the exercise library, sets, rest, notes and supersets; create, edit, duplicate and delete. Backend + Flutter.
**Branch:** `feature/workout-builder`

---

## 1. Goal and success criteria

Templates have two levels: reusable **workouts** (this slice) and **plans** that arrange them over weeks and days (3b-2). 3b is split into three sub-slices, each with its own spec, plan and implementation:

| Sub-slice | Content |
|---|---|
| **3b-1 Workout builder** (this spec) | the coach's reusable workouts: exercises, sets, rest, notes, supersets |
| 3b-2 Plan builder | plans that arrange library workouts over weeks and days (copies, not links) |
| 3b-3 Assign and edit per client | deep copy of a plan to a client with a start date, editing the client's copy, the client's plans on the client page, immutability of completed workouts |

3c (the client logs sets, completes or skips, star feedback) stays as in §11.

Done when:
1. A coach opens **Workouts** and lands on the **Workouts** tab: their workouts, searchable by name, paginated.
2. A coach can create a workout in a full-page editor: name, description, exercises picked from the library (global and own), one row per set (type, reps, kg, RPE), rest and a note per exercise, supersets; reorder by drag handle; save once.
3. A coach can edit, duplicate and delete their own workouts. Nobody else can see them: another coach gets 404, CLIENT and ADMIN get 403.
4. All UI strings exist in English and Romanian; exercise names are shown as stored (English seed).
5. Backend tests (`./mvnw test`) and Flutter tests (`flutter test`) pass; `flutter analyze` is clean.
6. The user checks the running app (build, save, reload, duplicate, delete, RO, 390 px, unsaved changes) and approves it.

## 2. Decisions

| # | Decision |
|---|---|
| W1 | Two levels of templates: reusable workouts, then plans that arrange them (3b-2). A plan holds **copies** of library workouts, never links. |
| W2 | 3b split into 3b-1 / 3b-2 / 3b-3; this spec is 3b-1. |
| W3 | Only exercise-based workouts. "Workout Based On Video" (screenshot) waits for the media slice; **Create workout** opens the editor directly, without a type step. |
| W4 | One format ("Normal"): exercises in order with sets; supersets allowed. No format dropdown; a `format` column can come later. |
| W5 | No tags. The list searches by name; the exercise panel uses the existing muscle / equipment / scope filters. |
| W6 | One row per set: type, reps (required), kg, RPE. **Add set** copies the previous row. Reps are a single number (a min–max range can come later as one column). |
| W7 | Full-page editor with its own URL. Library panel on the right from 1000 px; below that, an **Add exercise** button opens it as a full-screen sheet. Exercises are added with a **+** button (no drag from the panel); a drag handle only reorders. Supersets via **Group with next** / **Ungroup**. |
| W8 | Storage in the domain model's `workout` / `workout_exercise` / `workout_set` tables: a library workout is a `workout` with `coach_id` and no plan. Only the columns 3b-1 uses are created now; 3b-2, 3b-3 and 3c add theirs in their own migrations. |
| W9 | One **Save** for the whole workout: the request carries the full workout and the server replaces its contents in one transaction. Leaving with unsaved changes asks first. Last save wins (no version check), as in the exercise library. |
| W10 | Library workouts are deleted permanently (nothing references them; plans hold copies). |
| W11 | A workout refers to exercises by id (no name copy). A coach's exercise that is later soft-deleted stays in workouts that use it, shown with a "deleted" mark; re-saving keeps it, but it cannot be added anew. |

The screens take the layout of `docs/design/workout-dashboard/` (reference only): empty state, editor with the library panel on the right, "N exercises added" bar.

## 3. Data model

### 3.1 Migration `V7__workout.sql`

**`workout`** – a reusable workout

| Column | Type | Notes |
|---|---|---|
| id | uuid PK default `gen_random_uuid()` | |
| coach_id | uuid not null FK → app_user `ON DELETE CASCADE` | owner; becomes nullable in 3b-2 (plan workouts) |
| name | varchar(120) not null | |
| description | text null | |
| created_at, updated_at | timestamptz not null default `now()` | |

Index: `ix_workout_coach (coach_id)`.

**`workout_exercise`**

| Column | Type | Notes |
|---|---|---|
| id | uuid PK | |
| workout_id | uuid not null FK → workout `ON DELETE CASCADE` | |
| exercise_id | uuid not null FK → exercise (`NO ACTION`, `DEFERRABLE INITIALLY DEFERRED`) | deleting a coach cascades to both their exercises and their workouts, and the cascades run as separate trigger statements, so the check is deferred to commit; deleting an exercise still in use fails at commit |
| position | int not null | CHECK `position >= 1`; unique `(workout_id, position)` |
| superset_group | int null | CHECK `superset_group >= 1` |
| rest_seconds | int null | CHECK `0..600` |
| coach_notes | text null | |

Index: `ix_workout_exercise_exercise (exercise_id)` (FK lookups).

**`workout_set`**

| Column | Type | Notes |
|---|---|---|
| id | uuid PK | |
| workout_exercise_id | uuid not null FK → workout_exercise `ON DELETE CASCADE` | |
| set_number | int not null | CHECK `>= 1`; unique `(workout_exercise_id, set_number)` |
| set_type | varchar(20) not null | CHECK in `WARMUP`, `WORKING`, `DROP`, `FAILURE` |
| planned_reps | int not null | CHECK `1..100` |
| planned_weight_kg | numeric(6,2) null | CHECK `0..1000` |
| planned_rpe | numeric(3,1) null | CHECK `1..10` and a multiple of 0.5 |

Constraint names follow the existing migrations (`ck_…`, `uq_…`, `ix_…`). Text length limits (name 120, description 2000, coach notes 1000) are enforced by validation; the DB keeps `varchar(120)` on the name only, like `exercise`.

### 3.2 Rules (service layer)

- 1–30 exercises per workout; 1–20 sets per exercise.
- Position and set number come from list order (1, 2, 3…, no gaps).
- A superset = consecutive exercises with the same `superset_group`, at least two of them. On save the server renumbers groups 1, 2, 3… in order of appearance.
- Allowed exercises: global, or the coach's own non-deleted ones. A soft-deleted own exercise is accepted only if it is already in this workout (on update). Anything else → `EXERCISE_NOT_AVAILABLE`.
- Only the owner reads or writes a workout; for anyone else it does not exist.

### 3.3 Domain model changes (`docs/domain-model.md` v0.10, decision #35)

- `workout`: add `coach_id` (owner of a library workout) and `description`; `workout_plan_id` becomes nullable; rule "library workout (`coach_id` set, no plan) **or** plan workout (plan set, no `coach_id`)", enforced from 3b-2.
- `workout_set.planned_reps` becomes required.
- Library workouts are deleted permanently; plans hold copies.
- §7 exercise note: workouts now refer to exercises; the coach-deletion question stays open (§10 #2).
- §11: 3b listed as 3b-1 / 3b-2 / 3b-3.

## 4. API

Contract first in `docs/api/openapi.yaml`, then the Flutter client is regenerated. Base `/api/v1`, `bearerAuth`, COACH only through the existing `/coach/**` rule. Pagination and errors as `/coach/exercises`.

| Endpoint | operationId | Response | Purpose |
|---|---|---|---|
| `GET /coach/workouts` | `listWorkouts` | `200 WorkoutListPage` | my workouts, ordered by `lower(name), id` |
| `GET /coach/workouts/{id}` | `getWorkout` | `200 Workout` | one of my workouts |
| `POST /coach/workouts` | `createWorkout` | `201 Workout` | create |
| `PUT /coach/workouts/{id}` | `updateWorkout` | `200 Workout` | replace the whole workout |
| `DELETE /coach/workouts/{id}` | `deleteWorkout` | `204` | delete permanently |
| `POST /coach/workouts/{id}/duplicate` | `duplicateWorkout` | `201 Workout` | copy as `<name> (copy)` (existing `DuplicateNames`) |

**List parameters:** `q` (case-insensitive substring of the name, max 100; escaped with `LikePatterns`), `page`, `size` (as the exercise list).

**Schemas:**
- `SetType`: `WARMUP`, `WORKING`, `DROP`, `FAILURE`.
- `WorkoutRequest`: `name` (trimmed, 1–120), `description` (nullable, trimmed, max 2000; blank → null), `exercises[]` (required).
- `WorkoutExerciseRequest`: `exerciseId` (required), `supersetGroup` (nullable, ≥ 1), `restSeconds` (nullable, 0–600), `coachNotes` (nullable, trimmed, max 1000; blank → null), `sets[]` (required).
- `WorkoutSetRequest`: `setType` (required), `reps` (required, 1–100), `weightKg` (nullable, 0–1000, rounded to 2 decimals), `rpe` (nullable, 1–10, step 0.5).
- `Workout`: `id`, `name`, `description`, `exercises[]`, `createdAt`, `updatedAt`.
- `WorkoutExercise`: `exerciseId`, `name`, `primaryMuscleGroup`, `equipment` (nullable), `scope`, `deleted`, `supersetGroup`, `restSeconds`, `coachNotes`, `sets[]`.
- `WorkoutSet`: `setType`, `reps`, `weightKg`, `rpe`.
- `WorkoutListItem`: `id`, `name`, `exerciseCount`, `updatedAt`.
- `WorkoutListPage`: `items[]`, `page`, `size`, `totalItems`, `totalPages`.

**Duplicate:** copies name, description, exercises and sets (deleted own exercises included, as they are); new ids and timestamps.

**Errors** (check order as in earlier slices: single-field validation → access → cross-field):

| Case | Status | `code` / field error |
|---|---|---|
| single-field input errors | 400 | `VALIDATION_FAILED`; fields by full path, e.g. `exercises[2].sets[0].reps`, existing codes (`REQUIRED`, `TOO_LONG`, `OUT_OF_RANGE`, …) |
| unknown id or another coach's workout | 404 | `WORKOUT_NOT_FOUND` |
| no exercises / more than 30 | 400 | `REQUIRED` / `TOO_MANY` on `exercises` |
| no sets / more than 20 | 400 | `REQUIRED` / `TOO_MANY` on `exercises[i].sets` |
| exercise not allowed | 400 | `EXERCISE_NOT_AVAILABLE` on `exercises[i].exerciseId` |
| superset of one, or not consecutive | 400 | `SUPERSET_INVALID` on `exercises[i].supersetGroup` |
| CLIENT or ADMIN | 403 | existing access-denied response |
| not signed in | 401 | existing |

A coach of any status may use the library (as the exercise library).

## 5. Backend

In the existing `com.anafitlab.backend.workout` package:

```
workout/
  controller/ WorkoutController          HTTP ⇄ DTOs only
  service/    WorkoutService             get / create / update / delete / duplicate; ownership
              WorkoutListService         query → page of list items
              WorkoutContentValidator    limits, allowed exercises, supersets (cross-field rules)
  repository/ WorkoutRepository          Spring Data JPA
              WorkoutListQuery           NamedParameterJdbcTemplate, like ExerciseListQuery
  entity/     Workout, WorkoutExercise, WorkoutSet, SetType
  dto/        WorkoutRequest, WorkoutExerciseRequest, WorkoutSetRequest,
              WorkoutResponse, WorkoutExerciseResponse, WorkoutSetResponse,
              WorkoutListItem, WorkoutListPage
  util/       SupersetGroups             normalization and consecutiveness check
```

- **Ownership:** load by `id` and `coach_id = current coach`; otherwise `WORKOUT_NOT_FOUND`. Current coach from `CurrentUser`.
- **Save:** `@Transactional`; on update the workout's exercises (and their sets, by cascade) are deleted and re-inserted from the request; `updated_at` is set.
- **Allowed exercises:** one query for all requested ids (`id IN (:ids) AND (owner_id IS NULL OR owner_id = :me)`), plus the ids already in the workout for the deleted-exercise rule.
- **Response:** exercise details (`name`, `primaryMuscleGroup`, `equipment`, `scope`, `deleted`) loaded in one query, not per exercise.
- **Errors:** new codes `WORKOUT_NOT_FOUND`, `EXERCISE_NOT_AVAILABLE`, `SUPERSET_INVALID` in `messages.properties` / `messages_ro.properties`. `TOO_MANY` already exists on the backend; the app gets its `error_TOO_MANY` message.

## 6. Frontend

**Navigation and routes:**
- `WorkoutsTabs`: **Workouts | Exercises**. `/coach/workouts` now redirects to `/coach/workouts/library`; the sidebar's Workouts item opens it.
- `/coach/workouts/library` – list; `?q=&page=` in the URL (page one-based in the URL).
- `/coach/workouts/library/new` – editor, new workout.
- `/coach/workouts/library/:id` – editor, existing workout.

**Files** in `app/lib/features/coach/workouts/library/`:

| File | Responsibility |
|---|---|
| `workout_list_query.dart` | search and page; URL round-trip; a new search resets to page 1 |
| `workouts_repository.dart` | wraps the generated client, throws `ApiError`; `workoutListProvider` (family by query), `workoutProvider` (family by id) |
| `workouts_page.dart` | search, rows (name, "N exercises", updated date, ⋮ Duplicate / Delete), pagination, empty state (screenshot text) / no matches / error with Retry, **Create workout** |
| `workout_draft.dart` | immutable editor state: name, description, exercises with sets and groups; operations (add, remove, reorder, group with next, ungroup, add set copying the last, edit cell); conversion to `WorkoutRequest`; "changed since load" |
| `workout_editor_page.dart` | layout: header (back, title, Delete, Duplicate, Save), fields, exercise cards, library panel or sheet, bottom bar; save, server errors, unsaved-changes guard, not-found state |
| `exercise_card.dart` | one exercise: handle, name, muscle, deleted mark, rest, note, sets table, menu, superset bar, collapse |
| `exercise_picker.dart` | library panel/sheet on top of the existing `exerciseListProvider` (search, muscle, equipment, scope) with **+** per row |

**Behaviour:**
- **Save** disabled while saving; server errors mapped by field path onto fields and cells, the first scrolled into view; success → snackbar; a new workout replaces the URL with its id; the list provider is invalidated.
- **Unsaved changes:** Back, Cancel and in-app navigation ask "Discard changes?"; closing or reloading the browser tab shows the browser's warning (`beforeunload`, web only). Nothing is asked when nothing changed.
- **Picker:** adding appends the exercise with one `WORKING` set (reps 10); the sheet stays open for several adds.
- **Collapse all** folds every card to one line ("Back squat · 4 sets").
- Delete and Duplicate from the editor save nothing; with unsaved changes they ask first.
- 390 px: fields stack, the sets table stays one row per set (compact columns).
- All strings in `app_en.arb` / `app_ro.arb`; generated files regenerated, never hand-edited.

## 7. Testing

**Backend integration** (`workout/WorkoutLibraryTest`, Testcontainers):
- Create → get returns order, supersets and sets as sent; update replaces everything (no old rows left); duplicate (`(copy)`, independent of the original); delete → 404.
- List: only mine, `q` case-insensitive with escaped `%`/`_`, ordering, pagination, `exerciseCount`.
- Access: another coach → 404 on get / put / delete / duplicate; CLIENT and ADMIN → 403; anonymous → 401.
- Validation: each single-field error with its full path; empty and over-limit exercises and sets; `EXERCISE_NOT_AVAILABLE` (another coach's, unknown, newly added deleted one) and the deleted one kept on re-save; `SUPERSET_INVALID` (single, gap); groups renumbered; a bad field on a missing workout → 400.

**Schema** (`SchemaConstraintsTest`): set-type CHECK, unique positions and set numbers, cascades from workout, deleting a coach with workouts that use their own exercises succeeds.

**Backend unit:** `SupersetGroups`; `WorkoutContentValidator`.

**Flutter:** `WorkoutListQuery` URL round-trip; `WorkoutDraft` operations and request; list page states, duplicate, delete with confirm; editor: add from panel, add/remove set, remove exercise, reorder, group/ungroup, collapse all, request shape on save, server field errors on cells, new workout gets its URL, unsaved-changes prompt (and none when unchanged), not found, 390 px sheet stays open; router paths and guards; ARB parity and error-code keys.

**Manual browser check** by the user: build a workout with a superset and a pyramid; save, reload, duplicate, delete; RO; 390 px; leave with unsaved changes.

## 8. Delivery order

Commits on `feature/workout-builder`:
1. Spec and `docs/domain-model.md` (§3.3).
2. `docs/api/openapi.yaml`.
3. `V7__workout.sql`, entities, schema tests.
4. Backend services, controller, tests.
5. Regenerated Flutter API client.
6. Flutter list, editor, localization, tests.
7. Verification notes; merge after the user approves.

## 9. Out of scope

- Plans (3b-2), assigning and client copies (3b-3), client logging and feedback (3c).
- Video workouts and media (W3); tags (W5); workout formats other than "Normal" (W4); rep ranges (W6).
- Drag from the panel into the workout (W7).
- Version check for concurrent edits (W9).
