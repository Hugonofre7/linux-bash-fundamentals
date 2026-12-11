cat << 'EOF' >| ~/scripts/rutas.txt
/
/home
/var/log
/ruta/prueba_inexistente
EOF

cat << 'EOF' >| ~/scripts/check_paths_file.sh
#!/usr/bin/env bash
set -euo pipefail

INPUT_FILE="${1:-$HOME/scripts/rutas.txt}"

if [[ ! -r "${INPUT_FILE}" ]]; then
  echo "Error: no se puede leer el archivo '${INPUT_FILE}'." >&2
  exit 1
fi

MISSING_COUNT=0

check_single_path() {
  local target="$1"
  if [[ -e "${target}" ]]; then
    local disk_info
    disk_info="$(df -h "${target}" | awk 'NR==2 {print $5 " usado (" $3 " de " $2 ")"}')"
    echo "[OK]      ${target} -> ${disk_info}"
  else
    echo "[FALTA]   ${target} (no existe)" >&2
    MISSING_COUNT=$((MISSING_COUNT + 1))
  fi
}

echo "=== Revision desde archivo (${INPUT_FILE}) en $(hostname) ==="
while IFS= read -r path || [[ -n "${path}" ]]; do
  [[ -z "${path}" || "${path}" == \#* ]] && continue
  check_single_path "${path}"
done < "${INPUT_FILE}"

echo "Rutas faltantes: ${MISSING_COUNT}"
if [[ "${MISSING_COUNT}" -gt 0 ]]; then
  exit 1
fi
EOF
chmod +x ~/scripts/check_paths_file.sh
~/scripts/check_paths_file.sh || echo "Codigo de salida: $?"