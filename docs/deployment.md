# Deployment

One EU server runs four containers (`deploy/compose.yml`): **web** (Caddy: HTTPS, the Flutter app, proxy for `/api` and `/ws`), **backend**, **postgres** and **backup**. Images are built on your machine and copied over SSH; the server needs neither the source code nor a registry. Run exactly one backend: chat delivery and rate limits live in its memory.

## 1. Prepare the server (once)

Ubuntu LTS, 4 GB RAM, SSH key login. As root:

```bash
curl -fsSL https://get.docker.com | sh
adduser --disabled-password --gecos "" deploy
usermod -aG docker deploy                 # docker access equals root: protect this user's SSH key
install -d -m 700 -o deploy -g deploy /home/deploy/.ssh
install -m 600 -o deploy -g deploy /root/.ssh/authorized_keys /home/deploy/.ssh/authorized_keys
install -d -m 750 -o deploy -g deploy /opt/anafitlab
ufw allow OpenSSH && ufw allow 80/tcp && ufw allow 443 && ufw --force enable
apt-get install -y unattended-upgrades
```

Check `ssh deploy@SERVER docker ps` from your machine, then set `PasswordAuthentication no` in `/etc/ssh/sshd_config` and reload ssh.

## 2. DNS and email

- `A` record for the app's name (e.g. `app.example.com`) pointing to the server. Add `AAAA` only if IPv6 works. It must resolve before the first start, or Caddy cannot get a certificate.
- Brevo: authenticate the domain (its DKIM and DMARC records), add the `MAIL_FROM` sender, create an SMTP key. Turn off click tracking for transactional email if it is on: it rewrites the verification and reset links.
- If Brevo restricts SMTP by IP address, authorise the server's address.

## 3. Configuration (once)

```bash
scp deploy/.env.example deploy@SERVER:/opt/anafitlab/.env
ssh deploy@SERVER
cd /opt/anafitlab && chmod 600 .env && nano .env
```

Create the backup bucket first (private, EU, preferably another provider). Store `RESTIC_PASSWORD` and the bucket keys in a password manager too: without them the backups are useless if the server is lost.

`TWO_FACTOR_KEY` (`openssl rand -hex 48`, like `JWT_SECRET`) protects the two-factor login data in the database. The stack does not start without it. Keep a copy away from the server, in the same password manager, and never change it: with a lost or changed key, authenticator codes and backup codes stop working, and two-factor login must be reset for each account that uses it (section 5).

## 4. Release

From a clean checkout of the commit to release:

```bash
deploy/release.sh app.example.com deploy@SERVER
```

It builds, copies and starts the images, and waits until they are healthy. Flyway migrates the database on start. Expect a short interruption on each release.

**Before the first release with two-factor login,** on a server set up without `TWO_FACTOR_KEY`: add it to `/opt/anafitlab/.env` (section 3). Without it the new version does not start; the old one keeps running, but the `docker compose` commands on the server fail until the key is there. If that has happened, add the key and run `./up.sh` in `/opt/anafitlab`: the new images and files are already on the server, so this finishes the release.

After that release, an app tab that was already open must be reloaded before an admin with two-factor login can sign in there: the old app does not know the code step.

After the first release:

1. Run a backup and look at the result: `docker compose --env-file .env --env-file version.env exec backup backup.sh`
2. Sign up as a coach, verify the email, invite a test client, send a chat message, reset a password.
3. Point an uptime monitor at `https://app.example.com/actuator/health`.
4. Create the admin (section 5). If `ADMIN_EMAIL` and `ADMIN_PASSWORD` were set, empty both in `.env` now.
5. When the real coach has an account, sign in as the admin (section 5) and turn off **Coach signup** in the admin area (Overview). `COACH_SIGNUP_ENABLED` in `.env` is only the starting value: once the switch has been used, the stored setting wins.

## 5. Create the admin (once)

The admin area (`/admin`) is for one account that owns nothing: no clients, invitations or content. Do not use the coach account that invited the test client.

Use one way, not both: either `ADMIN_EMAIL` and `ADMIN_PASSWORD` in `.env`, which create a new account on the first start and need nothing below, or the script, which converts a coach account. For the script, leave both variables empty.

1. After releasing a version with the admin area, sign up as a coach in the app and verify the email. Skip this if the account already exists. If coach signup is closed, set `COACH_SIGNUP_ENABLED=true` in `.env` and run `./up.sh` first.
2. Take a backup, on the server: `docker compose --env-file .env --env-file version.env exec backup backup.sh`. Go on only if it ends with `Backup finished`; if it fails (for example because the bucket is not set up yet), fix that first.
3. From your machine: `deploy/make-admin.sh deploy@SERVER owner@example.com`
4. Sign in again. The password is unchanged.

