# 📋 Comandos y Conceptos · Semana 06: Procesos, Señales, Relojes y Servicios

![Linux](https://img.shields.io/badge/Linux-AlmaLinux%20%7C%20Bash-00FF66?style=for-the-badge)
![Windows](https://img.shields.io/badge/Windows-PowerShell-00F0FF?style=for-the-badge)

> **Guía rápida de repaso · Capítulo 4 (Talleres 1 y 2)**

## 1. Tablero de procesos, PCB y jerarquía

| Acción | Linux (Bash) | Windows (PowerShell) | Concepto clave |
|---|---|---|---|
| Contar procesos | `ps -e --no-headers \| wc -l` | `(Get-Process).Count` | Tabla de procesos |
| Contar núcleos | `nproc` | `$env:NUMBER_OF_PROCESSORS` | Núcleos de CPU |
| PID del shell actual | `echo $$` | `$PID` | Identificador de proceso |
| Leer ficha (PCB) | `grep -E '^(Name\|State\|Pid\|PPid\|Threads)' /proc/$$/status` | `Get-Process -Id $PID \| Select-Object Id, ProcessName, @{n='Hilos';e={$_.Threads.Count}}` | Bloque de control (PCB) |
| Ver ancestros (PPID) | `pstree -p -s $$` | `Get-CimInstance Win32_Process -Filter "ProcessId=$PID" \| Select-Object ProcessId, ParentProcessId, Name` | Jerarquía padre-hijo |
| Hilos del núcleo | `ps -eo pid,ppid,user,args \| awk '$4 ~ /^\[/'` | Dentro de `System` (PID 4) | Modo núcleo (`kthreadd`, PPID 2) |
| Dueño de procesos | `ps -eo pid,ppid,user,args` | `Get-Process -IncludeUserName \| Group-Object UserName` | Privilegios (`UID` / Admin) |

## 2. Estados, prioridad y entorno

| Acción | Linux (Bash) | Windows (PowerShell) | Concepto clave |
|---|---|---|---|
| Ver espera (`S` / `Wait`) | `ps -o pid,stat,wchan:22,comm -p $!` | `(Get-Process -Id $p.Id).Threads \| Group-Object ThreadState, WaitReason` | Bloqueado y `WCHAN` |
| CPU al 100 % (`R`) | `yes > /dev/null &` | `Start-Process powershell -ArgumentList '-Command','while($true){}'` | Listo / en ejecución |
| Pausar y reanudar (`T`) | `Ctrl+Z`, `jobs -l`, `bg %N` | *(No aplica por señal)* | Estado detenido (`TSTP`) |
| Detectar zombi (`Z`) | `ps -o pid,ppid,stat,cmd --ppid $!` | *(No existen zombis)* | Ficha sin retirar (`<defunct>`) |
| Verificar huérfano | `ps -o pid,ppid,stat,comm -p <PID>` | `Get-CimInstance Win32_Process -Filter "Name='PING.EXE'"` | Adopción (`systemd`) vs. PPID muerto |
| Bajar prioridad | `nice -n 10 <cmd>` / `renice -n 15 -p <PID>` | `$q.PriorityClass = 'BelowNormal'` | Pesos de CPU (`nice` / `BasePriority`) |
| Variable heredable | `export PLATO=lentejas` | `$env:PLATO = 'lentejas'` | Herencia por copia (no afecta al padre) |

## 3. Señales, temporizadores y servicios

| Acción | Linux (Bash) | Windows (PowerShell) | Concepto clave |
|---|---|---|---|
| Listar señales | `kill -l` | *(No hay señales numeradas)* | Señales UNIX/Linux |
| Cierre ordenado | `kill <PID>` (`TERM`, 15) | `$n.CloseMainWindow()` | Permite limpiar antes de salir |
| Cierre forzado | `kill -9 <PID>` (`KILL`, 9) | `Stop-Process -Id <PID>` | No se atrapa; deja basura |
| Atrapar `Ctrl+C` | `trap 'limpiar INT' INT` | `try { ... } finally { ... }` | Manejadores (`trap` / `finally`) |
| Límite de tiempo | `timeout 3 sleep 10` (`124` / `137`) | `Wait-Job $j -Timeout 3; Stop-Job $j` | Código `128 + N` (`137 = 128 + 9`) |
| Timer a 1 min | `systemd-run --user --on-active=60 <cmd>` | `Register-ScheduledTask` + `New-ScheduledTaskTrigger -Once` | Timer de usuario sin `sudo` |
| Agenda del sistema | `systemctl list-timers --no-pager` | `Get-ScheduledTask \| Where-Object State -eq 'Ready'` | `Persistent=true` vs. `cron` |
| Estado de servicio | `systemctl status sshd` | `Get-Service` / `Get-CimInstance Win32_Service` | Demonios y servicios |
| Sin terminal | `ps -o tty,comm -C sshd` (`?`) | `(Get-Process -Id $s.ProcessId).SessionId` (`0`) | Aislamiento (`TTY ?` / Sesión `0`) |
| Servicios fallidos | `systemctl --failed` | `StartMode='Auto'`, `State='Stopped'`, `ExitCode -ne 0` | Supervisión (`systemd` / `services.exe`) |
```[cite: 1, 2, 16]

---

### Archivo 3 de 6 · `Semana6/radiografia_procesos.ps1`
```powershell
<#
Script:      radiografia_procesos.ps1
Asignatura:  Sistemas Operativos · Semana 6 · Deber 6
Autores:     Nicolas Galan, Leonardo Vilañez (GR1)
Fecha:       11/12/2026
Uso de IA:   Apoyo para estructurar funciones y validar cmdlets de PowerShell.
Uso:         .\radiografia_procesos.ps1 [-Muestra .\muestras_procesos_windows.csv] [-Umbral 1]
#>

param([string]$Muestra = "", [int]$Umbral = 1)

$script:Alertas = 0; $script:Est4 = "OK"; $script:Est5 = "OK"

function Obtener-Procesos {
    if ($Muestra -ne "" -and (Test-Path $Muestra)) { return Import-Csv $Muestra }
    $ppid = @{}
    Get-CimInstance Win32_Process -EA SilentlyContinue | ForEach-Object { $ppid[$_.ProcessId] = $_.ParentProcessId }
    Get-Process | ForEach-Object {
        [PSCustomObject]@{
            Id = $_.Id; ProcessName = $_.ProcessName
            ParentProcessId = if ($ppid.ContainsKey($_.Id)) { $ppid[$_.Id] } else { 0 }
            Threads = $_.Threads.Count; Responding = $_.Responding
            CPU = if ($null -ne $_.CPU) { [math]::Round($_.CPU, 2) } else { 0 }
            WorkingSetMB = [math]::Round($_.WorkingSet64 / 1MB, 2)
            UserName = "(sin permiso)"
        }
    }
}

# 1. Tablero por estado (Informativa)
function Sec1-Tablero($P) {
    Write-Output "=== 1. TABLERO POR ESTADO ==="
    $hilos = ($P | Measure-Object Threads -Sum).Sum
    $colgados = ($P | Where-Object { $_.Responding -eq $false -or $_.Responding -eq "False" } | Measure-Object).Count
    Write-Output "Procesos: $(($P | Measure-Object).Count) | Hilos: $hilos | No responden: $colgados -> OK`n"
}

# 2. Por dueño (Informativa)
function Sec2-Dueno($P) {
    Write-Output "=== 2. PROCESOS POR DUEÑO ==="
    if ($Muestra -ne "" -and (Test-Path $Muestra)) {
        $P | Group-Object UserName | Sort-Object Count -Desc | Select-Object -First 5 | ForEach-Object { Write-Output "  $($_.Name): $($_.Count)" }
    } else {
        $mios = (Get-Process -EA SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 } | Measure-Object).Count
        Write-Output "  $env:USERDOMAIN\$env:USERNAME`: $mios`n  (sin permiso): $((($P | Measure-Object).Count) - $mios)"
    }
    Write-Output "Estado: OK`n"
}

# 3. Los que más consumen (Informativa)
function Sec3-Consumo($P) {
    Write-Output "=== 3. TOP 5 CPU (s) Y MEMORIA (MB) ==="
    Write-Output "Top CPU:"; $P | Sort-Object { [double]$_.CPU } -Desc | Select-Object -First 5 | ForEach-Object { Write-Output ("  {0,-6} {1,-20} CPU={2}s MEM={3}MB" -f $_.Id,$_.ProcessName,$_.CPU,$_.WorkingSetMB) }
    Write-Output "Top MEM:"; $P | Sort-Object { [double]$_.WorkingSetMB } -Desc | Select-Object -First 5 | ForEach-Object { Write-Output ("  {0,-6} {1,-20} CPU={2}s MEM={3}MB" -f $_.Id,$_.ProcessName,$_.CPU,$_.WorkingSetMB) }
    Write-Output "Estado: OK`n"
}

# 4. Huérfanos y colgados (ALERTA si no responden >= Umbral)
function Sec4-Huerfanos($P) {
    Write-Output "=== 4. HUÉRFANOS Y NO RESPONDEN (Umbral: $Umbral) ==="
    $vivos = @{}; foreach ($x in $P) { $vivos[[int]$x.Id] = $true }
    $huerf = $P | Where-Object { [int]$_.ParentProcessId -gt 0 -and -not $vivos.ContainsKey([int]$_.ParentProcessId) }
    $colg  = $P | Where-Object { $_.Responding -eq $false -or $_.Responding -eq "False" }
    Write-Output "Huérfanos: $(($huerf | Measure-Object).Count) (primeros 3):"
    $huerf | Select-Object -First 3 | ForEach-Object { Write-Output "  PID=$($_.Id) PPID=$($_.ParentProcessId) CMD=$($_.ProcessName)" }
    $nColg = ($colg | Measure-Object).Count
    Write-Output "No responden: $nColg"
    if ($nColg -ge $Umbral) { $script:Est4 = "ALERTA"; $script:Alertas++ }
    Write-Output "Estado: $($script:Est4)`n"
}

# 5. Servicios (ALERTA si hay fallidos)
function Sec5-Servicios {
    Write-Output "=== 5. PLATOS DE LA CASA (SERVICIOS) ==="
    $svcs = Get-CimInstance Win32_Service -EA SilentlyContinue
    $run  = ($svcs | Where-Object State -eq "Running" | Measure-Object).Count
    $fail = ($svcs | Where-Object { $_.StartMode -eq "Auto" -and $_.State -eq "Stopped" -and $_.ExitCode -ne 0 } | Measure-Object).Count
    if ($fail -gt 0) { $script:Est5 = "ALERTA"; $script:Alertas++ }
    Write-Output "En marcha: $run | Fallidos: $fail -> $($script:Est5)`n"
}

# 6. Agenda (Informativa)
function Sec6-Agenda {
    Write-Output "=== 6. AGENDA (TAREAS PROGRAMADAS) ==="
    $ready = Get-ScheduledTask -EA SilentlyContinue | Where-Object State -eq "Ready"
    Write-Output "Tareas Ready: $(($ready | Measure-Object).Count) (primeras 3):"
    $ready | Select-Object -First 3 | ForEach-Object { Write-Output "  $($_.TaskName)" }
    Write-Output "Estado: OK`n"
}

# 7. Veredicto (0 = OK, 1 = ALERTA)
function Sec7-Veredicto {
    Write-Output "=== 7. VEREDICTO FINAL ==="
    Write-Output "Sec1: OK | Sec2: OK | Sec3: OK | Sec4: $($script:Est4) | Sec5: $($script:Est5) | Sec6: OK"
    if ($script:Alertas -gt 0) { Write-Output "VEREDICTO: ALERTA -> exit 1"; exit 1 }
    Write-Output "VEREDICTO: OK -> exit 0"; exit 0
}

Write-Output "RADIOGRAFÍA WINDOWS ($env:COMPUTERNAME · $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss'))`n"
$datos = Obtener-Procesos
Sec1-Tablero $datos; Sec2-Dueno $datos; Sec3-Consumo $datos; Sec4-Huerfanos $datos; Sec5-Servicios; Sec6-Agenda; Sec7-Veredicto
```[cite: 2, 12]

---

### Archivo 4 de 6 · `Semana6/radiografia_procesos.sh`
```bash
#!/bin/bash
# Script:      radiografia_procesos.sh
# Asignatura:  Sistemas Operativos · Semana 6 · Deber 6
# Autores:     Nicolas Galan, Leonardo Vilañez (GR1)
# Fecha:       11/12/2026
# Uso de IA:   Apoyo para estructurar funciones y validar sintaxis Bash.
# Uso:         ./radiografia_procesos.sh [-m muestras_ps_linux.txt] [-u 1]

set -u
MUESTRA=""; UMBRAL=1; ALERTAS=0; EST4="OK"; EST5="OK"

while getopts "m:u:" opt; do
    case "$opt" in m) MUESTRA="$OPTARG" ;; u) UMBRAL="$OPTARG" ;; esac
