# Client Workouts (3c) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The client sees their dated workouts, logs them live set by set, completes / skips / rates them, and the coach sees the results read-only.

**Architecture:** V12 adds the execution columns to `workout` / `workout_set` and creates `feedback`. A new `WorkoutExecutionService` (actions) and `ClientWorkoutService` (reads, backed by a JDBC `ClientWorkoutQuery`) serve `/me/workouts/**`; a pure `WorkoutTransitions` helper holds the status rules and the `missed` rule. Coach services switch bookings to "only `PLANNED` changes" and their responses gain the execution fields. In the app, a new `features/client/` area (shell, home, lists, workout page) and a shared `WorkoutResultsView` used by client and coach.

**Tech Stack:** Java 21, Spring Boot 4.1.1, Spring Data JPA + JDBC, Flyway, Testcontainers; Flutter, Riverpod, go_router, generated client (swagger_parser + freezed).

**Spec:** `docs/superpowers/specs/2026-11-08-client-workouts-design.md` (decisions W1–W13). Domain model v0.15, decision #40.

## Global Constraints

- Branch `feature/client-workouts` (from master ba867f2 + docs commit 8f17f35). Next migration is `V12__workout_execution.sql` (exact SQL in spec §3.1).
- `docs/api/openapi.yaml` changes before code; regenerate with `cd app && dart run swagger_parser && dart run build_runner build -d`. Never hand-edit or `dart format` `app/lib/core/api/generated/` or `app/lib/core/l10n/app_localizations*.dart` (`flutter gen-l10n` regenerates them).
- Client endpoints: `/api/v1/me/workouts/**`, `SecurityConfig` → `hasRole("CLIENT")`. Only workouts with `client_id = caller`; otherwise 404 `WORKOUT_NOT_FOUND`. A set not in the workout → 404 `WORKOUT_SET_NOT_FOUND`.
- 409 codes (exact): `RELATIONSHIP_NOT_ACTIVE`, `WORKOUT_STATUS_CONFLICT`, `WORKOUT_NOT_STARTED_YET`, `ANOTHER_WORKOUT_IN_PROGRESS`, `SETS_LOGGED`, `NO_SETS_LOGGED`, `ALREADY_RATED`. Coach side: `WORKOUT_NOT_PLANNED` replaces `WORKOUT_COMPLETED` everywhere (backend, contract, `messages*.properties`, `.arb`, `core/errors/error_messages.dart`; remove `WORKOUT_COMPLETED`).
- Every new error code gets `error.<CODE>` in `backend/src/main/resources/messages.properties` and `messages_ro.properties`, `error_<CODE>` in `app_en.arb` / `app_ro.arb`, and an entry in `app/lib/core/errors/error_messages.dart`.
- Validation (400 `VALIDATION_FAILED`, fields as named): `reason`, `comment` ≤ 2000 chars; `actualReps` 0–100 (required when `done = true`); `actualWeightKg` 0–1000; `actualRpe` 1–10 in 0.5 steps; `perceivedExertion` 1–10; `rating` 1–5 (required on `/feedback`). Reuse the existing set validation helpers in `WorkoutContentValidator` for the kg / RPE ranges.
- "Today" for a client = `ClientToday.of(clientId)` (profile feature). `missed` = `status == PLANNED && scheduledDate < today`, computed only by `WorkoutTransitions.missed(...)`.
- Client action lock order: the client's current `coach_client` row (`CoachClientRepository.findCurrentByClientIdForUpdate`), then the workout row. "Active" = that link exists, `link.coachId == workout.coachId` and status `ACTIVE`. This serializes a client's actions, so two parallel starts cannot both succeed.
- Coach writes on a dated workout (booking or client-plan workout) are allowed only while `PLANNED`, else 409 `WORKOUT_NOT_PLANNED`.
- Timestamps from the injected `Clock` (`started_at`, `completed_at`, set `completed_at`, `feedback.created_at`). A re-tick of an already ticked set keeps its `completed_at`.
- App routes: `/home`, `/workouts`, `/workouts/:id`, `/profile` inside `ClientShell` for CLIENT; ADMIN keeps the placeholder `HomePage` at `/home`; non-clients going to `/workouts…` are redirected to `/home`. History/upcoming tab in the URL as `?tab=history` (absent = upcoming).
- Every new UI string in `app_en.arb` and `app_ro.arb` (texts in the tasks). No new dependencies.
- Tests: backend `cd backend && ./mvnw test` (Tasks 2–5 may run `-Dtest='!OpenApiContractCoverageTest'`; from Task 6 the full suite must pass); app `cd app && flutter analyze` (clean) and `flutter test`.
- Test data: put workouts into a state with the client endpoints once they exist (Task 5 on); before that, and for coach-side tests, use `JdbcTemplate`. Set a client's timezone with `JdbcTemplate` on `app_user.timezone`.

## Review Focus

