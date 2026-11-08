# Workouts 3c – Client Workouts: Design

**Date:** 2026-11-08
**Status:** design approved section by section; written spec awaiting review
**Scope:** sub-slice **3c** of slice 3 (Workouts, `docs/domain-model.md` §11), after 3b-3. The client sees their dated workouts (bookings and client-plan workouts), logs them live set by set, completes or skips them and rates them; the coach sees the results read-only. Backend + Flutter, client side plus small coach-side changes.
**Branch:** `feature/client-workouts` (from master ba867f2)

---

## 1. Goal and success criteria

Until now the coach plans workouts, but the client cannot open them. 3c closes the loop: the client trains with the app on their phone, and the coach sees what was actually done.

Done when:
1. A client lands on a **Home ("Today")** page showing their in-progress workout, today's workouts and missed workouts of the last 14 days; a **Workouts** section lists Upcoming and History; navigation is Home · Workouts · Profile.
2. The client can **start** a `PLANNED` workout dated today or earlier (their timezone), **tick sets** with actual reps / kg / RPE (pre-filled from the plan, saved per set), and **finish** it with optional effort (1–10), stars (1–5) and a comment.
3. The client can **skip** a `PLANNED` workout (today or earlier) with an optional reason, and **cancel** a started workout while no set is ticked.
4. A completed workout without stars can be **rated later**, once.
5. Each exercise in the logging view shows the coach's notes, rest as text and **"Last time"** (the client's values from their most recent completed workout with that exercise).
6. `COMPLETED` and `SKIPPED` never change; once a workout is not `PLANNED`, the coach can no longer edit, move, re-time or delete it (bookings and plan workouts alike).
7. The coach's calendar and client-plan grid show completed / skipped / in progress / **missed**, with stars; opening a non-`PLANNED` workout shows a read-only **results view** (planned vs actual, effort, note, stars, skip reason).
8. Only an `ACTIVE` relationship lets the client start, log, skip, finish or rate; with `PAUSED` / `ENDED` the client still sees their workouts read-only.
9. All new strings exist in English and Romanian.
10. Backend tests (`./mvnw test`) and Flutter tests (`flutter test`) pass; `flutter analyze` is clean.
11. The user checks the running app and approves it.

## 2. Decisions

| # | Decision |
|---|---|
| W1 | **Live logging** during the workout: the client ticks each set as they finish it; every tick is saved immediately; `IN_PROGRESS` and per-set `completed_at` are used. |
| W2 | The client changes **only actual values** (reps, kg, RPE) and may leave sets unticked. No adding sets or exercises, no swapping exercises. |
| W3 | The client can start or skip `PLANNED` workouts dated **today or earlier** in their own timezone (`ClientToday`); future workouts are view-only. |
| W4 | **Skip** is explicit (optional reason, stored in `client_notes`) and final like completion. A past `PLANNED` workout is shown as **missed**: derived on read (`PLANNED` and `scheduled_date < client's today`), never stored, and can still be done or skipped. No background job. |
| W5 | Once `IN_PROGRESS`, the coach cannot change the workout (same rule as 3b-3: only `PLANNED` changes). The client can **cancel** back to `PLANNED` only while no set is ticked. |
| W6 | **One finish screen**, everything optional: effort 1–10 (`perceived_exertion`), stars 1–5 (`feedback.rating`), one comment (`client_notes`). Stars not given can be added later, once, stars only. `feedback.comment` stays unused in 3c. |
| W7 | The coach sees results **in existing screens** (calendar, client-plan grid, booking/plan workout page): status look, missed, stars, read-only planned-vs-actual view. No new coach pages. Notifications come in slice 8. |
| W8 | Client app: **Home "Today"** + **Workouts** (Upcoming / History) + **Profile**; bottom navigation bar on narrow screens, navigation rail on wide ones. No plan grid for the client in 3c. |
| W9 | Only an **`ACTIVE`** relationship allows client actions; `PAUSED` / `ENDED` make the client's workouts view-only for them (history and future stay visible). |
| W10 | Logging helpers: coach notes, rest as text, **"Last time"**. No rest timer. |
| W11 | API approach: **small action endpoints** under `/me/workouts` (start, cancel, skip, finish, one set at a time, feedback), rules in a new `WorkoutExecutionService`. |
| W12 | At most **one `IN_PROGRESS`** workout per client. **Finish needs at least one ticked set** (otherwise the app suggests Skip). |
| W13 | The home page lists missed workouts of the **last 14 days**. |

