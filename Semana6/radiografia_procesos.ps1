<#
Script:      radiografia_procesos.ps1
Autores:     Nicolas Galán, Leonardo Vilañez (GR1)
Fecha:       11/12/2026
Uso de IA:   Apoyo para estructurar funciones y validar cmdlets sin administrador.
#>

param([string]$Muestra = "", [int]$Umbral = 1)

$script:Alertas = 0
$script:Sec4 = "OK"
$script:Sec5 = "OK"

function Obtener-Procesos {
    if ($Muestra -and (Test-Path $Muestra)) { return Import-Csv $Muestra }
    $ppids = @{}
    Get-CimInstance Win32_Process -EA SilentlyContinue | ForEach-Object { $ppids[$_.ProcessId] = $_.ParentProcessId }
    Get-Process | ForEach-Object {
        [PSCustomObject]@{
            Id              = $_.Id
            ProcessName     = $_.ProcessName
            ParentProcessId = if ($ppids.ContainsKey($_.Id)) { $ppids[$_.Id] } else { 0 }
            Threads         = $_.Threads.Count
            Responding      = $_.Responding
            CPU             = if ($null -ne $_.CPU) { [math]::Round($_.CPU, 2) } else { 0 }
            WorkingSetMB    = [math]::Round($_.WorkingSet64 / 1MB, 2)
            UserName        = "(sin permiso)"
        }
    }
}

# Sección 1: Tablero por estado (Informativa)
function Sec1-Tablero($P) {
    $hilos = ($P | Measure-Object Threads -Sum).Sum
    $colgados = ($P | Where-Object { $_.Responding -eq $false -or $_.Responding -eq "False" }).Count
    Write-Output "[1] Tablero: $($P.Count) procesos | $hilos hilos | $colgados no responden -> OK"
}

# Sección 2: Procesos por dueño (Informativa)
function Sec2-Dueno($P) {
    Write-Output "`n[2] Por dueño:"
    if ($Muestra -and (Test-Path $Muestra)) {
        $P | Group-Object UserName | Sort-Object Count -Desc | Select-Object -First 5 |
            ForEach-Object { Write-Output "  $($_.Name): $($_.Count)" }
    } else {
        $mios = (Get-Process -EA SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 }).Count
        Write-Output "  $env:USERDOMAIN\$env:USERNAME : $mios"
        Write-Output "  (sin permiso): $($P.Count - $mios)"
    }
}

# Sección 3: Top 5 CPU y Memoria (Informativa)
function Sec3-Consumo($P) {
    Write-Output "`n[3] Top 5 CPU (s):"
    $P | Sort-Object { [double]$_.CPU } -Desc | Select-Object -First 5 |
        ForEach-Object { Write-Output ("  {0,-6} {1,-18} {2}s" -f $_.Id, $_.ProcessName, $_.CPU) }
    Write-Output "Top 5 Memoria (MB):"
    $P | Sort-Object { [double]$_.WorkingSetMB } -Desc | Select-Object -First 5 |
        ForEach-Object { Write-Output ("  {0,-6} {1,-18} {2}MB" -f $_.Id, $_.ProcessName, $_.WorkingSetMB) }
}

# Sección 4: Huérfanos y no responden (ALERTA si >= Umbral)
function Sec4-Huerfanos($P) {
    $vivos = @{}; foreach ($x in $P) { $vivos[[int]$x.Id] = $true }
    $huerfanos = @($P | Where-Object { [int]$_.ParentProcessId -gt 0 -and -not $vivos.ContainsKey([int]$_.ParentProcessId) })
    $colgados  = @($P | Where-Object { $_.Responding -eq $false -or $_.Responding -eq "False" })
    if ($colgados.Count -ge $Umbral) { $script:Sec4 = "ALERTA"; $script:Alertas++ }
    Write-Output "`n[4] Huérfanos: $($huerfanos.Count) | No responden: $($colgados.Count) -> $($script:Sec4)"
}

# Sección 5: Servicios del sistema (ALERTA si hay fallidos)
function Sec5-Servicios {
    $svcs = Get-CimInstance Win32_Service -EA SilentlyContinue
    $activos  = @($svcs | Where-Object State -eq "Running").Count
    $fallidos = @($svcs | Where-Object { $_.StartMode -eq "Auto" -and $_.State -eq "Stopped" -and $_.ExitCode -ne 0 }).Count
    if ($fallidos -gt 0) { $script:Sec5 = "ALERTA"; $script:Alertas++ }
    Write-Output "`n[5] Servicios: $activos en marcha | $fallidos fallidos -> $($script:Sec5)"
}

# Sección 6: Tareas programadas (Informativa)
function Sec6-Agenda {
    $ready = @(Get-ScheduledTask -EA SilentlyContinue | Where-Object State -eq "Ready")
    Write-Output "`n[6] Agenda: $($ready.Count) tareas en estado Ready -> OK"
}

# Sección 7: Veredicto final (0 = OK, 1 = ALERTA)
function Sec7-Veredicto {
    Write-Output "`n[7] Veredicto: Sec4=$($script:Sec4) | Sec5=$($script:Sec5)"
    if ($script:Alertas -gt 0) { Write-Output "RESULTADO: ALERTA (exit 1)"; exit 1 }
    Write-Output "RESULTADO: OK (exit 0)"; exit 0
}

Write-Output "Radiografía de procesos - Windows ($env:COMPUTERNAME)`n"
$datos = Obtener-Procesos
Sec1-Tablero $datos
Sec2-Dueno $datos
Sec3-Consumo $datos
Sec4-Huerfanos $datos
Sec5-Servicios
Sec6-Agenda
Sec7-Veredicto
