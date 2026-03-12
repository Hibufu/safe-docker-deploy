#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"
parse_args "$@"

LOG_FILE="$SCRIPT_DIR/../logs/docker_user.log"

# --- Parse args (ignore options, accept --user <name>) ---
USER_NAME="$USER"
NEXT_IS_USER=0

for arg in "$@"; do
  if [ "$NEXT_IS_USER" = "1" ]; then
    USER_NAME="$arg"
    NEXT_IS_USER=0
    continue
  fi

  case "$arg" in
    --user) NEXT_IS_USER=1 ;;
    --no-color) ;;  # ignore
    -* ) ;;         # ignore any other option-like arg
    * ) ;;          # ignore positional (on ne veut pas prendre une URL etc.)
  esac
done

echo "=== Ajout utilisateur au groupe docker ===" | tee -a "$LOG_FILE"
step "Utilisateur ciblé : $USER_NAME"
echo "[$(stamp)] target_user=$USER_NAME" >> "$LOG_FILE"

# Vérifie que l'utilisateur existe
if ! id "$USER_NAME" >/dev/null 2>&1; then
  err "Utilisateur '$USER_NAME' introuvable"
  echo "[$(stamp)] ERROR user not found" >> "$LOG_FILE"
  exit 1
fi

# Groupe docker
sudo groupadd docker 2>/dev/null || true

# Si déjà dans le groupe, on ne fait rien (idempotent)
if id -nG "$USER_NAME" | tr ' ' '\n' | grep -qx docker; then
  ok "Utilisateur déjà dans le groupe docker (rien à faire)"
  echo "[$(stamp)] already_in_group" >> "$LOG_FILE"
  exit 0
fi

step "Ajout de $USER_NAME au groupe docker"
progress "Updating groups" 0.8 24
sudo usermod -aG docker "$USER_NAME" >> "$LOG_FILE" 2>&1

ok "$USER_NAME ajouté au groupe docker"
warn "Déconnecte/reconnecte ta session (ou reboot) pour que ça prenne effet"
