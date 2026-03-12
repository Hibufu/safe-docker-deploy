#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"
parse_args "$@"

LOG_FILE="$(log_dir)/run_all.log"
TARGET_USER="$(safe_user)"

trap 'on_error "${LINENO}" "$?"; show_log_hint "$LOG_FILE"' ERR

banner_main
section "Full workflow"
step "Utilisateur cible : $TARGET_USER"
step "Log : $LOG_FILE"
echo "[$(stamp)] run_all START target_user=$TARGET_USER NO_COLOR=$NO_COLOR DEMO_MODE=$DEMO_MODE" >> "$LOG_FILE"

pause_brief

section "[1/4] Docker setup"
step "Checking and installing Docker if needed"
spinner "Preparing Docker environment" 2
pause_brief
"$SCRIPT_DIR/install_docker.sh" "$@" | tee -a "$LOG_FILE"
ok "Docker prêt"
pause_brief

section "[2/4] User access"
step "Configuring Docker access for user: $TARGET_USER"
spinner "Updating Docker user permissions" 2
pause_brief
"$SCRIPT_DIR/docker_user.sh" --user "$TARGET_USER" "$@" | tee -a "$LOG_FILE"
ok "Accès utilisateur Docker prêt"
pause_brief

section "[3/4] Application deployment"
step "Deploying application stack"
spinner "Deploying containers" 2
pause_brief
"$SCRIPT_DIR/deploy_stack.sh" "$@" | tee -a "$LOG_FILE"
ok "Stack déployée"
pause_brief

section "[4/4] Final validation"
step "Running health check"
spinner "Checking service health" 2
pause_brief
"$SCRIPT_DIR/healthcheck.sh" "$@" | tee -a "$LOG_FILE"
ok "Service vérifié"
pause_brief

print_line ""
print_line "${C_BOLD}${C_GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RESET}"
print_line "${C_BOLD}${C_GREEN}✅ Environment ready${C_RESET}"
print_line "${C_DIM}Application expected on: http://localhost:8080${C_RESET}"
print_line "${C_DIM}Logs directory: $(log_dir)${C_RESET}"
print_line "${C_BOLD}${C_GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RESET}"
