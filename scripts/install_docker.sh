#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"
parse_args "$@"

LOG_FILE="$(log_dir)/install_docker.log"
trap 'on_error "${LINENO}" "$?"; show_log_hint "$LOG_FILE"' ERR

banner_main
section "Docker installation"
step "Log : $LOG_FILE"
echo "[$(stamp)] install_docker START (NO_COLOR=$NO_COLOR DEMO_MODE=$DEMO_MODE)" >> "$LOG_FILE"

require_root_or_sudo
require_debian_family
require_cmd curl
require_cmd apt-get
require_cmd systemctl

if docker --version >>"$LOG_FILE" 2>&1 && docker compose version >>"$LOG_FILE" 2>&1; then
  ok "Docker et Docker Compose sont déjà installés"
  exit 0
fi

section "System preparation"

step "[1/6] Mise à jour de l'index APT"
spinner "Updating package index" 2
sudo apt-get update >>"$LOG_FILE" 2>&1
ok "Index APT mis à jour"
pause_brief

step "[2/6] Installation des dépendances"
spinner "Installing dependencies" 2
sudo apt-get install -y \
  ca-certificates \
  curl \
  gnupg \
  lsb-release >>"$LOG_FILE" 2>&1
ok "Dépendances installées"
pause_brief

step "[3/6] Préparation du dépôt Docker"
spinner "Preparing Docker repository" 2
sudo install -m 0755 -d /etc/apt/keyrings >>"$LOG_FILE" 2>&1
curl -fsSL https://download.docker.com/linux/debian/gpg \
  | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg >>"$LOG_FILE" 2>&1
sudo chmod a+r /etc/apt/keyrings/docker.gpg >>"$LOG_FILE" 2>&1

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian $(. /etc/os-release && echo "$VERSION_CODENAME") stable" \
  | sudo tee /etc/apt/sources.list.d/docker.list >/dev/null
ok "Dépôt Docker configuré"
pause_brief

step "[4/6] Mise à jour APT avec le dépôt Docker"
spinner "Refreshing package sources" 2
sudo apt-get update >>"$LOG_FILE" 2>&1
ok "Sources APT rafraîchies"
pause_brief

step "[5/6] Installation de Docker Engine"
spinner "Installing Docker engine" 3
sudo apt-get install -y \
  docker-ce \
  docker-ce-cli \
  containerd.io \
  docker-buildx-plugin \
  docker-compose-plugin >>"$LOG_FILE" 2>&1
ok "Docker installé"
pause_brief

step "[6/6] Activation et vérification"
spinner "Starting Docker service" 2
sudo systemctl enable --now docker >>"$LOG_FILE" 2>&1

if docker --version >>"$LOG_FILE" 2>&1 && docker compose version >>"$LOG_FILE" 2>&1; then
  ok "Docker et Docker Compose opérationnels"
else
  err "Docker semble installé mais non fonctionnel"
  exit 1
fi

ok "Installation Docker terminée avec succès"
show_log_hint "$LOG_FILE"
