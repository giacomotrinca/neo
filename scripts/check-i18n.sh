#!/usr/bin/env bash
# Controlla che i dizionari i18n abbiano le stesse chiavi.
set -euo pipefail

dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/config/quickshell/i18n"

keys() {
    grep -oE '"[^"]+":' "$1" | sort
}

if diff -u <(keys "$dir/En.js") <(keys "$dir/It.js"); then
    echo "i18n keys in sync"
else
    echo "i18n keys differ" >&2
    exit 1
fi
