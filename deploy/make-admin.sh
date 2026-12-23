#!/usr/bin/env bash
# Turns an empty coach account on the server into the ADMIN. Take a backup first.
#   deploy/make-admin.sh user@server owner@example.com
set -euo pipefail
cd "$(dirname "$0")"

usage="usage: make-admin.sh <user@server> <email>"
target=${1:?$usage}
email=${2:?$usage}
if [[ $email == *[[:cntrl:]]* ]]; then
	echo "The email must not contain line breaks or control characters." >&2
	exit 1
fi

quote="'"
sql_email=${email//$quote/$quote$quote}

# The email goes over stdin, never on a remote command line.
{
	printf "SELECT set_config('anafitlab.admin_email', '%s', false);\n" "$sql_email"
	cat make-admin.sql
} | ssh "$target" "cd /opt/anafitlab && docker compose --env-file .env --env-file version.env exec -T postgres psql -X -v ON_ERROR_STOP=1 -U anafitlab -d anafitlab"
echo "Done. Sign in again: the account is now the ADMIN."
