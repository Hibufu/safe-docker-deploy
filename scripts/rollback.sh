#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"
parse_args "$@"

LOG_FILE="$SCRIPT_DIR/../logs/rollback.log"
COMPOSE_DIR="$SCRIPT_DIR/../docker"

step "Rollback de la stack"
step "Log : $LOG_FILE"
echo "[$(stamp)] rollback START (NO_COLOR=$NO_COLOR)" >> "$LOG_FILE"

if [ ! -d "$COMPOSE_DIR" ]; then
  err "Dossier compose introuvable: $COMPOSE_DIR"
  exit 1
fi

cd "$COMPOSE_DIR"

step "[1/3] docker compose down"
progress "Stopping services" 0.8 28
docker compose down >> "$LOG_FILE" 2>&1
ok "Services stoppés"

step "[2/3] Vérification conteneur"
progress "Checking containers" 0.5 28
if docker ps --format '{{.Names}}' | grep -q miniscript_web; then
  warn "miniscript_web est encore présent"
else
  ok "Aucun conteneur miniscript_web actif"
fi

step "[3/3] Nettoyage safe (images inutilisées)"
progress "Cleaning (safe)" 0.6 28
docker image prune -f >> "$LOG_FILE" 2>&1 || true
ok "Nettoyage terminé"

ok "Rollback terminé"
