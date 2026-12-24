#!/usr/bin/env bash
# Runs the production stack on this machine: https://app.localhost (accept the certificate warning),
# emails at http://localhost:8026. Build the images first: deploy/release.sh app.localhost --build-only
#   run.sh <version>     start          run.sh down     stop and delete the rehearsal data
#   run.sh compose ...   any other docker compose command
set -euo pipefail
cd "$(dirname "$0")/.."
dir=build/rehearsal
compose() {
	docker compose -p anafitlab-rehearsal --env-file "$dir/.env" --env-file "$dir/version.env" \
		-f compose.yml -f rehearsal/compose.yml "$@"
}
# An .env from before two-factor login: compose refuses every command, "down" too, without this key
if [[ -f $dir/.env ]] && ! grep -q '^TWO_FACTOR_KEY=' "$dir/.env"; then
	echo "TWO_FACTOR_KEY=$(openssl rand -hex 48)" >> "$dir/.env"
fi
case ${1:?usage: run.sh <version> | down | compose ...} in
	down) compose down --volumes; exit ;;
	compose) shift; compose "$@"; exit ;;
esac
mkdir -p "$dir"
echo "APP_VERSION=$1" > "$dir/version.env"
if [[ ! -f $dir/.env ]]; then
	cat > "$dir/.env" <<-EOF
		APP_DOMAIN=app.localhost
		CADDY_GLOBAL_OPTIONS=local_certs
		DB_PASSWORD=$(openssl rand -hex 24)
		JWT_SECRET=$(openssl rand -hex 48)
		TWO_FACTOR_KEY=$(openssl rand -hex 48)
		MAIL_HOST=mailpit
		MAIL_PORT=1025
		MAIL_USERNAME=rehearsal
		MAIL_PASSWORD=rehearsal
		MAIL_FROM=no-reply@app.localhost
		ADMIN_EMAIL=admin@example.com
		ADMIN_PASSWORD=$(openssl rand -hex 12)
		COACH_SIGNUP_ENABLED=true
		RESTIC_REPOSITORY=s3:http://s3:9000/backups
		RESTIC_PASSWORD=$(openssl rand -hex 24)
		BACKUP_S3_KEY_ID=rehearsal
		BACKUP_S3_SECRET=$(openssl rand -hex 24)
	EOF
	openssl req -x509 -newkey rsa:2048 -nodes -days 365 -subj /CN=mailpit -addext subjectAltName=DNS:mailpit \
		-keyout "$dir/key.pem" -out "$dir/cert.pem" 2>/dev/null
	chmod 644 "$dir/key.pem"
fi
compose up -d --wait --wait-timeout 90
