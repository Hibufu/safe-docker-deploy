#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"
parse_args "$@"

LOG_FILE="$(log_dir)/docker_user.log"
trap 'on_error "${LINENO}" "$?"; show_log_hint "$LOG_FILE"' ERR

USER_NAME="$(safe_user)"
NEXT_IS_USER=0

for arg in "$@"; do
  if [[ "$NEXT_IS_USER" == "1" ]]; then
    USER_NAME="$arg"
    NEXT_IS_USER=0
    continue
  fi

  case "$arg" in
    --user) NEXT_IS_USER=1 ;;
    --no-color|--quiet) ;;
    -*) ;;
    *) ;;
  esac
done

section "Docker user access"
step "Utilisateur ciblé : $USER_NAME"
step "Log : $LOG_FILE"
echo "[$(stamp)] docker_user START target_user=$USER_NAME" >> "$LOG_FILE"

require_root_or_sudo
require_cmd id
require_cmd getent

if ! id "$USER_NAME" >/dev/null 2>&1; then
  err "Utilisateur '$USER_NAME' introuvable"
  exit 1
fi

step "[1/3] Vérification du groupe docker"
progress "Checking docker group" 0.02 18
sudo groupadd docker 2>/dev/null || true
ok "Groupe docker prêt"

step "[2/3] Vérification de l'appartenance utilisateur"
progress "Checking group membership" 0.02 18
if id -nG "$USER_NAME" | tr ' ' '\n' | grep -qx docker; then
  ok "Utilisateur déjà dans le groupe docker"
  exit 0
fi

step "[3/3] Ajout de l'utilisateur au groupe docker"
progress "Updating user groups" 0.02 18
sudo usermod -aG docker "$USER_NAME" >>"$LOG_FILE" 2>&1
ok "$USER_NAME ajouté au groupe docker"

warn "Déconnecte/reconnecte ta session pour appliquer le nouveau groupe"
