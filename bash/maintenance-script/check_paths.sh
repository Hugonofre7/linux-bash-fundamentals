#!/usr/bin/env bash
set -euo pipefail

PATHS=(
  "/"
  "/home"
  "/var/log"
  "/ruta/prueba_inexistente"
)

MISSING_COUNT=0

echo "=== Revision de rutas en $(hostname) ==="
for path in "${PATHS[@]}"; do
  if [[ -e "${path}" ]]; then
    DISK_INFO="$(df -h "${path}" | awk 'NR==2 {print $5 " usado (" $3 " de " $2 ")"}')"
    echo "[OK]      ${path} -> ${DISK_INFO}"
  else
    echo "[FALTA]   ${path} (no existe)" >&2
    MISSING_COUNT=$((MISSING_COUNT + 1))
  fi
done

echo "Rutas faltantes: ${MISSING_COUNT}"
if [[ "${MISSING_COUNT}" -gt 0 ]]; then
  exit 1
fi
