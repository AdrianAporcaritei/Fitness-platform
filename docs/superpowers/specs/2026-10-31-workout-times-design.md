# Workouts 3b-cal-2 – Workout Times: Design

**Date:** 2026-10-31
**Status:** design approved section by section; written spec awaiting review
**Scope:** sub-slice **3b-cal-2** of slice 3 (Workouts, `docs/domain-model.md` §11), after 3b-cal. A booking gets an optional start time and duration; the calendar's week view becomes an hour grid. Backend + Flutter.
**Branch:** `feature/workout-times` (from `master` 9473d15)

---

## 1. Goal and success criteria

The coach wants an hour schedule, not only days. A booking can have a start time (the client's wall-clock time) and a duration; untimed bookings stay "any time" that day. Sessions with the coach (appointments, slice 8) are not part of this slice but will reuse the hour grid.

Done when:
1. A coach can book with or without a time (start + duration) from the Book dialog, and set, change or clear the time of a booking in the editor.
2. The week view is an hour grid: duration-sized blocks at the right hour, overlapping bookings side by side, an "Any time" strip per day; one day at a time below 700 px.
3. Tapping an empty hour slot opens Book with that day and hour; the "Any time" cell opens Book with the day and no time.
4. Month chips show the start time.
5. COMPLETED bookings and PAUSED clients' bookings stay read-only, time included.
6. All new strings exist in English and Romanian.
7. Backend tests (`./mvnw test`) and Flutter tests (`flutter test`) pass; `flutter analyze` is clean.
8. The user checks the running app and approves it.

## 2. Decisions

| # | Decision |
|---|---|
| T1 | The time is for the client's workout (a planned training time). Coach sessions stay in the appointments slice (8), on the same grid later. |
| T2 | Optional start time **and** duration (both or neither); default duration 60 min. |
| T3 | The time is the **client's wall-clock time**, stored as `time` without a timezone, like `scheduled_date`. CLAUDE.md's `timestamptz` rule covers moments when something happens (domain decision #37). |
| T4 | Week view = **hour grid**; month view keeps chips with the time. |
| T5 | Time is set through **forms only** (Book dialog, editor header) and by tapping an empty slot; no drag and drop. |
| T6 | Storage: two nullable columns on `workout` (approach 1). |
| T7 | Duration 5–600 min; a booking must end by 24:00 (no crossing midnight); overlaps are allowed (no clash check). |

## 3. Data model

### 3.1 Migration `V9__workout_time.sql`

```sql
ALTER TABLE workout
    ADD COLUMN start_time       time,
    ADD COLUMN duration_minutes smallint,
    ADD CONSTRAINT ck_workout_time CHECK ((start_time IS NULL) = (duration_minutes IS NULL)),
    ADD CONSTRAINT ck_workout_time_booking CHECK (start_time IS NULL OR client_id IS NOT NULL),
    ADD CONSTRAINT ck_workout_duration CHECK (duration_minutes IS NULL OR duration_minutes BETWEEN 5 AND 600);
```

Existing rows keep both null ("any time"). The end-by-24:00 rule is checked in the service.

### 3.2 Rules (service layer)

- `startTime` and `durationMinutes` are sent together or not at all; only one → 400 `VALIDATION_FAILED`, the missing field `REQUIRED`.
- `startTime` is `HH:mm`, `00:00`–`23:59` (exactly two digits each); otherwise field `startTime` `INVALID`.
- `durationMinutes` outside 5–600 → field `durationMinutes` `OUT_OF_RANGE`; start + duration after 24:00 → the same field and code. Ending exactly at 24:00 is allowed.
- Booking keeps the time it is given; PUT replaces it (sending neither clears it).
- A COMPLETED booking cannot be changed at all, time included (409 `WORKOUT_COMPLETED`); PAUSED clients' bookings stay read-only (404 on write). Unchanged from 3b-cal.

### 3.3 Domain model changes (v0.12, decision #37)

`workout.start_time`, `workout.duration_minutes`; decision #37; §11 lists 3b-cal-2. Committed with this spec.

## 4. API

Changed in `docs/api/openapi.yaml` before implementation:

- `CalendarEntry`, `ScheduledWorkout`: add `startTime` (`type: [string, 'null']`, pattern `^([01]\d|2[0-3]):[0-5]\d$`) and `durationMinutes` (`type: [integer, 'null']`, 5–600).
- `BookWorkoutRequest`, `ScheduledWorkoutRequest`: the same two optional fields.
- `ScheduledWorkout`: add `clientTimezone` (the client's `app_user.timezone`, IANA id, required) so the editor can say whose clock the time is on.
- `startTime` is a plain string (not `format: time`) so the generated Dart client keeps it as `String` with no seconds or zone.
- Calendar sort within a day: untimed first, then by `startTime`, then client last name, first name, workout name, id.

## 5. Backend

In the `workout` package: entity fields (`LocalTime startTime`, `Integer durationMinutes`), DTO fields (`startTime` serialized as `HH:mm`), one shared validation (`BookingTimeValidator` or a method on the booking service) used by book and update, the calendar query selecting and ordering by `start_time NULLS FIRST`.

## 6. Frontend

**Hour grid (week view, ≥ 700 px).** A time column (00–23, 24-hour labels in both languages) and seven day columns Monday–Sunday with weekday/day headers, today highlighted, a current-time line on today. Hour rows 48 px (24 h ≈ 1150 px), vertical scroll, initially scrolled to 06:00 or the week's earliest timed booking if earlier. An "Any time" strip above the scroll area with one cell per day (chips).

**Blocks.** Top and height from start and duration (minimum 24 px). Content: "18:00–19:00", workout name, client first name; short blocks show time and workout only. Status badge when not PLANNED; "Paused" label. Overlaps: overlapping blocks of one day are grouped and each gets the first free lane; the group shares the column width equally. Back-to-back blocks (end == next start) do not overlap.

**Narrow (< 700 px).** One day at a time: day header with `‹ ›` (one day per step), that day's "Any time" chips, the hour grid for that day. The URL `date` is the shown day.

**Taps.** Block → booking editor. Empty slot → Book dialog preset with day and that hour (60 min). "Any time" cell → Book dialog preset with the day, no time.

**Month view.** Chips show "18:00 Maria · Legs"; untimed first (server order).

**Book dialog.** After the date: "Set a time" switch (off by default; on when opened from a slot); when on, start time (`showTimePicker`, 24-hour) and duration dropdown (30 / 45 / 60 / 75 / 90 / 120, default 60). Inline error "Ends after midnight"; server field errors on the same fields. Snackbar with the time when set: "Booked Legs for Maria Popescu on Tue, Nov 4 at 18:00".

**Editor (booking mode).** Header "Maria Popescu · Tue, Nov 4, 2026 · 18:00–19:00" or "· Any time"; tapping the time opens a sheet with the same switch/time/duration controls; a time change counts as unsaved and is saved with Save; read-only bookings show the time but cannot change it. When the client's timezone differs from the signed-in coach's, the time is followed by a small note "client time (Europe/London)".

**Code.** `calendar_week_view.dart` is replaced by `calendar_hour_grid.dart`; pure layout maths (block top/height, lane assignment) in `calendar_layout.dart`; `HH:mm` parse/format helpers next to the date helpers.

**Strings (en + ro).** Time, Set a time, Duration, Any time, "{minutes} min", Ends after midnight, "at {time}", duration labels.

## 7. Testing

**Backend:** book and save with and without time; one field only → 400 `REQUIRED`; `25:00`, `9:5` → 400 `INVALID`; duration 4 and 601 → 400; 23:30 + 60 → 400; 23:00 + 60 → ok; clearing the time on PUT; calendar returns times and the new sort order; COMPLETED booking time change → 409; schema CHECKs (one without the other; time on a library workout).

**Flutter unit:** lane layout (none, two, three-way, back-to-back), block top/height incl. minimum, `HH:mm` parse/format.

**Flutter widget:** blocks at the right hour and day; "Any time" strip; overlapping blocks side by side; empty-slot tap presets the dialog; narrow one-day layout with day arrows; dialog time switch and POST/PUT bodies; editor time change marks unsaved; read-only shows time without controls; month chips show the time.

## 8. Delivery order

1. Spec, domain model v0.12, CLAUDE.md rules (this commit).
2. Contract + regenerated client.
3. Migration + backend validation, book/update/calendar changes + tests.
4. Grid layout maths + time helpers (unit tests).
5. Hour grid replacing the week view; month chips.
6. Book dialog and editor time controls.
7. Verification notes; merge after the user approves.

## 9. Out of scope

- Appointments / coach sessions, availability, clash checks (slice 8).
- Drag and drop (move or resize blocks).
- Recurring bookings.
- Bookings crossing midnight.
- Showing times converted to the coach's timezone (only the "client time" note in the editor).
