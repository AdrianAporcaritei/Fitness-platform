#!/usr/bin/env bash
# On the server: up.sh [version]. Starts that version (default: the current one). Also used to roll back.
set -euo pipefail
cd "$(dirname "$0")"
if [[ -n ${1:-} ]]; then
	docker image inspect "anafitlab-backend:$1" "anafitlab-web:$1" "anafitlab-backup:$1" >/dev/null
	echo "APP_VERSION=$1" > version.env
fi
docker compose --env-file .env --env-file version.env up -d --wait --wait-timeout 240
docker compose --env-file .env --env-file version.env ps
