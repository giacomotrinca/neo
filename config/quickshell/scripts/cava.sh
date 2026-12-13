#!/usr/bin/env bash
# BRACIA · cava.sh — visualizzatore audio -> array JSON per eww.
# cava emette valori "grezzi" (0-~1000 a seconda del volume); li normalizziamo
# a 0-100 frame per frame (la barra più alta di ogni frame = 100), così le barre
# restano sempre dentro l'altezza fissa del widget.
export LC_ALL=C
# alla chiusura dello script cava non deve sopravvivere
setpriv --pdeathsig TERM cava -p "$HOME/.config/cava/config" 2>/dev/null | while IFS= read -r line; do
    cleaned="${line%;}"
    awk -v s="$cleaned" 'BEGIN{
        n = split(s, a, ";");
        max = 1;
        for (i = 1; i <= n; i++) if (a[i] + 0 > max) max = a[i] + 0;
        out = "";
        for (i = 1; i <= n; i++) {
            v = int(a[i] * 100 / max);
            out = out (i > 1 ? "," : "") v;
        }
        printf "[%s]\n", out;
    }'
done
