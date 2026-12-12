# ⚙️ Semana 06: Procesos, Señales, Temporizadores y Servicios

![Semana](https://img.shields.io/badge/Semana-06-00F0FF?style=for-the-badge)
![Procesos](https://img.shields.io/badge/Procesos-PCB%20%7C%20Estados-FF0055?style=for-the-badge)
![Shell](https://img.shields.io/badge/Shell-Bash%20%7C%20PowerShell-00FF66?style=for-the-badge)
![Estado](https://img.shields.io/badge/Build-Verificado-FCEE09?style=for-the-badge)

> **El tablero de platos: estados de proceso, bloque de control (PCB), prioridades, señales, temporizadores y servicios del sistema**

| | |
|---|---|
| **Estudiantes** | Nicolas Galán · Leonardo Vilañez |
| **Docente** | Ing. Rubén Rumipamba, Ph.D. |
| **Institución** | EPN · FIEEC |
| **Paralelo** | GR1 |
| **Fecha** | 11/12/2026 |

---

## 📖 Descripción

En esta semana se analizó el ciclo de vida y la gestión de procesos en **AlmaLinux** y **Windows**: lectura del bloque de control (**PCB**), provocación de estados (`S`, `R`, `T`, `Z`) y huérfanos, prioridades (`nice` / `BasePriority`), herencia por copia de variables de entorno, manejo de señales (`trap` / `finally`), temporizadores (`timeout`, `systemd` timers, `cron`, Programador de tareas) y supervisión de demonios y servicios (`systemd` / `services.exe`).

## 📂 Contenido de la carpeta

| Archivo | Tipo | Descripción |
|---|---|---|
| `ayuda_memoria.md` | Markdown | Guía rápida comparativa de comandos en **PowerShell** (Windows) y **Bash** (Linux) para procesos, estados, prioridades, señales, relojes y servicios. |
| `radiografia_procesos.ps1` | PowerShell | Script de 7 funciones que audita procesos, hilos, consumo, huérfanos, procesos que no responden, servicios fallidos y tareas programadas sin administrador (`exit 0` / `exit 1`). |
| `radiografia_procesos.sh` | Bash | Script de 7 funciones que audita el tablero de procesos (`ps`), dueños, top 5 CPU/MEM, zombis con su padre, servicios (`systemctl`) y agenda (`timers`/`crontab`) sin `sudo` (`exit 0` / `exit 1`). |
| `radiografia_DESKTOP-FIEECEC_2026-12-11.txt` | Texto | Captura de salida del script ejecutado en **Windows**. |
| `radiografia_almalinux-vm_2026-12-11.txt` | Texto | Captura de salida del script ejecutado en **AlmaLinux**. |

## 🚀 Cómo ejecutar

**Windows (PowerShell):**
```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
.\radiografia_procesos.ps1
