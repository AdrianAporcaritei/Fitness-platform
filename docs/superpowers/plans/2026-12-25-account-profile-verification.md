# Account profile: verification notes (2026-12-25)

First checked at 46319b8, branch `feature/account-profile`. The defects found then, and those from the final review, were fixed and checked again at 5a9c546. The suites below are from 5a9c546; the first browser check was not repeated in full (see "Second browser check").

## Suites

| Command | Result |
|---|---|
| `./mvnw test` | 1441 passed, 0 failed, 0 skipped |
| `flutter test -j 4` | 1750 passed |
| `flutter analyze` | no issues |
| `flutter build web` | built, from a clean copy of the commit |

The backend and app suites and the web build ran at the same time.

## Browser check

Release web build in headless Chromium, the backend with the `local` profile on a new database (V1–V32 applied), and Mailpit. Limits per IP address were raised; the limits per account were the real ones.

- **Avatar:** a coach (1280 px) and a client (390 px) picked one and went back to initials. The coach's sidebar and the client's Profile tab followed at once. The coach saw the client's icon on the dashboard, in the client list, in the conversation list and on the client's page, and the initials in the client list after removal. An unknown key showed initials.
- **Name:** changed; the card and the sidebar followed. An empty first name was refused.
- **Password:** a wrong current password was refused at its field. After the change this session stayed; the other one landed on the login page when reloaded. The old password stopped working.
- **Email:** the current address and a used one were refused at the field. An address in capitals with spaces around it was normalized. The confirmation went to the new address, the notice to the old one, without naming the new one. After confirming, both sessions of the account ended on reload; the new email signed in and the old one did not.
- **Links:** a cancelled link, a used link and a link from before a password change all showed the invalid-link page. An unused email verification link from before the change was refused.
- **Link opened in the same browser:** the page kept "Email changed" and offered the login page. The other open tab kept working until reloaded.
- **Link opened while signed in as another account:** the change succeeded and that account stayed signed in.
- **Sessions without a reload:** with access tokens shortened to 25 seconds, an open session was sent to the login page at its first action after the token expired, both after a password change and after an email confirmation. With the real setting this takes up to 15 minutes, as the spec says.
- **Limit:** the third resend after a request was refused with the 429 message.
- **Languages and widths:** the coach page and its dialogs, with a long name and email, in Romanian at 390 px and in English at 390 and 1280 px; Romanian at 1280 px with a short name. The client page in Romanian at 390 and 1280 px and in English at 390 px. Nothing overflowed or was cut on the new screens; the drawer and the sidebar shorten a long name with "…".
- **Privacy:** the backend log had no test address and no `token=`. No audit row had a test address (counted before the last scenario, the shortened tokens).

## Second browser check (after the fixes)

Same setup, new database, pixel ratio 1, 390 and 1280 px, Romanian.

- **Coach's avatar:** the client sees it beside the coach's name in Messages, and the coach sees the client's there. An ended conversation shows it faded.
- **Small icons:** now decoded at the size they are drawn. Compared side by side with the old way at 32 and 36 px, details are clearer at pixel ratio 1 and not blurred at 2.
- **Avatar picker:** the focus ring is white, contrast 15.8:1 against the dialog. The avatar in use keeps its orange ring; when it also has the focus, both rings show.
- **"Needs attention":** the names of invitations and clients line up.
- **Link opened while signed in as another account:** the text now says to use the new address the next time they sign in to that account, above "Go home".
- **Former clients** (user decision, changes decision #32): the list shows no email, "—" in the table and no line on a phone. Searching by the address finds nothing, by name it finds the client.

Covered by tests only: the notice goes only to a confirmed old address, cancelling an email change when the server cannot be reached afterwards, the confirmation request without the session token, a profile edit racing a confirmation, "Parola actuală" and the invalid-link text.

Seen, but not part of this feature: at 390 px in Romanian the client's "Antrenamente" tab label breaks in the middle of the word.

## Not checked

- Phones, Safari, Firefox and a real screen reader.
- An expired link, an address taken between request and confirmation, a suspended account, an ADMIN account, and a password reset cancelling a change: not tried in the browser.
- Upgrading a database that already has data to V32.
- Avatar changes in the English interface (the picker was only opened there).
- The new texts of the second check in English in the browser.
