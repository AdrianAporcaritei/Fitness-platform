# Workout Calendar (3b-cal) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A Calendar tab in the coach's Workouts section where the coach books a library workout for a client on a day (a deep copy), sees all bookings in week and month views, and opens, edits, moves or deletes a booking.

**Architecture:** A booking is a `workout` row with `client_id` + `scheduled_date` (migration V8). The backend adds a booking service and a calendar query in the `workout` feature package, sharing the 3b-1 content code (validate, apply, copy, map) through one extracted component; access goes through `ClientAccessPolicy`. The Flutter app adds a `calendar/` folder under `features/coach/workouts/` (pure date maths, URL query, repository, week/month views, book dialog) and a booking mode in the existing `WorkoutEditorPage`.

**Tech Stack:** Java 21, Spring Boot 4.1.1, Spring Data JPA, JDBC (`NamedParameterJdbcTemplate`), Flyway, Testcontainers; Flutter, Riverpod, go_router, `intl`, generated client (swagger_parser + retrofit + freezed).

**Spec:** `docs/superpowers/specs/2026-10-31-workout-calendar-design.md` (decisions C1–C11). Domain model v0.11, decision #36.

## Global Constraints

- Branch `feature/workout-calendar`, based on `master` after the 3b-1 merge (3610da4).
- `docs/api/openapi.yaml` changes before the code that implements them; regenerate with `cd app && dart run swagger_parser && dart run build_runner build -d`. Never hand-edit `app/lib/core/api/generated/` or `app/lib/core/l10n/app_localizations*.dart`.
- Schema only through Flyway; the next migration is `V8__scheduled_workout.sql`. Enums are `varchar` + CHECK.
- Controllers use DTOs only; no business logic in controllers.
- A booking with `status = COMPLETED` is never modified or deleted: 409 `WORKOUT_COMPLETED`, enforced in the service after the row lock.
- Access: COACH only. Read (calendar, GET) needs an ACTIVE or PAUSED relationship; book/PUT/DELETE need ACTIVE. Any failure → 404 (`WORKOUT_NOT_FOUND` for a booking id, `CLIENT_NOT_FOUND` for a `clientId` in POST). CLIENT and ADMIN → 403.
- Calendar range: `from`, `to` inclusive, `from <= to`, at most 42 days → otherwise 400 `VALIDATION_FAILED` with field `to`, code `OUT_OF_RANGE`.
- Weeks start on Monday in both languages. Dates are date-only; the app always builds them as local `DateTime(y, m, d)` (never `DateTime.utc`).
- Breakpoint for stacked/narrow layouts in the calendar: 700 px.
- Every new UI string in both `app_en.arb` and `app_ro.arb`. Every new error code in `messages.properties`, `messages_ro.properties`, `knownErrorCodes` and the `error_<CODE>` arb keys.
- No new dependencies.
- Backend tests: `cd backend && ./mvnw test`. Flutter: `cd app && flutter test` and `flutter analyze` (clean).

## Review Focus

1. **Date wire format.** The generated Dart client serializes a `format: date` body field with `DateTime.toIso8601String()` (`"2026-11-04T00:00:00.000"`), not `"2026-11-04"`. The backend must accept both for `date` / `scheduledDate`, and responses must return plain `"2026-11-04"`. Pinned by `bookAcceptsDateTimeStringFromApp` (Task 3).
2. **Query params as strings.** `from` / `to` / `clientId` on `GET /coach/calendar` are declared `type: string` (pattern `^\d{4}-\d{2}-\d{2}$` for dates) so Dart sends exactly `YYYY-MM-DD`; a malformed date returns 400, not 500. Pinned by `calendarRejectsMalformedDate` (Task 4).
3. **Client switches coach.** A booking keeps the coach who made it (`coach_id`). A new coach of the same client must not see the old coach's bookings, and the old coach (relationship ENDED) must not either. Pinned by `newCoachDoesNotSeeOldCoachBookings` (Task 4).
4. **Many clients.** The client filter and the book dialog must work for coaches with more than 100 clients: both search `GET /coach/clients?q=` instead of loading one page. Pinned by `clientPickerSearchesServer` (Task 7).
5. **Month grid at year and DST edges.** January 2027 (starts Friday), a month starting on Monday, and the last Sunday of March/October must give 42 consecutive days with no duplicates or gaps. Pinned in `calendar_dates_test.dart` (Task 5).

---

### Task 1: API contract and generated client

**Files:**
- Modify: `docs/api/openapi.yaml` (paths after `/coach/workouts/{id}/duplicate`; schemas after `WorkoutListItem`)
- Regenerate: `app/lib/core/api/generated/`