1. **Midnight in the client's zone.** Clock `2026-11-16T22:30:00Z`, client `Europe/Bucharest`: today is 17 Nov, so a workout dated 17 Nov can be started and one dated 16 Nov is `missed`; with a UTC client the 17 Nov workout answers `WORKOUT_NOT_STARTED_YET`. Pinned by `startUsesClientTimezone` and `missedUsesClientTimezone` (Task 4/5).
2. **Coach edits after the client opened the preview.** The coach's content save recreates set rows, so set ids in a stale preview are gone. `start` returns fresh content and the app uses that response for the logging view, never the preview's set ids. Pinned by `startReturnsCurrentSetIds` (Task 5) and `loggingUsesStartResponse` (Task 9).
3. **Relationship paused mid-workout.** An `IN_PROGRESS` workout: after the coach pauses, tick / finish / cancel answer `RELATIONSHIP_NOT_ACTIVE` and `GET` still works with `canAct = false`; after resume, logging continues with the earlier ticks intact. Pinned by `pausedMidWorkoutBlocksThenResumes` (Task 5).
4. **Coach acts on a stale screen.** The client started the workout; the coach's open editor saves, deletes or re-times → 409 `WORKOUT_NOT_PLANNED`, nothing changes, the editor shows "The client already started this workout" and switches to the results view on reload. Pinned by `coachCannotChangeStartedBooking` (Task 3) and `staleEditorShowsNotPlanned` (Task 10).
5. **A failed tick.** The `PUT` fails (network or 409): the checkbox and values revert to the server state and a snackbar shows the error; progress "x/y" does not count it. Pinned by `failedTickReverts` (Task 9).

---

### Task 1: API contract and generated client

**Files:**
- Modify: `docs/api/openapi.yaml`
- Regenerate: `app/lib/core/api/generated/`
- Modify: `app/test/support/fixtures.dart`

**Interfaces:**
- Produces (OpenAPI schema names = Java record names in `workout/dto/`):
  - `ClientWorkoutSummary`: `id` uuid, `name`, `scheduledDate` date, `startTime` (`HH:mm`, nullable), `durationMinutes` (nullable), `status` (`WorkoutStatus`), `missed` bool, `planName` (nullable), `exerciseCount`, `setCount`, `doneSetCount` int, `perceivedExertion` (nullable), `rating` (nullable). All required (nullable ones as `[type, 'null']`).
  - `ClientTodayResponse`: `inProgress` (`ClientWorkoutSummary`, nullable), `today`, `missed` (arrays of `ClientWorkoutSummary`), `canAct` bool (relationship ACTIVE; drives the home banner).
  - `ClientWorkoutPage`: `items`, `page`, `size`, `totalItems` (int64), `totalPages` (shape of `WorkoutListPage`).
  - `ClientWorkoutSetResponse`: `id`, `setNumber`, `setType`, `plannedReps`, `plannedWeightKg?`, `plannedRpe?`, `done`, `actualReps?`, `actualWeightKg?`, `actualRpe?`, `completedAt?`.
  - `LastTimeSet`: `reps`, `weightKg?`, `rpe?`; `LastTime`: `date` (date), `sets` (`LastTimeSet[]`).
  - `ClientWorkoutExerciseResponse`: `id`, `exerciseId`, `exerciseName`, `position`, `supersetGroup?`, `restSeconds?`, `coachNotes?`, `lastTime?` (`LastTime`), `sets` (`ClientWorkoutSetResponse[]`).
  - `ClientWorkoutResponse`: all `ClientWorkoutSummary` fields + `description?`, `startedAt?`, `completedAt?`, `clientNotes?`, `canAct` bool, `exercises`.
  - Requests: `SkipWorkoutRequest {reason?}`, `LogSetRequest {done (required), actualReps?, actualWeightKg?, actualRpe?}`, `FinishWorkoutRequest {perceivedExertion?, rating?, comment?}`, `RateWorkoutRequest {rating (required)}`.
  - Operations (tag `client-workouts`): `getClientToday` `GET /me/workouts/today`; `listClientUpcoming` `GET /me/workouts/upcoming` and `listClientHistory` `GET /me/workouts/history` (query `page` ≥ 0, `size` 1–100 default 20 → `ClientWorkoutPage`); `getClientWorkout` `GET /me/workouts/{id}`; `startClientWorkout`, `cancelClientWorkout`, `skipClientWorkout` (body `SkipWorkoutRequest`), `finishClientWorkout` (body `FinishWorkoutRequest`), `rateClientWorkout` (`/feedback`, body `RateWorkoutRequest`) all `POST` → 200 `ClientWorkoutResponse`; `logClientWorkoutSet` `PUT /me/workouts/{id}/sets/{setId}` (body `LogSetRequest`) → 200 `ClientWorkoutSetResponse`. Responses 400 / 403 / 404 / 409 with the codes from Global Constraints in descriptions.
  - Coach schemas gain (required, nullable unless stated): `WorkoutSet` + `actualReps`, `actualWeightKg`, `actualRpe`, `completedAt`; `ScheduledWorkout` and `PlanWorkout` + `startedAt`, `completedAt`, `clientNotes`, `perceivedExertion`, `rating`, `missed` (bool, not null); `CalendarEntry` and `PlanWorkoutSummary` + `missed` (bool, not null), `rating`.
  - Booking `PUT`/`DELETE` descriptions: `WORKOUT_COMPLETED` → `WORKOUT_NOT_PLANNED` (the workout is not PLANNED).
  - Fixtures: `clientWorkoutSummaryJson`, `clientTodayJson`, `clientWorkoutPageJson`, `clientWorkoutSetJson`, `clientWorkoutExerciseJson`, `clientWorkoutJson` (named params with defaults: status `PLANNED`, `missed` false, `canAct` true, one exercise with two sets); existing `workoutSetJson`, `scheduledWorkoutJson`, `planWorkoutJson`, `calendarEntryJson`, `planWorkoutSummaryJson` gain the new fields (null / false defaults).