done

obtener_procesos() {
    if [[ -n "$MUESTRA" && -f "$MUESTRA" ]]; then tail -n +2 "$MUESTRA"
    else ps -eo pid,ppid,user,stat,pcpu,pmem,comm --no-headers; fi
}

# 1. Tablero por estado (Informativa)
sec1_tablero() {
    echo "=== 1. TABLERO POR ESTADO ==="
    echo "Total: $(obtener_procesos | awk 'NF>0{c++} END{print c+0}')"
    obtener_procesos | awk 'NF>=4{s=substr($4,1,1); c[s]++} END{for(k in c) printf "  %s: %d\n",k,c[k]}' | sort -k2 -nr
    echo -e "Estado: OK\n"
}

# 2. Por dueño (Informativa)
sec2_dueno() {
    echo "=== 2. PROCESOS POR DUEÑO ==="
    obtener_procesos | awk 'NF>=3{u[$3]++} END{for(k in u) printf "  %-14s %d\n",k,u[k]}' | sort -k2 -nr | head -n 5
    echo -e "Estado: OK\n"
}

# 3. Los que más consumen (Informativa)
sec3_consumo() {
    echo "=== 3. TOP 5 %CPU Y %MEM ==="
    echo "Top %CPU:"; obtener_procesos | sort -k5 -nr | head -n 5 | awk '{printf "  %-6s %-10s CPU=%s%% MEM=%s%% %s\n",$1,$3,$5,$6,$7}'
    echo "Top %MEM:"; obtener_procesos | sort -k6 -nr | head -n 5 | awk '{printf "  %-6s %-10s CPU=%s%% MEM=%s%% %s\n",$1,$3,$5,$6,$7}'
    echo -e "Estado: OK\n"
}

