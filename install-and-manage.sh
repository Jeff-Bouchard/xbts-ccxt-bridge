#!/usr/bin/env bash
# One-shot installer and manager for BitShares Bridge + OctoBot on Windows (Git Bash)
# Location: project root (bitshares-ccxt-bridge)

set -Eeuo pipefail
IFS=$'\n\t'

# -----------------------------
# Helpers
# -----------------------------
SCRIPT_DIR=$(cd -- "$(dirname -- "$0")" && pwd -P)
cd "$SCRIPT_DIR"

COLOR_GREEN='\033[0;32m'
COLOR_YELLOW='\033[1;33m'
COLOR_BLUE='\033[0;34m'
COLOR_RED='\033[0;31m'
COLOR_RESET='\033[0m'

info() { echo -e "${COLOR_BLUE}ℹ️  $*${COLOR_RESET}"; }
ok() { echo -e "${COLOR_GREEN}✅ $*${COLOR_RESET}"; }
warn() { echo -e "${COLOR_YELLOW}⚠️  $*${COLOR_RESET}"; }
err() { echo -e "${COLOR_RED}❌ $*${COLOR_RESET}"; }

exists() { command -v "$1" >/dev/null 2>&1; }

port_in_use() {
  local port="$1"
  netstat -an 2>/dev/null | grep -E ":${port} .*LISTEN" >/dev/null 2>&1
}

open_url() {
  local url="$1"
  cmd.exe /c start "" "$url" >/dev/null 2>&1 || true
}

# Paths
VENV_DIR="$SCRIPT_DIR/octobot-bitshares-env"
VENV_ACTIVATE_POSIX="$VENV_DIR/Scripts/activate"
VENV_PY="$VENV_DIR/Scripts/python.exe"
VENV_PIP="$VENV_DIR/Scripts/pip.exe"
TENT_MGR_EXE="$VENV_DIR/Scripts/OctoBot-Tentacles-Manager.exe"
BITSHARES_TENTACLE_SRC="$SCRIPT_DIR/octobot-tentacle/Trading/Exchange/bitshares_exchange"

# Guess user tentacles directory (POSIX style for Git Bash)
USER_TENT_DIR="/c/Users/${USERNAME}/AppData/Local/OctoBot/tentacles/Trading/Exchange"
BITSHARES_TENTACLE_DST="$USER_TENT_DIR/bitshares_exchange"

# -----------------------------
# Steps
# -----------------------------

step_venv_create_install() {
  info "Setting up Python virtual environment at: $VENV_DIR"
  rm -rf "$VENV_DIR"
  if exists py; then
    info "Creating venv with 'py -3.11' (fallback to 'python')"
    py -3.11 -m venv "$VENV_DIR" || python -m venv "$VENV_DIR"
  else
    info "Creating venv with 'python'"
    python -m venv "$VENV_DIR"
  fi
  # shellcheck disable=SC1090
  source "$VENV_ACTIVATE_POSIX"
  ok "Virtual environment created and activated"

  info "Upgrading pip/setuptools/wheel ..."
  python -m pip install --upgrade pip setuptools wheel

  info "Installing OctoBot and Tentacles Manager ..."
  pip install "OctoBot==2.0.12" OctoBot-Tentacles-Manager
  ok "OctoBot + Tentacles Manager installed"
}

step_bridge_build() {
  info "Building BitShares Bridge (npm install + npm run build) ..."
  if ! exists npm; then err "npm not found. Install Node.js from https://nodejs.org/"; return 1; fi
  npm install
  npm run build
  ok "Bridge built"
}

step_copy_tentacle() {
  info "Installing BitShares tentacle by copying .py source ..."
  if [ ! -d "$BITSHARES_TENTACLE_SRC" ]; then
    err "Tentacle source not found at: $BITSHARES_TENTACLE_SRC"
    return 1
  fi
  mkdir -p "$USER_TENT_DIR"
  rm -rf "$BITSHARES_TENTACLE_DST"
  cp -r "$BITSHARES_TENTACLE_SRC" "$USER_TENT_DIR/"
  ok "Tentacle copied to: $BITSHARES_TENTACLE_DST"
}

step_start_bridge_here() {
  info "Starting BitShares Bridge in this terminal ..."
  ./start.sh
}

step_start_octobot_here() {
  info "Starting OctoBot in this terminal ..."
  if [ ! -f "$VENV_ACTIVATE_POSIX" ]; then err "Venv not found at $VENV_DIR. Run step 1 first."; return 1; fi
  # shellcheck disable=SC1090
  source "$VENV_ACTIVATE_POSIX"
  python -c "import octobot.cli; octobot.cli.main()"
}

step_status() {
  echo ""
  info "Bridge status:"
  if curl -s http://localhost:8787/describe | grep -q 'bitshares-dex'; then
    ok "Bridge: RUNNING at http://localhost:8787"
  else
    warn "Bridge: NOT RUNNING"
  fi
  echo ""
  info "OctoBot web UI status:"
  if curl -sI http://localhost:5001 | head -1 | grep -q "200\|302"; then
    ok "OctoBot UI: ACCESSIBLE at http://localhost:5001"
  else
    warn "OctoBot UI: NOT ACCESSIBLE"
  fi
}

step_open_ui() {
  open_url "http://localhost:5001"
}

print_menu() {
  echo ""
  echo "================= Install & Manage (Git Bash) ================="
  echo "Project: $SCRIPT_DIR"
  echo "Venv:    $VENV_DIR"
  echo "Tentacle: $BITSHARES_TENTACLE_SRC -> $BITSHARES_TENTACLE_DST"
  echo "---------------------------------------------------------------"
  echo "1) Create venv + install OctoBot + Tentacles Manager"
  echo "2) Build Bridge (npm install + npm run build)"
  echo "3) Install BitShares tentacle (copy .py to user tentacles)"
  echo "4) Start Bridge (here)"
  echo "5) Start OctoBot (here)"
  echo "6) Status (Bridge/UI)"
  echo "7) Open OctoBot UI"
  echo "0) Exit"
  echo "---------------------------------------------------------------"
}

main() {
  while true; do
    print_menu
    read -rp "Select an option: " choice
    case "$choice" in
      1) step_venv_create_install ;;
      2) step_bridge_build ;;
      3) step_copy_tentacle ;;
      4) step_start_bridge_here ;;
      5) step_start_octobot_here ;;
      6) step_status ;;
      7) step_open_ui ;;
      0) echo "Bye"; exit 0 ;;
      *) echo "Invalid choice" ;;
    esac
  done
}

main "$@"
