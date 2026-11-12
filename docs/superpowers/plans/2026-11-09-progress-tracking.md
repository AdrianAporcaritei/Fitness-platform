# Progress Tracking (2b, measurements) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The client and the coach record body measurements; both see the same Progress page (line chart per metric over a range, change, history) and a Progress card on the profile page.

**Architecture:** One endpoint set `/api/v1/clients/{clientId}/measurements` for both roles in the backend `profile` feature (2a pattern: `ClientAccessPolicy`, author-only edits). The Flutter app loads the list (optionally `from` a date) and computes the chart series and changes itself, drawing with `fl_chart`.

**Tech Stack:** Spring Boot 4.1.1 / Java 21, JPA (`ddl-auto=validate`), Flyway, PostgreSQL 17, Testcontainers + MockMvc; Flutter web, Riverpod, go_router, swagger_parser/freezed generated client, `fl_chart`.

**Spec:** `docs/superpowers/specs/2026-11-09-progress-tracking-design.md` (domain model v0.17, decision #41)

## Global Constraints

- Branch `feature/progress-tracking` (from master 62b5204 + docs commit 62be86b). Next migration is `V13__progress_measurement.sql`, SQL exactly as spec §3.1.
- `docs/api/openapi.yaml` changes before code; regenerate with `cd app && dart run swagger_parser && dart run build_runner build -d`. Never hand-edit or `dart format` `app/lib/core/api/generated/` or `app/lib/core/l10n/app_localizations*.dart` (`flutter gen-l10n` regenerates them). `dart format` only files you changed.
- Backend code in `profile/` (`controller/`, `service/`, `repository/`, `entity/`, `dto/`), next to goals and health notes; tests in `backend/src/test/java/com/anafitlab/backend/profile/`.
- Access exactly as 2a: read `policy.requireReadAccess` (client own; coach ACTIVE or PAUSED), writes `policy.requireWriteAccess` (client own; coach ACTIVE). Failure → 404 `CLIENT_NOT_FOUND` (a PAUSED coach's write included). Wrong measurement id for this client → 404 `MEASUREMENT_NOT_FOUND`. Not the author → 403 `NOT_AUTHOR`. Order of checks: access, then existence, then author.
- Ranges: weight 20–400 kg, body fat 2–70 %, each circumference 10–300 cm; notes ≤ 1000. Validation error codes: `OUT_OF_RANGE`, `TOO_LONG`, `REQUIRED` (field `measuredOn` missing; field `values` when no number is set), `IN_FUTURE` (field `measuredOn` after `ClientToday.of(clientId)`).
- Rounding in the request's compact constructor: `weightKg` `setScale(2, HALF_UP)`, the other six `setScale(1, HALF_UP)`; `notes` stripped, blank → null.
- New error code `MEASUREMENT_NOT_FOUND`: `error.MEASUREMENT_NOT_FOUND` in `messages.properties` ("Measurement not found.") and `messages_ro.properties` ("Măsurătoarea nu a fost găsită."), `error_MEASUREMENT_NOT_FOUND` in `app_en.arb` / `app_ro.arb` (same texts), entry in `app/lib/core/errors/error_messages.dart`.
- Every new UI string in `app_en.arb` and `app_ro.arb` (texts in the tasks). Only new dependency: `fl_chart` (latest stable, `flutter pub add fl_chart`).
- Never `git add -A` / `git add .`: the untracked `docs/design/exercices-example/` and `docs/design/workout-dashboard/` belong to the user. Commit trailer: `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Tests: backend `cd backend && ./mvnw test` (Task 2 may run `-Dtest='!OpenApiContractCoverageTest'`; from Task 3 the full suite must pass); app `cd app && flutter analyze` (clean) and `flutter test`.

## Review Focus

1. **Future date near midnight in the client's zone.** Clock `2026-11-16T22:30:00Z`, client `Europe/Bucharest` (today 17 Nov): 17 Nov accepted, 18 Nov `IN_FUTURE`; a UTC client: 17 Nov `IN_FUTURE`. Pinned by `futureDateUsesClientTimezone` (Task 3). The app's date picker uses the device date (as 3c R11); the server stays the authority.
2. **Same-day entries on the chart.** The client weighs at home and the coach measures in the gym on the same day: one point for that day (the newest `createdAt`), history shows both. Pinned by `sameDayNewestWins` (Task 4).
3. **Decimal comma in Romanian.** "72,4" saves 72.4 and is shown as "72,4 kg" in RO. Pinned by `dialogAcceptsDecimalComma` (Task 5) and `romanianFormatsDecimalComma` (Task 5).
4. **An entry by a former or deleted coach.** After the coach relationship ends, the client still sees the coach's entries, with no Edit/Delete; a deleted author shows "by a deleted account". Pinned by `formerCoachEntriesAreReadOnly` (Task 3) and `deletedAuthorLabel` (Task 5).
5. **Paused coach.** Reads the page; Add / Edit / Delete hidden; a write anyway answers 404 `CLIENT_NOT_FOUND` and nothing changes. Pinned by `pausedCoachReadsOnly` (Task 3) and `cardHidesAddForPausedCoach` (Task 6).

---

### Task 1: Contract, generated client, `fl_chart`

**Files:**
- Modify: `docs/api/openapi.yaml`, `app/pubspec.yaml` (+ lock), regenerated `app/lib/core/api/generated/`, `app/test/support/fixtures.dart`

**Interfaces:**
- Produces (OpenAPI, tag `progress`): operations `listMeasurements` `GET /clients/{clientId}/measurements` (query `from`, `format: date`, optional) → 200 `MeasurementList`; `createMeasurement` `POST …` body `MeasurementRequest` → 201 `Measurement`; `updateMeasurement` `PUT /clients/{clientId}/measurements/{id}` → 200 `Measurement`; `deleteMeasurement` `DELETE …/{id}` → 204. Error responses 400 / 401 / 403 / 404 with codes from Global Constraints in descriptions.
- Schemas: `MeasurementRequest` {`measuredOn` (date, required), `weightKg`, `bodyFatPct`, `waistCm`, `hipsCm`, `chestCm`, `armCm`, `thighCm` (number | null, min/max from Global Constraints), `notes` (string | null, maxLength 1000)}; `Measurement` {`id` uuid, `measuredOn` date, the seven values (number | null), `notes` (string | null), `recordedBy` (`Author` | null, existing schema), `createdAt`, `updatedAt` (date-time), `canEdit` bool} — all required; `MeasurementList` {`items`: `Measurement[]`, required}.
- Fixtures: `measurementJson({String id = 'm1', String measuredOn = '2026-11-02', double? weightKg = 72.4, double? bodyFatPct, double? waistCm, double? hipsCm, double? chestCm, double? armCm, double? thighCm, String? notes, Map<String, dynamic>? recordedBy, String createdAt = '2026-11-02T08:00:00Z', bool canEdit = true})` (`recordedBy` defaults to `authorJson()`), `measurementListJson(List<Map<String, dynamic>> items)`.

- [ ] **Step 1:** Edit `openapi.yaml` as above.
- [ ] **Step 2:** `cd app && flutter pub add fl_chart`; regenerate the client; `flutter analyze` clean.
- [ ] **Step 3:** Add the fixtures; `flutter test` PASS.
- [ ] **Step 4:** Commit `feat(api): progress measurements contract`.

### Task 2: Schema and entity

**Files:**
- Create: `backend/src/main/resources/db/migration/V13__progress_measurement.sql`, `profile/entity/ProgressMeasurement.java`, `profile/repository/ProgressMeasurementRepository.java`
- Modify: `backend/src/test/java/com/anafitlab/backend/support/IntegrationTestBase.java` (truncate list + `progress_measurement`), `SchemaConstraintsTest.java`, `RepositoriesTest.java`

**Interfaces:**
- Produces: entity `ProgressMeasurement` (fields mirror the table; `BigDecimal` values; `LocalDate measuredOn`; `UUID clientId`, `UUID recordedBy`; `@CreationTimestamp createdAt`, `@UpdateTimestamp updatedAt`). Repository: `List<ProgressMeasurement> findByClientIdOrderByMeasuredOnDescCreatedAtDesc(UUID clientId)`, `List<ProgressMeasurement> findByClientIdAndMeasuredOnGreaterThanEqualOrderByMeasuredOnDescCreatedAtDesc(UUID clientId, LocalDate from)`, `Optional<ProgressMeasurement> findByIdAndClientId(UUID id, UUID clientId)`.

- [ ] **Step 1: Failing tests.** `SchemaConstraintsTest`: `measurementNeedsAValue` (insert with only `notes` → `ck_measurement_has_value`), `measurementRanges` (weight 19.99 and 400.01, body fat 1.9 and 70.1, waist 9.9 and 300.1 each rejected by their named CHECK; 20 / 400 / 2 / 70 / 10 / 300 accepted), `measurementCascadesWithClient` (delete the client `app_user` → row gone), `measurementAuthorSetNull` (delete the coach author → row kept, `recorded_by` null). `RepositoriesTest`: `measurementsOrderedAndFiltered` (three rows on 1, 3, 3 Nov with different `created_at` → order 3 Nov newest, 3 Nov older, 1 Nov; `from = 2026-11-02` → the two 3 Nov rows).
- [ ] **Step 2:** `cd backend && ./mvnw test -Dtest='SchemaConstraintsTest,RepositoriesTest'` → FAIL.
- [ ] **Step 3:** Migration, entity, repository.
- [ ] **Step 4:** Same command → PASS; `./mvnw test -Dtest='!OpenApiContractCoverageTest'` PASS.
- [ ] **Step 5:** Commit `feat(backend): progress measurement schema`.

### Task 3: Service, controller, integration tests

**Files:**
- Create: `profile/dto/SaveMeasurementRequest.java`, `profile/dto/MeasurementResponse.java`, `profile/dto/MeasurementListResponse.java`, `profile/service/MeasurementService.java`, `profile/controller/MeasurementController.java`
- Modify: `messages.properties`, `messages_ro.properties`
- Test: `backend/src/test/java/com/anafitlab/backend/profile/MeasurementsTest.java` (extends `IntegrationTestBase`, helpers in the style of `GoalsTest`: `coach(email)`, `client(email)`, `create/list/replace/remove(actor, clientId, …)`, `changeStatus(link, status)`, `MutableClock testClock`)

**Interfaces:**
- Consumes: `ClientAccessPolicy`, `ClientToday.of(UUID)`, `AuthorLookup.byIds`, `AuthorResponse`, `FieldValidationException`.
- Produces: `SaveMeasurementRequest(@NotNull(message="REQUIRED") LocalDate measuredOn, BigDecimal weightKg, BigDecimal bodyFatPct, BigDecimal waistCm, BigDecimal hipsCm, BigDecimal chestCm, BigDecimal armCm, BigDecimal thighCm, @Size(max=1000, message="TOO_LONG") String notes)` with `@DecimalMin/@DecimalMax(message="OUT_OF_RANGE")` per Global Constraints and the rounding compact constructor. `MeasurementResponse(UUID id, LocalDate measuredOn, BigDecimal weightKg, … thighCm, String notes, AuthorResponse recordedBy, Instant createdAt, Instant updatedAt, boolean canEdit)`; `MeasurementListResponse(List<MeasurementResponse> items)`. `MeasurementService.list(CurrentUser, UUID clientId, LocalDate from /* nullable */)`, `create(CurrentUser, UUID clientId, SaveMeasurementRequest)`, `update(CurrentUser, UUID clientId, UUID id, SaveMeasurementRequest)`, `delete(CurrentUser, UUID clientId, UUID id)`. Writes use `saveAndFlush`.

- [ ] **Step 1: Failing tests** (`MeasurementsTest`):
  - `clientCreatesAndReads` (201, `recordedBy.role` = CLIENT, `canEdit` true; GET lists it); `coachCreates` (`recordedBy.id` = coach).
  - `listOrderAndFrom` (rows 1, 3, 3 Nov with the clock advanced between the 3 Nov saves → order by day desc then newest; `?from=2026-11-02` → 2 items).
  - `rounding` (weight 72.456 → 72.46, waist 80.25 → 80.3).
  - `strangersGet404` (another client, unrelated coach, ENDED coach: GET and POST → 404 `CLIENT_NOT_FOUND`).
  - `pausedCoachReadsOnly` (GET 200 with `canEdit` false on the coach's own entry; POST / PUT / DELETE → 404 `CLIENT_NOT_FOUND`; row unchanged).
  - `clientWithoutCoachCanAdd` (client with no `coach_client` → 201).
  - `onlyAuthorChanges` (coach PUT / DELETE on the client's entry → 403 `NOT_AUTHOR`, and the reverse).
  - `formerCoachEntriesAreReadOnly` (coach adds, relationship ENDED, client GET → entry present, `canEdit` false; client PUT → 403 `NOT_AUTHOR`); `newCoachSeesHistory` (second coach ACTIVE → sees both earlier entries).
  - `validation` (no number → `values` `REQUIRED`; notes only → `values` `REQUIRED`; each bound ±0.1 / ±0.01 → that field `OUT_OF_RANGE`; notes 1001 chars → `TOO_LONG`; no `measuredOn` → `REQUIRED`).
  - `futureDateUsesClientTimezone` (clock `2026-11-16T22:30:00Z`; client `app_user.timezone = 'Europe/Bucharest'` via `JdbcTemplate`: 17 Nov → 201, 18 Nov → `measuredOn` `IN_FUTURE`; timezone UTC: 17 Nov → `IN_FUTURE`).
  - `unknownIdIs404` (PUT / DELETE of a random id, and of another client's measurement id → 404 `MEASUREMENT_NOT_FOUND`).
  - `deleteRemoves` (204, then GET has no item).
- [ ] **Step 2:** `./mvnw test -Dtest=MeasurementsTest` → FAIL.
- [ ] **Step 3:** Implement DTOs, service (rules spec §5; `canEdit` = author is caller && `policy.canWrite`), controller (DTOs only), messages.
- [ ] **Step 4:** `./mvnw test` (full, including `OpenApiContractCoverageTest`) → PASS.
- [ ] **Step 5:** Commit `feat(backend): progress measurements`.

### Task 4: App data layer, metrics, routes and client nav

**Files:**
- Create: `app/lib/features/progress/progress_repository.dart`, `app/lib/features/progress/progress_metrics.dart`, `app/lib/features/progress/progress_page.dart` (placeholder scaffold with the title only; Task 5 fills it)
- Modify: `app/lib/core/routing/router.dart` (`Routes.progress = '/progress'`, `Routes.coachClientProgress(String clientId) => '${coachClient(clientId)}/progress'`; `/progress` in `_signedInOnly` and `_known`, client-only like `/workouts`; coach route nested under `${Routes.coachClients}/:clientId`), `app/lib/features/client/client_shell.dart` (destination Progress between Workouts and Profile), `app/lib/core/errors/error_messages.dart`, arb files
- Test: `app/test/features/progress/progress_metrics_test.dart`, `progress_repository_test.dart`, `app/test/features/client/client_shell_test.dart`

**Interfaces:**
- Produces:
  - `enum ProgressRange { threeMonths, sixMonths, oneYear, all }` with `DateTime? from(DateTime today)` (today minus 3 / 6 / 12 calendar months; `all` → null).
  - `ProgressRepository(Api)` with `list(String clientId, {DateTime? from})`, `create(String clientId, MeasurementRequest)`, `update(String clientId, String id, MeasurementRequest)`, `delete(String clientId, String id)`; `progressRepositoryProvider`; `measurementsProvider` = `FutureProvider.autoDispose.family<List<Measurement>, ({String clientId, ProgressRange range})>`; after any write the repository caller does `ref.invalidate(measurementsProvider)`.
  - `enum ProgressMetric { weight, bodyFat, waist, hips, chest, arm, thigh }` with `double? valueOf(Measurement m)` and `String unit` (`kg`, `%`, `cm`).
  - `List<MetricPoint> seriesOf(List<Measurement> items, ProgressMetric metric)` (`MetricPoint(DateTime day, double value)`), ascending by day, one point per day: the item with the newest `createdAt` among those with a value for that metric; `double? changeOf(List<MetricPoint>)` = last − first, null with < 2 points.
  - Arb: `clientNavProgress` "Progress" / "Progres"; `progressTitle` "Progress" / "Progres".

- [ ] **Step 1: Failing tests.** `progress_metrics_test`: `sameDayNewestWins` (two weights on 3 Nov, createdAt 08:00 = 71.0 and 18:00 = 72.0 → one point 72.0), `seriesSkipsMissingValues` (an entry with only waist is absent from the weight series), `changeOfSeries` (70.0 → 72.5 → 2.5; one point → null; empty → null), `rangeFrom` (today 2026-11-30: 3M → 2026-08-30, 6M → 2026-05-30, 1Y → 2025-11-30; 2026-05-31 minus 3M → 2026-02-28). `progress_repository_test`: `listSendsFrom` (FakeApi records query `from=2026-05-09` for 6M with today 2026-11-09; none for `all`). `client_shell_test`: `progressDestination` (four destinations in order Home, Workouts, Progress, Profile; tapping Progress goes to `/progress`); `coachCannotOpenClientProgressRoute` (coach on `/progress` → redirected like `/workouts`).
- [ ] **Step 2:** `flutter test test/features/progress test/features/client/client_shell_test.dart` → FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** `flutter analyze && flutter test` PASS.
- [ ] **Step 5:** Commit `feat(app): progress data, metrics and navigation`.

### Task 5: Progress page and measurement dialog

**Files:**
- Create: `app/lib/features/progress/progress_chart.dart` (`fl_chart` line chart widget), `progress_history.dart` (history list + row menu), `measurement_dialog.dart`
- Modify: `app/lib/features/progress/progress_page.dart`, arb files
- Test: `app/test/features/progress/progress_page_test.dart`, `measurement_dialog_test.dart`

**Interfaces:**
- Consumes: Task 4 providers and metrics; `parseDecimal` from `client_profile/profile_form_dialog.dart` (move it to `app/lib/core/util/decimal.dart` if importing across features reads badly, and update its one user); `clientSummaryProvider(clientId).canWrite` for whether Add is shown.
- Produces: `ProgressPage({required String clientId})`; `showMeasurementDialog(BuildContext, {required String clientId, Measurement? existing}) -> Future<bool>` (true when saved).
- Arb (en / ro): `progressAdd` "Add measurement" / "Adaugă măsurătoare"; `progressEmpty` "No measurements yet" / "Nicio măsurătoare încă"; `progressNeedTwo` "Add one more measurement to see a chart" / "Adaugă încă o măsurătoare ca să vezi graficul"; metric labels `progressMetricWeight` "Weight"/"Greutate", `progressMetricBodyFat` "Body fat"/"Grăsime corporală", `progressMetricWaist` "Waist"/"Talie", `progressMetricHips` "Hips"/"Șolduri", `progressMetricChest` "Chest"/"Piept", `progressMetricArm` "Arm"/"Braț", `progressMetricThigh` "Thigh"/"Coapsă"; ranges `progressRange3m` "3M"/"3L", `progressRange6m` "6M"/"6L", `progressRange1y` "1Y"/"1A", `progressRangeAll` "All"/"Tot"; `progressChangeInRange` "{change} in {range}" / "{change} în {range}" with range words `progressRangeWords3m` "3 months"/"3 luni", `…6m` "6 months"/"6 luni", `…1y` "1 year"/"1 an", `…All` "total"/"total"; `progressBy` "by {name}" / "de {name}", `progressByYou` "by you" / "de tine", `progressByDeleted` "by a deleted account" / "de un cont șters"; `progressEdit` "Edit"/"Editează", `progressDelete` "Delete"/"Șterge", `progressDeleteConfirm` "Delete this measurement?" / "Ștergi această măsurătoare?"; dialog: `measurementDate` "Date"/"Data", `measurementWeight` "Weight (kg)"/"Greutate (kg)", `measurementBodyFat` "Body fat (%)"/"Grăsime corporală (%)", `measurementCircumferences` "Circumferences (cm)"/"Circumferințe (cm)", `measurementNotes` "Notes"/"Note", `measurementNeedValue` "Enter at least one value" / "Introdu cel puțin o valoare", `measurementInvalidNumber` "Enter a number" / "Introdu un număr".

- [ ] **Step 1: Failing tests.** `progress_page_test` (FakeApi, `pumpCoach` / client harness from `test/support`): `emptyState` (no items → `progressEmpty` + Add); `chipsDisabledWithoutData` (only weights → Waist chip disabled, Weight selected); `rangeChangeReloads` (tap 1Y → second GET with the 1Y `from`); `summaryShowsChange` (weights 74.0 on 1 Sep, 72.4 on 2 Nov, range 6M → text contains "−1.6 kg" and "6 months"); `needTwoPoints` (one weight → `progressNeedTwo`, no `LineChart`); `chartRendersPoints` (three weights → `LineChart` with 3 spots); `menuOnlyWhenCanEdit` (item `canEdit` false → no ⋮); `deleteConfirms` (⋮ → Delete → confirm → DELETE sent, list reloads); `deletedAuthorLabel` (`recordedBy` null → "by a deleted account"); `romanianFormatsDecimalComma` (locale ro → "72,4 kg"). `measurement_dialog_test`: `dialogAcceptsDecimalComma` ("72,4" → POST body `weightKg` 72.4); `emptyShowsNeedValue` (no numbers → `measurementNeedValue`, no request); `invalidNumber` ("7x" → `measurementInvalidNumber`); `noFutureDates` (date picker `lastDate` = today); `serverFieldErrorOnField` (400 `{errors:[{field:'waistCm',code:'OUT_OF_RANGE'}]}` → message under Waist); `editPrefills` (existing measurement → fields filled, PUT on save).
- [ ] **Step 2:** `flutter test test/features/progress` → FAIL.
- [ ] **Step 3:** Implement per spec §6.4–6.6 (default range 6M and metric Weight or the first with data; history grouped by day, values joined with " · ", "by you" when `recordedBy.id` is the signed-in user, otherwise "by <firstName>"; note 2 lines with tap to expand; summary in neutral colour; numbers via `NumberFormat.decimalPattern(locale)`; loading and error-with-retry states as the other pages; for a coach the header has a back arrow to `Routes.coachClient(clientId)`). Add the test `coachBackArrow` (coach → back arrow → client page).
- [ ] **Step 4:** `flutter analyze && flutter test` PASS.
- [ ] **Step 5:** Commit `feat(app): progress page and measurement dialog`.

### Task 6: Progress card on the profile page

**Files:**
- Create: `app/lib/features/progress/progress_card.dart`
- Modify: `app/lib/features/client_profile/client_profile_page.dart` (card after `GoalsSection`), arb files
- Test: `app/test/features/progress/progress_card_test.dart`, `app/test/features/client_profile/client_own_profile_test.dart`

**Interfaces:**
- Consumes: `measurementsProvider((clientId: …, range: ProgressRange.all))`, `seriesOf`, `changeOf`, `showMeasurementDialog`, `Routes.progress` / `Routes.coachClientProgress`.
- Produces: `ProgressCard({required String clientId, required bool canWrite, required bool isOwn})` (`isOwn` → View progress goes to `/progress`, else to the coach route).
- Arb: `progressCardTitle` "Progress"/"Progres"; `progressView` "View progress"/"Vezi progresul"; `progressLatestWeight` "{value} · {date}"; `progressSinceFirst` "{change} since {date}" / "{change} din {date}"; `progressLastEntry` "Last measurement: {date}" / "Ultima măsurătoare: {date}".

- [ ] **Step 1: Failing tests.** `cardEmpty` (no items → `progressEmpty`, Add shown with `canWrite`); `cardLatestAndChange` (weights 76.6 on 12 Jan, 72.4 on 3 Nov → "72.4 kg · 3 Nov" and "−4.2 kg since 12 Jan"); `cardWithoutWeights` (only waist → `progressLastEntry`); `cardHidesAddForPausedCoach` (`canWrite` false → no Add, View shown); `viewGoesToProgress` (client → `/progress`; coach → `/coach/clients/c1/progress`); `addRefreshesCard` (save in dialog → card shows the new latest). `client_own_profile_test`: `ownProfileShowsProgressCard`.
- [ ] **Step 2:** `flutter test test/features/progress/progress_card_test.dart test/features/client_profile` → FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** `flutter analyze && flutter test` PASS; `cd backend && ./mvnw test` PASS.
- [ ] **Step 5:** Commit `feat(app): progress card on the profile page`.

### Task 7: Verification

- [ ] Run backend, app and the full suites; the user checks in the browser: as the client add weekly weigh-ins (one back-dated, one with a decimal comma in RO), check the chart, metric chips and ranges, edit and delete own entries; as the coach add one, the client sees "by …"; pause the relationship → coach read-only; 390 px layout.
- [ ] Append "Verification (date)" notes to this plan, commit `docs: progress tracking verification notes`; delete `.superpowers/sdd/2026-11-09-progress-tracking` if used; merge only with the user's consent.

## Verification (2026-11-12)

- Backend 622 tests and app 754 tests green on master after the 2b + 2c merge (bff2c50); `flutter analyze` clean.
- The user checked the progress pages in the browser (client weigh-ins incl. back-dated and decimal comma in RO, chart chips and ranges, edit/delete own entries, coach entry shown "by …", paused coach read-only, 390 px layout): looks good.
- Follow-up from the check: body composition values (fat mass kg, muscle mass %, muscle mass kg) added as decision #43, merged in c5f4c3a.
