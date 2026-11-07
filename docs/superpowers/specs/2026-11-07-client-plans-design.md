# Workouts 3b-3 – Client Plans: Design

**Date:** 2026-11-07
**Status:** design approved section by section; written spec awaiting review
**Scope:** sub-slice **3b-3** of slice 3 (Workouts, `docs/domain-model.md` §11), after 3b-2. The coach assigns a plan template to a client as a dated deep copy, edits that copy, and sees its workouts in the calendar. Backend + Flutter, coach side only (the client sees their workouts in 3c).
**Branch:** `feature/client-plans` (from master d35f0de)

---

## 1. Goal and success criteria

The coach builds a programme once (3b-2) and gives it to several clients, each starting on a chosen Monday. Each client gets their own copy: the coach adjusts it for that client without touching the template or other clients' copies. The copy's workouts are real dated workouts, the same kind the calendar already shows and the client will log in 3c.

Done when:
1. On a template, **Assign to client** (active client + Monday start) creates a client plan: a deep copy whose workouts carry `client_id` and `scheduled_date = start + day_index`, status `PLANNED`.
2. The **Plans** tab switches between **Templates** and **Clients**. Client plans show client, date range and phase (Upcoming / Current / Finished / Ended) and can be filtered by client.
3. A client plan opens in the same grid, with dated week headers. Add, move, remove, add/duplicate/delete week work as in 3b-2 and keep dates in sync. Workouts that are not `PLANNED` cannot be changed.
4. **Change start** (Monday) shifts every date while nothing has been done; **End plan** removes planned workouts from today on and makes the plan read-only; **Delete plan** works while nothing has been done.
5. Client-plan workouts appear in the coach calendar with a plan marker, open in the booking editor, and can be re-timed, moved within the plan's range, edited and deleted there.
6. Editing a template never changes client plans, and editing a client plan never changes the template or another client's plan.
7. Access follows decision #31: ACTIVE read + write, PAUSED read-only, ENDED (or another coach's client) 404.
8. All new strings exist in English and Romanian.
9. Backend tests (`./mvnw test`) and Flutter tests (`flutter test`) pass; `flutter analyze` is clean.
10. The user checks the running app and approves it.

## 2. Decisions