**Interfaces:**
- Produces (OpenAPI, operationIds and schemas used by every later task):
  - `GET /coach/calendar` → `listCalendar(from: String, to: String, clientId: String?)` → `List<CalendarEntry>`. Params `from`, `to`: required, `type: string`, `pattern: '^\d{4}-\d{2}-\d{2}$'`; `clientId`: optional, `type: string`, `format: uuid`. 400 (`VALIDATION_FAILED` / `MALFORMED_REQUEST`), 401, 403.
  - `POST /coach/scheduled-workouts` → `bookWorkout(body: BookWorkoutRequest)` → 201 `ScheduledWorkout`; 400, 401, 403, 404 (`CLIENT_NOT_FOUND`, `WORKOUT_NOT_FOUND`).
  - `GET /coach/scheduled-workouts/{id}` → `getScheduledWorkout(id)` → `ScheduledWorkout`; 404 `WORKOUT_NOT_FOUND`.
  - `PUT /coach/scheduled-workouts/{id}` → `updateScheduledWorkout(id, body: ScheduledWorkoutRequest)` → `ScheduledWorkout`; 400, 404, 409 `WORKOUT_COMPLETED`.
  - `DELETE /coach/scheduled-workouts/{id}` → `deleteScheduledWorkout(id)` → 204; 404, 409.
  - Schemas:
    - `WorkoutStatus`: enum `PLANNED, IN_PROGRESS, COMPLETED, SKIPPED`.
    - `CurrentRelationshipStatus`: enum `ACTIVE, PAUSED`.
    - `CalendarEntry` (all required): `id` uuid, `date` (string, format date), `workoutName`, `clientId` uuid, `clientFirstName`, `clientLastName`, `status: WorkoutStatus`, `relationshipStatus: CurrentRelationshipStatus`.
    - `BookWorkoutRequest` (all required): `clientId` uuid, `workoutId` uuid, `date` (format date).
    - `ScheduledWorkoutRequest`: the `WorkoutRequest` properties (`name`, `description`, `exercises`, same limits) plus required `scheduledDate` (format date). Flat, no `allOf`, so field-error paths stay `exercises[i]...`.
    - `ScheduledWorkout`: the `Workout` properties (`id`, `name`, `description`, `exercises`, `createdAt`, `updatedAt`) plus required `clientId`, `clientFirstName`, `clientLastName`, `scheduledDate` (format date), `status`, `relationshipStatus`. Flat.
  - Descriptions state the rules from Global Constraints (42 days, inclusive, ACTIVE/PAUSED, 409 on COMPLETED, sort order of Task 4).

- [ ] **Step 1:** Add the five operations and six schemas above to `openapi.yaml`, following the style of the `/coach/workouts` block (Problem responses, `bearerAuth`).
- [ ] **Step 2:** Regenerate: `cd app && dart run swagger_parser && dart run build_runner build -d`. Expected: new files `calendar_entry.dart`, `book_workout_request.dart`, `scheduled_workout.dart`, `scheduled_workout_request.dart`, `workout_status.dart`, `current_relationship_status.dart`; `listCalendar` has `String from`, `String to`.
- [ ] **Step 3:** `cd app && flutter analyze` → no issues; `flutter test` → all pass (nothing uses the new code yet).
- [ ] **Step 4: Commit** `docs(api): workout calendar endpoints` + `chore(app): regenerate API client for the calendar` (two commits).

---

### Task 2: Migration, entity, library scoping

**Files:**
- Create: `backend/src/main/resources/db/migration/V8__scheduled_workout.sql`
- Create: `backend/src/main/java/com/anafitlab/backend/workout/entity/WorkoutStatus.java`
- Modify: `workout/entity/Workout.java`, `workout/repository/WorkoutRepository.java`, `workout/repository/WorkoutListQuery.java`, `workout/service/WorkoutService.java`
- Test: `backend/src/test/java/com/anafitlab/backend/SchemaConstraintsTest.java`, `backend/src/test/java/com/anafitlab/backend/workout/WorkoutLibraryTest.java`

**Interfaces:**
- Produces:
  - `enum WorkoutStatus { PLANNED, IN_PROGRESS, COMPLETED, SKIPPED }` (stored with `@Enumerated(STRING)`).
  - `Workout`: `UUID getClientId()/setClientId`, `LocalDate getScheduledDate()/setScheduledDate`, `WorkoutStatus getStatus()/setStatus` (field default `PLANNED`).
  - `WorkoutRepository`: `Optional<Workout> findByIdAndCoachIdAndClientIdIsNull(UUID id, UUID coachId)`, `@Lock(PESSIMISTIC_WRITE) Optional<Workout> findForUpdateByIdAndCoachIdAndClientIdIsNull(UUID id, UUID coachId)`, `Optional<Workout> findByIdAndCoachIdAndClientIdIsNotNull(UUID id, UUID coachId)`, `@Lock(PESSIMISTIC_WRITE) Optional<Workout> findForUpdateByIdAndCoachIdAndClientIdIsNotNull(UUID id, UUID coachId)`. The two 3b-1 methods without `ClientId` are removed.

- [ ] **Step 1: Write failing tests**
  - `SchemaConstraintsTest.workoutBookingNeedsClientAndDate`: inserting a `workout` with `client_id` and no `scheduled_date` fails with constraint `ck_workout_booking`; with `scheduled_date` and no `client_id` fails the same; with both succeeds; with `status = 'DONE'` fails `ck_workout_status`.
  - `SchemaConstraintsTest.deletingClientDeletesBookings`: a booking with one exercise and one set; `fixtures.delete(client)` → `workout`, `workout_exercise`, `workout_set` rows for it are gone; the coach's library workout remains.
  - `WorkoutLibraryTest.bookingsAreNotInTheLibrary`: insert a booking row via `jdbc` for the coach; `GET /coach/workouts` does not list it (`totalItems` counts only library rows); `GET`, `PUT`, `DELETE`, `POST .../duplicate` on its id → 404 `WORKOUT_NOT_FOUND`.
- [ ] **Step 2:** `cd backend && ./mvnw test -Dtest='SchemaConstraintsTest,WorkoutLibraryTest'` → the new tests fail (no columns).
- [ ] **Step 3:** Write `V8__scheduled_workout.sql`:

```sql
ALTER TABLE workout
    ADD COLUMN client_id      uuid REFERENCES app_user (id) ON DELETE CASCADE,
    ADD COLUMN scheduled_date date,
    ADD COLUMN status         varchar(20) NOT NULL DEFAULT 'PLANNED',
    ADD CONSTRAINT ck_workout_booking CHECK ((client_id IS NULL) = (scheduled_date IS NULL)),
    ADD CONSTRAINT ck_workout_status CHECK (status IN ('PLANNED', 'IN_PROGRESS', 'COMPLETED', 'SKIPPED'));

CREATE INDEX ix_workout_coach_scheduled ON workout (coach_id, scheduled_date) WHERE client_id IS NOT NULL;
CREATE INDEX ix_workout_client ON workout (client_id) WHERE client_id IS NOT NULL;
```

