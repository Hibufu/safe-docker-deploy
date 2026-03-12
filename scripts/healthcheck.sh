#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

# --- Parse options + URL ---
NO_COLOR_LOCAL=0
URL="http://localhost:8080"

for arg in "$@"; do
  case "$arg" in
    --no-color) NO_COLOR_LOCAL=1 ;;
    http://*|https://*) URL="$arg" ;;
  esac
done

# appliquer no-color si demandé
if [ "$NO_COLOR_LOCAL" = "1" ]; then
  NO_COLOR=1
fi
set_styles

LOG_FILE="$SCRIPT_DIR/../logs/healthcheck.log"

banner_health
step "Healthcheck du service"
step "URL testée : $URL"
step "Log : $LOG_FILE"

echo "[$(stamp)] Healthcheck lancé sur $URL (NO_COLOR=$NO_COLOR)" >> "$LOG_FILE"

progress "Running healthcheck" 1 20

if docker ps --format '{{.Names}}' | grep -q miniscript_web; then
  ok "Conteneur miniscript_web présent"
  echo "[$(stamp)] container OK" >> "$LOG_FILE"
else
  err "Conteneur miniscript_web ABSENT"
  echo "[$(stamp)] container FAIL" >> "$LOG_FILE"
  exit 1
fi

if curl -fsS "$URL" >/dev/null; then
  ok "HTTP répond correctement"
  echo "[$(stamp)] http OK" >> "$LOG_FILE"
  exit 0
else
  err "HTTP ne répond PAS"
  echo "[$(stamp)] http FAIL" >> "$LOG_FILE"
  exit 1
fi
