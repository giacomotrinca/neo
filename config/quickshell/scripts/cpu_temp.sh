#!/usr/bin/env bash
# CPU package temperature in integer °C
# coretemp -> Package id 0 (temp1_input on hwmon8 in this system)
for h in /sys/class/hwmon/hwmon*/; do
    name=$(cat "$h/name" 2>/dev/null)
    if [ "$name" = "coretemp" ]; then
        t=$(cat "$h/temp1_input" 2>/dev/null)
        [ -n "$t" ] && echo $(( t / 1000 )) && exit 0
    fi
done
echo 0
