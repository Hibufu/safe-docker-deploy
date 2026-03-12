#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"
parse_args "$@"

LOG_FILE="$(log_dir)/healthcheck.log"
trap 'on_error "${LINENO}" "$?"; show_log_hint "$LOG_FILE"' ERR

URL="http://localhost:8080"
CONTAINER_NAME="miniscript_web"

for arg in "$@"; do
  case "$arg" in
    --no-color|--quiet) ;;
    http://*|https://*) URL="$arg" ;;
    --container=*) CONTAINER_NAME="${arg#*=}" ;;
  esac
done

banner_health
step "URL testée : $URL"
step "Conteneur attendu : $CONTAINER_NAME"
step "Log : $LOG_FILE"
echo "[$(stamp)] healthcheck START url=$URL container=$CONTAINER_NAME" >> "$LOG_FILE"

require_cmd docker
require_cmd curl

step "[1/2] Vérification du conteneur"
progress "Checking container state" 0.02 18
if docker ps --format '{{.Names}}' | grep -qx "$CONTAINER_NAME"; then
  ok "Conteneur '$CONTAINER_NAME' actif"
  echo "[$(stamp)] container OK" >> "$LOG_FILE"
else
  err "Conteneur '$CONTAINER_NAME' absent ou arrêté"
  echo "[$(stamp)] container FAIL" >> "$LOG_FILE"
  exit 1
fi

step "[2/2] Vérification HTTP"
progress "Checking HTTP response" 0.02 18
if curl -fsS "$URL" >/dev/null 2>&1; then
  ok "HTTP répond correctement"
  echo "[$(stamp)] http OK" >> "$LOG_FILE"
else
  err "HTTP ne répond pas"
  echo "[$(stamp)] http FAIL" >> "$LOG_FILE"
  exit 1
fi

ok "Healthcheck validé"
