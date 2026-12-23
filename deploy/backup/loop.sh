#!/bin/sh
# Runs backup.sh every day at 02:30 UTC. A failure is logged and retried the next day;
# set BACKUP_PING_URL so that a missed backup raises an alert.
trap 'exit 0' TERM INT
while true; do
	now=$(date -u +%s)
	next=$((now - now % 86400 + 9000))
	[ "$next" -gt "$now" ] || next=$((next + 86400))
	sleep $((next - now)) &
	wait $!
	backup.sh || echo "BACKUP FAILED: $(date -u +%FT%TZ)" >&2
done
