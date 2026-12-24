#!/usr/bin/env bash
# Turns two-factor login off for an account on the server that lost its phone and backup codes.
#   deploy/reset-two-factor.sh user@server owner@example.com
set -euo pipefail
cd "$(dirname "$0")"

usage="usage: reset-two-factor.sh <user@server> <email>"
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
	printf "SELECT set_config('anafitlab.two_factor_email', '%s', false);\n" "$sql_email"
	cat reset-two-factor.sql
} | ssh "$target" "cd /opt/anafitlab && docker compose --env-file .env --env-file version.env exec -T postgres psql -X -v ON_ERROR_STOP=1 -U anafitlab -d anafitlab"
echo "Done. The account is signed out everywhere, and signing in now needs only the password. Turn two-factor login on again in /admin → Security."
echo "If someone else may know the password, first use \"Forgot password\" in the app, right now."