- [ ] **Step 1:** Edit `openapi.yaml` as above.
- [ ] **Step 2:** Regenerate; `cd app && flutter analyze` — fix hand-written call sites that build changed generated types (pass null / false), until clean.
- [ ] **Step 3:** Update fixtures; `cd app && flutter test` — expected PASS.
- [ ] **Step 4:** Commit `feat(api): client workouts contract`.

### Task 2: Schema, entities, feedback

**Files:**
- Create: `backend/src/main/resources/db/migration/V12__workout_execution.sql`
- Create: `backend/src/main/java/com/anafitlab/backend/workout/entity/Feedback.java`, `workout/repository/FeedbackRepository.java`
- Modify: `workout/entity/Workout.java`, `workout/entity/WorkoutSet.java`
- Test: `backend/src/test/java/com/anafitlab/backend/SchemaConstraintsTest.java`, `RepositoriesTest.java`

**Interfaces:**
- Produces: `Workout` getters/setters `startedAt` (Instant), `completedAt` (Instant), `clientNotes` (String), `perceivedExertion` (Integer); `WorkoutSet` `actualReps` (Integer), `actualWeightKg`, `actualRpe` (BigDecimal), `completedAt` (Instant), `boolean isDone()` (= `completedAt != null`); `Feedback(UUID workoutId, UUID clientId, UUID coachId, int rating, Instant createdAt)` with getters; `FeedbackRepository extends JpaRepository<Feedback, UUID>` with `Optional<Feedback> findByWorkoutId(UUID)`, `boolean existsByWorkoutId(UUID)`, `List<Feedback> findByWorkoutIdIn(Collection<UUID>)`.

- [ ] **Step 1: Failing schema tests** in `SchemaConstraintsTest`: `rejectsStartedAtOnPlannedWorkout`, `rejectsCompletedWorkoutWithoutCompletedAt`, `rejectsTickedSetWithoutActualReps`, `rejectsActualValuesOnUntickedSet`, `rejectsActualRpeOffHalfStep` (7.3), `rejectsFeedbackRatingSix`, `rejectsSecondFeedbackForWorkout` — each a `JdbcTemplate` insert/update asserting `DataIntegrityViolationException`; plus `acceptsCompletedWorkoutWithTickedSet` (valid combination passes).
- [ ] **Step 2:** Run `./mvnw test -Dtest=SchemaConstraintsTest` — FAIL (columns missing).
- [ ] **Step 3:** Write V12 (spec §3.1 verbatim), entity fields, `Feedback` + repository.
- [ ] **Step 4:** Run `./mvnw test -Dtest='SchemaConstraintsTest,RepositoriesTest'` — PASS (`ddl-auto=validate` proves the mappings).
- [ ] **Step 5:** Commit `feat(backend): workout execution schema and feedback`.

### Task 3: Coach changes only PLANNED workouts

**Files:**
- Modify: `workout/service/ScheduledWorkoutService.java` (`loadEditable`), `backend/src/main/resources/messages*.properties`, `app/lib/core/l10n/app_*.arb`, `app/lib/core/errors/error_messages.dart`, `app/lib/features/coach/workouts/library/workout_editor_page.dart:579`
- Test: `backend/src/test/java/com/anafitlab/backend/workout/ScheduledWorkoutTest.java`, `ClientPlanCalendarTest.java`, `ClientPlanLifecycleTest.java`

**Interfaces:**
- Produces: booking update / re-time / move / delete throw 409 `WORKOUT_NOT_PLANNED` for any status other than `PLANNED` (via `PlanWorkoutService.requirePlanned(workout)` after the write-access check).

