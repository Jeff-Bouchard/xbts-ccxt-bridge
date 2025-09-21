#!/usr/bin/env bash
# Git Bash compatible manager for BitShares Bridge + OctoBot on Windows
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

kill_port() {
  local port="$1"
  if exists npx; then
    npx kill-port "$port" >/dev/null 2>&1 || true
  elif [ -f "scripts/kill-port.js" ]; then
    node scripts/kill-port.js "$port" || true
  fi
}

open_url() {
  local url="$1"
  # Open with default Windows browser from Git Bash
  cmd.exe /c start "" "$url" >/dev/null 2>&1 || true
}

# Paths
VENV_DIR="${SCRIPT_DIR}/octobot-bitshares-env"
VENV_ACTIVATE_POSIX="${VENV_DIR}/Scripts/activate"
VENV_PY="${VENV_DIR}/Scripts/python.exe"
TENT_MGR_EXE="${VENV_DIR}/Scripts/OctoBot-Tentacles-Manager.exe"
BITSHARES_TENTACLE_SRC="${SCRIPT_DIR}/octobot-tentacle/Trading/Exchange/bitshares_exchange"

# Resolve %LOCALAPPDATA% to POSIX path for Git Bash
if [ -n "${LOCALAPPDATA-}" ]; then
  LOCAL_APPDATA_POSIX=$(cygpath -u "$LOCALAPPDATA")
else
  LOCAL_APPDATA_POSIX="$(cygpath -u "$HOME")/AppData/Local"
fi
TENTACLES_TARGET_DIR="${LOCAL_APPDATA_POSIX}/OctoBot/tentacles/Trading/Exchange"
BITSHARES_TENTACLE_DST="${TENTACLES_TARGET_DIR}/bitshares_exchange"

# -----------------------------
# Actions
# -----------------------------

action_build_bridge() {
  info "Installing Node deps (npm install) ..."
  if ! exists npm; then err "npm not found. Install Node.js from https://nodejs.org/"; return 1; fi
  npm install
  info "Building TypeScript (npm run build) ..."
  npm run build
  ok "Bridge built."
}

action_start_bridge_here() {
  info "Starting BitShares Bridge in this terminal ..."
  ./start.sh
}

action_start_bridge_new_terminal() {
  info "Starting BitShares Bridge in a new terminal window ..."
  # Ensure ports are free
  kill_port 8787 || true
  cmd.exe /c start "BitShares Bridge" bash -lc "cd '$SCRIPT_DIR' && ./start.sh"
  ok "Bridge start requested."
}

action_stop_bridge() {
  info "Stopping BitShares Bridge ..."
  ./stop.sh || warn "stop.sh returned non-zero (maybe not running)."
}

action_status() {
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

action_open_ui() {
  open_url "http://localhost:5001"
}

action_start_octobot_here() {
  info "Starting OctoBot in this terminal ..."
  if [ ! -f "$VENV_ACTIVATE_POSIX" ]; then
    err "Venv not found: $VENV_DIR"
    return 1
  fi
  # shellcheck disable=SC1090
  source "$VENV_ACTIVATE_POSIX"
  python -c "import octobot.cli; octobot.cli.main()"
}

action_start_octobot_new_terminal() {
  info "Starting OctoBot in a new terminal window ..."
  cmd.exe /c start "OctoBot" bash -lc "cd '$SCRIPT_DIR' && source '$VENV_ACTIVATE_POSIX' && python -c 'import octobot.cli; octobot.cli.main()'"
  ok "OctoBot start requested."
}

action_install_tentacle_copy() {
  info "Installing BitShares tentacle by copying .py source ..."
  mkdir -p "$TENTACLES_TARGET_DIR"
  if [ ! -d "$BITSHARES_TENTACLE_SRC" ]; then
    err "Tentacle source not found at: $BITSHARES_TENTACLE_SRC"
    return 1
  fi
  rm -rf "$BITSHARES_TENTACLE_DST" 2>/dev/null || true
  cp -r "$BITSHARES_TENTACLE_SRC" "$TENTACLES_TARGET_DIR/"
  ok "Copied to: $BITSHARES_TENTACLE_DST"
}

action_install_tentacle_manager() {
  if [ ! -x "$TENT_MGR_EXE" ]; then
    warn "Tentacles Manager not found in venv: $TENT_MGR_EXE"
    warn "Use option 7 (copy) instead or install manager: pip install OctoBot-Tentacles-Manager"
    return 1
  fi
  info "Installing BitShares tentacle via Tentacles Manager ..."
  "$TENT_MGR_EXE" install_tentacle "$(cygpath -w "$BITSHARES_TENTACLE_SRC")"
  ok "Tentacle install requested via manager."
}

action_reload_tentacle() {
  if [ -x "$TENT_MGR_EXE" ]; then
    info "Reloading bitshares_exchange tentacle via manager ..."
    "$TENT_MGR_EXE" reload_tentacle bitshares_exchange || warn "Reload failed. Try restarting OctoBot."
  else
    warn "Tentacles Manager not found; restart OctoBot to load new tentacles."
  fi
}

action_verify_tentacle() {
  echo ""
  info "Checking tentacle folder:"
  if [ -d "$BITSHARES_TENTACLE_DST" ]; then
    ok "Found: $BITSHARES_TENTACLE_DST"
    ls -1 "$BITSHARES_TENTACLE_DST" || true
  else
    warn "BitShares tentacle not found in user tentacles directory."
  fi
  echo ""
  if [ -x "$TENT_MGR_EXE" ]; then
    info "Listing tentacles via manager (if supported):"
    "$TENT_MGR_EXE" list_tentacles || warn "Tentacles Manager listing failed."
  else
    warn "Tentacles Manager not available to list tentacles."
  fi
}

print_menu() {
  echo ""
  echo "================ BitShares + OctoBot Manager ================"
  echo "Project: $SCRIPT_DIR"
  echo "Venv:    $VENV_DIR"
  echo "Tentacle: $BITSHARES_TENTACLE_SRC -> $BITSHARES_TENTACLE_DST"
  echo "------------------------------------------------------------"
  echo "1) Build Bridge (npm install + npm run build)"
  echo "2) Start Bridge (here)"
  echo "3) Start Bridge (new terminal)"
  echo "4) Stop Bridge"
  echo "5) Start OctoBot (here)"
  echo "6) Start OctoBot (new terminal)"
  echo "7) Install BitShares tentacle (copy .py to user tentacles)"
  echo "8) Install BitShares tentacle (Tentacles Manager, if available)"
  echo "9) Reload BitShares tentacle (Tentacles Manager)"
  echo "10) Verify tentacle + List (if manager present)"
  echo "11) Status (Bridge/UI)"
  echo "12) Open OctoBot UI"
  echo "0) Exit"
  echo "------------------------------------------------------------"
}

main() {
  while true; do
    print_menu
    read -rp "Select an option: " choice
    case "$choice" in
      1) action_build_bridge ;;
      2) action_start_bridge_here ;;
      3) action_start_bridge_new_terminal ;;
      4) action_stop_bridge ;;
      5) action_start_octobot_here ;;
      6) action_start_octobot_new_terminal ;;
      7) action_install_tentacle_copy ;;
      8) action_install_tentacle_manager ;;
      9) action_reload_tentacle ;;
      10) action_verify_tentacle ;;
      11) action_status ;;
      12) action_open_ui ;;
      0) echo "Bye"; exit 0 ;;
      *) echo "Invalid choice" ;;
    esac
  done
}

main "$@"
