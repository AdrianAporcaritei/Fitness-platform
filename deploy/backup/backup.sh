#!/bin/sh
# Dumps the database and stores it encrypted in the restic repository, keeping 14 days.
set -eu
dump=/tmp/anafitlab.dump
trap 'rm -f "$dump"' EXIT

pg_dump --format=custom --file="$dump"
# Exit code 10 means the repository does not exist yet; anything else (wrong key, network) must stop here.
# restic retries a refused key for many minutes, hence the time limit.
code=0
timeout 60 restic cat config >/dev/null || code=$?
if [ "$code" -eq 10 ]; then
	echo "No backup repository yet: creating it"
	restic init
elif [ "$code" -ne 0 ]; then
	echo "Cannot open the backup repository (exit code $code)" >&2
	exit 1
fi
restic backup --host anafitlab --tag db "$dump"
restic forget --host anafitlab --tag db --keep-within 14d --prune
echo "Backup finished: $(date -u +%FT%TZ)"
if [ -n "${BACKUP_PING_URL:-}" ]; then
	curl -fsS -m 10 --retry 3 "$BACKUP_PING_URL" >/dev/null || echo "Backup ping failed" >&2
fi
