#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"
parse_args "$@"

LOG_FILE="$SCRIPT_DIR/../logs/deploy_stack.log"
COMPOSE_DIR="$SCRIPT_DIR/../docker"

step "Déploiement de la stack (Docker Compose)"
step "Log : $LOG_FILE"
echo "[$(stamp)] deploy_stack START (NO_COLOR=$NO_COLOR)" >> "$LOG_FILE"

if [ ! -d "$COMPOSE_DIR" ]; then
  err "Dossier compose introuvable: $COMPOSE_DIR"
  exit 1
fi

cd "$COMPOSE_DIR"

step "[1/3] Pull images (pour être à jour)"
progress "Pulling images" 0.8 28
docker compose pull >> "$LOG_FILE" 2>&1 || true
ok "Pull terminé"

step "[2/3] Up -d"
progress "Deploying stack" 0.8 28
docker compose up -d >> "$LOG_FILE" 2>&1
ok "Stack lancée"

step "[3/3] Test HTTP"
progress "Testing HTTP" 0.6 28
if curl -fsS http://localhost:8080 >/dev/null; then
  ok "Service accessible sur http://localhost:8080"
else
  err "Service NON accessible (voir $LOG_FILE)"
  exit 1
fi

ok "Déploiement terminé"
