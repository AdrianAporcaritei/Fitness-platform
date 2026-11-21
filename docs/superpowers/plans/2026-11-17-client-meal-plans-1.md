# Nutrition 6b-1 (assign meal plans, read-only day screen) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A coach assigns a meal-plan template to a client from a start date for 1–90 days. The template's cycle repeats over those days as dated copies. The client opens **Meals** and sees each day in the layout of the reference screens: a week strip, a day summary and meal cards with kcal, macros and fibre. The coach opens the same day screen from the client's page, can see the client's plans there, and can end or delete a plan. Nothing in a client's plan is editable yet; editing comes in 6b-2.

**Architecture:**
- **Data:** no migration. V20 already has every client-copy column (`client_id`, `source_template_id`, `start_date`, `length_days`, `status`, `ended_at`, the `original_*` columns, `added_by_client`, `is_removed`).
- **Backend:** a new `ClientMealPlanService` handles assign, list, end and delete. A new `ClientMealDayService` handles the day range and the day detail.
  - Assigning deep-copies day `d` (0 … `lengthDays − 1`) from template day `d mod cycleDays` with `MealPlanDays.copyDay`, then marks the copied values as planned (`original_*` = the current values).
  - Overlap is checked while the coach–client link row is locked.
  - The day range sums the stored item values with one JDBC query, `ClientMealDayQuery`.
  - The day detail reuses `MealPlanResponses` for its meals.
- **App:**
  - A client-meal-plans repository with providers.
  - An **Assign to client** dialog on the template page.
  - A shared `MealDayScreen` (week strip, day summary card, meal cards), used by the client's Meals page and by a new coach route `/coach/clients/:id/meals`.
  - A **Meal plans** card on the coach's view of the client page, with End and Delete.

**Tech Stack:** Spring Boot 4.1.1 / Java 21, JPA, `NamedParameterJdbcTemplate`, Testcontainers + MockMvc; Flutter web, Riverpod, go_router, swagger_parser/freezed generated client. No new dependencies.

