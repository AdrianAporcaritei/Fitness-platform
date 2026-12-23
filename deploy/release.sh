#!/usr/bin/env bash
# Builds the images on this machine and starts them on the server.
#   deploy/release.sh app.example.com user@server
#   deploy/release.sh app.example.com --build-only      (images stay in the local Docker)
set -euo pipefail
cd "$(dirname "$0")/.."

domain=${1:?usage: release.sh <domain> <user@server | --build-only>}
target=${2:?usage: release.sh <domain> <user@server | --build-only>}
remote_dir=/opt/anafitlab

if [[ $target != --build-only ]] && grep -q 'TODO_' app/lib/features/legal/legal_texts.dart; then
	echo "Fill in the TODO_ values in app/lib/features/legal/legal_texts.dart first." >&2
	exit 1
fi

version=$(git rev-parse --short=12 HEAD)
if [[ -n $(git status --porcelain) ]]; then
	if [[ $target != --build-only ]]; then
		echo "Commit your changes first: a release must match a commit." >&2
		exit 1
	fi
	version+=-dirty
fi

out=deploy/build
rm -rf "$out/backend" "$out/web"
mkdir -p "$out/backend" "$out/web"

(cd backend && ./mvnw -q -DskipTests package)
cp backend/target/backend-*.jar "$out/backend/app.jar"

(cd app && flutter build web --release --no-web-resources-cdn \
	--dart-define="API_BASE_URL=https://$domain/api/v1")
cp -r app/build/web "$out/web/site"
cp deploy/web/Caddyfile "$out/web/"

docker build -t "anafitlab-backend:$version" -f deploy/backend/Dockerfile "$out/backend"
docker build -t "anafitlab-web:$version" -f deploy/web/Dockerfile "$out/web"
docker build -t "anafitlab-backup:$version" deploy/backup
echo "Built version $version"
[[ $target == --build-only ]] && exit 0

docker save "anafitlab-backend:$version" "anafitlab-web:$version" "anafitlab-backup:$version" \
	| gzip | ssh "$target" 'gunzip | docker load'
scp deploy/compose.yml deploy/up.sh "$target:$remote_dir/"
# APP_VERSION lives in its own file so a release never touches the secrets in .env
ssh "$target" "cd $remote_dir && ./up.sh $version"
