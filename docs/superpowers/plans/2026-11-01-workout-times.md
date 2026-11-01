# Workout Times (3b-cal-2) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Bookings get an optional start time and duration, and the calendar's week view becomes an hour grid.

**Architecture:** Two nullable columns on `workout` (V9), validated in one backend helper used by book and update; the calendar query returns and orders by them. In the app, pure time/layout maths (`calendar_layout.dart`) feed a new `CalendarHourGrid` that replaces `CalendarWeekView`; the Book dialog and the booking editor header gain time controls.

**Tech Stack:** Java 21, Spring Boot 4.1.1, JDBC, Flyway, Testcontainers; Flutter, Riverpod, go_router, intl, generated client (swagger_parser + freezed).

**Spec:** `docs/superpowers/specs/2026-10-31-workout-times-design.md` (decisions T1–T7). Domain model v0.12, decision #37.

## Global Constraints

- Branch `feature/workout-times` (from `master` 9473d15). Next migration is `V9__workout_time.sql`.
- `docs/api/openapi.yaml` changes before the code; regenerate with `cd app && dart run swagger_parser && dart run build_runner build -d`. Never hand-edit `app/lib/core/api/generated/` or `app/lib/core/l10n/app_localizations*.dart` (`flutter gen-l10n`).
- Time on the wire: `startTime` is a string `HH:mm` (`^([01]\d|2[0-3]):[0-5]\d$`), `durationMinutes` an integer 5–600; both or neither. Stored as `time` / `smallint`, no timezone (client wall-clock time).
- A booking ends by 24:00: `start + duration <= 1440` minutes. Ending exactly at 24:00 is allowed; displayed as "24:00".
- Validation errors: 400 `VALIDATION_FAILED` with field codes — missing partner field `REQUIRED`, bad format `startTime` `INVALID`, duration out of 5–600 or past midnight `durationMinutes` `OUT_OF_RANGE`.
- COMPLETED bookings stay immutable (409 `WORKOUT_COMPLETED`), PAUSED clients read-only (404 on write) — unchanged.
- Calendar order within a day: untimed first, then `start_time`, then client last name, first name, workout name, id.
- Hour grid: 48 px per hour, minimum block height 24 px, initial scroll to 06:00 or the earliest timed booking of the shown days if earlier; wide/narrow breakpoint 700 px; weeks start Monday; 24-hour labels in both languages.
- Duration choices in the app: 30, 45, 60, 75, 90, 120; default 60.
- Every new UI string in `app_en.arb` and `app_ro.arb`. No new dependencies.
- Backend tests `cd backend && ./mvnw test`; app `cd app && flutter analyze` (clean) and `flutter test`.

## Review Focus

