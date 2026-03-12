#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"
parse_args "$@"

LOG_FILE="$SCRIPT_DIR/../logs/install_docker.log"

banner_main
step "Installation Docker (mode idempotent)"
step "Log : $LOG_FILE"
echo "[$(stamp)] install_docker START (NO_COLOR=$NO_COLOR)" >> "$LOG_FILE"

log() { echo "[$(stamp)] $*" >> "$LOG_FILE"; }

# --- Détection Docker ---
step "Détection de Docker existant"
progress "Checking Docker" 0.8 24

if command -v docker >/dev/null 2>&1 \
   && systemctl is-active --quiet docker \
   && docker compose version >/dev/null 2>&1; then

  ok "Docker est déjà installé et fonctionnel"
  log "Docker already installed – skipping installation"
  exit 0
else
  warn "Docker non détecté ou incomplet – installation requise"
  log "Docker missing or incomplete – proceeding with install"
fi

# --- Installation ---
step "[1/6] Mise à jour des paquets"
progress "Updating packages" 1.0 28
log "apt update && apt upgrade"
sudo apt update >> "$LOG_FILE" 2>&1
sudo apt upgrade -y >> "$LOG_FILE" 2>&1
ok "Paquets à jour"

step "[2/6] Dépendances"
progress "Installing dependencies" 0.8 28
sudo apt install -y ca-certificates curl gnupg lsb-release >> "$LOG_FILE" 2>&1
ok "Dépendances installées"

step "[3/6] Clé GPG Docker"
progress "Adding Docker GPG key" 0.8 28
sudo mkdir -p /etc/apt/keyrings >> "$LOG_FILE" 2>&1
curl -fsSL https://download.docker.com/linux/debian/gpg \
  | sudo gpg --dearmor --yes -o /etc/apt/keyrings/docker.gpg >> "$LOG_FILE" 2>&1
ok "Clé GPG Docker ajoutée"

step "[4/6] Dépôt Docker"
progress "Adding Docker repository" 0.6 28
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
https://download.docker.com/linux/debian $(lsb_release -cs) stable" \
| sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt update >> "$LOG_FILE" 2>&1
ok "Dépôt Docker configuré"

step "[5/6] Installation Docker Engine + Compose"
progress "Installing Docker" 1.0 28
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin >> "$LOG_FILE" 2>&1
ok "Docker installé"

step "[6/6] Vérification finale"
progress "Verifying installation" 0.6 28
if docker --version >> "$LOG_FILE" 2>&1 && docker compose version >> "$LOG_FILE" 2>&1; then
  ok "Docker et Docker Compose opérationnels"
else
  err "Docker installé mais non fonctionnel (voir log)"
  exit 1
fi

ok "Installation Docker terminée avec succès"
