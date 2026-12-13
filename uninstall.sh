#!/usr/bin/env bash
# NEO — rimuove i symlink creati da install.sh.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
DRY=0

[[ "${1:-}" == "--dry-run" ]] && DRY=1

echo "NEO uninstall (symlinks only)"
mapfile -t FILES < <(git -C "$REPO_DIR" ls-files --cached --others --exclude-standard config | sed 's|^config/||')

removed=0
for rel in "${FILES[@]}"; do
    [[ "$rel" == *.in ]] && continue
    target="$CONFIG_DIR/$rel"
    if [[ -L "$target" ]] && [[ "$(readlink -f "$target")" == "$REPO_DIR/config/$rel" ]]; then
        if (( DRY )); then
            echo "  remove $rel"
        else
            rm -f "$target"
            echo "  removed $rel"
        fi
        ((removed++))
    fi
done

echo
echo "Removed $removed symlink(s). Copies and backups were left alone."
