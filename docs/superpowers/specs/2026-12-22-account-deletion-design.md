# Client account deletion — design

Status: implemented on `feature/account-deletion` (approved in conversation 2026-12-22; domain model §8.2 and decision #57). Planning deviations and the `audit_log.entity_id` clear are noted below.

## Goal

A client can permanently delete their own account and all of their data, as required by CLAUDE.md and domain model §8.2. This completes roadmap slice 4 (chat was the other half).

## Scope

In: self-deletion by a CLIENT, confirmed with the password; permanent deletion of every client-owned row in one transaction; anonymised audit rows; a confirmation email; immediate rejection of the deleted user's remaining access tokens and STOMP sessions; a live event that removes the conversation from the coach's Messages page; a schema guard test that keeps future tables deletable.

Out: coach and admin account deletion (open question #2 stays open); data export; a grace period or undo; progress photos and their storage cleanup (§8.2 step 3, comes with the photos slice); `task`, `calendar_event`, `appointment`, `reschedule_request`, `notification` (slice 8 adds them to the cascade); any notification or email to the coach.

## Decisions (become domain model decision #57)

1. **Client only.** `DELETE /me` by a COACH or ADMIN is 403 `ACCOUNT_DELETION_NOT_ALLOWED`. Coach deletion waits for open question #2.
2. **Confirmation:** password re-entry plus an "I understand this can't be undone" checkbox in the app; a short email after the deletion, with the first name only, no link and no data.
3. **Immediate and permanent.** No grace period, no soft delete. Immutability (7.1) does not block it: `COMPLETED`, `SKIPPED` and `IN_PROGRESS` workouts are deleted with everything else.
4. **Wrong password** is 400 `INVALID_CURRENT_PASSWORD` and counts against the login budget (5 per email per 15 minutes) exactly like `POST /me/password`; past it, 429.
5. **Mechanism:** the database cascade does the deleting. The service handles explicitly only what the cascade does not cover: the invites the client used, `audit_log.ip_address`, and `audit_log.entity_id` where it is the client id. Then it deletes `app_user`.
6. **Used invites are deleted:** `coach_invite` rows with `used_by_client_id` = the client (they hold the client's name and email as the coach typed them). Pending invites to the same email are not linked to the account and stay.
7. **Audit rows stay, anonymised** (decision #42): `actor_user_id` / `subject_user_id` become null via `ON DELETE SET NULL`, `ip_address` is cleared in the same transaction, and `entity_id` is set to null where it equals the client id (it has no foreign key; found by the wipe test during implementation). The deletion itself writes no audit row (its subject would be null at once).
8. **The coach is not notified.** The client disappears from every coach screen; screens already open get 404 and show their existing not-found state. The only extra is a live `CONVERSATION_DELETED` chat event so the coach's Messages page drops the thread at once.
9. **Stale access tokens are rejected.** An in-memory register of deleted user ids (kept until the last access token issued to them has expired) makes every REST request and STOMP CONNECT with such a token fail with 401; the user's open STOMP sessions are closed at deletion. In memory, like the rate limiter (single instance); after a restart within that window a stale token works again until it expires, but writes fail on the foreign keys and reads are empty. Accepted.
10. **Rule for future slices:** every foreign key to `app_user`, directly or through a table that cascades from it, is `ON DELETE CASCADE` or `ON DELETE SET NULL`. `UserForeignKeyGuardTest` enforces it; exceptions need an allowlist entry with a reason.

## API

Defined in `docs/api/openapi.yaml` before implementation.

`DELETE /me`, `bearerAuth`, body `DeleteAccountRequest { password: string }` (required, non-blank).

| Status | When |
|---|---|
| 204 | Account deleted. |
| 400 | Field error `password` `REQUIRED`; or `INVALID_CURRENT_PASSWORD`. |
| 401 | Not authenticated, or the user no longer exists. |
| 403 | `ACCOUNT_DELETION_NOT_ALLOWED` (caller is COACH or ADMIN). |
| 429 | Too many wrong passwords (shares the login budget). |

New chat event on `/user/queue/chat` (documented with the other chat events): `{ "type": "CONVERSATION_DELETED", "conversationId": "<uuid>" }`, sent to the coach only.

## Backend

### `auth/service/AccountDeletionService`

`deleteClient(UUID userId, String password)`, one `@Transactional`:

1. Load `app_user`; missing → 401; role not CLIENT → 403 `ACCOUNT_DELETION_NOT_ALLOWED`.
2. Check the password with the same helper and rate-limiter bucket as change-password; on mismatch record the failure and throw `INVALID_CURRENT_PASSWORD` (nothing deleted).
3. `AccountEmails.sendAccountDeleted(user)`: keys `email.deleted.subject` / `email.deleted.body` in `messages.properties` and `messages_ro.properties`, argument = first name. `OutgoingEmail` is already delivered after commit, so a rollback sends nothing.
4. Read the client's current (`ACTIVE` or `PAUSED`) `coach_client` row, if any: its id and `coach_id`, for the live event.
5. `DELETE FROM coach_invite WHERE used_by_client_id = :id`.
6. `UPDATE audit_log SET ip_address = NULL WHERE actor_user_id = :id OR subject_user_id = :id`.
7. `UPDATE audit_log SET entity_id = NULL WHERE entity_id = :id`.
8. `DELETE FROM app_user WHERE id = :id` (cascades to everything listed in §8.2 that exists today).
9. Publish an `AccountDeleted` event; after-commit listeners: adds the id to `DeletedUsers`; calls `StompSessionExpiry.closeForUser(id)`; if step 4 found a relationship, sends `CONVERSATION_DELETED` to the coach's `/user/queue/chat`.

Steps 5–8 are native/`@Modifying` queries so the JPA persistence context holds no entity for the deleted rows. The controller (`auth/controller`, next to the other `/me` endpoints) only maps the request and returns 204.

### `common/security/DeletedUsers`

`ConcurrentHashMap<UUID, Instant>`; `add(id)` stores now + access-token TTL; `isDeleted(id)` is true until that instant; a `@Scheduled` task drops expired entries. Checked by a validator on the shared JWT decoder, so REST (401 through the existing entry point) and STOMP CONNECT (refused like an invalid token) are both covered. Planning deviation: the design first put the check in the JWT authentication converter and separately in `StompAuthInterceptor`.

### `messaging/config/StompSessionExpiry`

Also remembers each session's user id at CONNECT. New `closeForUser(UUID)` sends an ERROR frame with message `"Account deleted"` to each of that user's sessions, reusing the existing close path.

## App (Flutter)

- `features/client_profile/client_own_profile_page.dart`: new danger-zone card `DeleteAccountSection` at the bottom: one explanatory line and a red "Delete account" button.
- New `features/client_profile/delete_account_dialog.dart`: lists what is deleted (profile and health notes, measurements, workouts and plans, meal plans and diary, reviews, the chat with your coach, which also disappears for them) and "This can't be undone"; password field; checkbox "I understand this can't be undone"; "Delete permanently" enabled only when the box is ticked and the password is not empty. `INVALID_CURRENT_PASSWORD` shows under the field, 429 as the existing too-many-attempts text.
- On success: `endAfterAccountDeletion()` on the auth controller (clears the stored refresh token and auth state without calling `/auth/logout`) with reason `SignedOutReason.accountDeleted`; the login page shows a banner. Planning deviation: the design first had a public `/account-deleted` route; there is no separate page. The chat socket must not reconnect after the ERROR frame once signed out.
- Coach: `parseChatEvent` handles `CONVERSATION_DELETED`; the coach Messages page removes that conversation, clears the selection if it was selected (empty state), and refreshes unread counts. Other coach screens need no change.
- All new strings in the `.arb` files (ro and en); localizations and the API client are regenerated, never hand-edited. No new dependencies.

## Testing

Backend (Testcontainers):
- `AccountDeletionIT` full wipe: a client with rows in every client table (profile, health note, goal, measurement, nutrition target + calculation, diary + entry, a private food used in their meal plan's `meal_item` and `meal_item_ingredient`, an assigned meal plan, an assigned workout plan with a `COMPLETED` workout + feedback, a booking, weekly review, nutrition day review, `coach_client`, messages both ways, refresh and action tokens, the used invite, audit rows as actor and subject). After `DELETE /me`: 204; no row references the client id; audit rows remain with null ids, null `ip_address` and null `entity_id`; the coach's library workouts, templates, recipes and foods are untouched; another client of the same coach is untouched; the email was sent.
- Rejections: wrong password → 400 and nothing deleted; the 6th wrong attempt → 429; COACH and ADMIN → 403; no token → 401; blank password → `REQUIRED`.
- Stale token: the pre-deletion access token on `GET /me` and on a write → 401; the old refresh token → refresh fails.
- STOMP: the client's connected session gets ERROR and closes; the coach's session receives `CONVERSATION_DELETED`; CONNECT with the old token is refused.
- `UserForeignKeyGuardTest`: reads `pg_constraint` for every FK targeting `app_user` and, transitively, every FK targeting a table that cascades from `app_user`; fails on any `ON DELETE` other than CASCADE or SET NULL unless allowlisted with a reason (the deferred `food_id`, `exercise_id`, `recipe_id` references to shared library rows).

Unit: `DeletedUsers` expiry and cleanup; `StompSessionExpiry.closeForUser`.

Flutter: dialog enable logic, error mapping and success path (local sign-out); the login page banner; `parseChatEvent` for `CONVERSATION_DELETED`; coach Messages page dropping the selected conversation.

## Documentation

- Domain model §8.2 rewritten to match what is built (explicit steps: invites, IP and `entity_id`; the rest by cascade; guard test; email; stale-token register; step 3 deferred to the photos slice). New decision #57 with the decisions above. §11 slice 4 marked done.
- CLAUDE.md, under Rules: "Every new FK to `app_user` (directly or via a client-owned parent) is `ON DELETE CASCADE` or `SET NULL`; `UserForeignKeyGuardTest` enforces it."