- [ ] **Step 4:** Add the entity fields and `WorkoutStatus`; switch `WorkoutService.load` / `loadForUpdate` to the `...ClientIdIsNull` methods; add `AND w.client_id IS NULL` to `WorkoutListQuery.find`'s `WHERE`.
- [ ] **Step 5:** `cd backend && ./mvnw test` → all pass (378 + new).
- [ ] **Step 6: Commit** `feat(backend): workout booking columns; library sees only library workouts`

---

### Task 3: Booking endpoints

**Files:**
- Create: `workout/service/WorkoutContent.java` (extracted from `WorkoutService`), `workout/service/ScheduledWorkoutService.java`, `workout/controller/ScheduledWorkoutController.java`, `workout/dto/BookWorkoutRequest.java`, `workout/dto/ScheduledWorkoutRequest.java`, `workout/dto/ScheduledWorkoutResponse.java`
- Modify: `workout/service/WorkoutService.java` (delegate to `WorkoutContent`), `backend/src/main/resources/messages.properties`, `messages_ro.properties`
- Test: `backend/src/test/java/com/anafitlab/backend/workout/ScheduledWorkoutTest.java`

**Interfaces:**
- Consumes: Task 2 repository methods and entity fields; `ClientAccessPolicy.canWrite(CurrentUser, UUID)`, `relationshipStatus(CurrentUser, UUID)`, `requireWriteAccess(CurrentUser, UUID)`; `AppUserRepository.findById`.
- Produces:
  - `@Component class WorkoutContent` (package `workout.service`, public methods): `Map<UUID, Exercise> visibleById(CurrentUser coach, Set<UUID> ids)`, `static Set<UUID> allowed(Map<UUID, Exercise> visible, Set<UUID> alreadyInWorkout)`, `static Set<UUID> requestedIds(WorkoutRequest)`, `static Set<UUID> exerciseIds(Workout)`, `static void apply(Workout, WorkoutRequest)`, `static void copyContent(Workout source, Workout target)` (exercises and sets only, the loop from `duplicate`), `static WorkoutResponse toResponse(Workout, Map<UUID, Exercise>)`. `WorkoutService` keeps its public API and behaviour.
  - `record BookWorkoutRequest(@NotNull UUID clientId, @NotNull UUID workoutId, @NotNull LocalDate date)` (each `message = "REQUIRED"`).
  - `record ScheduledWorkoutRequest(name, description, exercises, @NotNull(message = "REQUIRED") LocalDate scheduledDate)` with the same annotations as `WorkoutRequest`, and `WorkoutRequest content()` returning `new WorkoutRequest(name, description, exercises)`.
  - `record ScheduledWorkoutResponse(UUID id, String name, String description, List<WorkoutExerciseResponse> exercises, Instant createdAt, Instant updatedAt, UUID clientId, String clientFirstName, String clientLastName, LocalDate scheduledDate, WorkoutStatus status, RelationshipStatus relationshipStatus)`.
  - `ScheduledWorkoutService`: `ScheduledWorkoutResponse book(CurrentUser, BookWorkoutRequest)`, `get(CurrentUser, UUID id)`, `update(CurrentUser, UUID id, ScheduledWorkoutRequest)`, `void delete(CurrentUser, UUID id)`.
  - Error code `WORKOUT_COMPLETED` (409); en "This workout is completed and can't be changed.", ro "Antrenamentul este finalizat și nu mai poate fi modificat."

Rules for the service (from the spec §3.2):
- `book`: `policy.requireWriteAccess(coach, clientId)` first (→ 404 `CLIENT_NOT_FOUND`); then the library workout by `findByIdAndCoachIdAndClientIdIsNull` (→ 404 `WORKOUT_NOT_FOUND`); new `Workout` with `coachId`, `clientId`, `scheduledDate = date`, same name (no "copy" suffix) and description, `WorkoutContent.copyContent`; `saveAndFlush`.
- `get`: booking by `findByIdAndCoachIdAndClientIdIsNotNull`, then `policy.relationshipStatus(coach, clientId)`; missing booking or empty status → 404 `WORKOUT_NOT_FOUND`.
- `update` / `delete`: `findForUpdate...IsNotNull` (lock first), then `policy.canWrite` false → 404 `WORKOUT_NOT_FOUND`, then `status == COMPLETED` → 409 `WORKOUT_COMPLETED`; `update` validates like `WorkoutService.update` (count check, allowed = visible + already in booking), replaces content, sets `scheduledDate`, `touch()`.

