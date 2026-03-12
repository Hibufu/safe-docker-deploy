#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"
parse_args "$@"

LOG_FILE="$SCRIPT_DIR/../logs/run_all.log"
echo "[$(stamp)] run_all START (NO_COLOR=$NO_COLOR)" >> "$LOG_FILE"

banner_main
step "RUN ALL — orchestration complète"
step "Log : $LOG_FILE"
progress "Starting" 0.6 28

# 1) Docker
step "[1/4] Vérification / installation Docker (idempotent)"
"$SCRIPT_DIR/install_docker.sh" "$@" | tee -a "$LOG_FILE"
ok "Docker prêt (installé ou déjà présent)"

# 2) Accès utilisateur
step "[2/4] Configuration accès Docker pour l'utilisateur"
"$SCRIPT_DIR/docker_user.sh" --user "$USER" "$@" | tee -a "$LOG_FILE"
ok "Accès Docker utilisateur configuré"

# 3) Déploiement stack
step "[3/4] Déploiement de la stack applicative (Docker Compose)"
"$SCRIPT_DIR/deploy_stack.sh" "$@" | tee -a "$LOG_FILE"
ok "Stack applicative déployée"

# 4) Vérification service
step "[4/4] Vérification du service (healthcheck)"
"$SCRIPT_DIR/healthcheck.sh" "$@" | tee -a "$LOG_FILE"
ok "Service vérifié et opérationnel"

ok "RUN ALL terminé — environnement prêt"
