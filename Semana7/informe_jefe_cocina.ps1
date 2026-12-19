# =============================================================================
#  Deber 7 · Informe del jefe de cocina (Windows)
#  Sistemas Operativos · EPN · Semana 7
# -----------------------------------------------------------------------------
#  Autores:   Nicolas Galan, Leonardo Vilañez
#  Fecha:     2026-12-18
#  Uso de IA: Se usó IA como apoyo para completar las funciones siguiendo
#             las pistas del esqueleto y revisar la sintaxis de PowerShell.
# -----------------------------------------------------------------------------
#  Uso:       .\informe_jefe_cocina.ps1
#             .\informe_jefe_cocina.ps1 -Muestra .\muestras_jefe_windows.json; $LASTEXITCODE
#             .\informe_jefe_cocina.ps1 -Muestra .\muestras_jefe_windows.json -Umbral 3; $LASTEXITCODE
# =============================================================================
param(
    [double]$Umbral = 2,
    [string]$Muestra = ""
)

$estado = [ordered]@{}
$equipo = $env:COMPUTERNAME
if (-not $equipo) { $equipo = "equipo" }
$salida = "jefe_cocina_{0}_{1}.txt" -f $equipo, (Get-Date -Format "yyyyMMdd_HHmm")

function Titulo([string]$t) { ""; "=== $t ===" }
function Marca([int]$n, [string]$v) { $script:estado["$n"] = $v; "→ Sección ${n}: $v" }

# --- Datos --------------------------------------------------------------------
function Datos {
    if ($Muestra) { return (Get-Content $Muestra -Raw -Encoding UTF8 | ConvertFrom-Json) }
    $cpu = @(Get-CimInstance Win32_Processor)
    $sis = Get-CimInstance Win32_PerfFormattedData_PerfOS_System
    $tot = Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor -Filter "Name='_Total'"
    $procs = foreach ($p in Get-Process) {
        [pscustomobject]@{ Id = $p.Id; Name = $p.ProcessName; Threads = $p.Threads.Count; BasePriority = $p.BasePriority }
    }
    $nombres = @{}; foreach ($p in $procs) { $nombres[[int]$p.Id] = $p.Name }
    $cambios = Get-CimInstance Win32_PerfFormattedData_PerfProc_Thread -ErrorAction SilentlyContinue |
        Where-Object { $_.IDProcess -gt 0 } | Group-Object IDProcess | ForEach-Object {
            [pscustomobject]@{ Id = [int]$_.Name; Name = $nombres[[int]$_.Name]
                               CambiosPorSeg = ($_.Group | Measure-Object ContextSwitchesPersec -Sum).Sum }
        }
    [pscustomobject]@{
        Procesador = [pscustomobject]@{ Cores = ($cpu | Measure-Object NumberOfCores -Sum).Sum
                                        Logicos = ($cpu | Measure-Object NumberOfLogicalProcessors -Sum).Sum }
        Sistema    = [pscustomobject]@{ ColaListos = $sis.ProcessorQueueLength
                                        CambiosPorSeg = $sis.ContextSwitchesPersec
                                        CpuPct = $tot.PercentProcessorTime }
        Procesos   = @($procs)
        Cambios    = @($cambios)
    }
}
$d = Datos

# --- 1 · Cores y SMT ------------------------------------------ (Taller 2) ---
function Seccion1 {
    Titulo "1 · Cores y SMT (procesadores lógicos)"
    $cores = [int]$d.Procesador.Cores
    $logicos = [int]$d.Procesador.Logicos
    $hilosPorCore = if ($cores -gt 0) { [math]::Round($logicos / $cores, 2) } else { 0 }
    $smt = if ($logicos -gt $cores) { "sí ($hilosPorCore hilos de hardware por core)" } else { "no" }

    "Cores físicos:         $cores"
    "Procesadores lógicos: $logicos"
    "SMT (Hyper-Threading): $smt"
    Marca 1 "OK"
}