- [ ] **Step 1: Write failing tests** in `ScheduledWorkoutTest extends IntegrationTestBase` (helpers copied from `WorkoutLibraryTest`: `send`, `body`, `ex`, `set`; a helper `book(coach, clientId, workoutId, "2026-11-04")`):
  - `bookCopiesWorkout`: 201; body has the library workout's name, exercises and sets, `scheduledDate == "2026-11-04"`, `status == "PLANNED"`, `relationshipStatus == "ACTIVE"`, client names; new id ≠ library id.
  - `copyAndLibraryAreIndependent`: PUT the booking with different sets → library GET unchanged; PUT the library → booking GET unchanged.
  - `bookAcceptsDateTimeStringFromApp`: `date: "2026-11-04T00:00:00.000"` → 201 with `scheduledDate == "2026-11-04"`.
  - `bookRejects`: unknown or other coach's workout → 404 `WORKOUT_NOT_FOUND`; client of another coach, PAUSED or ENDED client → 404 `CLIENT_NOT_FOUND`; missing `date` → 400 `VALIDATION_FAILED`; using a booking's id as `workoutId` → 404 `WORKOUT_NOT_FOUND`.
  - `pausedClientIsReadOnly`: book while ACTIVE, set link PAUSED → GET 200 with `relationshipStatus == "PAUSED"`; PUT and DELETE → 404 `WORKOUT_NOT_FOUND`.
  - `endedClientIsHidden`: link ENDED → GET, PUT, DELETE → 404.
  - `otherCoachGets404`: another coach on GET/PUT/DELETE → 404.
  - `roles`: CLIENT and ADMIN on all four endpoints → 403.
  - `updateMovesAndEdits`: PUT with `scheduledDate: "2026-11-06"` and one exercise → 200, date and content changed, `updatedAt` later.
  - `updateValidatesContent`: PUT with 0 exercises → 400 with field `exercises`; a set with reps 0 → field `exercises[0].sets[0].reps`.
  - `completedIsImmutable`: `jdbc.update("UPDATE workout SET status = 'COMPLETED' WHERE id = ?", id)`; PUT → 409 `WORKOUT_COMPLETED`, DELETE → 409; GET shows original content.
  - `deleteRemovesBooking`: DELETE → 204; GET → 404; library workout still there.
- [ ] **Step 2:** `./mvnw test -Dtest=ScheduledWorkoutTest` → fails (404 on unknown paths).
- [ ] **Step 3:** Extract `WorkoutContent` from `WorkoutService` (no behaviour change); run `./mvnw test -Dtest=WorkoutLibraryTest` → passes.
- [ ] **Step 4:** Implement the DTOs, `ScheduledWorkoutService`, `ScheduledWorkoutController` (`/coach/scheduled-workouts`, `/coach/scheduled-workouts/{id}`; POST → 201, DELETE → 204), messages en/ro.
- [ ] **Step 5:** `./mvnw test` → all pass. If `bookAcceptsDateTimeStringFromApp` fails, make `LocalDate` deserialization lenient for the `T` suffix in `common/` Jackson config (one deserializer that takes the first 10 characters when the value has a `T` at index 10) and add a unit test for it.
- [ ] **Step 6: Commit** `feat(backend): book, edit, move and delete scheduled workouts`

---

### Task 4: Calendar endpoint

**Files:**
- Create: `workout/repository/CalendarQuery.java`, `workout/service/CalendarService.java`, `workout/controller/CalendarController.java`, `workout/dto/CalendarEntry.java`
- Test: `backend/src/test/java/com/anafitlab/backend/workout/CalendarTest.java`

**Interfaces:**
- Consumes: Task 2 columns; `RelationshipStatus`.
- Produces:
  - `record CalendarEntry(UUID id, LocalDate date, String workoutName, UUID clientId, String clientFirstName, String clientLastName, WorkoutStatus status, RelationshipStatus relationshipStatus)`.
  - `CalendarQuery.find(UUID coachId, LocalDate from, LocalDate to, UUID clientId /* nullable */) -> List<CalendarEntry>`.
  - `CalendarService.list(CurrentUser coach, LocalDate from, LocalDate to, UUID clientId) -> List<CalendarEntry>`; throws `FieldValidationException.of("to", "OUT_OF_RANGE")` when `to < from` or `ChronoUnit.DAYS.between(from, to) >= 42`.
  - `GET /coach/calendar` with `@RequestParam @DateTimeFormat(iso = ISO.DATE) LocalDate from, to` and optional `UUID clientId`.

The query (one statement, no N+1):

```sql
SELECT w.id, w.scheduled_date, w.name, w.status, u.id AS client_id, u.first_name, u.last_name, cc.status AS rel
FROM workout w
JOIN coach_client cc ON cc.client_id = w.client_id AND cc.coach_id = :coachId AND cc.status IN ('ACTIVE', 'PAUSED')
JOIN app_user u ON u.id = w.client_id
WHERE w.coach_id = :coachId AND w.client_id IS NOT NULL
  AND w.scheduled_date BETWEEN :from AND :to
  [AND w.client_id = :clientId]
ORDER BY w.scheduled_date, lower(u.last_name), lower(u.first_name), lower(w.name), w.id
```

- [ ] **Step 1: Write failing tests** in `CalendarTest`:
  - `listsBookingsInRangeInclusive`: bookings on 3, 4, 9, 10 Nov; `from=2026-11-03&to=2026-11-09` → the 3, 4, 9 entries, in date order, with names and `relationshipStatus`.
  - `sortsWithinADay`: two clients on one day → ordered by last name, first name, then workout name.
  - `clientFilter`: `clientId` of one client → only theirs; an unknown or other coach's client id → `[]`.
  - `rangeRules`: 42 days (`from=2026-11-01&to=2026-12-12`) → 200; 43 days → 400 field `to` `OUT_OF_RANGE`; `from > to` → same; missing `to` → 400.
  - `calendarRejectsMalformedDate`: `from=2026-13-01` → 400.
  - `pausedShownEndedHidden`: PAUSED client's booking listed with `PAUSED`; ENDED client's booking absent.
  - `libraryWorkoutsNeverListed`: a library workout exists → not in the response.
  - `newCoachDoesNotSeeOldCoachBookings`: coach A books client C, link ENDED, coach B linked ACTIVE to C → B's calendar is empty; A's calendar is empty.
  - `roles`: CLIENT and ADMIN → 403.
- [ ] **Step 2:** `./mvnw test -Dtest=CalendarTest` → fails.
- [ ] **Step 3:** Implement `CalendarEntry`, `CalendarQuery`, `CalendarService`, `CalendarController`.
- [ ] **Step 4:** `./mvnw test` → all pass.
- [ ] **Step 5: Commit** `feat(backend): coach workout calendar`

