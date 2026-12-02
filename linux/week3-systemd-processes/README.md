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

## Capítulo 7 (Parte 1): Logging (`journalctl`) y Tiempo (`timedatectl`)

### 1. Consulta y Filtrado de Registros con `journalctl`
```bash
# Registros de una unidad específica
journalctl -u week3-heartbeat.service --no-pager -n 15

# Errores del arranque actual (-b: boot actual, -p err: prioridad err)
journalctl -b -p err --no-pager | tail -n 15

# Filtrado por ventana temporal
journalctl --since today --no-pager | tail -n 15
Observación: journalctl -b -p err permitió detectar un timeout de 90 segundos esperando el UUID del disco loop de práctica de la Semana 2, explicando gran parte de la demora en userspace del arranque.

### 2. Zona Horaria y Sincronización del Reloj con timedatectl
Bash
# Estado de hora local, UTC, zona horaria y sincronización NTP
timedatectl status

# Buscar zonas horarias disponibles
timedatectl list-timezones | grep -iE "mexico|america/mexico_city"
Observación: El sistema usa America/Mexico_City con sincronización activa (System clock synchronized: yes, NTP service: active).

## Capítulo 8: Procesos y Recursos (`ps`, `top`, `nice` / `renice`, `kill`)

### 1. Inspección de Procesos y Carga del Sistema
```bash
# Procesos del usuario ordenados por consumo de CPU
ps -u honofre7 -o pid,ppid,ni,stat,pcpu,pmem,comm --sort=-pcpu | head -n 15

# Carga promedio y tiempo de actividad
uptime

# Instantánea de top en modo batch para el usuario
top -u honofre7 -n 1 -b | head -n 15

Observación: Permite identificar jerarquía (PID/PPID), estado (STAT), prioridad (NI), espera de E/S (%Cpu(s) wa) y procesos zombi (zombie).

### 2. Prioridad de Planificación y Control con Señales
Bash
# Iniciar proceso con prioridad baja (nice +10) en segundo plano
nice -n 10 sleep 120 &
PID_SLEEP=$!
ps -p "$PID_SLEEP" -o pid,ppid,ni,stat,comm

# Ajustar prioridad en caliente
renice -n 5 -p "$PID_SLEEP"

# Finalizar proceso con señal SIGTERM
kill "$PID_SLEEP"
ps -p "$PID_SLEEP" -o pid,ppid,ni,stat,comm || echo "Proceso $PID_SLEEP terminado correctamente"
Observación: nice asigna la prioridad inicial, renice la modifica en ejecución y kill envía SIGTERM para una detención ordenada.