## 3. Data model

### 3.1 Migration `V12__workout_execution.sql`

No new entities or relations: it creates the columns and table the domain model already describes (§7 `workout`, `workout_set`; §8 `feedback`).

```sql
ALTER TABLE workout
    ADD COLUMN started_at         timestamptz,
    ADD COLUMN completed_at       timestamptz,
    ADD COLUMN client_notes       text,
    ADD COLUMN perceived_exertion smallint,
    ADD CONSTRAINT ck_workout_client_notes CHECK (client_notes IS NULL OR length(client_notes) <= 2000),
    ADD CONSTRAINT ck_workout_perceived_exertion CHECK (perceived_exertion IS NULL OR perceived_exertion BETWEEN 1 AND 10),
    ADD CONSTRAINT ck_workout_started_at CHECK ((started_at IS NOT NULL) = (status IN ('IN_PROGRESS', 'COMPLETED'))),
    ADD CONSTRAINT ck_workout_completed_at CHECK ((completed_at IS NOT NULL) = (status = 'COMPLETED'));

ALTER TABLE workout_set
    ADD COLUMN actual_reps      int,
    ADD COLUMN actual_weight_kg numeric(6,2),
    ADD COLUMN actual_rpe       numeric(3,1),
    ADD COLUMN completed_at     timestamptz,
    ADD CONSTRAINT ck_workout_set_actual_reps CHECK (actual_reps IS NULL OR actual_reps BETWEEN 0 AND 100),
    ADD CONSTRAINT ck_workout_set_actual_weight CHECK (actual_weight_kg IS NULL OR actual_weight_kg BETWEEN 0 AND 1000),
    ADD CONSTRAINT ck_workout_set_actual_rpe CHECK (actual_rpe IS NULL
        OR (actual_rpe BETWEEN 1 AND 10 AND actual_rpe * 2 = trunc(actual_rpe * 2))),
    -- ticked = completed_at set and actual_reps set; unticked = no actual values
    ADD CONSTRAINT ck_workout_set_done CHECK (
        (completed_at IS NOT NULL AND actual_reps IS NOT NULL)
        OR (completed_at IS NULL AND actual_reps IS NULL AND actual_weight_kg IS NULL AND actual_rpe IS NULL));

CREATE TABLE feedback (
    id         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    workout_id uuid        NOT NULL UNIQUE REFERENCES workout (id) ON DELETE CASCADE,
    client_id  uuid        NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    coach_id   uuid        NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    rating     smallint    NOT NULL,
    comment    text,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT ck_feedback_rating CHECK (rating BETWEEN 1 AND 5),
    CONSTRAINT ck_feedback_comment CHECK (comment IS NULL OR length(comment) <= 2000)
);

CREATE INDEX ix_feedback_client ON feedback (client_id);
CREATE INDEX ix_feedback_coach ON feedback (coach_id);
```

Existing rows are all `PLANNED` with no execution data, so the CHECKs hold. `feedback.coach_id` is the workout's `coach_id`. An index supporting "Last time" (`workout_exercise (exercise_id)` exists; `workout (client_id, status, completed_at)`) is added if the query needs it (checked with `EXPLAIN` during implementation).

### 3.2 Existing code

- `Workout` / `WorkoutSet` entities gain the new fields; new `Feedback` entity + repository in `workout/`.
- `WorkoutStatus` already has `PLANNED`, `IN_PROGRESS`, `COMPLETED`, `SKIPPED`.
- `ClientToday` (profile feature) gives the client's today.
- The coach's content replace (`WorkoutContent`) only runs on `PLANNED` workouts, so it never touches actual values.

### 3.3 Domain model changes (v0.15, decision #40)

No entity or relation changes. Decision #40 records W1–W13; §7.1 extends immutability to `SKIPPED` and states that the coach changes only `PLANNED` workouts (bookings included); `feedback` notes that `comment` is unused in 3c and that rating happens on finish or later.

