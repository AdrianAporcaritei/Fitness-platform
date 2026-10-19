# Exercise Library (Workouts 3a) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Coaches get a Workouts → Exercises library: 100 global English exercises plus their own, with search, filters, create, edit, duplicate and soft delete.

**Architecture:** New backend feature package `com.anafitlab.backend.workout` (controller → service → repository, JDBC list query like `ClientListQuery`), two Flyway migrations (table + seed), contract-first in `docs/api/openapi.yaml`. Flutter adds `app/lib/features/coach/workouts/` (list, detail, form pages) under the existing coach `ShellRoute`, using the regenerated API client.

**Tech Stack:** Java 21, Spring Boot 4.1.1, Spring Data JPA, NamedParameterJdbcTemplate, Flyway, PostgreSQL, Testcontainers; Flutter, Riverpod, go_router, swagger_parser-generated client, flutter_test.

**Spec:** `docs/superpowers/specs/2026-10-15-exercise-library-design.md` (read it first; section numbers below refer to it).

## Global Constraints

- Branch `feature/exercise-library`; one commit per task; commit messages end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- No new dependencies (backend or Flutter).
- Muscle groups (exact, this order): `CHEST, BACK, SHOULDERS, BICEPS, TRICEPS, FOREARMS, ABS, OBLIQUES, GLUTES, QUADRICEPS, HAMSTRINGS, CALVES, ADDUCTORS, ABDUCTORS, FULL_BODY`.
- Equipment (exact, this order): `BARBELL, DUMBBELL, KETTLEBELL, MACHINE, CABLE, BODYWEIGHT, BAND, SMITH_MACHINE, EZ_BAR, OTHER`.
- Limits: name 1–120 after trim; instructions ≤ 5000; `q` ≤ 100; `size` 1–100 default 20; `page` ≥ 0.
- Error codes: `EXERCISE_NOT_FOUND` (404), `EXERCISE_READ_ONLY` (403), field code `SECONDARY_INCLUDES_PRIMARY` and `DUPLICATE_VALUES` on `secondaryMuscleGroups`; existing field codes `REQUIRED`, `TOO_LONG`, `MIN`, `MAX`. **Clarification of spec §5:** an unknown enum value (body or query) returns the existing `400 MALFORMED_REQUEST`, as `/coach/clients?status=BOGUS` already does — not `VALIDATION_FAILED`.
- Duplicate name: `<name> (copy)`; if longer than 120, cut the original so the result is exactly 120 characters ending in ` (copy)`.
- Never hand-edit `app/lib/core/api/generated/` or `app/lib/core/l10n/app_localizations*.dart`; regenerate them.
- Every UI string in both `app_en.arb` and `app_ro.arb` (`test/core/l10n/arb_parity_test.dart` enforces parity).
- Applied migrations are never edited.

## Review Focus

1. **Deep links and reloads** of `/coach/workouts/exercises/<id>`, `/…/new` and `/…/<id>/edit`: `authRedirect` only knows exact paths today and sends unknown ones to `/`. Expect the page to open (signed in as coach) or `login?from=` (signed out) → router tests in Task 5.
2. **Whitespace-only name** (`"   "`): expect `400` field `name` / `REQUIRED`, not an exercise with an empty name → backend test in Task 4.
3. **Changing the primary muscle to one already selected as secondary** in the form: expect it to drop out of the secondary selection, so saving never triggers `SECONDARY_INCLUDES_PRIMARY` → widget test in Task 7.
4. **Opening a deleted or unknown exercise** (browser Back after Delete, or a typed URL): expect a "deleted" note with no Edit/Delete/Duplicate for my deleted exercise, and a "not found" state with a link back to the list for 404 — never an error loop → widget tests in Task 6.
5. **Double-click on Save or Duplicate:** expect one exercise, not two (buttons disabled while the request runs) → widget tests in Tasks 6 and 7.

---

### Task 1: Domain model update

