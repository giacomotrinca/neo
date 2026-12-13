#!/usr/bin/env bash
# NEO — installa la configurazione in ~/.config.
# Default: symlink dei soli file tracciati, le cartelle restano reali.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
MODE="link"
DRY=0
GENERATE=1
ONLY=()
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$HOME/.config-backup-$STAMP"
BACKED_UP=0

usage() {
    cat <<'EOF'
Usage: ./install.sh [--link|--copy] [--only PATH]... [--dry-run] [--no-generate]

  --link         symlink tracked files into ~/.config (default)
  --copy         copy files instead of linking
  --only PATH    install only this file or folder under config/ (repeatable)
  --dry-run      print what would happen, touch nothing
  --no-generate  skip theme/generate.py

Existing files are backed up to ~/.config-backup-<timestamp>/.
EOF
}

while (($#)); do
    case "$1" in
        --link) MODE="link" ;;
        --copy) MODE="copy" ;;
        --only)
            [[ -n "${2:-}" ]] || { echo "--only needs a path" >&2; exit 2; }
            ONLY+=("${2%/}"); shift ;;
        --dry-run) DRY=1 ;;
        --no-generate) GENERATE=0 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
    esac
    shift
done

if [[ ! -d "$REPO_DIR/.git" ]]; then
    echo "error: run install.sh from a clone of the repository" >&2
    exit 1
fi

mapfile -t FILES < <(git -C "$REPO_DIR" ls-files --cached --others --exclude-standard config | sed 's|^config/||')

if (( ${#ONLY[@]} )); then
    picked=()
    for rel in "${FILES[@]}"; do
        for want in "${ONLY[@]}"; do
            [[ "$rel" == "$want" || "$rel" == "$want"/* ]] && { picked+=("$rel"); break; }
        done
    done
    (( ${#picked[@]} )) || { echo "error: nothing matches --only ${ONLY[*]}" >&2; exit 1; }
    FILES=("${picked[@]}")
fi

backup_target() {
    local rel="$1" target="$2"
    if [[ -e "$target" || -L "$target" ]]; then
        if [[ -L "$target" ]] && [[ "$(readlink -f "$target")" == "$REPO_DIR/config/$rel" ]]; then
            return 0
        fi
        (( DRY )) && { echo "  backup $target"; return 0; }
        mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
        cp -a "$target" "$BACKUP_DIR/$rel"
        BACKED_UP=1
    fi
}

deploy_file() {
    local rel="$1"
    local src="$REPO_DIR/config/$rel"
    local target="$CONFIG_DIR/$rel"

    if [[ "$rel" == *.in ]]; then
        local out="${rel%.in}"
        target="$CONFIG_DIR/$out"
        backup_target "$out" "$target"
        if (( DRY )); then
            echo "  template $out"
            return 0
        fi
        mkdir -p "$(dirname "$target")"
        sed "s|@HOME@|$HOME|g" "$src" > "$target"
        echo "  write    ~/.config/$out"
        return 0
    fi

    backup_target "$rel" "$target"
    if (( DRY )); then
        echo "  $MODE     $rel"
        return 0
    fi
    mkdir -p "$(dirname "$target")"
    if [[ "$MODE" == "link" ]]; then
        ln -sfn "$src" "$target"
    else
        cp -a "$src" "$target"
    fi
    echo "  $MODE     $rel"
}

echo "NEO install"
echo "  repo:   $REPO_DIR"
echo "  config: $CONFIG_DIR"
echo "  mode:   $MODE$([[ $DRY == 1 ]] && echo ' (dry run)')"
echo

for rel in "${FILES[@]}"; do
    deploy_file "$rel"
done

echo
if (( GENERATE )); then
    if (( DRY )); then
        echo "would run: python3 $CONFIG_DIR/theme/generate.py"
    else
        python3 "$CONFIG_DIR/theme/generate.py"
    fi
fi

if (( BACKED_UP )); then
    echo
    echo "backup: $BACKUP_DIR"
fi

cat <<EOF

Next steps
  - Hyprland: reload the config (hyprctl reload) or log out and back in
  - Shell:    ~/.config/quickshell/launch.sh
  - Ghostty:  restart the terminal to pick up the new colors
  - Fonts:    Inter and JetBrainsMono Nerd Font must be installed

Language: the shell follows the system locale (Italian on it_*).
Override with NEO_LANG=en or NEO_LANG=it.
EOF
