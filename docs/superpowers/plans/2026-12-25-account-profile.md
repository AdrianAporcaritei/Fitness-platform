# Account Profile Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A signed-in coach or client opens a profile page from their avatar and manages their avatar, name, email and password there.

**Architecture:** The account stores an avatar key; the app bundles the images and falls back to initials. An email change is an `EMAIL_CHANGE` action token that carries the new address, handled by a new `EmailChangeService` beside `AccountService`. The app adds one shared `UserAvatar` widget and one shared `AccountCard`, used by a new coach page and the existing client page.

**Tech Stack:** Java 21, Spring Boot 4.1.1, PostgreSQL, Flyway; Flutter web, Riverpod, go_router. No new dependencies.

**Spec:** `docs/superpowers/specs/2026-12-25-account-profile-design.md`

## Global Constraints

- Branch `feature/account-profile`. Do not merge, push, release or contact a server.
- Change `docs/api/openapi.yaml` before the endpoint, only for what the task implements (`OpenApiContractCoverageTest`). Then run `cd app && dart run swagger_parser && dart run build_runner build -d` and commit the generated client. New response fields are nullable and not in `required`.
- One new migration, `V31__account_profile.sql`. Never edit V1–V30. Later tasks do not change V31.
- Avatar key format: `^[a-z0-9_-]{1,40}$`.
- Email change link: 1 hour, single use. Limit: 3 confirmation emails per account per hour, requests and resends together.
- Never log or audit an email address or a token.
- Every UI string in `app_en.arb` and `app_ro.arb`; every new error code in `messages.properties`, `messages_ro.properties`, `error_messages.dart` and both arb files. Never hand-edit generated files.
- Existing tests pass unchanged, except where a task names the behaviour it changes.
- Commit messages end with `Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>`.

## Review Focus

1. **An old reset or verification email opened after the change:** it no longer works, so the old mailbox cannot take the account back. → Task 2
2. **The confirmation link opened in another browser, or in one signed in as someone else:** the change succeeds and the other account stays signed in. → Task 5
3. **The new address typed in capitals or with spaces around it, or the user's own current address:** normalized; the current address gives `EMAIL_UNCHANGED`. → Task 2
4. **Two requests at once** (double click): exactly one usable link remains. → Task 2
5. **An avatar key this app version does not know** (an old open tab after a release): initials, no error or broken image. → Task 3

---

### Task 1: Avatar in the backend

