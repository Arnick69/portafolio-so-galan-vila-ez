# ⚙️ Semana 07: Planificación de CPU, Hilos y Paralelismo

![Semana](https://img.shields.io/badge/Semana-07-00F0FF?style=for-the-badge)
![Planificación](https://img.shields.io/badge/CPU-Planificaci%C3%B3n%20%7C%20Hilos-FF0055?style=for-the-badge)
![Shell](https://img.shields.io/badge/Shell-Bash%20%7C%20PowerShell-00FF66?style=for-the-badge)
![Estado](https://img.shields.io/badge/Build-Verificado-FCEE09?style=for-the-badge)

> **El jefe de cocina en acción: cambios de contexto, carga, afinidad, algoritmos de planificación, hilos, paralelismo real y ley de Amdahl**

| | |
|---|---|
| **Estudiantes** | Nicolas Galán · Leonardo Vilañez |
| **Docente** | Ing. Rubén Rumipamba, Ph.D. |
| **Institución** | EPN · FIEEC |
| **Paralelo** | GR1 |
| **Fecha** | 18/12/2026 |

---

## 📖 Descripción

En esta semana se analizó cómo el planificador de **AlmaLinux** y **Windows** reparte los cores entre procesos e hilos: cambios de contexto voluntarios e involuntarios, carga promedio (`loadavg`) frente a cola de listos (`ProcessorQueueLength`), afinidad de CPU, reparto equitativo (**EEVDF**) frente a prioridad estricta con rescate anti-inanición, comparación de algoritmos (`FCFS`, `SJF`, `SRTF`, `RR`, prioridades), modelo de hilos **1:1**, aceleración real frente a la **ley de Amdahl** y condición de carrera en datos compartidos.

## 📂 Contenido de la carpeta

| Archivo | Tipo | Descripción |
|---|---|---|
| `Comandos.md` | Markdown | Guía rápida comparativa de comandos en **PowerShell** (Windows) y **Bash** (Linux) para planificación, afinidad, hilos y paralelismo. |
| `informe_jefe_cocina.ps1` | PowerShell | Script de 6 funciones que revisa cores/SMT, cola de listos, top 5 de procesos con más hilos, cambios de contexto por segundo y prioridades base sin administrador (`exit 0` / `exit 1`). |
| `informe_jefe_cocina.sh` | Bash | Script de 6 funciones que revisa cores/SMT, carga promedio, top 5 de procesos con más hilos, cambios involuntarios y prioridades (`nice` / `FF` / `RR`) sin `sudo` (`exit 0` / `exit 1`). |
| `jefe_cocina_Windows.txt` | Texto | Captura de salida del script ejecutado en **Windows** (`DESKTOP-GE22DU9`). |
| `jefe_cocina_almalinux.txt` | Texto | Captura de salida del script ejecutado en **AlmaLinux**. |

## 🚀 Cómo ejecutar

**Windows (PowerShell):**
```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
.\informe_jefe_cocina.ps1
$LASTEXITCODE
```

**Linux (Bash / AlmaLinux):**
```bash
chmod +x informe_jefe_cocina.sh
./informe_jefe_cocina.sh
echo $?
```
