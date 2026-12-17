#!/usr/bin/env bash
set -euo pipefail

TARGET_HOST="${1:-google.com}"
SERVICE_NAME="${2:-ssh.service}"
CURRENT_USER="${USER}"

echo "=== Diagnostico rapido en $(hostname) (usuario: ${CURRENT_USER}) ==="

if ip -br a | grep -q "UP"; then
  echo "[OK] Interfaz de red activa detectada."
else
  echo "[ERROR] No hay interfaces de red en estado UP." >&2
  exit 1
fi

if [[ -z "${TARGET_HOST}" ]]; then
  echo "[ERROR] El host objetivo no puede estar vacio." >&2
  exit 1
elif dig +short "${TARGET_HOST}" | grep -qE '^[0-9a-fA-F:.]+$'; then
  RESOLVED_IP="$(dig +short "${TARGET_HOST}" | head -n 1)"
  echo "[OK] DNS resuelto para ${TARGET_HOST} -> ${RESOLVED_IP}"
else
  echo "[WARN] No se pudo resolver ${TARGET_HOST} por DNS." >&2
fi

if systemctl is-active --quiet "${SERVICE_NAME}"; then
  echo "[OK] Servicio ${SERVICE_NAME} activo."
else
  echo "[WARN] Servicio ${SERVICE_NAME} NO esta activo." >&2
fi

