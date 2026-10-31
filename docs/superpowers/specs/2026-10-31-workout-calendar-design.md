# Workouts 3b-cal – Workout Calendar: Design

**Date:** 2026-10-31
**Status:** design approved section by section; written spec awaiting review
**Scope:** new sub-slice **3b-cal** of slice 3 (Workouts, `docs/domain-model.md` §11), between 3b-1 and 3b-2. A **Calendar** tab in the Workouts section where the coach books a library workout for a client on a day, sees all bookings in week and month views, and opens, edits, moves or deletes a booking. Backend + Flutter.
**Branch:** `feature/workout-calendar` (from `feature/workout-builder`; rebased on `master` after 3b-1 merges)

---

## 1. Goal and success criteria

The coach wants to put workouts on days for their clients and see the schedule. A booking is the client's own **copy** of a library workout (business rule: templates are deep-copied per client, and a completed workout can never change). Plans (3b-2 / 3b-3) come later and add many dated workouts at once to the same calendar.

Done when:
1. The Workouts section has a third tab, **Calendar**, after Workouts and Exercises.
2. The calendar shows bookings for all the coach's current clients, in a **Week** view (default) and a **Month** view, with a client filter. View, date and filter live in the URL.
3. A coach can book a library workout for an ACTIVE client on a day. The booking is a deep copy; editing either side never changes the other.
4. A coach can open a booking in the existing workout editor, edit it, move it to another day and delete it. PAUSED clients' bookings are read-only; COMPLETED bookings are read-only.
5. Nobody else sees a booking: another coach and a coach whose relationship ended get 404; CLIENT and ADMIN get 403.
6. All UI strings exist in English and Romanian.
7. Backend tests (`./mvnw test`) and Flutter tests (`flutter test`) pass; `flutter analyze` is clean.
8. The user checks the running app (book, week/month, filter, edit, move, delete, reload, RO, 390 px) and approves it.

## 2. Decisions

| # | Decision |
|---|---|
| C1 | A booking is for **one specific client** (not a coach-only planner). |
| C2 | **Direct booking first** (this slice), plans later (3b-2 / 3b-3) on the same calendar. |
| C3 | The calendar shows **all clients** together, with an optional client filter. |
| C4 | **Week and Month** views with a switch; week is the default. Weeks start on Monday in both languages. |
| C5 | **Day only**, no time of day. Timed sessions with the coach are appointments (slice 8). |
| C6 | The coach can **open, edit, move (date picker) and delete** a booking. No drag and drop. |
| C7 | **Coach-side only.** The client sees and logs their workouts in 3c. |
| C8 | Storage in the existing `workout` table: a booking is a `workout` with `client_id` and `scheduled_date`. Booking deep-copies the library workout (same copy as Duplicate); there is no link back to the source. |
| C9 | The calendar **reads dates from workouts**. `calendar_event` loses its `WORKOUT` type; it keeps appointments, blocked time and reminders (slice 8). |
| C10 | Access follows decision #31 via `ClientAccessPolicy`: ACTIVE = read and write; PAUSED = read-only (shown with a "Paused" label, not offered for new bookings; a write returns 404 `CLIENT_NOT_FOUND`, as `requireWriteAccess` already does); ENDED = not visible (404). Bookings of PAUSED and ENDED clients are kept. |
| C11 | No new dependency: the week and month grids are our own widgets. |

## 3. Data model

### 3.1 Migration `V8__scheduled_workout.sql`

Changes to **`workout`**:

| Column | Type | Notes |
|---|---|---|
| client_id | uuid null FK → app_user `ON DELETE CASCADE` | set = booking for that client |
| scheduled_date | date null | the booked day |
| status | varchar(20) not null default `'PLANNED'` | CHECK `PLANNED`, `IN_PROGRESS`, `COMPLETED`, `SKIPPED` |

Constraints and index:
- `ck_workout_booking CHECK ((client_id IS NULL) = (scheduled_date IS NULL))`: a booking always has both.
- `ix_workout_coach_scheduled ON workout (coach_id, scheduled_date) WHERE client_id IS NOT NULL` for the calendar query.
- `ix_workout_client ON workout (client_id) WHERE client_id IS NOT NULL` for the cascade on client deletion.

`coach_id` stays required: on a library workout it is the owner, on a booking the coach who booked it. Library workouts keep `status = PLANNED` and ignore it. `IN_PROGRESS`, `SKIPPED` and `COMPLETED` are only set by 3c; nothing in this slice changes `status`.

Deleting a client's account removes their bookings (with exercises and sets) through the cascade, as §8.2 requires. Deleting a coach still cascades all their workouts, bookings included; this stays tied to the open question §10 #2.

### 3.2 Rules (service layer)

