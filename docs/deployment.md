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

## 4. Release

From a clean checkout of the commit to release:

```bash
deploy/release.sh app.example.com deploy@SERVER
```

It builds, copies and starts the images, and waits until they are healthy. Flyway migrates the database on start. Expect a short interruption on each release.

After the first release:

1. Run a backup and look at the result: `docker compose --env-file .env --env-file version.env exec backup backup.sh`
2. Sign up as a coach, verify the email, invite a test client, send a chat message, reset a password.
3. Point an uptime monitor at `https://app.example.com/actuator/health`.
4. Empty `ADMIN_EMAIL` and `ADMIN_PASSWORD` in `.env`.
5. When the real coach has an account, set `COACH_SIGNUP_ENABLED=false`. Apply `.env` changes with `./up.sh`.

## 5. Operations (on the server, in `/opt/anafitlab`)

Shorthand: `alias dc='docker compose --env-file .env --env-file version.env'`

| Task | Command |
|---|---|
| Logs | `dc logs -f --tail 100 backend` |
| Status | `dc ps` |
| Apply `.env` changes | `./up.sh` |
| List versions | `docker images anafitlab-backend` |
| Roll back | `./up.sh <version>` |
| Database console | `dc exec postgres psql -U anafitlab` |
| Suspend a user | `UPDATE app_user SET status = 'SUSPENDED' WHERE email = '…';` (existing sessions end within 15 minutes) |
| Remove old images | `docker image rm anafitlab-backend:<version> anafitlab-web:<version> anafitlab-backup:<version>` |

**Roll back** only swaps the code, not the database. If the newer version added a migration, the older one may not work with it: take a backup before such a release, and restore it when rolling back.

## 6. Backups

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

## 7. Rehearse locally

```bash
deploy/release.sh app.localhost --build-only          # prints the version
deploy/rehearsal/run.sh <version>
```

Open https://app.localhost (accept the certificate warning); emails arrive at http://localhost:8026. `deploy/rehearsal/run.sh down` stops it and deletes its data.
