#!/bin/bash
# Script:      radiografia_procesos.sh
# Autores:     Nicolas Galán, Leonardo Vilañez (GR1)
# Fecha:       11/12/2026
# Uso de IA:   Apoyo para estructurar funciones y validar sintaxis Bash sin sudo.

set -u
MUESTRA=""
UMBRAL=1
ALERTAS=0
SEC4="OK"
SEC5="OK"

while getopts "m:u:" opt; do
    case "$opt" in
        m) MUESTRA="$OPTARG" ;;
        u) UMBRAL="$OPTARG" ;;
    esac
done

obtener_procesos() {
    if [[ -n "$MUESTRA" && -f "$MUESTRA" ]]; then
        tail -n +2 "$MUESTRA"
    else
        ps -eo pid,ppid,user,stat,pcpu,pmem,comm --no-headers
    fi
}

# Sección 1: Tablero por estado (Informativa)
sec1_tablero() {
    local total
    total=$(obtener_procesos | awk 'NF>0{c++} END{print c+0}')
    echo "[1] Tablero: $total procesos -> OK"
    obtener_procesos | awk 'NF>=4{c[substr($4,1,1)]++} END{for(k in c) printf "  %s: %d\n",k,c[k]}' | sort -k2 -nr
}

# Sección 2: Procesos por dueño (Informativa)
sec2_dueno() {
    echo -e "\n[2] Por dueño:"
    obtener_procesos | awk 'NF>=3{u[$3]++} END{for(k in u) printf "  %-14s %d\n",k,u[k]}' | sort -k2 -nr | head -n 5
}

# Sección 3: Top 5 %CPU y %MEM (Informativa)
sec3_consumo() {
    echo -e "\n[3] Top 5 %CPU:"
    obtener_procesos | sort -k5 -nr | head -n 5 | awk '{printf "  %-6s %-14s %s%%\n",$1,$7,$5}'
    echo "Top 5 %MEM:"
    obtener_procesos | sort -k6 -nr | head -n 5 | awk '{printf "  %-6s %-14s %s%%\n",$1,$7,$6}'
}

# Sección 4: Zombis y su padre (ALERTA si >= UMBRAL)
sec4_zombis() {
    local lista num=0
    lista=$(obtener_procesos | awk 'NF>=4 && substr($4,1,1)=="Z"{printf "  PID=%s PPID=%s CMD=%s\n",$1,$2,$7}')
    [[ -n "$lista" ]] && num=$(echo "$lista" | wc -l)
    (( num >= UMBRAL )) && { SEC4="ALERTA"; ALERTAS=$((ALERTAS + 1)); }
    echo -e "\n[4] Zombis: $num -> $SEC4"
    [[ -n "$lista" ]] && echo "$lista"
}

# Sección 5: Servicios del sistema (ALERTA si hay fallidos)
sec5_servicios() {
    local activos=0 fallidos=0
    if command -v systemctl >/dev/null 2>&1; then
        activos=$(systemctl list-units --type=service --state=running --no-pager --no-legend 2>/dev/null | wc -l)
        fallidos=$(systemctl --failed --type=service --no-pager --no-legend 2>/dev/null | wc -l)
        (( fallidos > 0 )) && { SEC5="ALERTA"; ALERTAS=$((ALERTAS + 1)); }
    fi
    echo -e "\n[5] Servicios: $activos en marcha | $fallidos fallidos -> $SEC5"
}

# Sección 6: Timers y crontab (Informativa)
sec6_agenda() {
    local timers=0
    command -v systemctl >/dev/null 2>&1 && timers=$(systemctl list-timers --no-pager --no-legend 2>/dev/null | wc -l)
    echo -e "\n[6] Agenda: $timers timers activos -> OK"
    crontab -l 2>/dev/null || echo "  (Sin crontab de usuario)"
}

# Sección 7: Veredicto final (0 = OK, 1 = ALERTA)
sec7_veredicto() {
    echo -e "\n[7] Veredicto: Sec4=$SEC4 | Sec5=$SEC5"
    if (( ALERTAS > 0 )); then
        echo "RESULTADO: ALERTA (exit 1)"
        exit 1
    fi
    echo "RESULTADO: OK (exit 0)"
    exit 0
}

echo -e "Radiografía de procesos - Linux ($(hostname))\n"
sec1_tablero
sec2_dueno
sec3_consumo
sec4_zombis
sec5_servicios
sec6_agenda
sec7_veredicto
