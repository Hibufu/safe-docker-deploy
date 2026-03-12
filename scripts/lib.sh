#!/bin/bash

# =========================
# MiniScript-Deploiement lib
# - Colors + no-color mode
# - Pretty helpers
# - Fake progress bar
# =========================

# NO_COLOR can be set by:
# - passing --no-color to scripts that use parse_args
# - export NO_COLOR=1
NO_COLOR="${NO_COLOR:-0}"

# --- Styles (ANSI), disabled if NO_COLOR=1 ---
set_styles() {
  if [ "$NO_COLOR" = "1" ]; then
    BOLD=""; RESET=""
    RED=""; GREEN=""; YELLOW=""; BLUE=""; CYAN=""
  else
    BOLD="\033[1m"; RESET="\033[0m"
    RED="\033[31m"; GREEN="\033[32m"; YELLOW="\033[33m"
    BLUE="\033[34m"; CYAN="\033[36m"
  fi
}

stamp() { date +"%Y-%m-%d %H:%M:%S"; }

step() { echo -e "${BLUE}${BOLD}[$(stamp)] ▶ $*${RESET}"; }
ok()   { echo -e "${GREEN}${BOLD}[$(stamp)] ✔ $*${RESET}"; }
warn() { echo -e "${YELLOW}${BOLD}[$(stamp)] ! $*${RESET}"; }
err()  { echo -e "${RED}${BOLD}[$(stamp)] ✖ $*${RESET}"; }

banner() {
  echo -e "${CYAN}${BOLD}"
  cat <<'EOF'
  ____                 _    _     _     
 |  _ \ _   _ _ __    / \  | |   | |    
 | |_) | | | | '_ \  / _ \ | |   | |    
 |  _ <| |_| | | | |/ ___ \| |___| |___ 
 |_| \_\\__,_|_| |_/_/   \_\_____|_____|
                                        

EOF
  echo -e "${RESET}"
}

banner_main() {
  echo -e "${CYAN}${BOLD}"
  cat <<'EOF'

  __  __ ___ _   _ ___ ____   ____ ____  ___ ____ _____    
 |  \/  |_ _| \ | |_ _/ ___| / ___|  _ \|_ _|  _ \_   _|   
 | |\/| || ||  \| || |\___ \| |   | |_) || || |_) || |     
 | |  | || || |\  || | ___) | |___|  _ < | ||  __/ | |     
 |_|  |_|___|_| \_|___|____/ \____|_| \_\___|_|    |_| _   
   __| | ___ _ __ | | ___ (_) ___ _ __ ___   ___ _ __ | |_ 
  / _` |/ _ \ '_ \| |/ _ \| |/ _ \ '_ ` _ \ / _ \ '_ \| __|
 | (_| |  __/ |_) | | (_) | |  __/ | | | | |  __/ | | | |_ 
  \__,_|\___| .__/|_|\___/|_|\___|_| |_| |_|\___|_| |_|\__|

EOF
  echo -e "${RESET}"
}

banner_health() {
  echo -e "${CYAN}${BOLD}"
  cat <<'EOF'

          _   _            _ _   _                                
    _    | | | | ___  __ _| | |_| |__   ___ __ _ _ __ ___     _   
  _| |_  | |_| |/ _ \/ _` | | __| '_ \ / __/ _` | '__/ _ \  _| |_ 
 |_   _| |  _  |  __/ (_| | | |_| | | | (_| (_| | | |  __/ |_   _|
   |_|   |_| |_|\___|\__,_|_|\__|_| |_|\___\__,_|_|  \___|   |_|  
                                                                  

EOF
  echo -e "${RESET}"
}

# Parse common args (call this early in scripts)
parse_args() {
  for arg in "$@"; do
    case "$arg" in
      --no-color) NO_COLOR=1 ;;
    esac
  done
  set_styles
}

# Fake progress bar: progress "Label" seconds steps
# Example: progress "Installing" 2 20
# Fake modern progress bar (single-line, clean)
# progress "Label" seconds width
# Example: progress "Installing" 1.2 28
progress() {
  local label="${1:-Working}"
  local seconds="${2:-1.5}"
  local width="${3:-28}"

  # If stdout is not a TTY (CI logs), avoid carriage return spam
  if [ ! -t 1 ]; then
    echo "${label}... (progress)"
    sleep "$seconds"
    echo "${label}... done"
    return 0
  fi

  # Characters (modern look)
  local filled_char="▰"
  local empty_char="▱"

  local steps=30
  local sleep_time
  sleep_time=$(awk "BEGIN {print ${seconds}/${steps}}")

  local i=0
  while [ $i -le $steps ]; do
    local percent=$((i*100/steps))
    local filled=$((percent*width/100))
    local empty=$((width-filled))

    # Build bar safely (no seq edge cases)
    local bar=""
    local j=0
    while [ $j -lt $filled ]; do bar="${bar}${filled_char}"; j=$((j+1)); done
    j=0
    while [ $j -lt $empty ]; do bar="${bar}${empty_char}"; j=$((j+1)); done

    # One clean line, overwrite itself
    echo -ne "${BOLD}${label}${RESET} ${bar} ${percent}%\r"
    sleep "$sleep_time"
    i=$((i+1))
  done
  echo ""  # finalize line
}


# Initialize styles by default (in case script forgets to call parse_args)
set_styles
