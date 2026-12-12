# Client Overview Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** One per-client overview (day nutrition vs target, meals, workouts, week chart, weight) served by `GET /clients/{clientId}/overview` and shown as the client's Home and as the first card on the coach's client page.

**Architecture:** Contract first. A new read-only backend feature package `overview/` composes existing services (diary, targets, workouts, measurements) behind one endpoint; small read methods are added to the owning features. The Flutter app gets `features/overview/` (repository, provider, selection logic, widgets) hosted by `ClientHomePage` and `ClientProfilePage`.

**Tech Stack:** Java 21, Spring Boot 4, Spring Data JPA + `NamedParameterJdbcTemplate`, JUnit 5 + Testcontainers; Flutter, Riverpod, go_router, generated client (swagger_parser + retrofit + freezed), flutter_test.

**Spec:** `docs/superpowers/specs/2026-12-11-client-overview-design.md`

## Global Constraints

- Contract first: the endpoint and schemas land in `docs/api/openapi.yaml` before any backend or app code (Task 1).
- `app/lib/core/api/generated/` and `app/lib/core/l10n/app_localizations*.dart` are generated: regenerate (`dart run swagger_parser && dart run build_runner build -d`; `flutter gen-l10n`), never hand-edit or format them.
- No Flyway migration, no entity change, no new dependency.
- Controller → Service → Repository; controllers use DTOs only; no business logic in controllers.
- Access: `ClientAccessPolicy` read checks — client, or coach with ACTIVE or PAUSED relationship; otherwise 404 `CLIENT_NOT_FOUND`; ADMIN 403 `FORBIDDEN`.
- All dates are the client's (`ClientToday`); week = Monday–Sunday.
- On-target rule: eaten kcal within ±10 % of target kcal → success colour, otherwise warning; no target → neutral.
- App styling from the theme pass only: `AppCard`, `StatusBadge`, `statusColours`, `showAppSnack`/`showAppSnackOn`, `Theme.of(context).textTheme` roles, `AppTokens` colours; no hand-built `fontSize`, no raw `SnackBar(`.
- Every new UI string in both `app/lib/core/l10n/app_en.arb` and `app_ro.arb`.
- Git: stage named files only; never `git add -A` / `git add .`. Never stage `app/test/core/validation/validators_test.dart`, `backend/src/main/java/com/anafitlab/backend/workout/dto/ScheduledWorkoutRequest.java` or anything under `docs/design/` (the user's). Commit trailer: `Co-Authored-By: <your model> <noreply@anthropic.com>`.

## Review Focus

1. A coach must never see another coach's workouts for the client, and a client must not see a former coach's workouts while they have a current coach — `workoutVisibilityFollowsViewer` (Task 3).
2. A day before the client's first target or first weigh-in, and a client whose target changes mid-week — the tiles and chart must not crash or show a wrong target — `targetChangeMidWeekStepsTheLine`, `noWeighInBeforeChosenDayGivesNullWeight` (Task 3), `noTargetShowsEatenOnly` (Task 5).
3. Time zone: a coach in UTC looking at a client in Pacific/Auckland near midnight must get the client's today and week — `defaultDateIsClientToday` uses a client time zone ahead of UTC (Task 3).
4. Fast taps through days/weeks must not show a stale day's data under a new heading — `staleResponseIsIgnored` (Task 5).
5. Long meal/exercise names and many workouts at 390 px — `overviewFitsAt390` (Task 6).

---

### Task 1: Contract, domain model, generated client

**Files:**
- Modify: `docs/api/openapi.yaml` (path + schemas + tag `overview`)
- Modify: `docs/domain-model.md` (status line v0.28 with #52; decision #52 row after #51; roadmap §11 line)
- Regenerate: `app/lib/core/api/generated/**`

- [ ] **Step 1:** Add `GET /clients/{clientId}/overview`, operationId `getClientOverview`, tag `overview`, query `date` (optional, pattern `^\d{4}-\d{2}-\d{2}$`), responses 200 `ClientOverview`, 400 (VALIDATION_FAILED `date` OUT_OF_RANGE when after the client's today; MALFORMED_REQUEST), 401, 403 (ADMIN), 404 `CLIENT_NOT_FOUND`. Copy the description style of `listDiaryDays`.
- [ ] **Step 2:** Add schemas exactly as spec §4: `ClientOverview`, `OverviewDay`, `OverviewMeal`, `OverviewExtras`, `OverviewWorkout`, `ExerciseLine`, `OverviewWeek`, `OverviewWeekDay`, `OverviewNextWorkout`, `OverviewWeight`. Reuse existing `Nutrients`, `DayTarget`, `MealType`, `ClientWorkoutSummary`. Required/nullable flags follow the spec's `| null`.
- [ ] **Step 3:** Domain model: decision #52 "Prezentarea clientului (overview)" in Romanian like the others — read-only aggregate, no entity; client Home + first card of the coach's client page; client's today/week; week navigation back only; visibility rules of #40 and the coach calendar. Status line → v0.28 listing #52. Roadmap §11: a line "Prezentare per client (overview), apoi tabloul coach-ului pentru toți clienții".
- [ ] **Step 4:** Regenerate: `cd app && dart run swagger_parser && dart run build_runner build -d`. Expected: new `ClientOverview` etc. models and `getClientOverview` in the generated client; `flutter analyze` clean.
- [ ] **Step 5:** Commit `docs/api/openapi.yaml`, `docs/domain-model.md` and the changed generated files: `feat(api): client overview contract`.

### Task 2: Workout reads for the overview

**Files:**
- Modify: `backend/src/main/java/com/anafitlab/backend/workout/repository/ClientWorkoutQuery.java`
- Create: `backend/src/main/java/com/anafitlab/backend/workout/repository/ExerciseLineQuery.java`
- Create: `backend/src/main/java/com/anafitlab/backend/workout/service/ExerciseLines.java`
- Create: `backend/src/main/java/com/anafitlab/backend/workout/service/ExerciseLine.java` (record)
- Test: `backend/src/test/java/com/anafitlab/backend/workout/ExerciseLinesTest.java`, `backend/src/test/java/com/anafitlab/backend/workout/OverviewWorkoutQueriesTest.java`

**Interfaces:**
- Produces:
  - `ClientWorkoutQuery.between(UUID clientId, UUID coachId, LocalDate from, LocalDate to, LocalDate today): List<ClientWorkoutSummary>` — every status, IN_PROGRESS included, `BY_DAY` order; `coachId` null = all (same `ofCoach` rule).
  - `ClientWorkoutQuery.firstPlannedFrom(UUID clientId, UUID coachId, LocalDate today): Optional<ClientWorkoutSummary>` — first PLANNED with `scheduled_date >= today`, `BY_DAY` order.
  - `record ExerciseLine(String name, int sets, Integer reps, BigDecimal kg)`.
  - `ExerciseLines.summarize(String name, List<SetValues> sets): ExerciseLine` with `record SetValues(Integer reps, BigDecimal kg)` nested in `ExerciseLines`.
  - `ExerciseLineQuery.lines(Collection<UUID> workoutIds): Map<UUID, List<ExerciseLine>>` — per workout, exercises in position order; for a COMPLETED workout only completed sets with actual values, otherwise all sets with planned values. Empty input → empty map, no query.

- [ ] **Step 1: Failing unit tests** in `ExerciseLinesTest`:
  - `uniformSetsGiveRepsAndKg`: 4 × (6, 90) → `ExerciseLine("Back squat", 4, 6, 90)`.
  - `mixedRepsGiveSetsOnly`: (8,60),(6,70) → reps null, kg null.
  - `sameRepsMixedKgKeepsReps`: (10,20),(10,22.5) → reps 10, kg null.
  - `noKgKeepsReps`: 3 × (12, null) → reps 12, kg null.
  - `noSetsGiveZero`: [] → sets 0, reps null, kg null.
- [ ] **Step 2:** `cd backend && ./mvnw test -Dtest=ExerciseLinesTest` → FAIL (class missing).
- [ ] **Step 3:** Implement `ExerciseLines.summarize`, the record, `ExerciseLineQuery` (one JDBC query over `workout_exercise` + `exercise` + `workout_set` + `workout.status`), and the two `ClientWorkoutQuery` methods.
- [ ] **Step 4: Integration tests** in `OverviewWorkoutQueriesTest extends IntegrationTestBase` (fixtures as in `ClientWorkoutsTest`):
  - `betweenIncludesEveryStatusAndFiltersByCoach`: two coaches' workouts in one week, one IN_PROGRESS → with coachA only coachA's 3, with null all 4.
  - `firstPlannedFromIncludesToday`: PLANNED today and tomorrow → today's.
  - `linesUseActualsForCompleted`: COMPLETED workout with 2 of 3 sets logged at (5, 100) → sets 2, reps 5, kg 100; PLANNED workout → planned values.
- [ ] **Step 5:** `./mvnw test -Dtest='ExerciseLinesTest,OverviewWorkoutQueriesTest'` → PASS.
- [ ] **Step 6:** Commit the five files: `feat(backend): workout reads for the client overview`.

### Task 3: Overview endpoint

**Files:**
- Create: `backend/src/main/java/com/anafitlab/backend/overview/controller/OverviewController.java`
- Create: `backend/src/main/java/com/anafitlab/backend/overview/service/ClientOverviewService.java`
- Create: `backend/src/main/java/com/anafitlab/backend/overview/dto/*.java` (one record per schema of Task 1)
- Modify: `backend/src/main/java/com/anafitlab/backend/nutrition/service/NutritionTargetService.java` (add `targetsByDay`)
- Modify: `backend/src/main/java/com/anafitlab/backend/profile/service/MeasurementService.java` (add `weightOn`)
- Test: `backend/src/test/java/com/anafitlab/backend/overview/ClientOverviewTest.java`, `backend/src/test/java/com/anafitlab/backend/profile/WeightChangeTest.java`

**Interfaces:**
- Consumes: Task 2 methods; `DiaryService.day(caller, clientId, date, language)`, `DiaryService.range(caller, clientId, from, to)`, `ClientToday.of`, `ClientAccessPolicy.requireReadAccess`, `CoachClientRepository.findCurrentByClientId`, `ClientWorkoutQuery.inProgress/onDate/missed`, `ClientWorkoutService.MISSED_DAYS` (make it package-visible constant reachable, or move to a public constant — keep the value 14).
- Produces:
  - `NutritionTargetService.targetsByDay(UUID clientId, LocalDate from, LocalDate to): Map<LocalDate, DayTargetResponse>` — no access check (caller checks); days before the first target absent.
  - `MeasurementService.weightOn(UUID clientId, LocalDate date): Optional<WeightOn>` — latest weigh-in with weight on or before `date`; change against the latest weigh-in with weight on or before `latest.measuredOn − 30 days`; record `WeightOn(BigDecimal kg, LocalDate measuredOn, BigDecimal changeKg, LocalDate comparedOn)` in `profile/service`. Change = latest − earlier, scale 1.
  - `ClientOverviewService.overview(CurrentUser caller, UUID clientId, LocalDate date, String language): ClientOverviewResponse`.

Rules the service applies (from spec §2–§4):
- `requireReadAccess` first; `today = ClientToday.of(clientId)`; `date` null → today; `date` after today → `FieldValidationException.of("date", "OUT_OF_RANGE")`.
- Workout coach filter: client viewer → current coach id or null; coach viewer → `caller.id()`.
- `canAct` = client viewer and current relationship ACTIVE. `inProgress` = client viewer only, `query.inProgress(clientId, currentCoachId, today)` (null without current coach).
- `day.workouts` = `onDate(date)`; `day.missed` = client viewer and `date == today` ? `missed(today − MISSED_DAYS)` : empty. Each wrapped with ≤ 3 lines from `ExerciseLineQuery` and `moreExercises`.
- `day.eaten`/`day.target` from `DiaryService.day`; meals per spec §4 "Meals" (plan meal kcal = `MealResponse.totals().kcal()`; foods = names of non-removed items, food name or recipe title; ≤ 3 + `moreFoods`). Extras kcal = sum of entry kcal.
- `week.days`: 7 days from `weekStart`; `eatenKcal` from `DiaryService.range` (absent past day → 0, day after today → null); `targetKcal` from `targetsByDay`; `workoutCompleted` = any COMPLETED in `between(weekStart, weekStart+6)` that day. `workoutsScheduled` = count of `between`; `workoutsCompleted` = COMPLETED count. `next` = `firstPlannedFrom(today)`.
- `weight` = `weightOn(clientId, date)`.

- [ ] **Step 1: Failing test** `WeightChangeTest` for the comparison rule through `MeasurementService.weightOn` (integration-style, extends `IntegrationTestBase`): `changeAgainstLatestAtLeast30DaysEarlier` (weigh-ins 1 Nov 84.0, 20 Nov 83.0, 9 Dec 82.4; date 9 Dec → kg 82.4; 9 Dec − 30 days = 9 Nov, latest on or before it is 1 Nov 84.0 → changeKg −1.6, comparedOn 1 Nov); `onlyRecentWeighInsGiveNullChange`; `noWeighInBeforeChosenDayGivesNullWeight`.
- [ ] **Step 2: Failing integration tests** in `ClientOverviewTest extends IntegrationTestBase`, with `MutableClock`:
  - access: `clientSeesOwnOverview`, `activeCoachReads`, `pausedCoachReads`, `endedCoachGets404`, `otherCoachGets404`, `adminGets403`, `unauthenticatedGets401`.
  - `futureDateGives400` (`date` OUT_OF_RANGE), `malformedDateGives400`.
  - `defaultDateIsClientToday`: client time zone `Pacific/Auckland`, clock 2026-12-09T12:00Z (already 10 Dec there) → `date` = `today` = 2026-12-10, `weekStart` = 2026-12-07.
  - `eatenEqualsDiaryDay`: ticked plan meal + one extra → `day.eaten` equals `GET /diary/{date}` `totals.eaten`; meals list plan meals with `eaten` flags; extras count 1.
  - `noPlanDayGroupsEntriesByMealType`: two BREAKFAST entries, one SNACK → two meals, `name` null, `eaten` true, extras {0, 0}.
  - `targetChangeMidWeekStepsTheLine`: target 2000 valid from Mon, 2200 from Thu → week targetKcal [2000,2000,2000,2200,2200,2200,2200].
  - `futureDaysHaveNullEaten`: today Wednesday → Thu–Sun `eatenKcal` null; Mon with nothing → 0.
  - `workoutVisibilityFollowsViewer`: coachA (current) and former coachB workouts on one day → client sees coachA's only; coachA sees coachA's only; with relationship ENDED and no current coach the client sees both and `canAct` false.
  - `missedOnlyForClientToday`: PLANNED workout yesterday → client today `missed` has it; client yesterday-date and coach today → empty.
  - `inProgressOnlyForClient`: IN_PROGRESS workout → client `inProgress` set and not in `day.workouts`; coach `inProgress` null.
  - `weekCountsAndNext`: week with COMPLETED Mon, SKIPPED Tue, PLANNED Fri → scheduled 3, completed 1, `days[0].workoutCompleted` true, `next` = Fri's.
  - `exerciseLinesCappedAtThree`: workout with 5 exercises → 3 lines, `moreExercises` 2.
  - `canActFalseForPausedClient`.
- [ ] **Step 3:** `./mvnw test -Dtest='ClientOverviewTest,WeightChangeTest'` → FAIL.
- [ ] **Step 4:** Implement `targetsByDay`, `weightOn`, the DTO records, `ClientOverviewService` (`@Transactional(readOnly = true)`), and `OverviewController` (`GET /api/v1/clients/{clientId}/overview`, language from the request locale as `DiaryController` does).
- [ ] **Step 5:** `./mvnw test -Dtest='ClientOverviewTest,WeightChangeTest'` → PASS; then `./mvnw test` → all green.
- [ ] **Step 6:** Commit: `feat(backend): client overview endpoint`.

### Task 4: App data layer and selection logic

**Files:**
- Create: `app/lib/features/overview/overview_repository.dart`
- Create: `app/lib/features/overview/overview_selection.dart`
- Create: `app/lib/features/overview/overview_format.dart`
- Modify: `app/lib/core/l10n/app_en.arb`, `app_ro.arb` (all overview strings, used by Tasks 5–6) + regenerate with `flutter gen-l10n`
- Test: `app/test/features/overview/overview_selection_test.dart`, `overview_format_test.dart`, `overview_repository_test.dart`

**Interfaces:**
- Produces:
  - `class OverviewRepository { Future<ClientOverview> overview(String clientId, {DateTime? date}); }` (`apiCall` + `isoDate`, like `DiaryRepository`), `overviewRepositoryProvider`.
  - `overviewProvider = FutureProvider.autoDispose.family<ClientOverview, ({String clientId, DateTime? date})>` — watches `localeControllerProvider` (food names follow the language), no retry.
  - `class OverviewSelection { final DateTime today; final DateTime chosen; DateTime get weekStart; bool get canGoForward; OverviewSelection previousWeek(); OverviewSelection nextWeek(); OverviewSelection pick(DateTime day); }` — `previousWeek` → that week's Sunday; `nextWeek` → today if it lands in today's week else that week's Sunday; `pick` ignores days after `today`; `canGoForward` false in today's week.
  - `String exerciseLineText(ExerciseLine line, AppLocalizations l)`; `String weightChangeText(OverviewWeight w, AppLocalizations l)`; `OnTarget onTarget(num eaten, num? target)` with `enum OnTarget { onTarget, off, none }` (±10 % inclusive).
  - ARB keys (English values; Romanian translations in the same commit): `overviewTitle` "Overview", `overviewWeekOf` "Week of {range}", `overviewCalories` "Calories", `overviewKcalLeft` "{n} left", `overviewKcalOver` "{n} over", `overviewNoTarget` "No target set", `overviewMacros` "Macros", `overviewWorkoutsWeek` "Workouts this week", `overviewNext` "Next: {name} · {day}", `overviewNonePlanned` "None planned", `overviewWeight` "Weight", `overviewNoWeighIns` "No weigh-ins yet", `overviewWeightChange` "{change} kg in 30 days", `overviewMeals` "Meals", `overviewExtras` "Extras · {count} items · {kcal} kcal", `overviewNothingLogged` "Nothing logged", `overviewOpenDay` "Open day", `overviewWorkout` "Workout", `overviewRestDay` "Rest day", `overviewMoreItems` "+{n} more", `overviewSetsReps` "{sets} × {reps}", `overviewSets` "{sets} sets", `overviewLoadError` "Couldn't load the overview", `overviewThisWeek` "This week", `overviewPreviousWeek` "Previous week", `overviewNextWeek` "Next week".

- [ ] **Step 1: Failing tests:**
  - `overview_selection_test`: `currentWeekOpensOnToday`, `previousWeekOpensOnSunday` (today Wed 9 Dec → 6 Dec), `nextWeekBackToTodaysWeekLandsOnToday`, `cannotGoForwardInTodaysWeek`, `pickIgnoresFutureDays`, `weekStartIsMonday` (Sunday 13 Dec → 7 Dec).
  - `overview_format_test`: `uniformLine` → "Back squat · 4 × 6 · 90 kg"; `noKgLine` → "Plank · 3 × 12"; `mixedLine` → "Deadlift · 4 sets"; `weightLoss` → "−1.6 kg in 30 days"; `onTargetBoundaries` (2000 target: 1800 and 2200 on, 1799 and 2201 off, null target none).
  - `overview_repository_test`: `sendsIsoDate` (fake API records `date=2026-12-09`), `omitsDateWhenNull`.
- [ ] **Step 2:** `cd app && flutter test test/features/overview` → FAIL.
- [ ] **Step 3:** Implement the three files and the ARB entries; `flutter gen-l10n`.
- [ ] **Step 4:** `flutter test test/features/overview && flutter analyze` → PASS / no issues.
- [ ] **Step 5:** Commit the files plus regenerated `app_localizations*.dart`: `feat(app): overview data layer`.

### Task 5: Overview widgets

**Files:**
- Create: `app/lib/features/overview/overview_view.dart` (`OverviewView`)
- Create: `app/lib/features/overview/overview_tiles.dart` (calories, macros, workouts week, weight)
- Create: `app/lib/features/overview/overview_meals.dart`
- Create: `app/lib/features/overview/overview_workouts.dart`
- Create: `app/lib/features/overview/overview_week_chart.dart`
- Test: `app/test/features/overview/overview_view_test.dart`

**Interfaces:**
- Consumes: Task 4 providers/selection/format; `ClientWorkoutCard`; `StatusBadge`; `AppCard`.
- Produces: `OverviewView({required String clientId, required bool isCoach, OverviewWorkoutActions? actions})` where `typedef OverviewWorkoutActions = List<Widget> Function(ClientWorkoutSummary w, {required bool isToday, required bool isMissed, required bool canAct})` — supplied by the client Home (Task 6); null for the coach (read-only, card tap → `Routes.coachBooking(id)`).
- Layout per spec §3: week header with ‹ › (`overviewPreviousWeek`/`overviewNextWeek` tooltips, › disabled when `!canGoForward`), chosen-day line, tiles in a `Wrap`/responsive grid, meals + workout blocks side by side ≥ 840 px else stacked, week chart (`CustomPaint` or simple `Row` of bars — no chart dependency) with per-day target tick, workout dot, highlighted chosen day; bars tappable → `pick`. Keeps the previous data with a `LinearProgressIndicator` while the next key loads. Error → `overviewLoadError` + Retry (invalidates the key).
- Weight tile tap → client `Routes.progress`, coach `Routes.coachClientProgress(clientId)`. "Open day" → client `Routes.meals` with `?date=`, coach `Routes.coachClientMeals(clientId, date: chosen)`.

- [ ] **Step 1: Failing widget tests** (fake API from `test/support/fake_api.dart`, fixture JSON built in the test file):
  - `showsTilesForChosenDay` (kcal "1,640", "660 left", macros grams, "2 / 4", weight "82.4 kg" and change line).
  - `noTargetShowsEatenOnly` (`overviewNoTarget`, no "left"/"over").
  - `offTargetRingIsWarning` (ring colour `AppTokens.warning` at 2500 vs 2000).
  - `nothingLoggedAndRestDay`.
  - `noWeighInsYet`.
  - `tappingABarPicksTheDay` (requests `date` of that day).
  - `previousWeekThenNextIsDisabled`.
  - `coachCardsAreReadOnly` (no Start/Skip buttons, tap navigates to booking route).
  - `noPlanMealsUseMealTypeLabels`.
  - `loadErrorShowsRetry`.
  - `staleResponseIsIgnored`: tap Monday then Tuesday; the fake API completes Tuesday first, then Monday → the screen shows Tuesday's heading and data.
- [ ] **Step 2:** `flutter test test/features/overview/overview_view_test.dart` → FAIL.
- [ ] **Step 3:** Implement the widgets.
- [ ] **Step 4:** `flutter test test/features/overview && flutter analyze` → PASS.
- [ ] **Step 5:** Commit: `feat(app): overview widgets`.

### Task 6: Hosting on client Home and coach client page

**Files:**
- Modify: `app/lib/features/client/home/client_home_page.dart`
- Modify: `app/lib/features/client_profile/client_profile_page.dart`
- Test: `app/test/features/client/client_home_page_test.dart`, `app/test/features/client_profile/client_profile_page_test.dart` (existing; update), `app/test/features/overview/overview_layout_test.dart`

**Interfaces:**
- Consumes: `OverviewView`, `overviewProvider`, existing `_start` / `_skip` / `showSkipDialog` logic.
- `ClientHomePage`: in-progress banner (from `ClientOverview.inProgress`, Continue → `Routes.workout(id)`) on top, then `OverviewView(isCoach: false, actions: …)`; today's cards get Start (or Continue) when `canAct`, missed get Do it now / Skip; other days none. After start/skip/finish invalidate `overviewProvider` (all keys) as well as the existing providers. `clientTodayProvider` stays only if other screens use it.
- `ClientProfilePage`: when `isCoach`, an "Overview" card (`overviewTitle`) with `OverviewView(clientId, isCoach: true)` before `ProfileSection`; its load error stays inside the card.

- [ ] **Step 1: Failing/updated tests:**
  - Home: `startsTodaysWorkoutFromOverview`, `missedHasDoItNowAndSkip`, `inProgressBannerOnTop`, `noActionsWhenCannotAct`, `pastDayCardsHaveNoActions`; adapt existing Home tests to the overview fixture.
  - Profile: `coachSeesOverviewFirst`, `overviewErrorDoesNotHideOtherCards`, `clientOwnProfileHasNoOverviewCard`.
  - `overviewFitsAt390`: client Home at `Size(390, 844)` with a 60-character meal name, a 60-character exercise name and three workouts → `tester.takeException()` null; same for the coach page.
- [ ] **Step 2:** Run those files → FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** `flutter test && flutter analyze` → all green.
- [ ] **Step 5:** Commit: `feat(app): overview on client home and coach client page`.

### Task 7: Final verification

**Files:** this plan (verification notes)

- [x] **Step 1:** `cd backend && ./mvnw test` and `cd app && flutter test && flutter analyze` → green.
- [x] **Step 2:** Final whole-branch review from the spec commit, one fix round, one re-review.
- [x] **Step 3:** Browser check by the user (backend local profile + Flutter web :5173), desktop and 390 px: client Home today (tiles, meals, workout actions, missed, in-progress banner), previous week and back, tap days, open day / weight links; coach client page (ACTIVE and PAUSED client), read-only cards, booking link.
- [x] **Step 4:** Verification notes appended here after the user's OK; commit `docs: client overview verification notes`.

## Verification notes (2026-12-12)

**Result:** executed subagent-driven on `feature/client-overview` (863b013..c9a07cc); browser check passed (user OK, desktop and 390 px).

**Tests:** on c9a07cc, backend `./mvnw test` 1005 run, 0 failures; `flutter test` 1199 passing; `flutter analyze` clean.

**Reviews:** every task review approved. Task 3 had two confirmed gaps (coach "Rest day" during an in-progress workout, ordering wording), and Task 6 restored the phone tests to 390×844 with scrolling. The final whole-branch review raised 7 items, all fixed in c9a07cc and confirmed by the scoped re-review with no new breakage.

**Rulings:**
- overview/dto has its own response records; the service maps from `workout/service` `ExerciseLine`.
- The first overview request sends `date: null`; the week selection is built from the response's `today`/`date` (only the server knows the client's today).
- `client_profile_page_test.dart` created (the plan said "existing").
- A COMPLETED workout's exercise with no logged sets shows as `ExerciseLine(name, 0, null, null)`, kept in order.
- `OpenApiContractCoverageTest` was allowed to fail between Task 1 and Task 3.
- Access check (404/403) runs before the future-date 400.
- For a coach viewer, `day.workouts` includes the day's IN_PROGRESS workout; for the client it stays in the in-progress banner.
- Workout order is start time (untimed last), then creation order — spec and openapi wording aligned to Home's existing query.
- OverviewView renders `day.missed`; the host page renders `inProgress`.
- Extra "This week" button on past weeks, beside ‹ ›.
- Home's in-progress banner reads the same `overviewProvider` key (date null), no second request.
- Weight change text is "{change} kg since {date}" (from `comparedOn`), not "in 30 days".
- No "Rest day" when the client's in-progress workout is on the chosen day.
- Coach workout card opens the calendar's booking view with `clientPage=<id>`; back returns to the client page (`client=` is already the calendar filter).
- The final fix wave also took two minors: the `ExerciseLine.name` description and a coach-viewer case in `defaultDateIsClientToday`.

**Parked minors:**
- `targetsByDay` duplicates `DiaryService.range`'s target rule (targets loaded up to 3× per request).
- ±10 % on-target check uses float `target*0.1` in the app and is written in both diary and overview.
- `nextWeek()` not guarded by `canGoForward`.
- Unit literals ('kcal', ' g', ' kg') not localized; `overviewKcal`/`onTargetColour` live in `overview_tiles.dart`.
- `_shown`/`_selection` mutated in build; 8 px spacer when an exercise list is empty.
- Test gaps: removed meal item / `moreFoods > 0`, exact-30-day weight boundary, unticked set of a COMPLETED exercise, IN_PROGRESS exercise lines, tapping a card when `!canAct`, ro-locale decimals.
- `openClient` test helper defaults to 800×3000 (behaviour tests only).
- domain-model title line says v0.23 under a v0.28 status (pre-existing).