- Three kinds of workout: **library** (no client, no plan), **booking** (client + date, no plan), **plan workout** (3b-2). The library endpoints only see `client_id IS NULL`; the booking endpoints only see `client_id IS NOT NULL`. A booking's id on a library endpoint (and the reverse) → 404.
- Book: the source must be the coach's own library workout, and the coach needs an **ACTIVE** relationship with the client (`ClientAccessPolicy` write check). The copy takes name, description, exercises (with rest, notes, supersets) and sets; `status = PLANNED`. Past dates are allowed (backfill).
- Read (calendar, get): the coach needs an ACTIVE or PAUSED relationship (`ClientAccessPolicy` read check).
- Write (put, delete): ACTIVE relationship (`ClientAccessPolicy` write check); PAUSED or ENDED → 404, the same as the client profile today. The UI knows a booking is read-only from `relationshipStatus` and never offers the write; `status = COMPLETED` → 409 `WORKOUT_COMPLETED`. The status check runs after the row lock, so it cannot race with completion in 3c.
- Content validation is the 3b-1 `WorkoutContentValidator` (1–30 exercises, 1–20 sets, superset rules, allowed exercises). A soft-deleted own exercise copied from the library is accepted the same way Duplicate accepts it.
- Calendar range: `from` and `to` inclusive, `from <= to`, at most **42 days**; otherwise 400 `VALIDATION_FAILED`.

### 3.3 Domain model changes (`docs/domain-model.md` v0.11, decision #36)

- `workout`: `client_id` added (null = not a booking); `scheduled_date` and `status` created now (3b-cal) instead of in 3b-3; CHECK client/date set together.
- The #35 note becomes three kinds: library / booking / plan workout.
- `calendar_event.type` loses `WORKOUT`; note that the calendar shows workouts from `workout.scheduled_date`.
- §9 decision #36 (the workout calendar).
- §11: 3b-cal between 3b-1 and 3b-2; 3b-3 notes that assigned plan workouts appear on the same calendar.

## 4. API

Defined in `docs/api/openapi.yaml` before implementation. All under the COACH role.

| Method and path | Purpose | Responses |
|---|---|---|
| `GET /coach/calendar?from=&to=&clientId=` | Bookings in a date range (optionally one client) | 200 `CalendarEntry[]`; 400 range invalid |
| `POST /coach/scheduled-workouts` | Book: `{clientId, workoutId, date}` | 201 `ScheduledWorkout`; 404 client or workout not found / not accessible (PAUSED included) |
| `GET /coach/scheduled-workouts/{id}` | One booking with full content | 200 `ScheduledWorkout`; 404 |
| `PUT /coach/scheduled-workouts/{id}` | Whole-workout save, same body as the library PUT plus `scheduledDate` | 200 `ScheduledWorkout`; 400; 404 (PAUSED included); 409 `WORKOUT_COMPLETED` |
| `DELETE /coach/scheduled-workouts/{id}` | Remove the booking | 204; 404 (PAUSED included); 409 `WORKOUT_COMPLETED` |

- `CalendarEntry`: `id`, `date`, `workoutName`, `clientId`, `clientFirstName`, `clientLastName`, `status`, `relationshipStatus` (`ACTIVE` / `PAUSED`). Sorted by date, then client last name, first name, then workout name.
- `ScheduledWorkout`: the library workout detail fields (`id`, `name`, `description`, `exercises`, `createdAt`, `updatedAt`) plus `clientId`, `clientFirstName`, `clientLastName`, `scheduledDate`, `status`, `relationshipStatus`.
- A calendar entry with an unknown or other coach's `clientId` filter returns an empty list (no information leak).

## 5. Backend

In the `workout` feature package:
- `entity/Workout`: `clientId`, `scheduledDate`, `status` (enum `WorkoutStatus`).
- `repository/`: library queries add `client_id IS NULL`; a calendar query (JDBC, joins `app_user` for names and `coach_client` for ACTIVE/PAUSED status) and booking lookups by id + coach.
- `service/ScheduledWorkoutService`: book (deep copy shared with Duplicate, extracted into one copier), get, update (reuses the 3b-1 replace-content code), delete; access through `ClientAccessPolicy`.
- `service/CalendarService`: range validation and the calendar query.
- `controller/ScheduledWorkoutController`, `controller/CalendarController`: DTOs only.

## 6. Frontend

**Navigation.** `WorkoutsTabs` gets a third tab, **Calendar**, route `/coach/workouts/calendar`. Query parameters `view=week|month`, `date=YYYY-MM-DD`, `client=<id>`; invalid values fall back to week / today / all. A booking opens at `/coach/workouts/calendar/:id`, keeping the query parameters so Back returns to the same view.