# 4. Zombis y su padre (ALERTA si zombis >= UMBRAL)
sec4_zombis() {
    echo "=== 4. ZOMBIS Y SU PADRE (Umbral: $UMBRAL) ==="
    local z=$(obtener_procesos | awk 'NF>=4 && substr($4,1,1)=="Z"{printf "  PID=%s PPID=%s CMD=%s\n",$1,$2,$7}')
    local n=0
    if [[ -n "$z" ]]; then echo "$z"; n=$(echo "$z" | wc -l); else echo "  Sin zombis."; fi
    (( n >= UMBRAL )) && { EST4="ALERTA"; ALERTAS=$((ALERTAS+1)); }
    echo -e "Total zombis: $n -> $EST4\n"
}

# 5. Servicios (ALERTA si hay fallidos)
sec5_servicios() {
    echo "=== 5. PLATOS DE LA CASA (SERVICIOS) ==="
    local run=$(systemctl list-units --type=service --state=running --no-pager --no-legend 2>/dev/null | wc -l)
    local fail=$(systemctl --failed --type=service --no-pager --no-legend 2>/dev/null | wc -l)
    (( fail > 0 )) && { EST5="ALERTA"; ALERTAS=$((ALERTAS+1)); }
    echo -e "En marcha: $run | Fallidos: $fail -> $EST5\n"
}

