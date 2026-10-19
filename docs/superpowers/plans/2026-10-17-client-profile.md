# Slice 2a – Client Profile, Health Notes and Goals Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A client and their coach can view and edit the client's profile, health notes and goals, from one shared page, under the access rules of decision #34.

**Architecture:** New backend feature package `profile` (controller / service / repository / entity / dto) behind `/clients/{clientId}/…`, every call guarded by the existing `ClientAccessPolicy`. One Flyway migration. Flutter feature folder `features/client_profile/` with one page used at `/coach/clients/:clientId` and `/profile`, three independently loading sections, data from the generated API client.

**Tech Stack:** Java 21, Spring Boot 4.1.1, Spring Data JPA, Flyway, PostgreSQL, JUnit 5 + Testcontainers; Flutter, Riverpod, go_router, swagger_parser/retrofit client.

**Spec:** `docs/superpowers/specs/2026-10-17-client-profile-design.md` (+ `docs/domain-model.md` decision #34)

**Worktree / branch:** `/home/KravTechP/fitness-platform-client-profile`, `feature/client-profile`. Every command below runs from that worktree.

## Global Constraints

- Contract first: add each endpoint to `docs/api/openapi.yaml` before implementing it. `OpenApiContractCoverageTest` fails if code and contract differ.
- Schema only through `backend/src/main/resources/db/migration/V6__client_profile.sql`; enums as `varchar` + CHECK; `ddl-auto=validate`.
- Controllers use DTO records only; rules live in services; services call `ClientAccessPolicy.requireReadAccess` (GET) / `requireWriteAccess` (everything else) **first**.
- Errors: `ApiException(status, CODE)`; every new top-level code gets `error.<CODE>` in `messages.properties` and `messages_ro.properties`. Field errors are `{field, code}` in `errors[]` of a `400 VALIDATION_FAILED`.
- Never hand-edit `app/lib/core/api/generated/` or `app/lib/core/l10n/app_localizations*.dart`; regenerate (`dart run swagger_parser && dart run build_runner build -d`, `flutter gen-l10n` runs on build).
- All UI text in `app_en.arb` and `app_ro.arb`.
- New backend test classes live in `backend/src/test/java/com/anafitlab/backend/profile/` and extend `IntegrationTestBase`; add the three new tables to its `TRUNCATE` list.
- Commit after each task; messages end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- No new dependencies.

## Spec amendment (A1) – to confirm with Adrian before Task 4

The spec's single `PATCH /{id}` for notes and goals cannot clear an optional field: the project's PATCH convention (see `updateMe`) is "absent or null = unchanged". Split it:

| Endpoint | Who | Body |
|---|---|---|
| `PUT /clients/{clientId}/health-notes/{id}` | author only (`403 NOT_AUTHOR` otherwise) | same as POST; full replacement of `type`, `description`, `sinceDate` |
| `PATCH /clients/{clientId}/health-notes/{id}` | either side with write access | `{active: boolean}` (required) |
| `PUT /clients/{clientId}/goals/{id}` | author only | same as POST; full replacement |
| `PATCH /clients/{clientId}/goals/{id}` | either side with write access | `{status: ACHIEVED \| ABANDONED}` (required) |

Order of checks on both: access → `404 …_NOT_FOUND` → `409 GOAL_CLOSED` (goals) → `403 NOT_AUTHOR` (PUT) → validation. `PATCH` goal with `status: ACTIVE` → `400` field `status` code `INVALID_STATUS_TRANSITION`. Task 4 step 1 updates spec §4.3 accordingly.

## Review Focus

1. A coach whose relationship is ENDED and who still has the page open saves an edit → `404 CLIENT_NOT_FOUND`, and the app shows the "client not found" message instead of a generic error (Task 7 test `write after access lost shows client not found`).
2. Birth date exactly on the 14th birthday / 100 years old is accepted; one day short of 14 is rejected `OUT_OF_RANGE` (Task 3 test `ageBoundaries`) — compute age with the clock's date in UTC.
3. Decimal input with a comma ("72,5") in height / goal values in the Romanian UI is accepted and sent as 72.5 (Task 7 test `comma decimal is accepted`).
4. Two quick clicks on "Mark achieved" send one request; the second sees the closed goal (button disabled while the request runs, Task 8 test `close button is disabled while saving`).
5. A PAUSED coach sees no Add / Edit / status buttons even though `canEdit` would be true for their own entries — the server already returns `canEdit=false` when write access is missing (Task 4 test `pausedCoachGetsNoEditFlags`).

---

### Task 1: Field validation exception

**Files:**
- Create: `backend/src/main/java/com/anafitlab/backend/common/error/FieldValidationException.java`
- Modify: `backend/src/main/java/com/anafitlab/backend/common/error/GlobalExceptionHandler.java`
- Test: `backend/src/test/java/com/anafitlab/backend/common/error/FieldValidationExceptionTest.java`

**Interfaces:**
- Produces: `public class FieldValidationException extends RuntimeException` with `public FieldValidationException(List<FieldViolation> errors)`, `public static FieldValidationException of(String field, String code)`, and nested `public record FieldViolation(String field, String code)`. The handler maps it to `400 VALIDATION_FAILED` with `errors: [{field, code}]`, reusing the existing private `validationFailed(errors, locale)`.

- [ ] **Step 1: Write the failing test.** Unit-test the handler through a tiny `@RestController` registered only in the test (as other `common/error` tests do) that throws `FieldValidationException.of("heightCm", "OUT_OF_RANGE")`. Assert status 400, `$.code == "VALIDATION_FAILED"`, `$.errors[0].field == "heightCm"`, `$.errors[0].code == "OUT_OF_RANGE"`.
- [ ] **Step 2: Run** `cd backend && ./mvnw test -Dtest=FieldValidationExceptionTest` → FAIL (class missing).
- [ ] **Step 3: Implement** the exception and an `@ExceptionHandler(FieldValidationException.class)` method.
- [ ] **Step 4: Run** the same command → PASS.
- [ ] **Step 5: Commit** `feat(backend): field validation errors thrown from services`.

### Task 2: Schema, entities, repositories

**Files:**
- Create: `backend/src/main/resources/db/migration/V6__client_profile.sql`
- Create: `backend/src/main/java/com/anafitlab/backend/profile/entity/{ClientProfile,HealthNote,Goal,Sex,ActivityLevel,BmrFormula,DietaryPreference,HealthNoteType,GoalType,GoalUnit,GoalStatus}.java`
- Create: `backend/src/main/java/com/anafitlab/backend/profile/repository/{ClientProfileRepository,HealthNoteRepository,GoalRepository}.java`
- Modify: `backend/src/test/java/com/anafitlab/backend/support/IntegrationTestBase.java` (TRUNCATE adds `client_profile, medical_info, goal`)
- Test: `backend/src/test/java/com/anafitlab/backend/SchemaConstraintsTest.java`, `backend/src/test/java/com/anafitlab/backend/RepositoriesTest.java`

**Interfaces:**
- Produces: tables exactly as spec §3.1–3.3, constraint names `ck_<table>_<rule>`, indexes `ix_medical_info_client`, `ix_goal_client`. Enum values verbatim from spec §3. `BmrFormula`: `MIFFLIN_ST_JEOR, HARRIS_BENEDICT_ORIGINAL, HARRIS_BENEDICT_REVISED, KATCH_MCARDLE, CUNNINGHAM, SCHOFIELD, OXFORD`.
- Entities: `ClientProfile` (`@Id UUID userId`, no `@GeneratedValue`), `HealthNote` (`@Table(name = "medical_info")`, `UUID createdBy`), `Goal` (`UUID setBy`, `Instant closedAt`). Enums `@Enumerated(EnumType.STRING)`. Timestamps via `@CreationTimestamp` / `@UpdateTimestamp` like `AppUser`. Plain UUID columns for `client_id` / `created_by` / `set_by` (no `@ManyToOne`), like `CoachClient`.
- Repositories: `HealthNoteRepository.findByClientId(UUID)`, `findByIdAndClientId(UUID id, UUID clientId)`; same two on `GoalRepository`; `ClientProfileRepository extends JpaRepository<ClientProfile, UUID>`.

- [ ] **Step 1: Write failing schema tests** in `SchemaConstraintsTest` (JDBC inserts, `DataIntegrityViolationException` expected):
  `rejectsCustomGoalWithoutDescription`, `rejectsGoalWithValuesButNoUnit`, `rejectsClosedGoalWithoutClosedAt`, `rejectsActiveGoalWithClosedAt`, `rejectsHeightOutOfRange` (99.9 and 250.1), `rejectsUnknownSex`.
  And state tests: `deletingClientDeletesProfileNotesAndGoals` (delete `app_user` row → 0 rows in all three), `deletingAuthorKeepsEntryWithNullAuthor` (delete coach → note `created_by` and goal `set_by` are null, rows remain).
- [ ] **Step 2: Run** `./mvnw test -Dtest=SchemaConstraintsTest` → FAIL (tables missing).
- [ ] **Step 3: Write `V6__client_profile.sql`**, entities, enums, repositories; extend the TRUNCATE list.
- [ ] **Step 4: Run** `./mvnw test -Dtest='SchemaConstraintsTest,RepositoriesTest'` → PASS (RepositoriesTest also proves `ddl-auto=validate` accepts the entities).
- [ ] **Step 5: Commit** `feat(backend): client_profile, medical_info and goal tables`.

### Task 3: Client summary and profile endpoints

**Files:**
- Modify: `docs/api/openapi.yaml` (tag `client-profile`; paths `/clients/{clientId}`, `/clients/{clientId}/profile`; schemas `ClientSummary`, `ClientProfile`, `SaveClientProfileRequest` + the enum schemas)
- Create: `backend/src/main/java/com/anafitlab/backend/profile/dto/{ClientSummaryResponse,ClientProfileResponse,SaveClientProfileRequest}.java`
- Create: `backend/src/main/java/com/anafitlab/backend/profile/service/{ClientSummaryService,ClientProfileService}.java`
- Create: `backend/src/main/java/com/anafitlab/backend/profile/controller/{ClientSummaryController,ClientProfileController}.java`
- Modify: `backend/src/main/resources/messages.properties`, `messages_ro.properties`
- Test: `backend/src/test/java/com/anafitlab/backend/profile/ClientSummaryTest.java`, `ClientProfileTest.java`

**Interfaces:**
- Consumes: `ClientAccessPolicy.requireReadAccess/requireWriteAccess(CurrentUser, UUID)`; `FieldValidationException` (Task 1); `TestFixtures.user/link/bearer/delete`.
- Produces:
  - `ClientAccessPolicy` gains `public boolean canWrite(CurrentUser user, UUID clientId)` (make the private method public) and `public Optional<RelationshipStatus> relationshipStatus(CurrentUser coach, UUID clientId)` — used by later tasks for `canWrite` / `canEdit` flags.
  - `ClientSummaryResponse(UUID id, String firstName, String lastName, String email, RelationshipStatus relationshipStatus, boolean canWrite)`.
  - `ClientProfileResponse(LocalDate birthDate, Sex sex, BigDecimal heightCm, ActivityLevel activityLevel, BmrFormula bmrFormula, DietaryPreference dietaryPreference, Instant updatedAt)`.
  - `SaveClientProfileRequest(@NotNull(message="REQUIRED") LocalDate birthDate, @NotNull Sex sex, @NotNull BigDecimal heightCm, @NotNull ActivityLevel activityLevel, DietaryPreference dietaryPreference, BmrFormula bmrFormula)`.
  - `ClientProfileService.get(CurrentUser, UUID clientId) -> ClientProfileResponse`; `save(CurrentUser, UUID clientId, SaveClientProfileRequest) -> SaveResult(ClientProfileResponse body, boolean created)`; controller returns 201 when `created`.
  - `/clients/{clientId}` resolves the user: not a CLIENT (only possible for the caller themselves being COACH/ADMIN — the policy already rejects those) → `404 CLIENT_NOT_FOUND`.
- Error codes (messages en/ro): `CLIENT_PROFILE_NOT_FOUND` ("This client has not completed their profile yet." / "Clientul nu și-a completat încă profilul."), `BMR_FORMULA_COACH_ONLY` ("Only the coach can change the BMR formula." / "Doar coach-ul poate schimba formula BMR.").
- Field codes: `heightCm` → `OUT_OF_RANGE` outside 100.0–250.0; `birthDate` → `OUT_OF_RANGE` when age (in full years on `LocalDate.now(clock)` UTC) < 14 or > 100.

- [ ] **Step 1: Contract.** Add the two paths with all responses (200/201, 400, 401, 403 `BMR_FORMULA_COACH_ONLY`, 404 `CLIENT_NOT_FOUND` / `CLIENT_PROFILE_NOT_FOUND`).
- [ ] **Step 2: Write failing tests.**
  `ClientSummaryTest`: `clientSeesOwnSummaryWithoutRelationship` (`relationshipStatus` null, `canWrite` true); `activeCoachCanWrite`; `pausedCoachReadsWithCanWriteFalse`; `endedCoachUnrelatedCoachAdminAndOtherClientGet404` (code `CLIENT_NOT_FOUND`).
  `ClientProfileTest`:
  - `missingProfileIs404` → `CLIENT_PROFILE_NOT_FOUND`.
  - `clientFirstSaveCreates201WithDefaultFormula` → 201, `bmrFormula == "MIFFLIN_ST_JEOR"`; second PUT → 200.
  - `clientCannotChangeFormula` → body with `KATCH_MCARDLE` → 403 `BMR_FORMULA_COACH_ONLY`; resending the stored value → 200.
  - `coachSetsFormula` → ACTIVE coach PUT with `CUNNINGHAM` → 200, then client PUT without `bmrFormula` keeps `CUNNINGHAM`.
  - `pausedCoachCannotWrite` → 404 `CLIENT_NOT_FOUND`; `pausedCoachCanRead` → 200.
  - `adminAndUnrelatedCoachGet404` for GET and PUT.
  - `requiredFields` → empty body → 400 with `REQUIRED` for `birthDate`, `sex`, `heightCm`, `activityLevel`.
  - `heightBounds` → 99.9 and 250.1 → `OUT_OF_RANGE`; 100.0 and 250.0 → 200.
  - `ageBoundaries` → with the test clock at `TestSupportConfig.START`: born exactly 14 years before → 200; one day later → `OUT_OF_RANGE`; exactly 100 years before → 200; one day earlier → `OUT_OF_RANGE`.
- [ ] **Step 3: Run** `./mvnw test -Dtest='ClientSummaryTest,ClientProfileTest'` → FAIL.
- [ ] **Step 4: Implement** DTOs, services, controllers, messages.
- [ ] **Step 5: Run** the same tests plus `OpenApiContractCoverageTest` → PASS.
- [ ] **Step 6: Commit** `feat(backend): client summary and client profile endpoints`.

### Task 4: Health notes endpoints

**Files:**
- Modify: `docs/superpowers/specs/2026-10-17-client-profile-design.md` §4.3 (amendment A1, once Adrian confirms)
- Modify: `docs/api/openapi.yaml` (paths `/clients/{clientId}/health-notes`, `/clients/{clientId}/health-notes/{id}`; schemas `HealthNote`, `SaveHealthNoteRequest`, `ChangeHealthNoteActiveRequest`, `Author`)
- Create: `backend/src/main/java/com/anafitlab/backend/profile/dto/{AuthorResponse,HealthNoteResponse,SaveHealthNoteRequest,ChangeHealthNoteActiveRequest}.java`
- Create: `backend/src/main/java/com/anafitlab/backend/profile/service/{AuthorLookup,HealthNoteService}.java`
- Create: `backend/src/main/java/com/anafitlab/backend/profile/controller/HealthNoteController.java`
- Modify: messages files
- Test: `backend/src/test/java/com/anafitlab/backend/profile/HealthNotesTest.java`

**Interfaces:**
- Consumes: Task 3 `ClientAccessPolicy.canWrite`; `AppUserRepository.findAllById`.
- Produces:
  - `AuthorResponse(UUID id, String firstName, String lastName, Role role)`.
  - `AuthorLookup.byIds(Collection<UUID>) -> Map<UUID, AuthorResponse>` (one query; missing ids absent). Reused by Task 5.
  - `HealthNoteResponse(UUID id, HealthNoteType type, String description, LocalDate sinceDate, boolean active, AuthorResponse createdBy, Instant createdAt, Instant updatedAt, boolean canEdit, boolean canChangeStatus)`; `canEdit = canWrite && caller.id().equals(createdBy)`; `canChangeStatus = canWrite`.
  - `SaveHealthNoteRequest(@NotNull HealthNoteType type, @NotBlank(message="REQUIRED") @Size(max=500, message="TOO_LONG") String description, LocalDate sinceDate)`; description is trimmed before saving.
  - `ChangeHealthNoteActiveRequest(@NotNull Boolean active)`.
  - Service: `list`, `create`, `update` (PUT), `setActive` (PATCH), all `(CurrentUser, UUID clientId, …)`.
- Error codes: `HEALTH_NOTE_NOT_FOUND` ("Health note not found." / "Nota de sănătate nu a fost găsită."), `NOT_AUTHOR` ("Only the author can edit this entry." / "Doar autorul poate edita această intrare."). Field code `IN_FUTURE` for `sinceDate` after today (UTC).

- [ ] **Step 1: Spec + contract.** Apply amendment A1 to spec §4.3; add the paths (GET/POST, PUT/PATCH) with responses 200/201, 400, 401, 403 `NOT_AUTHOR`, 404 `CLIENT_NOT_FOUND` / `HEALTH_NOTE_NOT_FOUND`.
- [ ] **Step 2: Write failing tests** in `HealthNotesTest`:
  - `clientAndActiveCoachCreate` → 201, `createdBy.id` = caller, `active` true.
  - `listOrdersActiveFirstThenNewest` → three notes, one inactive → inactive last; actives by `updatedAt` desc.
  - `onlyAuthorEdits` → coach PUT on client's note → 403 `NOT_AUTHOR`; client PUT → 200 and `sinceDate` cleared when sent null.
  - `eitherSideTogglesActive` → coach PATCH `{active:false}` on client's note → 200; client PATCH back to true → 200.
  - `flagsPerCaller` → client sees `canEdit` true on own note, false on coach's; both `canChangeStatus` true.
  - `pausedCoachGetsNoEditFlags` → PAUSED coach GET: `canEdit` and `canChangeStatus` false on their own note; POST/PUT/PATCH → 404 `CLIENT_NOT_FOUND`.
  - `newCoachSeesPreviousCoachNotes` → coach A writes, relationship ENDED, coach B linked ACTIVE → B sees note with `createdBy.id` = A and `canEdit` false; B PATCH active → 200; B PUT → 403 `NOT_AUTHOR`.
  - `deletedAuthorIsNull` → delete coach A (`fixtures.delete`) → `createdBy` null, `canEdit` false.
  - `otherClientsNoteIs404` → note of client X addressed via client Y's path → 404 `HEALTH_NOTE_NOT_FOUND`.
  - `validation` → blank description `REQUIRED`, 501 chars `TOO_LONG`, tomorrow's `sinceDate` `IN_FUTURE`, missing `type` `REQUIRED`.
  - `adminGets404`.
- [ ] **Step 3: Run** `./mvnw test -Dtest=HealthNotesTest` → FAIL.
- [ ] **Step 4: Implement.**
- [ ] **Step 5: Run** `./mvnw test -Dtest='HealthNotesTest,OpenApiContractCoverageTest'` → PASS.
- [ ] **Step 6: Commit** `feat(backend): client health notes`.

### Task 5: Goals endpoints

**Files:**
- Modify: `docs/api/openapi.yaml` (paths `/clients/{clientId}/goals`, `/clients/{clientId}/goals/{id}`; schemas `Goal`, `SaveGoalRequest`, `CloseGoalRequest`)
- Create: `backend/src/main/java/com/anafitlab/backend/profile/dto/{GoalResponse,SaveGoalRequest,CloseGoalRequest}.java`
- Create: `backend/src/main/java/com/anafitlab/backend/profile/service/GoalService.java`
- Create: `backend/src/main/java/com/anafitlab/backend/profile/controller/GoalController.java`
- Modify: messages files
- Test: `backend/src/test/java/com/anafitlab/backend/profile/GoalsTest.java`

**Interfaces:**
- Consumes: `AuthorLookup`, `AuthorResponse` (Task 4), `ClientAccessPolicy.canWrite`, `Clock`.
- Produces:
  - `GoalResponse(UUID id, GoalType type, String description, BigDecimal startValue, BigDecimal targetValue, GoalUnit unit, LocalDate targetDate, GoalStatus status, AuthorResponse setBy, Instant createdAt, Instant updatedAt, Instant closedAt, boolean canEdit, boolean canChangeStatus)`; `canEdit = canWrite && caller is author && status == ACTIVE`; `canChangeStatus = canWrite && status == ACTIVE`.
  - `SaveGoalRequest(@NotNull GoalType type, @Size(max=200, message="TOO_LONG") String description, BigDecimal startValue, BigDecimal targetValue, GoalUnit unit, LocalDate targetDate)`; blank description stored as null.
  - `CloseGoalRequest(@NotNull GoalStatus status)`.
  - Service: `list`, `create`, `update` (PUT), `close` (PATCH).
- Field codes: `description` → `DESCRIPTION_REQUIRED` for CUSTOM without text; `unit` → `UNIT_INCOMPLETE` unless `startValue`, `targetValue`, `unit` are all set or all null; values must be `> 0` and `≤ 99999.99` → `OUT_OF_RANGE`; `status` → `INVALID_STATUS_TRANSITION` for `ACTIVE`.
- Error codes: `GOAL_NOT_FOUND` ("Goal not found." / "Obiectivul nu a fost găsit."), `GOAL_CLOSED` ("This goal is closed and can no longer be changed." / "Obiectivul este închis și nu mai poate fi modificat.").

- [ ] **Step 1: Contract** (as Task 4, plus 409 `GOAL_CLOSED`).
- [ ] **Step 2: Write failing tests** in `GoalsTest`:
  - `createByClientAndCoach` → 201, `status` ACTIVE, `setBy` = caller, `closedAt` null.
  - `listOrder` → ACTIVE by `createdAt` desc, then closed by `closedAt` desc.
  - `onlyAuthorEdits` → non-author PUT → 403 `NOT_AUTHOR`; author PUT clears `targetDate` when null.
  - `eitherSideCloses` → coach closes client's goal `ACHIEVED` → 200, `closedAt` = test clock instant; `ABANDONED` also accepted on another goal.
  - `closedGoalIsFinal` → PUT or PATCH on closed goal → 409 `GOAL_CLOSED` (even for the author).
  - `reopenIsRejected` → PATCH `{status:"ACTIVE"}` on an active goal → 400 `INVALID_STATUS_TRANSITION`.
  - `customNeedsDescription` → `DESCRIPTION_REQUIRED`; `WEIGHT_LOSS` without description → 201.
  - `unitAllOrNothing` → values without unit → `UNIT_INCOMPLETE`; unit without values → `UNIT_INCOMPLETE`; all three → 201; none → 201.
  - `valueBounds` → 0 and 100000 → `OUT_OF_RANGE`.
  - `flags` → closed goal: `canEdit` and `canChangeStatus` false for everyone; PAUSED coach: false everywhere.
  - `newCoachSeesPreviousCoachGoals` → as Task 4, B can close, B PUT → 403.
  - `otherClientsGoalIs404`, `adminGets404`.
- [ ] **Step 3: Run** `./mvnw test -Dtest=GoalsTest` → FAIL.
- [ ] **Step 4: Implement.**
- [ ] **Step 5: Run full backend suite** `./mvnw test` → all green.
- [ ] **Step 6: Commit** `feat(backend): client goals`.

### Task 6: Flutter data layer, labels and errors

**Files:**
- Regenerate: `app/lib/core/api/generated/**`
- Create: `app/lib/features/client_profile/client_profile_repository.dart`
- Create: `app/lib/features/client_profile/profile_labels.dart`
- Modify: `app/lib/core/errors/error_messages.dart`, `app/lib/core/l10n/app_en.arb`, `app/lib/core/l10n/app_ro.arb`
- Test: `app/test/features/client_profile/client_profile_repository_test.dart`, `app/test/core/errors/…` (existing test that checks every `knownErrorCodes` entry has a message)

**Interfaces:**
- Produces:
  - `ClientProfileRepository` (`clientProfileRepositoryProvider`), every method wrapped in `apiCall`: `summary(String clientId) -> Future<ClientSummary>`; `profile(String clientId) -> Future<ClientProfile?>` (returns null on `ApiError` code `CLIENT_PROFILE_NOT_FOUND`, rethrows others); `saveProfile(String clientId, SaveClientProfileRequest)`; `healthNotes`, `createHealthNote`, `updateHealthNote`, `setHealthNoteActive(String clientId, String id, bool active)`; `goals`, `createGoal`, `updateGoal`, `closeGoal(String clientId, String id, CloseGoalRequestStatus status)`.
  - Providers (autoDispose family by `clientId`, `retry: (_, _) => null` like `clientListProvider`): `clientSummaryProvider`, `clientProfileProvider`, `healthNotesProvider`, `goalsProvider`.
  - `profile_labels.dart`: `String sexLabel(AppLocalizations, …)`, and the same for activity level, BMR formula, diet, note type, goal type, goal unit, goal status — one switch per enum over the generated enum type.
- Error codes added to `knownErrorCodes` and `fieldErrorMessage`: `CLIENT_PROFILE_NOT_FOUND`, `BMR_FORMULA_COACH_ONLY`, `NOT_AUTHOR`, `HEALTH_NOTE_NOT_FOUND`, `GOAL_NOT_FOUND`, `GOAL_CLOSED`, `OUT_OF_RANGE`, `IN_FUTURE`, `UNIT_INCOMPLETE`, `DESCRIPTION_REQUIRED`, `INVALID_STATUS_TRANSITION`.

- [ ] **Step 1: Regenerate** `cd app && dart run swagger_parser && dart run build_runner build -d` → generated methods `getClientSummary`, `getClientProfile`, `saveClientProfile`, `listHealthNotes`, `createHealthNote`, `updateHealthNote`, `changeHealthNoteActive`, `listGoals`, `createGoal`, `updateGoal`, `closeGoal` exist (these are the `operationId`s to use in Tasks 3–5).
- [ ] **Step 2: Write failing test** `profile returns null when not completed` (FakeApi GET `/clients/c1/profile` → 404 `CLIENT_PROFILE_NOT_FOUND` → `null`) and `profile rethrows other errors` (404 `CLIENT_NOT_FOUND` → throws `ApiError` with that code).
- [ ] **Step 3: Run** `flutter test test/features/client_profile` → FAIL.
- [ ] **Step 4: Implement** repository, providers, labels, arb strings (en + ro for every enum value and error), error codes.
- [ ] **Step 5: Run** `flutter analyze && flutter test` → clean / green.
- [ ] **Step 6: Commit** `feat(app): client profile data layer, labels and error messages`.

### Task 7: Client profile page shell and profile section (coach route)

**Files:**
- Create: `app/lib/features/client_profile/client_profile_page.dart`, `profile_section.dart`, `profile_form_dialog.dart`, `section_card.dart`
- Modify: `app/lib/core/routing/router.dart` (route `/coach/clients/:clientId` inside the coach `ShellRoute`; `Routes.coachClient(String id)`; path matching in `_known` / guards)
- Modify: `app/lib/features/coach/clients/clients_page.dart` (ACTIVE and PAUSED rows `onTap` → `context.go(Routes.coachClient(id))`)
- Test: `app/test/features/client_profile/profile_section_test.dart`, `app/test/features/coach/clients_page_test.dart`

**Interfaces:**
- Consumes: Task 6 providers and repository.
- Produces: `ClientProfilePage({required String clientId})`; `SectionCard({required String title, Widget? action, required Widget child})` with built-in loading / error + Retry rendering via a helper `SectionCard.async<T>(AsyncValue<T>, …)`; used by Tasks 8–9. `ProfileFormDialog.show(context, {required String clientId, ClientProfile? initial, required bool isCoach}) -> Future<bool>` (true when saved).

- [ ] **Step 1: Write failing widget tests** (FakeApi + `pumpCoach`):
  - `active and paused rows open the client page; invited and ended rows do not`.
  - `header shows the client name and a read-only badge when paused`.
  - `profile not completed shows Complete profile for an active coach and no button when paused`.
  - `completed profile shows values and Edit`.
  - `coach form shows the BMR formula field` (client variant tested in Task 9).
  - `saving sends PUT and reloads the section`.
  - `server field error is shown under the field` (400 `OUT_OF_RANGE` on `heightCm`).
  - `comma decimal is accepted` ("172,5" → body `heightCm: 172.5`).
  - `write after access lost shows client not found` (PUT → 404 `CLIENT_NOT_FOUND` → dialog shows the localized message).
  - `one failing section does not hide the others` (goals 500, profile 200 → profile visible, goals shows Retry).
- [ ] **Step 2: Run** `flutter test test/features/client_profile test/features/coach` → FAIL.
- [ ] **Step 3: Implement.** Birth date via `showDatePicker`; enum fields as dropdowns using `profile_labels.dart`; client-side checks mirror the server ranges so most errors never reach the API.
- [ ] **Step 4: Run** `flutter analyze && flutter test` → clean / green.
- [ ] **Step 5: Commit** `feat(app): client page with profile section for coaches`.

### Task 8: Health notes and goals sections

**Files:**
- Create: `app/lib/features/client_profile/health_notes_section.dart`, `health_note_form_dialog.dart`, `goals_section.dart`, `goal_form_dialog.dart`
- Modify: `client_profile_page.dart`
- Test: `app/test/features/client_profile/health_notes_section_test.dart`, `goals_section_test.dart`

**Interfaces:**
- Consumes: `SectionCard` (Task 7), Task 6 repository/providers; `ConfirmDialog` from `features/coach/clients/confirm_dialog.dart` (move it to `app/lib/core/widgets/confirm_dialog.dart` in this task since two features now use it; update the import in `clients_page.dart`).
- Produces: nothing new for later tasks.

- [ ] **Step 1: Write failing widget tests:**
  - Notes: `list shows author and role` ("Ana Pop · Coach"); `inactive notes are muted and listed last` (order from server kept); `buttons follow canEdit / canChangeStatus / canWrite`; `add sends POST and reloads`; `edit sends PUT with cleared since date`; `mark inactive sends PATCH active false`; `deleted author shows "Former user"`.
  - Goals: `values render with unit` ("80 kg → 72 kg"); `custom goal shows its description`; `close asks for confirmation and sends PATCH ACHIEVED`; `cancel in the confirmation sends nothing`; `close button is disabled while saving`; `GOAL_CLOSED reloads the section and shows the message`; `form requires description for custom` and `form requires all of start, target, unit or none`.
- [ ] **Step 2: Run** `flutter test test/features/client_profile` → FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** `flutter analyze && flutter test` → clean / green.
- [ ] **Step 5: Commit** `feat(app): health notes and goals on the client page`.

### Task 9: Client's own profile and home card

**Files:**
- Modify: `app/lib/core/routing/router.dart` (`Routes.profile = '/profile'`, CLIENT only: coach → `/coach/clients`, admin → `/home`; add to `_signedInOnly` and `_known`)
- Modify: `app/lib/features/home/home_page.dart` (client: card **Complete your profile** when `clientProfileProvider(user.id)` is null, else a **My profile** link; admin unchanged)
- Test: `app/test/features/home/home_page_test.dart`, `app/test/core/routing/…` (existing router test file), `app/test/features/client_profile/client_own_profile_test.dart`

**Interfaces:**
- Consumes: `ClientProfilePage(clientId: user.id)`, `clientProfileProvider`.

- [ ] **Step 1: Write failing tests:** `client home shows Complete your profile until the profile exists`; `client home shows My profile link once completed`; `admin home shows neither`; `/profile redirects coach and admin`; `client form hides the BMR formula field`; `client can add a goal and close a goal set by the coach`.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** `flutter analyze && flutter test` → clean / green.
- [ ] **Step 5: Commit** `feat(app): client's own profile page and home prompt`.

### Task 10: Verification and browser check

**Files:**
- Modify: this plan (Progress and Verification notes)

- [ ] **Step 1:** `cd backend && ./mvnw test` → 0 failures; `cd app && flutter analyze && flutter test` → clean / green. Record counts.
- [ ] **Step 2:** Start `docker compose up -d`, backend (`local` profile; Flyway reports "now at version v6") and Flutter web on :5173.
- [x] **Step 3: Browser check by Adrian:** coach opens an ACTIVE client → completes profile incl. BMR formula, adds a note and a goal; client logs in → home card → My profile → edits profile (no BMR field), closes the coach's goal, adds a note; coach pauses the client → page read-only; RO and EN; 390 px width.
- [ ] **Step 4: Commit** `docs: client profile verification notes`.

## Progress

| Task | Status |
|---|---|
| A1 | adopted (PUT author edit / PATCH status only) |
| 1–9 | done, each reviewed (Task 4: one fix round) |
| Final review | With fixes: 4 important + 8 minor fixed in one wave, re-review clean |
| 10 | suites green; browser check by Adrian passed (2026-10-19) |

## Verification notes (2026-10-18)

- Backend `./mvnw test`: 288 tests, 0 failures, 0 errors.
- Flutter `flutter analyze`: no issues; `flutter test`: 318 passed.
- Local run: separate database `anafitlab_profile` (the main checkout's `anafitlab` DB holds the exercise branch's V4/V5); Flyway "now at version v6"; backend :8080, Flutter web :5173.
- Browser check (2026-10-19): passed. Adrian checked invite and client signup, the client filling the profile, the coach seeing and editing it incl. the BMR formula, notes and goals for both roles, pausing (read-only), RO/EN and narrow width.

## Decisions taken during execution

- A1: PUT (author full edit) + PATCH (status only) for notes and goals.
- Check order: single-field bean validation → access 404 → entry 404 → 409 → 403 NOT_AUTHOR → cross-field validation.
- Age: accepted from today − 100 years to today − 14 years, both inclusive; "today" (also for `sinceDate`) is the client's own date in their `app_user.timezone`.
- Description lengths are measured after trimming; goal values and height are rounded (2 / 1 decimals) before validation and storage.
- Dates sent by the generated client as ISO date-time are accepted (pinned by tests).