- [ ] **Step 1: Failing tests:** `coachCannotChangeStartedBooking` (status set to `IN_PROGRESS` by JDBC → `PUT` and `DELETE` 409 `WORKOUT_NOT_PLANNED`, row unchanged), same for `SKIPPED` and `COMPLETED` (rename the existing completed-booking test's expected code); `endPlanKeepsInProgressWorkout` (client-plan workout dated today `IN_PROGRESS` survives End; a `PLANNED` one from today is deleted); `changeStartRefusedWithSkippedWorkout` → 409 `PLAN_HAS_HISTORY`.
- [ ] **Step 2:** Run those tests — the booking ones FAIL.
- [ ] **Step 3:** Change `loadEditable`; replace `WORKOUT_COMPLETED` in messages, arb, `error_messages.dart` and `workout_editor_page.dart` with `WORKOUT_NOT_PLANNED` (en: "The client already started or finished this workout, so it can't be changed." / ro: "Clientul a început sau a terminat deja acest antrenament, deci nu mai poate fi modificat.").
- [ ] **Step 4:** `./mvnw test -Dtest='ScheduledWorkoutTest,ClientPlan*Test'` PASS; `cd app && flutter analyze && flutter test` PASS.
- [ ] **Step 5:** Commit `feat: coach changes only planned workouts`.

### Task 4: Client reads

**Files:**
- Create: `workout/service/WorkoutTransitions.java`, `workout/service/ClientWorkoutService.java`, `workout/repository/ClientWorkoutQuery.java`, `workout/controller/ClientWorkoutController.java`, DTO records from Task 1 in `workout/dto/`
- Modify: `common/security/SecurityConfig.java`, `workout/repository/WorkoutRepository.java`
- Test: `backend/src/test/java/com/anafitlab/backend/workout/WorkoutTransitionsTest.java`, `ClientWorkoutListTest.java`, `LastTimeTest.java`

**Interfaces:**
- Produces:
  - `WorkoutTransitions` (final, static): `enum Action { START, CANCEL, SKIP, LOG_SET, FINISH, RATE }`; `static WorkoutStatus next(WorkoutStatus from, Action action)` (START: PLANNED→IN_PROGRESS; CANCEL: IN_PROGRESS→PLANNED; SKIP: PLANNED→SKIPPED; LOG_SET: IN_PROGRESS→IN_PROGRESS; FINISH: IN_PROGRESS→COMPLETED; RATE: COMPLETED→COMPLETED; else throws 409 `WORKOUT_STATUS_CONFLICT`); `static boolean missed(WorkoutStatus status, LocalDate scheduledDate, LocalDate today)`.
  - `ClientWorkoutQuery` (JDBC): `Optional<ClientWorkoutSummary> inProgress(UUID clientId, LocalDate today)`, `List<ClientWorkoutSummary> onDate(UUID clientId, LocalDate date, LocalDate today)`, `List<ClientWorkoutSummary> missed(UUID clientId, LocalDate from, LocalDate today)`, `ClientWorkoutPage upcoming(UUID clientId, LocalDate today, int page, int size)`, `ClientWorkoutPage history(UUID clientId, LocalDate today, int page, int size)`, `Map<UUID, LastTime> lastTime(UUID clientId, UUID excludeWorkoutId, Collection<UUID> exerciseIds)`. Summaries join `workout_plan` (name), `feedback` (rating) and count sets / ticked sets. Order: date, `start_time` nulls last, `created_at`; history: `coalesce(completed_at, updated_at)` desc, then date desc.
  - `ClientWorkoutService`: `ClientTodayResponse today(CurrentUser client)` (missed window `today − 14 ≤ date < today`; fills `canAct`), `ClientWorkoutPage upcoming(CurrentUser, int page, int size)`, `ClientWorkoutPage history(CurrentUser, int page, int size)`, `ClientWorkoutResponse get(CurrentUser, UUID id)`, and `ClientWorkoutResponse toResponse(Workout workout, LocalDate today, boolean canAct)` (used by Task 5). Exercise names resolved like `ScheduledWorkoutService` builds its `details` map. `canAct` = active relationship as in Global Constraints (non-locking read: `findCurrentByClientId`).
  - `WorkoutRepository`: `Optional<Workout> findByIdAndClientId(UUID id, UUID clientId)`, `Optional<Workout> findForUpdateByIdAndClientId(UUID id, UUID clientId)` (`@Lock(PESSIMISTIC_WRITE)`), `boolean existsByClientIdAndStatus(UUID clientId, WorkoutStatus status)`.
  - `ClientWorkoutController` `@RequestMapping("/me/workouts")`: the four `GET`s (actions added in Task 5).

- [ ] **Step 1: Failing unit test** `WorkoutTransitionsTest`: every allowed pair from the table above; `skipInProgressConflicts`, `finishPlannedConflicts`, `rateSkippedConflicts`, `anyActionOnSkippedConflicts`; `missed`: PLANNED yesterday true, PLANNED today false, COMPLETED yesterday false, IN_PROGRESS yesterday false.
- [ ] **Step 2: Failing integration tests** `ClientWorkoutListTest`: `todayListsInProgressTodayAndMissed` (in-progress from yesterday appears once as `inProgress`, not in `missed`); `missedWindowIs14Days` (dates today−14 in, today−15 out); `missedUsesClientTimezone` (Review Focus 1); `upcomingPagedByDateThenTime`; `historyNewestFirstWithStatusEffortAndRating`; `onlyOwnWorkouts` (other client's id → 404 `WORKOUT_NOT_FOUND`; library and template workouts never listed); `coachAndAdminForbidden` (403 on `/me/workouts/today`); `readsWorkWhenPausedOrEnded` (`canAct` false on `today` and on the detail). `LastTimeTest`: `lastTimeFromLatestCompleted`, `lastTimeIgnoresUntickedSkippedOtherClientsAndCurrent`, `noLastTimeWhenNeverDone` (field null).
- [ ] **Step 3:** Run them — FAIL.
- [ ] **Step 4:** Implement; add `/me/workouts/**` → `hasRole("CLIENT")` before the generic `/me` rules. Check the `lastTime` query with `EXPLAIN` on a seeded DB; add an index in V12 only if it scans `workout` (V12 is not applied anywhere outside this branch yet).
- [ ] **Step 5:** `./mvnw test -Dtest='WorkoutTransitionsTest,ClientWorkoutListTest,LastTimeTest'` PASS.
- [ ] **Step 6:** Commit `feat(backend): client workout lists and detail`.

### Task 5: Client actions

**Files:**
- Create: `workout/service/WorkoutExecutionService.java`
- Modify: `workout/controller/ClientWorkoutController.java`, `messages*.properties` (7 new codes + `WORKOUT_SET_NOT_FOUND`)
- Test: `ClientWorkoutLifecycleTest.java`, `ClientWorkoutLoggingTest.java`, `ClientWorkoutFeedbackTest.java`

**Interfaces:**
- Consumes: `WorkoutTransitions`, `ClientWorkoutService.toResponse`, `FeedbackRepository`, `WorkoutRepository.findForUpdateByIdAndClientId`, `CoachClientRepository.findCurrentByClientIdForUpdate`, `ClientToday`.
- Produces: `WorkoutExecutionService`: `ClientWorkoutResponse start(CurrentUser, UUID id)`, `cancel(CurrentUser, UUID)`, `skip(CurrentUser, UUID, SkipWorkoutRequest)`, `finish(CurrentUser, UUID, FinishWorkoutRequest)`, `rate(CurrentUser, UUID, RateWorkoutRequest)`, `ClientWorkoutSetResponse logSet(CurrentUser, UUID id, UUID setId, LogSetRequest)`. Each: lock link, lock workout (404), relationship (`RELATIONSHIP_NOT_ACTIVE`), `WorkoutTransitions.next`, then the action's checks (spec §5.1), save, map. Feedback rows take `coach_id` from the workout. Controller endpoints from Task 1.

- [ ] **Step 1: Failing tests** `ClientWorkoutLifecycleTest`: `startSetsInProgressAndStartedAt`; `startFutureWorkoutConflicts` (`WORKOUT_NOT_STARTED_YET`); `startUsesClientTimezone` (Review Focus 1); `secondStartConflicts` (`ANOTHER_WORKOUT_IN_PROGRESS`); `startReturnsCurrentSetIds` (coach replaces content while PLANNED, start response set ids equal DB ids); `cancelOnlyWithoutTickedSets` (`SETS_LOGGED`, then untick and cancel → `PLANNED`, `startedAt` null); `skipStoresReasonAndIsFinal` (then start / skip / cancel → `WORKOUT_STATUS_CONFLICT`, coach `PUT` → `WORKOUT_NOT_PLANNED`); `skipFutureConflicts`; `finishNeedsTickedSet` (`NO_SETS_LOGGED`); `finishStoresEffortCommentRating` (`completedAt`, `perceivedExertion`, `clientNotes`, `feedback` row with coach id); `finishedWorkoutIsImmutable` (every client action → 409 except `rate` when unrated; coach `PUT`/`DELETE` → `WORKOUT_NOT_PLANNED`); `pausedOrEndedCannotAct` (`RELATIONSHIP_NOT_ACTIVE` for each action); `pausedMidWorkoutBlocksThenResumes` (Review Focus 3); `coachDeleteWaitsForClientStart` (`RowLockRace.run(dataSource, "SELECT 1 FROM workout WHERE id = ? FOR UPDATE", "UPDATE workout SET status = 'IN_PROGRESS', started_at = now() WHERE id = ?", id, coachDelete)`: the coach `DELETE` waits for the lock, then answers 409 `WORKOUT_NOT_PLANNED` and the row remains). `ClientWorkoutLoggingTest`: `tickStoresValuesAndCompletedAt`; `retickKeepsCompletedAt`; `untickClearsValues`; `tickNeedsActualReps` (400 field `actualReps`); `rangesValidated` (reps 101, kg 1000.01, rpe 7.3 → 400 with field names); `setOfAnotherWorkout404` (`WORKOUT_SET_NOT_FOUND`); `logOutsideInProgressConflicts`. `ClientWorkoutFeedbackTest`: `rateLaterOnce` (`ALREADY_RATED` second time; also when rated at finish); `rateNotOnSkippedOrInProgress` (`WORKOUT_STATUS_CONFLICT`); `ratingRange` (0 and 6 → 400 field `rating`).
- [ ] **Step 2:** Run — FAIL.
- [ ] **Step 3:** Implement service + controller; add message keys (en/ro) for the new codes.
- [ ] **Step 4:** `./mvnw test -Dtest='ClientWorkout*Test'` PASS.
- [ ] **Step 5:** Commit `feat(backend): client starts, logs, finishes, skips and rates workouts`.

### Task 6: Coach sees results

**Files:**
- Modify: `workout/dto/WorkoutSetResponse.java`, `ScheduledWorkoutResponse.java`, `PlanWorkoutResponse.java`, `CalendarEntry.java`, `PlanWorkoutSummary.java`; `workout/service/WorkoutContent.java` (set mapping), `ScheduledWorkoutService.java`, `PlanWorkoutService.java`, `CalendarService.java`, `WorkoutPlanService.java` (summaries); `workout/repository/CalendarQuery.java`, `WorkoutPlanQuery.java` (join `feedback` for rating)
- Test: `CalendarTest.java`, `ScheduledWorkoutTest.java`, `ClientPlanGridTest.java`, `OpenApiContractCoverageTest` (existing)

**Interfaces:**
- Produces: `WorkoutSetResponse(SetType setType, int reps, BigDecimal weightKg, BigDecimal rpe, Integer actualReps, BigDecimal actualWeightKg, BigDecimal actualRpe, Instant completedAt)`; `ScheduledWorkoutResponse` / `PlanWorkoutResponse` append `Instant startedAt, Instant completedAt, String clientNotes, Integer perceivedExertion, Integer rating, boolean missed`; `CalendarEntry` / `PlanWorkoutSummary` append `boolean missed, Integer rating`. `missed` via `WorkoutTransitions.missed` and `ClientToday.of` once per distinct client in a list; always false for templates.

- [ ] **Step 1: Failing tests:** `calendarShowsMissedAndRating` (PLANNED yesterday → `missed` true; completed + rated → `rating` 4); `bookingCarriesResults` (`GET` scheduled workout after the client finished via `/me` endpoints: actual values per set, `clientNotes`, `perceivedExertion`, `rating`); `planGridShowsMissedAndRating`; library and template responses have null actual fields.
- [ ] **Step 2:** Run — FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Full suite `cd backend && ./mvnw test` PASS (contract coverage included).
- [ ] **Step 5:** Commit `feat(backend): coach sees workout results`.

### Task 7: Client repository, shell and routing (app)

**Files:**
- Create: `app/lib/features/client/client_workouts_repository.dart`, `app/lib/features/client/client_shell.dart`
- Modify: `app/lib/core/routing/router.dart`, `app/lib/features/home/home_page.dart` (admin only), arb files
- Test: `app/test/features/client/client_shell_test.dart`, `client_workouts_repository_test.dart`, `app/test/core/routing/…` (existing router tests)

**Interfaces:**
- Produces:
  - `ClientWorkoutsRepository(Api api)`: `Future<ClientTodayResponse> today()`, `Future<ClientWorkoutPage> upcoming(int page)`, `history(int page)`, `Future<ClientWorkoutResponse> get(String id)`, `start(String id)`, `cancel(String id)`, `skip(String id, String? reason)`, `finish(String id, {int? effort, int? rating, String? comment})`, `rate(String id, int rating)`, `Future<ClientWorkoutSetResponse> logSet(String id, String setId, LogSetRequest body)`. Page size 20.
  - Providers: `clientWorkoutsRepositoryProvider`, `clientTodayProvider` (`FutureProvider.autoDispose`), `clientUpcomingProvider` / `clientHistoryProvider` (`.family<ClientWorkoutPage, int>`), `clientWorkoutProvider` (`.family<ClientWorkoutResponse, String>`).
  - `Routes.workouts = '/workouts'`, `Routes.workout(String id) => '/workouts/$id'`, `Routes.workoutsHistory = '/workouts?tab=history'`.
  - `ClientShell({required String location, required Widget child})`: `NavigationBar` below `coachSidebarBreakpoint` (840), `NavigationRail` at or above; destinations Home (`/home`), Workouts (`/workouts`), Profile (`/profile`); shows `PendingEmailBanner`. Strings: `clientNavHome` "Home" / "Acasă", `clientNavWorkouts` "Workouts" / "Antrenamente", `clientNavProfile` "Profile" / "Profil".
  - Router: a `ShellRoute` with `ClientShell` for `/home` (client → `ClientHomePage` placeholder until Task 8), `/workouts`, `/workouts/:id`, `/profile`; ADMIN on `/home` keeps `HomePage`; non-client on `/workouts…` → `/home`.

- [ ] **Step 1: Failing tests:** `bottomBarOnNarrow`, `railOnWide`, `tapsNavigate`; router: `clientHomeInShell`, `adminKeepsPlaceholderHome`, `coachRedirectedFromWorkouts`, `signedOutWorkoutsGoesToLogin`; repository: each call hits the right path and method (mock adapter, as in `client_profile_repository_test.dart`).
- [ ] **Step 2:** Run — FAIL.
- [ ] **Step 3:** Implement; `flutter gen-l10n`.
- [ ] **Step 4:** `flutter analyze && flutter test` PASS.
- [ ] **Step 5:** Commit `feat(app): client shell and workouts repository`.

### Task 8: Home and Workouts lists (app)

**Files:**
- Create: `app/lib/features/client/home/client_home_page.dart`, `app/lib/features/client/workouts/client_workouts_page.dart`, `app/lib/features/client/workouts/client_workout_card.dart`, `app/lib/features/client/workouts/skip_dialog.dart`
- Test: `app/test/features/client/client_home_page_test.dart`, `client_workouts_page_test.dart`

**Interfaces:**
- Consumes: Task 7 providers and repository.
- Produces: `ClientWorkoutCard({required ClientWorkoutSummary workout, List<Widget> actions})` (name, date or time, plan name, "N exercises", status chip incl. "Missed", stars if rated); `Future<bool> showSkipDialog(BuildContext, WidgetRef, String workoutId)` (optional reason ≤ 2000, calls `skip`, invalidates `clientTodayProvider`, `clientHistoryProvider`, `clientWorkoutProvider(id)`; returns true when skipped).
- Home: in-progress card "Continue" ("x/y sets"); Today (Start → `start` then `go(Routes.workout(id))`; View when done/skipped); Missed (Do it now = start, Skip = dialog); empty state; when `ClientTodayResponse.canAct` is false: `clientNotActiveBanner` and no Start / Do it now / Skip (only View).
- Strings (en / ro): `clientHomeInProgress` "In progress" / "În desfășurare", `clientContinue` "Continue" / "Continuă", `clientSetsProgress` "{done}/{total} sets" / "{done}/{total} seturi", `clientToday` "Today" / "Azi", `clientMissed` "Missed" / "Ratat", `clientStart` "Start" / "Începe", `clientDoItNow` "Do it now" / "Fă-l acum", `clientSkip` "Skip" / "Omite", `clientView` "View" / "Vezi", `clientNothingToday` "No workout today. Rest well!" / "Niciun antrenament azi. Odihnește-te!", `clientNotActiveBanner` "Your coaching is paused or ended, so your workouts are view-only." / "Colaborarea cu coach-ul este pusă pe pauză sau încheiată, deci antrenamentele sunt doar pentru vizualizare.", `clientUpcoming` "Upcoming" / "Viitoare", `clientHistory` "History" / "Istoric", `clientSkipTitle` "Skip this workout?" / "Omiți acest antrenament?", `clientSkipReason` "Reason (optional)" / "Motiv (opțional)", `workoutStatusMissed` "Missed" / "Ratat".

- [ ] **Step 1: Failing tests:** home `showsInProgressFirst`, `startOpensWorkout`, `missedHasDoItNowAndSkip`, `skipDialogSendsReason`, `notActiveHidesActionsAndShowsBanner`, `emptyToday`; lists `upcomingTabDefault`, `historyTabFromUrl`, `historyShowsStatusEffortStars`, `loadsNextPage`.
- [ ] **Step 2:** Run — FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** `flutter analyze && flutter test` PASS.
- [ ] **Step 5:** Commit `feat(app): client home and workout lists`.

### Task 9: Workout page (app)

**Files:**
- Create: `app/lib/features/client/workouts/client_workout_page.dart`, `set_log_row.dart`, `finish_dialog.dart`, `rate_dialog.dart`; `app/lib/features/workout_results/workout_results.dart`, `workout_results_view.dart`
- Test: `app/test/features/client/client_workout_page_test.dart`, `app/test/features/workout_results/workout_results_view_test.dart`

**Interfaces:**
- Produces:
  - `WorkoutResults` (immutable view model): `status`, `perceivedExertion?`, `clientNotes?`, `rating?`, `exercises: List<ResultExercise(name, List<ResultSet(setType, plannedReps, plannedWeightKg?, plannedRpe?, done, actualReps?, actualWeightKg?, actualRpe?)>)>`; factories `WorkoutResults.fromClient(ClientWorkoutResponse)`, `WorkoutResults.fromScheduled(ScheduledWorkout, String Function(String exerciseId) name)`, `WorkoutResults.fromPlan(PlanWorkout, …)` (same signature).
  - `WorkoutResultsView({required WorkoutResults results})`: per set "planned → actual", unticked = "Not done", effort, note (label "Skip reason" when SKIPPED), stars.
  - `ClientWorkoutPage({required String id})`: by status as spec §6.1; after `start` it replaces the provider state with the start response (Review Focus 2). `SetLogRow`: fields pre-filled from actual or planned values, checkbox; tick → `logSet(done: true, …)`, untick → `logSet(done: false)`; on error revert + snackbar (Review Focus 5); editing a ticked row saves on blur.
  - `Future<void> showFinishDialog(...)` (effort chips 1–10, `StarRating` 1–5, comment; with no ticked set shows `clientFinishNoSets` and a Skip button calling `cancel` then `showSkipDialog`); `showRateDialog` (stars only).
- Strings (en / ro): `clientFinish` "Finish" / "Finalizează", `clientCancelWorkout` "Cancel workout" / "Anulează antrenamentul", `clientRest` "Rest {seconds} s" / "Pauză {seconds} s", `clientLastTime` "Last time: {sets}" / "Data trecută: {sets}", `clientEffort` "How hard was it? (1–10)" / "Cât de greu a fost? (1–10)", `clientRating` "Rate this workout" / "Evaluează antrenamentul", `clientComment` "Note for your coach (optional)" / "Notă pentru coach (opțional)", `clientFinishNoSets` "You haven't ticked any set. Skip the workout instead?" / "Nu ai bifat niciun set. Vrei să omiți antrenamentul?", `clientRate` "Rate" / "Evaluează", `resultsNotDone` "Not done" / "Neefectuat", `resultsSkipReason` "Skip reason" / "Motivul omiterii", `resultsNote` "Client note" / "Nota clientului", `resultsEffort` "Effort {value}/10" / "Efort {value}/10", `clientFutureWorkout` "You can start this workout on its day." / "Poți începe acest antrenament în ziua lui.".

- [ ] **Step 1: Failing tests:** `previewHasStartAndSkip`, `futurePreviewHasNoActions`, `loggingUsesStartResponse`, `tickSavesSet`, `failedTickReverts`, `editTickedSavesOnBlur`, `lastTimeShown`, `progressCountsTicked`, `cancelOnlyWithoutTicks`, `finishWithEffortStarsComment`, `finishWithoutStarsThenRate`, `finishWithNoSetsOffersSkip`, `completedShowsResults`, `skippedShowsReason`; results view: `notDoneForUnticked`, `plannedVsActual`.
- [ ] **Step 2:** Run — FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** `flutter analyze && flutter test` PASS.
- [ ] **Step 5:** Commit `feat(app): client workout logging page`.

### Task 10: Coach sees results (app)

**Files:**
- Modify: `app/lib/features/coach/workouts/calendar/booking_tile.dart`, `booking_header.dart`, `app/lib/features/coach/workouts/plans/plan_workout_card.dart`, `app/lib/features/coach/workouts/library/workout_editor_page.dart`, arb files
- Test: existing calendar / plan / editor tests under `app/test/features/coach/workouts/`

**Interfaces:**
- Consumes: `WorkoutResults.fromScheduled` / `fromPlan`, `WorkoutResultsView`.
- Produces: `enum BookingLock { paused, planEnded, notPlanned }` (`completed` merged into `notPlanned`); `notPlanned` banner text by status: `bookingCompletedBanner` (existing), `bookingSkippedBanner` "The client skipped this workout." / "Clientul a omis acest antrenament.", `bookingInProgressBanner` "The client is doing this workout now." / "Clientul face acest antrenament acum.". In the editor, `notPlanned` renders `WorkoutResultsView` instead of the locked form; edit / move / time / delete hidden. Tiles and cards: `missed` → muted style with warning outline and `workoutStatusMissed`; `rating` → small stars.

- [ ] **Step 1: Failing tests:** `missedTileStyle`, `completedTileShowsStars`, `planCardMissedAndStars`, `completedBookingShowsResults`, `skippedBookingShowsReason`, `inProgressBookingShowsLoggedSets`, `staleEditorShowsNotPlanned` (save answers 409 `WORKOUT_NOT_PLANNED` → message shown, reload shows results).
- [ ] **Step 2:** Run — FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** `flutter analyze && flutter test` PASS; `cd backend && ./mvnw test` PASS.
- [ ] **Step 5:** Commit `feat(app): coach sees client workout results`.

### Task 11: Verification

- [x] Run backend, app and the full test suites; the user checks the flows in the browser (client: start, tick, fail a tick offline, finish with / without stars, rate later, skip, missed; coach: calendar statuses, results view, stale editor; paused client view-only).
- [x] Append "Verification (date)" notes to this plan, commit `docs: client workouts verification notes`; delete `.superpowers/sdd/2026-11-08-client-workouts` if used; merge only with the user's consent.

## Verification (2026-11-09)

- Backend `./mvnw test`: 570 tests, 0 failures (Testcontainers, Postgres 17). App `flutter analyze` clean, `flutter test` 706 passed.
- Final whole-branch review: two Important findings fixed and re-reviewed — coach plan change-start / delete plan / delete week now lock the plan's workouts before the status check (83ed89e, race tests for all three plus a parallel-start test); client Home `today` / `missed` list only the current coach's workouts (d6e807a).
- Browser check by the user: client logging (start, tick sets, finish) and the coach's calendar / results views confirmed working.
- Open for the user: whether Upcoming / History should also hide an earlier coach's workouts (now read-only there); adding the "earlier coach's IN_PROGRESS stays frozen" rule to domain-model decision #40.
- Deferred minors (not blocking): a failed action's 409 does not refresh the lists; missed outline shares the in-progress accent colour; hour-grid block not muted when missed; invalid decimal input ("62..5") saves null; maxLength counts graphemes vs the server's UTF-16.
