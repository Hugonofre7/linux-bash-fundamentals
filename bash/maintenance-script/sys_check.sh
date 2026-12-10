#!/usr/bin/env bash

echo "=== Diagnostico del sistema ==="
echo "Host:   $(hostname)"
echo "Uptime: $(uptime -p)"
echo "Carga:  $(uptime | awk -F'load average:' '{print $2}' | xargs)"
echo "Disco:  $(df -h / | awk 'NR==2 {print $5 " usado (" $3 " de " $2 ")"}')"

#!/usr/bin/env bash
set -euo pipefail

TARGET_PATH="${1:-/}"

if [[ ! -e "${TARGET_PATH}" ]]; then
  echo "Error: la ruta '${TARGET_PATH}' no existe." >&2
  exit 1
fi

HOST_NAME="$(hostname)"
UPTIME_STR="$(uptime -p)"
LOAD_AVG="$(uptime | awk -F'load average:' '{print $2}' | xargs)"
DISK_USAGE="$(df -h "${TARGET_PATH}" | awk 'NR==2 {print $5 " usado (" $3 " de " $2 ")"}')"

echo "=== Diagnostico del sistema ==="
echo "Host:   ${HOST_NAME}"
echo "Uptime: ${UPTIME_STR}"
echo "Carga:  ${LOAD_AVG}"
echo "Ruta:   ${TARGET_PATH}"
echo "Disco:  ${DISK_USAGE}"