**Toolbar.** `‹ Today ›` (step one week or month), the period label ("3–9 Nov 2026" / "November 2026", via `intl`), a **Week | Month** switch, a client filter (All clients + ACTIVE and PAUSED clients), **+ Book workout**.

**Week view.** Seven columns Monday–Sunday, today highlighted. Each day lists its bookings as cards: workout name, client name, a status badge when not `PLANNED`, a "Paused" label for paused clients. Below 700 px the days stack as a list; empty days collapse to one line.

**Month view.** A 6 × 7 grid Monday–Sunday; days outside the month greyed. Up to 3 chips per cell ("Maria · Legs"), then "+N more"; "+N more" or the day number switches to the week view on that day. Below 700 px: dots per day, and tapping a day shows its bookings below the grid.

**Data.** One `GET /coach/calendar` per visible range (the week, or the 6-week grid), a Riverpod provider keyed by range and client filter, invalidated after book, save or delete. Loading: skeleton cards. Error: message with retry. No current clients: message with a link to Clients. Empty range: grid stays, with a short hint.

**Book workout.** A dialog (full-screen sheet below 700 px): client (ACTIVE only, preset from the filter), date (preset from the tapped day, else today), workout (searchable list of library workouts by name, with exercise count; reuses the library list query). Empty library → message with a link to Create workout. Book → `POST`; on success the dialog closes, the calendar refreshes, a snackbar says "Booked Legs for Maria on Tue 4 Nov" with **Open**. Errors show inline; a 404 on the client reloads the client list.

**Editing a booking.** `WorkoutEditorPage` gets a booked mode, behind a small load / save / delete interface with library and booked implementations; draft model, sets table and exercise picker stay as they are. Booked mode adds a header strip "Maria Popescu · Tue 4 Nov 2026"; the date opens a date picker and is part of the draft (saved with Save, covered by the unsaved-changes guard). The menu is Save / Delete booking (no Duplicate). Read-only when `status = COMPLETED` ("Completed workouts can't be changed") or the relationship is PAUSED ("Paused client: read-only"): inputs disabled, Save and Delete hidden. A 409 on save shows the same message and reloads; a 404 (relationship paused or ended meanwhile) says the booking is no longer editable and returns to the calendar.

**Delete.** Confirmation "Remove Legs from Maria's calendar on Tue 4 Nov?", then back to the calendar with a snackbar. No undo.

**Strings.** All new keys in `app_en.arb` and `app_ro.arb`; dates and month names via `intl` in the current locale.

## 7. Testing

**Backend (Testcontainers, `workout/`):**
- Book deep-copies exercises and sets; editing the copy leaves the library workout unchanged and the reverse; new booking is `PLANNED` with the chosen date.
- Authorization: another coach's workout or client → 404; ENDED → 404 on every endpoint and absent from the calendar; PAUSED → visible on the calendar and GET, 404 on book, put and delete; CLIENT and ADMIN → 403.
- Calendar: inclusive range, more than 42 days or `from > to` → 400, client filter, sort order; library workouts never on the calendar; bookings never in the library list or on `/coach/workouts/{id}`.
- Immutability: PUT and DELETE on a `COMPLETED` booking → 409, data unchanged (status set directly in SQL).
- Move: PUT with a new `scheduledDate` moves the booking.
- Schema: the CHECK rejects a client without a date and a date without a client.
- Account deletion: deleting the client removes their bookings with exercises and sets.

**Flutter:**
- Unit: week start on Monday, the 6-week month grid, year boundaries, DST changes (date-only); URL state parse/write with invalid values falling back.
- Widget: bookings in the right days in both views, "+N more", client filter, book dialog presets / validation / refresh, editor booked mode (header strip, date change marks unsaved), read-only for COMPLETED and PAUSED, delete confirmation.
- ro and en keys present for every new string.

## 8. Delivery order

Commits on `feature/workout-calendar`:
1. Spec and `docs/domain-model.md` v0.11 (§3.3).
2. `docs/api/openapi.yaml` and the regenerated Flutter API client.
3. `V8__scheduled_workout.sql`, entity changes, schema tests; library queries limited to `client_id IS NULL`.
4. Booking endpoints (service, controller, tests).
5. Calendar endpoint (service, controller, tests).
6. Flutter data layer, routes, Calendar tab.
7. Week and month views.
8. Book workout dialog.
9. Editor booked mode.
10. Verification notes; merge after the user approves.

3b-1 (`feature/workout-builder`) is merged to `master` first; this branch is then rebased on `master`.

## 9. Out of scope

- The client's view of their workouts, logging, completing, skipping, feedback (3c).
- Plans and bulk scheduling (3b-2 / 3b-3).
- Time of day, duration, recurrence, appointments, blocked time (slice 8).
- Drag and drop between days.
- Booking several clients or several days at once.
- Version check for concurrent edits (as in 3b-1, last save wins).
