#!/usr/bin/env bash
# net.sh — traffico di rete corrente (down/up) in byte/s, output JSON.
set -u

iface=$(ip route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="dev"){print $(i+1); exit}}')
if [ -z "$iface" ]; then
  iface=$(awk 'NR>2 && $2!~/^lo:$/ {print $1; exit}' /proc/net/dev | sed 's/:$//')
fi

read_pair() { awk -v i="$iface:" '$1==i{print $2" "$10}' /proc/net/dev; }

r1=0; t1=0; r2=0; t2=0
if [ -n "$iface" ]; then
  read -r r1 t1 <<< "$(read_pair)"
  sleep 1
  read -r r2 t2 <<< "$(read_pair)"
fi

down=$((r2 - r1)); up=$((t2 - t1))
[ "$down" -lt 0 ] && down=0
[ "$up" -lt 0 ] && up=0
echo "{\"down\":$down,\"up\":$up}"
