# Workouts 3b-1 – Workout Builder Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A coach builds a library of reusable workouts (exercises from the exercise library, one row per set, rest, notes, supersets) in a full-page editor, and can list, search, edit, duplicate and delete them.

**Architecture:** Three new tables (`workout`, `workout_exercise`, `workout_set`) in one Flyway migration; new classes in the existing backend package `workout` behind `/coach/workouts`, with one whole-workout save (delete-and-reinsert of the contents in one transaction). Flutter: a `library/` folder next to `exercises/` under `features/coach/workouts/`, an immutable `WorkoutDraft` holding the editor state, the existing exercise list provider reused for the picker.

**Tech Stack:** Java 21, Spring Boot 4.1.1, Spring Data JPA, Flyway, PostgreSQL, JUnit 5 + Testcontainers; Flutter, Riverpod, go_router, swagger_parser/retrofit client.

**Spec:** `docs/superpowers/specs/2026-10-20-workout-builder-design.md` (+ `docs/domain-model.md` v0.10, decision #35)

**Branch:** `feature/workout-builder` in the main checkout `/home/KravTechP/fitness-platform` (spec already committed as `c0d3113`). Every command runs from the repo root unless it starts with `cd`.

## Global Constraints

- Contract first: every endpoint goes into `docs/api/openapi.yaml` before it is implemented; `OpenApiContractCoverageTest` fails if code and contract differ.
- Schema only through `backend/src/main/resources/db/migration/V7__workout.sql`; enums as `varchar` + CHECK; `ddl-auto=validate`; constraint names `ck_…`, `uq_…`, `ix_…`, `fk_…` as in `V4__exercise.sql`.
- Controllers use DTO records only; rules live in services. Current coach from `CurrentUser`, never from the request.
- Check order: single-field Bean Validation (`@Valid`, automatic) → `404 WORKOUT_NOT_FOUND` → cross-field rules (`FieldValidationException`). A bad field on a missing workout is 400.
- Errors: `ApiException(status, CODE)`; new codes get `error.<CODE>` in `messages.properties` and `messages_ro.properties`. Field errors use the full path Spring produces (`exercises[2].sets[0].reps`).
- Limits (spec §3–4): name 1–120 after trim; description ≤ 2000 after trim, blank → null; coach notes ≤ 1000 after trim, blank → null; 1–30 exercises; 1–20 sets per exercise; reps 1–100 (required); weight 0–1000 kg, rounded to 2 decimals; RPE 1–10 in steps of 0.5; rest 0–600 s; list `q` ≤ 100.
- Never hand-edit `app/lib/core/api/generated/` or `app/lib/core/l10n/app_localizations*.dart`; regenerate (`cd app && dart run swagger_parser && dart run build_runner build -d`; `flutter gen-l10n`). The regenerated client is its own commit.
- All UI text in `app_en.arb` and `app_ro.arb` (same keys); exercise names shown as stored.
- No new dependencies. The browser "leave page" warning uses `dart:js_interop` (SDK) behind a conditional import, not `package:web`.
- Commit after each task; messages end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Review Focus

1. A coach saves an existing workout that still contains an exercise they have since deleted → 200 and the exercise stays, marked `deleted: true`; adding that same exercise to a *different* workout → `EXERCISE_NOT_AVAILABLE` (Task 4 tests `deletedExerciseKeptOnResave`, `deletedExerciseRejectedInOtherWorkout`).
2. The same exercise twice in one workout (e.g. squat as warm-up block and again at the end) is allowed and keeps both positions (Task 4 test `sameExerciseTwiceIsAllowed`; the allowed-id check works on the set of ids).
3. RPE typed with a comma in the Romanian UI ("7,5") and weight "62,5" are accepted and sent as 7.5 / 62.5; "7,3" shows the RPE step error on that cell (Task 9 test `comma decimals in set cells`).
4. Double-click on Save sends one request (Save disabled while saving; Task 9 test `save is disabled while saving`).
5. After a successful save of a new workout the URL changes to `/coach/workouts/library/<id>` **without** the "Discard changes?" prompt (Task 10 test `saving a new workout does not ask to discard`).

---

### Task 1: Contract and regenerated client

**Files:**
- Modify: `docs/api/openapi.yaml` (tag `workouts`; paths `/coach/workouts`, `/coach/workouts/{id}`, `/coach/workouts/{id}/duplicate`; schemas `SetType`, `WorkoutRequest`, `WorkoutExerciseRequest`, `WorkoutSetRequest`, `Workout`, `WorkoutExercise`, `WorkoutSet`, `WorkoutListItem`, `WorkoutListPage`)
- Regenerate: `app/lib/core/api/generated/`

**Interfaces:**
- Produces: operationIds `listWorkouts(q, page, size)`, `getWorkout(id)`, `createWorkout(body)`, `updateWorkout(id, body)`, `deleteWorkout(id)`, `duplicateWorkout(id)`. Schemas exactly as spec §4 (nullable: `description`, `supersetGroup`, `restSeconds`, `coachNotes`, `weightKg`, `rpe`, `equipment`; all others `required`). `WorkoutExercise.scope` reuses `ExerciseScope`, `primaryMuscleGroup` reuses `MuscleGroup`, `equipment` reuses `Equipment`. Responses as `/coach/exercises` documents them (200/201/204, 400, 401, 403, 404 `WORKOUT_NOT_FOUND`). Number formats: `weightKg`, `rpe` as `number`; ints as `integer/int32`.

- [ ] **Step 1: Write the contract** (paths, parameters, schemas, responses).
- [ ] **Step 2: Regenerate** `cd app && dart run swagger_parser && dart run build_runner build -d`; check `git status` shows only `docs/api/openapi.yaml` and `app/lib/core/api/generated/` changes, and `cd app && flutter analyze` is clean.
- [ ] **Step 3: Commit** the contract (`docs(api): workout library endpoints`), then the generated client separately (`chore(app): regenerate API client for workouts`).

`OpenApiContractCoverageTest` will fail until Tasks 4–5 add the controller; run it there, not here.

### Task 2: Schema, entities, repository

**Files:**
- Create: `backend/src/main/resources/db/migration/V7__workout.sql`
- Create: `backend/src/main/java/com/anafitlab/backend/workout/entity/{Workout,WorkoutExercise,WorkoutSet,SetType}.java`
- Create: `backend/src/main/java/com/anafitlab/backend/workout/repository/WorkoutRepository.java`
- Modify: `backend/src/test/java/com/anafitlab/backend/support/IntegrationTestBase.java` (TRUNCATE adds `workout, workout_exercise, workout_set`)
- Test: `backend/src/test/java/com/anafitlab/backend/SchemaConstraintsTest.java`, `RepositoriesTest.java`

**Interfaces:**
- Produces: tables exactly as spec §3.1 (`ix_workout_coach`, `ix_workout_exercise_exercise`, `uq_workout_exercise_position`, `uq_workout_set_number`, `ck_workout_set_type`, `ck_workout_set_reps`, `ck_workout_set_weight`, `ck_workout_set_rpe` = `planned_rpe BETWEEN 1 AND 10 AND planned_rpe * 2 = trunc(planned_rpe * 2)`, `ck_workout_exercise_rest`, `ck_workout_exercise_position`, `ck_workout_exercise_superset`, `ck_workout_set_number`). `workout_exercise.exercise_id` FK without `ON DELETE` (NO ACTION).
- Entities (mapping as `Exercise`: plain UUID columns, `@CreationTimestamp`/`@UpdateTimestamp`):
  - `Workout`: `id`, `UUID coachId`, `name`, `description`, `createdAt`, `updatedAt`, `@OneToMany(mappedBy = "workout", cascade = ALL, orphanRemoval = true) @OrderBy("position") List<WorkoutExercise> exercises`.
  - `WorkoutExercise`: `id`, `@ManyToOne(fetch = LAZY) Workout workout`, `UUID exerciseId`, `int position`, `Integer supersetGroup`, `Integer restSeconds`, `String coachNotes`, `@OneToMany(mappedBy = "workoutExercise", cascade = ALL, orphanRemoval = true) @OrderBy("setNumber") List<WorkoutSet> sets`.
  - `WorkoutSet`: `id`, `@ManyToOne(fetch = LAZY) WorkoutExercise workoutExercise`, `int setNumber`, `@Enumerated(STRING) SetType setType`, `int plannedReps`, `BigDecimal plannedWeightKg`, `BigDecimal plannedRpe`.
  - `SetType { WARMUP, WORKING, DROP, FAILURE }`.
- `WorkoutRepository extends JpaRepository<Workout, UUID>` with `Optional<Workout> findByIdAndCoachId(UUID id, UUID coachId)`.

- [ ] **Step 1: Write failing tests.** `SchemaConstraintsTest` (JDBC inserts; a helper inserting a workout for a coach and one `workout_exercise` on the seeded bench press `e0000000-0000-4000-8000-000000000001`):
  `rejectsUnknownSetType`, `rejectsRepsOutOfRange` (0 and 101), `rejectsRpeOffStep` (7.3; 7.5 accepted), `rejectsDuplicatePosition`, `rejectsDuplicateSetNumber`, `deletingWorkoutDeletesExercisesAndSets`, `deletingCoachWithWorkoutsUsingOwnExercisesSucceeds` (coach owns an exercise used by their workout; `DELETE FROM app_user` succeeds and leaves 0 workouts and 0 own exercises), `globalExerciseInUseCannotBeDeleted` (`DELETE FROM exercise WHERE id = bench press` → `DataIntegrityViolationException`).
  `RepositoriesTest`: `workoutRoundTripsOrderedExercisesAndSets` (save with two exercises in positions 2,1 and sets 2,1; reload in a transaction → ordered by position and set number; `plannedRpe` 7.5 comes back equal).
- [ ] **Step 2: Run** `cd backend && ./mvnw test -Dtest='SchemaConstraintsTest,RepositoriesTest'` → FAIL (tables missing).
- [ ] **Step 3: Write** the migration, entities, enum, repository; extend the TRUNCATE list.
- [ ] **Step 4: Run** the same command → PASS.
- [ ] **Step 5: Commit** `feat(backend): workout, workout_exercise and workout_set tables`.

### Task 3: Content rules (supersets, limits, allowed exercises)

**Files:**
- Create: `backend/src/main/java/com/anafitlab/backend/workout/dto/{WorkoutRequest,WorkoutExerciseRequest,WorkoutSetRequest}.java`
- Create: `backend/src/main/java/com/anafitlab/backend/workout/util/SupersetGroups.java`
- Create: `backend/src/main/java/com/anafitlab/backend/workout/service/WorkoutContentValidator.java`
- Test: `backend/src/test/java/com/anafitlab/backend/workout/SupersetGroupsTest.java`, `WorkoutContentValidatorTest.java`

**Interfaces:**
- Produces:
  - `WorkoutRequest(@NotBlank(message="REQUIRED") @Size(max=120, message="TOO_LONG") String name, @Size(max=2000, message="TOO_LONG") String description, @NotNull(message="REQUIRED") List<@NotNull(message="REQUIRED") @Valid WorkoutExerciseRequest> exercises)`; compact constructor strips `name`, strips `description` and turns blank into null.
  - `WorkoutExerciseRequest(@NotNull(message="REQUIRED") UUID exerciseId, @Min(value=1, message="OUT_OF_RANGE") Integer supersetGroup, @Min(0) @Max(600) Integer restSeconds /* message OUT_OF_RANGE */, @Size(max=1000, message="TOO_LONG") String coachNotes, @NotNull(message="REQUIRED") List<@NotNull(message="REQUIRED") @Valid WorkoutSetRequest> sets)`; strips `coachNotes`, blank → null.
  - `WorkoutSetRequest(@NotNull(message="REQUIRED") SetType setType, @NotNull(message="REQUIRED") @Min(1) @Max(100) Integer reps, @DecimalMin("0") @DecimalMax("1000") BigDecimal weightKg, @DecimalMin("1") @DecimalMax("10") BigDecimal rpe)` (all range messages `OUT_OF_RANGE`); compact constructor rounds `weightKg` with `setScale(2, HALF_UP)`.
  - `SupersetGroups.normalize(List<Integer> groups) -> List<Integer>`: same length; labels renumbered 1, 2, 3… in order of first appearance; nulls stay null. `SupersetGroups.invalidIndexes(List<Integer> groups) -> List<Integer>`: indexes whose group is not one consecutive run of at least 2 (every member of a bad group is reported).
  - `WorkoutContentValidator.validate(WorkoutRequest request, Set<UUID> allowedExerciseIds)` (a `@Component`, pure): throws one `FieldValidationException` with every violation, in this order: `exercises` `REQUIRED` (empty) / `TOO_MANY` (> 30) — when either fires, stop; then per exercise `exercises[i].sets` `REQUIRED` / `TOO_MANY` (> 20), `exercises[i].exerciseId` `EXERCISE_NOT_AVAILABLE` (not in the set), `exercises[i].sets[j].rpe` `OUT_OF_RANGE` (not a multiple of 0.5), `exercises[i].supersetGroup` `SUPERSET_INVALID` (from `invalidIndexes`). No exception when nothing is wrong.

- [ ] **Step 1: Write failing unit tests.**
  `SupersetGroupsTest`: `normalize([5, 5, null, 2, 2])` → `[1, 1, null, 2, 2]`; `invalidIndexes([1, null, 1])` → `[0, 2]` (gap); `invalidIndexes([3])` → `[0]` (single); `invalidIndexes([1, 1, 2, 2])` → `[]`.
  `WorkoutContentValidatorTest`: `emptyExercisesIsRequired`, `thirtyOneExercisesIsTooMany` (30 ok), `emptySetsIsRequired`, `twentyOneSetsIsTooMany`, `exerciseNotInAllowedSet`, `rpeOffStep` (7.3 rejected, 7.5 ok), `singleSupersetMember`, `reportsEveryViolationAtOnce` (two different violations → two errors with their paths), `validRequestPasses`.
- [ ] **Step 2: Run** `cd backend && ./mvnw test -Dtest='SupersetGroupsTest,WorkoutContentValidatorTest'` → FAIL.
- [ ] **Step 3: Implement** the records, `SupersetGroups`, the validator.
- [ ] **Step 4: Run** the same → PASS.
- [ ] **Step 5: Commit** `feat(backend): workout content rules`.

### Task 4: Workout endpoints (get, create, update, delete, duplicate)

**Files:**
- Create: `backend/src/main/java/com/anafitlab/backend/workout/dto/{WorkoutResponse,WorkoutExerciseResponse,WorkoutSetResponse}.java`
- Create: `backend/src/main/java/com/anafitlab/backend/workout/service/WorkoutService.java`
- Create: `backend/src/main/java/com/anafitlab/backend/workout/controller/WorkoutController.java`
- Modify: `backend/src/main/java/com/anafitlab/backend/workout/repository/ExerciseRepository.java` (one lookup query)
- Modify: `backend/src/main/resources/messages.properties`, `messages_ro.properties`
- Test: `backend/src/test/java/com/anafitlab/backend/workout/WorkoutLibraryTest.java`

**Interfaces:**
- Consumes: Task 2 entities/repository; Task 3 records, `SupersetGroups.normalize`, `WorkoutContentValidator.validate`; `DuplicateNames.copyOf`; `TestFixtures.user/bearer`.
- Produces:
  - `WorkoutResponse(UUID id, String name, String description, List<WorkoutExerciseResponse> exercises, Instant createdAt, Instant updatedAt)`; `WorkoutExerciseResponse(UUID exerciseId, String name, MuscleGroup primaryMuscleGroup, Equipment equipment, ExerciseScope scope, boolean deleted, Integer supersetGroup, Integer restSeconds, String coachNotes, List<WorkoutSetResponse> sets)`; `WorkoutSetResponse(SetType setType, int reps, BigDecimal weightKg, BigDecimal rpe)`.
  - `ExerciseRepository.findVisible(Collection<UUID> ids, UUID coachId) -> List<Exercise>` (`id IN :ids AND (owner IS NULL OR owner = :coachId)`, deleted included) — used both for the allowed set and for response details in one query.
  - `WorkoutService.get(CurrentUser, UUID) / create(CurrentUser, WorkoutRequest) / update(CurrentUser, UUID, WorkoutRequest) / delete(CurrentUser, UUID) / duplicate(CurrentUser, UUID)`, all returning `WorkoutResponse` except `delete`.
  - Allowed set = visible exercises that are not deleted, plus (on update) visible deleted ones whose id is already in this workout.
  - Update: `findByIdAndCoachId` (else 404) → validate → `exercises.clear()` + `flush()` → add the new ones (position = index + 1, set number = index + 1, groups normalized) → save; set `updatedAt` even when only children changed (touch the entity, e.g. assign `name`).
  - Error codes and messages: `WORKOUT_NOT_FOUND` ("Workout not found." / "Antrenamentul nu a fost găsit."), `EXERCISE_NOT_AVAILABLE` ("This exercise can't be added." / "Acest exercițiu nu poate fi adăugat."), `SUPERSET_INVALID` ("A superset needs at least two exercises next to each other." / "Un superset are nevoie de cel puțin două exerciții consecutive.").

- [ ] **Step 1: Write failing integration tests** in `WorkoutLibraryTest extends IntegrationTestBase` (helpers like `ExerciseLibraryTest`: `coach(email)`, `send(actor, method, path, json)`; a JSON builder for a valid request with bench press `e0000000-0000-4000-8000-000000000001`):
  - `createReturns201AndGetReturnsSameContent` — two exercises (second with two sets 12/10 reps, 60.5 kg, RPE 7.5, rest 90, note), superset `[4, 4]` → response has `supersetGroup` 1 and 1, sets in order, `weightKg` 60.5, `rpe` 7.5, exercise `name` "Barbell Bench Press", `scope` `GLOBAL`, `deleted` false.
  - `updateReplacesEverything` — create with 3 exercises, PUT with 1 → GET has 1; `SELECT count(*) FROM workout_exercise` = 1 and `workout_set` matches.
  - `duplicateCopiesUnderCopyName` — name "Push A" → "Push A (copy)"; editing the copy leaves the original unchanged.
  - `deleteRemovesWorkout` → 204, then GET → 404 `WORKOUT_NOT_FOUND`.
  - `otherCoachGets404` on GET / PUT / DELETE / duplicate; `clientAndAdminGet403` on POST and GET; `anonymousGets401`.
  - `fieldErrorsUseFullPaths` — blank name, reps 0 at `exercises[1].sets[0].reps`, weight 1000.01, rest 601, null setType → 400 with exactly those `field`/`code` pairs (`REQUIRED`, `OUT_OF_RANGE`, `OUT_OF_RANGE`, `OUT_OF_RANGE`, `REQUIRED`).
  - `badFieldOnMissingWorkoutIs400` — PUT unknown id with blank name → 400, not 404.
  - `limits` — 0 exercises → `exercises`/`REQUIRED`; 31 → `TOO_MANY`; 21 sets → `exercises[0].sets`/`TOO_MANY`.
  - `otherCoachesExerciseNotAvailable`, `unknownExerciseNotAvailable` → `exercises[0].exerciseId`/`EXERCISE_NOT_AVAILABLE`.
  - `deletedExerciseKeptOnResave` and `deletedExerciseRejectedInOtherWorkout` (Review Focus 1).
  - `sameExerciseTwiceIsAllowed` (Review Focus 2).
  - `supersetOfOneIsInvalid`, `supersetWithGapIsInvalid`.
  - `pendingCoachMayUseTheLibrary`.
  - `descriptionAndNotesAreTrimmedAndBlankBecomesNull`.
- [ ] **Step 2: Run** `cd backend && ./mvnw test -Dtest=WorkoutLibraryTest` → FAIL.
- [ ] **Step 3: Implement** DTOs, repository query, service, controller (`/coach/workouts/{id}` GET/PUT/DELETE, `POST /coach/workouts` 201, `POST /coach/workouts/{id}/duplicate` 201), messages.
- [ ] **Step 4: Run** `cd backend && ./mvnw test -Dtest=WorkoutLibraryTest` → PASS.
- [ ] **Step 5: Commit** `feat(backend): workout library endpoints`.

### Task 5: Workout list endpoint

**Files:**
- Create: `backend/src/main/java/com/anafitlab/backend/workout/repository/WorkoutListQuery.java`
- Create: `backend/src/main/java/com/anafitlab/backend/workout/service/WorkoutListService.java`
- Create: `backend/src/main/java/com/anafitlab/backend/workout/dto/{WorkoutListItem,WorkoutListPage}.java`
- Modify: `WorkoutController.java` (`GET /coach/workouts`, parameters validated like `ExerciseController.list`)
- Test: `WorkoutLibraryTest.java`

**Interfaces:**
- Produces: `WorkoutListQuery.find(UUID coachId, String search, int page, int size) -> Result(List<Row> rows, long total)`, `Row(UUID id, String name, int exerciseCount, Instant updatedAt)`; SQL `FROM workout w WHERE w.coach_id = :coachId [AND lower(w.name) LIKE :pattern ESCAPE '\']`, `exerciseCount` via a correlated `count(*)` on `workout_exercise`, `ORDER BY lower(w.name), w.id`, separate count. `WorkoutListItem(UUID id, String name, int exerciseCount, Instant updatedAt)`; `WorkoutListPage(List<WorkoutListItem> items, int page, int size, long totalItems, int totalPages)`.

- [ ] **Step 1: Write failing tests:** `listShowsOnlyMineOrderedByName` (another coach's workout absent; "b", "A", "c" → A, b, c), `listSearchIsCaseInsensitiveAndEscapesWildcards` (`q=PUSH` finds "Push A"; `q=%` finds only a name containing `%`), `listPaginates` (size 2, page 1), `listCountsExercises`, `listQueryTooLongIs400`.
- [ ] **Step 2: Run** `cd backend && ./mvnw test -Dtest=WorkoutLibraryTest` → FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** `cd backend && ./mvnw test` (whole suite, includes `OpenApiContractCoverageTest`) → PASS.
- [ ] **Step 5: Commit** `feat(backend): workout list`.

### Task 6: Flutter data layer, routes, tabs and strings

**Files:**
- Create: `app/lib/features/coach/workouts/library/{workout_list_query,workouts_repository}.dart`
- Modify: `app/lib/core/routing/router.dart`, `app/lib/features/coach/workouts/workouts_tabs.dart`, `app/lib/features/coach/shell/coach_shell.dart`
- Modify: `app/lib/core/l10n/app_en.arb`, `app_ro.arb`, `app/lib/core/errors/error_messages.dart`
- Test: `app/test/features/coach/workouts/workout_list_query_test.dart`, `app/test/core/routing/router_test.dart`, `app/test/features/coach/coach_shell_test.dart`, `app/test/support/fixtures.dart`

**Interfaces:**
- Produces:
  - `Routes.coachWorkoutLibrary = '/coach/workouts/library'`, `Routes.coachWorkoutNew = '/coach/workouts/library/new'`, `Routes.coachWorkout(String id)`. `/coach/workouts` redirects to `coachWorkoutLibrary` (was exercises). Path regex `^/coach/workouts/library(/new|/[^/]+)?$` treated like `_exercisePath` (known, signed-in only, coach only). Routes registered in the coach `ShellRoute`; `new` declared before `:id`; pages may be placeholders until Tasks 7–10.
  - `WorkoutsTabs`: two tabs, **Workouts** (index 0, `location.startsWith(Routes.coachWorkoutLibrary)`) and **Exercises** (index 1). Sidebar Workouts item → `Routes.coachWorkoutLibrary`, selected for any `/coach/workouts` path.
  - `WorkoutListQuery({String search = '', int page = 0})`, `fromUri`, `toQueryParameters`, `withSearch` (resets page), `withPage`, `pageSize = 20`, value equality — same conventions as `ExerciseListQuery`.
  - `WorkoutsRepository` (`list`, `get`, `create`, `update`, `delete`, `duplicate`, throwing `ApiError` via `apiCall`), `workoutsRepositoryProvider`, `workoutListProvider` (autoDispose family by query, no retry), `workoutProvider` (autoDispose family by id, no retry).
  - Fixtures: `workoutJson(...)`, `workoutExerciseJson(...)`, `workoutSetJson(...)`, `workoutItemJson(...)`, `workoutPageJson(...)`.
  - ARB keys (en / ro):
    `workoutsTabWorkouts` Workouts / Antrenamente · `workoutsSearchHint` Search workouts / Caută antrenamente · `workoutsCreate` Create workout / Creează antrenament · `workoutsEmptyTitle` You haven't created a workout yet. / Nu ai creat încă niciun antrenament. · `workoutsEmptyBody` Build workouts from scratch; later you can use them as templates for your clients' plans. / Construiește antrenamente de la zero; le vei putea folosi apoi ca șabloane pentru planurile clienților. · `workoutsNoMatches` No workouts match your search. / Niciun antrenament nu corespunde căutării. · `workoutsClearSearch` Clear search / Șterge căutarea · `workoutExerciseCount` {count, plural, =1{1 exercise} other{{count} exercises}} / {count, plural, =1{1 exercițiu} few{{count} exerciții} other{{count} de exerciții}} · `workoutUpdated` Updated {date} / Actualizat {date} · `workoutDuplicate` Duplicate / Duplică · `workoutDelete` Delete / Șterge · `workoutDeleteConfirmTitle` Delete workout? / Ștergi antrenamentul? · `workoutDeleteConfirmBody` "{name}" will be deleted permanently. / „{name}” va fi șters definitiv. · `workoutDeleted` Workout deleted. / Antrenament șters. · `workoutDuplicated` Copy created. / Copie creată. · `workoutNewTitle` New workout / Antrenament nou · `workoutFieldName` Workout name / Numele antrenamentului · `workoutFieldDescription` Description / Descriere · `workoutSave` Save / Salvează · `workoutSaved` Workout saved. / Antrenament salvat. · `workoutCancel` Cancel / Anulează · `workoutExercisesAdded` {count, plural, =0{No exercises added} =1{1 exercise added} other{{count} exercises added}} / {count, plural, =0{Niciun exercițiu adăugat} =1{1 exercițiu adăugat} few{{count} exerciții adăugate} other{{count} de exerciții adăugate}} · `workoutEmptyEditor` Add exercises from the library. / Adaugă exerciții din bibliotecă. · `workoutAddExercise` Add exercise / Adaugă exercițiu · `workoutPickerTitle` Exercise library / Biblioteca de exerciții · `workoutPickerLoadMore` Load more / Încarcă mai multe · `workoutCollapseAll` Collapse all / Restrânge tot · `workoutExpandAll` Expand all / Extinde tot · `workoutRest` Rest (s) / Pauză (s) · `workoutCoachNotes` Notes for the client / Note pentru client · `workoutSetNumber` # / # · `workoutSetType` Type / Tip · `workoutReps` Reps / Rep. · `workoutWeight` kg / kg · `workoutRpe` RPE / RPE · `workoutAddSet` Add set / Adaugă set · `workoutRemoveSet` Remove set / Elimină setul · `workoutRemoveExercise` Remove exercise / Elimină exercițiul · `workoutGroupWithNext` Group with next / Grupează cu următorul · `workoutUngroup` Ungroup / Degrupează · `workoutSuperset` Superset / Superset · `workoutSetsSummary` {count, plural, =1{1 set} other{{count} sets}} / {count, plural, =1{1 set} few{{count} seturi} other{{count} de seturi}} · `workoutExerciseDeleted` Deleted / Șters · `workoutNotFound` Workout not found. / Antrenamentul nu a fost găsit. · `workoutBackToList` Back to workouts / Înapoi la antrenamente · `workoutDiscardTitle` Discard changes? / Renunți la modificări? · `workoutDiscardBody` Your unsaved changes will be lost. / Modificările nesalvate se vor pierde. · `workoutDiscard` Discard / Renunță · `workoutKeepEditing` Keep editing / Continuă editarea · `setType_WARMUP` Warm-up / Încălzire · `setType_WORKING` Working / De lucru · `setType_DROP` Drop / Drop · `setType_FAILURE` To failure / Până la epuizare · `error_WORKOUT_NOT_FOUND`, `error_EXERCISE_NOT_AVAILABLE`, `error_SUPERSET_INVALID` (texts as the backend messages, Task 4) · `error_TOO_MANY` Too many items. / Prea multe elemente.
  - `error_messages.dart`: the four codes added to the known list and to `fieldErrorMessage`.
  - `setTypeLabel(AppLocalizations, SetType)` in `app/lib/features/coach/workouts/library/workout_labels.dart`.

- [ ] **Step 1: Write failing tests:** `WorkoutListQuery` round-trip (`?q=push&page=2` ↔ page 1, defaults left out, `withSearch` resets the page); router: `/coach/workouts` → library for a coach, library paths need sign-in and redirect a client to `/home`, unknown `/coach/workouts/library/a/b` → root; shell: Workouts selected on `/coach/workouts/library/new`; tabs: Workouts tab selected on the library, tapping Exercises goes to `/coach/workouts/exercises`.
- [ ] **Step 2: Run** `cd app && flutter test test/features/coach/workouts test/core/routing test/features/coach/coach_shell_test.dart` → FAIL.
- [ ] **Step 3: Implement**; update existing tests that expected `/coach/workouts` → exercises.
- [ ] **Step 4: Run** `cd app && flutter test && flutter analyze` → PASS / clean (`arb_parity_test` covers the new keys and error codes).
- [ ] **Step 5: Commit** `feat(app): workout library data layer, routes and strings`.

### Task 7: Workouts list page

**Files:**
- Create: `app/lib/features/coach/workouts/library/workouts_page.dart`
- Modify: `app/lib/core/routing/router.dart` (list route builds `WorkoutsPage(query: WorkoutListQuery.fromUri(s.uri))`)
- Test: `app/test/features/coach/workouts/workouts_page_test.dart`

**Interfaces:**
- Consumes: Task 6 providers, query, fixtures, strings; `showConfirmDialog` from `core/widgets/confirm_dialog.dart`; `pumpCoach(..., setup:)` from `coach_test_support.dart`.
- Produces: `WorkoutsPage({required WorkoutListQuery query})`, following `exercises_page.dart` (debounced search into the URL, pagination, `WorkoutsTabs` on top).

- [ ] **Step 1: Write failing widget tests:** `shows rows with exercise count and updated date`; `empty library shows the empty state and Create workout`; `search with no results shows no matches and Clear search`; `error shows Retry and Retry reloads`; `typing a search updates the URL after the debounce`; `pagination goes to page 2`; `duplicate calls the endpoint, shows Copy created and reloads`; `delete asks, calls the endpoint, shows Workout deleted and reloads`; `delete cancelled sends nothing`; `Create workout opens /coach/workouts/library/new`; `row tap opens the editor`.
- [ ] **Step 2: Run** `cd app && flutter test test/features/coach/workouts/workouts_page_test.dart` → FAIL.
- [ ] **Step 3: Implement.** Row: name, `workoutExerciseCount`, `workoutUpdated` with `DateFormat.yMMMd(locale)`, ⋮ menu. At 390 px the row stacks.
- [ ] **Step 4: Run** the same → PASS.
- [ ] **Step 5: Commit** `feat(app): workouts list page`.

### Task 8: Workout draft model

**Files:**
- Create: `app/lib/features/coach/workouts/library/workout_draft.dart`
- Test: `app/test/features/coach/workouts/workout_draft_test.dart`

**Interfaces:**
- Produces (immutable, value equality, pure Dart):
  - `DraftSet({SetType setType = SetType.working, String reps = '10', String weight = '', String rpe = ''})` — cell texts as typed.
  - `DraftExercise({required String key, required String exerciseId, required String name, MuscleGroup? primaryMuscleGroup, bool deleted = false, int? group, String rest = '', String notes = '', required List<DraftSet> sets, bool collapsed = false})`; `key` is a local unique id for widgets and reordering.
  - `WorkoutDraft({String name = '', String description = '', List<DraftExercise> exercises = const []})`; `factory WorkoutDraft.fromWorkout(Workout w)`; `factory WorkoutDraft.empty()`.
  - Operations returning a new draft: `withName`, `withDescription`, `addExercise(ExerciseListItem item)` (appends with one `DraftSet()`), `removeExercise(int i)` (a group left with one member is ungrouped), `moveExercise(int from, int to)` (moving out of a group or into the middle of another removes it from its group; groups never end up non-consecutive), `groupWithNext(int i)` (joins `i` and `i + 1`, merging groups), `ungroup(int i)` (removes the whole group of `i`), `addSet(int i)` (copies the last set), `removeSet(int i, int j)` (not below 1 set), `updateSet(int i, int j, DraftSet s)`, `updateExercise(int i, {String? rest, String? notes})`, `toggleCollapsed(int i)`, `setAllCollapsed(bool)`.
  - `WorkoutRequest toRequest()` — trims, parses numbers accepting `,` as decimal separator (`'62,5'` → 62.5), empty optional cells → `null`, group labels as stored. Only called when `localErrors()` is empty.
  - `Map<String, String> localErrors()` — field path → error code for what the app can tell on its own, using the server's paths (`exercises[i].sets[j].reps`) and the existing form convention (unparseable or outside the range → `OUT_OF_RANGE`, as `profile_form_dialog.dart`): name blank → `REQUIRED`, over 120 → `TOO_LONG`; description over 2000 / notes over 1000 → `TOO_LONG`; reps blank → `REQUIRED`, not an int in 1–100 → `OUT_OF_RANGE`; weight not in 0–1000, RPE not in 1–10 or off the 0.5 step, rest not an int in 0–600 → `OUT_OF_RANGE`; no exercises → `exercises`/`REQUIRED`.
  - `bool sameContentAs(WorkoutDraft other)` — ignores `collapsed` and `key`; used for "changed since load".

- [ ] **Step 1: Write failing unit tests** for each operation and for `localErrors` (one case per rule above), including: `groupWithNext twice makes a group of three`; `removing the middle of a group of three keeps the other two grouped`; `removing one of a pair ungroups the other`; `moving a grouped exercise away ungroups it and keeps the rest consecutive`; `addSet copies the last set`; `removeSet keeps at least one`; `toRequest parses comma decimals and trims`; `fromWorkout round-trips through toRequest`; `sameContentAs ignores collapsed`.
- [ ] **Step 2: Run** `cd app && flutter test test/features/coach/workouts/workout_draft_test.dart` → FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** the same → PASS.
- [ ] **Step 5: Commit** `feat(app): workout editor draft model`.

### Task 9: Workout editor page (fields, cards, sets, save)

**Files:**
- Create: `app/lib/features/coach/workouts/library/{workout_editor_page,exercise_card}.dart`
- Modify: `app/lib/core/routing/router.dart` (`new` → `WorkoutEditorPage()`, `:id` → `WorkoutEditorPage(id: …)`)
- Test: `app/test/features/coach/workouts/workout_editor_page_test.dart`

**Interfaces:**
- Consumes: `WorkoutDraft` (Task 8), `workoutProvider`, `WorkoutsRepository`, `fieldErrorMessage`, `errorMessage`, `setTypeLabel`.
- Produces: `WorkoutEditorPage({String? id})` (a `ConsumerStatefulWidget` holding the current `WorkoutDraft`, the loaded draft, `saving`, and server field errors `Map<String, String>`); `ExerciseCard({required DraftExercise exercise, required int index, required bool groupedWithPrevious, required bool groupedWithNext, required bool isLast, required Map<String, String> errors, required void Function(WorkoutDraft Function(WorkoutDraft)) onEdit})` — every card action calls `onEdit` with the matching `WorkoutDraft` operation (e.g. `onEdit((d) => d.addSet(index))`); `isLast` hides **Group with next**. Header: back, title (`workoutNewTitle` or the name), Delete and Duplicate (existing only), Save. Bottom bar: `workoutExercisesAdded`, Cancel, Save. The library panel slot is an empty placeholder until Task 10 (tests add exercises by loading a workout).

- [ ] **Step 1: Write failing widget tests:** `loads an existing workout into the fields and cards`; `not found shows Workout not found and Back to workouts`; `edit a reps cell and save sends the full request` (assert the JSON body: name, exercises in order, sets with `setType`, `reps`, `weightKg`, `rpe`); `comma decimals in set cells` (Review Focus 3); `add set copies the last row`; `remove set and remove exercise`; `group with next and ungroup show the superset label`; `collapse all folds every card to one line`; `server field errors land on the right cell` (400 with `exercises[0].sets[1].reps` → that cell shows the message); `save is disabled while saving` (Review Focus 4); `saving a new workout replaces the URL with its id`; `delete from the editor asks and goes back to the list`; `duplicate from the editor opens the copy`; `deleted exercise shows the Deleted mark`; `at 390 px the sets table stays one row per set`.
- [ ] **Step 2: Run** `cd app && flutter test test/features/coach/workouts/workout_editor_page_test.dart` → FAIL.
- [ ] **Step 3: Implement.** Local errors (`WorkoutDraft.localErrors`) block the request and show on their cells; server errors replace them; the first error scrolls into view (`Scrollable.ensureVisible` on a `GlobalKey` per field path). After save: snackbar `workoutSaved`, invalidate `workoutListProvider` and `workoutProvider(id)`, new workout → `context.go(Routes.coachWorkout(id))`. Reorder with `ReorderableListView.builder(buildDefaultDragHandles: false)` and `ReorderableDragStartListener` on the handle.
- [ ] **Step 4: Run** the same → PASS.
- [ ] **Step 5: Commit** `feat(app): workout editor`.

### Task 10: Exercise picker and leaving with unsaved changes

**Files:**
- Create: `app/lib/features/coach/workouts/library/exercise_picker.dart`
- Create: `app/lib/core/web/leave_warning.dart` (conditional export), `leave_warning_stub.dart`, `leave_warning_web.dart`
- Create: `app/lib/features/coach/workouts/library/unsaved_changes.dart`
- Modify: `workout_editor_page.dart`, `router.dart`
- Test: `app/test/features/coach/workouts/exercise_picker_test.dart`, `workout_editor_page_test.dart`

**Interfaces:**
- Consumes: `exerciseListProvider`, `ExerciseListQuery`, `exercise_labels.dart` (muscle/equipment labels).
- Produces:
  - `ExercisePicker({required ValueChanged<ExerciseListItem> onAdd})` — search, muscle, equipment, All/Global/Mine (state kept locally, not in the URL), rows with **+**, and a **Load more** button that fetches the next page and appends it. Shown as the right panel when the editor is ≥ 1000 px wide; below that the editor shows **Add exercise**, opening the picker in a full-screen `showModalBottomSheet(isScrollControlled: true)` that stays open after each add.
  - `setLeaveWarning(bool enabled)` — web: registers/unregisters a `beforeunload` listener through `dart:js_interop`; other platforms: no-op.
  - `unsavedChangesProvider` (`NotifierProvider<UnsavedChanges, bool>`): the editor sets it from `!draft.sameContentAs(loaded)` (and clears it on save/dispose) and calls `setLeaveWarning` with the same value.
  - The editor routes get `onExit: (context, state) => confirmLeave(context)`: when the provider is true, shows the discard dialog (`workoutDiscardTitle/Body`, `workoutDiscard`, `workoutKeepEditing`) and returns its answer; otherwise `true`. Cancel and Back simply navigate and rely on `onExit`.

- [ ] **Step 1: Write failing tests:** picker `search and filters query the exercise list`; `plus adds the exercise with one working set of 10`; editor `wide layout shows the panel, narrow shows Add exercise`; `the sheet stays open for several adds` (390 px); `back with changes asks; Keep editing stays; Discard leaves`; `sidebar link with changes asks`; `no changes leaves without asking`; `saving a new workout does not ask to discard` (Review Focus 5).
- [ ] **Step 2: Run** `cd app && flutter test test/features/coach/workouts` → FAIL.
- [ ] **Step 3: Implement.** Clear the flag before `context.go` after a successful save.
- [ ] **Step 4: Run** `cd app && flutter test && flutter analyze` → PASS / clean.
- [ ] **Step 5: Commit** `feat(app): exercise picker and unsaved-changes guard`.

### Task 11: Verification and browser check

- [x] **Step 1: Full suites:** `cd backend && ./mvnw test` and `cd app && flutter analyze && flutter test` → all green; record the counts.
- [x] **Step 2: Run the app** (`docker compose up -d`; backend with `-Dspring-boot.run.profiles=local`, Flyway "now at version v7"; `cd app && flutter run -d web-server --web-port 5173`).
- [x] **Step 3: Browser check by Adrian:** Workouts opens the empty list; create a workout with a superset and a pyramid (12/10/8, 60 → 70 kg, RPE 7,5); save; reload keeps it; edit and save; duplicate; delete; search; RO labels; 390 px with the picker sheet; leave with unsaved changes (Back, sidebar, browser reload).
- [x] **Step 4: Record** results in a "Verification" section here and commit `docs: workout builder verification notes`.

## Verification

- `cd backend && ./mvnw test`: 378 tests, 0 failures (2026-10-31).
- `cd app && flutter analyze`: no issues. `flutter test`: 448 tests passed.
- Local run: Flyway at version v7; the backend answers on :8080 and Flutter web on :5173.
- Final whole-branch review found one critical bug (create/duplicate returned null timestamps) and three minor issues; all fixed in f4f5586 and 752532f and re-reviewed.
- Browser check (coach, by the user, 2026-10-31): passed. Covered the empty state; create with library panel filters; sets (add set copies the row, field error on reps 0); superset group/ungroup; drag reorder; save and reload; unsaved-changes prompt (tab switch, browser reload); duplicate, delete, search; RO labels; 390 px with the picker sheet.
