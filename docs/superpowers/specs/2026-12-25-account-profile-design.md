# Account profile: avatar, email and password — design

Status: approved 2026-12-25. Branch `feature/account-profile` (from `master` f8721ec). To be recorded as domain model decision #65.

## Goal

A signed-in coach or client opens their profile from their avatar and manages their own account there: avatar, name, email and password. The avatar makes people easier to recognise for the coach or client they work with.

## Scope

In: a coach profile page; an Account card on the client's existing profile page; an avatar chosen from a built-in set; changing name, email and password.

Out: uploaded photos; avatars in the calendar, notifications, admin area and invite preview; editing the coach's bio and specializations; account changes for ADMIN; two-factor login for coaches and clients.

## Decisions

1. **An avatar is a name, not a file.** `app_user.avatar` holds a key such as `coach-bear`; the app bundles `app/assets/avatars/coach-bear.webp`. Adding an icon needs only an app release.
2. **The server checks the key's format, not whether the icon exists:** `^[a-z0-9_-]{1,40}$`. The app shows initials for null and for any key it does not know.
3. **Who sees it:** the user, and whoever already receives their name through a coach–client relationship. A past conversation keeps showing it next to the name.
4. **An email change is confirmed from the new address.** Until then the old email stays in use for sign-in and all emails.
5. **Requesting a change** needs the current password. A wrong one is `INVALID_CURRENT_PASSWORD` and counts towards the login limit. A new request replaces the previous one.
6. **The link** is single use, valid for 1 hour, and works without being signed in.
7. **Confirming**, in one transaction: sets the new email, sets `email_verified_at` to now, turns `PENDING` into `ACTIVE`, invalidates the user's unused `PASSWORD_RESET` and `EMAIL_VERIFICATION` tokens, and revokes every refresh token. An access token already issued works until it expires (15 minutes at most).
8. **PENDING users may change their email.** This is how someone who mistyped it at registration recovers.
9. **An address in use** gives 409 `EMAIL_TAKEN`, both at the request and at the confirmation. The unique constraint decides a race. Registration already reveals the same thing; here the caller is signed in and limited.
10. **Emails:** the confirmation goes to the new address. A notice goes to the old one at the request, but only if that address was confirmed (`email_verified_at` is set): a mistyped address may belong to a stranger. The notice says what to do if it wasn't them: reset the password, which cancels the change; if no reset email arrives, the address was already changed, and they write to the contact address in the privacy policy. The notice does not contain the new address. Resending sends only the confirmation.
11. **Limit:** 3 confirmation emails per account per hour, counting requests and resends together, then 429. It is counted after the password check and before the address lookup.
12. **Changing or resetting the password cancels a pending email change.**
13. **Changing the password** uses the existing `POST /me/password`: this session stays, the others are revoked.
14. **ADMIN** gets 403 on the email change endpoints: the admin email is part of its two-factor setup and server scripts. The app offers admins no profile page.
15. **Audit (#42):** a confirmed change writes `UPDATE` / `app_user` with `{"fields": ["email"]}`, never the addresses. Avatar and name changes are not audited, as today.

## Data model (migration `V32__account_profile.sql`)

- `app_user.avatar varchar(40) null`, with a CHECK on the format from decision 2.
- `user_action_token.new_email varchar(320) null`, with CHECKs: lower case, and set exactly when `purpose = 'EMAIL_CHANGE'`.
- `ck_user_action_token_purpose` is recreated with `EMAIL_CHANGE` added.

A pending change is the user's unused, unexpired `EMAIL_CHANGE` token. The new columns are deleted with the account, so section 8.2 needs no new step. `docs/domain-model.md` is updated first: both tables, and decision #65.

## API

`docs/api/openapi.yaml` is updated before the code.

| Endpoint | Behaviour |
|---|---|
| `GET /me` | adds `avatar` (nullable) and `pendingEmail` (nullable) |
| `PATCH /me` | adds `avatar`: absent or null leaves it unchanged, like the other fields; `""` removes it; a bad format is 400 `INVALID_AVATAR` |
| `POST /me/email-change` | `{newEmail, currentPassword}` → 204. 400 for validation, `INVALID_CURRENT_PASSWORD` or `EMAIL_UNCHANGED`; 403 for ADMIN; 409 `EMAIL_TAKEN`; 429 |
| `POST /me/email-change/resend` | new link to the same address, the old link stops working → 204. 403 for ADMIN; 409 `NO_PENDING_EMAIL_CHANGE`; 429 |
| `DELETE /me/email-change` | cancels → 204, also when there is nothing to cancel. 403 for ADMIN |
| `POST /auth/confirm-email-change` | public, `{token}` → 204. 400 `INVALID_TOKEN`; 403 `ACCOUNT_SUSPENDED`; 409 `EMAIL_TAKEN` |

A refused confirmation rolls back, so the link is not used up.

The email change endpoints work without the current legal consent, like the rest of `/me`.

A nullable `avatar` is added to `Author` (used by `Conversation.other`), `CoachClientResponse`, `MyCoachResponse`, and the client list, client summary and dashboard client schemas.

## App

- **`UserAvatar`** (`core/widgets`): the icon in a circle, or initials. It replaces the three hand-written copies in the coach sidebar, client list and conversation list.
- **`AccountCard`** (new `features/account`), shared by both profile pages:
  - avatar and name, with a dialog to change each;
  - email, with "Waiting for confirmation at …", Resend and Cancel while a change is pending;
  - Change password, with current password, new password and the same rules as registration.
- **Avatar picker:** a grid of the bundled icons plus "Use my initials". The icons are listed in one Dart file, and a test checks that the list and the folder match. Each icon has a Romanian and an English label for screen readers.
- **Coach:** the sidebar's avatar and name block opens `/coach/profile`, on desktop and in the drawer. The page has the Account card and the legal links.
- **Client:** `/profile` gets the Account card at the top. The Profile tab shows the chosen avatar, or the person icon when there is none.
- **`/confirm-email-change?token=…`:** a public page. On success it says the new email is active and asks the user to sign in. It then refreshes the stored session: a session of the changed account ends, and one of another account is untouched. An invalid link gets the existing link problem view.
- After a change, the signed-in user is updated in `authControllerProvider`, so the sidebar follows at once.
- All texts are in Romanian and English.

## Icons

The user supplied 24 gym mascots, made as hand-written SVG with no stock or third-party artwork (their art brief). The app uses the WebP set with coloured backgrounds: 512×512, about 18 KB each, 436 KB in total. No resizing, no placeholders and no new dependency. The SVG sources, the brief and `avatars.json` are kept in `docs/design/avatars/`; the other exports stay out of the repository.

## Tests

- **Backend integration:** every endpoint's success and error answers; expired, reused, replaced and cancelled links; an address taken between request and confirmation; old reset and verification links dead after confirmation; a password change or reset cancelling a pending change; sessions revoked; PENDING becoming ACTIVE; SUSPENDED and ADMIN refused; both emails and their recipients; audit without addresses; avatar format, removal and presence in each response.
- **App:** both profile pages, each dialog and its errors, the pending state, the picker, the initials fallback, the confirmation page, the sidebar entry and the client tab.
- **Browser check** in both languages, at phone and desktop width.

## Release

V32 only adds nullable columns and widens a CHECK, so the previous version keeps running on the new schema. Backend and app are released together, as usual. Pending email changes are the only data a rollback leaves unused.
