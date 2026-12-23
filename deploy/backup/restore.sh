#!/bin/sh
# Replaces the whole database with a backup: restore.sh --yes [snapshot-id]   (default: latest)
# Stop the backend first; see docs/deployment.md.
set -eu
if [ "${1:-}" != "--yes" ]; then
	echo "This REPLACES database '$PGDATABASE'. Run: restore.sh --yes [snapshot-id]" >&2
	exit 2
fi
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
restic restore "${2:-latest}" --host anafitlab --tag db --target "$dir"
dump="$dir/tmp/anafitlab.dump"
pg_restore --list "$dump" >/dev/null
# FORCE disconnects anything still connected
psql -d postgres -v ON_ERROR_STOP=1 -c "DROP DATABASE IF EXISTS \"$PGDATABASE\" WITH (FORCE)" \
	-c "CREATE DATABASE \"$PGDATABASE\""
pg_restore --exit-on-error --no-owner --dbname="$PGDATABASE" "$dump"
echo "Restore finished"
