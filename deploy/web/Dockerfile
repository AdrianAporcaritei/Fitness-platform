# Build context: deploy/build/web, holding the Flutter build (site/) and the Caddyfile (see release.sh)
FROM caddy:2-alpine
COPY Caddyfile /etc/caddy/Caddyfile
COPY site /srv