---

### Task 5: Calendar data layer, route and tab

**Files:**
- Create: `app/lib/features/coach/workouts/calendar/calendar_dates.dart`, `calendar_query.dart`, `calendar_repository.dart`, `calendar_page.dart` (toolbar + body placeholder replaced in Task 6)
- Modify: `app/lib/core/routing/router.dart`, `app/lib/features/coach/workouts/workouts_tabs.dart`, `app/lib/core/l10n/app_en.arb`, `app_ro.arb`, `app/lib/core/errors/error_messages.dart`
- Test: `app/test/features/coach/workouts/calendar_dates_test.dart`, `calendar_query_test.dart`, `calendar_page_test.dart`; `app/test/support/fixtures.dart` (add `calendarEntryJson`, `scheduledWorkoutJson`)

**Interfaces:**
- Consumes: Task 1 generated `listCalendar`, `bookWorkout`, `getScheduledWorkout`, `updateScheduledWorkout`, `deleteScheduledWorkout`, `CalendarEntry`, `ScheduledWorkout`; `nowProvider` (`lib/core/time.dart`).
- Produces:
  - `calendar_dates.dart` (pure): `DateTime dateOnly(DateTime d)`; `DateTime weekStart(DateTime d)` (Monday); `List<DateTime> weekDays(DateTime d)` (7); `List<DateTime> monthGrid(DateTime d)` (42, from `weekStart` of the 1st); `String isoDate(DateTime d)` (`YYYY-MM-DD`); `DateTime? parseIsoDate(String s)`; `DateTime addDays(DateTime d, int n)` built as `DateTime(d.year, d.month, d.day + n)` (DST-safe, never `Duration`).
  - `calendar_query.dart`: `enum CalendarView { week, month }`; `class CalendarQuery { final CalendarView view; final DateTime date; final String? clientId; factory CalendarQuery.fromUri(Uri uri, DateTime today); Uri toUri(); CalendarQuery previous(); CalendarQuery next(); CalendarRange get range; }` with `==`/`hashCode`; `record CalendarRange(DateTime from, DateTime to)` (week → `weekDays`, month → first and last of `monthGrid`). `fromUri` falls back to `week` / `today` / `null` on missing or invalid values. `toUri` path is `Routes.coachCalendar` and omits defaults (`view=week`) but always writes `date`.
  - `calendar_repository.dart`: `class CalendarRepository { Future<List<CalendarEntry>> list(CalendarRange r, String? clientId); Future<ScheduledWorkout> book({required String clientId, required String workoutId, required DateTime date}); Future<ScheduledWorkout> get(String id); Future<ScheduledWorkout> update(String id, ScheduledWorkoutRequest body); Future<void> delete(String id); }` (all via `apiCall`, dates through `isoDate` for `list`); `calendarRepositoryProvider`; `calendarEntriesProvider = FutureProvider.autoDispose.family<List<CalendarEntry>, ({CalendarRange range, String? clientId})>` (no retry); `scheduledWorkoutProvider = FutureProvider.autoDispose.family<ScheduledWorkout, String>` (no retry).
  - `Routes.coachCalendar = '/coach/workouts/calendar'`, `static String coachBooking(String id, {Uri? back})` → `'$coachCalendar/$id'` with the calendar's query string appended when `back` is given.
  - `WorkoutsTabs`: three tabs, index 2 = `coachCalendar`, label `l.workoutsTabCalendar`.
  - `CalendarPage({required CalendarQuery query})`: toolbar with `‹` `Today` `›` (`context.go(query.previous().toUri())` …), period label, `SegmentedButton<CalendarView>`, client filter slot (Task 7), `Book workout` button (Task 7); body = loading / error with Retry / the views (Task 6).
  - Strings (en / ro): `workoutsTabCalendar` "Calendar" / "Calendar"; `calendarToday` "Today" / "Azi"; `calendarWeek` "Week" / "Săptămână"; `calendarMonth` "Month" / "Lună"; `calendarPrevious` "Previous" / "Înapoi"; `calendarNext` "Next" / "Înainte"; `calendarLoadError` "Couldn't load the calendar." / "Calendarul nu s-a putut încărca."; `error_WORKOUT_COMPLETED` (same text as backend).
  - Period label: week → `'${DateFormat.MMMd(locale).format(monday)} – ${DateFormat.yMMMd(locale).format(sunday)}'` (en: "Nov 2 – Nov 8, 2026"); month → `DateFormat.yMMMM(locale)` (en: "November 2026").

- [ ] **Step 1: Write failing tests**
  - `calendar_dates_test.dart`: `weekStart(DateTime(2026,11,4)) == DateTime(2026,11,2)`; `weekStart` of a Monday is itself and of Sunday 8 Nov is 2 Nov; `monthGrid(DateTime(2026,11,15))` starts 26 Oct 2026, ends 6 Dec 2026, length 42; `monthGrid(DateTime(2027,1,1))` starts 28 Dec 2026; `monthGrid(DateTime(2026,6,1))` (1 June 2026 is a Monday) starts 1 June; across 29 Mar 2026 and 25 Oct 2026 every grid day is the previous + 1 calendar day and has hour 0; `isoDate(DateTime(2026,1,5)) == '2026-01-05'`; `parseIsoDate('2026-02-30') == null`, `parseIsoDate('x') == null`.
  - `calendar_query_test.dart`: `fromUri('/coach/workouts/calendar')` → week, today, null; `?view=month&date=2026-11-04&client=c1` round-trips through `toUri`; `view=year` / `date=bad` fall back; `next()` on week adds 7 days, on month moves to the 1st of next month (from 31 Jan → February); `range` for month = grid first/last.
  - `calendar_page_test.dart` (`pumpCoach` at `/coach/workouts/calendar?date=2026-11-04`): the Calendar tab is selected; label is "Nov 2 – Nov 8, 2026"; `GET /coach/calendar` was called with `from=2026-11-02&to=2026-11-08`; tapping `›` changes the URL to `date=2026-11-11` and calls with `from=2026-11-09`; switching to Month calls `from=2026-10-26&to=2026-12-06`; a 500 shows the load error and Retry re-requests; RO locale shows "Azi".
