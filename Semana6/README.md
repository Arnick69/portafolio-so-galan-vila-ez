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

---

## 📖 Descripción

En esta semana estudiamos el ciclo de vida y la administración de procesos en **AlmaLinux** y **Windows**, inspeccionando la tabla de procesos y el bloque de control (**PCB** vía `/proc` y `Get-Process`), provocando estados reales (`S`, `R`, `T`, `Z`) y procesos huérfanos, midiendo el reparto de CPU mediante prioridades (`nice` / `BasePriority`), comprobando la herencia por copia de variables de entorno, atrapando señales (`trap` / `finally`), programando temporizadores (`timeout`, `systemd` timers, `cron` y Programador de tareas) y supervisando demonios y servicios (`systemd` / `services.exe`).

## 📂 Contenido del repositorio

| Archivo | Tipo | Descripción |
|---|---|---|
| `ayuda_memoria.md` | Markdown | Tabla comparativa de comandos en **PowerShell** (Windows) y **Bash** (Linux) para procesos, estados, prioridades, señales, temporizadores y servicios. |
| `radiografia_procesos.ps1` | PowerShell | Script de 7 secciones que audita procesos, hilos, consumo de CPU/RAM, huérfanos, procesos que no responden, servicios fallidos y tareas programadas sin administrador (`exit 0` / `exit 1`). |
| `radiografia_procesos.sh` | Bash | Script de 7 secciones que audita el tablero de procesos (`ps`), dueños, top 5 CPU/MEM, zombis con su padre, servicios (`systemctl`) y agenda (`timers`/`crontab`) sin `sudo` (`exit 0` / `exit 1`). |
| `radiografia_DESKTOP-FIEECEC_2026-12-11.txt` | Texto | Captura de resultados obtenidos en el entorno **Windows**. |
| `radiografia_almalinux-vm_2026-12-11.txt` | Texto | Captura de resultados obtenidos en el entorno **AlmaLinux**. |

## 🚀 Cómo ejecutar

**Windows (PowerShell):**
```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
.\radiografia_procesos.ps1