## 4. API

All under `/api/v1`, defined in `docs/api/openapi.yaml` before implementation. `SecurityConfig`: `/me/workouts/**` → `hasRole("CLIENT")` (coaches and admins 403). A workout that is not the caller's (or not a dated client workout) → 404 `WORKOUT_NOT_FOUND`.

| Method + path | Body | Response |
|---|---|---|
| `GET /me/workouts/today` | – | `ClientTodayResponse {inProgress?, today[], missed[], canAct}` (items `ClientWorkoutSummary`) |
| `GET /me/workouts/upcoming?page&size` | – | page of `ClientWorkoutSummary`, `scheduled_date > today`, by date, time |
| `GET /me/workouts/history?page&size` | – | page of `ClientWorkoutSummary`, `COMPLETED` / `SKIPPED`, newest first (`completed_at` or `updated_at`, then date) |
| `GET /me/workouts/{id}` | – | `ClientWorkoutResponse` |
| `POST /me/workouts/{id}/start` | – | `ClientWorkoutResponse` |
| `POST /me/workouts/{id}/cancel` | – | `ClientWorkoutResponse` |
| `POST /me/workouts/{id}/skip` | `{reason?}` (≤ 2000) | `ClientWorkoutResponse` |
| `PUT /me/workouts/{id}/sets/{setId}` | `{done, actualReps?, actualWeightKg?, actualRpe?}` | `ClientWorkoutSetResponse` |
| `POST /me/workouts/{id}/finish` | `{perceivedExertion?, rating?, comment?}` | `ClientWorkoutResponse` |
| `POST /me/workouts/{id}/feedback` | `{rating}` | `ClientWorkoutResponse` |

- `ClientWorkoutSummary`: `id, name, scheduledDate, startTime?, durationMinutes?, status, missed, planName?, exerciseCount, setCount, doneSetCount, perceivedExertion?, rating?`.
- `ClientWorkoutResponse`: summary fields + `description, startedAt?, completedAt?, clientNotes?, canAct` (relationship `ACTIVE`), `exercises[]`: `{id, exerciseId, exerciseName, position, supersetGroup?, restSeconds?, coachNotes?, lastTime?: {date, sets[{reps, weightKg?, rpe?}]}, sets[]}`; set: `{id, setNumber, setType, plannedReps, plannedWeightKg?, plannedRpe?, done, actualReps?, actualWeightKg?, actualRpe?, completedAt?}`. Exercise names use the same name resolution as the coach's workout responses.
- `PUT …/sets/{setId}`: `done = true` requires `actualReps`; `done = false` clears all actual values (other fields ignored). Ranges as the CHECKs (400 on violation). A set not in this workout → 404.
- 409 codes: `WORKOUT_NOT_STARTED_YET` (future date), `ANOTHER_WORKOUT_IN_PROGRESS`, `SETS_LOGGED` (cancel), `NO_SETS_LOGGED` (finish), `ALREADY_RATED`, `RELATIONSHIP_NOT_ACTIVE`, `WORKOUT_STATUS_CONFLICT` (any other wrong status).

**Coach responses (read-only additions):**
- `WorkoutSetResponse` + `actualReps, actualWeightKg, actualRpe, completedAt` (null for library and template workouts).
- `ScheduledWorkoutResponse` and `PlanWorkoutResponse` + `startedAt, completedAt, clientNotes, perceivedExertion, rating, missed`.
- `CalendarEntry` and `PlanWorkoutSummary` + `missed, rating`.

## 5. Backend rules

### 5.1 `WorkoutExecutionService` (`workout/service/`)

Every action: load the workout with `SELECT … FOR UPDATE` by `id` and `client_id = caller` (else 404), check the relationship of the workout's coach and client is `ACTIVE` (else `RELATIONSHIP_NOT_ACTIVE`), then:

| From | Action | To | Checks / effects |
|---|---|---|---|
| `PLANNED` | start | `IN_PROGRESS` | `scheduled_date ≤ ClientToday` else `WORKOUT_NOT_STARTED_YET`; no other `IN_PROGRESS` workout of this client else `ANOTHER_WORKOUT_IN_PROGRESS`; `started_at = now` |
| `IN_PROGRESS` | cancel | `PLANNED` | no ticked set else `SETS_LOGGED`; `started_at = null` |
| `PLANNED` | skip | `SKIPPED` | same date check; `client_notes = reason` |
| `IN_PROGRESS` | set update | (same) | tick: actual values + `completed_at = now` (kept if already ticked); untick: all null |
| `IN_PROGRESS` | finish | `COMPLETED` | ≥ 1 ticked set else `NO_SETS_LOGGED`; `completed_at = now`, `perceived_exertion`, `client_notes = comment`; `rating` → `feedback` row |
| `COMPLETED` | feedback | (same) | no feedback yet else `ALREADY_RATED` |

One `IN_PROGRESS` per client counts only workouts of the client's current coach; an earlier coach's in-progress workout stays frozen (readable, in no list).

Any other status → `WORKOUT_STATUS_CONFLICT`. Order of checks: ownership (404), relationship (`RELATIONSHIP_NOT_ACTIVE`), status, then the action's own checks. Pure transition rules live in a small helper with unit tests.

### 5.2 Reads

