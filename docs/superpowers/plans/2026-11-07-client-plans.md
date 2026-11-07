# Client Plans (3b-3) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The coach assigns a plan template to a client as a dated deep copy, edits that copy with dates kept in sync, ends / restarts / deletes it, and sees and edits its workouts in the calendar.

**Architecture:** V11 adds client columns to `workout_plan` and drops the CHECK that kept plan workouts undated; a client plan's workouts are `workout` rows with `workout_plan_id` + `day_index` **and** `client_id` + `scheduled_date`. `WorkoutPlanService` / `PlanWorkoutService` become date-aware behind two loaders (`loadForRead`, `loadForWrite`); `ScheduledWorkoutService` gains a plan-aware branch. In the app, the existing `plans/` pages learn a Templates/Clients kind, an assign dialog and a client header; the booking editor learns its plan.

**Tech Stack:** Java 21, Spring Boot 4.1.1, Spring Data JPA + JDBC, Flyway, Testcontainers; Flutter, Riverpod, go_router, generated client (swagger_parser + freezed).

**Spec:** `docs/superpowers/specs/2026-11-07-client-plans-design.md` (decisions C1–C11). Domain model v0.14, decision #39.

## Global Constraints

- Branch `feature/client-plans` (from master d35f0de + docs commit aa8bd71). Next migration is `V11__client_plan.sql`.
- `docs/api/openapi.yaml` changes before code; regenerate with `cd app && dart run swagger_parser && dart run build_runner build -d`. Never hand-edit or `dart format` `app/lib/core/api/generated/` or `app/lib/core/l10n/app_localizations*.dart` (`flutter gen-l10n` regenerates them from `app_en.arb` / `app_ro.arb`).
- A template is `client_id IS NULL`; a client plan has `client_id`, `start_date` (a Monday), `status` (`ACTIVE` | `ENDED`). `endDate = startDate + weeks × 7 − 1` (computed, never stored). For every client-plan workout: `client_id = plan.client_id`, `scheduled_date = start_date + day_index`, `coach_id = plan.coach_id`.
- Access (decision #31) through `ClientAccessPolicy`: reads need ACTIVE or PAUSED, writes need ACTIVE. A failed check on a plan answers 404 `WORKOUT_PLAN_NOT_FOUND`; on assign (client unknown / not writable) 404 `CLIENT_NOT_FOUND` (the policy's own code).
- Error codes (exact): 400 `VALIDATION_FAILED` field `startDate` `NOT_MONDAY` / `REQUIRED`, field `clientId` `REQUIRED`, field `scheduledDate` `OUT_OF_RANGE`; 409 `PLAN_NOT_TEMPLATE` (assign or duplicate a client plan), `PLAN_ENDED` (any write except delete on an ended plan), `PLAN_HAS_HISTORY` (change start / delete while a workout is not `PLANNED`), `WORKOUT_NOT_PLANNED` (change, move, remove a non-`PLANNED` plan workout; delete week touching one), `PLAN_DAY_FULL` (also on a calendar move). `/end` and `/start` on a template answer 404 `WORKOUT_PLAN_NOT_FOUND`.
- Plan endpoints (templates and client plans) answer `WORKOUT_NOT_PLANNED` where 3b-2 answered `WORKOUT_COMPLETED`; plain bookings keep `WORKOUT_COMPLETED` (only `COMPLETED` blocks them).
- Lock order for every write touching a plan workout: plan row, then workout row.
- "Today" for End = `LocalDate.now(clock.withZone(ZoneId.of(client.getTimezone())))`.
- Copies made in one transaction get `created_at = now + i µs` (day order kept); a workout moved to another day gets `created_at = now` (last in that day).
- App routes stay under `/coach/workouts/…`; plans list kind in the URL as `kind=client` (absent = templates) and `client=<id>`; booking editor opened from a plan as `/coach/workouts/calendar/<id>?plan=<planId>`.
- Every new UI string in `app_en.arb` and `app_ro.arb` (texts in the tasks). No new dependencies.
- Tests: backend `cd backend && ./mvnw test` (Tasks 2–5 may run `-Dtest='!OpenApiContractCoverageTest'`; from Task 6 the full suite must pass); app `cd app && flutter analyze` (clean) and `flutter test`.
- Test data: there is no endpoint that completes a workout yet (3c); tests set `workout.status` with `JdbcTemplate` and a client's timezone the same way.

## Review Focus

1. **End plan across midnight in the client's zone.** Clock at `2026-11-16T22:30:00Z`, client `Europe/Bucharest` (UTC+2): today is 17 Nov, so a `PLANNED` workout on 16 Nov stays and one on 17 Nov is deleted. Pinned by `endUsesClientTimezone` (Task 6).
2. **Deleting a template that has client plans.** The client plans and their workouts stay, with `sourceTemplateId` null. Pinned by `deletingTemplateKeepsClientPlans` (Task 6).
3. **Calendar move at the plan's edges.** Moving to `endDate` works (sets `dayIndex = weeks×7−1`), to `endDate + 1` or `startDate − 1` is 400 `scheduledDate` `OUT_OF_RANGE`, and nothing changes. Pinned by `calendarMoveRespectsPlanRange` (Task 7).
4. **A refused delete-week leaves dates intact.** A `COMPLETED` workout in week 3 makes deleting week 2 a 409 and every `dayIndex` / `scheduledDate` is unchanged. Pinned by `deleteWeekBlockedByLaterHistoryChangesNothing` (Task 5).
5. **Relationship ended after assignment.** The plan disappears from the list and the calendar, `GET` answers 404, and writes answer 404; a PAUSED client's plan is readable and every write is 404. Pinned by `endedRelationshipHidesClientPlan` (Task 4), `pausedClientPlanIsReadOnly` (Task 5) and `calendarLockedAndEnded` (Task 7).

---

### Task 1: API contract and generated client

**Files:**
- Modify: `docs/api/openapi.yaml`
- Regenerate: `app/lib/core/api/generated/`
- Modify: `app/test/support/fixtures.dart`

**Interfaces:**
- Produces (OpenAPI; Java names in brackets):
  - Enum schemas `WorkoutPlanStatus` [`entity.WorkoutPlanStatus`]: `ACTIVE`, `ENDED`; `WorkoutPlanKind` [`dto.WorkoutPlanKind`]: `TEMPLATE`, `CLIENT`.
  - `WorkoutPlanSummary` and `WorkoutPlan` gain required-but-nullable (`[type, 'null']`) properties `clientId` (uuid), `clientFirstName`, `clientLastName`, `startDate` (date), `endDate` (date), `status` (`WorkoutPlanStatus`), `sourceTemplateId` (uuid), `relationshipStatus` (existing `RelationshipStatus`). All null on templates.
  - `PlanWorkoutSummary` gains `scheduledDate` (date, nullable, required) and `status` (`WorkoutStatus`, required).
  - `CalendarEntry` and `ScheduledWorkout` gain nullable required `planId` (uuid), `planName`, `dayIndex` (integer).
  - `AssignWorkoutPlanRequest`: `clientId` (uuid), `startDate` (date), both required. `ChangePlanStartRequest`: `startDate` (date, required).
  - `GET /coach/workout-plans` gains query `kind` (`WorkoutPlanKind`, default `TEMPLATE`) and `clientId` (uuid, optional, used only with `CLIENT`). Description: templates ordered `updatedAt` desc; client plans `startDate` desc, then name; client plans of clients the coach can no longer read are not listed.
  - New operations: `POST /coach/workout-plans/{id}/assign` (`assignWorkoutPlan`, body `AssignWorkoutPlanRequest`, 201 → `WorkoutPlan`), `POST …/{id}/end` (`endWorkoutPlan`, 200 → `WorkoutPlan`), `POST …/{id}/start` (`changeWorkoutPlanStart`, body `ChangePlanStartRequest`, 200 → `WorkoutPlan`).
  - Error descriptions on every plan operation, the plan-workout operations and `PUT/DELETE /coach/scheduled-workouts/{id}` from Global Constraints (`WORKOUT_COMPLETED` → `WORKOUT_NOT_PLANNED` on plan operations).
  - Fixtures: `workoutPlanJson` and `workoutPlanSummaryJson` gain named params `clientId, clientFirstName, clientLastName, startDate, endDate, status, sourceTemplateId, relationshipStatus` (default null); `planWorkoutSummaryJson` gains `scheduledDate` (null) and `status = 'PLANNED'`; `calendarEntryJson` and `scheduledWorkoutJson` gain `planId, planName, dayIndex` (null).

- [ ] **Step 1:** Edit `openapi.yaml` as above.
- [ ] **Step 2:** Regenerate the client; run `cd app && flutter analyze` — expected: only errors in hand-written code that builds the changed generated types (fix those call sites by passing null / the new fields), then clean.
- [ ] **Step 3:** Update fixtures; run `cd app && flutter test` — expected: PASS.
- [ ] **Step 4:** Commit `feat(api): client plans contract`.

### Task 2: Schema, entity and date helpers

**Files:**
- Create: `backend/src/main/resources/db/migration/V11__client_plan.sql`, `backend/.../workout/entity/WorkoutPlanStatus.java`, `backend/.../workout/dto/WorkoutPlanKind.java`
- Modify: `WorkoutPlan.java`, `PlanDays.java`, `WorkoutPlanSummary.java`, `WorkoutPlanResponse.java`, `PlanWorkoutSummary.java`, `WorkoutPlanQuery.java` (`PlanWorkoutRow` + `workouts()`), `WorkoutPlanService.response()`
- Test: `SchemaConstraintsTest.java`, `PlanDaysTest.java`, `WorkoutPlanTest.java`

**Interfaces:**
- Produces:
  - V11 exactly as spec §3.1 (columns, five CHECKs with those names, `ix_workout_plan_client`, drop `ck_workout_plan_not_booking`). `ck_workout_plan_client_fields`: `(client_id IS NULL) = (start_date IS NULL) AND (client_id IS NULL) = (status IS NULL)`.
  - `WorkoutPlan`: fields `clientId`, `sourceTemplateId` (UUID), `startDate` (LocalDate), `status` (`WorkoutPlanStatus`, `@Enumerated(STRING)`), `endedAt` (Instant) with getters/setters; `boolean isTemplate()` (`clientId == null`), `boolean isEnded()`, `LocalDate endDate()` (null on templates).
  - `PlanDays.dateOf(LocalDate start, int dayIndex) → LocalDate`, `PlanDays.endDate(LocalDate start, int weeks) → LocalDate`, `PlanDays.dayIndexOf(LocalDate start, LocalDate date) → long` (days between).
  - DTO records, new components appended in contract order: `WorkoutPlanSummary(…existing…, UUID clientId, String clientFirstName, String clientLastName, LocalDate startDate, LocalDate endDate, WorkoutPlanStatus status, UUID sourceTemplateId, RelationshipStatus relationshipStatus)`; `WorkoutPlanResponse` the same eight before `workouts`; `PlanWorkoutSummary(UUID id, String name, int dayIndex, int exerciseCount, LocalDate scheduledDate, WorkoutStatus status)`.
  - `WorkoutPlanService.response(WorkoutPlan plan)` fills the client fields from `AppUserRepository` + `ClientAccessPolicy.relationshipStatus` when `!plan.isTemplate()` (null otherwise). Task 3 relies on it unchanged.

- [ ] **Step 1: Failing tests.** `SchemaConstraintsTest`: `clientPlanFieldsAllOrNothing` (client_id without start_date rejected), `clientPlanStartsOnMonday` (2026-11-17 rejected, 2026-11-16 accepted), `endedAtOnlyWhenEnded` (ACTIVE + ended_at rejected; ENDED without ended_at rejected; template with ended_at rejected), `sourceTemplateOnlyOnClientPlans`, `planWorkoutMayBeDated` (plan workout with client_id + scheduled_date accepted). `PlanDaysTest`: `dateOf(2026-11-16, 9) == 2026-11-25`, `endDate(2026-11-16, 8) == 2027-01-10`, `dayIndexOf(2026-11-16, 2027-01-10) == 55`. `WorkoutPlanTest.templateResponseHasNoClientFields`: GET a template → `clientId`, `startDate`, `endDate`, `status`, `relationshipStatus` null; each workout has `status` `PLANNED`, `scheduledDate` null.
- [ ] **Step 2:** Run them — expected FAIL (missing columns / methods / fields).
- [ ] **Step 3:** Implement the migration, entity, helpers, DTOs and `response()`.
- [ ] **Step 4:** Run `./mvnw test -Dtest='!OpenApiContractCoverageTest'` — expected PASS.
- [ ] **Step 5:** Commit `feat(backend): client plan schema and date helpers`.

### Task 3: Assign and client-plan reads

**Files:**
- Create: `backend/.../workout/dto/AssignWorkoutPlanRequest.java`, `backend/.../workout/service/ClientPlanService.java`
- Modify: `WorkoutPlanService.java` (`copyInto`, `get`, `duplicate`, new `loadForRead`), `WorkoutPlanController.java`
- Test: create `backend/src/test/java/com/anafitlab/backend/workout/ClientPlanAssignTest.java`

**Interfaces:**
- Consumes: Task 2 entity, `PlanDays.dateOf`, `response()`.
- Produces:
  - `record AssignWorkoutPlanRequest(@NotNull UUID clientId, @NotNull LocalDate startDate)` (field errors `REQUIRED`).
  - `ClientPlanService` (new `@Service`, holds client-plan-only operations; Task 6 adds to it): `WorkoutPlanResponse assign(CurrentUser coach, UUID templateId, AssignWorkoutPlanRequest request)`.
  - `WorkoutPlanService.loadForRead(CurrentUser coach, UUID id) → WorkoutPlan`: `findByIdAndCoachId`; a client plan whose client has no ACTIVE/PAUSED relationship with the coach → 404 `WORKOUT_PLAN_NOT_FOUND`. `get` and `PlanWorkoutService.get` use it.
  - `WorkoutPlanService.copyInto(Workout source, WorkoutPlan plan, int dayIndex, Instant createdAt)` also sets, when `!plan.isTemplate()`: `clientId`, `scheduledDate = PlanDays.dateOf(plan.getStartDate(), dayIndex)`, `status = PLANNED`. All later copy paths (add, duplicate week) get dates through it.
  - `duplicate` on a client plan → 409 `PLAN_NOT_TEMPLATE`.

Assign order: lock template (`loadForUpdate`; client plan → 409 `PLAN_NOT_TEMPLATE`), `policy.requireWriteAccess(coach, clientId)`, Monday check (`FieldValidationException.of("startDate", "NOT_MONDAY")`), save the client plan (template's name, description, weeks; `status = ACTIVE`; `sourceTemplateId`), copy every template workout in order with `now + i µs`.

- [ ] **Step 1: Failing tests** in `ClientPlanAssignTest`:
  - `assignCreatesDatedCopy`: template (2 weeks; Mon W1 workout A with 2 exercises, Wed W2 workout B) assigned to an ACTIVE client from `2026-11-16` → 201; `clientId`, `startDate` `2026-11-16`, `endDate` `2026-11-29`, `status` `ACTIVE`, `sourceTemplateId` = template, `relationshipStatus` `ACTIVE`; workouts have `scheduledDate` `2026-11-16` and `2026-11-25`, `status` `PLANNED`; `GET /coach/calendar?from=2026-11-16&to=2026-11-29` lists both.
  - `assignLeavesTemplateUnchanged`: after assigning and editing the copy's workout (plan PUT), the template's workout content is unchanged and the template still has no client fields.
  - `assignKeepsDayOrder`: three workouts on one template day come back in the same order.
  - `assignRequiresMonday`: `2026-11-17` → 400 field `startDate` `NOT_MONDAY`; missing `clientId` → 400 `REQUIRED`.
  - `assignOnlyTemplates`: assigning a client plan → 409 `PLAN_NOT_TEMPLATE`; duplicating a client plan → 409 `PLAN_NOT_TEMPLATE`.
  - `assignNeedsActiveClient`: PAUSED, ENDED and another coach's client → 404 `CLIENT_NOT_FOUND`; another coach's template → 404 `WORKOUT_PLAN_NOT_FOUND`.
  - `emptyTemplateCanBeAssigned`.
  - `clientPlanReadAccess`: PAUSED client → GET plan 200 with `relationshipStatus` `PAUSED`, GET plan workout 200; the client's own JWT → 403 (coach-only endpoints).
- [ ] **Step 2:** Run — expected FAIL (404 on `/assign`).
- [ ] **Step 3:** Implement the request, `ClientPlanService.assign`, `loadForRead`, `copyInto` dates, duplicate guard, controller method.
- [ ] **Step 4:** Run `./mvnw test -Dtest='ClientPlanAssignTest,WorkoutPlanTest,PlanWorkoutTest'` — PASS.
- [ ] **Step 5:** Commit `feat(backend): assign a plan template to a client`.

### Task 4: Plans list by kind and client

**Files:**
- Modify: `WorkoutPlanQuery.java` (`list`, `Row`), `WorkoutPlanService.list`, `WorkoutPlanController` (params)
- Test: `ClientPlanAssignTest.java` (or a new `ClientPlanListTest.java`)

**Interfaces:**
- Produces: `WorkoutPlanQuery.list(UUID coachId, WorkoutPlanKind kind, UUID clientId, String search, int page, int size)`; `Row` gains the eight client fields. `TEMPLATE`: `p.client_id IS NULL`, order unchanged. `CLIENT`: join `coach_client cc ON cc.client_id = p.client_id AND cc.coach_id = :coachId AND cc.status IN ('ACTIVE','PAUSED')` and `app_user u`, optional `p.client_id = :clientId`, order `p.start_date DESC, lower(p.name), p.id`. `clientId` with `TEMPLATE` is ignored.

- [ ] **Step 1: Failing tests:** `listSeparatesTemplatesAndClientPlans` (default and `kind=TEMPLATE` show only templates; `kind=CLIENT` only client plans with client names and dates); `listFiltersByClient`; `clientPlansNewestStartFirst` (starts 2026-11-16 and 2026-12-07 → 12-07 first); `endedRelationshipHidesClientPlan` (relationship ENDED → absent from `kind=CLIENT`, `GET /{id}` 404, `/coach/calendar` no longer lists its workouts; write paths are covered in Task 5).
- [ ] **Step 2:** Run — FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run `./mvnw test -Dtest='ClientPlan*,WorkoutPlanTest'` — PASS.
- [ ] **Step 5:** Commit `feat(backend): list client plans`.

### Task 5: Date-aware grid operations on client plans

**Files:**
- Modify: `WorkoutPlanService.java` (`loadForWrite`, `addWeek`, `duplicateWeek`, `deleteWeek`, `update`), `PlanWorkoutService.java` (`add`, `update`, `move`, `remove`, `requireEditable`), `WorkoutRepository.java`
- Test: create `ClientPlanGridTest.java`; modify `PlanWorkoutTest.java` (`WORKOUT_COMPLETED` → `WORKOUT_NOT_PLANNED`)

**Interfaces:**
- Produces:
  - `WorkoutPlanService.loadForWrite(CurrentUser coach, UUID id) → WorkoutPlan`: `loadForUpdate`; for a client plan `policy.canWrite` else 404 `WORKOUT_PLAN_NOT_FOUND`, then `isEnded()` → 409 `PLAN_ENDED`. Every write except delete, duplicate and assign uses it (update name/description included). Template behaviour unchanged.
  - `static void PlanWorkoutService.requirePlanned(Workout w)` → 409 `WORKOUT_NOT_PLANNED` unless `PLANNED` (replaces `requireEditable`; Task 7 reuses it).
  - `WorkoutRepository.shiftDays(UUID planId, int from, int by)` becomes a native `@Modifying` update that also moves `scheduled_date` (`scheduled_date = scheduled_date + :by`; null stays null).
  - `WorkoutRepository.existsByWorkoutPlanIdAndDayIndexGreaterThanEqualAndStatusNot(UUID planId, int dayIndex, WorkoutStatus status) → boolean`.
  - Move sets `scheduledDate` with `dayIndex` on client plans. Delete week on a client plan: 409 `WORKOUT_NOT_PLANNED` if any workout from `firstDay(week)` on is not `PLANNED`, checked before any change.

- [ ] **Step 1: Failing tests** in `ClientPlanGridTest` (plan assigned from `2026-11-16`, 2 weeks):
  - `addCopiesDated`: add a library workout on dayIndex 9 → `scheduledDate` `2026-11-25`, `status` `PLANNED`, shows in calendar.
  - `moveKeepsDateInSync`: move dayIndex 0 → 13 → `scheduledDate` `2026-11-29`.
  - `duplicateWeekDatesCopies`: duplicate week 1 → copies in week 3 dated `2026-11-30…`, `endDate` `2026-12-06`.
  - `deleteWeekShiftsDates`: 3 weeks, delete week 2 → week-3 workout now dayIndex 7…13 and dated one week earlier.
  - `deleteWeekBlockedByLaterHistoryChangesNothing`: week-3 workout `COMPLETED`, delete week 2 → 409 `WORKOUT_NOT_PLANNED`; every `dayIndex`/`scheduledDate` and `weeks` unchanged.
  - `lockedWorkoutsCannotChange`: a `COMPLETED` and a `SKIPPED` workout → update, move, remove each 409 `WORKOUT_NOT_PLANNED`; a past-dated `PLANNED` one can still be edited.
  - `endedPlanIsReadOnly`: set plan `status = ENDED, ended_at = now()` via JDBC → add, move, remove, update, add/duplicate/delete week, rename → 409 `PLAN_ENDED`.
  - `pausedClientPlanIsReadOnly`: relationship PAUSED → GET 200; add, move, remove, update, weeks, rename → 404 `WORKOUT_PLAN_NOT_FOUND`.
  - `templateUnaffectedByClientPlanEdits`: after the edits above the template's grid is unchanged.
- [ ] **Step 2:** Run — FAIL.
- [ ] **Step 3:** Implement; update `PlanWorkoutTest` expectations to `WORKOUT_NOT_PLANNED`.
- [ ] **Step 4:** Run `./mvnw test -Dtest='ClientPlan*,PlanWorkoutTest,PlanWeeksTest,WorkoutPlanTest'` — PASS.
- [ ] **Step 5:** Commit `feat(backend): client plan grid keeps dates in sync`.

### Task 6: End, change start, delete

**Files:**
- Create: `backend/.../workout/dto/ChangePlanStartRequest.java`
- Modify: `ClientPlanService.java`, `WorkoutPlanService.delete`, `WorkoutPlanController.java`, `WorkoutRepository.java`
- Test: create `ClientPlanLifecycleTest.java`

**Interfaces:**
- Produces:
  - `record ChangePlanStartRequest(@NotNull LocalDate startDate)`.
  - `ClientPlanService.end(CurrentUser coach, UUID id) → WorkoutPlanResponse`, `ClientPlanService.changeStart(CurrentUser coach, UUID id, ChangePlanStartRequest request) → WorkoutPlanResponse`. Both use `loadForWrite`; a template → 404 `WORKOUT_PLAN_NOT_FOUND`.
  - `WorkoutRepository.deletePlannedFrom(UUID planId, LocalDate from)` (`@Modifying`, `status = PLANNED AND scheduledDate >= :from`), `WorkoutRepository.restartDates(UUID planId, LocalDate start)` (native: `scheduled_date = CAST(:start AS date) + day_index`), `existsByWorkoutPlanIdAndStatusNot(UUID planId, WorkoutStatus status)`.
  - Delete of a client plan: `loadForUpdate` + `policy.canWrite` (404) + 409 `PLAN_HAS_HISTORY` if any non-`PLANNED`; works on ENDED plans. Templates delete as before (DB sets `source_template_id` null). As in `deleteWeek`, save the plan before bulk queries.

- [ ] **Step 1: Failing tests** in `ClientPlanLifecycleTest`:
  - `endUsesClientTimezone`: clock `2026-11-16T22:30:00Z`, client timezone `Europe/Bucharest`, plan from `2026-11-09` with PLANNED workouts on 16 and 17 Nov and a `COMPLETED` one on 10 Nov → `POST /end` 200: `status` `ENDED`; 16 Nov and 10 Nov kept, 17 Nov gone; `weeks` unchanged; `ended_at` set.
  - `endedPlanRejectsWrites`: after End, `POST /end` again and `POST /start` → 409 `PLAN_ENDED`.
  - `changeStartShiftsEveryDate`: start `2026-11-16` → `2026-12-07`: every `scheduledDate` = new start + dayIndex, `endDate` moves.
  - `changeStartRules`: non-Monday → 400 `startDate` `NOT_MONDAY`; with one `SKIPPED` workout → 409 `PLAN_HAS_HISTORY`; on a template → 404.
  - `deleteClientPlan`: all PLANNED → 204 and its workouts gone from the calendar; with a `COMPLETED` workout → 409 `PLAN_HAS_HISTORY`; an ENDED plan without history → 204; PAUSED client → 404.
  - `deletingTemplateKeepsClientPlans`: delete the template → its client plan still loads with all workouts and `sourceTemplateId` null.
- [ ] **Step 2:** Run — FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run the full `./mvnw test` (contract coverage included) — PASS.
- [ ] **Step 5:** Commit `feat(backend): end, restart and delete client plans`.

### Task 7: Calendar and booking path for plan workouts

**Files:**
- Modify: `CalendarQuery.java`, `CalendarEntry.java`, `ScheduledWorkoutResponse.java`, `ScheduledWorkoutService.java` (day cap via the existing `countByWorkoutPlanIdAndDayIndex`)
- Test: `CalendarTest.java`, `ScheduledWorkoutTest.java` (add a nested group or a new `ClientPlanCalendarTest.java`)

**Interfaces:**
- Consumes: `WorkoutPlanService.loadForWrite`, `PlanWorkoutService.requirePlanned`, `PlanDays`.
- Produces:
  - `CalendarEntry(…existing…, UUID planId, String planName, Integer dayIndex)` (`LEFT JOIN workout_plan p ON p.id = w.workout_plan_id`); `ScheduledWorkoutResponse(…existing…, UUID planId, String planName, Integer dayIndex)`.
  - `ScheduledWorkoutService.update/delete`: read the workout (`findByIdAndCoachIdAndClientIdIsNotNull`); if `workoutPlanId != null`: `loadForWrite(plan)` (404 / `PLAN_ENDED`), lock the workout, `requirePlanned`; on a date change: outside `startDate … endDate` → 400 field `scheduledDate` `OUT_OF_RANGE`, target day already holding 5 plan workouts → 409 `PLAN_DAY_FULL`, else set `dayIndex = dayIndexOf(start, date)` and `createdAt = now` (needs `Clock`); content/time rules as bookings; `plan.touch()`. Delete removes the workout and touches the plan. Without a plan, the existing code path is untouched.

- [ ] **Step 1: Failing tests:**
  - `calendarShowsPlanFields`: a client-plan workout's entry has `planId`, `planName`, `dayIndex`; a plain booking has them null. `GET /coach/scheduled-workouts/{id}` likewise.
  - `calendarMoveRespectsPlanRange`: plan from `2026-11-16`, 2 weeks: move to `2026-11-29` → 200, plan grid shows `dayIndex` 13; `2026-11-30` and `2026-11-15` → 400 `scheduledDate` `OUT_OF_RANGE`, workout unchanged.
  - `calendarMoveIntoFullDay`: target day with 5 plan workouts → 409 `PLAN_DAY_FULL`.
  - `calendarEditsPlanWorkout`: set time `07:00` + 60 min and change content → saved; template untouched.
  - `calendarDeleteRemovesFromPlan`: delete → plan grid no longer lists it.
  - `calendarLockedAndEnded`: `SKIPPED` plan workout → PUT/DELETE 409 `WORKOUT_NOT_PLANNED`; ENDED plan → 409 `PLAN_ENDED`; PAUSED → 404.
  - Existing booking tests still pass (plain `SKIPPED` booking stays editable).
- [ ] **Step 2:** Run — FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run the full `./mvnw test` — PASS.
- [ ] **Step 5:** Commit `feat(backend): plan workouts in the calendar`.

### Task 8: Plans tab kinds and assign dialog (app)

**Files:**
- Create: `app/lib/features/coach/workouts/plans/client_plan_dates.dart`, `plans/monday_picker.dart`, `plans/assign_plan_dialog.dart`
- Modify: `plans/plan_list_query.dart`, `plans/plans_repository.dart`, `plans/plans_page.dart`, `plans/plan_page.dart` (Assign button on templates), `app_en.arb`, `app_ro.arb`
- Test: `app/test/features/coach/workouts/client_plan_dates_test.dart`, `plan_list_query_test.dart`, `plans_page_test.dart`, create `assign_plan_dialog_test.dart`

**Interfaces:**
- Produces:
  - `client_plan_dates.dart`: `DateTime nextMonday(DateTime today)` (today if Monday); `DateTime planEndDate(DateTime start, int weeks)`; `enum PlanPhase { upcoming, current, finished, ended }`; `PlanPhase planPhase({required DateTime start, required int weeks, required bool ended, required DateTime today})`; `(DateTime, DateTime) weekDates(DateTime start, int week)`; `List<WorkoutPlanSummary> overlappingPlans(List<WorkoutPlanSummary> plans, DateTime start, int weeks)` (status `ACTIVE`, ranges intersect, inclusive).
  - `Future<DateTime?> pickMonday(BuildContext context, {required DateTime initial})` — `showDatePicker` with `selectableDayPredicate: (d) => d.weekday == DateTime.monday`.
  - `PlanListQuery` gains `final bool clients` and `final String? clientId`; `fromUri` reads `kind=client` and `client`; `toUri` writes them; `withSearch` keeps kind and client.
  - `PlansRepository`: `list` passes `kind`/`clientId`; `Future<WorkoutPlan> assign(String templateId, {required String clientId, required DateTime startDate})`; `Future<WorkoutPlan> end(String id)`; `Future<WorkoutPlan> changeStart(String id, DateTime startDate)`.
  - `Future<WorkoutPlan?> showAssignPlanDialog(BuildContext context, {required WorkoutPlan template})` returns the created plan.
  - Strings (en / ro): `planKindTemplates` Templates / Șabloane; `planKindClients` Clients / Clienți; `planPhaseUpcoming` Upcoming / Urmează; `planPhaseCurrent` Current / În curs; `planPhaseFinished` Finished / Terminat; `planPhaseEnded` Ended / Încheiat; `planPaused` Paused / În pauză; `planAssign` Assign to client / Atribuie clientului; `planAssignTitle` Assign "{name}" / Atribuie „{name}"; `planStartDate` Start (Monday) / Început (luni); `planEndsOn` Ends {date} / Se termină {date}; `planOverlapWarning` This client already has a plan in these weeks: {names} / Clientul are deja un plan în aceste săptămâni: {names}; `planHasHistory` This plan has completed workouts; end it instead. / Planul are antrenamente efectuate; încheie-l în loc să-l ștergi.; `planClientFilterAll` All clients / Toți clienții.

Layout: the switch is a `SegmentedButton` above the search; client rows show `name`, `client full name`, `d MMM – d MMM yyyy`, phase chip, `Paused` label; client row menu has Open, Delete (no Duplicate); the client filter is `ClientPickerField(activeOnly: false, allLabel: planClientFilterAll)`.

- [ ] **Step 1: Failing tests:** `client_plan_dates_test` (`nextMonday` on Mon/Wed/Sun 2026-11-16/18/22 → 16/23/23 Nov; `planEndDate(16 Nov, 8)` = 10 Jan 2027; phase on 15/16 Nov, 10 Jan, 11 Jan and ended; `overlappingPlans` touching ranges overlap, adjacent don't, ENDED ignored); `plan_list_query_test` round-trips `kind=client&client=c1&q=x`; `plans_page_test`: switching to Clients updates the URL and lists client rows with phase chip and dates; delete answering `PLAN_HAS_HISTORY` shows `planHasHistory`; `assign_plan_dialog_test`: default start is next Monday, end line updates, overlap warning appears for an overlapping ACTIVE plan, Assign posts `{clientId, startDate}` and navigates to `/coach/workouts/plans/<newId>`.
- [ ] **Step 2:** Run `flutter test` on those files — FAIL.
- [ ] **Step 3:** Implement; `flutter gen-l10n`.
- [ ] **Step 4:** `flutter analyze` clean; `flutter test` PASS.
- [ ] **Step 5:** Commit `feat(app): client plans list and assign dialog`.

### Task 9: Client plan page (app)

**Files:**
- Create: `app/lib/features/coach/workouts/plans/client_plan_header.dart`
- Modify: `plans/plan_page.dart`, `plans/plan_grid.dart`, `plans/plan_week_list.dart`, `plans/plan_week_parts.dart`, `plans/plan_workout_card.dart`, `core/routing/router.dart` (`Routes.coachBooking` gains `String? planId`), `app_en.arb`, `app_ro.arb`
- Test: `plan_page_test.dart`

**Interfaces:**
- Consumes: Task 8 date helpers, `pickMonday`, repository `end` / `changeStart` / `delete`.
- Produces:
  - `Routes.coachBooking(String id, {Uri? back, String? planId})` → `…/calendar/<id>?plan=<planId>` when `planId` is set (Task 10 reads it).
  - `ClientPlanHeader` (client name, date range, phase chip, menu Change start… / End plan… / Delete plan…, read-only banner); menu visibility: ACTIVE relationship + ACTIVE plan → all three; ACTIVE relationship + ENDED plan → Delete only; PAUSED → none.
  - Week headers on client plans: `planWeekDates` "Week {n} · {range}" / "Săptămâna {n} · {range}".
  - Card: non-`PLANNED` → status icon, no Move/Remove; client-plan card `onOpen` → `context.go(Routes.coachBooking(id, planId: plan.id))`; template cards unchanged.
  - Strings (en / ro): `planChangeStart` Change start… / Schimbă începutul…; `planEnd` End plan… / Încheie planul…; `planEndConfirm` Planned workouts from today on will be removed. / Antrenamentele planificate de azi înainte vor fi șterse.; `planDelete` Delete plan… / Șterge planul…; `planEndedBanner` This plan has ended and can no longer be changed. / Planul a fost încheiat și nu mai poate fi modificat.; `planPausedBanner` The relationship with this client is paused; the plan is read-only. / Relația cu acest client este în pauză; planul este doar pentru citire.; `planWeekDates`.

- [ ] **Step 1: Failing tests** in `plan_page_test.dart`: client plan shows client name, `16 Nov – 10 Jan 2027` and "Week 2 · 23–29 Nov"; a `COMPLETED` card has no Move/Remove; ENDED plan: no "+", no Add week, banner, menu has only Delete; PAUSED: banner, no menu; End confirms then calls `/end` and reloads; Change start picks a Monday and calls `/start`; `PLAN_HAS_HISTORY` on delete shows `planHasHistory`; tapping a client card goes to `/coach/workouts/calendar/<id>?plan=<planId>`; a template page is unchanged (no client header, Assign shown).
- [ ] **Step 2:** Run — FAIL.
- [ ] **Step 3:** Implement; `flutter gen-l10n`.
- [ ] **Step 4:** `flutter analyze` clean; `flutter test` PASS.
- [ ] **Step 5:** Commit `feat(app): client plan page`.

### Task 10: Calendar marker and booking editor plan header (app)

**Files:**
- Modify: `core/routing/router.dart` (booking route `back`), `calendar/booking_tile.dart`, `calendar/calendar_month_view.dart`, `calendar/booking_header.dart`, `library/workout_editor_page.dart` (pass plan info), `app_en.arb`, `app_ro.arb`
- Test: `booking_editor_test.dart`, `calendar_views_test.dart`

**Interfaces:**
- Consumes: `Routes.coachBooking(…, planId:)`, `planDayLabel` (3b-2), `PlanDays` week maths in `plan_days.dart`.
- Produces:
  - Booking route: when `plan` query is present, `BookingTarget.back = Uri.parse(Routes.coachPlan(plan))`; otherwise as today.
  - `BookingHeader` gains `String? planLabel` ("{plan} · Week {n}, {day}", string `bookingPlanLabel`) and `VoidCallback? onOpenPlan`, and `DateTime? firstDate` / `DateTime? lastDate` limiting its date picker (plan range).
  - Plan marker: `Icons.view_week_outlined` (tooltip `bookingFromPlan` "From plan {name}" / "Din planul {name}") on week blocks and month chips when `planId != null`.
  - Server errors `OUT_OF_RANGE` / `PLAN_DAY_FULL` on save show as the date field's error (`bookingDateOutOfPlan` "Pick a day inside the plan" / "Alege o zi din intervalul planului"; `planDayFull` exists from 3b-2).

- [ ] **Step 1: Failing tests:** month and week views show the plan icon only for entries with `planId`; the booking editor for a plan workout shows "Strength 8w · Week 2, Wed", tapping it goes to the plan page; opened with `?plan=p1`, Back/Save return to `/coach/workouts/plans/p1`; save answering 400 `scheduledDate` `OUT_OF_RANGE` shows `bookingDateOutOfPlan`; a plain booking looks as before.
- [ ] **Step 2:** Run — FAIL.
- [ ] **Step 3:** Implement; `flutter gen-l10n`.
- [ ] **Step 4:** `flutter analyze` clean; `flutter test` PASS.
- [ ] **Step 5:** Commit `feat(app): plan workouts in the calendar`.

### Task 11: Verification

- [ ] **Step 1:** Full `cd backend && ./mvnw test`, `cd app && flutter analyze && flutter test` — all green; record counts.
- [ ] **Step 2:** The user runs the app (`docker compose up -d`, backend with `local` profile, `flutter run -d web-server --web-port 5173`) and checks: assign a template from its page (overlap warning on a second assign), client plan grid with dates, a calendar move inside/outside the range, End plan, Change start, delete with/without history, PAUSED client read-only.
- [ ] **Step 3:** Append a `## Verification (date)` section to this plan with the counts and the user's result; commit `docs: client plans verification notes`.

## Verification (2026-11-07)

- Executed subagent-driven: Tasks 1–10 each implemented and reviewed (spec + quality), then a whole-branch review. Its two Important findings (booking editor editable for ended-plan / non-PLANNED plan workouts with unmapped 409 codes; Delete offered on a paused client's plan) and three minors were fixed in one wave (9e0e25c, e071eda) and re-reviewed.
- Final run at e071eda: backend `./mvnw test` 502 tests, 0 failures; app `flutter analyze` clean, `flutter test` 639 passed.
- Rulings taken during execution: tightened `ck_workout_plan_ended_at` (templates can never carry `ended_at`; spec §3.1 updated); End computes "today" from the clock instant in the client's zone; the calendar path answers 404 `WORKOUT_NOT_FOUND` for a non-writable client; Delete plan returns to the Clients list; the booking editor loads the plan to limit the date picker to the plan range and to go read-only on ended plans; start times are not copied by duplicate week / assign; the move dialog shows no dates.
- Browser check by the user on 2026-11-07: approved ("looks good").
