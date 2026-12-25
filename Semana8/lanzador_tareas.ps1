<#
Script:      lanzador_tareas.ps1
Asignatura:  Sistemas Operativos · Semana 8 · Deber 8
Autores:     Nicolas Galan, Leonardo Vilañez (GR1)
Fecha:       25/12/2026
Uso de IA:   Apoyo para estructurar funciones en PowerShell 7 (Start-Process,
             HasExited, WaitForExit) y validar duraciones y códigos de salida.
Uso:         pwsh -File .\lanzador_tareas.ps1 <archivo_tareas>
Códigos:     0 = todas las tareas terminaron con 0
             1 = al menos una tarea falló (ExitCode != 0)
             2 = error de uso o archivo inexistente / ilegible
#>

param(
    [string]$Archivo = ""
)

$script:Tareas = @()
$script:Registros = @()

# --- Validación de argumentos -------------------------------------------------
function Validar-Uso {
    if ([string]::IsNullOrWhiteSpace($Archivo) -or $args.Count -gt 0) {
        [Console]::Error.WriteLine("Uso: pwsh -File .\lanzador_tareas.ps1 <archivo_de_tareas>")
        exit 2
    }
    if (-not (Test-Path -LiteralPath $Archivo -PathType Leaf)) {
        [Console]::Error.WriteLine("Error: no se puede leer el archivo '$Archivo'.")
        exit 2
    }
}

# --- Sección 1 · Lista de tareas ----------------------------------------------
function Seccion1-LeerTareas {
    Write-Output "=== 1 · LISTA DE TAREAS ==="
    $lineas = Get-Content -LiteralPath $Archivo -Encoding UTF8
    foreach ($linea in $lineas) {
        $limpia = $linea.Trim()
        if ([string]::IsNullOrWhiteSpace($limpia) -or $limpia.StartsWith("#")) {
            continue
        }
        $script:Tareas += $limpia
    }
    Write-Output "Tareas leídas: $($script:Tareas.Count)"
    Write-Output ""
}

# --- Sección 2 · Lanzamiento en paralelo --------------------------------------
function Seccion2-LanzarTareas {
    Write-Output "=== 2 · LANZAMIENTO ==="
    for ($i = 0; $i -lt $script:Tareas.Count; $i++) {
        $orden = $script:Tareas[$i]
        $reloj = [System.Diagnostics.Stopwatch]::StartNew()
        $proc = Start-Process -FilePath "pwsh" `
            -ArgumentList @("-NoProfile", "-Command", $orden) `
            -WindowStyle Hidden `
            -PassThru
        # Guardar el handle asegura que ExitCode quede disponible al terminar
        $null = $proc.Handle

        $reg = [PSCustomObject]@{
            Num       = $i + 1
            Pid       = $proc.Id
            Orden     = $orden
            Proceso   = $proc
            Reloj     = $reloj
            Codigo    = $null
            Duracion  = "0.00"
            Terminado = $false
        }
        $script:Registros += $reg
        Write-Output ("[{0}] PID {1,-6} PPID {2,-6} {3}" -f $reg.Num, $reg.Pid, $PID, $reg.Orden)
    }
    Write-Output ""
}

# --- Sección 3 · Espera y medición real ---------------------------------------
function Seccion3-EsperarTareas {
    Write-Output "=== 3 · ESPERA ==="
    $restantes = $script:Registros.Count
    while ($restantes -gt 0) {
        foreach ($reg in $script:Registros) {
            if (-not $reg.Terminado -and $reg.Proceso.HasExited) {
                $reg.Proceso.WaitForExit()
                $reg.Reloj.Stop()
                $reg.Codigo = $reg.Proceso.ExitCode
                $reg.Duracion = "{0:F2}" -f $reg.Reloj.Elapsed.TotalSeconds
                $reg.Terminado = $true
                $restantes--
                Write-Output ("Terminó [{0}] PID {1,-6} · código {2,-3} · duración {3}s" -f `
                    $reg.Num, $reg.Pid, $reg.Codigo, $reg.Duracion)
            }
        }
        if ($restantes -gt 0) {
            Start-Sleep -Milliseconds 50
        }
    }
    Write-Output ""
}

# --- Sección 4 · Resumen y veredicto ------------------------------------------
function Seccion4-ResumenVeredicto {
    Write-Output "=== 4 · RESUMEN Y VEREDICTO ==="
    Write-Output ("{0,-3} | {1,-7} | {2,-6} | {3,-10} | {4}" -f "N", "PID", "CÓDIGO", "DURACIÓN", "TAREA")
    Write-Output "----+---------+--------+------------+------------------------------------------"
    $fallidas = 0
    foreach ($reg in $script:Registros) {
        if ($reg.Codigo -ne 0) {
            $fallidas++
        }
        Write-Output ("{0,-3} | {1,-7} | {2,-6} | {3,-10} | {4}" -f `
            $reg.Num, $reg.Pid, $reg.Codigo, "$($reg.Duracion)s", $reg.Orden)
    }
    Write-Output ""
    if ($fallidas -eq 0) {
        Write-Output "VEREDICTO: OK (todas las tareas terminaron con código 0) -> exit 0"
        exit 0
    } else {
        Write-Output "VEREDICTO: FALLO ($fallidas de $($script:Registros.Count) tareas fallaron) -> exit 1"
        exit 1
    }
}

# --- Ejecución principal ------------------------------------------------------
Validar-Uso
Write-Output ("LANZADOR DE TAREAS · WINDOWS ({0} · {1})" -f $env:COMPUTERNAME, (Get-Date -Format "yyyy-MM-dd HH:mm:ss"))
Write-Output ("Archivo: {0} | PID del lanzador: {1}" -f $Archivo, $PID)
Write-Output ""
Seccion1-LeerTareas
Seccion2-LanzarTareas
Seccion3-EsperarTareas
Seccion4-ResumenVeredicto