- [ ] **Step 2:** `cd app && flutter test test/features/coach/workouts/calendar_*` → fails.
- [ ] **Step 3:** Implement the files above; add the route under the coach `ShellRoute` (`GoRoute(path: Routes.coachCalendar, builder: (_, s) => CalendarPage(query: CalendarQuery.fromUri(s.uri, dateOnly(ref.read(nowProvider)()))))`, reading `nowProvider` via the container the router already has); add the arb keys (en + ro) and run `flutter gen-l10n`.
- [ ] **Step 4:** `flutter test` → all pass; `flutter analyze` → clean.
- [ ] **Step 5: Commit** `feat(app): calendar tab, query and data layer`

---

### Task 6: Week and month views

**Files:**
- Create: `calendar/calendar_week_view.dart`, `calendar/calendar_month_view.dart`, `calendar/booking_tile.dart`
- Modify: `calendar/calendar_page.dart`, `calendar/calendar_repository.dart`, `app/lib/features/coach/clients/clients_repository.dart`, arb files
- Test: `app/test/features/coach/workouts/calendar_views_test.dart`

**Interfaces:**
- Consumes: Task 5 `CalendarQuery`, `weekDays`, `monthGrid`, `calendarEntriesProvider`, `Routes.coachBooking`.
- Produces:
  - `CalendarWeekView({required List<DateTime> days, required Map<DateTime, List<CalendarEntry>> byDay, required DateTime today, required void Function(CalendarEntry) onOpen, required void Function(DateTime) onDayTap})`.
  - `CalendarMonthView({required DateTime month, required List<DateTime> grid, required Map<DateTime, List<CalendarEntry>> byDay, required DateTime today, required onOpen, required void Function(DateTime) onShowDay})`.
  - `BookingTile({required CalendarEntry entry, required bool compact, required VoidCallback onTap})`: `compact` = month chip "Maria · Legs" (client first name · workout name); full = card with workout name, "First Last", status badge when not `PLANNED`, "Paused" label when `relationshipStatus == PAUSED`.
  - `Map<DateTime, List<CalendarEntry>> groupByDay(List<CalendarEntry>)` in `calendar_dates.dart` (keys `dateOnly`, order preserved from the server).
  - Strings: `calendarMore` "+{count} more" / "+{count} în plus"; `calendarPaused` "Paused" / "În pauză"; `calendarEmptyHint` "No workouts booked in this period." / "Niciun antrenament programat în această perioadă."; `calendarNoClients` "Add a client to start booking workouts." / "Adaugă un client ca să poți programa antrenamente."; `workoutStatusInProgress` / `Completed` / `Skipped` ("In progress" / "În desfășurare", "Completed" / "Finalizat", "Skipped" / "Omis").

Behaviour:
- Week ≥ 700 px: 7 columns Monday–Sunday with weekday + day number headers, today highlighted. < 700 px: a vertical list of days; a day with no bookings is one line (header only).
- Month ≥ 700 px: 6 × 7 grid, out-of-month days greyed, up to 3 compact tiles then "+N more"; tapping "+N more" or the day number → `onShowDay(day)` which goes to `view=week&date=<day>`. < 700 px: each cell shows the day number and a dot per booking (max 3); tapping a cell selects it and lists its bookings below the grid with full tiles.
- Tapping an empty area of a day (week) or a cell (month ≥ 700 px) → `onDayTap(day)`; in this task it is a no-op hook wired in Task 7.
- Tapping a tile → `context.go(Routes.coachBooking(entry.id, back: query.toUri()))`.
- Empty range: grid stays, hint below the toolbar. When the range is empty **and** `GET /coach/clients?status=ACTIVE&size=1` has `totalItems == 0` (provider `hasActiveClientsProvider` in `calendar_repository.dart`, using the new `ClientsRepository.search` of Task 7 — create that method here), show `calendarNoClients` with a button to `Routes.coachClients` instead of the hint.

- [ ] **Step 1: Write failing tests** in `calendar_views_test.dart` (fixtures: entries on 2 Nov ×1, 4 Nov ×5, one `PAUSED`, one `COMPLETED`):
  - week wide (1200 px): 4 Nov column contains all 5 names in server order; the `COMPLETED` tile shows "Completed"; the paused tile shows "Paused".
  - week narrow (390 px): days stacked; 3 Nov renders only its header.
  - month wide: 4 Nov cell shows 3 chips and "+2 more"; tapping "+2 more" → URL `view=week&date=2026-11-04`; 26 Oct cell is greyed.
  - month narrow: tapping 4 Nov lists 5 full tiles below the grid.
  - tapping a tile → URL `/coach/workouts/calendar/<id>?date=2026-11-04` (keeps the query).
  - empty response → `calendarEmptyHint` visible and the 7 day headers still shown.
  - empty response and no ACTIVE clients → `calendarNoClients`; its button goes to `/coach/clients`.
- [ ] **Step 2:** run → fails.
- [ ] **Step 3:** implement.
- [ ] **Step 4:** `flutter test` → all pass; `flutter analyze` clean.
- [ ] **Step 5: Commit** `feat(app): calendar week and month views`

