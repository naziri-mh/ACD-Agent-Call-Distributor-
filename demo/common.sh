#!/usr/bin/env bash
# Shared helpers for the demo scripts. Sourced, not run directly.

set -euo pipefail

# Always run from the repository root, wherever the script was started from.
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

if [[ -t 1 ]]; then
    BOLD=$'\e[1m'; GREEN=$'\e[32m'; RED=$'\e[31m'; YELLOW=$'\e[33m'; CYAN=$'\e[36m'; RESET=$'\e[0m'
else
    BOLD=""; GREEN=""; RED=""; YELLOW=""; CYAN=""; RESET=""
fi

title() { printf '\n%s==== %s ====%s\n' "$BOLD$CYAN" "$1" "$RESET"; }
step()  { printf '\n%s▶ %s%s\n' "$BOLD" "$1" "$RESET"; }
ok()    { printf '%s✔ %s%s\n' "$GREEN" "$1" "$RESET"; }
fail()  { printf '%s✘ %s%s\n' "$RED" "$1" "$RESET"; }
note()  { printf '%s%s%s\n' "$YELLOW" "$1" "$RESET"; }

# Waits for Enter so the presenter can explain each step. DEMO_NO_PAUSE=1 skips it.
pause() {
    if [[ "${DEMO_NO_PAUSE:-0}" != "1" && -t 0 ]]; then
        read -r -p "   (Enter to continue) " _
    fi
}

require() {
    command -v "$1" > /dev/null 2>&1 || { fail "'$1' is not installed."; exit 1; }
}

# Opens a file or URL in the browser if a desktop is available; otherwise prints it.
open_in_browser() {
    if command -v xdg-open > /dev/null 2>&1 && [[ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]]; then
        xdg-open "$1" > /dev/null 2>&1 &
    fi
    note "Open: $1"
}
