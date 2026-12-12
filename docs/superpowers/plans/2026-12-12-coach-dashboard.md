# Coach Dashboard Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The coach's home across all clients — tiles, today's workouts and a sorted "needs attention" list — served by `GET /coach/dashboard` and shown at `/coach/dashboard`, where coaches now land.

**Architecture:** Contract first. A new read-only backend package `dashboard/` loads the coach's clients once, computes each client's today from their time zone, runs a fixed set of batch reads (workouts, food-logged days, targets, invitations) for all clients, and hands each client's facts to a pure `AttentionRules` class. The Flutter app gets `features/coach/dashboard/` (repository, provider, format, widgets) and the coach's landing redirect moves there.

**Tech Stack:** Java 21, Spring Boot 4, Spring Data JPA + `NamedParameterJdbcTemplate`, JUnit 5 + Testcontainers; Flutter, Riverpod, go_router, generated client (swagger_parser + retrofit + freezed), flutter_test.

**Spec:** `docs/superpowers/specs/2026-12-12-coach-dashboard-design.md`

## Global Constraints

- Contract first: the endpoint and schemas land in `docs/api/openapi.yaml` before any backend or app code (Task 1).
- `app/lib/core/api/generated/` and `app/lib/core/l10n/app_localizations*.dart` are generated: regenerate (`dart run swagger_parser && dart run build_runner build -d`; `flutter gen-l10n`), never hand-edit or format them.
- No Flyway migration, no entity change, no new dependency.
- Controller → Service → Repository; controllers use DTOs only; no business logic in controllers.
- Access: COACH only — the existing `SecurityConfig` rule `API + "/coach/**"` → `hasRole("COACH")` already covers `/coach/dashboard` (CLIENT and ADMIN 403); no SecurityConfig change.
- Only the caller's own clients and invitations; only workouts with `workout.coach_id` = caller. `PAUSED` clients count in the Clients tile only; `ENDED` appear nowhere.
- Every date is the client's own (`app_user.timezone`, UTC when null or invalid); week = Monday–Sunday of the client's today.
- On-target: `|eatenKcal − targetKcal| × 10 ≤ targetKcal`, exact (no floating point).
- Thresholds (named constants in `AttentionRules`): `MISSED_DAYS` = `ClientWorkoutService.MISSED_DAYS` (14), `NO_FOOD_DAYS` = 3, `OFF_TARGET_DAYS` = 7, `OFF_TARGET_MIN_DAYS` = 3, `AHEAD_DAYS` = 7.
- A fixed number of SQL queries per request regardless of the number of clients (no per-client query in a loop).
- App styling from the theme pass only: `AppCard`, `StatusBadge`, `statusColours`, `Theme.of(context).textTheme` roles, `AppTokens` colours; no hand-built `fontSize`, no raw `SnackBar(`.
- Every new UI string in both `app/lib/core/l10n/app_en.arb` and `app_ro.arb`; counts use ICU plurals (ro: `=1`, `few`, `other`).
- Git: stage named files only; never `git add -A` / `git add .`. Never stage `app/test/core/validation/validators_test.dart`, `backend/src/main/java/com/anafitlab/backend/workout/dto/ScheduledWorkoutRequest.java` or anything under `docs/design/` (the user's). Commit trailer: `Co-Authored-By: <your model> <noreply@anthropic.com>`.

## Plan decisions (spec amendments, applied to the spec in Task 1)

- `OnTarget.within(BigDecimal eatenKcal, int targetKcal)` — eaten kcal is a one-decimal `BigDecimal` (diary totals) and target kcal an `int` column; the spec's `long` signature would round eaten kcal.
- No SecurityConfig change: `/coach/**` is already COACH-only.
- `NO_FOOD_LOGGED.since` = the last day with food logged inside the read window (from `today − 14`); null when none in the window.
- The batch reads live with the features that own the tables (`ClientWorkoutQuery.ofClients`, `nutrition/repository/LoggedDaysQuery`, target and invite repository methods); `dashboard/repository/DashboardClientQuery` only lists the coach's clients. The spec's single `CoachDashboardQuery` is split this way.
- "Food logged" on a day = a ticked meal (`meal.eaten_at` not null, any plan of the client) or at least one `food_diary_entry`; a `food_diary` row with only notes does not count.

## Review Focus

1. Two clients on either side of UTC midnight (Pacific/Auckland and America/Los_Angeles) must each get their own today, Today rows and week counts — `eachClientUsesOwnToday` (Task 3).
2. A diary day with only a note (no entries, no ticked meal) must not count as food logged — `notesOnlyDiaryIsNotLogged` (Task 3).
3. Another coach's PLANNED workouts for the same client must neither count as missed nor satisfy "nothing scheduled", nor appear in Today or the week tile — `otherCoachesWorkoutsIgnored` (Task 3).
4. Another coach's expired invitation must not appear; an invitation without label shows its email — `invitationsOnlyOwnExpiredWithEmailFallback` (Task 3).
5. Long names with several reason chips at 390 px must wrap, not overflow — `dashboardFitsAt390` (Task 5).

---

### Task 1: Contract, domain model, generated client

**Files:**
- Modify: `docs/api/openapi.yaml` (path + schemas, tag `dashboard`)
- Modify: `docs/domain-model.md` (status line v0.29 with #53; decision #53 row after #52; roadmap §11 line)
- Modify: `docs/superpowers/specs/2026-12-12-coach-dashboard-design.md` (the five plan decisions above)
- Regenerate: `app/lib/core/api/generated/**`

- [ ] **Step 1:** Add `GET /coach/dashboard`, operationId `getCoachDashboard`, tag `dashboard`, no parameters; responses 200 `CoachDashboard`, 401, 403 (non-coach). Description summarises spec §2–§3 (own clients, client's today, reasons and order).
- [ ] **Step 2:** Add schemas exactly as spec §5: `CoachDashboard`, `DashboardClients`, `DashboardWeek`, `DashboardFoodToday`, `TodayWorkout`, `AttentionItem`, `AttentionItemKind` (`CLIENT`, `INVITATION`), `AttentionReason`, `AttentionReasonType` (`MISSED_WORKOUTS`, `NO_FOOD_LOGGED`, `OFF_TARGET`, `NOTHING_SCHEDULED`, `INVITATION_EXPIRED`). Reuse `ClientWorkoutSummary`. All properties required; `count`, `ofDays`, `since` nullable; `since` `format: date`.
- [ ] **Step 3:** Domain model: decision #53 "Tabloul coach-ului (dashboard)" in Romanian like the others — read-only aggregate, no entity; the five reasons with their thresholds and order; client's today per client; only this coach's workouts; PAUSED only counted. Status line → v0.29 listing #53. Roadmap §11: mark the coach dashboard line.
- [ ] **Step 4:** Spec: apply the five plan decisions (§3 table `since` of NO_FOOD_LOGGED, §2 "food logged" note, §6 `OnTarget` signature, SecurityConfig line and the split of the batch reads).
- [ ] **Step 5:** Regenerate: `cd app && dart run swagger_parser && dart run build_runner build -d`. Expected: `CoachDashboard` etc. and `getCoachDashboard` in the generated client; `flutter analyze` clean.
- [ ] **Step 6:** Commit the three docs and the changed generated files: `feat(api): coach dashboard contract`.

Note: `OpenApiContractCoverageTest` fails from here until Task 3 implements the endpoint — expected.

### Task 2: On-target rule and attention rules (pure Java)

**Files:**
- Create: `backend/src/main/java/com/anafitlab/backend/nutrition/service/OnTarget.java`
- Create: `backend/src/main/java/com/anafitlab/backend/dashboard/dto/AttentionReasonType.java`, `AttentionItemKind.java`, `AttentionReasonResponse.java`, `AttentionItemResponse.java`
- Create: `backend/src/main/java/com/anafitlab/backend/dashboard/service/ClientFacts.java`, `AttentionRules.java`
- Test: `backend/src/test/java/com/anafitlab/backend/nutrition/OnTargetTest.java`, `backend/src/test/java/com/anafitlab/backend/dashboard/AttentionRulesTest.java`

**Interfaces:**
- Produces:
  - `OnTarget.within(BigDecimal eatenKcal, int targetKcal): boolean` (static).
  - `record AttentionReasonResponse(AttentionReasonType type, Integer count, Integer ofDays, LocalDate since)`.
  - `record AttentionItemResponse(AttentionItemKind kind, UUID id, String name, List<AttentionReasonResponse> reasons)`.
  - `record ClientFacts(LocalDate today, List<LocalDate> plannedDates, Map<LocalDate, BigDecimal> eatenByDay, List<TargetFrom> targetsNewestFirst)` with nested `record TargetFrom(LocalDate validFrom, int kcal)`; `plannedDates` = this coach's PLANNED workout dates in the window, `eatenByDay` = only days with food logged.
  - `ClientFacts.targetOn(LocalDate day): Integer` (kcal of the newest target with `validFrom ≤ day`, else null).
  - `AttentionRules.reasons(ClientFacts facts): List<AttentionReasonResponse>` in the order MISSED_WORKOUTS, NO_FOOD_LOGGED, OFF_TARGET, NOTHING_SCHEDULED.
  - `AttentionRules.invitationExpired(LocalDate expiredOn): AttentionReasonResponse`.
  - `AttentionRules.sort(List<AttentionItemResponse> items): List<AttentionItemResponse>` (new list).
  - Constants `MISSED_DAYS`, `NO_FOOD_DAYS`, `OFF_TARGET_DAYS`, `OFF_TARGET_MIN_DAYS`, `AHEAD_DAYS` (public static final int).

- [ ] **Step 1: Write `OnTargetTest`:** target 2000: `within(1800.0)` and `within(2200.0)` true; `1799.9` and `2200.1` false; target 1000 with `900.0` true.
- [ ] **Step 2: Write `AttentionRulesTest`** (today = 2026-12-09, a helper builds `ClientFacts`):
  - `missedCountsPlannedInLast14Days`: planned on 11-25 (today − 14), 12-08 → `MISSED_WORKOUTS` count 2, since 2026-11-25; planned on 11-24 (today − 15) and 12-09 alone → no missed reason.
  - `noFoodNeedsTargetAndThreeEmptyDays`: target from 11-01; food on 12-06 only → `NO_FOOD_LOGGED` count 3, since 2026-12-06; food on 12-07 → none; no target → none even with no food.
  - `offTargetNeedsThreeCountedDaysAndUnderHalf`: target 2000; days 12-02..12-08: 3 counted days, 1 on target → `OFF_TARGET` count 1, ofDays 3; 2 counted days both off → none; 4 counted, 2 on target (exactly half) → none; food on today off target is ignored; a counted day before the target's `validFrom` is not counted.
  - `nothingScheduledLooksSevenDaysAhead`: planned on 12-15 (today + 6) → none; only on 12-16 (today + 7) → `NOTHING_SCHEDULED`; planned today → none.
  - `sortOrdersByReasonCountThenOldestThenName`: client with 2 reasons before 1; equal counts → smaller `since` first; undated after dated; then name case-insensitive ("anna" before "Bob"); invitations after all clients, oldest `since` first.
- [ ] **Step 3: Run:** `cd backend && ./mvnw test -Dtest='OnTargetTest,AttentionRulesTest'` → FAIL (classes missing).
- [ ] **Step 4: Implement** the records, enums, `OnTarget` (`eaten.subtract(target).abs().multiply(TEN).compareTo(target) <= 0`) and `AttentionRules` per spec §3. `AttentionRules` takes `MISSED_DAYS` from `ClientWorkoutService.MISSED_DAYS`. No Spring annotations.
- [ ] **Step 5: Run** the same command → PASS.
- [ ] **Step 6: Commit** the created files: `feat(dashboard): attention rules`.

### Task 3: Batch reads, service, controller

**Files:**
- Modify: `backend/src/main/java/com/anafitlab/backend/workout/repository/ClientWorkoutQuery.java` (batch read)
- Create: `backend/src/main/java/com/anafitlab/backend/workout/repository/ClientWorkoutRow.java` (record)
- Create: `backend/src/main/java/com/anafitlab/backend/nutrition/repository/LoggedDaysQuery.java`
- Modify: `backend/src/main/java/com/anafitlab/backend/nutrition/repository/NutritionTargetRepository.java`
- Modify: `backend/src/main/java/com/anafitlab/backend/client/repository/CoachInviteRepository.java`
- Modify: `backend/src/main/java/com/anafitlab/backend/profile/service/ClientToday.java`
- Create: `backend/src/main/java/com/anafitlab/backend/dashboard/repository/DashboardClientQuery.java`
- Create: `backend/src/main/java/com/anafitlab/backend/dashboard/dto/CoachDashboardResponse.java`, `DashboardClientsResponse.java`, `DashboardWeekResponse.java`, `DashboardFoodTodayResponse.java`, `TodayWorkoutResponse.java`
- Create: `backend/src/main/java/com/anafitlab/backend/dashboard/service/CoachDashboardService.java`
- Create: `backend/src/main/java/com/anafitlab/backend/dashboard/controller/CoachDashboardController.java`
- Test: `backend/src/test/java/com/anafitlab/backend/dashboard/CoachDashboardTest.java`

**Interfaces:**
- Consumes: Task 2's `ClientFacts`, `AttentionRules`, `OnTarget`, DTO records.
- Produces:
  - `ClientWorkoutQuery.ofClients(Collection<UUID> clientIds, UUID coachId, LocalDate from, LocalDate to, Map<UUID, LocalDate> todayByClient): List<ClientWorkoutRow>` — every status, `BY_DAY` order; `missed` of each summary computed with that row's client's today (reuse the existing row mapping).
  - `record ClientWorkoutRow(UUID clientId, ClientWorkoutSummary workout)`.
  - `LoggedDaysQuery.eatenKcal(Collection<UUID> clientIds, LocalDate from, LocalDate to): Map<UUID, Map<LocalDate, BigDecimal>>` — days with food logged only; kcal = ticked meals' non-removed items + diary entries, rounded to one decimal HALF_UP (as `DiaryTotals.round`).
  - `NutritionTargetRepository.findByClientIdInOrderByValidFromDesc(Collection<UUID> clientIds): List<NutritionTarget>`.
  - `CoachInviteRepository.countByCoachIdAndStatus(UUID coachId, InviteStatus status): long` and `findByCoachIdAndStatusAndExpiresAtBefore(UUID coachId, InviteStatus status, Instant now): List<CoachInvite>`.
  - `ClientToday.ofZone(String timezone): LocalDate` — today in that zone, UTC when null/invalid; `of(UUID)` delegates to it.
  - `DashboardClientQuery.clients(UUID coachId): List<DashboardClient>` with `record DashboardClient(UUID id, String name, RelationshipStatus status, String timezone)` — ACTIVE and PAUSED only; name `first_name || ' ' || last_name`.
  - `CoachDashboardService.dashboard(CurrentUser caller): CoachDashboardResponse`; `GET /api/v1/coach/dashboard`.

- [ ] **Step 1: Write `CoachDashboardTest`** (extends `IntegrationTestBase`, `MutableClock` at `2026-12-09T09:00:00Z`, clients in Europe/Bucharest unless stated; helpers like `ClientOverviewTest`'s `workout`, `target`, `diaryRow`, `entry`, `tick`):
  - `coachSeesOnlyOwnClients`: another coach's ACTIVE client with missed workouts → absent from `attention`, `clients`, `today`.
  - `pausedCountedNotListed`: PAUSED client with a missed workout → `clients.paused` 1, not in `attention`, its workouts not in `week`/`today`; ENDED client → nowhere.
  - `reasonsAndOrder`: client A (missed ×2 since 12-01, no food 3 days with a target) and client B (nothing scheduled) → `attention[0].id` = A with reasons `[MISSED_WORKOUTS(count 2, since 2026-12-01), NO_FOOD_LOGGED(count 3)]`, then B `[NOTHING_SCHEDULED]`.
  - `tilesCountActiveClientsOnly`: week counts (each client's Mon–Sun, any status scheduled, COMPLETED done) and `foodToday` (logged today of with-target).
  - `todayOrderedByTimeThenName`: 18:00 for "Zed", 09:00 for "Ana", untimed for "Bob" → order Ana 09:00, Zed 18:00, Bob; statuses included (one COMPLETED).
  - `eachClientUsesOwnToday` (Review Focus 1): clock `2026-12-09T11:30:00Z`; client in Pacific/Auckland (today 12-10) and client in America/Los_Angeles (today 12-09), each with a workout on 12-09 and 12-10 → Auckland's Today row is its 12-10 workout, LA's is its 12-09 workout.
  - `notesOnlyDiaryIsNotLogged` (Review Focus 2): target set; `food_diary` rows with a note only on today and the two days before → `NO_FOOD_LOGGED` present, `foodToday.logged` 0.
  - `otherCoachesWorkoutsIgnored` (Review Focus 3): the same client has a PLANNED workout of coach B on 12-05 and 12-11 → no `MISSED_WORKOUTS`; `NOTHING_SCHEDULED` present; neither in `week` or `today` for coach A.
  - `invitationsOnlyOwnExpiredWithEmailFallback` (Review Focus 4): own expired invitation without label → item kind INVITATION, name = email, reason `INVITATION_EXPIRED` since = expiry date (UTC); own valid invitation → counted in `clients.invited` (2 total) but not listed; coach B's expired invitation absent.
  - `nonCoachGets403`: CLIENT and ADMIN → 403; unauthenticated → 401.
- [ ] **Step 2: Run:** `cd backend && ./mvnw test -Dtest=CoachDashboardTest` → FAIL (404 / no handler).
- [ ] **Step 3: Implement** the reads, `ClientToday.ofZone`, DTO records (spec §5 field names), `CoachDashboardService` (window = earliest `today − MISSED_DAYS` to latest `today + AHEAD_DAYS − 1`; one call to each read; skip all reads but invitations when the coach has no ACTIVE client) and the controller. `today` sorted by start time (nulls last), then client name case-insensitive, then the query's order (stable sort). Read-only transaction.
- [ ] **Step 4: Run** `./mvnw test -Dtest=CoachDashboardTest` → PASS; then `./mvnw test` → all green (including `OpenApiContractCoverageTest`).
- [ ] **Step 5: Commit** the files above: `feat(dashboard): coach dashboard endpoint`.

### Task 4: App data layer and reason text

**Files:**
- Create: `app/lib/features/coach/dashboard/dashboard_repository.dart`, `dashboard_format.dart`
- Modify: `app/lib/core/l10n/app_en.arb`, `app_ro.arb`; regenerate l10n
- Test: `app/test/features/coach/dashboard/dashboard_repository_test.dart`, `dashboard_format_test.dart`

**Interfaces:**
- Produces:
  - `DashboardRepository.dashboard(): Future<CoachDashboard>` (via `apiCall`), `dashboardRepositoryProvider`, `coachDashboardProvider` (`FutureProvider.autoDispose<CoachDashboard>`, no automatic retry, like `overviewProvider`).
  - `String reasonText(AppLocalizations l, AttentionReason r)`.
  - ARB keys: `dashboardTitle`, `dashboardRefresh`, `dashboardClientsTile`, `dashboardClientsActive` ("{count} active"), `dashboardClientsOther` ("{paused} paused · {invited} invited"), `dashboardWorkoutsTile`, `dashboardOfTotal` ("{done} of {total}"), `dashboardFoodTile`, `dashboardAttentionTile`, `dashboardNeedsAttention`, `dashboardToday`, `dashboardAllClear` ("Everyone's on track"), `dashboardEmptyTitle` ("Add your first client"), `dashboardEmptyAction` ("Go to clients"), `dashboardReasonMissed` (plural: "1 missed workout" / "{count} missed workouts"), `dashboardReasonNoFood` ("No food logged for {days}+ days"), `dashboardReasonOffTarget` ("On target {count} of {days} days"), `dashboardReasonNothingScheduled` ("Nothing scheduled this week"), `dashboardReasonInvitationExpired` ("Invitation expired"), `dashboardStatusToDo` ("To do"). Reuse `workoutStatusInProgress`, `workoutStatusCompleted`, `workoutStatusSkipped` for the other badges. Romanian translations with `=1`/`few`/`other` where plural.

- [ ] **Step 1: Write tests:**
  - `dashboard_repository_test.dart`: `fetchesDashboard` — the fake API's `GET /coach/dashboard` JSON parses into `CoachDashboard` with one attention item and one today row.
  - `dashboard_format_test.dart`: `reasonTexts` en — "1 missed workout", "2 missed workouts", "No food logged for 3+ days", "On target 1 of 5 days", "Nothing scheduled this week", "Invitation expired"; ro — 1, 3 and 20 missed workouts use the `=1`, `few`, `other` forms.
- [ ] **Step 2: Run:** `cd app && flutter test test/features/coach/dashboard` → FAIL.
- [ ] **Step 3: Implement** repository, format and ARB keys; `flutter gen-l10n`.
- [ ] **Step 4: Run** the Step 2 command → PASS; `flutter analyze` clean.
- [ ] **Step 5: Commit** the files above (and the regenerated l10n files): `feat(app): coach dashboard data layer`.

### Task 5: Dashboard page, routing, landing

**Files:**
- Create: `app/lib/features/coach/dashboard/coach_dashboard_page.dart`, `dashboard_tiles.dart`, `attention_list.dart`, `today_strip.dart`
- Modify: `app/lib/core/routing/router.dart` (route, redirects, booking back-link)
- Modify: `app/lib/features/coach/shell/coach_shell.dart` (Dashboard nav item)
- Test: `app/test/features/coach/dashboard/coach_dashboard_page_test.dart`, `dashboard_layout_test.dart`; update `app/test/core/routing/router_test.dart`, `app/test/features/coach/coach_shell_test.dart` and any test that lands a coach on `/`

**Interfaces:**
- Consumes: Task 4's `coachDashboardProvider`, `reasonText`, ARB keys.
- Produces: `CoachDashboardPage()`; `Routes.coachDashboard` = `'/coach/dashboard'`; `Routes.coachBooking(..., bool fromDashboard = false)` adds `from=dashboard`.

- [ ] **Step 1: Write `coach_dashboard_page_test.dart`** (fake API like other coach page tests):
  - `showsTilesListsAndToday`: "12 active", "2 paused · 1 invited", "18 of 25", "7 of 10", attention count "2"; Needs attention rows with names and reason chips; Today row with "09:00", client name, workout name, badge.
  - `foodTileDashWhenNobodyHasTarget`: `withTarget` 0 → "—".
  - `allClearWhenNoAttention`: "Everyone's on track"; Today hidden when `today` is empty.
  - `emptyStateForNewCoach`: all counts 0 and lists empty → "Add your first client"; tapping "Go to clients" goes to `/coach/clients`; tiles absent.
  - `errorShowsRetry`: 500 then 200 → Retry reloads.
  - `refreshButtonReloads`: a second request is made.
  - `tapsNavigate`: client row → `/coach/clients/c1`; invitation row → the Clients page with the Invited filter (the same URL the Clients page itself produces for that filter); Today row → `/coach/workouts/calendar/w1?from=dashboard`.
- [ ] **Step 2: Write `dashboard_layout_test.dart`:** `dashboardFitsAt390` (Review Focus 5) — 390 × 844, a 40-character client name with all four client reasons, no overflow exceptions; `scrollUntilVisible` to reach Today; Needs attention appears before Today. `desktopShowsListsSideBySide` — 1280 × 900: the two section headers share a row (same `dy`).
- [ ] **Step 3: Update routing tests:** in `router_test.dart` the COACH landing expectations (~lines 327/335) change from `/coach/clients` to `/coach/dashboard`; add `coach at / -> /coach/dashboard` and `client at /coach/dashboard -> /home`; add `bookingFromDashboardBackReturnsToDashboard` (`Routes.coachBooking('w1', fromDashboard: true)` → the editor's back target is `/coach/dashboard`). In `coach_shell_test.dart` add `dashboardItemNavigatesAndIsSelected`.
- [ ] **Step 4: Run:** `cd app && flutter test test/features/coach test/core/routing/router_test.dart` → FAIL.
- [ ] **Step 5: Implement** per spec §4 and §7:
  - page and widgets: tiles 4 in a row at the shell's wide breakpoint, 2 × 2 below; Needs attention and Today side by side on wide, stacked (attention first) on narrow; reason chips in a `Wrap`; status badge via `StatusBadge` + `statusColours`; refresh button `ref.invalidate(coachDashboardProvider)`;
  - `GoRoute(Routes.coachDashboard)` inside the coach shell; every redirect that lands a coach on `Routes.coachClients` (`/`, `/profile`, client-only pages) now lands on `Routes.coachDashboard`;
  - booking back target order: `plan` → `clientPage` → `from=dashboard` → calendar;
  - sidebar Dashboard item: `selected: location.startsWith(Routes.coachDashboard)`, `onTap: go(Routes.coachDashboard)`.
- [ ] **Step 6:** Tests elsewhere that start a coach at `/` (or expect `/coach/clients` after sign-in) now land on the dashboard: give their fake API a `GET /coach/dashboard` stub (an empty dashboard) or start them at `/coach/clients` explicitly — do not weaken their assertions.
- [ ] **Step 7: Run** `flutter test` (all) and `flutter analyze` → green.
- [ ] **Step 8: Commit** the files above: `feat(app): coach dashboard page and landing`.

### Task 6: Final verification

**Files:** this plan (verification notes)

- [x] **Step 1:** `cd backend && ./mvnw test` and `cd app && flutter test && flutter analyze` → green.
- [x] **Step 2:** Final whole-branch review from the spec commit, one fix round, one re-review.
- [x] **Step 3:** Browser check by the user (backend local profile + Flutter web :5173), desktop and 390 px: coach lands on Dashboard; tiles; Needs attention reasons for seeded situations (missed workout, no food with target, off target, nothing scheduled, expired invitation); Today rows and Back from a workout; client and invitation taps; empty coach; refresh.
- [x] **Step 4:** Verification notes appended here after the user's OK; commit `docs: coach dashboard verification notes`.

## Verification notes (2026-12-12)

**Result:** executed subagent-driven on `feature/coach-dashboard` (c0c7a85..3923fc1); browser check passed (user OK).

**Tests:** on 3923fc1, backend `./mvnw test` 1028 run, 0 failures; `flutter test` 1224 passing; `flutter analyze` clean.

**Reviews:** Tasks 1, 2 and 5 approved first time; Task 3 took one fix round (ticked-meal branch of the food-logged read untested; `NO_FOOD_LOGGED.since` could fall before the client's own today − 14); Task 4 took one (tile title "Need attention"). The final whole-branch review raised 1 Important (Romanian Clients tile counts not pluralised) and 5 Minor; the Important plus two Minors were fixed in 3923fc1 and confirmed by the scoped re-review with no new breakage.

**Rulings:**
- Test `reasonsAndOrder` gives client A a planned workout ahead so its reasons are exactly missed + no food.
- `NO_FOOD_LOGGED.since` = latest logged day before today − 2 inside the client's own [today − 14, today], else null; trimmed per client in the service.
- The reviewer's "since outside the window" minor was taken into the fix round as a deviation from the plan decision.
- Today badge for a completed workout reads "Completed" (existing status string), not "Done".
- Wide layout from 840 px of page width (as the overview), so ~840–1080 px screens with the sidebar get the stacked layout.
- Final fix wave: Romanian plurals, a ticked-meal-only test, and an "Invitation" fallback name for invitations without label or email; `dashboardClientsOther` split into `dashboardClientsPaused` + `dashboardClientsInvited`.

**Parked minors:**
- Refresh with data on screen shows no loading feedback.
- The eaten-kcal SQL is duplicated in `LoggedDaysQuery` and `ClientMealDayQuery.tickedTotals`.
- The openapi operation description mentions the `NO_FOOD_LOGGED.since` window only on the field; domain-model title still says v0.23 (pre-existing).
- The " · " separator in the Clients tile lives in code, not the ARB.
- Test gaps: invitation name/id sort tie-breaks; week tile Sunday and IN_PROGRESS/SKIPPED; `eaten_at` filter on a counted day; skipping unknown reason chips; back target with both `clientPage` and `from=dashboard`; ro reason texts beyond "missed".
- Import cycle router → dashboard page → coach shell (for `coachSidebarBreakpoint`); a fourth local copy of the workout-status → badge mapping.
