#!/usr/bin/env bash
set -euo pipefail

ENV_FILE="${1:-infra/.env}"
COMPOSE_BASE="infra/docker-compose.yml"
COMPOSE_ADMIN="infra/docker-compose.admin.yml"

if [[ ! -f "$ENV_FILE" ]]; then
  echo "Env-Datei nicht gefunden: $ENV_FILE" >&2
  exit 1
fi

# shellcheck disable=SC1090
set -a
source "$ENV_FILE"
set +a

if [[ -z "${FLARUM_EXTENSIONS:-}" ]]; then
  echo "FLARUM_EXTENSIONS ist leer. Nichts zu installieren."
  echo "Beispiel: FLARUM_EXTENSIONS=vendor/extension-a vendor/extension-b"
  exit 0
fi

echo "Installiere Flarum-Extensions: ${FLARUM_EXTENSIONS}"
docker compose --env-file "$ENV_FILE" -f "$COMPOSE_BASE" -f "$COMPOSE_ADMIN" exec -T flarum \
  sh -lc "composer require --no-interaction --prefer-dist ${FLARUM_EXTENSIONS}"

echo "Leere Flarum-Cache"
docker compose --env-file "$ENV_FILE" -f "$COMPOSE_BASE" -f "$COMPOSE_ADMIN" exec -T flarum php flarum cache:clear

echo "Fertig. Aktive Extensions im Flarum-Admin prüfen."
