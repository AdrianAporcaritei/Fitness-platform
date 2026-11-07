# Workout Plans (3b-2) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Coaches build plan templates: a weeks × Mon–Sun grid holding editable copies of library workouts.

**Architecture:** A new `workout_plan` table; plan workouts are ordinary `workout` rows with `workout_plan_id` + `day_index` (V10). Two services: `WorkoutPlanService` (plan CRUD, duplicate, weeks) and `PlanWorkoutService` (copies in cells); every grid action is its own endpoint returning the updated plan. In the app, a new `plans/` feature folder (repository, list page, plan page with a wide grid and a narrow list) plus a `PlanTarget` for the existing workout editor.

**Tech Stack:** Java 21, Spring Boot 4.1.1, Spring Data JPA + JDBC, Flyway, Testcontainers; Flutter, Riverpod, go_router, generated client (swagger_parser + freezed).

**Spec:** `docs/superpowers/specs/2026-11-05-workout-plans-design.md` (decisions P1–P7). Domain model v0.13, decision #38.

## Global Constraints

- Branch `feature/workout-plans` (from `feature/workout-times` 4ff4fe4 + spec commit c6c71c5). Next migration is `V10__workout_plan.sql`.
- `docs/api/openapi.yaml` changes before code; regenerate with `cd app && dart run swagger_parser && dart run build_runner build -d`. Never hand-edit `app/lib/core/api/generated/` or `app/lib/core/l10n/app_localizations*.dart` (`flutter gen-l10n` regenerates them from `app_en.arb` / `app_ro.arb`).
- `day_index` = (week − 1) × 7 + weekday, weekday 0 = Monday … 6 = Sunday; week is 1-based on the wire (`/weeks/{week}`), `dayIndex` 0-based.
- Limits: `weeks` 1–52; at most 5 workouts per day; `0 ≤ dayIndex < weeks × 7`.
- Order within a day: `created_at`, then `id`. Copies made by duplicate week / duplicate plan keep their source order; a moved workout gets `created_at = now` (goes last).
- Errors: 404 `WORKOUT_PLAN_NOT_FOUND` (plan not the coach's, or `week` outside `1 … weeks`); 404 `WORKOUT_NOT_FOUND` (`workoutId` not in that plan, `libraryWorkoutId` not one of the coach's library workouts); 400 `VALIDATION_FAILED` field `dayIndex` `REQUIRED` / `OUT_OF_RANGE`, `libraryWorkoutId` `REQUIRED`, `name` `REQUIRED` / `TOO_LONG`, `description` `TOO_LONG` (≤ 2000); 409 `PLAN_DAY_FULL`, `PLAN_MAX_WEEKS`, `PLAN_LAST_WEEK`.
- Library endpoints (`/coach/workouts…`) and booking from the library never see plan copies; plan endpoints never see library workouts or bookings.
- Every plan action updates `workout_plan.updated_at`.
- App routes live under the Workouts section so the sidebar item stays selected: `/coach/workouts/plans`, `/coach/workouts/plans/:id`, `/coach/workouts/plans/:id/workouts/:workoutId` (the spec's `/coach/plans` is shortened there; this follows the existing `/coach/workouts/library` pattern).
- Wide/narrow breakpoint 700 px. Weeks start Monday.
- Every new UI string in `app_en.arb` and `app_ro.arb`. No new dependencies.
- Backend tests `cd backend && ./mvnw test`; app `cd app && flutter analyze` (clean) and `flutter test`.

## Review Focus

1. **Deleting the last week vs a middle week.** Deleting week `weeks` must not shift anything; deleting week 2 of 4 must move weeks 3–4 down by exactly 7 and leave week 1 untouched. Pinned by `deleteMiddleWeekShiftsLaterWeeks` and `deleteLastWeekShiftsNothing` (Task 5).
2. **Library workout deleted or edited after it was copied into a plan.** The copy must stay, unchanged, and still open in the editor. Pinned by `copySurvivesLibraryEditAndDelete` (Task 4).
3. **Order after duplicate week / duplicate plan.** Three workouts on one Monday must come back in the same order in the new week and in the copied plan (copies created in one transaction must not tie on `created_at`). Pinned by `duplicateWeekKeepsOrder` (Task 5) and `duplicateCopiesEverythingInOrder` (Task 3).
4. **Stale ids across plans.** A workout id from plan A used under plan B's URL, and a plan copy's id used as `libraryWorkoutId` or on `/coach/workouts/{id}`, must all answer 404. Pinned by `planWorkoutIdsAreScopedToTheirPlan` (Task 4) and `libraryNeverSeesPlanCopies` (Task 2).
5. **Shrinking a plan under a workout's feet.** Moving or adding into a day of a week that was just deleted (stale page) must be 400 `OUT_OF_RANGE`, not a 500 or a CHECK violation. Pinned by `dayIndexBeyondWeeksIsOutOfRange` (Task 4).

---

### Task 1: API contract and generated client

**Files:**
- Modify: `docs/api/openapi.yaml` (new tag `workout-plans`, paths under `/coach/workout-plans`, schemas below)
- Regenerate: `app/lib/core/api/generated/`
- Modify: `app/test/support/fixtures.dart`

**Interfaces:**
- Produces (OpenAPI schemas; Java DTO names in brackets for Task 3/4):
  - `WorkoutPlanRequest` [`WorkoutPlanRequest`]: `name` (string, 1–120, required), `description` (`[string, 'null']`, ≤ 2000).
  - `WorkoutPlanSummary` [`WorkoutPlanSummary`]: `id`, `name`, `description` (nullable), `weeks`, `workoutCount`, `updatedAt` — all required.
  - `WorkoutPlanPage` [`WorkoutPlanPage`]: `items`, `page`, `size`, `totalItems`, `totalPages` (same shape as `WorkoutListPage`).
  - `PlanWorkoutSummary` [`PlanWorkoutSummary`]: `id`, `name`, `dayIndex`, `exerciseCount`.
  - `WorkoutPlan` [`WorkoutPlanResponse`]: `id`, `name`, `description` (nullable), `weeks`, `createdAt`, `updatedAt`, `workouts` (array of `PlanWorkoutSummary`, ordered by `dayIndex`, `createdAt`, `id`).
  - `AddPlanWorkoutRequest`: `libraryWorkoutId` (uuid), `dayIndex` (integer ≥ 0) — both required.
  - `MovePlanWorkoutRequest`: `dayIndex` (integer ≥ 0, required).
  - `PlanWorkout` [`PlanWorkoutResponse`]: all `Workout` properties plus `planId`, `planName`, `dayIndex` (required).
  - Paths and operationIds: `GET/POST /coach/workout-plans` (`listWorkoutPlans` with `q`, `page`, `size` like `listWorkouts`; `createWorkoutPlan` 201), `GET/PUT/DELETE /coach/workout-plans/{id}` (`getWorkoutPlan`, `updateWorkoutPlan`, `deleteWorkoutPlan` 204), `POST …/{id}/duplicate` (`duplicateWorkoutPlan` 201), `POST …/{id}/workouts` (`addPlanWorkout` 201 → `WorkoutPlan`), `GET/PUT/DELETE …/{id}/workouts/{workoutId}` (`getPlanWorkout`, `updatePlanWorkout` with body `WorkoutRequest` → `PlanWorkout`, `removePlanWorkout` → `WorkoutPlan` 200), `POST …/{id}/workouts/{workoutId}/move` (`movePlanWorkout` → `WorkoutPlan`), `POST …/{id}/weeks` (`addPlanWeek` → `WorkoutPlan`), `POST …/{id}/weeks/{week}/duplicate` (`duplicatePlanWeek`), `DELETE …/{id}/weeks/{week}` (`deletePlanWeek` → `WorkoutPlan` 200). `week` is an integer path parameter, minimum 1.
  - Error descriptions per operation from Global Constraints. List ordering: `updatedAt` desc, then `id`.
  - Library descriptions (`/coach/workouts…`, `POST /coach/scheduled-workouts`) say plan copies are not library workouts (404).
  - Test fixtures in `fixtures.dart`: `workoutPlanJson({id, name, description, weeks = 1, workouts = const []})`, `planWorkoutSummaryJson({id, name, dayIndex = 0, exerciseCount = 1})`, `workoutPlanSummaryJson({…, weeks, workoutCount})`, `workoutPlanPageJson({items})`, `planWorkoutJson({…workoutJson fields, planId, planName, dayIndex})`.

- [ ] **Step 1:** Edit `openapi.yaml` as above.
- [ ] **Step 2:** Regenerate; check `ApiClient.openapi` has the 14 new methods and `dayIndex` / `weeks` are `int`.
- [ ] **Step 3:** Add the fixtures.
- [ ] **Step 4:** `cd app && flutter analyze` → clean; `flutter test` → all pass. `cd backend && ./mvnw test -Dtest=OpenApiContractServedTest` → pass. `OpenApiContractCoverageTest` checks code ↔ contract both ways, so it fails for the not-yet-implemented plan paths from here until the end of Task 5; Tasks 2–4 run the suite excluding it (`./mvnw test -Dtest='!OpenApiContractCoverageTest'`), and Task 5 must leave it green.
- [ ] **Step 5: Commit** `docs(api): workout plans` and `chore(app): regenerate API client for workout plans`.

---

### Task 2: Schema, entities and library isolation

**Files:**
- Create: `backend/src/main/resources/db/migration/V10__workout_plan.sql` (SQL exactly as spec §3.1)
- Create: `backend/src/main/java/com/anafitlab/backend/workout/entity/WorkoutPlan.java`, `workout/repository/WorkoutPlanRepository.java`
- Modify: `workout/entity/Workout.java`, `workout/repository/WorkoutRepository.java`, `workout/repository/WorkoutListQuery.java`, `workout/service/WorkoutService.java`, `workout/service/ScheduledWorkoutService.java`
- Test: `backend/src/test/java/com/anafitlab/backend/SchemaConstraintsTest.java`, `workout/WorkoutLibraryTest.java`, `workout/ScheduledWorkoutTest.java`

**Interfaces:**
- Produces:
  - `WorkoutPlan` entity: `UUID id`, `UUID coachId`, `String name`, `String description`, `int weeks` (smallint, default 1), `Instant createdAt` (`@CreationTimestamp`), `Instant updatedAt` (`@UpdateTimestamp`), `void touch()` (same semantics as `Workout.touch()`); getters/setters for the mutable fields.
  - `WorkoutPlanRepository extends JpaRepository<WorkoutPlan, UUID>`: `Optional<WorkoutPlan> findByIdAndCoachId(UUID id, UUID coachId)`; `@Lock(PESSIMISTIC_WRITE) Optional<WorkoutPlan> findForUpdateByIdAndCoachId(UUID id, UUID coachId)`.
  - `Workout`: `UUID workoutPlanId`, `Integer dayIndex` with getters/setters; `void setCreatedAt(Instant)`. Replace `@CreationTimestamp` on `createdAt` with a `@PrePersist` that sets it to `Instant.now()` only when null, so plan code can give copies distinct, ordered timestamps (Hibernate's `@CreationTimestamp` overwrites any value set before insert).
  - `WorkoutRepository` library lookups become JPQL queries that also require `workoutPlanId IS NULL`: `Optional<Workout> findLibrary(UUID id, UUID coachId)` and `@Lock(PESSIMISTIC_WRITE) Optional<Workout> findLibraryForUpdate(UUID id, UUID coachId)` (`WHERE w.id = :id AND w.coachId = :coachId AND w.clientId IS NULL AND w.workoutPlanId IS NULL`). The two `…ClientIdIsNull` methods are removed; every caller (`WorkoutService.load/loadForUpdate`, `ScheduledWorkoutService.book`) uses the new ones.
  - `WorkoutListQuery`: `AND w.workout_plan_id IS NULL` in the WHERE.

- [ ] **Step 1: Write failing tests**
  - `SchemaConstraintsTest`: `workoutPlanWeeksRange` (insert plan with `weeks` 0 and 53 → `DataIntegrityViolationException`; 1 and 52 ok); `planWorkoutNeedsDayAndViceVersa` (plan without `day_index`, `day_index` without plan → violation); `dayIndexRange` (364 → violation, 363 ok); `planWorkoutCannotBeBooking` (plan workout with `client_id` + `scheduled_date` → violation); `deletingPlanDeletesItsWorkouts`; `deletingCoachDeletesPlansAndCopies` (coach with a plan whose copy uses the coach's own exercise → delete succeeds, no rows left).
  - `WorkoutLibraryTest.libraryNeverSeesPlanCopies`: insert a plan + a copy via SQL; `GET /coach/workouts` does not list it; `GET`, `PUT`, `DELETE`, `POST …/duplicate` on its id → 404 `WORKOUT_NOT_FOUND`.
  - `ScheduledWorkoutTest.cannotBookAPlanCopy`: `POST /coach/scheduled-workouts` with the copy's id as `workoutId` → 404.
- [ ] **Step 2:** Run them → schema tests fail (no table), isolation tests fail (copy visible / bookable).
- [ ] **Step 3:** Migration, entity, repository and caller changes as above.
- [ ] **Step 4:** `./mvnw test -Dtest='!OpenApiContractCoverageTest'` → all pass (existing library, booking and calendar tests unchanged).
- [ ] **Step 5: Commit** `feat(backend): workout plan table and library isolation`.

---

### Task 3: Plan CRUD, list and duplicate

**Files:**
- Create: `workout/dto/WorkoutPlanRequest.java`, `WorkoutPlanResponse.java`, `WorkoutPlanSummary.java`, `WorkoutPlanPage.java`, `PlanWorkoutSummary.java`; `workout/repository/WorkoutPlanQuery.java`; `workout/service/WorkoutPlanService.java`; `workout/controller/WorkoutPlanController.java`
- Modify: `workout/repository/WorkoutRepository.java`
- Test: `backend/src/test/java/com/anafitlab/backend/workout/WorkoutPlanTest.java`

**Interfaces:**
- Consumes: Task 2 entities/repositories; `DuplicateNames.copyOf`, `WorkoutContent.copyContent`.
- Produces:
  - `WorkoutPlanRequest(String name, String description)` — `@NotBlank(message="REQUIRED") @Size(max=120, message="TOO_LONG") name`, `@Size(max=2000, message="TOO_LONG") description`; compact constructor strips both, blank description → null (same as `WorkoutRequest`).
  - `WorkoutPlanQuery` (JDBC, like `WorkoutListQuery`): `Result list(UUID coachId, String search, int page, int size)` with rows `(id, name, description, weeks, workoutCount, updatedAt)` ordered `updated_at DESC, id`; `List<PlanWorkoutRow> workouts(UUID planId)` with `(id, name, dayIndex, exerciseCount)` ordered `day_index, created_at, id`.
  - `WorkoutRepository.findByWorkoutPlanIdOrderByDayIndexAscCreatedAtAscIdAsc(UUID planId)` (full entities, for copying).
  - `WorkoutPlanService` (all take `CurrentUser coach`): `WorkoutPlanPage list(coach, String q, int page, int size)`, `WorkoutPlanResponse create(coach, WorkoutPlanRequest)`, `WorkoutPlanResponse get(coach, UUID id)`, `WorkoutPlanResponse update(coach, UUID id, WorkoutPlanRequest)`, `void delete(coach, UUID id)`, `WorkoutPlanResponse duplicate(coach, UUID id)`; package-visible helpers used by Tasks 4–5: `WorkoutPlan loadForUpdate(CurrentUser coach, UUID id)` (404 `WORKOUT_PLAN_NOT_FOUND`), `WorkoutPlanResponse response(WorkoutPlan plan)` (plan fields + `WorkoutPlanQuery.workouts`), and `Workout copyInto(Workout source, WorkoutPlan plan, int dayIndex, Instant createdAt)` (new `workout` row: plan's coach, name/description/content copied, `client_id` null, given `createdAt`; not yet saved).
  - Duplicate: new plan "`DuplicateNames.copyOf(name)`", same description and weeks; every source workout copied with the same `dayIndex` and `createdAt = now + i µs` in source order (`i` = position in the ordered list).
  - Controller under `/coach/workout-plans`, list params validated like `WorkoutController.list`.

- [ ] **Step 1: Write failing tests** in `WorkoutPlanTest` (same helpers as `WorkoutLibraryTest`; a helper `addCopy(planId, libraryId, dayIndex)` may insert via SQL until Task 4 exists):
  - `createReturnsOneEmptyWeek` (201, `weeks` 1, `workouts` [], timestamps present); `nameRequiredAndLength` (blank → `name` `REQUIRED`; 121 chars → `TOO_LONG`; description 2001 → `TOO_LONG`).
  - `listSearchesAndSortsByLastEdited` (three plans, update the oldest → first; `q` matches case-insensitively; `workoutCount` correct; another coach's plans absent).
  - `getAndUpdate` (PUT changes name/description, bumps `updatedAt`).
  - `otherCoachGets404` on GET/PUT/DELETE/duplicate (`WORKOUT_PLAN_NOT_FOUND`); `clientAndAnonymousRejected` (403 / 401 as for the library).
  - `deleteRemovesPlanAndCopies` (workout rows gone; library source untouched).
  - `duplicateCopiesEverythingInOrder` (plan with weeks 2, three copies on day 0 and one on day 8 → new plan "X (copy)", weeks 2, same names in the same order and days, all workout/exercise/set ids new; editing the duplicate leaves the source).
- [ ] **Step 2:** Run → fail (404 on unknown path).
- [ ] **Step 3:** Implement DTOs, query, service, controller.
- [ ] **Step 4:** `./mvnw test -Dtest='!OpenApiContractCoverageTest'` → all pass.
- [ ] **Step 5: Commit** `feat(backend): workout plan CRUD, list and duplicate`.

---

### Task 4: Workouts in a plan

**Files:**
- Create: `workout/util/PlanDays.java`; `workout/dto/AddPlanWorkoutRequest.java`, `MovePlanWorkoutRequest.java`, `PlanWorkoutResponse.java`; `workout/service/PlanWorkoutService.java`
- Modify: `workout/controller/WorkoutPlanController.java`, `workout/repository/WorkoutRepository.java`
- Test: `backend/src/test/java/com/anafitlab/backend/workout/PlanDaysTest.java` (unit), `PlanWorkoutTest.java`

**Interfaces:**
- Consumes: `WorkoutPlanService.loadForUpdate/response/copyInto`; `WorkoutContentValidator`, `WorkoutContent` (same save sequence as `WorkoutService.update`).
- Produces:
  - `PlanDays`: `static final int DAYS_PER_WEEK = 7, MAX_WEEKS = 52, MAX_PER_DAY = 5`; `static int week(int dayIndex)` (1-based); `static int weekday(int dayIndex)` (0 = Mon); `static int firstDay(int week)`; `static boolean inRange(int dayIndex, int weeks)`.
  - `AddPlanWorkoutRequest(@NotNull(message="REQUIRED") UUID libraryWorkoutId, @NotNull(message="REQUIRED") Integer dayIndex)`; `MovePlanWorkoutRequest(@NotNull(message="REQUIRED") Integer dayIndex)`.
  - `PlanWorkoutResponse(UUID id, String name, String description, List<WorkoutExerciseResponse> exercises, Instant createdAt, Instant updatedAt, UUID planId, String planName, int dayIndex)`.
  - `WorkoutRepository`: `Optional<Workout> findByIdAndWorkoutPlanId(UUID id, UUID planId)`, `@Lock(PESSIMISTIC_WRITE) findForUpdateByIdAndWorkoutPlanId(…)`, `long countByWorkoutPlanIdAndDayIndex(UUID planId, int dayIndex)`.
  - `PlanWorkoutService`: `WorkoutPlanResponse add(coach, UUID planId, AddPlanWorkoutRequest)`, `PlanWorkoutResponse get(coach, UUID planId, UUID workoutId)`, `PlanWorkoutResponse update(coach, UUID planId, UUID workoutId, WorkoutRequest)`, `WorkoutPlanResponse move(coach, UUID planId, UUID workoutId, MovePlanWorkoutRequest)`, `WorkoutPlanResponse remove(coach, UUID planId, UUID workoutId)`.
  - Rules: lock the plan first (serializes actions on one plan, so the 5-per-day count is safe); range check → 400 `dayIndex` `OUT_OF_RANGE`; full day → 409 `PLAN_DAY_FULL`; add looks up the source with `findLibrary` (404 `WORKOUT_NOT_FOUND`) and uses `copyInto(…, now)`; move to the same day → no change, 200; move sets `createdAt = now`; update rejects `COMPLETED` with 409 `WORKOUT_COMPLETED` (never true in 3b-2, kept for 3b-3); every action calls `plan.touch()`. Order of checks for add/move: plan 404 → workout 404 → range 400 → full 409.
  - Controller endpoints as in Task 1; add returns 201.

- [ ] **Step 1: Write failing tests**
  - `PlanDaysTest`: `week(0)=1`, `week(6)=1`, `week(7)=2`, `weekday(9)=2`, `firstDay(3)=14`, `inRange(13, 2)` true, `inRange(14, 2)` false, `inRange(-1, 2)` false.
  - `PlanWorkoutTest`:
    - `addCopiesTheLibraryWorkout` (201; plan lists it on day 3 with the library's name and exercise count; `GET …/workouts/{id}` returns exercises, sets, `planName`, `dayIndex` 3).
    - `copySurvivesLibraryEditAndDelete` (add, then PUT the library workout with a new name, then DELETE it → the copy keeps the old name and content and still GETs 200; also: editing the copy via PUT leaves a second library workout unchanged).
    - `addValidation` (missing `dayIndex` / `libraryWorkoutId` → `REQUIRED`; other coach's library workout, a booking id, a plan copy id → 404 `WORKOUT_NOT_FOUND`).
    - `dayIndexBeyondWeeksIsOutOfRange` (weeks 1: add at 7 and move to 7 → 400 `dayIndex` `OUT_OF_RANGE`; -1 → `OUT_OF_RANGE`).
    - `sixthWorkoutInADayIsRejected` (5 adds ok, 6th → 409 `PLAN_DAY_FULL`; moving a sixth into that day → 409).
    - `moveGoesLastAndSameDayIsNoOp` (day 0 has A, B; move C from day 1 → order A, B, C; move A to day 0 → 200, order unchanged).
    - `updateSavesOnlyTheCopy` (PUT with the library body shape → 200 with new sets; validation errors as for the library, e.g. reps 0 → `exercises[0].sets[0].reps` `OUT_OF_RANGE`).
    - `removeDeletesTheCopy`.
    - `planWorkoutIdsAreScopedToTheirPlan` (copy from plan A under plan B → 404 on GET/PUT/move/DELETE; another coach → 404 `WORKOUT_PLAN_NOT_FOUND`).
    - `actionsBumpPlanUpdatedAt` (add, move, update, remove each make `updatedAt` later).
- [ ] **Step 2:** Run → fail.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** `./mvnw test -Dtest='!OpenApiContractCoverageTest'` → all pass.
- [ ] **Step 5: Commit** `feat(backend): add, edit, move and remove workouts in a plan`.

---

### Task 5: Weeks

**Files:**
- Modify: `workout/service/WorkoutPlanService.java`, `workout/controller/WorkoutPlanController.java`, `workout/repository/WorkoutRepository.java`
- Test: `backend/src/test/java/com/anafitlab/backend/workout/PlanWeeksTest.java`

**Interfaces:**
- Consumes: `PlanDays`, `copyInto`.
- Produces:
  - `WorkoutPlanService`: `WorkoutPlanResponse addWeek(coach, UUID id)`, `WorkoutPlanResponse duplicateWeek(coach, UUID id, int week)`, `WorkoutPlanResponse deleteWeek(coach, UUID id, int week)`.
  - `WorkoutRepository`: `List<Workout> findByWorkoutPlanIdAndDayIndexBetweenOrderByDayIndexAscCreatedAtAscIdAsc(UUID planId, int from, int to)`; `@Modifying(flushAutomatically = true, clearAutomatically = true)` JPQL `deleteDays(UUID planId, int from, int to)` (`DELETE FROM Workout w WHERE w.workoutPlanId = :planId AND w.dayIndex BETWEEN :from AND :to`; exercises and sets go by the DB's `ON DELETE CASCADE`) and `shiftDays(UUID planId, int from, int by)` (`UPDATE Workout w SET w.dayIndex = w.dayIndex + :by WHERE w.workoutPlanId = :planId AND w.dayIndex >= :from`).
  - Rules: lock the plan; `week` outside `1 … weeks` → 404 `WORKOUT_PLAN_NOT_FOUND`; add/duplicate at 52 → 409 `PLAN_MAX_WEEKS`; delete when `weeks` = 1 → 409 `PLAN_LAST_WEEK`. Duplicate week n copies its workouts to `dayIndex + (weeks − n + 1) × 7` with `createdAt = now + i µs` in source order, then `weeks + 1`. Delete week n: `deleteDays(firstDay(n), firstDay(n) + 6)`, `shiftDays(firstDay(n + 1), -7)`, `weeks − 1`. All bump `updatedAt`.

- [ ] **Step 1: Write failing tests** in `PlanWeeksTest`:
  - `addWeekAppendsEmptyWeek` (weeks 1 → 2, no workouts added); `fiftyThirdWeekIsRejected` (set weeks 52 via SQL → add and duplicate → 409 `PLAN_MAX_WEEKS`).
  - `duplicateWeekKeepsOrder` (weeks 3; week 2 Monday has A, B, C and Friday D → duplicate week 2 → weeks 4, week 4 Monday A, B, C in that order, Friday D; new ids; editing a week-4 copy leaves week 2).
  - `deleteMiddleWeekShiftsLaterWeeks` (weeks 4 with one workout per week on Wednesday → delete week 2 → weeks 3, workouts at days 2, 9, 16 with week 1/3/4 names).
  - `deleteLastWeekShiftsNothing` (weeks 3 → delete week 3 → weeks 2, weeks 1–2 unchanged).
  - `lastWeekCannotBeDeleted` (409 `PLAN_LAST_WEEK`); `unknownWeekIs404` (week 0 and week `weeks + 1` → 404 `WORKOUT_PLAN_NOT_FOUND`; the path parameter has no bean-validation annotation, the service range check answers both); other coach → 404.
- [ ] **Step 2:** Run → fail.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** `./mvnw test` → all pass, including `OpenApiContractCoverageTest`.
- [ ] **Step 5: Commit** `feat(backend): add, duplicate and delete plan weeks`.

---

### Task 6: Plans tab, list page and plan details dialog (app)

**Files:**
- Create: `app/lib/features/coach/workouts/plans/plans_repository.dart`, `plan_list_query.dart`, `plans_page.dart`, `plan_details_dialog.dart`
- Modify: `app/lib/features/coach/workouts/workouts_tabs.dart`, `app/lib/core/routing/router.dart`, `app/lib/core/errors/error_messages.dart`, `app/lib/core/l10n/app_en.arb`, `app_ro.arb`
- Test: `app/test/features/coach/workouts/plans_page_test.dart`, `plan_list_query_test.dart`, `app/test/features/coach/coach_shell_test.dart` (existing Workouts tabs tests)

**Interfaces:**
- Produces:
  - `Routes.coachPlans = '/coach/workouts/plans'`, `static String coachPlan(String id)`, `static String coachPlanWorkout(String planId, String workoutId)`.
  - `PlansRepository` (methods mirror Task 1 operations, throwing `ApiError` via `apiCall`): `list(PlanListQuery)`, `get(id)`, `create(WorkoutPlanRequest)`, `update(id, WorkoutPlanRequest)`, `delete(id)`, `duplicate(id)`, `addWorkout(planId, {required String libraryWorkoutId, required int dayIndex})`, `getWorkout(planId, workoutId)`, `updateWorkout(planId, workoutId, WorkoutRequest)`, `moveWorkout(planId, workoutId, int dayIndex)`, `removeWorkout(planId, workoutId)`, `addWeek(planId)`, `duplicateWeek(planId, int week)`, `deleteWeek(planId, int week)`. Providers: `plansRepositoryProvider`, `planListProvider` (autoDispose family on `PlanListQuery`, no retry), `planProvider` (autoDispose family on id), `planWorkoutProvider` (autoDispose family on `({String planId, String workoutId})`).
  - `PlanListQuery` like `WorkoutListQuery` (`search`, `page`, `fromUri`/`toUri`, `pageSize` 20).
  - `Future<WorkoutPlan?> showPlanDetailsDialog(BuildContext, {WorkoutPlan? plan})` — creates when `plan` is null, else updates; shows field errors from `VALIDATION_FAILED` on name/description; returns the saved plan.
  - Tabs: order Workouts (0), Plans (1), Exercises (2), Calendar (3); Plans selected for `location.startsWith(Routes.coachPlans)`.
  - Errors: `PLAN_DAY_FULL`, `PLAN_MAX_WEEKS`, `PLAN_LAST_WEEK`, `WORKOUT_PLAN_NOT_FOUND` added to the known-codes list and `errorMessage` switch with `error_…` strings.
  - Strings (en; ro equivalents): `workoutsTabPlans` "Plans", `plansNew` "New plan", `plansSearchHint` "Search plans", `plansEmpty` "You haven't created a plan yet. Plans arrange your workouts over weeks and can later be assigned to clients.", `planSummary` "{weeks, plural, one{1 week} other{{weeks} weeks}} · {count, plural, one{1 workout} other{{count} workouts}}", `planName` "Plan name", `planDescription` "Description", `planDetailsTitleNew` "New plan", `planDetailsTitleEdit` "Plan details", `planDeleteTitle` "Delete plan?", `planDeleteBody` "\"{name}\" and all its workouts will be deleted.", `planDuplicated` "Plan duplicated", plus the four `error_…` messages ("This day already has 5 workouts.", "A plan can have at most 52 weeks.", "A plan needs at least one week.", "This plan no longer exists.").

- [ ] **Step 1: Write failing tests**
  - `plan_list_query_test.dart`: URI round-trip (search, page; defaults omitted).
  - `plans_page_test.dart`: lists rows with name and "8 weeks · 24 workouts"; search sends `q` after the debounce; empty state text; "New plan" → dialog → POST body `{name, description}` → navigates to `/coach/workouts/plans/<id>`; blank name shows `REQUIRED` from a 400; Duplicate → POST `…/duplicate` and list refreshes; Delete → confirmation → DELETE → list refreshes; Cancel in confirmation sends nothing.
  - Tabs test: Plans tab exists second and is selected on `/coach/workouts/plans/abc`.
- [ ] **Step 2:** Run → fail.
- [ ] **Step 3:** Implement (layout and list behaviour follow `workouts_page.dart`; run `flutter gen-l10n` after editing the `.arb` files).
- [ ] **Step 4:** `flutter analyze` clean; `flutter test` → all pass.
- [ ] **Step 5: Commit** `feat(app): plans tab and plan list`.

---

### Task 7: Plan page (grid, picker, move, weeks)

**Files:**
- Create: `app/lib/features/coach/workouts/plans/plan_days.dart`, `plan_page.dart`, `plan_grid.dart` (wide), `plan_week_list.dart` (narrow), `plan_workout_card.dart`, `move_workout_dialog.dart`
- Create: `app/lib/features/coach/workouts/library/library_workout_picker.dart` (extracted from `BookWorkoutDialog._workoutList` + its search field)
- Modify: `app/lib/features/coach/workouts/calendar/book_workout_dialog.dart` (uses the extracted picker), `router.dart`, `.arb` files
- Test: `app/test/features/coach/workouts/plan_days_test.dart`, `plan_page_test.dart`; `book_workout_dialog_test.dart` stays green unchanged

**Interfaces:**
- Consumes: Task 6 repository/providers and routes.
- Produces:
  - `plan_days.dart`: `const maxWeeks = 52, maxPerDay = 5`; `int planWeek(int dayIndex)` (1-based), `int planWeekday(int dayIndex)` (0 = Mon), `int planDayIndex(int week, int weekday)`; `String planDayLabel(AppLocalizations l, String locale, int dayIndex)` → "Week 2, Tue" (weekday short name from `intl` `DateFormat.E(locale)` of a known Monday + weekday).
  - `LibraryWorkoutPicker({required ValueChanged<WorkoutListItem> onSelected, String? selectedId})` — search field (300 ms debounce) + list, as the Book dialog has today. `Future<WorkoutListItem?> showLibraryWorkoutPickerDialog(BuildContext)` wraps it for the plan page (title "Add workout", tapping a row returns it).
  - `PlanPage({required String id})` at `Routes.coachPlan(id)`: header (name, description, edit pencil → `showPlanDetailsDialog(plan:)`, back to `Routes.coachPlans`); `LayoutBuilder` ≥ 700 → `PlanGrid`, else `PlanWeekList` (a `ListView.builder` over weeks); both take the `WorkoutPlan` and callbacks `onAdd(int dayIndex)`, `onOpen(String workoutId)`, `onMove(PlanWorkoutSummary)`, `onRemove(PlanWorkoutSummary)`, `onDuplicateWeek(int week)`, `onDeleteWeek(int week)`, and "+ Add week" below.
  - Action handling in `PlanPage`: one action at a time (`_busy` disables all controls and shows a small progress indicator in the header); the returned `WorkoutPlan` is kept in page state and shown (no second GET), and `planListProvider` is invalidated so the list is fresh on return; `ApiError` → snackbar `errorMessage`; 404 `WORKOUT_PLAN_NOT_FOUND` → back to the list with the snackbar.
  - Limits in UI: "+" disabled when the day has `maxPerDay` workouts; "Add week" and "Duplicate week" disabled at `maxWeeks`; "Delete week" hidden when `weeks == 1`; "Delete week" confirms only when that week has workouts; "Remove" always confirms.
  - `showMoveWorkoutDialog(BuildContext, {required int weeks, required int dayIndex}) → Future<int?>`: week dropdown (1…weeks) + 7 weekday `ChoiceChip`s, current day preselected, Move disabled while unchanged.
  - Strings: `planWeekTitle` "Week {n}", `planAddWeek` "Add week", `planDuplicateWeek` "Duplicate week", `planDeleteWeek` "Delete week", `planDeleteWeekTitle` "Delete week {n}?", `planDeleteWeekBody` "Its workouts will be deleted and later weeks move up.", `planAddWorkout` "Add workout", `planMoveTo` "Move to…", `planMove` "Move", `planRemove` "Remove", `planRemoveTitle` "Remove workout?", `planRemoveBody` "Changes made to this copy will be lost.", `planEmptyHint` "Add workouts with +.", `planWeekDayLabel` "Week {week}, {weekday}" (the `.arb` keys are named so they never read like the `plan_days.dart` functions).

- [ ] **Step 1: Write failing tests**
  - `plan_days_test.dart`: `planWeek(0)=1`, `planWeek(7)=2`, `planWeekday(9)=2`, `planDayIndex(3, 4)=18`; `planDayLabel` en for 8 → "Week 2, Tue".
  - `plan_page_test.dart` (FakeApi):
    - wide (1200 px): week rows "Week 1", "Week 2", Mon–Sun headers, a card "Upper A" in Week 2 / Wed for `dayIndex` 9.
    - narrow (500 px): sections per week with weekday lines, same card.
    - "+" on Week 1 / Tue → picker → choose "Legs" → POST `/coach/workout-plans/p1/workouts` body `{libraryWorkoutId, dayIndex: 1}` → card appears from the response.
    - card menu Move to… → choose Week 2, Fri → POST `…/move` body `{dayIndex: 11}`.
    - Remove → confirmation → DELETE; Cancel sends nothing.
    - week menu: Duplicate week 1 → POST `…/weeks/1/duplicate`; Delete week 2 (has workouts) → confirmation → DELETE `…/weeks/2`; with one week the Delete item is absent.
    - limits: a day with 5 cards has "+" disabled; at 52 weeks "Add week" is disabled.
    - a 409 `PLAN_DAY_FULL` response shows "This day already has 5 workouts." in a snackbar.
    - tapping a card navigates to `/coach/workouts/plans/p1/workouts/<id>`.
- [ ] **Step 2:** Run → fail.
- [ ] **Step 3:** Extract the picker (Book dialog test must still pass unchanged), then implement the plan page parts and the route `Routes.coachPlan`.
- [ ] **Step 4:** `flutter analyze` clean; `flutter test` → all pass.
- [ ] **Step 5: Commit** `refactor(app): shared library workout picker` and `feat(app): plan page with weeks grid`.

---

### Task 8: Editing a plan copy in the workout editor

**Files:**
- Modify: `app/lib/features/coach/workouts/library/editor_target.dart`, `workout_editor_page.dart`, `router.dart`, `.arb` files
- Test: `app/test/features/coach/workouts/plan_workout_editor_test.dart`

**Interfaces:**
- Consumes: `PlansRepository.getWorkout/updateWorkout`, `planWorkoutProvider`, `planDayLabel`.
- Produces:
  - `class PlanTarget extends EditorTarget { const PlanTarget(this.planId, this.id); final String planId; @override final String id; }` with `==`/`hashCode`.
  - `WorkoutEditorPage` handles `PlanTarget` in every `switch (widget.target)`: load via `planWorkoutProvider`, save via `updateWorkout` (same field-error mapping as the library save), back to `Routes.coachPlan(planId)`, header line "{planName} · {planDayLabel}" above the name field, no delete/duplicate actions (removal is on the plan page), tabs location = `Routes.coachPlans`. After save, invalidate `planProvider(planId)` and `planWorkoutProvider`.
  - Route `/coach/workouts/plans/:id/workouts/:workoutId` with `onExit: confirmLeave`.
  - 404 on load → the editor's existing not-found state with a "Back to plan" action.

- [ ] **Step 1: Write failing tests** in `plan_workout_editor_test.dart`: loads `GET /coach/workout-plans/p1/workouts/w1` and shows "Upper Plan · Week 2, Tue" and the exercises; editing reps + Save → PUT to the same path with the `WorkoutRequest` body → returns to `/coach/workouts/plans/p1`; a 400 field error shows on the set; leaving with unsaved changes asks; Plans tab selected; 404 shows not-found with a way back.
- [ ] **Step 2:** Run → fail.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** `flutter analyze` clean; `flutter test` → all pass (existing library and booking editor tests unchanged).
- [ ] **Step 5: Commit** `feat(app): edit a plan's workout copy`.

---

### Task 9: Verification

- [ ] **Step 1:** `cd backend && ./mvnw test` and `cd app && flutter analyze && flutter test` → record the counts.
- [ ] **Step 2:** Start backend + app (CLAUDE.md commands) and ask the user to check in the browser: create a plan, add workouts to several days, edit a copy (library unchanged), move, duplicate a week, delete a middle week, duplicate and delete the plan, narrow window, Romanian language.
- [ ] **Step 3:** Append a "Verification" section to this plan with the results and the user's verdict; commit `docs: workout plans verification notes`. Merge only with the user's consent.

---

## Verification (2026-11-07)

- Backend `./mvnw test`: 460 tests, 0 failures, 0 errors (incl. `OpenApiContractCoverageTest`).
- App `flutter analyze`: no issues; `flutter test`: 599 passed.
- Executed subagent-driven: 8 tasks, each with a task review; fix rounds on Tasks 4 (shared content-replace helper, 409 documented), 6 (shared list-page code, plan route guard test) and 8 (proof of plan refresh after save).
- Final whole-branch review: ready with fixes → weekday-edge tests for week delete/duplicate (mutation-checked), Save in the plan-copy editor returns to the plan page, plan reload after a failed action, duplicate plan locks its source, cleanups; re-review clean.
- Browser check by the user: approved ("Looks good").