| # | Decision |
|---|---|
| C1 | Assign = **deep copy into a dated client plan** (plan, workouts, exercises, sets). Each workout gets `client_id` + `scheduled_date = start_date + day_index`, status `PLANNED`, and shows in the calendar. Only templates can be assigned. |
| C2 | `start_date` must be a **Monday** (week columns stay Mon–Sun). |
| C3 | Everything lives in the **Plans** tab with a **Templates / Clients** switch; "Assign to client" is on the template page. |
| C4 | **Overlapping** client plans for the same client are allowed; the assign dialog shows a non-blocking warning. |
| C5 | A client plan is edited like a template, dates kept in sync. Only `PLANNED` workouts can be changed (moved, edited, removed); others give 409. Past `PLANNED` workouts remain editable. |
| C6 | Plan `status` is `ACTIVE` or `ENDED`. **End plan** deletes `PLANNED` workouts dated today or later (client's timezone), sets `ENDED` + `ended_at`, and the plan becomes read-only. **Delete plan** only while every workout is `PLANNED`. The phase (Upcoming / Current / Finished) is derived from dates, not stored. |
| C7 | **Change start** (to another Monday) only while every workout is `PLANNED`. |
| C8 | In the calendar, plan workouts **behave like bookings**: edit, time, move to another date inside the plan's range (updates `day_index`), delete (removes it from the plan). |
| C9 | Approach: **the same tables and endpoints, made date-aware.** A template is `client_id IS NULL` (no `is_template` column); `end_date` is derived (`start_date + weeks × 7 − 1`), not stored. |
| C10 | Template edits never propagate to client plans; there is no re-sync. Duplicate is for templates only. |
| C11 | The client-facing view is slice **3c**, which reads the data this slice creates (`client_id`, `scheduled_date`, `status`, plan name and dates). |

## 3. Data model

### 3.1 Migration `V11__client_plan.sql`

`workout_plan` gains:

| Column | Type | Notes |
|---|---|---|
| client_id | uuid, null, FK → app_user `ON DELETE CASCADE` | null = template |
| source_template_id | uuid, null, FK → workout_plan `ON DELETE SET NULL` | the template it was copied from |
| start_date | date, null | always a Monday |
| status | varchar(20), null | `ACTIVE`, `ENDED` |
| ended_at | timestamptz, null | set when ended |

CHECK constraints:
- `ck_workout_plan_client_fields`: `client_id`, `start_date` and `status` are all null or all set.
- `ck_workout_plan_start_monday`: `start_date IS NULL OR EXTRACT(ISODOW FROM start_date) = 1`.
- `ck_workout_plan_status`: `status IS NULL OR status IN ('ACTIVE','ENDED')`.
- `ck_workout_plan_ended_at`: `(status IS NOT DISTINCT FROM 'ENDED' AND ended_at IS NOT NULL) OR (status IS DISTINCT FROM 'ENDED' AND ended_at IS NULL)` (a template has a null `status`, so it rejects any `ended_at`).
- `ck_workout_plan_source_template`: `source_template_id IS NULL OR client_id IS NOT NULL`.

Index: `ix_workout_plan_client` on `client_id` `WHERE client_id IS NOT NULL`.

`workout`: drop `ck_workout_plan_not_booking`. A client-plan workout has `workout_plan_id` + `day_index` + `client_id` + `scheduled_date`. The service guarantees the workout's `client_id` equals the plan's and `scheduled_date = start_date + day_index`; the database does not (cross-table).

### 3.2 Existing code

- `WorkoutPlan` entity gains the five fields plus helpers `isTemplate()`, `endDate()`, `isEnded()`.
- Library queries are unchanged (`client_id IS NULL AND workout_plan_id IS NULL`).
- `CalendarQuery` already selects `client_id IS NOT NULL`, so client-plan workouts appear without a filter change; it joins `workout_plan` for the name.
- `ScheduledWorkoutService` gains the plan-aware path (§5.6).
- `PlanDays` gains `dateOf(LocalDate start, int dayIndex)` and `endDate(LocalDate start, int weeks)`.

### 3.3 Domain model changes (v0.14, decision #39)

The `workout_plan` table loses the placeholder rows `is_template`, `end_date` and the statuses `DRAFT/COMPLETED/ARCHIVED`, and gets the columns above. The `workout` section notes that a plan workout of a client plan is also dated (CHECK dropped). Decision #39 records C1–C11.

## 4. API

All under `/coach/workout-plans`, written in `docs/api/openapi.yaml` first.

**Changed:**
- `GET /coach/workout-plans` gains `kind=TEMPLATE|CLIENT` (default `TEMPLATE`) and optional `clientId` (only with `CLIENT`). Templates sort as today; client plans sort by `startDate` desc, then name. Client plans of clients the coach can no longer read (ENDED relationship) are not listed.
- `WorkoutPlanSummary` and `WorkoutPlan` gain nullable `clientId`, `clientFirstName`, `clientLastName`, `startDate`, `endDate`, `status`, `sourceTemplateId`, `relationshipStatus` (all null on templates).
- `PlanWorkoutSummary` gains nullable `scheduledDate` and `status`.
- `CalendarEntry` and `ScheduledWorkout` gain nullable `planId`, `planName`, `dayIndex`.

**New:**
- `POST /{id}/assign` `{clientId, startDate}` → 201 `WorkoutPlan` (the new client plan).
- `POST /{id}/end` → 200 `WorkoutPlan`.
- `POST /{id}/start` `{startDate}` → 200 `WorkoutPlan`.

**Errors:**
| Status | Code | When |
|---|---|---|
| 404 | – | plan not the coach's, or client not readable (writes: not writable) |
| 400 | `NOT_MONDAY` (field `startDate`) | assign / change start with a non-Monday |
| 400 | `OUT_OF_RANGE` (field `scheduledDate`) | calendar move outside the plan's range |
| 409 | `PLAN_NOT_TEMPLATE` | assign or duplicate on a client plan |
| 409 | `PLAN_ENDED` | any write on an ended plan |
| 409 | `PLAN_HAS_HISTORY` | change start or delete while some workout is not `PLANNED` |
| 409 | `WORKOUT_NOT_PLANNED` | change, move or remove a workout that is not `PLANNED`; delete week touching one |
| 409 | `PLAN_DAY_FULL` | calendar move into a day that already has 5 plan workouts |

Existing 3b-2 errors (week/day range, `MAX_WEEKS`, day cap on add/move) keep their codes.

## 5. Backend rules

### 5.1 Assign
Lock the template (`findForUpdateByIdAndCoachId`), 409 `PLAN_NOT_TEMPLATE` if it has a client. Require write access to the client (`ClientAccessPolicy.requireWriteAccess`, 404 otherwise). Check Monday (400). Create the client plan (name, description, weeks copied; `status = ACTIVE`; `source_template_id`), then deep-copy every workout with `copyInto` extended to set `client_id`, `scheduled_date`, `status = PLANNED`, keeping each workout's day order (`now + i µs`). The overlap warning is computed in the app.

### 5.2 Guard for client-plan writes
Every write on a client plan except Delete: lock the plan, require write access to its client (404), 409 `PLAN_ENDED` if ended. Delete skips the ended check (§5.5). Reads use `requireReadAccess`. Template paths are unchanged.

### 5.3 Grid operations on a client plan
- **Add** (copy a library workout into a day): as 3b-2, plus `client_id`, `scheduled_date`, `PLANNED`.
- **Update** (plan-scoped PUT), **move**, **remove**: 409 `WORKOUT_NOT_PLANNED` if the workout isn't `PLANNED`. Move updates `day_index` and `scheduled_date` together.
- **Add week**: as 3b-2 (the end date grows).
- **Duplicate week**: copies the week's workouts (their planned content) as new `PLANNED` workouts in the appended week, dated.
- **Delete week n**: 409 `WORKOUT_NOT_PLANNED` if week n or any later week holds a workout that isn't `PLANNED` (they would be deleted or shifted). The shift moves `day_index` and `scheduled_date` back 7 days in one update.

### 5.4 Change start
Guard (§5.2); 409 `PLAN_HAS_HISTORY` if any workout isn't `PLANNED`; 400 `NOT_MONDAY`; one bulk update `scheduled_date = new_start + day_index`.

### 5.5 End and delete
- **End**: guard; "today" = the Clock's date in the client's timezone (`AppUser.getTimezone()`); delete `PLANNED` workouts with `scheduled_date >= today`; `status = ENDED`, `ended_at = now`. `weeks` is unchanged.
- **Delete** a client plan: write access; 409 `PLAN_HAS_HISTORY` if any workout isn't `PLANNED`; otherwise delete it with its workouts. Deleting an ENDED plan is allowed under the same rule.
- Deleting a **template** keeps its client plans (`source_template_id` → null).

### 5.6 Calendar / booking path
`ScheduledWorkoutService` get / update / delete on a workout with `workout_plan_id`: read the workout, lock its plan, then lock the workout (same lock order as grid writes). Guard (§5.2).
- **Update**: 409 `WORKOUT_NOT_PLANNED` if not `PLANNED` (plain bookings keep `WORKOUT_COMPLETED`). A new date must be within `start_date … end_date` (400 `OUT_OF_RANGE`) and the target day must have < 5 plan workouts (409 `PLAN_DAY_FULL`); a date change sets `day_index` and `created_at = now` (last in its day). Time and content rules are those of bookings (#37).
- **Delete**: removes the workout from the plan; not `PLANNED` → 409.
- Plain bookings behave exactly as before.

### 5.7 Unchanged
Template edits never reach client plans. Deleting the client cascades their plans; deleting the coach cascades too (§10 #2 stays open). Concurrency is last-write-wins except where locks are noted.

## 6. Frontend

**Plans tab**
- A Templates | Clients switch, kept in the URL (`?kind=client`).
- Client rows: plan name, client name, `16 Nov – 10 Jan 2027`, phase chip (Upcoming / Current / Finished from dates and the device's today, or Ended), "Paused" label for a paused client.
- Filters: name search and a client filter (readable clients).
- Row menu: Open, Delete (confirm). `PLAN_HAS_HISTORY` shows "This plan has completed workouts; end it instead." No Duplicate for client plans.

**Template page**
- **Assign to client** opens a dialog: client picker (ACTIVE clients, reusing the calendar's `ClientPickerField`), Monday-only date picker defaulting to the next Monday (today if Monday), an "Ends Sun, 10 Jan 2027" line, and an overlap warning from `GET ?kind=CLIENT&clientId=` (ACTIVE plans whose ranges intersect). Assign opens the new client plan.

**Client plan page** (the same plan page, client-aware)
- Header: plan name, client name, date range, phase/status chip; menu with Change start… (Monday picker), End plan… (confirm: "Planned workouts from today on will be removed"), Delete plan… (confirm). No Assign, no Duplicate.
- Week headers: "Week 2 · 16–22 Nov".
- A non-`PLANNED` card shows its status icon and has no Move / Remove.
- ENDED plan or PAUSED client: read-only page (no "+", card menus, Add week) with a short banner saying why. The header menu keeps only Delete plan… on an ENDED plan (ACTIVE client) and is hidden for a PAUSED client.
- Opening a card opens the **booking editor** (calendar route) with back pointing to the plan page; its header shows "Strength 8w · Week 2, Wed". Template cards still open the 3b-2 plan-copy editor.

**Calendar**
- Plan workouts show a small plan icon on month chips and week blocks.
- The booking editor header shows the plan name, linking to the plan page; `OUT_OF_RANGE` and `PLAN_DAY_FULL` show on the date field.

**Strings:** all new strings in `app_en.arb` and `app_ro.arb`.

## 7. Testing

**Backend** (Testcontainers, `MutableClock`):
- `ClientPlanAssignTest`: deep copy with dates and `PLANNED`; template unchanged; non-Monday 400; assigning a client plan 409; PAUSED / ENDED / other coach's client 404; empty template assignable.
- `ClientPlanGridTest`: add / move / remove / week ops keep `scheduled_date = start + day_index`; non-`PLANNED` → 409 `WORKOUT_NOT_PLANNED`; delete week blocked by a locked workout in week n or later; ENDED → 409 `PLAN_ENDED`; PAUSED read-only.
- `ClientPlanLifecycleTest`: End uses the client's timezone (clock near midnight, non-UTC zone), removes only `PLANNED` from today, keeps history; Change start `PLAN_HAS_HISTORY` and the date shift; Delete blocked by history; deleting a template keeps client plans with `source_template_id` null.
- List and calendar: `kind` / `clientId` filters and order; ENDED-relationship plans hidden; template edits don't reach client plans; `CalendarEntry` / `ScheduledWorkout` plan fields; booking-editor update / delete on plan workouts (`OUT_OF_RANGE`, `PLAN_DAY_FULL`, delete removes from plan); plain bookings unchanged.
- `SchemaConstraintsTest` for the V11 CHECKs; `PlanDaysTest` for `dateOf` / `endDate`; `OpenApiContractCoverageTest` stays green.

**App** (flutter_test):
- Plans tab switch and URL, phase chip, delete error message.
- Assign dialog: Monday-only, default, end line, overlap warning, opens the new plan.
- Client plan page: dated headers, locked cards, ENDED and PAUSED read-only with banner, End / Change start / Delete call the repository and reload.
- Calendar: plan marker; booking editor plan header, back route, server errors on the date field.

## 8. Delivery order

1. Contract, V11, entity, `PlanDays` date helpers, schema tests.
2. Assign.
3. List (`kind`, `clientId`) and client-plan reads.
4. Date-aware grid operations and the client-plan guard.
5. End, change start, delete.
6. Calendar / booking path.
7. App: repository, Plans tab switch, assign dialog.
8. App: client plan page.
9. App: calendar marker and booking-editor plan header.
10. Browser check by the user.

Docs (this spec, domain model v0.14 with #39, the CLAUDE.md workout-kinds rule) are committed before Task 1.

## 9. Out of scope

- Client-facing view of plans and workouts (3c, see C11).
- Progress / adherence stats, notifications.
- Re-syncing a client plan from an edited template.
- Drag and drop; recurring bookings outside plans.
