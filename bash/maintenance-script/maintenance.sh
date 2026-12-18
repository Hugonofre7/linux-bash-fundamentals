#!/usr/bin/env bash
# ==============================================================================
# Repositorio: linux-bash-fundamentals
# Semana:      Semana 1 - Capítulos 1, 2 y 3 (Ward / Barrett)
# Módulo:      Laboratorio de Comandos y Jerarquía de Archivos
# Descripción: Script de prueba para validar variables del sistema y uptime.
# Autor:       Hugo Antonio Onofre
# ==============================================================================

# Detener la ejecución si ocurre un error
set -euo pipefail

echo "=============================================="
echo " INICIANDO DIAGNÓSTICO BÁSICO - SEMANA 1"
echo "=============================================="

# 1. Mostrar el tiempo de actividad del sistema (Uptime)
echo -n "Uptime del sistema: "
uptime -p

# 2. Mostrar el usuario actual y el directorio de trabajo
echo "Usuario actual: $(whoami)"
echo "Directorio actual: $(pwd)"

# 3. Mostrar espacio disponible en disco (Primer vistazo al filesystem)
echo "----------------------------------------------"
echo "Uso del sistema de archivos principal:"
df -h / | awk 'NR==1 || NR==2'

echo "=============================================="
echo " Diagnóstico finalizado con éxito."
echo "=============================================="

#!/usr/bin/env bash
# ==============================================================================
# Repositorio: linux-bash-fundamentals
# Semana:      Semana 4 - Capítulo 11 (Parte 2)
# Módulo:      Scripting en Bash y Mantenimiento del Sistema
# Descripción: Revisa uso de disco, servicios clave y logs con resumen y log.
# Autor:       Hugo Antonio Onofre
# ==============================================================================

#!/usr/bin/env bash
set -euo pipefail

DISK_THRESHOLD="${1:-80}"
LOG_LINES="${2:-10}"
REPORT_FILE="${HOME}/scripts/maintenance.log"
TIMESTAMP="$(date '+%Y-%m-%d %H:%M:%S')"

WARNINGS=0
ERRORS=0

if [[ ! "${DISK_THRESHOLD}" =~ ^[0-9]+$ ]] || [[ ! "${LOG_LINES}" =~ ^[0-9]+$ ]]; then
  echo "Error: DISK_THRESHOLD y LOG_LINES deben ser numeros enteros." >&2
  exit 1
fi

run_maintenance() {
  echo "=========================================="
  echo "Mantenimiento en $(hostname) — ${TIMESTAMP}"
  echo "Umbral de disco: ${DISK_THRESHOLD}% | Lineas de log: ${LOG_LINES}"
  echo "=========================================="

  echo ""
  echo "--- 1. Uso de disco (/) ---"
  df -h /
  DISK_USAGE="$(df -P / | awk 'NR==2 {gsub(/%/, "", $5); print $5}')"

  if [[ "${DISK_USAGE}" -ge "${DISK_THRESHOLD}" ]]; then
    echo "[ALERTA] Uso de disco en / (${DISK_USAGE}%) supera o iguala ${DISK_THRESHOLD}%."
    WARNINGS=$((WARNINGS + 1))
  else
    echo "[OK] Uso de disco en / (${DISK_USAGE}%) dentro del umbral."
  fi

  echo ""
  echo "--- 2. Servicios clave y logs recientes ---"
  for svc in ssh.service chrony.service systemd-resolved.service; do
    if systemctl is-active --quiet "${svc}"; then
      echo "[OK] ${svc} activo."
    else
      echo "[ERROR] ${svc} NO esta activo."
      ERRORS=$((ERRORS + 1))
    fi
  done

  echo ""
  echo "Ultimos eventos de error/criticos (journalctl):"
  if journalctl -p err -n "${LOG_LINES}" --no-pager 2>/dev/null | grep -q .; then
    journalctl -p err -n "${LOG_LINES}" --no-pager
  else
    echo "Sin entradas recientes de prioridad err o superior."
  fi

  echo ""
  echo "--- 3. Resumen ---"
  echo "Advertencias: ${WARNINGS} | Errores: ${ERRORS}"
  if [[ "${ERRORS}" -gt 0 ]]; then
    echo "Estado final: CRITICO"
  elif [[ "${WARNINGS}" -gt 0 ]]; then
    echo "Estado final: ATENCION"
  else
    echo "Estado final: SALUDABLE"
  fi
}

run_maintenance | tee -a "${REPORT_FILE}"

if [[ "${ERRORS}" -gt 0 ]]; then
  exit 2
fi