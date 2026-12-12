# Comandos · Semana 6 (Procesos, Señales, Relojes y Servicios)

## Procesos y jerarquía

| Acción | Linux (Bash) | Windows (PowerShell) |
| :--- | :--- | :--- |
| Listar / contar procesos | `ps -e` | `Get-Process` |
| Núcleos de CPU | `nproc` | `$env:NUMBER_OF_PROCESSORS` |
| PID del shell actual | `echo $$` | `$PID` |
| Ficha del proceso (PCB) | `cat /proc/$$/status` | `Get-Process -Id $PID` |
| Padre y ancestros (PPID) | `pstree -p -s $$` | `Get-CimInstance Win32_Process` |
| Procesos por dueño | `ps -eo pid,user,comm` | `Get-Process -IncludeUserName` |

## Estados, prioridad y entorno

| Acción | Linux (Bash) | Windows (PowerShell) |
| :--- | :--- | :--- |
| Monitor en tiempo real | `top` | `Get-Process` |
| Segundo plano / pausa | `Ctrl+Z`, `jobs`, `bg`, `fg` | `Start-Job`, `Stop-Job` |
| Cambiar prioridad | `nice -n 10` / `renice` | `$p.PriorityClass = 'BelowNormal'` |
| Variable de entorno | `export VAR=valor` | `$env:VAR = 'valor'` |

## Señales, relojes y servicios

| Acción | Linux (Bash) | Windows (PowerShell) |
| :--- | :--- | :--- |
| Listar señales | `kill -l` | — |
| Cierre ordenado | `kill <PID>` (`TERM`) | `$p.CloseMainWindow()` |
| Cierre forzado | `kill -9 <PID>` (`KILL`) | `Stop-Process -Id <PID>` |
| Atrapar `Ctrl+C` | `trap 'cmd' INT TERM` | `try { ... } finally { ... }` |
| Límite de tiempo | `timeout 3 <cmd>` | `Wait-Job $j -Timeout 3` |
| Programar tarea | `systemd-run --user --on-active=60` | `Register-ScheduledTask` |
| Ver agenda | `systemctl list-timers` / `crontab -l` | `Get-ScheduledTask` |
| Estado de servicios | `systemctl status` / `systemctl --failed` | `Get-Service` / `Get-CimInstance Win32_Service` |
```[cite: 1, 2]
