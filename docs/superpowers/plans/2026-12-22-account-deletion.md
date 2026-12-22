# Client Account Deletion Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A CLIENT deletes their own account with `DELETE /me` (password-confirmed); every row about them goes in one transaction, stale tokens and sockets stop working at once, and the coach's Messages page drops the conversation live.

**Architecture:** `AccountDeletionService` (auth) deletes the used invites, clears audit IPs and deletes `app_user`; the existing FK cascades do the rest, and a schema guard test keeps it that way. After commit an `AccountDeleted` event feeds three listeners: `DeletedUsers` (JWT validator rejects the user's tokens on REST and STOMP), `StompSessionExpiry.closeForUser`, and `ChatEvents` (`CONVERSATION_DELETED` to the coach).

**Tech Stack:** Spring Boot 4.1.1 / Java 21 / PostgreSQL / Testcontainers; Flutter + Riverpod + go_router; generated retrofit client.

**Spec:** `docs/superpowers/specs/2026-12-22-account-deletion-design.md`

## Global Constraints

- Branch `feature/account-deletion`. Define `DELETE /me` in `docs/api/openapi.yaml` before implementing it.
- No migration is needed and none may change an applied one. No new dependencies (backend or app).
- Error codes: `INVALID_CURRENT_PASSWORD` (400), `ACCOUNT_DELETION_NOT_ALLOWED` (403), field error `password` `REQUIRED`; 429 from the shared login bucket `AuthService.LOGIN_EMAIL_BUCKET` with `limits.loginEmail()`, exactly as `AccountService.changePassword`.
- Every new backend error code gets `error.<CODE>` in `messages.properties` and `messages_ro.properties`; every new app string goes in `app_en.arb` and `app_ro.arb`; generated files (`app/lib/core/api/generated/`, `app_localizations*.dart`) are regenerated, never hand-edited.
- Chat event JSON: `{"type":"CONVERSATION_DELETED","conversationId":"<uuid>"}`, to the coach only.
- Deviation from the spec, decided while planning (tell the user): (a) the stale-token check is a JWT **validator** on the shared `JwtDecoder` instead of the authentication converter, so REST and STOMP CONNECT are covered by one check; (b) instead of a new `/account-deleted` route, the app signs out with a new `SignedOutReason.accountDeleted` and the login page shows a confirmation banner (same pattern as `suspended`).

## Review Focus

1. A client whose coach relationship is `ENDED` (or who never had one) deletes: no `CONVERSATION_DELETED` push, no NPE, 204 — Task 3 `noCoachNoEvent`.
2. A client who had several relationships over time (one `ENDED`, one `ACTIVE`): all `coach_client` rows and all their messages go; only the current coach gets the event — Task 2 full-wipe seeds both.
3. The wrong password must leave everything intact including the email (no email sent) — Task 1 `wrongPasswordDeletesNothing` asserts no email.
4. Coach with the deleted conversation open on a narrow screen (`/coach/messages/<id>`) is sent back to the list, not left on an error pane — Task 5 `deletedOpenConversationNavigatesToList`.
5. Deletion while the client has an `IN_PROGRESS` workout (immutability must not block it) — Task 2 seeds one.

---

### Task 1: `DELETE /me` endpoint and deletion service

**Files:**
- Modify: `docs/api/openapi.yaml` (new `delete` under `/me`; schema `DeleteAccountRequest`; add the `CONVERSATION_DELETED` line to the chat events description near line 15)
- Create: `backend/src/main/java/com/anafitlab/backend/auth/dto/DeleteAccountRequest.java`
- Create: `backend/src/main/java/com/anafitlab/backend/auth/service/AccountDeletionService.java`
- Create: `backend/src/main/java/com/anafitlab/backend/auth/service/AccountDeleted.java`
- Modify: `backend/src/main/java/com/anafitlab/backend/auth/controller/AccountController.java`
- Modify: `backend/src/main/java/com/anafitlab/backend/auth/service/AccountEmails.java`
- Modify: `backend/src/main/resources/messages.properties`, `messages_ro.properties`
- Test: `backend/src/test/java/com/anafitlab/backend/auth/AccountDeletionTest.java`

**Interfaces:**
- Produces: `public record AccountDeleted(UUID userId, UUID coachId, UUID conversationId)` — `coachId`/`conversationId` null when the client had no `ACTIVE`/`PAUSED` relationship. Published inside the transaction with `ApplicationEventPublisher`; listeners use `@TransactionalEventListener(phase = AFTER_COMMIT)`.
- Produces: `AccountDeletionService.deleteClient(CurrentUser current, DeleteAccountRequest request): void`.
- Produces: `AccountEmails.sendAccountDeleted(AppUser user)`.

- [ ] **Step 1: Contract.** `DELETE /me`, `operationId: deleteMe`, `bearerAuth`, required body `DeleteAccountRequest { password: string, maxLength 200 }` (required). Responses: 204; 400 "Validation failed (REQUIRED, TOO_LONG), or INVALID_CURRENT_PASSWORD."; 401; 403 "ACCOUNT_DELETION_NOT_ALLOWED (the caller is a COACH or ADMIN)."; 429 "Too many wrong passwords (shares the login budget of 5 per email per 15 minutes)." Description: "Permanently deletes the client's account and all their data (domain model §8.2). The access token stops working at once." Chat events text: add `` `{"type": "CONVERSATION_DELETED", "conversationId": <uuid>}` goes to the coach when their client deletes their account.``

- [ ] **Step 2: Write the failing tests** in `AccountDeletionTest extends IntegrationTestBase` (MockMvc, `TestFixtures`, `RecordingEmailSender`, `JdbcTemplate`; fixtures create users with password `TestFixtures.PASSWORD`):
  - `deletesClientAndSendsEmail`: client with an ACTIVE link → `DELETE /api/v1/me` `{"password":<correct>}` → 204; `app_user` row gone; `coach_client` rows for the client = 0; `emails.lastTo(client email)` subject equals the `email.deleted.subject` text for the user's locale; body contains first name.
  - `wrongPasswordDeletesNothing`: 400, `code` = `INVALID_CURRENT_PASSWORD`; user still present; no email to that address.
  - `sixthWrongPasswordIs429`: five wrong → 400 each, sixth → 429.
  - `blankPasswordIsRequired`: `{"password":" "}` → 400, `errors[0].field` = `password`, `errors[0].code` = `REQUIRED`.
  - `coachAndAdminAreForbidden`: each → 403, `code` = `ACCOUNT_DELETION_NOT_ALLOWED`, user still present.
  - `noTokenIs401`.
  - `usedInviteDeletedOtherInvitesKept`: coach has a USED invite with `used_by_client_id` = client and a PENDING invite to the same email → after delete the USED row is gone, the PENDING row stays.
  - `auditRowsAnonymised`: insert audit rows with `JdbcTemplate` (`ip_address = '10.0.0.1'`): one with the client as actor, one as subject, plus one row for another user with an IP → after delete: client rows exist with null `actor_user_id`/`subject_user_id` and null `ip_address`; the other user's IP is unchanged.

- [ ] **Step 3: Run to see them fail.** `cd backend && ./mvnw test -Dtest=AccountDeletionTest` → FAIL (405/404 on `DELETE /me`).

- [ ] **Step 4: Implement.**
  - `DeleteAccountRequest(@NotBlank(message = "REQUIRED") @Size(max = 200, message = "TOO_LONG") String password)`.
  - Controller: `@DeleteMapping("/me")`, `@ResponseStatus(NO_CONTENT)`, `@Valid @RequestBody`, delegates.
  - Service `@Transactional`, in order: `accounts.require(current)` (CurrentUserAccounts → 401); role ≠ CLIENT → `ApiException(FORBIDDEN, "ACCOUNT_DELETION_NOT_ALLOWED")`; rate-limit hit / password check / refund exactly as `changePassword`; `emails.sendAccountDeleted(user)`; find current relationship with the existing `CoachClientRepository` query for the client's ACTIVE/PAUSED link; three statements through `JdbcTemplate` (or `@Modifying` native queries): delete used invites, clear audit IPs (`WHERE actor_user_id = ? OR subject_user_id = ?`), `DELETE FROM app_user WHERE id = ?`; publish `AccountDeleted`. Do not load other entities into the persistence context; if `AppUser` is managed, `entityManager.detach(user)` before the native delete.
  - `sendAccountDeleted`: keys `email.deleted.subject` / `email.deleted.body`, body argument `{0}` = first name, no link (add a second private publish variant or make the link optional).
  - Copy, en: subject `Your Ana Fit Lab account was deleted`; body `Hi {0},\n\nYour Ana Fit Lab account and all of its data have been permanently deleted, as you requested.\n\nIf you did not do this, reply to this email.` ro: subject `Contul tău Ana Fit Lab a fost șters`; body `Salut, {0},\n\nContul tău Ana Fit Lab și toate datele lui au fost șterse definitiv, la cererea ta.\n\nDacă nu ai făcut tu asta, răspunde la acest email.` Mind `MessageFormat` apostrophes (none here).
  - `error.ACCOUNT_DELETION_NOT_ALLOWED`: en `Only client accounts can be deleted for now.` ro `Deocamdată se pot șterge doar conturile de client.`

- [ ] **Step 5: Run.** `./mvnw test -Dtest='AccountDeletionTest,OpenApiContractCoverageTest,OpenApiContractServedTest'` → PASS.

- [ ] **Step 6: Commit** `feat(auth): DELETE /me deletes a client account`.

---

### Task 2: Full-wipe test and FK guard test

**Files:**
- Test: `backend/src/test/java/com/anafitlab/backend/auth/AccountDeletionWipeTest.java`
- Test: `backend/src/test/java/com/anafitlab/backend/UserForeignKeyGuardTest.java` (next to `SchemaConstraintsTest`)

**Interfaces:**
- Consumes: `DELETE /me` from Task 1.

- [ ] **Step 1: Write `AccountDeletionWipeTest.wipesEverythingAboutTheClient`.** Seed through the real endpoints where a fixture is not simpler, else `JdbcTemplate` inserts: coach C, client X, other client Y of C. For X: client profile, health note, goal, measurement (one by X, one by C), nutrition target + calculation, food diary + entry, a CLIENT food used in X's meal plan `meal_item` and `meal_item_ingredient`, an assigned meal plan (copy of a C template), an assigned workout plan (copy of a C template) with one COMPLETED workout + feedback and one IN_PROGRESS workout, a booking, weekly review, nutrition day review, an ENDED `coach_client` with a second coach D plus the ACTIVE one with C, messages both ways in both conversations, refresh token, action token, used invite, audit rows. Give Y one of each comparable row. Then `DELETE /me` as X → 204, and assert:
  - a helper `rowsReferencing(UUID id)` that, for every column of type `uuid` in schema `public` (from `information_schema.columns`), counts rows equal to X's id → total 0;
  - every row id seeded for X (collected during seeding per table) is gone;
  - C's templates, library workouts, recipes, foods are unchanged (counts before = after); Y's rows unchanged (counts before = after);
  - audit rows that referenced X still exist with null ids.
- [ ] **Step 2: Run it.** `./mvnw test -Dtest=AccountDeletionWipeTest` → expected PASS if the cascades are complete; if it fails, a table is missing a cascade: stop and report to the user (a fix needs a new migration and a domain-model note), do not patch with an explicit delete silently.
- [ ] **Step 3: Write `UserForeignKeyGuardTest.everyPathFromAppUserCascadesOrNulls`.** Query `pg_constraint` (`contype = 'f'`) with `confdeltype`. Start from `app_user`; a table is "owned" if it has an FK with `confdeltype = 'c'` to `app_user` or to an owned table (compute the closure). Fail for every FK whose referenced table is `app_user` or owned, whose `confdeltype` is not `c` (cascade) or `n` (set null), unless `table.column` is in `ALLOWED`, a `Map<String, String>` of reason strings. Seed `ALLOWED` with exactly the FKs the query reports today that reference shared library rows (expected: `recipe_ingredient.food_id`, `meal_item.food_id`, `meal_item.recipe_id`, `meal_item_ingredient.food_id`, `workout_exercise.exercise_id`), each with the reason "deferred reference; a client-owned target is only used inside that client's own cascading rows (§4 food rules)". Message on failure: `"<table>.<column> -> <target> is ON DELETE <x>; make it CASCADE or SET NULL (CLAUDE.md account deletion rule) or allowlist it with a reason"`.
- [ ] **Step 4: Run** `./mvnw test -Dtest=UserForeignKeyGuardTest` → PASS. Sanity check the guard: temporarily add `ALLOWED.remove` of one entry locally and see it fail, then restore.
- [ ] **Step 5: Commit** `test(auth): full account wipe and app_user FK guard`.

---

### Task 3: Stale tokens, socket close and the coach's live event

**Files:**
- Create: `backend/src/main/java/com/anafitlab/backend/common/security/DeletedUsers.java`
- Modify: `backend/src/main/java/com/anafitlab/backend/common/security/JwtConfig.java`
- Modify: `backend/src/main/java/com/anafitlab/backend/messaging/config/StompSessionExpiry.java`, `StompAuthInterceptor.java`
- Modify: `backend/src/main/java/com/anafitlab/backend/messaging/service/ChatEvents.java`, `messaging/dto/ChatEventPayload.java`
- Test: `backend/src/test/java/com/anafitlab/backend/common/security/DeletedUsersTest.java` (unit), extend `auth/AccountDeletionTest.java`, `messaging/ChatSocketTest.java`

**Interfaces:**
- Consumes: `AccountDeleted` (Task 1).
- Produces: `DeletedUsers.add(UUID)`, `boolean isDeleted(UUID)`, `void purgeExpired()` (`@Scheduled(fixedDelay = 60_000)`); constructor `(JwtProperties, Clock)`; entry kept until now + `accessTokenTtl`. Listens to `AccountDeleted` after commit and calls `add`.
- Produces: `StompSessionExpiry.closeForUser(UUID userId)`; `register(String sessionId, Instant expiresAt, UUID userId)` (signature change; update the one caller).
- Produces: `ChatEventPayload.ConversationDeletedEvent(String type, UUID conversationId)` with convenience constructor `(UUID conversationId)` → type `"CONVERSATION_DELETED"`.

- [ ] **Step 1: Failing tests.**
  - `DeletedUsersTest` (MutableClock, TTL 15 min): after `add(id)` → `isDeleted` true; at +15 min exactly → false; `purgeExpired` removes it (assert via `isDeleted` and an internal size accessor if package-private).
  - `AccountDeletionTest.staleAccessTokenIs401`: keep the bearer issued before deletion → `GET /me` 401 and `PATCH /me` 401 (not 500). `staleRefreshTokenFails`: log the client in first to get a refresh token, delete, `POST /auth/refresh` → 401 `INVALID_REFRESH_TOKEN` (or whatever the existing unknown-token code is).
  - `ChatSocketTest.deletingClientClosesTheirSessionAndNotifiesCoach`: connect client and coach (existing helpers), coach subscribed; client calls `DELETE /me` → client session receives ERROR with message `Account deleted`; coach receives JSON with `type` `CONVERSATION_DELETED` and the relationship id; a new CONNECT with the client's old token is refused.
  - `ChatSocketTest.noCoachNoEvent`: client whose only relationship is ENDED deletes → 204, coach socket receives nothing within the test's usual wait.
- [ ] **Step 2: Run** `./mvnw test -Dtest='DeletedUsersTest,AccountDeletionTest,ChatSocketTest'` → new tests FAIL.
- [ ] **Step 3: Implement.**
  - `JwtConfig.jwtDecoder` takes `DeletedUsers` and adds a validator to the `DelegatingOAuth2TokenValidator`: subject parsed as UUID and `isDeleted` → `OAuth2TokenValidatorResult.failure(new OAuth2Error("invalid_token", "Account deleted", null))`. REST then answers 401 through the existing entry point; STOMP CONNECT already rejects a `JwtException`.
  - `StompSessionExpiry`: keep `sessionId → (expiresAt, userId)`; `closeExpired` unchanged in behaviour; `closeForUser` removes and closes every session of that user with message `"Account deleted"` (generalise `close(sessionId)` to take the message). Add an `@TransactionalEventListener(AFTER_COMMIT)` on `AccountDeleted` calling `closeForUser`.
  - `ChatEvents.onAccountDeleted(AccountDeleted e)`: if `e.coachId() != null`, `push(e.coachId(), new ConversationDeletedEvent(e.conversationId()))`.
- [ ] **Step 4: Run** the three classes → PASS; then the whole suite `./mvnw test` → all green (record the count).
- [ ] **Step 5: Commit** `feat(auth): reject deleted users' tokens and close their chat sessions`.

---

### Task 4: App — delete account from the profile

**Files:**
- Modify (generated): `app/lib/core/api/generated/**` via `dart run swagger_parser && dart run build_runner build -d`
- Modify: `app/lib/core/auth/auth_state.dart` (`SignedOutReason.accountDeleted`), `app/lib/core/auth/auth_controller.dart`
- Modify: `app/lib/features/auth/login/login_page.dart`
- Create: `app/lib/features/client_profile/delete_account_dialog.dart` (holds `DeleteAccountSection` and `DeleteAccountDialog`)
- Modify: `app/lib/features/client_profile/client_own_profile_page.dart`, `client_profile_repository.dart`
- Modify: `app/lib/core/errors/error_messages.dart`, `app/lib/core/l10n/app_en.arb`, `app_ro.arb` (then `flutter gen-l10n` as the project does)
- Test: `app/test/features/client_profile/delete_account_dialog_test.dart`, `app/test/core/auth/auth_controller_test.dart`, `app/test/features/auth/...login page test` (whichever exists)

**Interfaces:**
- Produces: `AuthController.endAfterAccountDeletion(): Future<void>` — `_endLocally(SignedOutReason.accountDeleted)`, no `/auth/logout` call.
- Produces: `ClientProfileRepository.deleteAccount(String password): Future<void>` (calls generated `deleteMe`).

- [ ] **Step 1: Regenerate the client** and confirm `deleteMe(body: DeleteAccountRequest(password: …))` exists.
- [ ] **Step 2: Failing tests.**
  - `auth_controller_test`: `endAfterAccountDeletion` → state `SignedOut(reason: accountDeleted)`, token store cleared, fake API `logout` never called.
  - Login page: with `SignedOut(reason: accountDeleted)` shows `l.accountDeletedNotice` in a `NoticeBanner`.
  - `delete_account_dialog_test`: button "Delete permanently" disabled initially; disabled with only the box ticked; disabled with only a password; enabled with both. Repository throws `ApiError` `INVALID_CURRENT_PASSWORD` → `l.error_INVALID_CURRENT_PASSWORD` under the password field, dialog stays open. 429 → existing too-many-attempts text. Success → repository called with the typed password, then `endAfterAccountDeletion` called.
  - `client_own_profile_test`: the profile page shows the "Delete account" button; tapping it opens the dialog.
- [ ] **Step 3: Run** `cd app && flutter test test/features/client_profile test/core/auth test/features/auth` → FAIL.
- [ ] **Step 4: Implement.** Danger-zone card at the bottom of the client's own profile (reuse `SectionCard`; red button with `AppTokens` danger colour already used elsewhere). Dialog lists the deleted data as bullet lines, a password field (obscured, autofill current-password), a `CheckboxListTile`, Cancel and "Delete permanently". Add `ACCOUNT_DELETION_NOT_ALLOWED` to `error_messages.dart` both lists. Strings (en / ro):
  - `deleteAccountTitle`: Delete account / Șterge contul
  - `deleteAccountIntro`: Permanently delete your account and all your data. / Șterge definitiv contul și toate datele tale.
  - `deleteAccountListIntro`: This deletes: / Se șterg:
  - `deleteAccountListItems` (one key per line or one multi-line string): your profile and health notes; measurements; workouts and plans; meal plans and food diary; reviews from your coach; your chat with your coach, which also disappears for them / profilul și notele de sănătate; măsurătorile; antrenamentele și planurile; planurile alimentare și jurnalul; review-urile de la coach; conversația cu coach-ul, care dispare și pentru el
  - `deleteAccountIrreversible`: This can't be undone. / Acțiunea nu poate fi anulată.
  - `deleteAccountConfirmCheckbox`: I understand this can't be undone / Înțeleg că acțiunea nu poate fi anulată
  - `deleteAccountPasswordLabel`: Your password / Parola ta
  - `deleteAccountConfirmButton`: Delete permanently / Șterge definitiv
  - `accountDeletedNotice`: Your account and all your data were deleted. / Contul și toate datele tale au fost șterse.
  - `error_ACCOUNT_DELETION_NOT_ALLOWED`: as the backend text.
- [ ] **Step 5: Run** the tests → PASS; then `flutter test` and `flutter analyze` → clean (record the count).
- [ ] **Step 6: Commit** `feat(app): client can delete their account`.

---

### Task 5: App — coach drops a deleted conversation live

**Files:**
- Modify: `app/lib/features/messages/chat_socket.dart`, `chat_session.dart`
- Test: `app/test/features/messages/parse_chat_event_test.dart`, `chat_session_test.dart`

**Interfaces:**
- Produces: `final class ChatConversationDeletedEvent extends ChatEvent` (only `conversationId`).

- [ ] **Step 1: Failing tests.**
  - `parse_chat_event_test`: `{"type":"CONVERSATION_DELETED","conversationId":"c1"}` → `ChatConversationDeletedEvent` with `c1`.
  - `chat_session_test.deletedConversationRefreshesListAndBadge`: emitting the event invalidates `conversationsProvider` and `unreadMessageCountProvider` (use the test file's existing way of observing invalidation).
  - `chat_session_test.deletedOpenConversationNavigatesToList`: router at `/coach/messages/c1` (narrow) or `Routes.coachMessagesSelected('c1')` (wide) → after the event the location is `Routes.coachMessages`; at another conversation the location does not change.
- [ ] **Step 2: Run** `flutter test test/features/messages` → FAIL.
- [ ] **Step 3: Implement.** Parse the new type. In `ChatSession._onEvent`: `_refreshList()`, `invalidate(threadProvider(id))`, and if `ref.read(routerProvider).routerDelegate.currentConfiguration.uri` is that conversation (path `Routes.coachMessage(id)` or `Routes.coachMessagesSelected(id)`), `go(Routes.coachMessages)`.
- [ ] **Step 4: Run** → PASS; full `flutter test` → green.
- [ ] **Step 5: Commit** `feat(app): drop a deleted client's conversation live`.

---

### Task 6: Documentation

**Files:**
- Modify: `docs/domain-model.md` (§8.2, §9 new row #57, §11 item 4)
- Modify: `CLAUDE.md` (Rules)

- [ ] **Step 1: §8.2** in Romanian, matching what was built: client only; password + email; one transaction: delete used invites, clear `audit_log.ip_address`, delete `app_user`, everything else by `ON DELETE CASCADE` (or `SET NULL` for author columns), guarded by `UserForeignKeyGuardTest`; deleted users' tokens rejected until they expire (in memory) and their sockets closed; the coach gets only `CONVERSATION_DELETED`; step 3 (photo storage) comes with the photos slice; keep the backup note.
- [ ] **Step 2: Decision #57** row summarising spec decisions 1–10 (including the two planning deviations). §11 item 4: mark account deletion done (decision #57).
- [ ] **Step 3: CLAUDE.md** under Rules: `- Every new FK to \`app_user\` (directly or via a client-owned parent) is \`ON DELETE CASCADE\` or \`SET NULL\`; \`UserForeignKeyGuardTest\` enforces it.`
- [ ] **Step 4: Commit** `docs: account deletion in domain model and CLAUDE.md`.
