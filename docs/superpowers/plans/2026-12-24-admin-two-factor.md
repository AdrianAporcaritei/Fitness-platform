# Two-Factor Login for the Admin — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** An admin can protect their sign-in with codes from an authenticator app, and neither the password nor the mailbox alone is enough to get in.

**Architecture:** `auth/service/TwoFactorService` owns the state and is the only place that checks a code; login, password reset and the admin endpoints all call it. The code algorithm and the cryptography are small stateless classes using the JDK only. The app adds a shared code step to the sign-in and reset pages and a Security page to `/admin`.

**Tech Stack:** Java 21, Spring Boot 4.1.1, PostgreSQL 17, Flyway; Flutter web, Riverpod, go_router. One new app dependency: `qr: ^4.0.1` (computes the QR code's squares; we paint them). No new backend dependency.

**Spec:** `docs/superpowers/specs/2026-12-24-admin-two-factor-design.md`

## Global Constraints

- Work in `.claude/worktrees/admin`, branch `feature/admin-two-factor`. Do not merge, push, release or contact a server.
- Change `docs/api/openapi.yaml` before the endpoint, only for what the task implements (`OpenApiContractCoverageTest`). Then regenerate the client and commit it.
- One new migration, `V30__two_factor.sql`. Never edit V1–V29.
- TOTP: SHA-1, 6 digits, 30 s, ±1 period, each code once. Backup codes: 10, `XXXXX-XXXXX`, each once.
- Limit: 5 wrong codes per account in 15 minutes, shared by every action.
- `TWO_FACTOR_REQUIRED` is 403; `INVALID_TWO_FACTOR_CODE` is 400; never 401.
- Never log, audit or email a key, a code or a backup code. DTOs holding them override `toString` to leave them out.
- Every UI string in `app_en.arb` and `app_ro.arb`; every new error code in `messages.properties`, `messages_ro.properties`, `error_messages.dart` and both arb files. Never hand-edit generated files.
- Accounts without two-factor behave exactly as before: the existing login and reset tests pass unchanged.
- Commit messages end with `Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>`.

## Review Focus

1. **The same code sent twice at once** (double click, two tabs): one succeeds. → Task 2
2. **Reset link opened without the phone at hand:** nothing changes and the link still works later. → Task 3
3. **Leading zeros, and codes pasted with spaces** (`012 345`): accepted. → Tasks 1, 4
4. **Page closed after scanning, before confirming:** sign-in still works without a code, and setup can start again. → Tasks 2, 3
5. **The password changed elsewhere between the two sign-in steps:** back to the first step with the usual message. → Task 4

---

### Task 1: Codes and cryptography

**Files:**
- Create in `backend/src/main/java/com/anafitlab/backend/auth/`: `util/Totp.java`, `util/Base32.java`, `util/BackupCodes.java`, `service/TwoFactorCrypto.java`, `config/TwoFactorProperties.java`
- Modify: `application-local.properties`, `application-prod.properties`, `application-test.properties`, `deploy/compose.yml`, `deploy/.env.example`, `deploy/rehearsal/run.sh`
- Test: `backend/src/test/java/com/anafitlab/backend/auth/TotpTest.java`, `BackupCodesTest.java`, `TwoFactorCryptoTest.java`

**Interfaces — produces:**
- `Totp`: `static byte[] newSecret()` (20 random bytes), `static String code(byte[] secret, long step)`, `static long step(Instant now)`, `static OptionalLong matchingStep(byte[] secret, String code, Instant now)` (constant-time comparison), `static String uri(byte[] secret, String email)`
- `Base32`: `static String encode(byte[])`, RFC 4648 without padding
- `BackupCodes`: `static List<String> generate()`, `static String normalize(String)`
- `TwoFactorCrypto`: `String encrypt(byte[] secret, UUID userId)`, `byte[] decrypt(String stored, UUID userId)`, `String hashBackupCode(String normalized)`
- `TwoFactorProperties(String key)` for `app.two-factor`

- [ ] **Step 1: Write the failing tests**

```java
// TotpTest — RFC 6238 appendix B, secret "12345678901234567890", last 6 digits
@ParameterizedTest @CsvSource({"59,287082", "1111111109,081804", "1111111111,050471", "1234567890,005924", "2000000000,279037"})
void rfcVectors(long epochSecond, String code)
@Test void acceptsThePreviousAndNextPeriodOnly()      // steps -1, 0, +1 match and return their own step; -2 and +2 do not
@Test void ignoresSpaces()                            // "287 082"
@Test void rejectsAnythingButSixDigits()              // null, "", "12345", "1234567", "28708a", non-ASCII digits
@Test void uriNamesTheAppAndTheAccount()              // otpauth://totp/Ana%20Fit%20Lab:a%2Bb%40x.test?secret=…&issuer=Ana%20Fit%20Lab
// BackupCodesTest
@Test void tenDistinctCodesInTheFormat()              // [0-9A-HJKMNP-TV-Z]{5}-[same]{5}
@Test void normalizesLooseTyping()                    // " o1il2-abcde " → "01112ABCDE"
// TwoFactorCryptoTest
@Test void roundTrip()
@Test void encryptingTwiceDiffers()
@Test void anotherUserOrKeyOrAChangedByteCannotDecrypt()   // each throws IllegalStateException
@Test void backupHashDependsOnTheKey()                // 64 hex characters
@Test void refusesAMissingOrShortKey()                // null, blank, 31 bytes → IllegalStateException naming app.two-factor.key
```

- [ ] **Step 2: Run them, expect compile failures.** `./mvnw test -Dtest='TotpTest,BackupCodesTest,TwoFactorCryptoTest'`
- [ ] **Step 3: Implement.** Derive two 32-byte keys from the configured one with HMAC-SHA256 over `"totp-secret-v1"` and `"backup-code-v1"`. AES/GCM/NoPadding, random 12-byte nonce first, 128-bit tag, user id as additional data.
- [ ] **Step 4: Configuration.** `app.two-factor.key` = `${TWO_FACTOR_KEY}` in prod, fixed development values in local and test, handled like `app.jwt.secret`. `compose.yml`: `TWO_FACTOR_KEY: ${TWO_FACTOR_KEY:?}`. `.env.example`: explain `openssl rand -hex 48` and that it must be kept. `run.sh`: add it to a new `.env`, and append it to an existing one that lacks it.
- [ ] **Step 5: Run the tests again, expect them to pass.**
- [ ] **Step 6: Commit** `feat(auth): authenticator codes and their encryption`

### Task 2: State and admin endpoints

**Files:**
- Create: `backend/src/main/resources/db/migration/V30__two_factor.sql`; in `auth/`: `entity/UserTwoFactor.java`, `entity/TwoFactorBackupCode.java`, `repository/UserTwoFactorRepository.java`, `repository/TwoFactorBackupCodeRepository.java`, `service/TwoFactorService.java`; `admin/controller/AdminTwoFactorController.java`; DTOs `admin/dto/TwoFactorStatus`, `TwoFactorSetupRequest`, `TwoFactorSetup`, `TwoFactorConfirmRequest`, `TwoFactorActionRequest`, `BackupCodeList`
- Modify: `docs/api/openapi.yaml`, `RateLimitProperties` (rule `twoFactor`, 5 per 15 min), `AccountEmails`, `messages*.properties`, `docs/domain-model.md` (tables, decision #63, v0.38), `CLAUDE.md` (one line on the rule)
- Test: `backend/src/test/java/com/anafitlab/backend/admin/AdminTwoFactorTest.java`

**Interfaces:**
- Consumes: Task 1; `RefreshTokenService.revokeAllExceptFamilyOf(UUID, String)`; the password check in `AccountDeletionService.requirePassword`, moved to a shared `auth/service/PasswordCheck.require(AppUser, String)` that `AccountDeletionService` and `AccountService.changePassword` then use too.
- Produces: `TwoFactorService.requireCode(AppUser user, String code)`: returns at once if two-factor is off; 403 `TWO_FACTOR_REQUIRED` for a null or blank code; 429; 400 `INVALID_TWO_FACTOR_CODE`; otherwise uses the code up. It joins the caller's transaction and locks the `user_two_factor` row `FOR UPDATE`.

- [ ] **Step 1: Contract.** Add the five `/admin/two-factor…` operations and their schemas.
- [ ] **Step 2: Write the failing tests**

```java
@Test void offByDefault()                               // {enabled:false, backupCodesLeft:0}
@Test void setupNeedsThePassword()                      // 400 INVALID_CURRENT_PASSWORD, no row
@Test void confirmTurnsItOnAndReturnsTenCodes()         // enabled, 10 left; email sent; audit TWO_FACTOR_ON
@Test void unconfirmedSetupChangesNothing()             // status still off; login without a code is 200
@Test void startingAgainReplacesTheKey()                // the first key's code → 400
@Test void confirmKeepsOnlyThisSession()                // another refresh token → 401, the given one → 200
@Test void confirmWithoutSetupIs409()                   // TWO_FACTOR_NOT_STARTED
@Test void setupAndConfirmWhileOnAre409()               // TWO_FACTOR_ALREADY_ON, key unchanged
@Test void newBackupCodesReplaceTheOldOnes()            // an old one → 400, 10 left, audit
@Test void disableNeedsPasswordAndCode()                // each missing or wrong → 400/403, still on
@Test void disableRemovesEverything()                   // both tables empty, email, audit TWO_FACTOR_OFF
@Test void disableAcceptsABackupCode()
@Test void aCodeWorksOnce()                             // same code twice → 400; the next period → OK
@Test void theSameCodeAtOnceSucceedsOnce()              // two threads → one 204, one 400 or 409
@Test void sixthWrongCodeIs429()                        // and a right one is then 429 too, until 15 minutes pass
@Test void nothingSecretIsStoredOrAudited()             // neither key nor codes appear in the tables or audit details
@Test void onlyAdmins()                                 // each endpoint: no token 401, COACH 403, CLIENT 403
```

- [ ] **Step 3: Run, expect failures; implement; run again, expect them to pass,** with `AccountDeletionTest`, `AdminDeleteClientTest`, `UserForeignKeyGuardTest` and `OpenApiContractCoverageTest`. A wrong code must not roll back anything it needs: attempts are counted in the in-memory `RateLimiter`, before the check.
- [ ] **Step 4: Commit** `feat(admin): turn two-factor login on and off`

### Task 3: Sign-in and password reset ask for the code

**Files:**
- Modify: `docs/api/openapi.yaml`, `auth/dto/LoginRequest.java`, `auth/dto/PasswordResetConfirmRequest.java` (both gain `@Size(max = 20) String code`, optional), `AuthService.authenticate`, `AccountService.confirmPasswordReset`, `AuthController`
- Test: `backend/src/test/java/com/anafitlab/backend/auth/TwoFactorLoginTest.java`

**Interfaces — consumes:** `TwoFactorService.requireCode`.

- [ ] **Step 1: Contract,** then the failing tests:

```java
@Test void loginWithoutACodeAsksForIt()                 // 403 TWO_FACTOR_REQUIRED; no refresh token, no LOGIN or LOGIN_FAILED row, last_login_at unchanged
@Test void loginWithTheCodeSignsIn()
@Test void loginWithABackupCodeWorksOnce()
@Test void wrongPasswordNeverMentionsTwoFactor()        // with and without a code → 401 INVALID_CREDENTIALS
@Test void wrongCodeIsAuditedAndLimited()               // LOGIN_FAILED INVALID_TWO_FACTOR_CODE; sixth → 429
@Test void askingForTheCodeCostsNoAttempt()             // 10 times without a code, then with it → 200
@Test void suspendedIsToldSoFirst()                     // 403 ACCOUNT_SUSPENDED
@Test void aCoachIsNotAsked()
@Test void resetWithoutACodeChangesNothing()            // 403; the old password works; the same link with a code → 200
@Test void resetWithAWrongCodeChangesNothing()          // 400; the link still works
@Test void anExistingSessionKeepsRefreshing()           // POST /auth/refresh needs no code
```

- [ ] **Step 2: Run, expect failures; implement.** Login: after the suspended check, before `setLastLoginAt`; a wrong code becomes a `LoginRejected`, a missing one does not. Reset: after the suspended check and before anything is changed; the exception rolls back the consumed link.
- [ ] **Step 3: Run,** with `CoachSignupAndLoginTest`, `PasswordResetTest`, `SuspensionTest`: these must pass unchanged. **Commit** `feat(auth): ask for the second step at sign-in and password reset`

### Task 4: App — code step at sign-in and reset

**Files:**
- Create: `app/lib/features/auth/two_factor/code_step.dart`
- Modify: `core/auth/auth_controller.dart` (`login(String email, String password, {String? code})`, `confirmPasswordReset(String token, String newPassword, {String? code})`), `features/auth/login/login_page.dart`, `features/auth/password_reset/reset_password_page.dart`, `error_messages.dart`, both arb files
- Test: `app/test/features/auth/two_factor_login_test.dart`; extend `password_reset_test.dart`

**Interfaces — produces:** `CodeStep({required Future<void> Function(String code) onSubmit, required VoidCallback onBack})`: shows its own errors, disables itself while sending, offers "Use a backup code" (numeric keyboard and `AutofillHints.oneTimeCode` for app codes, text keyboard for backup codes).

- [ ] **Step 1: Write the failing tests:** the code step appears only on `TWO_FACTOR_REQUIRED`; the second request carries email, password and code, and lands on `/admin`, or on `from`; `012 345` is sent as `012345`; a wrong code keeps the step and shows the message; `INVALID_CREDENTIALS` in the second step returns to the first with its message; Back returns with the email kept and the password empty; a double tap sends once; a backup code is sent as typed; 360 px has no overflow; the reset page does the same with its link token.
- [ ] **Step 2: Run, expect failures; implement; run again with all of `test/features/auth`.**
- [ ] **Step 3: Commit** `feat(app): second step at sign-in and password reset`

### Task 5: App — Security page

**Files:**
- Create: `app/lib/features/admin/admin_security_page.dart`, `admin_two_factor_setup_dialog.dart`, `core/widgets/qr_code.dart`
- Modify: `app/pubspec.yaml` (`qr: ^4.0.1`), `CLAUDE.md` (dependency list), `admin_repository.dart`, `admin_shell.dart`, `admin_overview_page.dart`, `core/routing/router.dart` (`Routes.adminSecurity = '/admin/security'`), both arb files
- Test: `app/test/features/admin/admin_security_page_test.dart`, `app/test/core/widgets/qr_code_test.dart`; extend `admin_shell_test.dart`, `admin_overview_page_test.dart`, `router_test.dart`

**Interfaces — produces:** `adminTwoFactorProvider` (`FutureProvider.autoDispose<TwoFactorStatus>`), `QrCode({required String data, double size = 200})`: dark squares on white with a 4-square margin, labelled for screen readers.

- [ ] **Step 1: Write the failing tests:** off → Turn on; the dialog's four steps with the exact requests; a wrong password and a wrong code stay in their step; the key is also shown as text with Copy; the backup codes step cannot be closed by Escape, Back or outside, and Close needs the checkbox; afterwards the page shows it on with 10 codes left; on → New backup codes and Turn off, each with password and code; three or fewer codes left shows a warning; the Overview reminder appears only when it is off and links here, and an error loading the state hides it; the page is for admins only; 360 px has no overflow; `QrCode` paints the same squares as the `qr` package gives for a known text.
- [ ] **Step 2: Run, expect failures; implement; run again with all of `test/features/admin` and `test/core`.**
- [ ] **Step 3: Commit** `feat(app): security page for the admin`

### Task 6: Recovery command and runbook

**Files:**
- Create: `deploy/reset-two-factor.sh`, `deploy/reset-two-factor.sql` (same shape and quoting as `make-admin.sh`)
- Modify: `docs/deployment.md` (the new secret in setup, restore and operations; recovery), `docs/superpowers/specs/2026-12-23-admin-design.md` (two-factor is no longer out of scope)
- Test: `backend/src/test/java/com/anafitlab/backend/admin/ResetTwoFactorScriptTest.java`

- [ ] **Step 1: Write the failing tests:** removes both tables' rows for that account only, revokes its refresh tokens, writes one audit row without an actor (`TWO_FACTOR_OFF`), after which sign-in needs no code; refuses an unknown email and an account with it off, changing nothing.
- [ ] **Step 2: Implement, run, commit** `feat(deploy): turn off two-factor for a locked-out admin`

### Task 7: Whole-system check

- [ ] **Step 1:** Full backend suite, `flutter analyze`, full app suite.
- [ ] **Step 2:** Production images on a separate local stack, upgraded from `5ede326b19e4` (V29). Without `TWO_FACTOR_KEY` the start must fail with a clear message while the old version keeps running.
- [ ] **Step 3:** Browser check in Romanian and English, 1280 and 360 px. Read the QR code from a screenshot with an independent decoder and generate codes with an independent TOTP tool, so a mistake shared by our code and its tests is caught. Turn on, sign out, sign in with a code and with a backup code, reset the password with and without a code, turn off, run the recovery command. A coach's and a client's sign-in are unchanged.
- [ ] **Step 4:** Add "Verification notes" to the spec and commit. Merging, the new secret on the server and the release each wait for the user's go-ahead.
