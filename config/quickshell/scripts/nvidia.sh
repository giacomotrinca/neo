#!/usr/bin/env bash
# NVIDIA dGPU: metriche complete in JSON per eww (barra + pannello hover).
# Se il monitoring è disattivato (file stato assente o = off) esce SENZA
# chiamare nvidia-smi, così la dGPU può entrare in RTD3 e spegnersi.
# Default all'avvio: OFF (file assente in /tmp = non tracking).

export LC_ALL=C

STATE="${EWW_NV_MON_STATE:-/tmp/eww-nvidia-mon}"

off() {
    echo '{"off":true,"name":"NVIDIA","driver":"","util":0,"util_mem":0,"temp":0,"power":0,"power_limit":0,"mem":0,"mem_total":0,"mem_free":0,"fan":-1,"clk_sm":0,"clk_sm_max":0,"clk_mem":0,"clk_mem_max":0,"clk_gfx":0,"clk_gfx_max":0,"mem_pct":0}'
}

if [[ ! -f "$STATE" ]] || [[ "$(cat "$STATE" 2>/dev/null)" != "on" ]]; then
    off
    exit 0
fi

command -v nvidia-smi >/dev/null 2>&1 || { off; exit 0; }

out=$(nvidia-smi --query-gpu=name,driver_version,utilization.gpu,utilization.memory,temperature.gpu,power.draw,power.limit,memory.used,memory.total,memory.free,fan.speed,clocks.sm,clocks.max.sm,clocks.mem,clocks.max.mem,clocks.gr,clocks.max.gr \
      --format=csv,noheader,nounits 2>/dev/null)
[[ -z "$out" ]] && { off; exit 0; }

IFS=',' read -r name driver util util_mem temp power plimit mem mem_total mem_free fan clk_sm clk_sm_max clk_mem clk_mem_max clk_gfx clk_gfx_max <<< "$out"

strip(){ printf '%s' "$1" | tr -d '[:space:]'; }
trim(){ printf '%s' "$1" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//'; }
int(){ local v; v=$(strip "$1"); [[ "$v" =~ ^-?[0-9]+$ ]] && echo "$v" || echo 0; }
flt(){ local v; v=$(strip "$1"); [[ "$v" =~ ^-?[0-9.]+$ ]] && printf "%.0f" "$v" 2>/dev/null || echo 0; }

name=$(trim "$name"); driver=$(trim "$driver")
util=$(int "$util"); util_mem=$(int "$util_mem"); temp=$(int "$temp")
power=$(flt "$power"); plimit=$(flt "$plimit")
mem=$(int "$mem"); mem_total=$(int "$mem_total"); mem_free=$(int "$mem_free")
clk_sm=$(int "$clk_sm"); clk_sm_max=$(int "$clk_sm_max")
clk_mem=$(int "$clk_mem"); clk_mem_max=$(int "$clk_mem_max")
clk_gfx=$(int "$clk_gfx"); clk_gfx_max=$(int "$clk_gfx_max")

fan=$(strip "$fan"); [[ "$fan" =~ ^-?[0-9]+$ ]] || fan=-1

[[ -z "$name" ]] && name="NVIDIA"
mem_pct=$(( mem_total > 0 ? mem * 100 / mem_total : 0 ))

echo "{\"off\":false,\"name\":\"${name}\",\"driver\":\"${driver}\",\"util\":${util},\"util_mem\":${util_mem},\"temp\":${temp},\"power\":${power},\"power_limit\":${plimit},\"mem\":${mem},\"mem_total\":${mem_total},\"mem_free\":${mem_free},\"fan\":${fan},\"clk_sm\":${clk_sm},\"clk_sm_max\":${clk_sm_max},\"clk_mem\":${clk_mem},\"clk_mem_max\":${clk_mem_max},\"clk_gfx\":${clk_gfx},\"clk_gfx_max\":${clk_gfx_max},\"mem_pct\":${mem_pct}}"