**Files:**
- Modify: `docs/domain-model.md` (§7 `exercise`, §8.1, §9, §10 #5, §11, status line at the top)

**Interfaces:**
- Consumes: spec §3.3.
- Produces: the documented `exercise` table that Task 2 implements.

- [ ] **Step 1: Edit `docs/domain-model.md`** (Romanian, like the rest of the document):
  - §7 `exercise`: column types from spec §3.1 (`name varchar(120)`, `primary_muscle_group varchar(30)`, `secondary_muscle_groups varchar(30)[] not null default '{}'`, `equipment varchar(30) null`, `instructions text not null default ''`, `video_url varchar(500) null` unused until the media slice, `owner_id … ON DELETE CASCADE`, `created_at`, `updated_at`, `deleted_at`); the two fixed lists; the rule "secondary must not contain primary".
  - §8.1: `exercise_translation` marked *amânat* (deferred); global exercises in English only until translations are added.
  - §9: decision #33 summarizing spec E2–E6 (seed of 100 English exercises written for the project; no `exercise_translation` yet; fixed lists; coach owns/edits/duplicates own, globals read-only; media column unused, upload + player in a later slice).
  - §10 #5: mark answered with a pointer to #33.
  - §11 step 3: split into 3a / 3b / 3c as in spec §1.
  - Status line: v0.7, last decision #33.
- [ ] **Step 2: Commit**

```bash
git add docs/domain-model.md
git commit -m "docs: domain model for the exercise library (decision #33)"
```

---

### Task 2: `exercise` table, seed and entity

**Files:**
- Create: `backend/src/main/resources/db/migration/V4__exercise.sql`
- Create: `backend/src/main/resources/db/migration/V5__seed_global_exercises.sql`
- Create: `backend/src/main/java/com/anafitlab/backend/workout/entity/{Exercise,MuscleGroup,Equipment}.java`
- Create: `backend/src/main/java/com/anafitlab/backend/workout/repository/ExerciseRepository.java`
- Modify: `backend/src/test/java/com/anafitlab/backend/support/IntegrationTestBase.java`
- Test: `backend/src/test/java/com/anafitlab/backend/SchemaConstraintsTest.java`, `backend/src/test/java/com/anafitlab/backend/RepositoriesTest.java`

**Interfaces:**
- Produces:
  - `enum MuscleGroup { CHEST, …, FULL_BODY }`, `enum Equipment { BARBELL, …, OTHER }` (Global Constraints order).
  - `Exercise` JPA entity on table `exercise`: `UUID id` (generated UUID), `String name`, `MuscleGroup primaryMuscleGroup` (`@Enumerated(STRING)`), `List<String> secondaryMuscleGroups` (`@JdbcTypeCode(SqlTypes.ARRAY)`, enum names, same mapping as `CoachProfile.specializations`; this is a deliberate simplification of spec §6 "list of `MuscleGroup`" — the service and DTOs convert to `MuscleGroup`), `Equipment equipment` (nullable), `String instructions`, `String videoUrl`, `UUID ownerId` (nullable), `Instant createdAt` (`@CreationTimestamp`), `Instant updatedAt` (`@UpdateTimestamp`), `Instant deletedAt`; getters/setters; `boolean isGlobal()` = `ownerId == null`.
  - `interface ExerciseRepository extends JpaRepository<Exercise, UUID>`.
  - Seed ids: `e0000000-0000-4000-8000-000000000NNN`, `NNN` = the spec §4 number zero-padded to 3 digits (001…100).

- [ ] **Step 1: Write the failing schema tests** in `SchemaConstraintsTest` (insert with `JdbcTemplate`, like the existing tests):

```java
@Test void rejectsUnknownPrimaryMuscleGroup()      // primary 'NECK' → DataIntegrityViolationException
@Test void rejectsUnknownSecondaryMuscleGroup()    // secondary '{NECK}' → DataIntegrityViolationException
@Test void rejectsSecondaryContainingPrimary()     // primary 'CHEST', secondary '{CHEST}' → DataIntegrityViolationException
@Test void rejectsUnknownEquipment()               // equipment 'ROWER' → DataIntegrityViolationException
@Test void deletingCoachDeletesTheirExercises()    // insert own exercise, delete coach → count by owner_id = 0, globals still 100
@Test void seedHasOneHundredGlobalExercises()      // SELECT count(*) FROM exercise WHERE owner_id IS NULL → 100
```

and in `RepositoriesTest`:

```java
@Test void exerciseRoundTripsSecondaryMuscleArray() // save with List.of("GLUTES","HAMSTRINGS"), flush, reload → containsExactly("GLUTES","HAMSTRINGS")
```

- [ ] **Step 2: Run them and see them fail**

Run: `cd backend && ./mvnw test -Dtest='SchemaConstraintsTest,RepositoriesTest'`
Expected: FAIL (relation "exercise" does not exist / classes missing).

- [ ] **Step 3: Write `V4__exercise.sql`** in the style of `V1__identity.sql`: columns as spec §3.1 (`id uuid PRIMARY KEY DEFAULT gen_random_uuid()`, timestamps `DEFAULT now()`), named constraints `ck_exercise_primary_muscle_group`, `ck_exercise_secondary_muscle_groups` (`secondary_muscle_groups <@ ARRAY[...]::varchar[]`), `ck_exercise_secondary_not_primary`, `ck_exercise_equipment`, FK `owner_id REFERENCES app_user (id) ON DELETE CASCADE`; indexes `ix_exercise_owner_active ON exercise (owner_id) WHERE deleted_at IS NULL` and `ix_exercise_name_lower ON exercise (lower(name))`.

- [ ] **Step 4: Write `V5__seed_global_exercises.sql`**: one multi-row `INSERT INTO exercise (id, name, primary_muscle_group, secondary_muscle_groups, equipment, instructions)` with the 100 rows of spec §4 exactly (names, muscles, equipment), ids per the Interfaces block, and 2–4 short English instruction lines per exercise separated by `E'\n'` (plain cues: setup, movement, one common mistake). No Flyway placeholders: the file is also run by the test base.

- [ ] **Step 5: Add the entity, enums and repository** per the Interfaces block.

- [ ] **Step 6: Keep the seed in the test database.** In `IntegrationTestBase.resetState()`, add `exercise` to the `TRUNCATE` list (it is truncated anyway by `app_user … CASCADE`), then re-run the seed: `new ResourceDatabasePopulator(new ClassPathResource("db/migration/V5__seed_global_exercises.sql")).execute(dataSource)` with an injected `DataSource`.

- [ ] **Step 7: Run the tests and see them pass**

Run: `cd backend && ./mvnw test -Dtest='SchemaConstraintsTest,RepositoriesTest,BackendApplicationTests'`
Expected: PASS (Hibernate `validate` accepts the entity).

- [ ] **Step 8: Commit**

```bash
git add backend/src/main/resources/db/migration backend/src/main/java/com/anafitlab/backend/workout backend/src/test/java/com/anafitlab/backend
git commit -m "feat(backend): exercise table with 100 global exercises"
```

---

### Task 3: Contract and read endpoints (list, detail)

**Files:**
- Modify: `docs/api/openapi.yaml` (paths `/coach/exercises`, `/coach/exercises/{id}`; schemas)
- Create: `backend/src/main/java/com/anafitlab/backend/common/util/LikePatterns.java`
- Modify: `backend/src/main/java/com/anafitlab/backend/client/repository/ClientListQuery.java` (use `LikePatterns`, delete private `escapeLike`)
- Create: `backend/src/main/java/com/anafitlab/backend/workout/controller/ExerciseController.java`
- Create: `backend/src/main/java/com/anafitlab/backend/workout/service/{ExerciseService,ExerciseListService}.java`
- Create: `backend/src/main/java/com/anafitlab/backend/workout/repository/ExerciseListQuery.java`
- Create: `backend/src/main/java/com/anafitlab/backend/workout/dto/{ExerciseResponse,ExerciseListItem,ExerciseListPage,ExerciseScope,ExerciseListScope}.java`
- Modify: `backend/src/main/resources/messages.properties`, `messages_ro.properties`
- Test: `backend/src/test/java/com/anafitlab/backend/workout/ExerciseLibraryTest.java`

**Interfaces:**
- Consumes: `Exercise`, `ExerciseRepository`, `MuscleGroup`, `Equipment` (Task 2); `CurrentUser(UUID id, Role role)`; `ApiException(HttpStatus, String code)`.
- Produces:
  - `LikePatterns.contains(String search): String` → `"%" + escaped(lowercased, stripped) + "%"` (escapes `\`, `%`, `_`).
  - DTO enums `ExerciseScope { GLOBAL, MINE }` (response field `scope`) and `ExerciseListScope { ALL, GLOBAL, MINE }` (query param `scope`, default `ALL`); same names in the contract.
  - `record ExerciseResponse(UUID id, String name, MuscleGroup primaryMuscleGroup, List<MuscleGroup> secondaryMuscleGroups, Equipment equipment, String instructions, String videoUrl, ExerciseScope scope, boolean deleted)` with `static ExerciseResponse of(Exercise e)`.
  - `record ExerciseListItem(UUID id, String name, MuscleGroup primaryMuscleGroup, List<MuscleGroup> secondaryMuscleGroups, Equipment equipment, ExerciseScope scope)`.
  - `record ExerciseListPage(List<ExerciseListItem> items, int page, int size, long totalItems, int totalPages)`.
  - `ExerciseService.get(CurrentUser coach, UUID id): ExerciseResponse` and package-private `Exercise loadReadable(CurrentUser coach, UUID id)` (global or own, deleted allowed; else `EXERCISE_NOT_FOUND`).
  - `ExerciseListService.list(CurrentUser coach, String q, MuscleGroup muscle, Equipment equipment, ExerciseListScope scope, int page, int size): ExerciseListPage`.
  - openapi `operationId`s: `listExercises`, `getExercise` (Task 4 adds `createExercise`, `updateExercise`, `deleteExercise`, `duplicateExercise`).

- [ ] **Step 1: Write the contract** in `openapi.yaml`: both paths with parameters and responses (`200`, `400`, `401`, `403`, `404` as the existing coach endpoints document them), schemas `MuscleGroup`, `Equipment`, `ExerciseScope`, `ExerciseListScope`, `Exercise`, `ExerciseListItem`, `ExerciseListPage` per spec §5 (all non-nullable fields in `required`; `equipment` and `videoUrl` nullable).

- [ ] **Step 2: Write the failing tests** in `ExerciseLibraryTest extends IntegrationTestBase` (helpers like `CoachClientListTest`: `coach(email)`, `list(actor, params...)`, `get(actor, id)`; own exercises inserted through `ExerciseRepository`):

```java
@Test void requiresAuthentication()                 // GET /api/v1/coach/exercises → 401
@Test void clientAndAdminCannotList()               // 403, $.code FORBIDDEN
@Test void pendingCoachCanList()                    // UserStatus.PENDING coach → 200
@Test void listsGlobalAndOwnOrderedByName()         // $.totalItems 101 with one own; first page 20 items; names ascending case-insensitively
@Test void neverListsOtherCoachesOrDeleted()        // other coach's and my deleted exercise absent from scope=ALL and scope=MINE
@Test void scopeFilters()                           // GLOBAL → 100 items total, all scope GLOBAL; MINE → only mine
@Test void searchIsCaseInsensitiveSubstring()       // q=SQUAT → contains "Barbell Back Squat", "Goblet Squat", no "Leg Press"
@Test void searchTreatsWildcardsLiterally()         // own "100% Effort"; q=% → only that; q=_ → 0 items
@Test void muscleMatchesPrimaryOrSecondary()        // muscle=GLUTES includes "Barbell Hip Thrust" (primary) and "Barbell Back Squat" (secondary)
@Test void equipmentFilter()                        // equipment=KETTLEBELL → exactly "Kettlebell Swing", "Kettlebell Clean and Press"
@Test void paginates()                              // size=30&page=3 → 10 items, totalPages 4
@Test void rejectsBadParameters()                   // size=0 → 400 VALIDATION_FAILED; q of 101 chars → TOO_LONG; muscle=NECK → 400 MALFORMED_REQUEST
@Test void detailOfGlobalAndOwn()                   // global id e0000000-…-000000000001 → name "Barbell Bench Press", scope GLOBAL, videoUrl null, deleted false
@Test void detailOfMyDeletedExercise()              // deleted true
@Test void detailOfOtherCoachesOrUnknownIs404()     // $.code EXERCISE_NOT_FOUND
```

- [ ] **Step 3: Run them and see them fail**

Run: `cd backend && ./mvnw test -Dtest=ExerciseLibraryTest`
Expected: FAIL (404 NOT_FOUND / missing classes).

- [ ] **Step 4: Extract `LikePatterns`** and switch `ClientListQuery` to it (behaviour unchanged).

- [ ] **Step 5: Implement `ExerciseListQuery.find(UUID coachId, String search, MuscleGroup muscle, Equipment equipment, ExerciseListScope scope, int page, int size): Result(List<Row> rows, long total)`**: SQL from spec §6 "List query"; `muscle` matched with `(primary_muscle_group = :m OR :m = ANY(secondary_muscle_groups))`; `ORDER BY lower(name), id LIMIT :limit OFFSET :offset`; separate `count(*)`.

- [ ] **Step 6: Implement `ExerciseListService`, `ExerciseService.get`, `ExerciseController`** (`@GetMapping("/coach/exercises")` with the same `@Size/@Min/@Max` parameter validation as `CoachClientController.list`; `@GetMapping("/coach/exercises/{id}")`). Add `error.EXERCISE_NOT_FOUND` / `error.EXERCISE_READ_ONLY` to both message files (en: "Exercise not found." / "Global exercises cannot be changed. Duplicate it to edit your own copy."; ro: "Exercițiul nu a fost găsit." / "Exercițiile globale nu pot fi modificate. Duplică-l pentru a edita propria copie.").

- [ ] **Step 7: Run the tests and see them pass**

Run: `cd backend && ./mvnw test -Dtest='ExerciseLibraryTest,CoachClientListTest,OpenApiContractCoverageTest'`
Expected: PASS.

- [ ] **Step 8: Commit**

```bash
git add docs/api/openapi.yaml backend/src
git commit -m "feat(backend): list and view exercises in the coach library"
```

---

### Task 4: Write endpoints (create, update, delete, duplicate)

**Files:**
- Modify: `docs/api/openapi.yaml` (`POST /coach/exercises`, `PUT`/`DELETE /coach/exercises/{id}`, `POST /coach/exercises/{id}/duplicate`, schema `ExerciseRequest`)
- Create: `backend/src/main/java/com/anafitlab/backend/workout/dto/ExerciseRequest.java`
- Create: `backend/src/main/java/com/anafitlab/backend/common/validation/{ValidSecondaryMuscles,SecondaryMusclesValidator}.java`
- Create: `backend/src/main/java/com/anafitlab/backend/workout/util/DuplicateNames.java`
- Modify: `ExerciseService.java`, `ExerciseController.java`
- Test: `ExerciseLibraryTest.java`, `backend/src/test/java/com/anafitlab/backend/workout/DuplicateNamesTest.java`, `backend/src/test/java/com/anafitlab/backend/common/validation/ValidatorsTest.java`

**Interfaces:**
- Consumes: Task 3 `ExerciseService.loadReadable`, `ExerciseResponse.of`.
- Produces:
  - `record ExerciseRequest(String name, MuscleGroup primaryMuscleGroup, List<MuscleGroup> secondaryMuscleGroups, Equipment equipment, String instructions)`; compact constructor strips `name`, defaults `secondaryMuscleGroups` to `List.of()` and `instructions` to `""` when null; `@NotBlank(message="REQUIRED") @Size(max=120, message="TOO_LONG") name`, `@NotNull(message="REQUIRED") primaryMuscleGroup`, `@Size(max=5000, message="TOO_LONG") instructions`; class-level `@ValidSecondaryMuscles`.
  - `SecondaryMusclesValidator`: duplicates → `DUPLICATE_VALUES`, contains primary → `SECONDARY_INCLUDES_PRIMARY`, both reported on property node `secondaryMuscleGroups` (so they appear as field errors, not global ones).
  - `DuplicateNames.copyOf(String name): String` (rule in Global Constraints).
  - `ExerciseService.create(CurrentUser, ExerciseRequest)`, `update(CurrentUser, UUID, ExerciseRequest)`, `delete(CurrentUser, UUID)`, `duplicate(CurrentUser, UUID)`, all returning `ExerciseResponse` except `delete` (void). Private `loadWritable` = `loadReadable` + global → `403 EXERCISE_READ_ONLY` + deleted → `404 EXERCISE_NOT_FOUND`. Soft delete sets `deletedAt = clock.instant()` (inject `Clock`).

- [ ] **Step 1: Write the contract** for the four operations (`createExercise` 201, `updateExercise` 200, `deleteExercise` 204, `duplicateExercise` 201; errors 400/401/403/404) and `ExerciseRequest` per spec §5.

- [ ] **Step 2: Write the failing unit tests**

```java
// DuplicateNamesTest
@Test void appendsCopySuffix()            // copyOf("Squat") → "Squat (copy)"
@Test void trimsLongNamesTo120()          // copyOf("a".repeat(120)) → "a".repeat(113) + " (copy)", length 120
@Test void keepsNamesThatFitExactly()     // copyOf("a".repeat(113)) → length 120, unchanged prefix
// ValidatorsTest
@Test void secondaryMusclesRejectsPrimaryAndDuplicates()   // codes SECONDARY_INCLUDES_PRIMARY, DUPLICATE_VALUES on secondaryMuscleGroups; empty list valid
```

- [ ] **Step 3: Write the failing integration tests** in `ExerciseLibraryTest`:

```java
@Test void createsOwnExercise()                    // 201; scope MINE; then appears in list scope=MINE
@Test void createTrimsNameAndDefaults()            // name "  Sled Drag  " → "Sled Drag"; omitted secondary → []; omitted instructions → ""
@Test void createRejectsInvalidInput()             // blank/"   " name → name REQUIRED; 121 chars → TOO_LONG; missing primary → REQUIRED;
                                                   // 5001-char instructions → TOO_LONG; secondary [CHEST] with primary CHEST → SECONDARY_INCLUDES_PRIMARY;
                                                   // secondary [GLUTES,GLUTES] → DUPLICATE_VALUES; primary "NECK" → 400 MALFORMED_REQUEST
@Test void updatesOwnExercise()                    // 200, all fields replaced
@Test void cannotChangeGlobal()                    // PUT and DELETE on a seed id → 403 EXERCISE_READ_ONLY; row unchanged
@Test void cannotTouchOtherCoachesExercise()       // PUT, DELETE, duplicate → 404 EXERCISE_NOT_FOUND
@Test void deleteIsSoft()                          // 204; gone from list; GET → deleted true; second DELETE, PUT, duplicate → 404
@Test void duplicatesGlobal()                      // 201; name "Barbell Bench Press (copy)", scope MINE, same muscles/equipment/instructions, new id
@Test void duplicatesOwnWithLongName()             // own name of 118 chars → copy name length 120 ending " (copy)"
@Test void clientCannotWrite()                     // CLIENT POST → 403 FORBIDDEN
```

- [ ] **Step 4: Run them and see them fail**

Run: `cd backend && ./mvnw test -Dtest='ExerciseLibraryTest,DuplicateNamesTest,ValidatorsTest'`
Expected: FAIL.

- [ ] **Step 5: Implement** `ExerciseRequest`, the validator, `DuplicateNames`, the four service methods (`@Transactional`) and controller mappings (`@ResponseStatus(CREATED)` on create/duplicate, `NO_CONTENT` on delete).

- [ ] **Step 6: Run the whole backend suite**

Run: `cd backend && ./mvnw test`
Expected: BUILD SUCCESS.

- [ ] **Step 7: Commit**

```bash
git add docs/api/openapi.yaml backend/src
git commit -m "feat(backend): create, edit, duplicate and delete own exercises"
```

---

### Task 5: Flutter data layer, labels and Workouts routing

**Files:**
- Regenerate: `app/lib/core/api/generated/**` (`cd app && dart run swagger_parser && dart run build_runner build -d`)
- Modify: `app/lib/core/l10n/app_en.arb`, `app_ro.arb` (then `flutter gen-l10n` as the project does)
- Modify: `app/lib/core/errors/error_messages.dart`
- Create: `app/lib/features/coach/workouts/exercises/{exercise_list_query,exercises_repository,exercise_labels}.dart`
- Create: `app/lib/features/coach/workouts/workouts_tabs.dart`
- Modify: `app/lib/core/routing/router.dart`, `app/lib/features/coach/shell/coach_shell.dart`
- Test: `app/test/features/coach/exercises/exercise_list_query_test.dart`, `app/test/core/routing/router_test.dart`, `app/test/features/coach/coach_shell_test.dart`

**Interfaces:**
- Consumes: generated `MuscleGroup`, `Equipment`, `ExerciseScope`, `ExerciseListScope`, `Exercise`, `ExerciseListItem`, `ExerciseListPage`, `ExerciseRequest`, and `ApiClient.openapi.{listExercises,getExercise,createExercise,updateExercise,deleteExercise,duplicateExercise}`.
- Produces:
  - `Routes.coachWorkouts = '/coach/workouts'`, `Routes.coachExercises = '/coach/workouts/exercises'`, `Routes.coachExerciseNew = '/coach/workouts/exercises/new'`, `static String coachExercise(String id)`, `static String coachExerciseEdit(String id)`.
  - `class ExerciseListQuery { String search; MuscleGroup? muscle; Equipment? equipment; ExerciseListScope scope (default all); int page; static const pageSize = 20; factory fromUri(Uri); Map<String,String> toQueryParameters(); withSearch/withMuscle/withEquipment/withScope (reset page to 0); withPage; bool get hasFilters; == / hashCode }` — URL values are the generated enums' `.name` (as `ClientListQuery`), page one-based in the URL.
  - `class ExercisesRepository { list(ExerciseListQuery); get(String id); create(ExerciseRequest); update(String id, ExerciseRequest); delete(String id); duplicate(String id) }` throwing `ApiError` via `apiCall`; `exercisesRepositoryProvider`; `exerciseListProvider` (autoDispose family by query, `retry: (_, _) => null`); `exerciseProvider` (autoDispose family by id, no retry).
  - `String muscleGroupLabel(AppLocalizations l, MuscleGroup m)`, `String equipmentLabel(AppLocalizations l, Equipment e)`; `$unknown` → `l.exerciseValueUnknown`.
  - `WorkoutsTabs({required String location})` widget: tab bar with one tab "Exercises" (selected when `location` starts with `Routes.coachExercises`).

- [ ] **Step 1: Regenerate the API client** and check `git status` shows only `app/lib/core/api/generated/` changes.

- [ ] **Step 2: Add the `.arb` keys** (en + ro): `muscle_CHEST` … `muscle_FULL_BODY` (15), `equipment_BARBELL` … `equipment_OTHER` (10), `exerciseValueUnknown`, `workoutsTabExercises`, and every string Tasks 6–7 use: `exercisesSearchHint`, `exercisesFilterMuscle`, `exercisesFilterEquipment`, `exercisesFilterAny`, `exercisesScopeAll`, `exercisesScopeGlobal`, `exercisesScopeMine`, `exercisesNew`, `exercisesEmpty`, `exercisesEmptyFiltered`, `exercisesClearFilters`, `exerciseMineBadge`, `exerciseDuplicate`, `exerciseEdit`, `exerciseDelete`, `exerciseDeleteConfirmTitle`, `exerciseDeleteConfirmBody`, `exerciseDeleted` (snackbar), `exerciseDeletedNote`, `exerciseNotFound`, `exerciseBackToList`, `exerciseNoMedia`, `exerciseNoInstructions`, `exerciseFormNewTitle`, `exerciseFormEditTitle`, `exerciseFieldName`, `exerciseFieldPrimary`, `exerciseFieldSecondary`, `exerciseFieldEquipment`, `exerciseEquipmentNone`, `exerciseFieldInstructions`, `exerciseSave`, `error_EXERCISE_NOT_FOUND`, `error_EXERCISE_READ_ONLY`, `error_SECONDARY_INCLUDES_PRIMARY`, `error_DUPLICATE_VALUES`. Romanian muscle labels: Piept, Spate, Umeri, Biceps, Triceps, Antebrațe, Abdomen, Oblici, Fesieri, Cvadricepși, Ischiogambieri, Gambe, Adductori, Abductori, Tot corpul; equipment: Halteră, Gantere, Kettlebell, Aparat, Scripete, Greutatea corpului, Bandă elastică, Aparat Smith, Bară EZ, Altele. Map the four error codes in `fieldErrorMessage`.

- [ ] **Step 3: Write the failing tests**

```dart
// exercise_list_query_test.dart
test('round-trips every filter through the URL')      // fromUri(Uri.parse('/x?q=squat&muscle=glutes&equipment=barbell&scope=mine&page=3')) → page 2, toQueryParameters() equals the input
test('defaults are left out of the URL')               // const ExerciseListQuery().toQueryParameters() isEmpty
test('unknown values fall back to defaults')           // muscle=neck&page=0 → muscle null, page 0
test('changing a filter resets the page')              // withMuscle(...) on page 4 → page 0
// router_test.dart
test('coach can open exercise routes directly')        // authRedirect(coach, '/coach/workouts/exercises/abc') and '/abc/edit' and '/new' → null
test('/coach/workouts goes to the exercises tab')      // → Routes.coachExercises
test('signed-out deep link to an exercise asks for login') // → loginFrom('/coach/workouts/exercises/abc')
test('clients are kept out of exercise routes')        // client → Routes.home
// coach_shell_test.dart
testWidgets('Workouts opens the exercise library')     // tap navWorkouts → exercises page shown; item selected
```

- [ ] **Step 4: Run them and see them fail**

Run: `cd app && flutter test test/features/coach/exercises/exercise_list_query_test.dart test/core/routing/router_test.dart test/features/coach/coach_shell_test.dart`
Expected: FAIL.

- [ ] **Step 5: Implement** the query, repository, labels and tabs per the Interfaces block. In `router.dart`: add the new paths to `_signedInOnly`/`_known` logic with a `RegExp(r'^/coach/workouts/exercises(/new|/[^/]+(/edit)?)?$')` (like `_joinPath`), redirect `/coach/workouts` → `Routes.coachExercises`, and register the four `GoRoute`s inside the coach `ShellRoute` (the list builder reads `ExerciseListQuery.fromUri`; `new` is declared before `:id`). For this task the routes may point at minimal placeholder pages, which Tasks 6–7 replace. In `coach_shell.dart`, give the Workouts `_NavItem` `selected: location.startsWith(Routes.coachWorkouts)` and `onTap: () => go(Routes.coachExercises)`.

- [ ] **Step 6: Run the tests and see them pass**

Run: `cd app && flutter test`
Expected: All tests passed (including `arb_parity_test.dart`).

- [ ] **Step 7: Commit** (regenerated client as its own commit first, as in earlier slices)

```bash
git add app/lib/core/api/generated && git commit -m "chore(app): regenerate API client for the exercise library"
git add app && git commit -m "feat(app): exercise library data layer, labels and Workouts routes"
```

---

### Task 6: Exercise list and detail pages

**Files:**
- Create: `app/lib/features/coach/workouts/exercises/{exercises_page,exercise_detail_page}.dart`
- Modify: `app/lib/core/routing/router.dart` (replace placeholders)
- Modify: `app/test/support/fixtures.dart` (add `exerciseJson(...)`, `exerciseItemJson(...)`, `exercisePageJson(...)`)
- Test: `app/test/features/coach/exercises/exercises_page_test.dart`, `exercise_detail_page_test.dart`

**Interfaces:**
- Consumes: Task 5 (`ExerciseListQuery`, `exerciseListProvider`, `exerciseProvider`, `ExercisesRepository`, labels, `WorkoutsTabs`, `Routes`); existing `confirm_dialog.dart`, `pumpCoach` (add an `exercises` handler parameter answering `GET /coach/exercises`).
- Produces: `ExercisesPage({required ExerciseListQuery query})`, `ExerciseDetailPage({required String id})`.

- [ ] **Step 1: Write the failing widget tests**

```dart
// exercises_page_test.dart
testWidgets('shows rows with muscle, equipment and Mine badge')
testWidgets('search is debounced and goes into the URL')     // type "squat" → after delay last GET has q=squat
testWidgets('muscle, equipment and scope filters reach the API') // query params muscle=GLUTES, equipment=BARBELL, scope=MINE
testWidgets('empty library and empty filtered result')       // exercisesEmpty vs exercisesEmptyFiltered + clear filters
testWidgets('error shows Retry, which reloads')
testWidgets('pagination moves to the next page')
testWidgets('fits a phone-width screen')                     // size 390x844, no overflow exceptions
// exercise_detail_page_test.dart
testWidgets('global exercise shows Duplicate only')          // no Edit/Delete; chips for primary, secondary, equipment; media placeholder
testWidgets('my exercise shows Edit and Delete')
testWidgets('Delete asks, deletes, returns to the list with a snackbar') // DELETE sent once; location Routes.coachExercises
testWidgets('Duplicate opens the copy once, even on double tap') // two taps → one POST …/duplicate; location coachExercise(newId)
testWidgets('my deleted exercise shows the deleted note and no actions')
testWidgets('unknown exercise shows not found with a link to the list') // GET → 404 EXERCISE_NOT_FOUND
```

- [ ] **Step 2: Run them and see them fail**

Run: `cd app && flutter test test/features/coach/exercises`
Expected: FAIL.

- [ ] **Step 3: Implement `ExercisesPage`** following `clients_page.dart` (same debounce, URL updates via `context.go`, error/empty/loading states, pagination), with `WorkoutsTabs` on top and "New exercise" → `Routes.coachExerciseNew`. Rows link to `Routes.coachExercise(id)`.

- [ ] **Step 4: Implement `ExerciseDetailPage`** per spec §7 (title, chips, 16:9 placeholder panel with `Icons.fitness_center` and `exerciseNoMedia`, instructions with line breaks or `exerciseNoInstructions`). Actions as in the tests; buttons disabled while a request runs; after delete/duplicate `ref.invalidate(exerciseListProvider)`; error codes shown through `errorMessage`.

- [ ] **Step 5: Run the tests and see them pass**

Run: `cd app && flutter test`
Expected: All tests passed.

- [ ] **Step 6: Commit**

```bash
git add app && git commit -m "feat(app): exercise library list and detail pages"
```

---

### Task 7: Create and edit form

**Files:**
- Create: `app/lib/features/coach/workouts/exercises/exercise_form_page.dart`
- Modify: `app/lib/core/routing/router.dart` (replace placeholders for `new` and `:id/edit`)
- Test: `app/test/features/coach/exercises/exercise_form_page_test.dart`

**Interfaces:**
- Consumes: Task 5 repository, providers, labels; Task 6 routes to detail.
- Produces: `ExerciseFormPage({String? id})` — `id == null` creates, otherwise loads `exerciseProvider(id)` and edits.

- [ ] **Step 1: Write the failing widget tests**

```dart
testWidgets('creates an exercise and opens it')        // fill name, primary, secondary chips, equipment, instructions → POST body matches; location coachExercise(newId)
testWidgets('name is required locally')                // empty and "   " → exerciseFieldName shows error_REQUIRED; no request sent
testWidgets('primary is hidden from secondary and dropped from it') // select GLUTES as secondary, then primary GLUTES → chip gone, POST secondary lacks GLUTES
testWidgets('equipment None sends null')
testWidgets('server field errors appear on the fields') // 400 errors [{field: secondaryMuscleGroups, code: SECONDARY_INCLUDES_PRIMARY}] → message under secondary
testWidgets('edit loads the exercise and sends PUT')   // fields prefilled; PUT body; location coachExercise(id); detail provider invalidated
testWidgets('double tap on Save sends one request')
testWidgets('editing a global or deleted exercise shows not found') // GET returns scope GLOBAL or deleted true → exerciseNotFound state, no form
```

- [ ] **Step 2: Run them and see them fail**

Run: `cd app && flutter test test/features/coach/exercises/exercise_form_page_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `ExerciseFormPage`** per spec §7: name (trimmed, 1–120 locally), primary dropdown (required), secondary `FilterChip`s excluding the selected primary (changing primary removes it from the selection), equipment dropdown with `exerciseEquipmentNone`, multi-line instructions (max 5000). Save disabled while submitting; server `errors[]` mapped per field with `fieldErrorMessage`; on success invalidate `exerciseListProvider` and `exerciseProvider(id)`, then `context.go(Routes.coachExercise(id))`.

- [ ] **Step 4: Run all Flutter tests**

Run: `cd app && flutter test`
Expected: All tests passed.

- [ ] **Step 5: Commit**

```bash
git add app && git commit -m "feat(app): create and edit exercises"
```

---

### Task 8: End-to-end check and handover notes

**Files:**
- Modify: `docs/superpowers/plans/2026-10-15-exercise-library.md` (this file: a short "Verification" section at the end)

- [ ] **Step 1: Full test suites**

Run: `cd backend && ./mvnw test` and `cd app && flutter test`
Expected: both green.

- [ ] **Step 2: Run the app** (`docker compose up -d`; backend with `-Dspring-boot.run.profiles=local`; `cd app && flutter run -d web-server --web-port 5173`) and check, as a coach: Workouts → Exercises lists 100 globals; search "squat"; filter muscle Glutes, equipment Barbell, scope Mine; create, edit, duplicate a global, delete own; Back after delete shows the deleted note; reload on a detail URL keeps the page; switch language to RO (labels Romanian, names English); 390 px width.

- [ ] **Step 3: Record the results** in a "Verification" section here, ask the user for the browser check, and commit after approval:

```bash
git add docs/superpowers/plans/2026-10-15-exercise-library.md
git commit -m "docs: exercise library verification notes"
```

---

## Verification

- `cd backend && ./mvnw test`: 262 tests, 0 failures (2026-10-15).
- `cd app && flutter analyze`: no issues. `flutter test`: 276 tests passed.
- Local run: Flyway applied V4 and V5 to the local database ("now at version v5"), and `exercise` holds 100 global rows. The backend answers on :8080 and Flutter web on :5173.
- Browser check (coach, by the user, 2026-10-19): passed. Covered Workouts → Exercises shows 100 globals; search "squat"; filters Glutes / Barbell / Mine; create, edit, duplicate a global, delete own; Back after delete shows the deleted note; reload on a detail URL keeps the page; RO labels with English names; 390 px width.
