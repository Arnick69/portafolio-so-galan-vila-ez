#!/bin/bash
# ==============================================================================
# Script:      lanzador_tareas.sh
# Asignatura:  Sistemas Operativos · Semana 8 · Deber 8
# Autores:     Nicolas Galan, Leonardo Vilañez (GR1)
# Fecha:       25/12/2026
# Uso de IA:   Apoyo para estructurar funciones en Bash 5 (wait -n -p) y
#              validar el cálculo de duraciones reales y códigos de salida.
# Uso:         ./lanzador_tareas.sh <archivo_tareas>
# Códigos:     0 = todas las tareas terminaron con 0
#              1 = al menos una tarea falló (código != 0)
#              2 = error de uso o archivo inexistente / ilegible
# ==============================================================================

set -u

# --- Variables globales -------------------------------------------------------
ARCHIVO_TAREAS="${1:-}"
declare -a TAREAS=()
declare -a PIDS=()
declare -A PID_A_IDX=()
declare -A INICIO_MS=()
declare -a CODIGOS=()
declare -a DURACIONES=()

# --- Validación de argumentos -------------------------------------------------
validar_uso() {
    if [[ $# -ne 1 || -z "$1" ]]; then
        echo "Uso: $0 <archivo_de_tareas>" >&2
        exit 2
    fi
    if [[ ! -f "$1" || ! -r "$1" ]]; then
        echo "Error: no se puede leer el archivo '$1'." >&2
        exit 2
    fi
}

# --- Sección 1 · Lista de tareas ----------------------------------------------
seccion1_leer_tareas() {
    local linea
    echo "=== 1 · LISTA DE TAREAS ==="
    while IFS= read -r linea || [[ -n "$linea" ]]; do
        linea="${linea%$'\r'}"
        linea="${linea#"${linea%%[![:space:]]*}"}"
        linea="${linea%"${linea##*[![:space:]]}"}"
        [[ -z "$linea" || "$linea" == \#* ]] && continue
        TAREAS+=("$linea")
    done < "$ARCHIVO_TAREAS"
    echo "Tareas leídas: ${#TAREAS[@]}"
    echo ""
}

# --- Sección 2 · Lanzamiento en paralelo --------------------------------------
seccion2_lanzar_tareas() {
    local i orden pid ahora
    echo "=== 2 · LANZAMIENTO ==="
    for (( i = 0; i < ${#TAREAS[@]}; i++ )); do
        orden="${TAREAS[$i]}"
        ahora=$(date +%s%3N)
        bash -c "$orden" >/dev/null 2>&1 &
        pid=$!
        PIDS+=("$pid")
        PID_A_IDX["$pid"]=$i
        INICIO_MS["$pid"]=$ahora
        printf "[%d] PID %-6d PPID %-6d %s\n" $((i + 1)) "$pid" "$$" "$orden"
    done
    echo ""
}

# --- Sección 3 · Espera y medición real ---------------------------------------
seccion3_esperar_tareas() {
    local restantes=${#PIDS[@]}
    local pid_fin rc fin_ms ini_ms dur_ms dur_seg idx
    echo "=== 3 · ESPERA ==="
    while (( restantes > 0 )); do
        pid_fin=""
        wait -n -p pid_fin
        rc=$?
        fin_ms=$(date +%s%3N)
        idx="${PID_A_IDX[$pid_fin]}"
        ini_ms="${INICIO_MS[$pid_fin]}"
        dur_ms=$(( fin_ms - ini_ms ))
        dur_seg=$(awk -v ms="$dur_ms" 'BEGIN { printf "%.2f", ms / 1000 }')
        CODIGOS[$idx]=$rc
        DURACIONES[$idx]="$dur_seg"
        printf "Terminó [%d] PID %-6d · código %-3d · duración %ss\n" \
            $((idx + 1)) "$pid_fin" "$rc" "$dur_seg"
        restantes=$(( restantes - 1 ))
    done
    echo ""
}

# --- Sección 4 · Resumen y veredicto ------------------------------------------
seccion4_resumen_veredicto() {
    local i fallidas=0 rc
    echo "=== 4 · RESUMEN Y VEREDICTO ==="
    printf "%-3s | %-7s | %-7s | %-11s | %s\n" "N" "PID" "CÓDIGO" "DURACIÓN" "TAREA"
    printf "%s\n" "----+---------+--------+------------+------------------------------------------"
    for (( i = 0; i < ${#TAREAS[@]}; i++ )); do
        rc="${CODIGOS[$i]}"
        (( rc != 0 )) && fallidas=$(( fallidas + 1 ))
        printf "%-3d | %-7d | %-6d | %-10s | %s\n" \
            $((i + 1)) "${PIDS[$i]}" "$rc" "${DURACIONES[$i]}s" "${TAREAS[$i]}"
    done
    echo ""
    if (( fallidas == 0 )); then
        echo "VEREDICTO: OK (todas las tareas terminaron con código 0) -> exit 0"
        exit 0
    else
        echo "VEREDICTO: FALLO ($fallidas de ${#TAREAS[@]} tareas fallaron) -> exit 1"
        exit 1
    fi
}

# --- Ejecución principal ------------------------------------------------------
validar_uso "$@"
echo "LANZADOR DE TAREAS · LINUX ($(hostname) · $(date '+%Y-%m-%d %H:%M:%S'))"
echo "Archivo: $ARCHIVO_TAREAS | PID del lanzador: $$"
echo ""
seccion1_leer_tareas
seccion2_lanzar_tareas
seccion3_esperar_tareas
seccion4_resumen_veredicto

# Revision y pruebas de codigos de salida (0, 1 y 2) verificadas en AlmaLinux 10 por Leonardo Vilanez