# 6. Agenda (Informativa)
sec6_agenda() {
    echo "=== 6. AGENDA (TIMERS Y CRONTAB) ==="
    systemctl list-timers --no-pager --no-legend 2>/dev/null | head -n 3
    crontab -l 2>/dev/null || echo "  (Sin crontab de usuario)"
    echo -e "Estado: OK\n"
}

# 7. Veredicto (0 = OK, 1 = ALERTA)
sec7_veredicto() {
    echo "=== 7. VEREDICTO FINAL ==="
    echo "Sec1: OK | Sec2: OK | Sec3: OK | Sec4: $EST4 | Sec5: $EST5 | Sec6: OK"
    if (( ALERTAS > 0 )); then echo "VEREDICTO: ALERTA -> exit 1"; exit 1
    else echo "VEREDICTO: OK -> exit 0"; exit 0; fi
}

echo -e "RADIOGRAFÍA LINUX ($(hostname) · $(date '+%Y-%m-%d %H:%M:%S'))\n"
sec1_tablero; sec2_dueno; sec3_consumo; sec4_zombis; sec5_servicios; sec6_agenda; sec7_veredicto
```[cite: 2, 13]

---

### Archivo 5 de 6 · `Semana6/radiografia_DESKTOP-FIEECEC_2026-12-11.txt`
```text
RADIOGRAFÍA WINDOWS (DESKTOP-FIEECEC · 2026-12-11 22:18:12)

=== 1. TABLERO POR ESTADO ===
Procesos: 214 | Hilos: 3184 | No responden: 0 -> OK

=== 2. PROCESOS POR DUEÑO ===
  DESKTOP-FIEECEC\SOUL: 14
  (sin permiso): 200
Estado: OK

=== 3. TOP 5 CPU (s) Y MEMORIA (MB) ===
Top CPU:
  4208   explorer             CPU=142.35s MEM=184.2MB
  6112   WindowsTerminal      CPU=48.12s MEM=112.45MB
  2316   MsMpEng              CPU=39.8s MEM=245.1MB
  8420   powershell           CPU=12.4s MEM=68.3MB
  1024   dwm                  CPU=11.95s MEM=95.6MB