# --- 2 · Carga frente a cocineros --------------------------------- (casa) ----
function Seccion2 {
    Titulo "2 · Cola de listos frente a procesadores lógicos (umbral: $Umbral por procesador)"
    $cola = [double]$d.Sistema.ColaListos
    $logicos = [double]$d.Procesador.Logicos
    $limite = $logicos * $Umbral
    $porProc = if ($logicos -gt 0) { "{0:N2}" -f ($cola / $logicos) } else { "0.00" }

    "Cola de listos (ProcessorQueueLength): $cola"
    "Cola por procesador lógico:            $porProc (límite: $limite hilos en cola)"
    "Uso total de CPU (%):                  $($d.Sistema.CpuPct)"
    "Cambios de contexto por segundo:       $($d.Sistema.CambiosPorSeg)"

    if ($cola -gt $limite) {
        Marca 2 "ALERTA"
    } else {
        Marca 2 "OK"
    }
}

# --- 3 · Más líneas de pasos ---------------------------------- (Taller 2) ---
function Seccion3 {
    Titulo "3 · Los 5 procesos con más hilos"
    $totalProcs = @($d.Procesos).Count
    $totalHilos = ($d.Procesos | Measure-Object Threads -Sum).Sum
    $top5 = $d.Procesos | Sort-Object Threads -Descending | Select-Object -First 5 Id, Name, Threads

    ($top5 | Format-Table -AutoSize | Out-String -Width 120).Trim("`r", "`n")
    "Total: $totalProcs procesos y $totalHilos hilos"
    Marca 3 "OK"
}

# --- 4 · Cambios de contexto ---------------------------------------- (casa) ----
function Seccion4 {
    Titulo "4 · Los 5 procesos con más cambios de contexto por segundo"
    $cambiosLista = @($d.Cambios)
    if ($cambiosLista.Count -eq 0) {
        "Sin datos de contadores de hilos."
    } else {
        $top5 = $cambiosLista | Sort-Object CambiosPorSeg -Descending | Select-Object -First 5 Id, Name, CambiosPorSeg
        ($top5 | Format-Table -AutoSize | Out-String -Width 120).Trim("`r", "`n")
    }
    Marca 4 "OK"
}

# --- 5 · Prioridades ------------------------------------------------ (casa) ----
function Seccion5 {
    Titulo "5 · Procesos con prioridad base distinta de Normal (8)"
    $distintos = @($d.Procesos | Where-Object { $_.BasePriority -ne 8 -and $_.Id -ne 0 } | Sort-Object BasePriority -Descending)
    $masUrgentes = @($distintos | Where-Object { $_.BasePriority -gt 8 }).Count
    $sinApuro = @($distintos | Where-Object { $_.BasePriority -lt 8 }).Count

    if ($distintos.Count -eq 0) {
        "Ningún proceso tiene prioridad base distinta de 8."
    } else {
        ($distintos | Select-Object Id, Name, BasePriority | Format-Table -AutoSize | Out-String -Width 120).Trim("`r", "`n")
    }
    "Más urgentes (> 8): $masUrgentes | Sin apuro (< 8): $sinApuro | Total distintos: $($distintos.Count)"
    Marca 5 "OK"
}

# --- 6 · Veredicto -------------------------------------------------- (casa) ----
function Seccion6 {
    Titulo "6 · Veredicto"
    $alertas = 0
    foreach ($n in 1..5) {
        $est = $script:estado["$n"]
        "  Sección ${n}: $est"
        if ($est -eq "ALERTA") { $alertas++ }
    }

    if ($alertas -gt 0) {
        $script:codigo = 1
        "Veredicto final: ALERTA ($alertas sección con alerta) · código de salida: 1"
    } else {
        $script:codigo = 0
        "Veredicto final: OK · código de salida: 0"
    }
}

$script:codigo = 0
& {
    "Informe del jefe de cocina · $equipo · $(Get-Date -Format 'yyyy-MM-dd HH:mm')" + $(if ($Muestra) { " · muestra: $Muestra" })
    Seccion1; Seccion2; Seccion3; Seccion4; Seccion5; Seccion6
} | Tee-Object -FilePath $salida
""
"Informe guardado en: $salida"
exit $script:codigo
