## Capítulo 6: `systemd`, User Space y Unit Files

### 1. Script de Prueba
```bash
# Script ejecutable que registra un latido cada 10 segundos en /tmp/week3-heartbeat.log
ls -la ~/Projects/linux-bash-fundamentals/linux/week3-systemd-processes/scripts/heartbeat.sh

### 2. Creación y Carga del Unit File (/etc/systemd/system/week3-heartbeat.service)
Ini, TOML
[Unit]
Description=Week 3 Heartbeat Practice Service
After=network.target

[Service]
Type=simple
User=honofre7
ExecStart=/home/honofre7/Projects/linux-bash-fundamentals/linux/week3-systemd-processes/scripts/heartbeat.sh
Restart=on-failure
RestartSec=3

[Install]
WantedBy=multi-user.target
Bash
# Recargar definiciones de unidades en systemd tras crear o editar un unit file
sudo systemctl daemon-reload
systemctl cat week3-heartbeat.service

### 3. Ciclo de Vida con systemctl

# Habilitar en arranque, iniciar y revisar estado y cgroup
sudo systemctl enable week3-heartbeat.service
sudo systemctl start week3-heartbeat.service
systemctl status week3-heartbeat.service --no-pager

# Detener y deshabilitar para limpiar el entorno
sudo systemctl stop week3-heartbeat.service
sudo systemctl disable week3-heartbeat.service
systemctl is-active week3-heartbeat.service || true
Observación: systemctl enable crea el enlace simbólico bajo multi-user.target.wants, y systemctl status muestra el proceso principal y subprocesos (sleep) agrupados en su cgroup.