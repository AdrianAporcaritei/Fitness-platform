# Nutrition Targets (slice 7) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The coach calculates (or types) a client's daily kcal / macro target on the server. The history is kept, and the client and the coach see the current target and compare the planned meal day with it.

**Architecture:**
- **Calculation:** a pure `NutritionCalculator` in `nutrition/service` does all the maths. `NutritionTargetService` loads the inputs (profile, latest weight / body fat, active goal, the client's today) and owns the preview, save and list.
- **Storage:** `nutrition_target` is a JPA entity. The `calculation` row (with jsonb) is written and read with JDBC, like `AuditLogWriter`, so no Hibernate JSON mapping is needed.
- **Meal day:** `ClientMealDayService.day` adds the target valid on the date.
- **App:** a new `features/nutrition/targets/` folder holds the repository, the profile card, the calculator dialog and the manual dialog. `DaySummaryCard` takes an optional target.

**Tech Stack:** Spring Boot 4.1.1 / Java 21, JPA + JDBC, Flyway, PostgreSQL, Testcontainers; Flutter, Riverpod, swagger_parser client.

**Spec:** `docs/superpowers/specs/2026-11-22-nutrition-targets-design.md` (domain model v0.26, decision #50). Read both before every task.

## Global Constraints

- Branch `feature/nutrition-targets` from `master`; migration **V21** (`V21__nutrition_target.sql`).
- **Contract first:** `docs/api/openapi.yaml` changes before code. Then regenerate with `cd app && dart run swagger_parser && dart run build_runner build -d`. Never hand-edit or format `app/lib/core/api/generated/` or `app/lib/core/l10n/app_localizations*.dart`.
- **Access:** reads use `ClientAccessPolicy.requireReadAccess`; writes use `requireWriteAccess` plus role COACH. Any access failure → 404 `CLIENT_NOT_FOUND`. A CLIENT POST → 403 via the security matcher; ADMIN → 403.
- "Today" is always the client's today: `ClientToday.of(clientId)` (profile package, UTC fallback).
- **Rounding:** `BigDecimal` `RoundingMode.HALF_UP` everywhere. BMR and TDEE get 1 decimal; adjustment kcal, kcal and grams are whole numbers.
- **Error codes:**
  - 409: `PROFILE_REQUIRED`, `WEIGHT_REQUIRED`, `BODY_FAT_REQUIRED`, checked in that order.
  - 400 field code: `MACROS_EXCEED_KCAL` on field `kcal`, plus the usual `OUT_OF_RANGE` / `REQUIRED`.
  - Texts are copied verbatim from spec §5 into `messages.properties`, `messages_ro.properties`, `app_en.arb`, `app_ro.arb` and `lib/core/errors/error_messages.dart` (both the code list and the switch).
- **Ranges:**

  | Field | Range |
  |---|---|
  | kcal | 800–6000 int |
  | protein / carbs / fat | 0–1000, ≤ 1 decimal |
  | adjustmentPct | −40…40 int |
  | proteinGPerKg | 0.5–4.0, 1 decimal |
  | fatGPerKg | 0.3–2.0, 1 decimal |

- **Parameter defaults:** protein 1.8, fat 0.8. The adjustment comes from the newest ACTIVE goal (by `createdAt`): `WEIGHT_LOSS` −20, `MUSCLE_GAIN` +10, otherwise 0.
- **Activity factors:** 1.2 / 1.375 / 1.55 / 1.725 / 1.9.
- **App:** RO / EN strings, decimal comma in RO via `nutritionNumber(context)`, 390 px to desktop, colours only from `AppTokens`. Over target = `AppTokens.errorText`.
- **Git hygiene:**
  - Never `git add -A` / `git add .`. Never stage `app/test/core/validation/validators_test.dart` or `docs/design/*` (they're the user's).
  - Every commit ends with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- No new dependencies.

## Review Focus

1. **The client's timezone moves "today" back a day after a save,** so the current target's `validFrom` is after today. Saving must still work: replace when `validFrom >= today`, never write `valid_to < valid_from`. The day lookup uses "newest `valid_from <= date`", not `valid_to`, so overlapping history can't return two rows. Test in Task 4.
2. **Two coaches' tabs, or a double click, save at once.** The coach–client link row lock serializes them, so there's no unique-index 500 and one current target remains. Test in Task 4 with `RowLockRace.runAll`.
3. **The latest measurement has weight but no body fat** (or the reverse). Weight and body fat are picked independently, each from its own newest measurement. Measurements dated after today are ignored. Test in Task 3.
4. **The coach edits one final number back to the calculated value.** The origin is decided by comparing all four saved numbers with the recalculated values (`BigDecimal.compareTo`, so `150` equals `150.0`), not by any flag the app sends. Test in Task 4.
5. **A PAUSED link or an ENDED coach has the calculator open, or the link changes while it's open.** Preview and save answer 404, and the app shows the error in the dialog instead of crashing. Tests in Task 3 (backend) and Task 7 (dialog error).

---

### Task 1: Contract and generated client

**Files:**
- Modify: `docs/api/openapi.yaml`
- Regenerate: `app/lib/core/api/generated/**` (generator output only)

**Interfaces:**
- Produces:
  - **Schemas:**
    - `NutritionCalculationRequest {adjustmentPct?: int, proteinGPerKg?: number, fatGPerKg?: number}`
    - `NutritionCalculationInputs {weightKg, weightMeasuredOn (date), heightCm, ageYears, sex, activityLevel, bodyFatPct?, bodyFatMeasuredOn?, adjustmentPct, proteinGPerKg, fatGPerKg}`
    - `NutritionCalculation {formula (BmrFormula enum, reuse the existing one), inputs, bmr, tdee, adjustmentKcal, kcal, proteinG, carbsG, fatG}`
    - `NutritionTargetRequest {kcal, proteinG, carbsG, fatG, calculation?: NutritionCalculationRequest}` (kcal, proteinG, carbsG, fatG required)
    - `NutritionTarget {id, validFrom, validTo?, kcal, proteinG, carbsG, fatG, origin (CALCULATED|MANUAL_OVERRIDE), setBy?: Author, createdAt, calculation?: NutritionCalculation}`
    - `DayTarget {kcal, proteinG, carbsG, fatG}`
    - `ClientMealDay.target?: DayTarget` (nullable, not required)
  - **Paths:** tag `nutrition-targets`; operationIds `previewNutritionTarget` (POST `/clients/{clientId}/nutrition-targets/preview`), `createNutritionTarget` (POST `/clients/{clientId}/nutrition-targets`, 201) and `listNutritionTargets` (GET same path).
  - **Responses:** 400 (validation, `MACROS_EXCEED_KCAL`), 401, 403, 404 `CLIENT_NOT_FOUND`, 409 (the three codes).
  - **Deliberate change from the spec text:** `setBy` is an `Author` object, the pattern `Measurement.recordedBy` already uses, instead of `setByName`. It's still null when the author's account is deleted.

- [ ] **Step 1:** Create branch `feature/nutrition-targets` from `master`.
- [ ] **Step 2:** Add the schemas and paths above to `openapi.yaml`. Follow the style of `/clients/{clientId}/measurements`: descriptions name the access rules and every error code, and ranges go as `minimum` / `maximum` / `multipleOf: 0.1`.
- [ ] **Step 3:** Run `cd backend && ./mvnw test -Dtest='!OpenApiContractCoverageTest'` → PASS. The coverage test sees the three new operations only once Task 4 has them all, and from Task 4 on the full suite passes.
- [ ] **Step 4:** Commit: `feat(api): nutrition targets contract`.
- [ ] **Step 5:** Regenerate: `cd app && dart run swagger_parser && dart run build_runner build -d`. Then `flutter analyze`: no new issues. Note the generated client class and method names for Task 6.
- [ ] **Step 6:** Commit only the generated files: `chore(app): regenerate API client for nutrition targets`.

### Task 2: `NutritionCalculator` (pure maths, unit tests)

**Files:**
- Create: `backend/src/main/java/com/anafitlab/backend/nutrition/service/NutritionCalculator.java`
- Create: `backend/src/main/java/com/anafitlab/backend/nutrition/service/CalculationInput.java`
- Create: `backend/src/main/java/com/anafitlab/backend/nutrition/service/CalculationResult.java`
- Test: `backend/src/test/java/com/anafitlab/backend/nutrition/NutritionCalculatorTest.java`

**Interfaces:**
- Produces:
  - `record CalculationInput(BmrFormula formula, Sex sex, int ageYears, BigDecimal weightKg, BigDecimal heightCm, BigDecimal bodyFatPct /*nullable*/, ActivityLevel activity, int adjustmentPct, BigDecimal proteinGPerKg, BigDecimal fatGPerKg)`
  - `record CalculationResult(BigDecimal bmr, BigDecimal tdee, int adjustmentKcal, int kcal, int proteinG, int carbsG, int fatG)`
  - `final class NutritionCalculator` (static only):
    - `static BigDecimal bmr(BmrFormula f, Sex s, int age, BigDecimal w, BigDecimal h, BigDecimal bf)`
    - `static BigDecimal activityFactor(ActivityLevel a)`
    - `static CalculationResult calculate(CalculationInput in)`, which throws `FieldValidationException.of("kcal", "MACROS_EXCEED_KCAL")` when carbs < 0.
  - The caller guarantees `bf` is non-null for KATCH_MCARDLE / CUNNINGHAM. The calculator throws `IllegalArgumentException` otherwise.

- [ ] **Step 1: Verify coefficients.** Check every coefficient in spec §4 against its primary source:
  - Mifflin 1990;
  - Harris–Benedict 1919;
  - Roza & Shizgal 1984;
  - Katch-McArdle;
  - Cunningham 1980;
  - Schofield 1985 (WHO/FAO/UNU tables);
  - Henry 2005 (Oxford, weight-only equations).

  If a source differs from the spec, **stop and report the difference to the controller** before coding. Don't change the spec silently. Put the citation in a comment beside each formula.
- [ ] **Step 2: Write the failing tests.** Reference subjects:
  - **male:** 80 kg, 180 cm, 30 y, 20 % BF (LBM 64);
  - **female:** 60 kg, 165 cm, 25 y, 25 % BF (LBM 45).

  Expected BMR (1 decimal, HALF_UP):

  | Formula | Male | Female |
  |---|---|---|
  | MIFFLIN_ST_JEOR | 1780.0 | 1345.3 |
  | HARRIS_BENEDICT_ORIGINAL | 1864.5 | 1417.2 |
  | HARRIS_BENEDICT_REVISED | 1853.6 | 1405.3 |
  | KATCH_MCARDLE | 1752.4 | 1342.0 |
  | CUNNINGHAM | 1908.0 | 1490.0 |
  | SCHOFIELD | 1790.9 (30–59) | 1375.7 (18–29) |
  | OXFORD | 1729.0 (30–59) | 1344.0 (18–29) |

  More tests:
  - `ageBandEdges`, for SCHOFIELD and OXFORD, both sexes: ages 17/18, 29/30 and 59/60 pick different bands, and OXFORD 69/70 too. Assert the band's coefficients by recomputing `a*W + b` in the test.
  - `activityFactors`: the five values.
  - `fullPipeline`: male, MIFFLIN, MODERATE, −20 %, 1.8 / 0.8 → bmr 1780.0, tdee 2759.0, adjustmentKcal −552, kcal 2207, protein 144, fat 64, carbs 264.
  - `positiveAdjustment`: +10 %, rounded HALF_UP.
  - `carbsBelowZeroIsFieldError`: protein 4.0 g/kg, fat 2.0 g/kg, −40 % on the female subject → `FieldValidationException` with field `kcal`, code `MACROS_EXCEED_KCAL`.
  - `carbsExactlyZeroIsAllowed`.
- [ ] **Step 3:** Run `cd backend && ./mvnw test -Dtest=NutritionCalculatorTest`. Expected: compile failure / FAIL.
- [ ] **Step 4:** Implement it. Do the maths in `BigDecimal` (multiply by `new BigDecimal("13.7516")` and so on). Round only at the six points in spec §4.
- [ ] **Step 5:** Run the tests again. Expected: PASS.
- [ ] **Step 6:** Commit: `feat(nutrition): BMR/TDEE/macro calculator`.

### Task 3: Schema, entity, inputs and preview endpoint

**Files:**
- Create: `backend/src/main/resources/db/migration/V21__nutrition_target.sql`
- Create in `nutrition/entity/`: `NutritionTarget.java`, `TargetOrigin.java`
- Create in `nutrition/repository/`: `NutritionTargetRepository.java`
- Modify: `profile/repository/ProgressMeasurementRepository.java` (two finders)
- Create in `nutrition/service/`: `NutritionTargetService.java`, `TargetInputs.java`
- Create in `nutrition/dto/`: `NutritionCalculationRequest.java`, `NutritionCalculationResponse.java`, `NutritionCalculationInputsResponse.java`
- Create in `nutrition/controller/`: `NutritionTargetController.java`
- Modify: `common/security/SecurityConfig.java`, `messages.properties`, `messages_ro.properties`
- Test: `backend/src/test/java/com/anafitlab/backend/nutrition/NutritionTargetsTest.java`; extend `SchemaConstraintsTest`

**Interfaces:**
- Consumes: `NutritionCalculator.calculate`, `CalculationInput`, `CalculationResult` (Task 2).
- Produces (used by Task 4):
  - The tables exactly as spec §3: CHECKs, partial unique `ux_nutrition_target_current ON nutrition_target(client_id) WHERE valid_to IS NULL`, `UNIQUE (client_id, valid_from)`, and an index on `nutrition_target(client_id, valid_from DESC)`.
  - `NutritionTargetRepository extends JpaRepository<NutritionTarget, UUID>`:
    - `Optional<NutritionTarget> findByClientIdAndValidToIsNull(UUID)`
    - `List<NutritionTarget> findByClientIdOrderByValidFromDesc(UUID)`
    - `Optional<NutritionTarget> findFirstByClientIdAndValidFromLessThanEqualOrderByValidFromDesc(UUID, LocalDate)`
  - `ProgressMeasurementRepository`, newest by `measuredOn` desc then `createdAt` desc:
    - `findFirstByClientIdAndWeightKgIsNotNullAndMeasuredOnLessThanEqualOrderByMeasuredOnDescCreatedAtDesc(UUID, LocalDate)`
    - `findFirstByClientIdAndBodyFatPctIsNotNullAndMeasuredOnLessThanEqualOrderByMeasuredOnDescCreatedAtDesc(UUID, LocalDate)`
  - `record TargetInputs(CalculationInput input, LocalDate weightMeasuredOn, LocalDate bodyFatMeasuredOn /*null when unused*/)`
  - `NutritionTargetService`:
    - `TargetInputs inputs(UUID clientId, LocalDate today, NutritionCalculationRequest params)` runs the 409 checks in the spec order and fills in the defaults. Body fat is loaded only for KATCH_MCARDLE / CUNNINGHAM.
    - `NutritionCalculationResponse preview(CurrentUser caller, UUID clientId, NutritionCalculationRequest params)`
  - `NutritionCalculationResponse.from(BmrFormula, TargetInputs, CalculationResult)`: static factory, reused by Task 4.

- [ ] **Step 1: Write the failing integration tests** in `NutritionTargetsTest`. Copy the `MeasurementsTest` setup: clock `2026-11-22T10:00:00Z`, fixtures, `links`, `jdbc`. Add helpers for `profile(client, birth, sex, heightCm, activity, formula)` and `measurement(client, date, weight, bodyFat)` through `jdbc`. Tests:
  - `previewReturnsInputsAndSavesNothing`: the male subject's profile (born 1996-06-01, so 30 y), weight 80 on 2026-11-20, MODERATE, a WEIGHT_LOSS ACTIVE goal, empty body → 200 with `inputs.adjustmentPct` −20, `inputs.weightMeasuredOn` "2026-11-20", `bmr` 1780.0, `kcal` 2207, `carbsG` 264, `inputs.bodyFatPct` null. Afterwards, `SELECT count(*) FROM nutrition_target` = 0.
  - `previewUsesExplicitParameters`: `{adjustmentPct: 0, proteinGPerKg: 2.0, fatGPerKg: 1.0}` is echoed in `inputs`.
  - `defaultsWithoutGoalOrWithClosedGoal`: no goal → 0; an ACHIEVED WEIGHT_LOSS goal plus a newer ACTIVE MUSCLE_GAIN goal → +10.
  - `weightAndBodyFatPickedIndependently`: 11-20 has weight 82 and no BF; 11-18 has weight 81 and BF 22; 11-23 (future) has weight 90 and BF 30. With KATCH_MCARDLE the inputs are weight 82 / 11-20 and BF 22 / 11-18.
  - `missingDataIn409Order`:
    - no profile → `PROFILE_REQUIRED`, even with no weight;
    - a profile and no weight → `WEIGHT_REQUIRED`;
    - CUNNINGHAM with weight and no BF → `BODY_FAT_REQUIRED`;
    - MIFFLIN without BF → 200.
  - `parameterRanges`: `adjustmentPct` 41, `proteinGPerKg` 0.4, `fatGPerKg` 2.1 and `proteinGPerKg` 1.85 → 400, each with its field and `OUT_OF_RANGE`.
  - `macrosExceedKcal` → 400, field `kcal`, `MACROS_EXCEED_KCAL`.
  - `previewAccess`: CLIENT → 403; PAUSED coach → 404 `CLIENT_NOT_FOUND`; ENDED → 404; another coach → 404; ADMIN → 403.
  - In `SchemaConstraintsTest`:
    - two current targets for one client → violation;
    - `valid_to < valid_from` → violation;
    - a bad `origin` → violation;
    - two targets on the same `valid_from` → violation;
    - deleting the `app_user` cascades both tables.
- [ ] **Step 2:** Run `./mvnw test -Dtest=NutritionTargetsTest,SchemaConstraintsTest`. Expected: FAIL.
- [ ] **Step 3:** Write V21 and the entity:
  - The `NutritionTarget` fields follow spec §3.1.
  - `origin` is `@Enumerated(STRING)`.
  - `setBy` is a nullable `UUID` column, not an association.
  - `createdAt` is set from the injected `Clock` by the service, not by `@CreationTimestamp`.
- [ ] **Step 4: Implement `inputs` and `preview`.**
  - Access: `requireWriteAccess`, then the caller's role must be COACH. The matcher already blocks CLIENT.
  - Age: `Period.between(birthDate, today).getYears()`.
  - Bean Validation goes on the request record (`@Min`/`@Max`, `@DecimalMin`/`@DecimalMax`, `@Digits(integer=1, fraction=1)`).
  - Security matchers:
    - `POST /clients/*/nutrition-targets` and `/clients/*/nutrition-targets/preview` → COACH;
    - `GET /clients/*/nutrition-targets` → COACH or CLIENT.
  - Add the three 409 texts and the `MACROS_EXCEED_KCAL` text (EN and RO) to `messages*.properties`.
- [ ] **Step 5:** Run the tests again. Expected: PASS.
- [ ] **Step 6:** Commit: `feat(nutrition): nutrition target schema and calculation preview`.

### Task 4: Save and list targets (with the calculation row)

**Files:**
- Create: `nutrition/repository/CalculationRows.java` (JDBC, jsonb)
- Create in `nutrition/dto/`: `NutritionTargetRequest.java`, `NutritionTargetResponse.java`
- Modify: `nutrition/service/NutritionTargetService.java`, `nutrition/controller/NutritionTargetController.java`
- Test: `NutritionTargetsTest`; the full suite including `OpenApiContractCoverageTest`

**Interfaces:**
- Consumes:
  - `TargetInputs`, `inputs(...)`, `NutritionCalculationResponse.from` (Task 3);
  - `CoachClientRepository.findCurrentByClientIdForUpdate(UUID)` (it exists);
  - `AuthorLookup.byIds(Collection<UUID>)`;
  - `JsonMapper` (`tools.jackson`).
- Produces:
  - `CalculationRows`:
    - `void insert(UUID targetId, BmrFormula f, TargetInputs in, CalculationResult r, Instant at)`;
    - `Map<UUID, NutritionCalculationResponse> byTargetIds(Collection<UUID>)`.
    - `inputs` and `macro_split` are written with `CAST(:x AS jsonb)`. The `inputs` JSON has the same field names as `NutritionCalculationInputs`, so it can be read straight into `NutritionCalculationInputsResponse`.
  - `NutritionTargetService.create(CurrentUser, UUID clientId, NutritionTargetRequest) → NutritionTargetResponse`
  - `NutritionTargetService.list(CurrentUser, UUID clientId) → List<NutritionTargetResponse>`

**Save algorithm** (one `@Transactional`; the spec §5 rules):
```
requireWriteAccess + role COACH
link = coachClients.findCurrentByClientIdForUpdate(clientId)   // row lock; must be ACTIVE and coachId == caller, else 404 CLIENT_NOT_FOUND
today = clientToday.of(clientId)
calc = request.calculation == null ? null : calculate(inputs(clientId, today, request.calculation))
origin = calc != null && all four request values compareTo calculated == 0 ? CALCULATED : MANUAL_OVERRIDE
current = targets.findByClientIdAndValidToIsNull(clientId)
if current.validFrom >= today: delete current; flush        // same-day replace; also covers today moving back after a timezone change
else: current.validTo = today - 1; flush
insert new target (validFrom today, validTo null, setBy caller, createdAt clock.instant())
if calc != null: calculationRows.insert(...)
```

- [ ] **Step 1: Write the failing tests:**
  - `saveCalculatedTarget`: POST the preview's numbers with `calculation` → 201:
    - `origin` CALCULATED, `validFrom` "2026-11-22", `validTo` null;
    - `setBy.firstName` is the coach's;
    - `calculation.bmr` 1780.0;
    - `calculation.inputs.weightMeasuredOn` "2026-11-20".
  - `editedNumbersAreManualOverride`: the same body with `kcal` 2100 → MANUAL_OVERRIDE, with `calculation.kcal` still 2207.
  - `decimalEqualIsStillCalculated`: `proteinG` sent as 144.0 → CALCULATED.
  - `handTypedTarget`: no `calculation` → MANUAL_OVERRIDE, `calculation` null, and no `calculation` row in the DB.
  - `newTargetClosesPrevious`: save on 11-22, set the clock to 11-25, save again → the list is `[11-25..null, 11-22..11-24]`.
  - `sameDaySaveReplaces`: two saves on 11-22 → the list has 1 entry (the second). The first save's calculation row is gone (count = 1).
  - `todayMovedBackReplaces`: save at `2026-11-22T11:30:00Z` with the client's timezone `Pacific/Auckland` (today = 11-23). Then set the timezone to `UTC` and save again (today = 11-22) → 201, the list has 1 entry `validFrom` 11-22. No 500.
  - `concurrentSavesLeaveOneCurrent`: `RowLockRace.runAll` with two coach POSTs on the same day → both 201 (the second replaces the first), no 500, and exactly one `nutrition_target` row, with `valid_to IS NULL`.
  - `savedTargetIgnoresLaterMeasurements`: save, add a measurement of 70 kg → GET still shows kcal 2207 and `inputs.weightKg` 80.
  - `saveValidation`:
    - `kcal` 799 / 6001 → OUT_OF_RANGE;
    - `proteinG` −1 / 1000.1 / 12.34 → OUT_OF_RANGE;
    - a missing `fatG` → REQUIRED;
    - a calculation that gives carbs < 0 → MACROS_EXCEED_KCAL;
    - hand-typed numbers that don't add up → 201.
  - `listAccess`:
    - the client GET → 200, and the client POST → 403;
    - a PAUSED coach: GET 200, POST 404;
    - ENDED → GET 404;
    - a new coach (old link ENDED, new one ACTIVE) GETs the old coach's targets with `setBy` = the old coach;
    - ADMIN → 403;
    - after the old coach's account is deleted, `setBy` is null.
- [ ] **Step 2:** Run `./mvnw test -Dtest=NutritionTargetsTest`. Expected: the new tests FAIL.
- [ ] **Step 3:** Implement `CalculationRows`, `create` and `list`, and the controller (POST → 201 with a `Location`-less body, like the other creates).
- [ ] **Step 4:** Run `./mvnw test`. Expected: all PASS, and `OpenApiContractCoverageTest` sees the three operations.
- [ ] **Step 5:** Commit: `feat(nutrition): save and list nutrition targets`.

### Task 5: Target on the meal day

**Files:**
- Create: `nutrition/dto/DayTargetResponse.java`
- Modify: `nutrition/dto/ClientMealDayResponse.java` (append the `DayTargetResponse target` component), `nutrition/service/ClientMealDayService.java` and every other constructor call of `ClientMealDayResponse` (find them with `grep -rn "new ClientMealDayResponse"`)
- Test: `ClientMealDaysTest`

**Interfaces:**
- Consumes: `NutritionTargetRepository.findFirstByClientIdAndValidFromLessThanEqualOrderByValidFromDesc` (Task 3).
- Produces: `record DayTargetResponse(int kcal, BigDecimal proteinG, BigDecimal carbsG, BigDecimal fatG)` with `static DayTargetResponse from(NutritionTarget)`. `ClientMealDayResponse.target` is null when no target starts on or before the date.

- [ ] **Step 1: Write the failing tests** in `ClientMealDaysTest`. Insert the targets with `jdbc`: A from 11-20 to 11-24 (2000 kcal) and B from 11-25 (2200).
  - `dayCarriesTargetValidOnDate`: 11-19 → `target` null; 11-20 → 2000; 11-24 → 2000; 11-25 → 2200.
  - `clientSeesTargetOnDay`: the client's own GET has the same target.
- [ ] **Step 2:** Run `./mvnw test -Dtest=ClientMealDaysTest`. Expected: FAIL.
- [ ] **Step 3:** Implement it. The day endpoint still answers 404 when the date has no plan; the target doesn't change that.
- [ ] **Step 4:** Run the whole backend suite: `./mvnw test`. Expected: all green.
- [ ] **Step 5:** Commit: `feat(nutrition): meal day carries the day's nutrition target`.

### Task 6: App repository, errors and the profile target card

**Files:**
- Create: `app/lib/features/nutrition/targets/nutrition_targets_repository.dart`
- Create: `app/lib/features/nutrition/targets/nutrition_target_card.dart`
- Modify: `app/lib/features/client_profile/client_profile_page.dart` (the card after `ProgressCard`, for both roles)
- Modify: `app/lib/core/errors/error_messages.dart`, `app/lib/core/l10n/app_en.arb`, `app/lib/core/l10n/app_ro.arb`; run `flutter gen-l10n`
- Test: `app/test/features/nutrition/nutrition_targets_repository_test.dart`, `app/test/features/nutrition/nutrition_target_card_test.dart` (tests live flat in `test/features/nutrition/`)

**Interfaces:**
- Consumes: the generated client from Task 1 (`previewNutritionTarget`, `createNutritionTarget`, `listNutritionTargets`; models `NutritionTarget`, `NutritionCalculation`, `NutritionCalculationRequest`, `NutritionTargetRequest`).
- Produces:
  - `class NutritionTargetsRepository`:
    - `Future<List<NutritionTarget>> list(String clientId)`
    - `Future<NutritionCalculation> preview(String clientId, NutritionCalculationRequest body)`
    - `Future<NutritionTarget> create(String clientId, NutritionTargetRequest body)`
    - All three wrap calls in `apiCall` like `ProgressRepository`.
  - `nutritionTargetsRepositoryProvider`
  - `nutritionTargetsProvider = FutureProvider.autoDispose.family<List<NutritionTarget>, String>`
  - `NutritionTargetCard({required String clientId, required bool isCoach, required bool canWrite})`
  - The card's actions call `showTargetCalculatorDialog(context, clientId)` and `showManualTargetDialog(context, clientId)`. Both return `Future<bool>` (true = saved). This task creates `target_calculator_dialog.dart` and `manual_target_dialog.dart` with just those two functions, returning `Future.value(false)`. Task 7 replaces their bodies.

- [ ] **Step 1: Write the failing widget tests** (copy the `progress_card_test.dart` support pattern):
  - `coachWithTargetShowsCurrentAndHistory`: 7 targets → the current one's kcal and P / C / F grams, "since 22 Nov 2026" (EN), the chip "Calculated"; 5 history rows, and "Show all" reveals 7.
  - `manualChip` → "Set manually".
  - `coachActiveHasActions`: the Calculate and Set manually buttons are present when `canWrite`; absent when PAUSED (`canWrite` false).
  - `coachEmptyState` shows the empty text and both actions.
  - `clientSeesCurrentOnly`: the client sees the current values with no history and no actions; with no target the card renders nothing (`SizedBox.shrink`).
  - `romanianDecimalComma`: 120.5 g → "120,5 g".
  - Repository test: each method hits the right path and verb with a mocked Dio (as `progress_repository_test.dart` does).
  - `error_messages` resolves `PROFILE_REQUIRED`, `WEIGHT_REQUIRED`, `BODY_FAT_REQUIRED` and `MACROS_EXCEED_KCAL` in EN and RO.
- [ ] **Step 2:** Run `cd app && flutter test test/features/nutrition/nutrition_target*`. Expected: FAIL.
- [ ] **Step 3:** Implement it.
  - Strings go in both arb files (keys prefixed `nutritionTarget…`), with error texts verbatim from spec §5.
  - Use `SectionCard` from `client_profile/section_card.dart`.
  - Grams via `nutritionNumber(context)`, kcal as a whole number.
- [ ] **Step 4:** Run `flutter test` and `flutter analyze`. Expected: all green, no new issues.
- [ ] **Step 5:** Commit: `feat(app): nutrition target card on the client profile`.

### Task 7: Calculator and manual dialogs

**Files:**
- Create: `app/lib/features/nutrition/targets/target_calculator_dialog.dart`
- Create: `app/lib/features/nutrition/targets/manual_target_dialog.dart`
- Modify: `nutrition_target_card.dart` (wire the actions; after a save, invalidate `nutritionTargetsProvider(clientId)` and every `clientMealDayProvider` for the client)
- Test: `app/test/features/nutrition/target_calculator_dialog_test.dart`, `app/test/features/nutrition/manual_target_dialog_test.dart`

**Interfaces:**
- Consumes: `NutritionTargetsRepository` (Task 6).
- Produces:
  - `Future<bool> showTargetCalculatorDialog(BuildContext context, String clientId)`: `Dialog` or `Dialog.fullscreen`, chosen exactly as `showAssignMealPlanDialog` does (`MediaQuery` width below its `_fullScreenBelow`).
  - `Future<bool> showManualTargetDialog(BuildContext context, String clientId)`

**Behaviour** (spec §7):
- **Opening:**
  - On open, the dialog calls `preview` with an empty body.
  - It fills the three parameter fields from `inputs.adjustmentPct`, `proteinGPerKg` and `fatGPerKg`.
- **The parameter fields:**
  - Each change debounces 400 ms, then previews with all three values.
  - A newer response wins: responses carry a sequence number, and stale ones are dropped.
- **The final fields:**
  - The four final fields follow every new result until the coach edits one. After that they stay, the note "Saved as set manually" shows, and "Reset to calculated" copies the latest result back.
  - Save sends the final four values plus `calculation`.
- **Errors:**
  - A 409 missing-data error replaces the result area with the localized message (via `error_messages.dart`):
    - `PROFILE_REQUIRED` / `BODY_FAT_REQUIRED` add the line "Change it in the client's profile";
    - `WEIGHT_REQUIRED` adds "Add a measurement in Progress".
  - Save stays disabled in that state.
  - A 404 or any other error on preview or save shows inside the dialog (its own `ScaffoldMessenger`, as `meal_item_sheet.dart` does). The dialog doesn't close.
- Save closes once, with `true`. Cancel returns `false`.
- **Formula display:** the localized name from `profile_labels.dart`.
- **Inputs display:** weight + date, height, age, sex, activity, and body fat + date only when it's non-null.

- [ ] **Step 1: Write the failing widget tests** with a fake repository that records calls:
  - `opensWithServerDefaults`: the fields show −20 / 1.8 / 0.8; BMR 1780.0, TDEE 2759.0, adjustment −552, final kcal 2207.
  - `debouncesPreview`: type twice within 300 ms → one extra preview call after 400 ms; it carries the latest values.
  - `staleResponseIgnored`: the first call completes after the second → the second's numbers stay.
  - `manualEditSwitchesLabel`: edit the final kcal → the note shows, the next preview doesn't overwrite kcal, and Reset restores it.
  - `saveSendsBody`: the body has the final values and the `calculation` params; the dialog pops `true`.
  - `missingWeightMessage`: preview throws `ApiError(code: 'WEIGHT_REQUIRED')` → the message and the Progress hint show, and Save is disabled.
  - `saveErrorStaysOpen`: create throws `CLIENT_NOT_FOUND` → the message shows in the dialog, which stays open.
  - `narrowIsFullscreen`: at 390 px, `Dialog.fullscreen` is used.
  - Manual dialog: `validatesRanges` (kcal 799 → error text, using the existing validators in `core/validation`), `savesWithoutCalculation` (the body's `calculation` is null), and `romanianAcceptsComma` ("120,5" → 120.5).
- [ ] **Step 2:** Run `flutter test test/features/nutrition/target_*_dialog_test.dart test/features/nutrition/manual_target_dialog_test.dart`. Expected: FAIL.
- [ ] **Step 3:** Implement it, and wire the card's buttons.
- [ ] **Step 4:** Run `flutter test` and `flutter analyze`. Expected: green.
- [ ] **Step 5:** Commit: `feat(app): nutrition target calculator and manual entry`.

### Task 8: Day summary against the target

**Files:**
- Modify: `app/lib/features/nutrition/client_plans/day_summary_card.dart` (an optional `DayTarget? target`), `meal_day_screen.dart` (pass `day.target`)
- Test: `app/test/features/nutrition/client_meal_summary_test.dart` and `app/test/features/nutrition/client_meal_day_screen_test.dart` (support: `client_meal_day_support.dart`)

**Interfaces:**
- Consumes: `ClientMealDay.target` (generated `DayTarget`, Task 1).
- Produces: `DaySummaryCard({required Nutrients totals, DayTarget? target})`.

**Behaviour:**
- **With a target:**
  - The headline reads `"{planned} / {target} kcal"`, with a thin `LinearProgressIndicator` (`Key('summary-bar-kcal')`) showing planned ÷ target, clamped to 1.
  - Each of protein, carbs and fat shows `"{planned} / {target} g"`, and its existing bar shows planned ÷ target (clamped) instead of the macro share. Fibre is unchanged, with no target.
  - A planned value over its target shows in `AppTokens.errorText`. If the target is 0 and the planned value is > 0, the bar is full and in the error colour.
- **Without a target:** exactly today's rendering.

- [ ] **Step 1: Write the failing tests:**
  - `noTargetUnchanged`: the existing expectations still hold.
  - `withTargetShowsRatios`: 1850 / 2100 kcal; protein "120 / 150 g", with the bar value 0.8.
  - `overTargetUsesErrorColour`: carbs 260 / 250 → the text colour is `AppTokens.errorText` and the bar value is 1.0.
  - `zeroTarget`: fat target 0 with planned 10 → no division error; the bar is 1.0 and in the error colour.
  - `romanianComma`: "120,5 / 150 g".
  - Screen test: the day JSON with a `target` renders the ratio text, for both the coach and the client screen.
- [ ] **Step 2:** Run `flutter test test/features/nutrition/client_meal_summary_test.dart test/features/nutrition/client_meal_day_screen_test.dart`. Expected: FAIL.
- [ ] **Step 3:** Implement it.
- [ ] **Step 4:** Run `flutter test` and `flutter analyze`. Expected: green.
- [ ] **Step 5:** Commit: `feat(app): meal day summary against the nutrition target`.

### Task 9: Finish

- [ ] **Step 1:** Run both full suites: `cd backend && ./mvnw test` and `cd app && flutter test && flutter analyze`. Record the counts.
- [ ] **Step 2:** Do a whole-branch review (`superpowers:requesting-code-review`) against the spec and this plan. Fix the Important findings in one wave, then re-review.
- [ ] **Step 3:** Hand over to the user for a browser check. Start the backend with the `local` profile and Flutter web on port 5173. Walkthrough:
  1. As a coach on a client with a profile and a weight, Calculate: change the % → the numbers update; Save.
  2. Calculate again, edit kcal, Save → "Set manually".
  3. As the client, the profile card shows the target, and Meals shows the ratios.
  4. Switch the client's formula to Katch-McArdle without body fat → the message shows.
  5. At 390 px width, the calculator is full screen.
- [ ] **Step 4:** After the user's OK, append verification notes (the counts, rulings, parked minors) to this plan. Commit: `docs: nutrition targets verification notes`.

## Verification notes (2026-11-25)

- Suites on 0086836: backend 911 tests, 0 failures; Flutter 1072 tests pass; `flutter analyze` clean.
- Final whole-branch review (opus): ready after fixes, 0 Critical, 1 Important (I1: a failed re-preview left the old result on screen with Save disabled and no visible reason). Fixed in 0086836 with M1 (unused `findByClientIdAndValidToIsNull` removed), M2 (unused `WidgetRef` parameter removed) and M3 (`createNutritionTarget` description explains the replace/trim on save). Scoped re-review: all four addressed, no regressions.
- Browser check by the user against the five-step walkthrough: OK.

### Rulings
- `setBy` is an author object (`id`, `name`, `role`), as `Measurement.recordedBy`, instead of the spec's `setByName`.
- The calculator's missing-data state shows hint text, not a link to the profile form.
- Out-of-precision decimals (1.85 g/kg, 12.34 g) answer `OUT_OF_RANGE` on their field.
- Saving deletes every target with `valid_from >= today` and closes the newest remaining one the day before (timezone move-back safe); the link row is locked first.
- History rows exclude the current target (5 shown, 6 after Show all).
- Save is disabled while a preview is pending, after a failed preview, or with invalid params.
- Preview errors show inline with Retry, no SnackBar; save errors keep the SnackBar.
- Invalidating every cached meal day after a save is acceptable.
- The meal-day kcal unit is a separate muted text ("1850 / 2100 kcal").

### Parked minors
- A macro over by less than the rounding (250.04 g) shows red as "250 / 250 g"; kcal compares rounded values.
- While a re-preview loads after an error, the old result shows briefly (Save stays disabled).
- "Saved as set manually" can show when the coach types the calculated value back; the server stores CALCULATED.
- A calculated kcal outside 800–6000 disables Save with the field's OUT_OF_RANGE message.
- The save path checks ACTIVE + coach inline on the locked row instead of calling `ClientAccessPolicy`.
- `adjustmentPct: 1.5` is coerced to 1 by Jackson (project-wide for Integer fields).
- Test gaps: carbs zero boundary, age 100+, nested `calculation.*` ranges, meal-day invalidation, the RO date on the card, a day on/before today with a target, other-client isolation.
- Docs polish: unit descriptions on calculation inputs, long yaml line, `ClientMealDay.target` not in `required`.
- Romanian strings still need a native read.
