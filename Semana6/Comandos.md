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


git add Semana6/radiografia_procesos.sh Semana6/radiografia_almalinux-vm_2026-12-11.txt
git commit --author="Leonardo Vilañez <leonardo.vilanez@users.noreply.github.com>" -m "Semana 6: script Linux y captura de salida"

git push
git log --format="%h %an %s" -- Semana6/