---

### Task 7: Client filter and Book workout dialog

**Files:**
- Create: `calendar/client_picker_field.dart`, `calendar/book_workout_dialog.dart`
- Modify: `calendar/calendar_page.dart`, arb files
- Test: `app/test/features/coach/workouts/book_workout_dialog_test.dart`, `calendar_page_test.dart` (filter cases)

**Interfaces:**
- Consumes: `ClientsRepository.search(String q, {ClientListStatus? status, int size = 20}) -> Future<ClientListPage>` (added in Task 6; calls `listClients` with `q` null when blank), `WorkoutsRepository.list(WorkoutListQuery)` (existing), Task 5 `CalendarRepository.book`, `calendarEntriesProvider`.
- Produces:
  - `ClientPickerField({required String? selectedId, required bool activeOnly, required ValueChanged<ClientChoice?> onChanged, String? allLabel})` with `record ClientChoice(String id, String name, ClientListStatus status)`. A search box that queries `GET /coach/clients?q=<text>&size=20` (with `status=ACTIVE` when `activeOnly`), debounced 300 ms, showing ACTIVE and PAUSED rows only (INVITED and ENDED dropped). `allLabel` non-null adds an "All clients" entry (filter use).
  - `Future<ScheduledWorkout?> showBookWorkoutDialog(BuildContext, {String? clientId, DateTime? date})`: full-screen sheet below 700 px, dialog otherwise. Fields: client (`ClientPickerField(activeOnly: true)`, preset from `clientId` when that client is ACTIVE), date (`showDatePicker`, preset `date ?? today`, shown with `DateFormat.yMMMEd`), workout (search box over `GET /coach/workouts?q=` showing name + exercise count). Book is enabled when all three are set.
  - Strings: `calendarBook` "Book workout" / "Programează antrenament"; `calendarAllClients` "All clients" / "Toți clienții"; `bookClient` "Client" / "Client"; `bookDate` "Date" / "Data"; `bookWorkout` "Workout" / "Antrenament"; `bookSubmit` "Book" / "Programează"; `bookEmptyLibrary` "Your workout library is empty." / "Biblioteca de antrenamente este goală."; `bookCreateWorkout` "Create workout" / "Creează antrenament"; `bookDone` "Booked {workout} for {client} on {date}" / "{workout} programat pentru {client} pe {date}"; `bookOpen` "Open" / "Deschide"; `bookClientGone` "This client can no longer be booked." / "Acest client nu mai poate fi programat.".

Behaviour:
- Toolbar filter: `ClientPickerField(activeOnly: false, allLabel: l.calendarAllClients)`; choosing a client → `context.go(query.copyWith(clientId: id).toUri())`; "All clients" removes `client`.
- `+ Book workout` → dialog preset from `query.clientId` and today; tapping an empty day (Task 6 hook) → preset with that day.
- Success: close, `ref.invalidate(calendarEntriesProvider)`, snackbar `bookDone` with action `bookOpen` → `Routes.coachBooking(id, back: …)`.
- 404 `CLIENT_NOT_FOUND`: inline `bookClientGone`, client field cleared and its search re-run. Other errors inline via `errorMessage`.
- Empty library (first workout search with empty `q` returns 0 items): `bookEmptyLibrary` + button → `Routes.coachWorkoutNew`.

- [ ] **Step 1: Write failing tests**
  - `book_workout_dialog_test.dart`: preset client and date shown; Book disabled until a workout is chosen; Book sends `POST /coach/scheduled-workouts` with `{"clientId":"c1","workoutId":"w1","date":...}` where `date` starts with `2026-11-04`; on 201 the dialog closes, the snackbar shows "Booked Legs for Maria Popescu on …", and `GET /coach/calendar` is requested again; 404 `CLIENT_NOT_FOUND` shows `bookClientGone` and clears the client; empty library shows `bookEmptyLibrary` and the Create workout button navigates to `/coach/workouts/library/new`; narrow (390 px) opens full-screen.
  - `clientPickerSearchesServer`: typing "pop" in the filter sends `GET /coach/clients?q=pop&size=20`; an INVITED row in the response is not offered; picking "Maria" sets `client=c1` in the URL and the calendar request carries `clientId=c1`; "All clients" removes it.
- [ ] **Step 2:** run → fails.
- [ ] **Step 3:** implement.
- [ ] **Step 4:** `flutter test` → all pass; `flutter analyze` clean.
- [ ] **Step 5: Commit** `feat(app): book workouts and filter the calendar by client`

---

### Task 8: Editor booking mode

**Files:**
- Create: `app/lib/features/coach/workouts/library/editor_target.dart`, `calendar/booking_header.dart`
- Modify: `library/workout_editor_page.dart`, `core/routing/router.dart`, arb files
- Test: `app/test/features/coach/workouts/booking_editor_test.dart` (existing `workout_editor_page_test.dart` must stay green unchanged)