**Spec:** `docs/superpowers/specs/2026-11-13-nutrition-meal-plans-design.md` (§5.4 reads, assign, end and delete; §5.5; §6 "Assignment", "Totals"; §7.1 Assign dialog and the client page entry; §7.2 items 1–3 and the locked/no-plan states; §8 row 6b), with its 2026-11-17 amendment. Domain model v0.24 (decision **#48**).

## Global Constraints

- **Branch:** `feature/client-meal-plans-1` from master, after the plan commit. **No migration.** If a task finds it needs one, stop and ask.
- **Contract and generated code:**
  - Contract first, in `docs/api/openapi.yaml`. The tag is `meal-plans` for assign and `client-meal-plans` for the `/clients/{clientId}/…` paths.
  - Regenerate with `cd app && dart run swagger_parser && dart run build_runner build -d`.
  - Never hand-edit or `dart format` `app/lib/core/api/generated/` or `app/lib/core/l10n/app_localizations*.dart`.
- **Backend packages:** code goes in `com.anafitlab.backend.nutrition`. Tests go in `backend/src/test/java/com/anafitlab/backend/nutrition/`.
- **Client's today:** `LocalDate.now(clock.withZone(ZoneId.of(client.getTimezone())))`, where the client is the `AppUser` row. Put it in one helper, `ClientDates.today(AppUser)`, in `nutrition/service`. Tests use `MutableClock`.
- **Day dates:** the day with `day_index = i` of a client plan falls on `start_date + i`. A plan's `endDate` = `start_date + length_days − 1`.
- **Access (spec §5.5):**
  - Every `/clients/{clientId}/…` endpoint first checks `ClientAccessPolicy`: `requireReadAccess` for GETs and `requireWriteAccess` for end and delete. Failure → 404 `CLIENT_NOT_FOUND`.
  - A COACH then sees only plans with `coach_id` = caller. A previous coach's plans are invisible: they are absent from lists and ranges, and the day endpoint answers 404.
  - A CLIENT sees all their own plans, whichever coach made them.
  - ADMIN gets nothing.
  - Security matchers:
    - `POST /clients/*/meal-plans/*/end` and `DELETE /clients/*/meal-plans/*` → COACH only.
    - `GET /clients/*/meal-plans` and `GET /clients/*/meal-days`, `/clients/*/meal-days/*` → COACH or CLIENT.
    - `/meal-plans/**` stays COACH only, and that covers assign.
  - A plan id that isn't this client's, or isn't visible to the caller → 404 `MEAL_PLAN_NOT_FOUND`.
- **Assign (`POST /meal-plans/{id}/assign`):**
  - The body is `{clientId, startDate, lengthDays}`, all three required; `lengthDays` is 1–90 (`OUT_OF_RANGE`).
  - Checks, in this order:
    1. Bean validation.
    2. The template must be the caller's own, loaded with the plan lock (`loadOwnForUpdate`, made package-visible or exposed as `loadOwnTemplateForUpdate`), else 404 `MEAL_PLAN_NOT_FOUND`.
    3. Lock the link: `CoachClientRepository.findCurrentByCoachIdAndClientIdForUpdate`, which must be ACTIVE, else 404 `CLIENT_NOT_FOUND`.
    4. `startDate` < the client's today → 400 `VALIDATION_FAILED`, field `startDate`, code **`IN_PAST`**.
    5. Overlap with any plan of the client, ACTIVE or ENDED, from **any** coach → 409 **`MEAL_PLAN_OVERLAP`**. Two ranges overlap when `a.start ≤ b.end && b.start ≤ a.end`.
  - The copy:
    - `coach_id` = caller, `client_id`, `source_template_id` = template, `name`, `description` and `cycle_days` from the template, `start_date`, `length_days`, `status` ACTIVE.
    - Day `d` = `MealPlanDays.copyDay(templateDay[d % cycleDays], d)`, then `MealPlanDays.markPlanned(day)`, which sets:
      - `original_quantity_g`, `original_portion_count` and `original_servings` on every item to its current values;
      - `original_quantity_g` on every ingredient to its `quantity_g`;
      - `added_by_client` false, `is_removed` false, `modified_by` / `modified_at` null.
  - The stored values are copied as they are; nothing is re-snapshotted, so deleted foods and recipes in the template come along.
  - Returns 201 `ClientMealPlan`.
- **`ClientMealPlan` (response):** `id`, `name`, `templateId` (nullable), `cycleDays`, `startDate`, `endDate`, `lengthDays`, `status` (`ACTIVE` | `ENDED`), `endedAt` (nullable), `createdAt`.
- **List (`GET /clients/{clientId}/meal-plans`):** an array of `ClientMealPlan` visible to the caller, newest `startDate` first. There is no paging (a client has few plans).
- **Range (`GET /clients/{clientId}/meal-days?from&to`):**
  - Both parameters are optional ISO dates.
    - Both absent → Monday … Sunday of the client's today.
    - Only one present → 400, field = the missing one, `REQUIRED`.
    - `to < from`, or more than **62** days inclusive → 400, field `to`, `OUT_OF_RANGE`.
  - Response `MealDayRange {today, from, to, days: [MealDaySummary {date, planId, totals: Nutrients}]}`. `days` holds only the dates in the range that have a day visible to the caller, ascending.
  - The totals are SQL sums of the stored values of `meal_item` rows with `is_removed = false`, with an empty day → 0.0. They equal `MealPlanCalculator.dayTotals`.
- **Day (`GET /clients/{clientId}/meal-days/{date}`):**
  - `ClientMealDay {date, today, planId, planName, planStatus, dayIndex, notes, meals: [Meal], totals: Nutrients}`. `Meal` is the existing 6a schema, with items and ingredients, built by `MealPlanResponses`.
  - No visible plan day on that date → 404 **`MEAL_DAY_NOT_FOUND`**.
- **End (`POST /clients/{clientId}/meal-plans/{id}/end`):** coach, ACTIVE link.
  - Already ENDED → 409 `PLAN_ENDED` (existing code).
  - `startDate` > the client's today → 409 **`PLAN_NOT_STARTED`**.
  - Otherwise:
    - delete the days with `day_index > today − startDate`;
    - set `length_days = today − startDate + 1`, `status = ENDED` and `ended_at = now`;
    - return 200 `ClientMealPlan`.
- **Delete (`DELETE /clients/{clientId}/meal-plans/{id}`):** coach, ACTIVE link. Only while `startDate` > the client's today, else 409 **`PLAN_STARTED`**. A hard delete with cascade; returns 204.
- **Template independence:** saving, deleting or shortening the template after assigning changes nothing in the copy. Deleting the template sets the copy's `templateId` to null.
- **Errors:**
  - New error codes: `MEAL_PLAN_OVERLAP` (409), `MEAL_DAY_NOT_FOUND` (404), `PLAN_STARTED` (409), `PLAN_NOT_STARTED` (409). New field code: `IN_PAST`.
  - Each gets messages in `messages.properties` and `messages_ro.properties`, following the existing keys; `error_<CODE>` in `app_en.arb` and `app_ro.arb`; and an entry in `app/lib/core/errors/error_messages.dart`.
  - Texts (EN / RO):
    - `MEAL_PLAN_OVERLAP`: "The client already has a meal plan on some of these days." / "Clientul are deja un plan alimentar în unele dintre aceste zile."
    - `MEAL_DAY_NOT_FOUND`: "There is no meal plan for this day." / "Nu există plan alimentar pentru această zi."
    - `PLAN_STARTED`: "This plan has already started. End it instead." / "Planul a început deja. Încheie-l în loc să-l ștergi."
    - `PLAN_NOT_STARTED`: "This plan hasn't started yet. Delete it instead." / "Planul nu a început încă. Șterge-l în loc să-l închei."
    - `IN_PAST`: "The date can't be in the past." / "Data nu poate fi în trecut."
- **App:**
  - Romanian decimal comma (`nutritionNumber`). Every new UI string goes in both arb files.
  - Pages work from 390 px up, with a centred column of max width 720. Colours come from `AppTokens`.
  - Reuse what exists: `ClientPickerField(activeOnly: true)`, `SectionCard`, `FoodItemRow` / `ItemTitle` / `ItemValues` / `mealItemTags`, `MealItemIngredientsList`, `mealTypeLabel`, `list_page_parts.dart`. The app never does nutrition maths beyond the percentages of the summary bars and the ring.
- **Git and tests:**
  - Never run `git add -A` or `git add .`. The untracked `docs/design/*` folders and the modified `app/test/core/validation/validators_test.dart` belong to the user: don't stage them.
  - Commit trailer: `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
  - Backend: `cd backend && ./mvnw test`, with Docker running. Task 1 may use `-Dtest='!OpenApiContractCoverageTest'`; from Task 3 on, the full suite must pass.
  - App: `cd app && flutter analyze` must be clean and `flutter test` must pass.

## Review Focus

1. **Cycle repetition across the boundary.** A 7-day cycle over 10 days: day 7 holds template day 0 and day 9 holds template day 2, with equal totals and independent rows. Pinned by `assignRepeatsCycle` (Task 2).
2. **The client's today near midnight.** A client in `Pacific/Auckland` whose today is already the 18th while UTC is still the 17th: start 17th → `IN_PAST`, and ending on their 18th keeps day indexes 0 … (18 − start). Pinned by `inPastUsesClientTimezone` (Task 2) and `endUsesClientToday` (Task 4).
3. **Overlap rules.** Overlap with an ENDED plan counts, using its shortened range. Ranges that touch (one ends on the 10th, the next starts on the 11th) are allowed. Another coach's earlier plan for the same client also blocks. Pinned by `overlapRules` (Task 2).
4. **A new coach does not see the old coach's plans,** but the client still does. Pinned by `previousCoachPlansHiddenFromNewCoach` (Task 3).
5. **The template changes after assigning** (day saved, day deleted, template deleted): the copy is unchanged and `templateId` becomes null. Pinned by `templateEditsDoNotReachCopy` (Task 2).

---

### Task 1: Contract, messages and generated client

**Files:**
- Modify: `docs/api/openapi.yaml`, `backend/src/main/resources/messages.properties`, `messages_ro.properties`, `app/lib/core/l10n/app_en.arb`, `app_ro.arb`, `app/lib/core/errors/error_messages.dart`
- Regenerate: `app/lib/core/api/generated/`, `app/lib/core/l10n/app_localizations*.dart`

**Interfaces:**
- Produces:
  - Schemas: `AssignMealPlanRequest`, `ClientMealPlan`, `MealDayRange`, `MealDaySummary`, `ClientMealDay` (as in Global Constraints).
  - Operations (operationIds): `assignMealPlan`, `listClientMealPlans`, `listClientMealDays`, `getClientMealDay`, `endClientMealPlan`, `deleteClientMealPlan`.
  - Every response and error code is documented, including the 400 field codes.

- [ ] **Step 1:** Write the paths and schemas. Error codes per operation:
  - `assignMealPlan`: 400 (`REQUIRED`, `OUT_OF_RANGE`, `IN_PAST`), 404 `MEAL_PLAN_NOT_FOUND` / `CLIENT_NOT_FOUND`, 409 `MEAL_PLAN_OVERLAP`.
  - `listClientMealDays`: 400 (`REQUIRED`, `OUT_OF_RANGE`).
  - `getClientMealDay`: 404 `MEAL_DAY_NOT_FOUND` / `CLIENT_NOT_FOUND`.
  - `endClientMealPlan`: 409 `PLAN_ENDED` / `PLAN_NOT_STARTED`.
  - `deleteClientMealPlan`: 409 `PLAN_STARTED`.
  - Plus 404 `MEAL_PLAN_NOT_FOUND` / `CLIENT_NOT_FOUND` on the ones that take a plan or client.
- [ ] **Step 2:** Add the messages and arb texts from Global Constraints, and the `error_messages.dart` entries.
- [ ] **Step 3:** Regenerate the client and run `flutter gen-l10n` if the project doesn't generate on analyze. Then `cd app && flutter analyze` → clean.
- [ ] **Step 4:** Commit `feat(api): client meal plans contract (6b-1)`, with the generated files in a separate commit, `chore(app): regenerate API client`.

### Task 2: Assign and list client plans

**Files:**
- Create:
  - `nutrition/service/ClientMealPlanService.java`, `nutrition/service/ClientDates.java`;
  - `nutrition/controller/ClientMealPlanController.java`;
  - `nutrition/dto/AssignMealPlanRequest.java`, `ClientMealPlanResponse.java`;
  - test `ClientMealPlansTest.java`.
- Modify:
  - `MealPlanDays.java` (`markPlanned`);
  - `MealPlanRepository.java` (`List<MealPlan> findByClientIdOrderByStartDateDesc(UUID clientId)`);
  - `MealPlanService.java` (expose the locked template load);
  - `MealPlanController.java` (assign route, or put it in the new controller);
  - `SecurityConfig.java`.

**Interfaces:**
- Consumes: `MealPlanDays.copyDay(MealPlanDay, int)`, `ClientAccessPolicy`, `CoachClientRepository.findCurrentByCoachIdAndClientIdForUpdate`, `AppUserRepository`, `Clock`.
- Produces:
  - `ClientDates.today(AppUser client)` → `LocalDate`, and `ClientDates.endDate(MealPlan)` → `LocalDate`.
  - `ClientMealPlanService.assign(CurrentUser, UUID templateId, AssignMealPlanRequest)` → `ClientMealPlanResponse`, and `list(CurrentUser, UUID clientId)` → `List<ClientMealPlanResponse>`.
  - `ClientMealPlanService.visiblePlans(CurrentUser, UUID clientId)` → `List<MealPlan>`, the plans the caller may see after the access check (a coach's own only; a client's all). Task 3 uses it.
  - `ClientMealPlanResponse.of(MealPlan)`.

- [ ] **Step 1: Failing tests** in `ClientMealPlansTest`. Use `MutableClock` set to a fixed instant, and build templates with saved days through the 6a endpoints.
  - `assignCreatesDatedCopy`: 201. It has the fields; `endDate` = start + length − 1; `status` ACTIVE; `templateId` set; the list returns it.
  - `assignRepeatsCycle`: a 7-day template whose days have distinct notes or items, assigned for 10 days. Day 7's content = template day 0, and day 9's = template day 2. Check through the DB or the Task 3 endpoint (the DB is fine in this task). The rows have new ids.
  - `assignMarksPlannedValues`: every copied item has `original_*` = its current values, and every ingredient has `original_quantity_g` = `quantity_g`, `added_by_client` false and `is_removed` false.
  - `assignCopiesDeletedFoodAndRecipe`: the template's food and recipe were deleted after the day was saved; assigning still works and keeps their values.
  - `inPastUsesClientTimezone`: the client's timezone is `Pacific/Auckland` and the clock is 2026-11-17T12:00Z (the client's 18th). Start 2026-11-17 → 400 `startDate` `IN_PAST`; start 2026-11-18 → 201.
  - `lengthOutOfRange`: 0 and 91 → 400 `OUT_OF_RANGE`; missing fields → `REQUIRED`.
  - `overlapRules`:
    - an existing plan 10th … 19th: a new plan 15th … 20th → 409 `MEAL_PLAN_OVERLAP`; 20th … 25th → 201; 5th … 9th → 201;
    - an ENDED plan's shortened range counts (set its row in the DB);
    - a plan by a previous coach (link ENDED, new coach ACTIVE) also blocks.
  - `templateEditsDoNotReachCopy`: after assigning, save template day 0 with different content, delete template day 1, then delete the template. The copy's content and totals are unchanged and `templateId` is null.
  - `accessRules`:
    - another coach's template → 404 `MEAL_PLAN_NOT_FOUND`;
    - a PAUSED or ENDED link, or no link → 404 `CLIENT_NOT_FOUND`;
    - CLIENT calling assign → 403;
    - list: the client sees their own plans; the coach with a PAUSED link sees them; a stranger coach → 404; ADMIN → 403 or 404, as the matcher gives.
  - `concurrentAssignsDoNotOverlap`: with `RowLockRace`, hold the link lock in another transaction, start an overlapping assign, and check in `pg_stat_activity` that it blocks. Then commit a plan from the holder; the request gets 409.
- [ ] **Step 2:** `./mvnw test -Dtest=ClientMealPlansTest` → FAIL.
- [ ] **Step 3:** Implement, following the order in Global Constraints. Overlap = load `findByClientIdOrderByStartDateDesc` after taking the link lock, then test the ranges in Java.
- [ ] **Step 4:** Same command → PASS; `MealPlanTemplatesTest` → PASS.
- [ ] **Step 5:** Commit `feat(backend): assign meal-plan templates to clients`.

### Task 3: Day range and day detail

**Files:**
- Create:
  - `nutrition/service/ClientMealDayService.java`;
  - `nutrition/repository/ClientMealDayQuery.java` (JDBC);
  - `nutrition/dto/MealDayRangeResponse.java`, `MealDaySummaryResponse.java`, `ClientMealDayResponse.java`;
  - test `ClientMealDaysTest.java`.
- Modify: `ClientMealPlanController.java` (or a new `ClientMealDayController.java`), `MealPlanResponses.java` (expose `MealResponse meals(MealPlanDay, String language, UUID callerId)`, built with one food and one recipe lookup for that day, the same way as `of`).

**Interfaces:**
- Consumes: `ClientMealPlanService.visiblePlans`, `ClientDates.today`, `MealPlanResponses`.
- Produces:
  - `ClientMealDayQuery.totals(Collection<UUID> planIds, …)` → `Map<UUID planId, Map<Integer dayIndex, Nutrients>>` for days that exist. One SQL statement: `meal_plan_day` LEFT JOIN `meal` LEFT JOIN `meal_item` (`is_removed = false`), `GROUP BY` plan and day, `COALESCE(SUM(...), 0.0)`, restricted to the indexes in range.
  - `ClientMealDayService.range(CurrentUser, UUID clientId, LocalDate from, LocalDate to)` and `day(CurrentUser, UUID clientId, LocalDate date, String language)`.

- [ ] **Step 1: Failing tests** in `ClientMealDaysTest`:
  - `defaultRangeIsClientWeek`: no params, client today Wednesday 2026-11-18 → `from` Monday the 16th, `to` Sunday the 22nd, `today` the 18th.
  - `rangeListsOnlyPlannedDates`: a plan 18th … 20th; range 16th … 22nd → three dates with their plan id. Totals equal the day endpoint's totals, and an empty day gives 0.0.
  - `rangeSpansTwoPlans`: plans 10th … 14th and 15th … 20th; range 12th … 16th → five dates, the right plan id each.
  - `rangeValidation`: only `from` → 400 `to` `REQUIRED`; `to` before `from` → `OUT_OF_RANGE`; 63 days → `OUT_OF_RANGE`; 62 days → 200.
  - `dayDetail`: meals with items, a recipe item with ingredients, the per-meal and day totals, `dayIndex`, `planName`, `planStatus`, `notes`, `today`. Food names follow `Accept-Language` (a library food in RO).
  - `dayWithoutPlan404`: `MEAL_DAY_NOT_FOUND`; this includes a date after an ENDED plan's shortened end.
  - `previousCoachPlansHiddenFromNewCoach`: the old coach's plan exists. The new coach's range omits it and its day → 404; the client's range includes it and its day → 200.
  - `accessRules`: the client reads their own days; a coach with a PAUSED link reads them; a stranger coach and an ENDED link → 404 `CLIENT_NOT_FOUND`; another client → 404.
- [ ] **Step 2:** `./mvnw test -Dtest=ClientMealDaysTest` → FAIL.
- [ ] **Step 3:** Implement. A date maps to the visible plan with `start ≤ date ≤ endDate`, at index `date − start`. Load that one day with its meals and items for the detail.
- [ ] **Step 4:** Same command → PASS; full `./mvnw test` → PASS, including `OpenApiContractCoverageTest`.
- [ ] **Step 5:** Commit `feat(backend): client meal days range and detail`.

### Task 4: End and delete a client plan

**Files:**
- Modify: `ClientMealPlanService.java`, `ClientMealPlanController.java`, `MealPlanRepository.java` (`@Lock(PESSIMISTIC_WRITE) Optional<MealPlan> findForUpdateByIdAndClientIdAndCoachId(UUID id, UUID clientId, UUID coachId)`); test `ClientMealPlansTest.java`

**Interfaces:**
- Produces: `ClientMealPlanService.end(CurrentUser, UUID clientId, UUID planId)` → `ClientMealPlanResponse`, and `delete(CurrentUser, UUID clientId, UUID planId)`.

- [ ] **Step 1: Failing tests:**
  - `endShortensToToday`: a plan started 3 days ago, 10 days long. End → 200, `ENDED`, `endedAt` set, `lengthDays` 4, and day rows 0 … 3 remain. The range shows nothing after today.
  - `endUsesClientToday`: the Auckland client from Task 2's test; the kept indexes follow the client's date.
  - `endOnStartDay`: started today → `lengthDays` 1.
  - `endBeforeStart409`: `PLAN_NOT_STARTED`. `endTwice409`: `PLAN_ENDED`.
  - `deleteBeforeStart`: 204, and the rows are gone. `deleteAfterStart409`: `PLAN_STARTED` (start = today counts as started).
  - `endAndDeleteAccess`:
    - a PAUSED link → 404 `CLIENT_NOT_FOUND`;
    - a CLIENT → 403;
    - another coach's plan for the same client (an earlier link) → 404 `MEAL_PLAN_NOT_FOUND`;
    - a plan id of another client → 404 `MEAL_PLAN_NOT_FOUND`.
  - `endedPlanFreesLaterDates`: after ending, assigning from tomorrow works.
- [ ] **Step 2:** `./mvnw test -Dtest=ClientMealPlansTest` → FAIL.
- [ ] **Step 3:** Implement. End removes the later days from `plan.getDays()` (orphan removal), sets the fields, then flushes.
- [ ] **Step 4:** Full `./mvnw test` → PASS.
- [ ] **Step 5:** Commit `feat(backend): end and delete client meal plans`.

### Task 5: App repository and Assign dialog

**Files:**
- Create:
  - `app/lib/features/nutrition/client_plans/client_meal_plans_repository.dart`;
  - `app/lib/features/nutrition/coach/assign_meal_plan_dialog.dart`;
  - tests under `app/test/features/nutrition/`.
- Modify: `coach/meal_plan_page.dart` (an **Assign to client** action in the page menu or header).

**Interfaces:**
- Produces:
  - `ClientMealPlansRepository`: `assign(String templateId, AssignMealPlanRequest)`, `list(String clientId)`, `days(String clientId, {DateTime? from, DateTime? to})`, `day(String clientId, DateTime date)`, `end(String clientId, String planId)`, `delete(String clientId, String planId)`. All go through `apiCall`.
  - Providers:
    - `clientMealPlansProvider` (autoDispose family by clientId);
    - `mealDayRangeProvider` (autoDispose family by `({String clientId, DateTime? weekStart})`, where null means the server default);
    - `clientMealDayProvider` (autoDispose family by `({String clientId, DateTime date})`).
  - `showAssignMealPlanDialog(BuildContext, {required MealPlan template})` → `Future<ClientMealPlan?>`.

- [ ] **Step 1: Failing widget tests** (`assign_meal_plan_dialog_test.dart`), with a fake repository:
  - The fields are client (`ClientPickerField`, active only), start date (date picker, default tomorrow), and length in days (default 28, an integer 1–90 with inline validation).
  - Submit sends the request.
  - A 409 `MEAL_PLAN_OVERLAP` shows its message.
  - A 400 `IN_PAST` shows its message under the date.
  - On success the dialog pops with the plan and `clientMealPlansProvider(clientId)` is invalidated.
  - The dialog is full-screen below 700 px.
- [ ] **Step 2:** `flutter test test/features/nutrition/assign_meal_plan_dialog_test.dart` → FAIL.
- [ ] **Step 3:** Implement. Base the dialog's layout on `coach/workouts/plans/assign_plan_dialog.dart`, without the Monday rule. After a successful assign, show a snackbar "Assigned to {client}" / "Atribuit lui {client}", with a **View** action that goes to `Routes.coachClientMeals(clientId)` (added in Task 7; until then, `Routes.coachClient(clientId)`).
- [ ] **Step 4:** The test → PASS; `flutter analyze` clean.
- [ ] **Step 5:** Commit `feat(app): assign meal plan to client`.

### Task 6: Day screen and client Meals page

**Files:**
- Create in `app/lib/features/nutrition/client_plans/`:
  - `meal_day_screen.dart` (`MealDayScreen`);
  - `week_strip.dart` (`WeekStrip`);
  - `day_summary_card.dart` (`DaySummaryCard`);
  - `client_meal_card.dart` (`ClientMealCard`, with the kcal ring and macro percentages);
  - tests.
- Modify: `client/client_meals_page.dart` (replace the placeholder) and the `/meals` route in `router.dart` (`?date=yyyy-MM-dd`).

**Interfaces:**
- Consumes: Task 5's providers; `FoodItemRow`, `mealItemTags`, `MealItemIngredientsList`, `mealTypeLabel`, `nutritionNumber`.
- Produces: `MealDayScreen({required String clientId, DateTime? date, required ValueChanged<DateTime> onDateChanged, Widget? headerAction})`. The page owns the URL; the screen is pure.

- [ ] **Step 1: Failing widget tests:**
  - `WeekStrip`:
    - Monday … Sunday with RO and EN short names;
    - today highlighted;
    - a dot on the dates in `days`;
    - previous and next week change the week;
    - the calendar icon picks a date and calls `onDateChanged`.
  - `DaySummaryCard`:
    - shows the kcal rounded to a whole number;
    - shows protein, carbs, fat and fibre with grams in RO with a decimal comma ("12,8 g");
    - the bar shares are the macro kcal split (protein × 4, carbs × 4, fat × 9);
    - all zero → no division by zero, with empty bars.
  - `ClientMealCard`:
    - the title is the meal name or else the type label, then the time;
    - the ring shows the kcal;
    - protein, carbs and fat as percentages of the meal's macro kcal, summing to about 100;
    - a food item shows "1 bar (50 g)" or "65 g", its kcal and the "P … C … F … Fib …" line (RO "G" for fat);
    - a recipe item shows its servings and expands to its ingredients;
    - the deleted-food and deleted-recipe tags show.
  - `MealDayScreen`:
    - opens on the given date or the server's `today`;
    - a 404 `MEAL_DAY_NOT_FOUND` shows "No meal plan for this day" ("Nicio masă planificată pentru această zi");
    - other errors show a retry;
    - the summary and cards render from a fake day;
    - nothing is tappable for editing.
  - `ClientMealsPage`:
    - keeps the **My foods** button;
    - `?date=2026-11-18` opens that date;
    - an invalid `date` is ignored, so the screen falls back to today.
- [ ] **Step 2:** Run the new tests → FAIL.
- [ ] **Step 3:** Implement.
  - The ring is a `CustomPaint` arc split by the protein, carbs and fat kcal shares, with distinct macro colours from `AppTokens`. Add three tokens if none exist: `macroProtein`, `macroCarbs`, `macroFat`.
  - Selecting a date updates the URL with `context.go`, so browser back works.
  - Week data comes from `mealDayRangeProvider` for the Monday of the selected date. The first load without a date uses the server default.
- [ ] **Step 4:** The tests → PASS; `flutter analyze` clean; full `flutter test` → PASS.
- [ ] **Step 5:** Commit `feat(app): client meal day screen`.

### Task 7: Coach view of a client's meal plans

**Files:**
- Create: `app/lib/features/nutrition/coach/client_meal_plans_card.dart`, `app/lib/features/nutrition/coach/coach_client_meals_page.dart`; tests.
- Modify:
  - `client_profile/client_profile_page.dart`: the card, shown only to the coach, after `ProgressCard`;
  - `router.dart`: `Routes.coachClientMeals(String clientId, {DateTime? date})` → `/coach/clients/:id/meals?date=`; `_coachClientPath` gets `(/progress|/meals)?`; a route test.

**Interfaces:**
- Consumes: `clientMealPlansProvider`, `MealDayScreen`, repository `end` / `delete`.

- [ ] **Step 1: Failing widget tests:**
  - `ClientMealPlansCard`:
    - The plans are listed with name, the "18 Nov – 15 Dec" date range and a status chip: Upcoming, Active or Ended. Upcoming and Active are derived from today versus the dates.
    - An empty state tells the coach to assign one from Nutrition → Meal plans.
    - **View days** opens `coachClientMeals`.
    - The row menu offers **End** on an active, started plan, and **Delete** on an upcoming one. Each confirms first; on success it invalidates `clientMealPlansProvider` and the range provider.
    - The menus are hidden when the link is not writable (`canWrite` false, i.e. PAUSED).
    - Errors (`PLAN_STARTED`, …) show in a snackbar.
  - `CoachClientMealsPage`:
    - a back link to the client page;
    - the client's name in the title;
    - `MealDayScreen` with `?date=`.
  - Router: `/coach/clients/x/meals` is known for a coach, and a client is redirected away from it.
- [ ] **Step 2:** Run → FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** The tests → PASS; `flutter analyze` clean; full `flutter test` → PASS.
- [ ] **Step 5:** Commit `feat(app): coach view of client meal plans`.

### Task 8: Verification

- [x] **Step 1:** `cd backend && ./mvnw test` and `cd app && flutter analyze && flutter test`. All green; note the counts.
- [x] **Step 2:** Restart the backend (`local` profile) and Flutter web. The user checks in the browser:
  - As the coach: assign a 3-day template to a client for 7 days, starting today.
  - Try an overlapping assignment, and a start date in the past.
  - On the client page, open the Meal plans card, then View days. Day 3 repeats day 0.
  - Delete an upcoming plan, and end the started one.
  - As the client: **Meals**, with the week strip, dots and previous/next week; the summary and meal cards; a day without a plan.
  - Do all of this in RO and EN, at 390 px and on desktop.
- [x] **Step 3:** Append "Verification (date)" notes to this plan (counts, browser findings, rulings, notes for 6b-2), then commit `docs: client meal plans 6b-1 verification notes`.

## Notes for 6b-2 (not in this plan)

- `FoodOwner.relativeTo` reports any non-library, non-own food as `COACH`. Once clients add their own foods, a coach reading a client plan needs `CLIENT`.
- The `editable` flag, the `original_*` / `addedByClient` / `removed` fields in the item response, `DAY_LOCKED`, the item and ingredient edit endpoints, and library foods in client copies (decision #48).
- `FOOD_IN_USE` wording: it currently mentions only meal plans.

## Verification (2026-11-21)

- Executed subagent-driven. Fix round: Task 5 (329f3b9), because the assign dialog read `IN_PAST` as a top-level code instead of the `startDate` field error.
- The final whole-branch review found one Critical issue: ending a plan after its last day made the plan longer. The fix wave 3347b4d (backend: end caps at `min(today − start, lengthDays − 1)`) and eca0889 (app) fixed it together with the Important and minor items. The re-review marked all 9 items addressed.
- Head eca0889: backend `./mvnw test` 812 tests, 0 failures, 0 errors. `flutter analyze` is clean, and `flutter test` 964 passed.
- Browser: the backend (local profile) and Flutter web (:5173) were restarted. The user checked the coach and client flows and said "looks correct, let's continue".
- **Rulings:**
  - The `MealPlanResponses.meals(day, language, callerId)` helper returns a list, because a day has many meals.
  - `ClientMealDayQuery.totals(planIds)` returns every day of those plans; the service filters them to the range.
  - `ClientDates.today` uses `clock.instant().atZone(zone).toLocalDate()`.
  - The meal-days `from`/`to`/`date` params are `string` + `yyyy-MM-dd` in the contract (as `/calendar`). The wire format is unchanged.
  - The assign snackbar's View opens `coachClientMeals`.
  - The status chip in the coach card uses the device date. The server enforces end and delete by the client's timezone.
  - Ending caps at the last day. An ACTIVE plan whose end date has passed shows Ended and offers no End action.
  - The empty state uses '>' instead of '→', because a test on the client page forbids arrows.
  - The assign dialog defaults to tomorrow by the device date, and the server's `IN_PAST` check guards it.
- **Parked (accepted minors):**
  - Field codes have no backend messages entries.
  - There are two Dart status enums.
  - The service uses `cycle.size()` and not `cycleDays`.
  - A DTO imports a service record.
  - A stale javadoc, plus import order.
  - An extra `AppUser` query.
  - Loose assertions in a few tests.
  - The week strip handles out-of-range dates loosely.
  - The other nutrition pages are still aligned top-left.
- **For 6b-2:** see "Notes for 6b-2" above.
