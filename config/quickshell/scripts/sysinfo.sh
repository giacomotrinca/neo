#!/usr/bin/env bash
# BRACIA · sysinfo.sh — info di sistema in JSON (host, kernel, cpu, ram).
export LC_ALL=C

host=$(hostnamectl hostname 2>/dev/null || cat /etc/hostname 2>/dev/null || echo "phoenix")
kernel=$(uname -r)
cpu=$(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ *//;s/  */ /g')
[[ -z "$cpu" ]] && cpu=$(uname -m)
mem_used=$(free -h | awk '/^Mem:/{print $3}')
mem_total=$(free -h | awk '/^Mem:/{print $2}')
gpu=$(lspci 2>/dev/null | grep -iE "vga|3d" | sed 's/.*: //' | head -1)

jq -n \
  --arg h "$host" \
  --arg k "$kernel" \
  --arg c "$cpu" \
  --arg mu "$mem_used" \
  --arg mt "$mem_total" \
  --arg g "$gpu" \
  '{host:$h,kernel:$k,cpu:$c,mem:($mu+"/"+$mt),gpu:$g}'
