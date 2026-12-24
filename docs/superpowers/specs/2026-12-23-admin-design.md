# Admin area — design

Status: approved 2026-12-23, built on branch `feature/admin`, not released. Based on `feature/privacy-consent` (which must be merged first or together). Recorded as domain model decision #61.

## Goal

The platform owner signs in and sees which coaches and clients use Ana Fit Lab, and can act on an account when needed, without seeing any client health data or content.

## Scope

In: an admin area at `/admin` in the existing app (overview, coaches, clients, account details); suspend / reactivate with immediate effect; resend the verification email; a coach signup switch that works without a restart; audit entries for every admin change; turning the owner's existing coach account into the ADMIN account.

Out (possible later slices): audit log viewer and system page; sending password resets; managing global foods, exercises and translations; deleting coach accounts (open question #2); creating or managing other admins in the app. Never: signing in as another user, setting someone's password, showing client data. Two-factor login, first listed here, was added later: `2026-12-24-admin-two-factor-design.md` (decision #63).

## Decisions (become domain model decision #61)

1. **Same app, same login.** An ADMIN lands on `/admin`. The API enforces the role (`/api/v1/admin/**` already needs `ADMIN`); the app's routing is only convenience.
2. **What an admin sees:** name, email, role, account status, language, signup / verification / last-active times; for a coach the number of current clients; for a client the current coach's name and the relationship status. Nothing else: no profile, health data, plans, diary, tasks, reviews or messages, and no counts of them.
3. **Current** relationship means `ACTIVE` or `PAUSED`; `ENDED` ones are not shown. Pending invitations are not shown.
4. **Last active** = the later of `last_login_at` and the newest `refresh_token.created_at`. Signup signs the user in without setting `last_login_at`, and sessions renew for weeks without a login, so `last_login_at` alone misleads. Null when neither exists.
5. **Suspend:** `PENDING | ACTIVE → SUSPENDED`; idempotent. Revokes all refresh tokens, and access ends at once (see "Immediate suspension"). No email is sent.
6. **Reactivate:** `SUSPENDED → ACTIVE` when `email_verified_at` is set, else `→ PENDING`; idempotent on a non-suspended account. The user signs in again.
7. **Suspending a coach** changes nothing for their clients: relationships, plans, history and chat stay. New invitations cannot be created (the coach has no access), and existing ones cannot be used: they answer 409 `COACH_UNAVAILABLE`, as already built, and work again after reactivation if not expired.
8. **Resend verification** only for `PENDING` accounts (409 `USER_NOT_PENDING` otherwise). It shares the user's own limit: 3 per hour per account, then 429.
9. **ADMIN accounts are outside the area:** never listed or counted, and any `/admin/users/{id}` call on one is 404 `USER_NOT_FOUND`. An admin therefore cannot lock themselves out.
10. **Coach signup switch** is stored in `app_setting`. Until it is first changed there is no row and `COACH_SIGNUP_ENABLED` applies; afterwards the row wins and the environment value is ignored.
11. **Audit (#42):** suspend, reactivate, resend and the switch each write one entry with the admin as actor. No-op calls write none. Reading lists is not audited.

## Data model (migration `V29__admin.sql`)

`app_setting`:

| Column | Type | Notes |
|---|---|---|
| id | uuid PK | |
| setting_key | varchar(64) not null, unique | CHECK (`COACH_SIGNUP_ENABLED`) |
| value | varchar(200) not null | `true` / `false` for this key, CHECK |
| updated_by | uuid null FK → app_user, ON DELETE SET NULL | |
| created_at, updated_at | timestamptz not null | |

`audit_log.entity_type` CHECK gains `app_setting`. No other schema change. Audit details:

| Action | action / entity_type | details |
|---|---|---|
| Suspend, reactivate | `UPDATE` / `app_user` | `{"fields":["status"],"status":"SUSPENDED"}` (the new status) |
| Resend verification | `UPDATE` / `app_user` | `{"reason":"VERIFICATION_RESENT"}` |
| Signup switch | `UPDATE` / `app_setting` | `{"key":"COACH_SIGNUP_ENABLED","enabled":true}` |

The account is the subject; the switch has no subject.

## API

Defined in `docs/api/openapi.yaml` before implementation. All need ADMIN: 401 without a token, 403 for COACH and CLIENT.

| Endpoint | Behaviour |
|---|---|
| `GET /admin/overview` | `{coaches, clients, signupsLast7Days, signupsLast30Days, pending, suspended, coachSignupEnabled}`; counts cover coaches and clients together except the first two; signup windows are rolling 7 and 30 × 24 h |
| `GET /admin/users?role=&q=&status=&page=&size=` | `role` required, `COACH` or `CLIENT`; `q` as on `/coach/clients` (substring of name or email, any case, max 100); `status` optional; newest signup first, then id; `size` default 20, max 100; page shape as `ClientListPage` |
| `GET /admin/users/{id}` | one account; 404 `USER_NOT_FOUND` |
| `PUT /admin/users/{id}/suspension` | suspend; returns the account |
| `DELETE /admin/users/{id}/suspension` | reactivate; returns the account |
| `POST /admin/users/{id}/verification-email` | 204; 409 `USER_NOT_PENDING`; 429 |
| `PUT /admin/settings/coach-signup` | body `{enabled}` (required); returns `{enabled}` |

List rows and the single account share one shape, `AdminUser`: `id, email, firstName, lastName, role, status, locale, createdAt, emailVerifiedAt?, lastActiveAt?, clientCount?` (coach only), `currentCoach? {id, firstName, lastName, relationshipStatus}` (client only).

## Backend

New package `admin`: `AdminController`, `AdminUserService`, `AdminUserQueries` (JDBC; one query per page, no per-row lookups), and the DTOs. `AppSettings` with its entity and repository goes in `common/settings`, so `auth` can read the switch without depending on `admin`; `AuthService.registerCoach` asks it instead of `SignupProperties`. The value is read from the database each time (signup is rare), so no cache.

### Immediate suspension

- `JwtConfig` gains a validator next to the deleted-account one: a token whose subject is `SUSPENDED` is invalid. It is one primary-key lookup per authenticated request. It covers REST and the STOMP `CONNECT`, because both use the same `JwtDecoder`. An in-memory list, as for deleted accounts, would be forgotten on restart.
- The app needs no new handling: 401 makes it refresh, refresh answers 403 `ACCOUNT_SUSPENDED`, and it signs out with the existing "suspended" message.
- An `AccountSuspended` event closes the user's open chat sockets after commit, through `StompSessionExpiry`, with the message "Account suspended".
- If the lookup itself fails, the request fails; it is never let through.

### Concurrent changes

`AppUser` updates write every column today, so a login or profile edit that loaded the user just before a suspension could write the old status back. `AppUser` therefore gets `@DynamicUpdate`, and the paths that change status (suspend, reactivate, `verifyEmail`, `confirmPasswordReset`) load the row with a pessimistic lock before checking it.

## App

Routes: `/admin` (overview), `/admin/coaches`, `/admin/clients`, `/admin/users/:id`. ADMIN is sent to `/admin` from `/home` and every coach or client page; COACH and CLIENT at `/admin…` go to their own home; signed-out visitors go to login and return afterwards. The placeholder `HomePage`, used only by admins, is removed.

- **Shell:** the same navigation pattern as the coach shell, with Overview, Coaches, Clients, the language switch and Sign out. No bell, chat or profile; the chat socket is not opened.
- **Overview:** stat cards for the counts, and the "Coach signup" switch with one line on what it does. Turning it on or off asks for confirmation; on failure it returns to the old position with an error.
- **Lists:** search, status filter, paging; each row shows name, email, status badge, signup date, last active and client count or current coach. A row opens the account. Loading, empty and error-with-retry states.
- **Account:** the `AdminUser` fields and the actions allowed for its status: Resend verification (`PENDING`), Suspend (`PENDING`, `ACTIVE`), Reactivate (`SUSPENDED`). Suspend and Reactivate use the existing confirm dialog, which says what will happen. A client's current coach links to that coach.
- Romanian and English texts; times in the browser's timezone; works at phone width.

## The owner's account

Checked on the live database 2026-12-23: one account exists, the owner's ACTIVE COACH, with no clients, invitations or content, and no ADMIN. After the release that contains this slice, and after a backup, it is converted once from the server. `docs/deployment.md` gets the script, with the email as a variable. In one transaction it:

1. stops unless exactly one `COACH` has that email, with no `coach_client` or `coach_invite` rows and no owned content;
2. sets `role = 'ADMIN'`, deletes the `coach_profile`, revokes all refresh tokens and writes an audit entry without an actor.

The password stays the same. An access token issued before still says COACH until it expires (15 minutes at most); there is no data behind it. `ADMIN_EMAIL` / `ADMIN_PASSWORD` stay empty. The database steps for suspending a user and `COACH_SIGNUP_ENABLED=false` in the runbook are replaced by the admin area.

Running it on the live server needs the owner's go-ahead at that time.

## Documents to update

`docs/domain-model.md`: decision #61, `app_setting`, the `audit_log` CHECK, the `SUSPENDED` meaning; close open questions #3 (admin role, for this scope) and #10 (suspended user with a valid token). `CLAUDE.md`: one line on the admin rule.

## Testing

Backend (Testcontainers):
- every endpoint: 401, 403 as COACH and as CLIENT, and the success case;
- lists: role, search, status, order, paging; `clientCount` ignores `ENDED`; current coach for `ACTIVE`, `PAUSED`, `ENDED` and none; last active from login, from refresh, and neither; admins never appear;
- responses contain exactly the `AdminUser` fields;
- suspend: an access token issued before is refused on the next request, refresh and login are 403, an open socket is closed and cannot reconnect; repeating it writes no second audit entry;
- reactivate to `ACTIVE` and to `PENDING`; ADMIN targets are 404;
- a suspended coach's invitation cannot be used (409 `COACH_UNAVAILABLE`) and works after reactivation;
- a login that loaded the user before a suspension does not undo it;
- resend: sent, 409, 429;
- switch: environment default without a row, the row wins, signup answers `COACH_SIGNUP_CLOSED` at once;
- audit entries for each action; the migration; `UserForeignKeyGuardTest` covers `updated_by`;
- the conversion script: succeeds on an empty coach, refuses one with a client.

App: routing per role; overview, lists and account in every state; confirmations; failed switch; both languages.

Finally: a browser check on the local production rehearsal before release.

## Verification notes (2026-12-24)

Tests: backend 1270 passed (at 460e2a5; no backend change since), app 1559 passed, analyzer clean (at bebd957).

Production images on a local stack, headless Chromium:

- **Upgrade and conversion:** started the previous version (V28) without an ADMIN, created accounts, upgraded (V29 applied), ran a backup, then `make-admin.sh` over a local stand-in for ssh. Refused: unknown email, client, unverified coach, coach with clients. Converted an empty coach; its open tab was signed out on reload and the same password then opened `/admin`.
- **Suspension:** an open chat lost its connection at once and could not reconnect; the page itself stays until the next request, then shows sign-in with "Your account is suspended." Sign-in is refused. A suspended coach's invitation page says the coach is unavailable and works again after reactivation; their client can still sign in.
- **Database paused while signed in:** the admin stayed signed in and the page loaded again afterwards.
- **Coach signup:** off survived a backend restart. **Resend:** three sent, the fourth 429. **Search:** `_` and `%` are literal; Back restores the search.
- **Routing:** `/admin` pages send a coach and a client to their home and a visitor to sign-in, without calling the admin API.
- **Layout:** Romanian and English at 360 and 1280 px, English also at 700, 900, 1100 and 1160 px.
- **Fixed after this check:** the list table cut off "Email not confirmed" below about 1160 px (cards are now used there), and a refused sign-in showed the suspended message twice.
- **Known, not new:** the EN / RO switch lasts until the page is reloaded; the language saved at signup then applies again, for every role.
