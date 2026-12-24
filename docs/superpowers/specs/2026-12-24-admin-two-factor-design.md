# Two-factor login for the admin — design

Status: written 2026-12-24, awaiting review together with its plan. Branch `feature/admin-two-factor` (from `master` 5ede326). To be recorded as domain model decision #63.

## Goal

Someone who learns the admin's password, or gets into the admin's mailbox, still cannot enter `/admin`.

## Scope

In: codes from an authenticator app (TOTP) for ADMIN accounts; one-time backup codes; the second step at sign-in and at password reset; a Security page in `/admin`; a server command for a lost phone.

Out: coaches and clients (their sign-in does not change), passkeys, SMS or email codes, "remember this device", forcing an admin to turn it on.

## Decisions

1. **Optional, with a reminder.** Until it is on, the admin Overview shows a reminder that links to the Security page.
2. **Codes:** RFC 6238 with what every authenticator app supports: SHA-1, 6 digits, 30 seconds. The previous and next period are accepted, for clocks that are slightly off. A code works once: the last accepted period is stored, and only a later one is accepted.
3. **Turning on:** own password → the server creates a key and shows it as a QR code and as text → the first code confirms it. Only then does it apply to sign-in. Starting again replaces an unconfirmed key. Other sessions are revoked; an access token already issued to one still works until it expires (15 minutes at most).
4. **Backup codes:** 10, shown once, each valid once, format `XXXXX-XXXXX`. Typed loosely, like invite codes: any case, spaces and dashes ignored, O read as 0, I and L as 1. New ones replace all old ones.
5. **Sign-in:** one request with an optional `code`. A correct password without a code answers 403 `TWO_FACTOR_REQUIRED` and creates no session; the app then asks for the code and sends all three. The password is checked first, so the answer reveals nothing to someone who does not know it.
6. **Password reset asks for the code too.** Without it: 403 `TWO_FACTOR_REQUIRED`, nothing changes and the link stays usable. With it, the password changes and the admin is signed in, as today. (Changed from the design agreed in chat, where the password changed without a code: this way, someone in the mailbox cannot change the admin's password either.)
7. **Turning off, and new backup codes,** need the password and a code (from the app or a backup code). Changing phones = off, then on.
8. **Wrong codes:** 5 per account in 15 minutes across all of these actions, then 429. A correct code gives its attempt back. Wrong passwords keep counting towards the login limit.
9. **Storage:** the key is encrypted (AES-256-GCM, bound to the user id) and backup codes are stored as an HMAC, both with keys derived from a new server secret `TWO_FACTOR_KEY`. A leaked database backup alone gives neither.
10. **Lost phone and backup codes:** `deploy/reset-two-factor.sh` turns it off from the server. It also signs the account out everywhere.
11. **Email** to the admin when it is turned on or off. **Audit (#42):** `UPDATE` / `app_user` with `{"reason": "TWO_FACTOR_ON" | "TWO_FACTOR_OFF" | "TWO_FACTOR_BACKUP_CODES"}`; a wrong code at sign-in is a `LOGIN_FAILED` with reason `INVALID_TWO_FACTOR_CODE`.
12. **Enforcement follows the row, not the role:** any account with it on is asked for a code. Only the endpoints to manage it are ADMIN-only, so offering it to coaches later needs no change to sign-in.

## Data model (migration `V30__two_factor.sql`)

`user_two_factor`

| Column | Type | Notes |
|---|---|---|
| id | uuid PK | |
| user_id | uuid not null, unique, FK → app_user ON DELETE CASCADE | |
| secret_encrypted | varchar(200) not null | Base64 of nonce + ciphertext |
| enabled_at | timestamptz null | null = not confirmed yet, not applied |
| last_used_step | bigint null | period of the last accepted code |
| created_at, updated_at | timestamptz not null | |

`two_factor_backup_code`

| Column | Type | Notes |
|---|---|---|
| id | uuid PK | |
| user_id | uuid not null, FK → app_user ON DELETE CASCADE | |
| code_hash | varchar(64) not null | unique with user_id |
| used_at | timestamptz null | |
| created_at | timestamptz not null | |

## API

| Endpoint | Behaviour |
|---|---|
| `POST /auth/login` | gains optional `code`; 403 `TWO_FACTOR_REQUIRED`, 400 `INVALID_TWO_FACTOR_CODE` |
| `POST /auth/password-reset/confirm` | the same |
| `GET /admin/two-factor` | `{enabled, backupCodesLeft}` |
| `POST /admin/two-factor/setup` | `{password}` → `{secret, otpauthUri}`; 409 `TWO_FACTOR_ALREADY_ON` |
| `POST /admin/two-factor/confirm` | `{code, refreshToken}` → `{backupCodes}`; 409 `TWO_FACTOR_NOT_STARTED` or `TWO_FACTOR_ALREADY_ON` |
| `POST /admin/two-factor/backup-codes` | `{password, code}` → `{backupCodes}`; 409 `TWO_FACTOR_OFF` |
| `POST /admin/two-factor/disable` | `{password, code}` → 204; 409 `TWO_FACTOR_OFF` |

The admin endpoints answer 401 without a token, 403 for other roles, 400 `INVALID_CURRENT_PASSWORD` or `INVALID_TWO_FACTOR_CODE`, 429 over a limit. A wrong code is never 401, which would make the app refresh its session.

## App

- **Sign-in and reset pages:** when the server asks for a code, the form is replaced by a code field, a "Use a backup code" switch and Back. The email and password stay in memory only.
- **Security page** (`/admin/security`, new sidebar entry): state, backup codes left, and the actions. Turning it on goes through password → QR code and key → first code → backup codes, with a Copy button and a checkbox "I saved these codes" before closing.
- **QR code:** drawn on the page with the package `qr`; the key never goes to another service.

## Release

`TWO_FACTOR_KEY` must be in the server's `.env` before the release; the stack refuses to start without it. It must be kept with the other secrets: restoring a backup without it makes the stored keys unreadable, and `reset-two-factor.sh` is then needed.

## Verification notes (2026-12-24)

Checked on production images in a separate local stack, version d45d9a8, upgraded from the live version 5ede326:

- **Upgrade:** without `TWO_FACTOR_KEY` compose refused to start and named the missing variable, while the old version kept running. With the key, V30 was applied and the backend was healthy.
- **Independent tools:** the QR code was read from screenshots at 1280 and 360 px with jsQR, and every code came from otplib, so our own code was not checking itself.
- **Turning on:** wrong code refused; ten backup codes shown; four browser Backs and Escape did not close them; the other signed-in browser was signed out, this one stayed.
- **Sign-in:** code step after the password; a used code refused; a code with a space and a backup code typed in lower case without the dash accepted. Coach and client sign-in unchanged.
- **Password reset:** without a code nothing changed and the same link then worked with a code; earlier sessions were signed out.
- **Turning off** in the app, and `reset-two-factor.sh` through the real `psql`: only that account's key, codes and sessions were removed, with one audit row without an actor. An unknown email and an account with it off were refused with exit code 3.
- **Secrets:** none of the 22 keys and backup codes used appeared in the logs; no errors were logged. The on and off emails arrived.
- **Rollback:** the 5ede326 backend started on the V30 database (done during the fix wave, in throwaway containers).

Not checked: a real phone's camera, iOS Safari, password managers, a real screen reader, the browser's own warning when the tab is closed, and restoring a backup.
