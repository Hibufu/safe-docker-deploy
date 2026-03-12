#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"
parse_args "$@"

LOG_FILE="$(log_dir)/deploy_stack.log"
COMPOSE_DIR="$SCRIPT_DIR/../docker"
trap 'on_error "${LINENO}" "$?"; show_log_hint "$LOG_FILE"' ERR

section "Application deployment"
step "Log : $LOG_FILE"
echo "[$(stamp)] deploy_stack START (NO_COLOR=$NO_COLOR)" >> "$LOG_FILE"

require_cmd docker
require_cmd curl

if [[ ! -d "$COMPOSE_DIR" ]]; then
  err "Dossier compose introuvable: $COMPOSE_DIR"
  exit 1
fi

if [[ ! -f "$COMPOSE_DIR/docker-compose.yml" ]]; then
  err "Fichier docker-compose.yml introuvable dans $COMPOSE_DIR"
  exit 1
fi

cd "$COMPOSE_DIR"

step "[1/4] Validation de la configuration Compose"
progress "Validating compose file" 0.02 18
docker compose config >>"$LOG_FILE" 2>&1
ok "Configuration Docker Compose valide"

step "[2/4] Pull des images"
progress "Pulling images" 0.02 18
docker compose pull >>"$LOG_FILE" 2>&1 || true
ok "Pull terminé"

step "[3/4] Lancement de la stack"
progress "Deploying stack" 0.02 18
docker compose up -d >>"$LOG_FILE" 2>&1
ok "Stack démarrée"

step "[4/4] Vérification HTTP locale"
progress "Testing web endpoint" 0.02 18
if curl -fsS http://localhost:8080 >/dev/null 2>&1; then
  ok "Service accessible sur http://localhost:8080"
else
  err "Service non accessible après déploiement"
  exit 1
fi

ok "Déploiement terminé avec succès"
