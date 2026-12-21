#!/usr/bin/env bash
set -Eeuo pipefail

CONFIG_HOME="${MICRO_CONFIG_HOME:-${XDG_CONFIG_HOME:-$HOME/.config}/micro}"
MARKER="$CONFIG_HOME/.freakys-micro-backup"

if [[ ! -f "$MARKER" ]]; then
    echo "No Freaky's Micro backup marker found in $CONFIG_HOME."
    echo "The uninstaller will not remove files without a matching installation marker."
    exit 1
fi

BACKUP_DIR="$(cat "$MARKER")"
[[ -d "$BACKUP_DIR" ]] || { echo "Backup folder missing: $BACKUP_DIR. Nothing changed."; exit 1; }
read -r -p "Restore the previous files from '$BACKUP_DIR'? [y/N] " answer
case "$answer" in
    y|Y|yes|YES) ;;
    *) echo "Cancelled."; exit 0 ;;
esac

restore_or_remove() {
    local rel="$1"
    local target="$CONFIG_HOME/$rel"
    local backup="$BACKUP_DIR/$rel"
    if [[ -e "$backup" ]]; then
        mkdir -p "$(dirname "$target")"
        cp -a "$backup" "$target"
        echo "Restored $rel"
    else
        rm -f "$target"
        echo "Removed $rel"
    fi
}

restore_or_remove "settings.json"
restore_or_remove "colorschemes/freaky-hacker.micro"
restore_or_remove "syntax/env.yaml"
restore_or_remove "syntax/yaml.yaml"
restore_or_remove "syntax/markdown.yaml"

[[ -f "$HOME/.bashrc" ]] && sed -i '/# freakys-micro$/d' "$HOME/.bashrc"
rm -f "$CONFIG_HOME/.freakys-micro-backup" "$CONFIG_HOME/.freakys-micro-version"
echo "Freaky's Micro files have been rolled back."
echo "Optional plugin 'snippets' was not removed; remove it manually with:"
echo "  micro -plugin remove snippets"