1. **Booking ending exactly at midnight.** 23:00 + 60 must be accepted and shown "23:00–24:00"; 23:30 + 60 rejected. Pinned by `endsExactlyAtMidnight` (Task 2) and `timeRange` unit test (Task 3).
2. **Clearing a time.** A PUT without both fields on a timed booking makes it "any time" again (and the editor's "Set a time" switch off sends neither). Pinned by `putWithoutTimeClearsIt` (Task 2) and the editor test (Task 6).
3. **Back-to-back bookings.** 18:00–19:00 and 19:00–20:00 must not be split into lanes. Pinned by `assignLanes` test (Task 3).
4. **Week with only untimed or only late bookings.** Initial scroll must be 06:00 when nothing is timed, and the earliest start when it is before 06:00 (e.g. 05:30). Pinned in Task 3 (`initialScrollMinute`) and Task 4 (widget).
5. **Old bookings (no time) after the migration.** They must keep working everywhere (calendar, editor, save without time). Covered by existing 3b-cal tests staying green plus `untimedBookingStaysUntimed` (Task 2).

---

### Task 1: API contract and generated client

**Files:**
- Modify: `docs/api/openapi.yaml` (schemas `CalendarEntry`, `ScheduledWorkout`, `BookWorkoutRequest`, `ScheduledWorkoutRequest`; descriptions of `/coach/calendar`, `/coach/scheduled-workouts` POST/PUT)
- Regenerate: `app/lib/core/api/generated/`

**Interfaces:**
- Produces:
  - `CalendarEntry`, `ScheduledWorkout`: `startTime` (`type: [string, 'null']`, the `HH:mm` pattern), `durationMinutes` (`type: [integer, 'null']`, minimum 5, maximum 600) — both listed in `required` (always present, may be null).
  - `ScheduledWorkout`: `clientTimezone` (string, required; IANA id from the client's account).
  - `BookWorkoutRequest`, `ScheduledWorkoutRequest`: optional `startTime` (string, pattern) and `durationMinutes` (integer 5–600), not required.
  - Descriptions: both-or-neither, ends by 24:00, the field codes from Global Constraints, the calendar sort order.
  - Generated Dart: `String? startTime`, `int? durationMinutes` on all four; `String clientTimezone` on `ScheduledWorkout`.

- [ ] **Step 1:** Edit `openapi.yaml` as above (plain string, no `format: time`).
- [ ] **Step 2:** Regenerate; check the generated types are `String?` / `int?` / `String`.
- [ ] **Step 3:** `cd app && flutter analyze` → clean; `flutter test` → all pass (existing fixtures may need `startTime: null, durationMinutes: null, clientTimezone: 'Europe/Bucharest'` added to `calendarEntryJson` / `scheduledWorkoutJson` in `test/support/fixtures.dart` — add them with those defaults as named parameters).
- [ ] **Step 4: Commit** `docs(api): workout start time and duration` and `chore(app): regenerate API client for workout times`.

---

### Task 2: Backend times

**Files:**
- Create: `backend/src/main/resources/db/migration/V9__workout_time.sql` (SQL as in spec §3.1)
- Create: `backend/src/main/java/com/anafitlab/backend/workout/util/BookingTimes.java`
- Modify: `workout/entity/Workout.java`, `workout/dto/BookWorkoutRequest.java`, `ScheduledWorkoutRequest.java`, `ScheduledWorkoutResponse.java`, `CalendarEntry.java`, `workout/service/ScheduledWorkoutService.java`, `workout/repository/CalendarQuery.java`
- Test: `backend/src/test/java/com/anafitlab/backend/workout/BookingTimesTest.java` (unit), `ScheduledWorkoutTest.java`, `CalendarTest.java`, `backend/src/test/java/com/anafitlab/backend/SchemaConstraintsTest.java`

**Interfaces:**
- Consumes: Task 1 contract.
- Produces:
  - `Workout`: `LocalTime getStartTime()/setStartTime`, `Integer getDurationMinutes()/setDurationMinutes`.
  - `record BookingTime(LocalTime start, int durationMinutes)` (nested in `BookingTimes` or its own file in `util/`).
  - `static Optional<BookingTime> BookingTimes.parse(String startTime, Integer durationMinutes)` — empty when both null; otherwise validates and throws `FieldValidationException` with every violation (rules in Global Constraints; `startTime` must match the pattern exactly, e.g. `9:5` and `25:00` → `INVALID`). The midnight check runs only when both values are individually valid.
  - `static String BookingTimes.format(LocalTime t)` → `HH:mm`.
  - DTO fields: `BookWorkoutRequest(..., String startTime, Integer durationMinutes)`, `ScheduledWorkoutRequest(..., String startTime, Integer durationMinutes)`, `ScheduledWorkoutResponse(..., String startTime, Integer durationMinutes, String clientTimezone)`, `CalendarEntry(..., String startTime, Integer durationMinutes)` — positions after the existing fields.
  - Service: `book` and `update` call `BookingTimes.parse` before any lookup (400 before 404, like content validation) and set both columns (`update` sets both to null when absent). `toResponse` fills `clientTimezone` from `AppUser.getTimezone()`.
  - `CalendarQuery` selects `start_time`, `duration_minutes`; `ORDER BY w.scheduled_date, w.start_time NULLS FIRST, lower(u.last_name), lower(u.first_name), lower(w.name), w.id`.

- [ ] **Step 1: Write failing tests**
  - `BookingTimesTest`: both null → empty; `("18:00", 60)` → 18:00/60; `("18:00", null)` → `durationMinutes` `REQUIRED`; `(null, 60)` → `startTime` `REQUIRED`; `"25:00"`, `"9:5"`, `"18:00:00"`, `"ab:cd"` → `startTime` `INVALID`; duration 4 and 601 → `durationMinutes` `OUT_OF_RANGE`; `("23:30", 60)` → `durationMinutes` `OUT_OF_RANGE`; `("23:00", 60)` ok (`endsExactlyAtMidnight`); `("00:00", 5)` ok; `format(LocalTime.of(7,5))` = `"07:05"`.
  - `ScheduledWorkoutTest`: `bookWithTime` → 201 with `startTime "18:00"`, `durationMinutes 60`, `clientTimezone` = the client's timezone; `bookWithHalfATime` → 400 field `durationMinutes` `REQUIRED`; `putChangesTime` → 200 with new time; `putWithoutTimeClearsIt` → both null afterwards; `untimedBookingStaysUntimed` (book without time, GET → both null, PUT without time → still null); `completedTimeIsImmutable` (COMPLETED via SQL, PUT with a new time → 409, time unchanged); `putPastMidnight` → 400.
  - `CalendarTest`: `timesAndOrder` — one day with an untimed booking, one at 09:00 and one at 07:30 (different clients) → order untimed, 07:30, 09:00, entries carry `startTime`/`durationMinutes`.
  - `SchemaConstraintsTest.workoutTimeRules`: `start_time` without `duration_minutes` → `ck_workout_time`; a time on a library workout (no client) → `ck_workout_time_booking`; duration 601 → `ck_workout_duration`.
- [ ] **Step 2:** `./mvnw test -Dtest='BookingTimesTest,ScheduledWorkoutTest,CalendarTest,SchemaConstraintsTest'` → new tests fail.
- [ ] **Step 3:** Implement migration, entity, `BookingTimes`, DTOs, service, query.
- [ ] **Step 4:** `./mvnw test` → all pass (402 + new).
- [ ] **Step 5: Commit** `feat(backend): optional start time and duration on bookings`

---

### Task 3: Time helpers and grid layout maths

**Files:**
- Create: `app/lib/features/coach/workouts/calendar/calendar_layout.dart`
- Test: `app/test/features/coach/workouts/calendar_layout_test.dart`

**Interfaces:**
- Produces (pure Dart, no Flutter widgets):
  - `const hourHeight = 48.0;` `const minBlockHeight = 24.0;` `const defaultDurationMinutes = 60;` `const durationChoices = [30, 45, 60, 75, 90, 120];`
  - `int? parseHhMm(String? s)` → minutes since midnight, null for null/invalid (same pattern as the API).
  - `String formatHhMm(int minute)` → `"HH:mm"`; `1440` → `"24:00"`.
  - `String timeRange(int start, int duration)` → `"18:00–19:00"` (en dash), `timeRange(1380, 60)` → `"23:00–24:00"`.
  - `bool endsByMidnight(int start, int duration)` → `start + duration <= 1440`.
  - `({double top, double height}) blockBox(int start, int duration)` → `top = start / 60 * hourHeight`, `height = max(duration / 60 * hourHeight, minBlockHeight)`.
  - `typedef LaneSlot = ({int lane, int laneCount});` `List<LaneSlot> assignLanes(List<({int start, int end})> blocks)` — result in input order; blocks overlap when `a.start < b.end && b.start < a.end`; overlapping blocks form clusters (transitively); within a cluster, blocks sorted by start then end take the first lane whose last end ≤ their start; `laneCount` = lanes used in that cluster.
  - `int initialScrollMinute(Iterable<int> starts)` → `min(360, earliest)`; 360 when empty.

- [ ] **Step 1: Write failing tests:** `parseHhMm` (`"18:00"`→1080, `"9:5"`/`"24:00"`/null → null); `formatHhMm(0)`=`"00:00"`, `(1440)`=`"24:00"`; `timeRange(1080,60)`=`"18:00–19:00"`, `(1380,60)`=`"23:00–24:00"`; `endsByMidnight(1380,60)` true, `(1410,60)` false; `blockBox(1080,60)` = (864, 48), `blockBox(600,15)` height 24; `assignLanes`: empty → []; one → (0,1); two overlapping → (0,2),(1,2); back-to-back 18–19 / 19–20 → both (0,1); three-way A 9–11, B 10–12, C 11–13 → A(0,2) B(1,2) C(0,2); separate clusters keep their own laneCount; input order preserved when input is unsorted; `initialScrollMinute([])`=360, `([600])`=360, `([330, 600])`=330.
- [ ] **Step 2:** run → fails. **Step 3:** implement. **Step 4:** `flutter test test/features/coach/workouts/calendar_layout_test.dart` → pass; `flutter analyze` clean.
- [ ] **Step 5: Commit** `feat(app): calendar time helpers and lane layout`

---

### Task 4: Hour grid (week view) and month chips

**Files:**
- Create: `app/lib/features/coach/workouts/calendar/calendar_hour_grid.dart`
- Delete: `app/lib/features/coach/workouts/calendar/calendar_week_view.dart`
- Modify: `calendar_page.dart`, `calendar_month_view.dart` (only if needed for the chip), `booking_tile.dart`, `calendar_dates.dart` (only if `calendarWideBreakpoint` moves here), arb files
- Test: `app/test/features/coach/workouts/calendar_views_test.dart` (week tests rewritten for the grid), `calendar_page_test.dart` if affected

**Interfaces:**
- Consumes: Task 3 helpers; existing `groupByDay`, `weekDays`, `addDays`, `dateOnly`, `CalendarQuery`, `Routes.coachBooking`, `nowProvider`.
- Produces:
  - `CalendarHourGrid({required List<DateTime> days, required Map<DateTime, List<CalendarEntry>> byDay, required DateTime today, required DateTime now, required void Function(CalendarEntry) onOpen, required void Function(DateTime day, int? startMinute) onSlotTap})` — `days` is 7 (wide) or 1 (narrow).
  - Grid: time column with labels `00:00`…`23:00`; one column per day; header row (weekday + day number, today highlighted); "Any time" strip above the scroll area (one cell per day; untimed entries as compact `BookingTile`s; empty cell tappable → `onSlotTap(day, null)`); scrollable 24 × `hourHeight` body opened at `initialScrollMinute` of the shown days' timed entries; empty hour area tap → `onSlotTap(day, hour * 60)`; timed entries positioned with `blockBox` and `assignLanes` (width = column width / laneCount, left = lane × that); current-time line on today's column at `now`'s minute.
  - `BookingTile` gains a timed block layout: `timeRange`, workout name, client first name; when height < 44 px only time + workout name; status / Paused badges as before. Month compact chip text becomes `"18:00 Maria · Legs"` when timed (untimed unchanged).
  - `CalendarPage`: week view uses `CalendarHourGrid`. Wide (≥ 700 px): `days = weekDays(query.date)`. Narrow: `days = [query.date]`, with a day header row above the grid: `‹` / `›` buttons (tooltips `calendarPreviousDay` / `calendarNextDay`) that go to `CalendarQuery(view: week, date: addDays(query.date, ∓1), clientId: query.clientId)`, and the date label `DateFormat.MMMEd(locale)`. `onSlotTap` opens the Book dialog (Task 5 adds the time preset; until then pass only the day).
  - Strings: `calendarAnyTime` "Any time" / "Oricând"; `calendarPreviousDay` "Previous day" / "Ziua anterioară"; `calendarNextDay` "Next day" / "Ziua următoare".

- [ ] **Step 1: Write failing tests** (replace the old week-view tests; fixtures with times): at 1200 px, a booking 4 Nov 18:00/60 is inside the `day-2026-11-04` column and its top equals `18 * 48` relative to the grid body (find by key, compare `getTopLeft` against the column's), height 48; an untimed booking is in the "Any time" strip of its day; two overlapping bookings 4 Nov 18:00–19:00 and 18:30–19:30 have the same top area and half the column width each, side by side; 18:00–19:00 and 19:00–20:00 each have full width; initial scroll shows 06:00 at the top when bookings are later, and 05:30's block is visible when one starts at 05:30; tapping the empty 10:00 slot on 5 Nov calls the Book dialog with that day (dialog visible with the date preset); tapping a block navigates to the booking (URL keeps the query); at 390 px only one day column is shown, `›` changes the URL date to the next day, and the "Any time" chips of that day are shown; month chip shows `18:00 Maria · Legs`; RO shows "Oricând".
- [ ] **Step 2:** run → fails. **Step 3:** implement; remove `calendar_week_view.dart` and its uses. **Step 4:** `flutter test` → all pass; `flutter analyze` clean.
- [ ] **Step 5: Commit** `feat(app): week view as an hour grid`

---

### Task 5: Book dialog time

**Files:**
- Modify: `calendar/book_workout_dialog.dart`, `calendar/calendar_repository.dart`, `calendar/calendar_page.dart`, arb files
- Test: `app/test/features/coach/workouts/book_workout_dialog_test.dart`, `calendar_views_test.dart` (slot preset)

**Interfaces:**
- Consumes: Task 3 helpers; Task 4 `onSlotTap(day, startMinute)`.
- Produces:
  - `CalendarRepository.book({required String clientId, required String workoutId, required DateTime date, int? startMinute, int? durationMinutes})` → sends `startTime: formatHhMm(startMinute)` and `durationMinutes` only when both are set.
  - `showBookWorkoutDialog(BuildContext, {String? clientId, DateTime? date, int? startMinute})`; `BookWorkoutDialog({clientId, date, startMinute})`.
  - Dialog: after the date, a `SwitchListTile` "Set a time" (on when `startMinute != null`); when on, a start-time button (opens `showTimePicker` with `alwaysUse24HourFormat: true` via `MediaQuery`, initial = preset or 18:00) and a duration `DropdownButton<int>` over `durationChoices` (default `defaultDurationMinutes`), labels `bookDurationMinutes(n)`. Inline error `bookEndsAfterMidnight` and Book disabled when `!endsByMidnight`. Server field errors on `startTime` / `durationMinutes` shown under the time row.
  - Snackbar: `bookDoneAt` when timed ("Booked {workout} for {client} on {date} at {time}" / "{workout} programat pentru {client} pe {date} la {time}"), else the existing `bookDone`.
  - Page: `onSlotTap(day, minute)` → `showBookWorkoutDialog(context, clientId: query.clientId, date: day, startMinute: minute)`.
  - Strings: `bookSetTime` "Set a time" / "Setează ora"; `bookStartTime` "Start time" / "Ora de început"; `bookDuration` "Duration" / "Durată"; `bookDurationMinutes` "{minutes} min" / "{minutes} min"; `bookEndsAfterMidnight` "Ends after midnight." / "Se termină după miezul nopții."; `bookDoneAt` as above.

- [ ] **Step 1: Write failing tests:** opened from the 18:00 slot → switch on, "18:00" and "60 min" shown; POST body has `"startTime":"18:00","durationMinutes":60`; from the toolbar → switch off, POST body has neither key; choosing 23:30 + 60 shows the midnight error and disables Book; 23:00 + 60 is allowed; changing duration to 90 sends 90; a 400 with field `startTime` shows the message under the time row; snackbar text with "at 18:00".
- [ ] **Step 2:** run → fails. **Step 3:** implement. **Step 4:** `flutter test` → all pass; analyze clean.
- [ ] **Step 5: Commit** `feat(app): book a workout at a time`

---

### Task 6: Editor time and client-time note

**Files:**
- Modify: `calendar/booking_header.dart`, `library/workout_editor_page.dart` (booking section only), arb files
- Test: `app/test/features/coach/workouts/booking_editor_test.dart`

**Interfaces:**
- Consumes: Task 3 helpers; generated `ScheduledWorkout.startTime/durationMinutes/clientTimezone`; `ScheduledWorkoutRequest(startTime:, durationMinutes:)`; signed-in user via `authControllerProvider` (`SignedIn.user.timezone`).
- Produces:
  - `typedef BookingTimeValue = ({int start, int duration});`
  - `BookingHeader({required String clientName, required DateTime date, required BookingTimeValue? time, required bool editable, required ValueChanged<DateTime> onDateChanged, required ValueChanged<BookingTimeValue?> onTimeChanged, String? clientTimezoneNote})` — text "Maria Popescu · Tue, Nov 4, 2026 · 18:00–19:00" or "· Any time"; the time part is a button when `editable` that opens `showBookingTimeSheet`; `clientTimezoneNote` shown after the time as "client time ({zone})".
  - `Future<BookingTimeValue?> showBookingTimeSheet(BuildContext, {BookingTimeValue? initial})` — bottom sheet with the same switch / time / duration controls and midnight rule as the dialog (extract the shared controls into a `BookingTimeFields` widget in `booking_header.dart` or its own file, used by both the dialog and the sheet); returns the chosen value, `null` for "no time", or the original when dismissed.
  - Editor booking state: `_time` / `_loadedTime` beside `_date`; `_changed` includes `_time != _loadedTime`; `_leaveClean` resets it; save sends `startTime` / `durationMinutes` (both null when `_time == null`); reload takes them from the response. `clientTimezoneNote` = the client's timezone when it differs from the signed-in coach's timezone, else null.
  - Strings: `bookingTimeLabel` "Time" / "Ora"; `bookingClientTime` "client time ({zone})" / "ora clientului ({zone})"; `calendarAnyTime` reused.

- [ ] **Step 1: Write failing tests:** header shows "18:00–19:00" for a timed booking and "Any time" for an untimed one; changing the time via the sheet marks unsaved (Back asks), Save sends `"startTime":"07:30","durationMinutes":45`; turning the switch off and saving sends neither key (`putWithoutTime`); read-only (COMPLETED) shows the time without a button; `clientTimezone: 'Europe/London'` with a coach in `Europe/Bucharest` shows "client time (Europe/London)", same timezone shows no note; the dialog's time row (Task 5 tests) still passes with the shared `BookingTimeFields`.
- [ ] **Step 2:** run → fails. **Step 3:** implement. **Step 4:** `flutter test` → all pass (including unchanged `workout_editor_page_test.dart`); analyze clean.
- [ ] **Step 5: Commit** `feat(app): set and change a booking's time in the editor`

---

### Task 7: Verification

**Files:**
- Modify: this plan (`## Verification` section at the end)

- [ ] **Step 1:** Full suites: `cd backend && ./mvnw test`; `cd app && flutter analyze && flutter test` → green; record counts.
- [ ] **Step 2:** Restart the backend (Flyway "now at version v9") and Flutter web on :5173.
- [ ] **Step 3:** Browser check by the user: book with and without a time (toolbar, hour slot, "Any time" cell); overlapping and back-to-back bookings in the grid; scroll position; change and clear a time in the editor; 23:00 + 60 allowed, 23:30 + 60 refused; month chips with times; 390 px one-day grid with day arrows; RO.
- [ ] **Step 4:** Write the Verification section, tick the steps, commit `docs: workout times verification notes`; merge to `master` only after the user approves.
