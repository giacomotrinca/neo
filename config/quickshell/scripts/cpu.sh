#!/usr/bin/env bash
# % CPU usage (snapshot)
read -r _ a b c d e f g _ < /proc/stat
prev_total=$((a+b+c+d+e+f+g))
prev_idle=$d
sleep 0.5
read -r _ a b c d e f g _ < /proc/stat
total=$((a+b+c+d+e+f+g))
idle=$d
diff_total=$((total - prev_total))
diff_idle=$((idle - prev_idle))
[[ $diff_total -eq 0 ]] && echo 0 && exit 0
echo $(( (100 * (diff_total - diff_idle)) / diff_total ))
