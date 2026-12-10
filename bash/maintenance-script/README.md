# Fundamentos de Scripting en Bash

## `sys_check.sh`
Muestra un diagnóstico rápido del equipo (`Host`, `Uptime`, `Carga` y `Disco`).

```bash
chmod +x bash/sys_check.sh
./bash/sys_check.sh

## Evolución de `sys_check.sh`

* **Modo seguro (`set -euo pipefail`):** Frena el script ante errores, variables no definidas o fallos en tuberías.
* **Argumento con valor por defecto (`${1:-/}`):** Evalúa la ruta indicada en `$1` o `/` si no se pasa argumento.
* **Validación y código de salida (`if [[ ! -e ... ]]` + `exit 1`):** Envía el mensaje de error a `stderr` (`>&2`) y devuelve código `1` si la ruta no existe.
* **Sobrescritura puntual (`>|`):** Permite sobrescribir un archivo existente cuando la sesión tiene activo `noclobber`.

```bash
# Uso por defecto (/)
./bash/sys_check.sh

# Uso con ruta específica
./bash/sys_check.sh /home

# Comprobación de código de salida en ruta inexistente
./bash/sys_check.sh /ruta/inexistente || echo "Codigo de salida: $?"

## `check_paths.sh`
Revisa una lista de rutas mediante un arreglo y un bucle `for`, acumulando las faltantes y devolviendo código `1` si alguna no existe.

```bash
chmod +x bash/check_paths.sh
./bash/check_paths.sh || echo "Codigo de salida: $?"

## `check_paths_fn.sh`
Encapsula la comprobación de cada ruta en la función `check_single_path` con variables `local`, conservando el conteo de rutas faltantes y el código de salida `1`.

chmod +x bash/check_paths_fn.sh
./bash/check_paths_fn.sh || echo "Codigo de salida: $?"