**Interfaces:**
- Consumes: Task 5 `CalendarRepository`, `scheduledWorkoutProvider`, `calendarEntriesProvider`, `CalendarQuery`; existing `WorkoutDraft.fromWorkout(Workout)`, `toRequest()`, `sameContentAs`.
- Produces:
  - `sealed class EditorTarget`; `class LibraryTarget extends EditorTarget { final String? id; }`; `class BookingTarget extends EditorTarget { final String id; final Uri back; }` (`back` = the calendar URL to return to, from the booking route's query parameters).
  - `WorkoutEditorPage({super.key, required EditorTarget target})`; the router passes `LibraryTarget(null)`, `LibraryTarget(id)`, or `BookingTarget(id, back)`. Library behaviour is unchanged.
  - Route `GoRoute(path: '${Routes.coachCalendar}/:id', onExit: confirmLeave, builder: … BookingTarget(id, CalendarQuery.fromUri(s.uri, today).toUri()))`. The tab bar shows Calendar selected.
  - In booking mode: load via `scheduledWorkoutProvider(id)` and build the draft from a `Workout` assembled from the `ScheduledWorkout` fields; keep `_date` / `_loadedDate` beside the draft; `_changed` = draft changed **or** `_date != _loadedDate`; Save sends `ScheduledWorkoutRequest` (fields from `draft.toRequest()` plus `scheduledDate: _date`) via `CalendarRepository.update`, then invalidates `scheduledWorkoutProvider(id)` and `calendarEntriesProvider`; the menu has Save and Delete booking only; Back and post-delete navigation go to `target.back`.
  - `BookingHeader({required String clientName, required DateTime date, required bool editable, required ValueChanged<DateTime> onDateChanged})`: "Maria Popescu · Wed, Nov 4, 2026" (`DateFormat.yMMMEd`), the date is a button opening `showDatePicker` when `editable`.
  - Read-only when `status == COMPLETED` (banner `bookingCompletedBanner`) or `relationshipStatus == PAUSED` (banner `bookingPausedBanner`): all inputs disabled, exercise picker hidden, Save and Delete hidden, no unsaved-changes tracking.
  - Strings: `bookingDelete` "Delete booking" / "Șterge programarea"; `bookingDeleteConfirm` "Remove {workout} from {client}'s calendar on {date}?" / "Elimini {workout} din calendarul lui {client} pe {date}?"; `bookingDeleted` "Booking deleted." / "Programare ștearsă."; `bookingCompletedBanner` "Completed workouts can't be changed." / "Antrenamentele finalizate nu mai pot fi modificate."; `bookingPausedBanner` "This client is paused: the booking is read-only." / "Clientul este în pauză: programarea poate fi doar vizualizată."; `bookingGone` "This booking can no longer be edited." / "Această programare nu mai poate fi editată."; `bookingChangeDate` "Change date" / "Schimbă data".
  - Errors on save/delete: 409 `WORKOUT_COMPLETED` → snackbar `error_WORKOUT_COMPLETED` and reload (`ref.invalidate(scheduledWorkoutProvider(id))`); 404 → snackbar `bookingGone` and go to `target.back`; field errors as in library mode.

- [ ] **Step 1: Write failing tests** in `booking_editor_test.dart` (open `/coach/workouts/calendar/b1?date=2026-11-04`; `GET /coach/scheduled-workouts/b1` returns `scheduledWorkoutJson`):
  - header shows "Maria Popescu" and the formatted date; the tab bar has Calendar selected; the menu has no Duplicate.
  - changing the date via the picker marks unsaved: Back asks to discard; Save sends `PUT /coach/scheduled-workouts/b1` whose body has `scheduledDate` starting `2026-11-06` and the exercises; after save Back does not ask and goes to `/coach/workouts/calendar?date=2026-11-04`.
  - editing reps then saving sends the new reps; a 400 with field `exercises[0].sets[0].reps` shows the error under that field.
  - `status: COMPLETED` → completed banner, no Save, text fields disabled; `relationshipStatus: PAUSED` → paused banner, same.
  - PUT 409 `WORKOUT_COMPLETED` → snackbar and a second GET; PUT 404 → `bookingGone` and back to the calendar.
  - Delete booking → confirmation text "Remove Legs from Maria Popescu's calendar on …?" → `DELETE /coach/scheduled-workouts/b1` → back to the calendar URL with snackbar `bookingDeleted`.
- [ ] **Step 2:** run → fails.
- [ ] **Step 3:** implement; keep library-mode code paths unchanged except for reading `target`.
- [ ] **Step 4:** `flutter test` → all pass (including the unchanged `workout_editor_page_test.dart`); `flutter analyze` clean.
- [ ] **Step 5: Commit** `feat(app): edit, move and delete a booking in the workout editor`

---

### Task 9: Verification

**Files:**
- Modify: `docs/superpowers/plans/2026-10-31-workout-calendar.md` (a `## Verification` section at the end, as in earlier slices)

- [x] **Step 1:** `cd backend && ./mvnw test` and `cd app && flutter test && flutter analyze` → all green; record the counts.
- [x] **Step 2:** Start the stack (`docker compose up -d`, backend with `local` profile, `flutter run -d web-server --web-port 5173`). With a coach that has two ACTIVE clients and one PAUSED client, and two library workouts, check: book from the toolbar and from an empty day; week and month views; "+N more"; client filter; reload keeps view/date/filter; open a booking, change sets and date, save, back lands on the same view; delete; paused client's booking is read-only and not offered in the dialog; RO language; 390 px width for week, month and dialog. Ask the user to repeat the check in their browser.
- [x] **Step 3:** Write the `## Verification` section (counts, local run, review fixes, browser check) and tick this task's steps.
- [x] **Step 4: Commit** `docs: workout calendar verification notes`; merge to `master` only after the user approves.

## Verification

- `cd backend && ./mvnw test`: 402 tests, 0 failures (2026-10-31).
- `cd app && flutter analyze`: no issues. `flutter test`: 509 tests passed.
- Local run: Flyway at version v8; the backend answers on :8080 and Flutter web on :5173.
- Task reviews: fix rounds on Tasks 3 (contract text for paused clients and date formats), 5 (navigation and route-guard tests) and 7 (client lookup by id for any number of clients, no dismiss during booking, paused clients never offered). Final whole-branch review: Book dialog overflow on short laptop viewports (Important) plus five minor edge cases, fixed in 9397c7e and re-reviewed.
- Browser check (coach, by the user, 2026-10-31): passed.