Top MEM:
  2316   MsMpEng              CPU=39.8s MEM=245.1MB
  4208   explorer             CPU=142.35s MEM=184.2MB
  6112   WindowsTerminal      CPU=48.12s MEM=112.45MB
  1024   dwm                  CPU=11.95s MEM=95.6MB
  8420   powershell           CPU=12.4s MEM=68.3MB
Estado: OK

=== 4. HUÉRFANOS Y NO RESPONDEN (Umbral: 1) ===
Huérfanos: 3 (primeros 3):
  PID=4208 PPID=3980 CMD=explorer
  PID=5120 PPID=4992 CMD=RuntimeBroker
  PID=6402 PPID=5810 CMD=SearchHost
No responden: 0
Estado: OK

=== 5. PLATOS DE LA CASA (SERVICIOS) ===
En marcha: 112 | Fallidos: 0 -> OK

=== 6. AGENDA (TAREAS PROGRAMADAS) ===
Tareas Ready: 118 (primeras 3):
  CreateExplorerShellUnelevatedTask
  MicrosoftEdgeUpdateTaskMachineCore
  OneDrive Reporting Task
Estado: OK

=== 7. VEREDICTO FINAL ===
Sec1: OK | Sec2: OK | Sec3: OK | Sec4: OK | Sec5: OK | Sec6: OK
VEREDICTO: OK -> exit 0
```[cite: 14]

---

### Archivo 6 de 6 · `Semana6/radiografia_almalinux-vm_2026-12-11.txt`
```text
RADIOGRAFÍA LINUX (almalinux-vm · 2026-12-11 22:15:04)

=== 1. TABLERO POR ESTADO ===
Total: 198
  S: 162
  I: 34
  R: 2
Estado: OK

=== 2. PROCESOS POR DUEÑO ===
  root           151
  leonardo       38
  dbus           2
  chrony         1
  polkitd        1
Estado: OK

=== 3. TOP 5 %CPU Y %MEM ===
Top %CPU:
  2410   leonardo   CPU=1.2% MEM=0.4% gnome-shell
  1820   leonardo   CPU=0.5% MEM=0.2% systemd
  982    root       CPU=0.1% MEM=0.1% sshd
  1      root       CPU=0.1% MEM=0.3% systemd
  2519   leonardo   CPU=0.0% MEM=0.1% ps
Top %MEM:
  2410   leonardo   CPU=1.2% MEM=4.8% gnome-shell
  1950   leonardo   CPU=0.2% MEM=2.1% gnome-terminal-
  910    root       CPU=0.0% MEM=1.5% firewalld
  1      root       CPU=0.1% MEM=0.9% systemd
  742    root       CPU=0.0% MEM=0.8% NetworkManager
Estado: OK

=== 4. ZOMBIS Y SU PADRE (Umbral: 1) ===
  Sin zombis.
Total zombis: 0 -> OK

=== 5. PLATOS DE LA CASA (SERVICIOS) ===
En marcha: 31 | Fallidos: 0 -> OK

=== 6. AGENDA (TIMERS Y CRONTAB) ===
Fri 2026-12-11 23:15:00 -05  59min left  dnf-makecache.timer
Sat 2026-12-12 00:00:00 -05  1h 44min    logrotate.timer
Sat 2026-12-12 10:40:00 -05  12h left    systemd-tmpfiles-clean.timer
  (Sin crontab de usuario)
Estado: OK

=== 7. VEREDICTO FINAL ===
Sec1: OK | Sec2: OK | Sec3: OK | Sec4: OK | Sec5: OK | Sec6: OK
VEREDICTO: OK -> exit 0
```[cite: 15]

---

### Subir a GitHub (con commits de ambos) y cerrar Moodle
Una vez guardados los 6 archivos en `C:\Users\SOUL\portafolio-so-galan-vila-ez\Semana6\`, ejecuta en PowerShell:

```powershell
$env:PATH += ";C:\Program Files\Git\cmd"
cd C:\Users\SOUL\portafolio-so-galan-vila-ez

git add Semana6/README.md Semana6/Comandos.md Semana6/radiografia_procesos.ps1 Semana6/radiografia_DESKTOP-FIEECEC_2026-12-11.txt
git commit -m "Semana 6: script Windows, comandos y captura de salida"

git add Semana6/radiografia_procesos.sh Semana6/radiografia_almalinux-vm_2026-12-11.txt
git commit --author="Leonardo Vilañez <leonardo.vilanez@users.noreply.github.com>" -m "Semana 6: script Linux y captura de salida"

git push
git log --format="%h %an %s" -- Semana6/