**Files** (backend paths under `backend/src/main/java/com/anafitlab/backend/`):
- Create: `backend/src/main/resources/db/migration/V31__account_profile.sql`
- Modify: `docs/domain-model.md` (`app_user`, `user_action_token`, decision #64), `docs/api/openapi.yaml`, `auth/entity/AppUser.java`, `auth/entity/UserActionToken.java`, `auth/entity/ActionTokenPurpose.java`, `auth/service/ActionTokenService.java` (TTL), `auth/dto/UserResponse.java`, `auth/dto/UpdateMeRequest.java`, `auth/service/AccountService.java`, `profile/dto/AuthorResponse.java`, `client/dto/` (`CoachClientResponse`, `MyCoachResponse`, client list item), `client/repository/ClientListQuery.java`, the `ClientSummaryResponse` DTO and service, `dashboard/` (`DashboardClientQuery`, `TodayWorkoutResponse`, `AttentionItemResponse`, `CoachDashboardService`), both `messages*.properties`
- Test: `auth/UpdateMeTest`, `SchemaConstraintsTest`, `client/CoachClientListTest`, `client/RelationshipsTest`, `profile/ClientSummaryTest`, `messaging/ConversationsTest`, `dashboard/CoachDashboardTest`

**Interfaces — produces:**
- `AppUser.getAvatar()/setAvatar(String)`; `UserActionToken.getNewEmail()/setNewEmail(String)`; `ActionTokenPurpose.EMAIL_CHANGE` (TTL 1 hour)
- API field `avatar: [string, 'null']` on `UserResponse`, `Author`, `CoachClientResponse`, `MyCoachResponse`, `ClientListItem`, `ClientSummary`, `AttentionItem`; `clientAvatar` on `TodayWorkout`; `avatar` (string) on `UpdateMeRequest`

- [ ] **Step 1: Update `docs/domain-model.md`** (in Romanian, like the rest): the two tables from the spec's "Data model" section, and decision #64 with the spec's 15 decisions.

- [ ] **Step 2: Write the migration**

```sql
-- Account profile (decision #64): a chosen avatar, and email changes confirmed from the new address.
ALTER TABLE app_user
    ADD COLUMN avatar varchar(40),
    ADD CONSTRAINT ck_app_user_avatar CHECK (avatar ~ '^[a-z0-9_-]{1,40}$');

ALTER TABLE user_action_token
    ADD COLUMN new_email varchar(320),
    DROP CONSTRAINT ck_user_action_token_purpose,
    ADD CONSTRAINT ck_user_action_token_purpose
        CHECK (purpose IN ('EMAIL_VERIFICATION', 'PASSWORD_RESET', 'EMAIL_CHANGE')),
    ADD CONSTRAINT ck_user_action_token_new_email_lower CHECK (new_email = lower(new_email)),
    ADD CONSTRAINT ck_user_action_token_new_email CHECK ((purpose = 'EMAIL_CHANGE') = (new_email IS NOT NULL));
```

- [ ] **Step 3: Write the failing tests**

```java
// UpdateMeTest
@Test void setsKeepsAndRemovesTheAvatar()   // "coach-bear" → 200 and in GET /me; {} and null keep it; "" → null
@ParameterizedTest @ValueSource(strings = {"Coach-Bear", "a b", "../x", "é", "<41 × a>"})
void rejectsABadAvatar(String avatar)       // 400, errors[0].field "avatar", code INVALID_AVATAR
@Test void loginReturnsTheAvatar()          // $.user.avatar
// SchemaConstraintsTest
@Test void actionTokenHasANewEmailExactlyForAnEmailChange()  // EMAIL_CHANGE without one, PASSWORD_RESET with one, upper case: all rejected
// The other tests: one each, with one person who has an avatar and one who does not (null)
CoachClientListTest.showsAvatars()          // ACTIVE and ENDED clients; an INVITED row is null
RelationshipsTest.showsTheOtherPersonsAvatar()   // both the coach's and the client's response
ClientSummaryTest.showsTheAvatar()
ConversationsTest.showsTheOtherPersonsAvatar()   // $[0].other.avatar, seen by coach and by client, also when ENDED
CoachDashboardTest.showsAvatars()           // today[].clientAvatar, attention[].avatar; null for an invitation
```

- [ ] **Step 4: Run them; expect failures**

Run: `cd backend && ./mvnw test -Dtest='UpdateMeTest,SchemaConstraintsTest,CoachClientListTest,RelationshipsTest,ClientSummaryTest,ConversationsTest,CoachDashboardTest'`

- [ ] **Step 5: Update `openapi.yaml`, then implement.** `UpdateMeRequest.avatar` takes `@Pattern(regexp = "^$|^[a-z0-9_-]{1,40}$", message = "INVALID_AVATAR")`; `AccountService.updateMe` stores `""` as null. `ClientListQuery`'s three queries form a `UNION ALL`, so all three select the column (`NULL::varchar AS avatar` for INVITED).

- [ ] **Step 6: Run the tests from step 4 again, then the full `./mvnw test`; expect PASS**

- [ ] **Step 7: Regenerate the client, run `cd app && flutter test`, expect PASS. Commit:** `feat(account): an avatar on the account, shown to the coach or client`

---

### Task 2: Changing the email in the backend

**Files:**
- Create in `auth/`: `service/EmailChangeService.java`, `controller/EmailChangeController.java`, `dto/ChangeEmailRequest.java`, `dto/ConfirmEmailChangeRequest.java`
- Modify: `docs/api/openapi.yaml`, `auth/service/ActionTokenService.java`, `auth/service/AccountEmails.java`, `auth/service/AccountService.java`, `auth/service/SessionFactory.java`, `auth/dto/UserResponse.java`, `auth/repository/UserActionTokenRepository.java`, `common/ratelimit/RateLimitProperties.java`, `common/security/SecurityConfig.java`, `common/security/ConsentInterceptor.java`, both `messages*.properties`
- Test: `auth/EmailChangeTest.java` (new), `auth/PasswordResetTest.java`, `auth/LegalConsentTest.java`

**Interfaces — produces:**
- `EmailChangeService`: `void request(CurrentUser, ChangeEmailRequest)`, `void resend(CurrentUser)`, `void cancel(CurrentUser)`, `void confirm(String token)`
- `ActionTokenService`: `String issueEmailChange(AppUser, String newEmail)`, `EmailChange consumeEmailChange(String raw)` with `record EmailChange(AppUser user, String newEmail)`, `Optional<String> pendingEmail(UUID userId)` (newest unused, unexpired), `void invalidate(UUID userId, ActionTokenPurpose purpose)`
- `AccountEmails`: `sendEmailChangeConfirmation(AppUser, String newEmail, String rawToken)` to the new address, link `/confirm-email-change?token=…`; `sendEmailChangeNotice(AppUser)` to the current one
- `RateLimitProperties.emailChange`: 3 per hour, bucket `email-change`, key = user id
- `UserResponse.pendingEmail` (nullable), filled wherever a `UserResponse` is built, sign-in and refresh included
- API operations `requestEmailChange`, `resendEmailChange`, `cancelEmailChange`, `confirmEmailChange`, with the paths, statuses and codes of the spec's API table

- [ ] **Step 1: Write the failing tests** (`EmailChangeTest`, users from `TestFixtures`)

```java
@Test void theOldEmailStaysUntilConfirmed()          // 204; GET /me: old email + pendingEmail; sign-in works with old, not new
@Test void sendsTheLinkToTheNewAddressAndANoticeToTheOld()  // the notice contains neither the new address nor a link
@Test void confirmingSwitchesTheEmail()              // 204 without a token header; sign-in works with new, not old; pendingEmail null; emailVerifiedAt set
@Test void confirmingEndsEverySession()              // refresh → 401
@Test void confirmingActivatesAPendingUser()
@Test void oldResetAndVerificationLinksStopWorking() // both issued before confirming → 400 INVALID_TOKEN afterwards
@Test void normalizesTheNewEmail()                   // "  New@X.Test " → new@x.test
@Test void refusesTheCurrentEmail()                  // also in capitals → 400 EMAIL_UNCHANGED
@Test void validates()                               // blank, malformed, missing password → 400
@Test void wrongPasswordChangesNothing()             // 400 INVALID_CURRENT_PASSWORD, no email; the sixth in 15 minutes → 429
@Test void refusesAnAddressInUse()                   // 409 EMAIL_TAKEN, no email
@Test void refusesAnAddressTakenMeanwhile()          // registered between request and confirm → 409; nothing changed; the token is not used up
@Test void aNewRequestReplacesTheOldLink()
@Test void twoRequestsAtOnceLeaveOneUsableLink()     // two threads, as in UserRegistrarRaceTest
@Test void resendReplacesTheLinkAndSendsNoNotice()   // nothing pending → 409 NO_PENDING_EMAIL_CHANGE
@Test void cancelStopsTheLink()                      // 204, also when nothing is pending
@Test void theLinkExpiresAfterOneHourAndWorksOnce()  // expired: pendingEmail is null too
@Test void limitsEmailsPerAccount()                  // request + 2 resends pass, the next request or resend → 429
@Test void suspendedAccountCannotConfirm()           // 403 ACCOUNT_SUSPENDED, email unchanged
@Test void adminIsRefused()                          // 403 on request, resend and cancel
@Test void requiresSignIn()                          // 401 on request, resend and cancel
@Test void auditsWithoutAddresses()                  // UPDATE / app_user, {"fields":["email"]}; no address in the row
// PasswordResetTest
@Test void changingThePasswordCancelsAnEmailChange()
@Test void resettingThePasswordCancelsAnEmailChange()
// LegalConsentTest: the three /me/email-change endpoints answer without the current consent
```

- [ ] **Step 2: Run them; expect failures**

Run: `cd backend && ./mvnw test -Dtest='EmailChangeTest,PasswordResetTest,LegalConsentTest'`

- [ ] **Step 3: Update `openapi.yaml`, then implement.** What the tests do not fix:
  - `request` and `resend` lock the user row (`findForUpdateById`) before issuing.
  - `request` order: password, `EMAIL_UNCHANGED`, rate limit, `EMAIL_TAKEN`, issue, two emails.
  - `invalidateUnused` and the refresh token revoke clear the persistence context, so save and flush the user first, as `confirmPasswordReset` does.
  - `confirm` relies on `uq_app_user_email` for a race and translates it as `UserRegistrar` does; share that translation instead of copying it.
  - `SecurityConfig`: `/auth/confirm-email-change` joins `PUBLIC`; `/me/email-change/**` is `hasAnyRole("COACH", "CLIENT")`. `ConsentInterceptor` excludes `/me/email-change/**`.

Email copy (Romanian follows the tone of the existing emails, without gendered forms):

| Key | English |
|---|---|
| `email.changeConfirm.subject` | Confirm your new Ana Fit Lab email address |
| `email.changeConfirm.body` | Hi {1}, / Confirm this address as the new email of your Ana Fit Lab account by opening this link: / {0} / The link is valid for 1 hour. Until then, you sign in with your old email. If you did not ask for this, you can ignore this email. |
| `email.changeNotice.subject` | A new email was requested for your Ana Fit Lab account |
| `email.changeNotice.body` | Hi {0}, / Someone who knows your password asked to change the email of your Ana Fit Lab account. It changes only once the new address is confirmed. / If this was not you, reset your password now from the sign-in page: this cancels the change. |

- [ ] **Step 4: Run the tests from step 2, then the full `./mvnw test`; expect PASS**

- [ ] **Step 5: Regenerate the client, run `flutter test`, commit:** `feat(account): change the email, confirmed from the new address`

---

### Task 3: Icons and the shared avatar in the app

**Files:**
- Create: `app/assets/avatars/<id>.webp` (24), `docs/design/avatars/` (SVGs, `avatars.json`, `brief.md`), `app/lib/core/avatars.dart`, `app/lib/core/widgets/user_avatar.dart`
- Modify: `app/pubspec.yaml`, both arb files, `features/coach/shell/coach_shell.dart`, `features/coach/clients/clients_page.dart`, `features/messages/conversation_list.dart`, `features/client_profile/client_profile_page.dart` (the coach's client page header), `features/coach/dashboard/attention_list.dart`, `features/coach/dashboard/today_strip.dart`, `app/test/support/fixtures.dart`
- Test: `app/test/core/avatars_test.dart`, `app/test/core/widgets/user_avatar_test.dart`, and the existing tests of the changed screens

**Interfaces — produces:**
- `const avatarKeys = <String>[…]` in the order of `avatars.json`; `String? avatarAsset(String? key)` (null for an unknown key); `String avatarLabel(AppLocalizations l, String key)`
- `UserAvatar({required String name, String? avatar, double radius = 18, Color? backgroundColor, Color? textColor})`: the image, or up to two initials taken from the words of `name` (split on spaces and hyphens). Its semantics are excluded, because the name is always written beside it.

- [ ] **Step 1: Place the files.** Copy `webp/*.webp` to `app/assets/avatars/`, and `svg/`, `avatars.json` and `brief.md` to `docs/design/avatars/`. Then **move** the supplied subfolders and the original json and brief to `/home/KravTechP/avatars-originals/`, outside the repository. Delete nothing of the user's except `*:Zone.Identifier` files. Check that `git status` shows only the 24 WebP files and `docs/design/avatars/`. Add `assets/avatars/` to `pubspec.yaml`.

- [ ] **Step 2: Write the failing tests**

```dart
// avatars_test.dart
test('the keys match the files in assets/avatars')          // both directions, read with dart:io
test('every key has an English and a Romanian label')       // non-empty and unique per language
test('every key has the format the server accepts')
// user_avatar_test.dart
testWidgets('shows the chosen icon')                         // AssetImage 'assets/avatars/coach-bear.webp'
testWidgets('shows initials without an avatar')              // 'Ana Pop' → AP; 'Ana-Maria Pop' → AM; '' → no crash
testWidgets('shows initials for an unknown avatar')          // 'not-shipped-yet'
testWidgets('says nothing to a screen reader')
```

Add one test to each changed screen's test file: an item with `avatar: 'coach-bear'` shows that image, and one without shows its initials. An invitation row and an ended conversation keep their current look.

- [ ] **Step 3: Run `cd app && flutter test test/core test/features/coach test/features/messages test/features/client_profile`; expect failures**

- [ ] **Step 4: Implement**, replacing the three hand-written initials circles with `UserAvatar`. Labels (arb keys `avatar_<id with _ for ->`):

| id | English | Romanian |
|---|---|---|
| mini-barbell | Mini barbell | Mini halteră |
| dumbbell-buddy | Dumbbell buddy | Ganteră prietenoasă |
| angry-kettlebell | Angry kettlebell | Kettlebell furios |
| barrel-lifter | Barrel lifter | Butoiaș la haltere |
| happy-plate | Happy weight plate | Disc de greutate vesel |
| cool-shaker | Cool shaker | Shaker cool |
| big-biceps | Big biceps | Biceps mare |
| boxing-glove | Boxing glove | Mănușă de box |
| strong-heart | Strong heart | Inimă puternică |
| speedy-sneaker | Speedy sneaker | Adidas rapid |
| sweat-drop | Proud sweat drop | Strop de sudoare mândru |
| full-battery | Full battery | Baterie plină |
| coach-whistle | Coach whistle | Fluier de antrenor |
| stopwatch | Stopwatch | Cronometru |
| coach-clipboard | Coach clipboard | Clipboard de antrenor |
| champion-trophy | Champion trophy | Trofeu de campion |
| gym-gorilla | Gym gorilla | Gorilă la sală |
| coach-bear | Coach bear | Urs antrenor |
| pull-up-cat | Pull-up cat | Pisică la tracțiuni |
| sleepy-sloth | Rest-day sloth | Leneș în zi de pauză |
| avocado-lifter | Avocado lifter | Avocado la haltere |
| power-egg | Power egg | Ou puternic |
| buff-broccoli | Buff broccoli | Broccoli musculos |
| cheat-day-donut | Cheat-day donut | Gogoașă de cheat day |

- [ ] **Step 5: Run the full `flutter test` and `flutter analyze`; expect PASS and no issues. Commit:** `feat(app): avatars in the sidebar, client list, conversations and dashboard`

---

### Task 4: Profile pages with avatar, name and password

**Files:**
- Create in `app/lib/features/account/`: `account_repository.dart`, `account_card.dart`, `avatar_picker_dialog.dart`, `name_dialog.dart`, `change_password_dialog.dart`, `coach_profile_page.dart`, `legal_section.dart` (moved from the private `_LegalSection` in `client_own_profile_page.dart`)
- Modify: `core/auth/auth_controller.dart`, `core/routing/router.dart`, `features/coach/shell/coach_shell.dart`, `features/client/client_shell.dart`, `features/client_profile/client_own_profile_page.dart`, `features/client_profile/client_profile_page.dart` (an optional `header` slot, like `footer`), both arb files
- Test: `app/test/features/account/account_card_test.dart`, `coach_profile_page_test.dart`; `core/routing/router_test.dart`, `coach_shell_test.dart`, `client_own_profile_test.dart`, the client shell test

**Interfaces:**
- Consumes: `UserAvatar`, `avatarKeys`, `avatarLabel` (Task 3); `AuthController.currentRefreshToken()`
- Produces: `AuthController.updateMe(UpdateMeRequest) → Future<void>` (replaces the signed-in user with the answer); `accountRepositoryProvider` with `changePassword({required String current, required String next})`; `AccountCard()` reading the user from `authControllerProvider`; `Routes.coachProfile = '/coach/profile'`

- [ ] **Step 1: Write the failing tests**

```dart
// account_card_test.dart
testWidgets('shows the avatar, name and email')
testWidgets('picks an avatar')                 // 24 icons with labels, the current one marked selected; PATCH {avatar: 'gym-gorilla'}; card updates
testWidgets('goes back to initials')           // PATCH {avatar: ''}
testWidgets('changes the name')                // both fields prefilled; blank refused without a request; saved trimmed
testWidgets('changes the password')            // sends current, new and this session's refresh token; success message; still signed in
testWidgets('checks the new password first')   // too short, or confirmation differs: no request
testWidgets('keeps the dialog open on an error')  // INVALID_CURRENT_PASSWORD at its field, 429 and network in the banner
testWidgets('sends once on a double tap')
// coach_profile_page_test.dart
testWidgets('has the account card and the legal links')   // and no "delete account"
// coach_shell_test.dart
testWidgets('the user block opens the profile')           // desktop and drawer (which closes); reachable by keyboard, with a tooltip
testWidgets('the user block follows a new avatar')
// client tests
testWidgets('the account card is above the profile sections')  // health data and deletion unchanged
testWidgets('the Profile tab shows the avatar')           // rail and bottom bar; the person icon without one
// router_test.dart: /coach/profile → signed out: login with from; client: /home; admin: /admin. A coach on /profile → /coach/profile (was the dashboard).
```

- [ ] **Step 2: Run `flutter test test/features/account test/features/coach/coach_shell_test.dart test/features/client test/features/client_profile test/core/routing`; expect failures**

- [ ] **Step 3: Implement.** Use the existing `validateName`, `validateNewPassword` and `validatePasswordConfirmation`, and the existing dialog, `AppTextField` and `FormErrorBanner` patterns. The picker is a wrapping grid that scrolls on a phone; each choice is a button with its label as semantics and tooltip.

- [ ] **Step 4: Run the full `flutter test` and `flutter analyze`; expect PASS and no issues. Commit:** `feat(app): a profile page with avatar, name and password`

---

### Task 5: Changing the email in the app

**Files:**
- Create: `app/lib/features/account/change_email_dialog.dart`, `app/lib/features/auth/confirm_email_change/confirm_email_change_page.dart`
- Modify: `features/account/account_repository.dart`, `features/account/account_card.dart`, `core/auth/auth_controller.dart`, `core/routing/router.dart`, `core/errors/error_messages.dart`, both arb files
- Test: `app/test/features/account/change_email_test.dart`, `app/test/features/auth/confirm_email_change_page_test.dart`, `core/routing/router_test.dart`

**Interfaces:**
- Consumes: `AccountCard`, `accountRepositoryProvider` (Task 4); the four API operations and `UserResponse.pendingEmail` (Task 2)
- Produces: `AuthController.recheckSession() → Future<void>`: forces a refresh, ends the session only on a terminal answer, never throws; `Routes.confirmEmailChange = '/confirm-email-change'`

- [ ] **Step 1: Write the failing tests**

```dart
// change_email_test.dart
testWidgets('asks for the new email and the password')  // sends both; the card then shows "Waiting for confirmation at new@x.test"
testWidgets('shows errors in place')                    // EMAIL_TAKEN and EMAIL_UNCHANGED at the email, INVALID_CURRENT_PASSWORD at the password, 429 in the banner
testWidgets('resends and cancels')                      // resend: message; cancel: the pending line disappears
testWidgets('a change that is no longer pending disappears')  // resend → NO_PENDING_EMAIL_CHANGE: message and reload
testWidgets('changing the password clears the pending line')  // the user is reloaded
// confirm_email_change_page_test.dart
testWidgets('signed out: confirms and offers sign-in')
testWidgets('signed in as this account: ends the session, keeps the message')  // refresh → 401
testWidgets('signed in as another account: stays signed in')                  // refresh → 200
testWidgets('invalid or missing token shows the link problem')
testWidgets('EMAIL_TAKEN and ACCOUNT_SUSPENDED are explained')
testWidgets('a network failure can be retried')
testWidgets('sends the token once')
// router_test.dart: /confirm-email-change is open signed out, signed in (every role) and without consent
```

- [ ] **Step 2: Run the three files; expect failures**

- [ ] **Step 3: Implement**, modelled on `verify_email_page.dart`. The page must stay on screen when the session ends under it.

- [ ] **Step 4: Run the full `flutter test` and `flutter analyze`; expect PASS and no issues. Commit:** `feat(app): change the email from the profile`

---

### Task 6: Check the whole thing

**Files:** Create `docs/superpowers/plans/2026-12-25-account-profile-verification.md`; modify `CLAUDE.md`

- [ ] **Step 1:** Run `cd backend && ./mvnw test`, then `cd app && flutter test && flutter analyze && flutter build web`. Expected: all pass. Record the counts.
- [ ] **Step 2: Browser check** with the local stack and Mailpit, in Romanian and English, at 390 px and 1280 px: pick and remove an avatar as coach and as client, and see it from the other side; change the name; change the password with a second session open (that one ends); change the email, read both messages in Mailpit, confirm, and sign in with the new one; cancel a change and open its link.
- [ ] **Step 3:** Add to `CLAUDE.md`, under Business rules: "Account profile (decision #64): the avatar is a key of an icon bundled in the app (`app/assets/avatars/`, listed in `core/avatars.dart`); unknown keys show initials. An email change applies only once confirmed from the new address, and a password change or reset cancels it. ADMIN accounts cannot use it."
- [ ] **Step 4:** Write the verification notes, including anything not checked. Commit: `docs(account): profile verification notes`
