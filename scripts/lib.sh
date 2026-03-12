#!/usr/bin/env bash

NO_COLOR=0
QUIET=0
DEMO_MODE=0

parse_args() {
  for arg in "$@"; do
    case "$arg" in
      --no-color) NO_COLOR=1 ;;
      --quiet) QUIET=1 ;;
      --demo) DEMO_MODE=1 ;;
    esac
  done
  set_styles
}

set_styles() {
  if [[ "${NO_COLOR:-0}" == "1" ]]; then
    C_RESET=""
    C_BOLD=""
    C_DIM=""
    C_RED=""
    C_GREEN=""
    C_YELLOW=""
    C_BLUE=""
    C_CYAN=""
    C_MAGENTA=""
    C_WHITE=""
    C_TEAL=""
    C_SKY=""
    C_SOFT=""
  else
    C_RESET="\033[0m"
    C_BOLD="\033[1m"
    C_DIM="\033[2m"

    C_RED="\033[38;5;203m"
    C_GREEN="\033[38;5;120m"
    C_YELLOW="\033[38;5;221m"
    C_BLUE="\033[38;5;111m"
    C_CYAN="\033[38;5;87m"
    C_MAGENTA="\033[38;5;213m"
    C_WHITE="\033[38;5;231m"

    C_TEAL="\033[38;5;50m"
    C_SKY="\033[38;5;117m"
    C_SOFT="\033[38;5;109m"
  fi
}

stamp() {
  date +"%Y-%m-%d %H:%M:%S"
}

log_dir() {
  local dir
  dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/logs"
  mkdir -p "$dir"
  echo "$dir"
}

print_line() {
  printf "%b\n" "$1"
}

banner_main() {
  print_line "${C_BOLD}${C_TEAL}"
  cat <<'EOF'
┏━┓┏━┓┏━╸┏━╸   ╺┳┓┏━┓┏━╸╻┏ ┏━╸┏━┓   ╺┳┓┏━╸┏━┓╻  ┏━┓╻ ╻
┗━┓┣━┫┣╸ ┣╸ ╺━╸ ┃┃┃ ┃┃  ┣┻┓┣╸ ┣┳┛╺━╸ ┃┃┣╸ ┣━┛┃  ┃ ┃┗┳┛
┗━┛╹ ╹╹  ┗━╸   ╺┻┛┗━┛┗━╸╹ ╹┗━╸╹┗╸   ╺┻┛┗━╸╹  ┗━╸┗━┛ ╹ 
EOF
  print_line "${C_RESET}"
  print_line "${C_DIM}${C_SOFT}Modern Bash workflow for Docker deployment, validation and rollback${C_RESET}"
  echo
}

banner_health() {
  print_line "${C_BOLD}${C_TEAL}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RESET}"
  print_line "${C_BOLD}${C_TEAL} Health Check${C_RESET}"
  print_line "${C_BOLD}${C_TEAL}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RESET}"
}

step() {
  print_line "${C_BOLD}${C_WHITE}▶ $*${C_RESET}"
}

info() {
  print_line "${C_SKY}• $*${C_RESET}"
}

ok() {
  print_line "${C_GREEN}✔ $*${C_RESET}"
}

warn() {
  print_line "${C_YELLOW}⚠ $*${C_RESET}"
}

err() {
  print_line "${C_RED}✘ $*${C_RESET}" >&2
}

section() {
  echo
  print_line "${C_BOLD}${C_SKY}━━ $* ━━${C_RESET}"
}

pause_brief() {
  if [[ "${DEMO_MODE:-0}" == "1" ]]; then
    sleep 1.2
  else
    sleep 0.25
  fi
}

spinner() {
  local label="${1:-Working}"
  local duration="${2:-2}"
  local delay=0.10
  local frames=(
    "▰▱▱▱▱▱▱▱"
    "▰▰▱▱▱▱▱▱"
    "▰▰▰▱▱▱▱▱"
    "▰▰▰▰▱▱▱▱"
    "▰▰▰▰▰▱▱▱"
    "▰▰▰▰▰▰▱▱"
    "▰▰▰▰▰▰▰▱"
    "▰▰▰▰▰▰▰▰"
    "▱▰▰▰▰▰▰▰"
    "▱▱▰▰▰▰▰▰"
    "▱▱▱▰▰▰▰▰"
    "▱▱▱▱▰▰▰▰"
    "▱▱▱▱▱▰▰▰"
    "▱▱▱▱▱▱▰▰"
    "▱▱▱▱▱▱▱▰"
  )
  local end_time=$((SECONDS + duration))
  local i=0

  while (( SECONDS < end_time )); do
    printf "\r%b%s%b %b%s%b" \
      "${C_TEAL}${C_BOLD}" "${frames[i]}" "${C_RESET}" \
      "${C_SKY}" "$label" "${C_RESET}"
    i=$(( (i + 1) % ${#frames[@]} ))
    sleep "$delay"
  done

  printf "\r%b%s%b %b%s%b\n" \
    "${C_GREEN}${C_BOLD}" "▰▰▰▰▰▰▰▰" "${C_RESET}" \
    "${C_GREEN}" "$label" "${C_RESET}"
}

require_cmd() {
  local cmd="$1"
  command -v "$cmd" >/dev/null 2>&1 || {
    err "Commande requise absente: $cmd"
    return 1
  }
}

require_root_or_sudo() {
  if [[ "${EUID:-$(id -u)}" -ne 0 ]] && ! command -v sudo >/dev/null 2>&1; then
    err "Ce script nécessite root ou sudo."
    return 1
  fi
}

safe_user() {
  echo "${SUDO_USER:-${USER:-$(id -un)}}"
}

on_error() {
  local line="$1"
  local code="$2"
  err "Échec à la ligne ${line} (code ${code}). Consulte les logs."
}

show_log_hint() {
  local logfile="$1"
  info "Log disponible : ${logfile}"
}

require_debian_family() {
  if [[ ! -f /etc/os-release ]]; then
    err "Système non compatible : /etc/os-release introuvable"
    return 1
  fi

  . /etc/os-release

  case "${ID:-}" in
    debian|ubuntu)
      return 0
      ;;
    *)
      err "Ce script est prévu pour Debian/Ubuntu. Système détecté : ${ID:-unknown}"
      return 1
      ;;
  esac
}
