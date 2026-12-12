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

## Capítulo 7 (Parte 2A): Usuarios y Cuentas (`useradd`, `passwd`, `/etc/passwd`, `su`)

# Auditar identidad, grupos y entrada en /etc/passwd
id
grep "^honofre7:" /etc/passwd

# Crear usuario de práctica con directorio home y shell bash
sudo useradd -m -s /bin/bash sre_lab

# Asignar contraseña y verificar registro y directorio home
sudo passwd sre_lab
grep "^sre_lab:" /etc/passwd && ls -ld /home/sre_lab

# Probar sesión interactiva y volver a la sesión principal
su - sre_lab
exit

Observación: useradd -m crea el directorio /home/sre_lab con propiedad sre_lab:sre_lab, passwd actualiza las credenciales y su - inicia un login shell en ese entorno.


### 2. Hacer el Commit y Subir a `main`

<>
  <Step subtitle="Repositorio Git" title="Ir al repositorio y revisar cambios">
    Ejecuta en tu terminal:
    `cd ~/Projects/linux-bash-fundamentals && git status`
    *Verification:* Ves `linux/week3-systemd-processes/README.md` marcado como modificado.
  </Step>
  <Step subtitle="Git" title="Preparar, confirmar y subir el commit">
    Ejecuta en tu terminal:
    `git add linux/week3-systemd-processes/README.md && git commit -m "docs(week3): add user management notes with useradd and passwd" && git push origin main`
    *Verification:* Git muestra el commit creado y `origin/main` actualizado sin errores.
  </Step>
  <Step subtitle="Verificación" title="Confirmar árbol de trabajo limpio">
    Ejecuta en tu terminal:
    `git status`
    *Verification:* Aparece `Your branch is up to date with 'origin/main'` y no hay cambios pendientes.
  </Step>

## Capítulo 7 (Parte 2B): Tareas Programadas con `crontab`

# Editar o listar tareas programadas del usuario actual
crontab -e
crontab -l

# Ejemplo de ejecución cada minuto (minuto hora día_mes mes día_semana)
# * * * * * date -Iseconds >> /tmp/sre_lab_cron.log

# Eliminar la tabla de cron del usuario actual
crontab -r

Observación: cron evalúa los cinco campos de tiempo según la hora y zona horaria del sistema (America/Mexico_City), por lo que conviene usar rutas absolutas y limpiar reglas de prueba al terminar.

## Anexo Práctico: Acceso Remoto por SSH y Resolución de Problemas (`openssh-server`, `apt`, `ss`)

### 1. Diagnóstico Inicial (`Connection refused`)
Al intentar conectar desde macOS (`ssh -p 2222 honofre7@192.***.**.*`), la VM rechazó la conexión porque el servidor SSH no estaba instalado ni escuchando.

```bash
# Verificar estado del servicio y puertos abiertos en la VM
systemctl status ssh --no-pager -l
ss -tlnp | grep -E '22|2222'

# Confirmar si openssh-server está instalado (solo estaba openssh-client)
dpkg -l | grep -E 'openssh-server|ssh'

### 2. Resolución de Bloqueo en apt update e Instalación de openssh-server
sudo apt update falló inicialmente por falta de clave pública (NO_PUBKEY) en el repositorio externo google-cloud-sdk.list, deteniendo la instalación.

Bash
# Deshabilitar temporalmente el repositorio externo sin firma válida
sudo mv /etc/apt/sources.list.d/google-cloud-sdk.list /etc/apt/sources.list.d/google-cloud-sdk.list.disabled

# Actualizar índices, instalar servidor SSH y habilitarlo en el arranque
sudo apt update
sudo apt install -y openssh-server
sudo systemctl enable --now ssh

# Confirmar que el servicio está activo y escuchando en el puerto 22
systemctl is-active ssh
ss -tlnp | grep -E '22|2222'

### 3. Conexión SSH desde macOS
Bash
# Conectar por el puerto estándar 22
ssh honofre7@192.***.**.*
Observación: Conectarse por SSH desde la terminal nativa de macOS evita depender del portapapeles compartido de la ventana gráfica de la máquina virtual.

## Anexo Práctico: Validación del Capítulo 8 (Usuarios, Grupos, Permisos y `crontab`)

* **Identidad y grupos (`id`, `groups`, `/etc/passwd`):** Verificación de membresía en `sudo`, `adm` y `docker`.
* **Acceso por grupo a logs:** `/var/log/syslog` (`-rw-r----- syslog adm`) permite lectura directa al usuario por pertenecer al grupo `adm` sin requerir `sudo`.
* **Sintaxis de `crontab`:** Uso de los 5 campos de tiempo (`minuto hora día_mes mes día_semana`) y rutas absolutas (por ejemplo, `0 6 * * 1-5 /home/honofre7/scripts/sys_check.sh`).