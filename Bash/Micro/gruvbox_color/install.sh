#!/usr/bin/env bash
set -Eeuo pipefail

NAME="Freaky's Micro"
VERSION="1.0.0"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_HOME="${MICRO_CONFIG_HOME:-${XDG_CONFIG_HOME:-$HOME/.config}/micro}"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$CONFIG_HOME/backups/freakys-micro-$STAMP"

GREEN='\033[0;32m'
YELLOW='\033[0;33m'
RED='\033[0;31m'
RESET='\033[0m'

info() { printf "${GREEN}[+]${RESET} %s\n" "$*"; }
warn() { printf "${YELLOW}[!]${RESET} %s\n" "$*"; }
die()  { printf "${RED}[x]${RESET} %s\n" "$*" >&2; exit 1; }

[[ "$(id -u)" -ne 0 ]] || die "Run this installer as your normal user, not with sudo."
command -v micro >/dev/null 2>&1 || die "Micro is not installed or is not in PATH. Install Micro first."
command -v python3 >/dev/null 2>&1 || die "python3 is required to validate settings.json."

MICRO_VERSION="$(micro -version 2>&1 | head -n1 || true)"
info "$NAME v$VERSION"
info "Detected: $MICRO_VERSION"
info "Config directory: $CONFIG_HOME"

# Validate the JSON before touching the existing configuration.
python3 -m json.tool "$SCRIPT_DIR/config/settings.json" >/dev/null \
    || die "The bundled settings.json is not valid JSON."

mkdir -p "$CONFIG_HOME" "$CONFIG_HOME/syntax" "$CONFIG_HOME/colorschemes" "$BACKUP_DIR"

backup_if_present() {
    local rel="$1"
    local target="$CONFIG_HOME/$rel"
    if [[ -e "$target" ]]; then
        mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
        cp -a "$target" "$BACKUP_DIR/$rel"
        info "Backed up $rel"
    fi
}

install_file() {
    local rel="$1"
    local source="$SCRIPT_DIR/config/$rel"
    local target="$CONFIG_HOME/$rel"
    backup_if_present "$rel"
    install -D -m 0644 "$source" "$target"
    info "Installed $rel"
}

install_file "settings.json"
install_file "colorschemes/freaky-gruvbox.micro"
install_file "syntax/env.yaml"
install_file "syntax/markdown.yaml"

# Micro's core plugins ship with Micro. Enable them in settings.json.
# Snippets is an optional community plugin; failure does not abort setup.
if micro -plugin install snippets >/dev/null 2>&1; then
    info "Installed optional snippets plugin."
else
    warn "Could not install snippets plugin (network/channel may be unavailable)."
    warn "You can try later inside Micro: Ctrl+E, then: plugin install snippets"
fi

# Keep a small marker so the uninstaller can identify this installation.
printf '%s\n' "$BACKUP_DIR" > "$CONFIG_HOME/.freakys-micro-backup"
printf '%s\n' "$VERSION" > "$CONFIG_HOME/.freakys-micro-version"

info "Installation complete."
printf '\n'
printf "Restart Micro, then try:\n"
printf "  micro README.md\n\n"
printf "Inside Micro, Ctrl+E then run: reload\n"
printf "To switch back to stock Gruvbox: set colorscheme gruvbox\n"
printf "Backup saved in: %s\n" "$BACKUP_DIR"