The script changes nothing and says why if the email has no account, the account is not a coach (or is already the admin), it is not active (email not verified, or suspended), or it still has data.

### Two-factor login and a lost phone

Turn it on in the admin area (`/admin` → Security) and keep the backup codes somewhere other than the phone. Sign-in and password reset then ask for a code from the authenticator app, or a backup code.

If the phone is lost:

1. **With backup codes:** sign in with one, then under Security turn two-factor login off (the password and another backup code) and on again with the new phone. This takes two unused codes; with only one left, use the script below.
2. **Without them:** from your machine, `deploy/reset-two-factor.sh deploy@SERVER owner@example.com`. It turns two-factor login off and signs the account out everywhere (a session already open can last up to 15 more minutes). Sign-in then needs only the password: turn two-factor login on again at once. No email is sent.

**If someone else may know the password,** use "Forgot password" in the app immediately after the script, before anything else, then turn two-factor login on again. Until the password is changed, it is all they need to sign in.

Someone who knows the password can also use up the limit of wrong codes (5 in 15 minutes) and so block sign-in and password reset for the account, 15 minutes at a time. The limit is kept in the backend's memory, so restarting it clears the limit: `docker compose --env-file .env --env-file version.env restart backend` in `/opt/anafitlab`. Then change the password.

The script changes nothing and says why if the email has no account or two-factor login is not on for it (a setup that was never confirmed counts as off). It asks for nothing but SSH access, so SSH access to the server is what protects the admin's second step: protect that key, and keep password login over SSH off (section 1).

## 6. Operations (on the server, in `/opt/anafitlab`)

Shorthand: `alias dc='docker compose --env-file .env --env-file version.env'`

| Task | Command |
|---|---|
| Logs | `dc logs -f --tail 100 backend` |
| Status | `dc ps` |
| Apply `.env` changes | `./up.sh` |
| List versions | `docker images anafitlab-backend` |
| Roll back | `./up.sh <version>` |
| Database console | `dc exec postgres psql -U anafitlab` |
| Suspend or reactivate a user | In the app, signed in as the admin: open the account under Coaches or Clients. Access ends at once. |
| Admin locked out by two-factor login | From your machine: `deploy/reset-two-factor.sh deploy@SERVER owner@example.com` (section 5) |
| Remove old images | `docker image rm anafitlab-backend:<version> anafitlab-web:<version> anafitlab-backup:<version>` |

**Roll back** only swaps the code, not the database. If the newer version added a migration, the older one may not work with it: take a backup before such a release, and restore it when rolling back.

A version from before the admin area ignores the **Coach signup** switch and reads only `COACH_SIGNUP_ENABLED`. Before rolling back to one, set that line in `.env` to match the switch, or closed signup may open again.

A version from before two-factor login ignores it: the password alone is enough to sign in. No database restore is needed for that rollback: the migration (V30) only adds tables, and the older version starts with them in place. Releasing the newer version again brings two-factor login back as it was.

A version from before the account profile runs on the newer database, so that rollback needs no restore either: the migration (V32) only adds two optional columns and allows one more kind of link. Avatars show as initials until the newer version returns. The older version does not cancel a pending email change when the password is changed or reset, so if the newer version returns within the hour that the link is valid, the link could still work after the password change.

## 7. Backups

Nightly at 02:30 UTC: an encrypted `pg_dump` in the bucket, kept for 14 days. A failure only shows in `dc logs backup`, so set `BACKUP_PING_URL` (e.g. healthchecks.io) to be alerted when one is missing.

Restore (replaces everything in the database):

```bash
dc exec backup restic snapshots
dc stop backend
dc exec backup restore.sh --yes [snapshot-id]   # default: latest
./up.sh
```

A client who deletes their account stays in the backups for up to 14 days; say so in the privacy policy. After restoring, delete again any account that was deleted since that backup.

On a new server: do steps 1–4 with the same `.env`, then restore.

A restored database needs the same `TWO_FACTOR_KEY` it was written with; with another one, run `deploy/reset-two-factor.sh` (section 5) for each account with two-factor login. The restore also brings back two-factor login as it was at the time of the backup, including which phone and backup codes it accepts.

## 8. Rehearse locally

```bash
deploy/release.sh app.localhost --build-only          # prints the version
deploy/rehearsal/run.sh <version>
```

Open https://app.localhost (accept the certificate warning); emails arrive at http://localhost:8026. `deploy/rehearsal/run.sh down` stops it and deletes its data.
