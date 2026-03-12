#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"
parse_args "$@"

LOG_FILE="$(log_dir)/rollback.log"
COMPOSE_DIR="$SCRIPT_DIR/../docker"
CONTAINER_NAME="miniscript_web"
trap 'on_error "${LINENO}" "$?"; show_log_hint "$LOG_FILE"' ERR

section "Rollback"
step "Log : $LOG_FILE"
echo "[$(stamp)] rollback START (NO_COLOR=$NO_COLOR)" >> "$LOG_FILE"

require_cmd docker

if [[ ! -d "$COMPOSE_DIR" ]]; then
  err "Dossier compose introuvable: $COMPOSE_DIR"
  exit 1
fi

cd "$COMPOSE_DIR"

step "[1/3] Arrêt de la stack"
progress "Stopping services" 0.02 18
docker compose down >>"$LOG_FILE" 2>&1
ok "Services arrêtés"

step "[2/3] Vérification des conteneurs"
progress "Checking running containers" 0.02 18
if docker ps --format '{{.Names}}' | grep -qx "$CONTAINER_NAME"; then
  warn "Le conteneur '$CONTAINER_NAME' est encore présent"
else
  ok "Aucun conteneur '$CONTAINER_NAME' actif"
fi

step "[3/3] Nettoyage prudent"
progress "Pruning unused images" 0.02 18
docker image prune -f >>"$LOG_FILE" 2>&1 || true
ok "Nettoyage terminé"

ok "Rollback terminé"