- **Today:** in-progress workout (any date), workouts with `scheduled_date = today`, missed = `PLANNED` with `today − 14 ≤ scheduled_date < today`. Ordered by date, then `start_time` (nulls last), then `created_at`.
- **missed** is computed per response with `ClientToday` (client's timezone), for client and coach endpoints alike (coach lists: one lookup per distinct client).
- **Last time:** per exercise in the workout, the ticked sets of the client's most recent `COMPLETED` workout (other than this one) containing that `exercise_id`, ordered by `completed_at` desc; one query for all exercises of the workout.
- Client reads work for any relationship status (W9); only `ENDED`/`PAUSED` block actions.

### 5.3 Coach side: only `PLANNED` changes

- `ScheduledWorkoutService` update / re-time / move / delete: the `WORKOUT_COMPLETED` check becomes **"not `PLANNED`" → 409 `WORKOUT_NOT_PLANNED`** (the code plan workouts already use). `WORKOUT_COMPLETED` is removed from the contract.
- Plan grid operations, End plan, Change start and Delete plan already act only on `PLANNED` workouts or refuse when something isn't `PLANNED`; they now also see `IN_PROGRESS` / `SKIPPED` as history (End plan leaves an `IN_PROGRESS` workout untouched).
- Client account deletion (slice 4) will delete `feedback` with the client (cascade).

## 6. Frontend

### 6.1 Client (`app/lib/features/client/`)

- **`ClientShell`** (`ShellRoute`, like `CoachShell`): Home · Workouts · Profile; `NavigationBar` below the coach shell's breakpoint, `NavigationRail` above. Routes `/home`, `/workouts`, `/workouts/:id`, `/profile`; the router guard sends clients into the shell. Admins keep the placeholder `HomePage`. The email-confirmation banner moves into the shell.
- **Home:** in-progress card (name, "3/12 sets", **Continue**); Today cards (name, time, plan name, exercise count, status; **Start** or **View**); Missed cards (**Do it now**, **Skip**); empty state; banner when `canAct` is false (relationship not active) and no actions.
- **Workouts:** tabs Upcoming / History (paged); history items show status, date, effort, stars.
- **Workout page** by status:
  - `PLANNED`: read-only preview; **Start** + **Skip** when allowed (not future, `canAct`).
  - `IN_PROGRESS`: one card per exercise (superset label when grouped): name, coach notes, "Rest 90 s", "Last time: 60 kg × 8, 8, 7"; set rows with type badge, reps / kg / RPE fields pre-filled from planned values, tick checkbox. A tick saves immediately; a failed save reverts with an error. Editing a ticked set saves on field blur. Top bar progress "5/12"; bottom **Finish**; overflow **Cancel workout** while nothing is ticked.
  - Finish dialog: effort chips 1–10, stars 1–5, comment, all optional. With no ticked set it explains and offers **Skip**.
  - `COMPLETED` / `SKIPPED`: results view (planned vs actual per set, unticked = "not done", effort, note or skip reason, stars); **Rate** if no rating.
  - Skip dialog: optional reason.
- **State:** Riverpod providers per list and per workout, invalidated after each action (plan page pattern). Repository over the generated client.
- **Results view widget** is shared with the coach side.

### 6.2 Coach

- `booking_tile.dart`, `plan_workout_card.dart`: **missed** style (muted, warning outline, "Missed" label) and stars on completed workouts.
- `BookingLock`: `completed` and `notPlanned` merge into one lock with per-status banners (completed / skipped / in progress). Edit, move, time and delete are hidden for every non-`PLANNED` booking or plan workout.
- Opening a non-`PLANNED` workout shows the shared **results view** instead of the locked editor (in progress = sets logged so far, refreshed on open).
- Booking save / delete handle `WORKOUT_NOT_PLANNED` ("The client already started this workout") instead of `WORKOUT_COMPLETED`.

**Strings:** all new strings in `app_en.arb` and `app_ro.arb`. API client regenerated after the contract change.

## 7. Testing

**Backend** (Testcontainers, `MutableClock`), in `workout/`:
- `ClientWorkoutListTest`: today / in progress / missed (14-day window, client timezone near midnight), upcoming and history paging and order; only own workouts (another client's id 404); coach and admin 403 on `/me/workouts`; reads work for `PAUSED` / `ENDED`.
- `ClientWorkoutLifecycleTest`: every transition in 5.1 and every 409 code (future date, second in-progress, cancel with ticked sets, finish with none, wrong status, `PAUSED`, `ENDED`).
- `ClientWorkoutLoggingTest`: tick / untick / edit; validation ranges; set of another workout 404; logging outside `IN_PROGRESS` 409.
- `ClientWorkoutFeedbackTest`: rating on finish, rating later, `ALREADY_RATED`, not on skipped or in-progress workouts.
- Immutability (7.1): after completion or skip, every client action and every coach edit / move / re-time / delete on bookings and plan workouts → 409; End plan leaves an `IN_PROGRESS` workout untouched; Change start / Delete plan refuse with an `IN_PROGRESS` or `SKIPPED` workout.
- `LastTimeTest`: latest completed workout with that exercise; ignores unticked sets, other clients, skipped workouts and the current workout.
- Coach visibility: calendar, booking and plan workout responses carry actual values, note, effort, rating and `missed`.
- `SchemaConstraintsTest` for the V12 CHECKs; `OpenApiContractCoverageTest` stays green.
- Unit tests: transition rules helper and the `missed` calculation.

**App** (flutter_test):
- Shell: bottom bar narrow, rail wide; client routes guarded by role; admin keeps the placeholder home.
- Home: in-progress card, today, missed actions, non-active banner, empty state.
- Logging: tick saves and reverts on failure, "Last time" shown, Finish dialog with and without stars, no-sets → Skip hint, Cancel only with nothing ticked.
- Summary + Rate; Upcoming / History tabs.
- Coach: missed style, stars on tiles and cards, results view for completed / skipped / in progress, `WORKOUT_NOT_PLANNED` message.

## 8. Delivery order

1. Contract (`openapi.yaml`), V12, entities, `Feedback`, schema tests.
2. Coach-side lock: only `PLANNED` changes (`WORKOUT_NOT_PLANNED` for bookings), with tests.
3. `WorkoutExecutionService`: start / cancel / skip / set update / finish / feedback.
4. Client reads: today, upcoming, history, detail with Last time and `missed`.
5. Coach responses: execution fields, rating, `missed`.
6. App: regenerate client, repository, `ClientShell` and routing.
7. App: Home and Workouts lists.
8. App: workout page (preview, logging, finish / skip / cancel dialogs, summary, rate).
9. App: coach missed style, stars, results view, lock banners.
10. Browser check by the user, then verification notes.

Docs (this spec, domain model v0.15 with #40) are committed before Task 1.

## 9. Out of scope

- Adding or swapping sets / exercises on the client side; rest timer; offline logging.
- Client view of the plan grid.
- Notifications to the coach (slice 8), progress stats and charts.
- Feedback comments separate from `client_notes`; editing or deleting a rating.
- Exercise videos and the design references in `docs/design/` (media slice).
