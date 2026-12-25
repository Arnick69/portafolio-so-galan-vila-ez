# Semana 08: API de Procesos e Hilos (`fork`, `exec`, `wait`)

Esta carpeta contiene los scripts, listas de tareas, informes de ejecución y guía comparativa correspondientes al **Deber 8 (Lanzador de tareas)** de la asignatura Sistemas Operativos (FIEEC - EPN), docente Rubén Rumipamba.

## Integrantes

- **Nicolas Galan** (Windows / PowerShell 7)
- **Leonardo Vilañez** (Linux / AlmaLinux 10)
- **Paralelo:** GR1
- **Fecha:** 25/12/2026

## Contenido de la carpeta

| Archivo | Descripción |
|---|---|
| `lanzador_tareas.sh` | Script en Bash 5 con 4 funciones que lee tareas, las lanza en paralelo (`&`, `$!`), las espera en orden de finalización (`wait -n -p`) y emite tabla resumen y veredicto. |
| `lanzador_tareas.ps1` | Script en PowerShell 7 con 4 funciones que lee tareas (`Get-Content`), las lanza en paralelo (`Start-Process -PassThru`), las espera (`HasExited`, `WaitForExit()`) y emite tabla resumen y veredicto. |
| `tareas_linux.txt` | Lista de 5 tareas de prueba para AlmaLinux (incluye comentarios `#` y una tarea con fallo controlado). |
| `tareas_windows.txt` | Lista de 5 tareas de prueba para PowerShell 7 (incluye comentarios `#` y una tarea con fallo controlado). |
| `informe_linux.txt` | Informe de ejecución de ejemplo obtenido en AlmaLinux sin `sudo`. |
| `informe_windows.txt` | Informe de ejecución de ejemplo obtenido en Windows (PowerShell 7) sin administrador. |
| `Comandos.md` | Ayuda memoria comparativa de comandos Linux y Windows de la Semana 8. |
| `README.md` | Documentación general de la carpeta e instrucciones de ejecución. |

## Ejecución de los scripts

### Linux (AlmaLinux 10 / Bash 5+)

```bash
chmod +x semana08/lanzador_tareas.sh
./semana08/lanzador_tareas.sh semana08/tareas_linux.txt | tee semana08/informe_linux.txt
echo "Código de salida: ${PIPESTATUS[0]}"
```

### Windows (PowerShell 7 / `pwsh`)

```powershell
pwsh -File .\semana08\lanzador_tareas.ps1 .\semana08\tareas_windows.txt | Tee-Object -FilePath .\semana08\informe_windows.txt
$LASTEXITCODE
```

## Códigos de salida

Ambos scripts evalúan el resultado real de todas las tareas lanzadas y devuelven:

- `0`: Todas las tareas terminaron con código `0`.
- `1`: Al menos una tarea falló (código distinto de `0`).
- `2`: Error de uso (falta el argumento o el archivo de tareas no existe / no se puede leer).

## Declaración de uso ético de IA

Se utilizó inteligencia artificial como apoyo académico para verificar el comportamiento de `wait -n -p` en Bash 5 y del handle de procesos en PowerShell 7 (`HasExited` / `WaitForExit()`), comprobar el reto en `minishell.c` y estructurar la documentación de la carpeta `semana08/`.

- Validacion de lanzador_tareas.sh y evidencias en AlmaLinux 10 por Leonardo Vilanez.
