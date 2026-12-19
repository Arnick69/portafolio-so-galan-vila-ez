# Comandos · Semana 7 (Planificación de CPU, Hilos y Afinidad)

## Núcleos, carga y cambios de contexto

| Acción | Linux (Bash) | Windows (PowerShell) |
| :--- | :--- | :--- |
| Contar cores y CPU lógicas | `nproc` / `lscpu` | `Get-CimInstance Win32_Processor \| Select-Object NumberOfCores, NumberOfLogicalProcessors` |
| Ver fila de listos / carga | `cat /proc/loadavg` / `vmstat 1 5` (`r`) | `Get-CimInstance Win32_PerfFormattedData_PerfOS_System \| Select-Object ProcessorQueueLength` |
| Cambios de contexto/seg | `vmstat 1 5` (`cs`) | `Get-CimInstance Win32_PerfFormattedData_PerfOS_System \| Select-Object ContextSwitchesPersec` |
| Cambios de un proceso/hilo | `grep ctxt /proc/<PID>/status` | `Get-CimInstance Win32_PerfFormattedData_PerfProc_Thread -Filter "IDProcess=<PID>"` |

## Afinidad, reparto de CPU y prioridades

| Acción | Linux (Bash) | Windows (PowerShell) |
| :--- | :--- | :--- |
| Fijar proceso a un core | `taskset -c 0 <cmd>` | `$p.ProcessorAffinity = 1` |
| Ver máscara de afinidad | `taskset -p $$` / `taskset -cp $$` | `[Convert]::ToString([int64](Get-Process -Id $PID).ProcessorAffinity, 2)` |
| Ver en qué core corre | `ps -o pid,psr,pcpu,comm -C yes` (`PSR`) | Propiedad `ProcessorAffinity` |
| Medir % de CPU | `top -b -n 2 -d 3 \| grep -w yes` | `Get-CimInstance Win32_PerfFormattedData_PerfProc_Process` |
| Bajar prioridad propia | `nice -n 10 <cmd>` / `renice` | `$c.PriorityClass = 'BelowNormal'` |
| Prioridades no estándar | `ps -eo pid,ni,cls,comm` | `Get-Process \| Where-Object { $_.BasePriority -ne 8 }` |

## Hilos y paralelismo real

| Acción | Linux (Bash) | Windows (PowerShell) |
| :--- | :--- | :--- |
| Contar hilos de un proceso | `ps -o pid,nlwp,comm -p <PID>` | `(Get-Process -Id $PID).Threads.Count` |
| Ver ID de cada hilo | `ps -L -o pid,tid,psr,stat,comm -p <PID>` | `(Get-Process -Id $PID).Threads \| Select-Object Id, ThreadState, PriorityLevel` |
| Procesos con más hilos | `ps -eo nlwp,pid,comm --sort=-nlwp \| head -6` | `Get-Process \| Sort-Object { $_.Threads.Count } -Descending \| Select-Object -First 5` |
| Hilo principal | `TID = PID` en `ps -L` | Ningún `Id` coincide con `$PID` |
| Trabajo en paralelo | `./cocina_hilos -n <hilos>` (`pthreads`) | `Start-Job { ... }` |
| Medir tiempo | `./cocina_hilos -n <hilos> \| grep TOTAL` | `(Measure-Command { ... }).TotalSeconds` |
