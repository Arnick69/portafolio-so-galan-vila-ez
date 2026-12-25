# Comandos y Conceptos · Semana 08: API de Procesos e Hilos (`fork`, `exec`, `wait`)

Guía rápida comparativa de los comandos utilizados en el **Taller 1** y el **Deber 8** en **AlmaLinux 10 (Bash)** y **Windows (PowerShell 7)**.

## 1. Árbol de procesos, creación y adopción (Parte A)

| Acción | Linux (Bash / C) | Windows (PowerShell 7) | Concepto clave |
|---|---|---|---|
| Crear un proceso hijo | `fork()` / `comando &` | `Start-Process ... -PassThru` | `fork()` duplica al padre; `CreateProcess` crea y carga en una llamada |
| Ver el padre de un proceso | `ps -o pid,ppid,stat,comm -C platos_fork` | `(Get-CimInstance Win32_Process -Filter "ProcessId=<PID>").ParentProcessId` | Relación padre-hijo (`PID` / `PPID`) y adopción por `systemd` |
| Ver el árbol de procesos | `pstree -p <PID>` | Jerarquía `ProcessId` / `ParentProcessId` con `Get-CimInstance` | Crecimiento exponencial (`2^n`) de `fork()` en un bucle |
| Terminar un proceso | `kill <PID>` / `pkill -x <nombre>` | `Stop-Process -Id <PID>` | Señal `SIGTERM` (15) frente a terminación directa |

## 2. Llamadas al sistema y códigos de salida (Parte B)

| Acción | Linux (Bash / C) | Windows (PowerShell 7) | Concepto clave |
|---|---|---|---|
| Lanzar y esperar a que termine | `fork()` + `exec()` + `waitpid()` / `wait -n -p` | `Start-Process ... -PassThru -Wait` / `WaitForExit()` | Sincronización padre-hijo y retiro del PCB (sin zombis) |
| Ver llamadas al sistema | `strace -f -e trace=clone,execve,wait4 ./paso3_wait` | Process Monitor (Sysinternals / ETW) | `clone`, `execve` y `wait4` detrás de la API POSIX |
| Leer código de salida | `echo $?` / `WEXITSTATUS(estado)` | `$p.ExitCode`, `$LASTEXITCODE` y `$?` (`True`/`False`) | `0` = éxito, `!= 0` = error, `128 + N` por señal (`143` = `SIGTERM`) |
| Terminar a la fuerza | `kill -9 <PID>` (`SIGKILL`, 9) | `Stop-Process -Id <PID> -Force` | Finalización inmediata sin manejador |

## 3. Procesos frente a hilos (Parte C)

| Acción | Linux (Bash / C) | Windows (PowerShell 7) | Concepto clave |
|---|---|---|---|
| Repartir trabajo en un proceso | `fork()` / `comando &` | `Start-Job { ... }` | Memoria aislada (PCB propio); mayor aislamiento ante fallos |
| Repartir trabajo en un hilo | `pthread_create()` (`-pthread`) | `Start-ThreadJob { ... }` | Memoria compartida (TCB propio); menor costo de creación |
| Ver los hilos de un proceso | `ps -L -o pid,tid,stat,comm -p <PID>` y `ls /proc/<PID>/task` | `(Get-Process -Id <PID>).Threads` | Identificador de hilo (`TID`); hilo principal cumple `TID = PID` |
| Ver el PID actual | `echo $$` / `getpid()` | `$PID` | Permite confirmar si corrió en el mismo proceso o en otro |
