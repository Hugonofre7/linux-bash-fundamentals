#!/usr/bin/env bash

echo "=== Diagnostico del sistema ==="
echo "Host:   $(hostname)"
echo "Uptime: $(uptime -p)"
echo "Carga:  $(uptime | awk -F'load average:' '{print $2}' | xargs)"
echo "Disco:  $(df -h / | awk 'NR==2 {print $5 " usado (" $3 " de " $2 ")"}')"