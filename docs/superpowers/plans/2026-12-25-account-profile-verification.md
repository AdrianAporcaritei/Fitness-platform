# Account profile: verification notes (2026-12-25)

Checked at 46319b8, branch `feature/account-profile`. Defects found are listed below; none is fixed yet.

## Suites

| Command | Result |
|---|---|
| `./mvnw test` | 1438 passed, 0 failed, 0 skipped |
| `flutter test -j 4` | 1737 passed |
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

## Defects

1. **A client does not see their current coach's avatar.** Messages shows the coach's name without it, at 390 and 1280 px. The only place a client sees it is "Past conversations", after the relationship ended.
2. **Icons look rough at 32–36 px on a normal-density screen** (dashboard, sidebar): fine details break up. They are sharp at double density.
3. **The keyboard focus ring in the avatar picker is hard to see:** dark grey on the dark dialog, contrast 1.4:1. The keyboard itself works.
4. **"Needs attention":** invitation rows start 42 px to the left of client rows, because they have no avatar.
5. **Wording:** in Romanian the password field is "Parola actuală" but its error says "Parola curentă". When the link is opened while signed in as another account, the text says "Sign in with it" but the button says "Go home".

Seen, but not part of this feature: at 390 px in Romanian the client's "Antrenamente" tab label breaks in the middle of the word.

## Not checked

- Phones, Safari, Firefox and a real screen reader.
- An expired link, an address taken between request and confirmation, a suspended account, an ADMIN account, and a password reset cancelling a change: not tried in the browser.
- Upgrading a database that already has data to V32.
- Avatar changes in the English interface (the picker was only opened there).
