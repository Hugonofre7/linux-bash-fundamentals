# Semana 4 — Redes, Servicios y Shell Scripts (Caps. 9, 10 y 11)

Entorno de pruebas: VM Ubuntu `Desarrollo01` (`192.XXX.XX.4`), conectada por SSH desde macOS.

## Capítulo 9 (Parte 1): Interfaces, Rutas y DNS

* **Interfaces (`ip -br a`):**
  * `lo`: bucle local (`127.X.X.X/8`, `::1/128`), estado `UNKNOWN`.
  * `enp0s1`: interfaz principal activa (`UP`) con IP `192.XXX.XX.X/24` y direcciones IPv6.
  * `docker0`: puente de Docker inactivo (`DOWN`) en `172.XX.X.X/16`.
* **Tabla de rutas (`ip route` y `ip route get`):**
  * Ruta por defecto hacia `192.XXX.XX.X` vía `enp0s1` (`proto dhcp`, `src 192.XX.XX.X`, `metric 100`).
  * Subred `192.XXX.XX.X/24` alcanzada directamente (`scope link`) por `enp0s1`.
  * `ip route get 192.XXX.X.1` confirma salida directa por `enp0s1` desde `192.XXX.XX.X` (`uid 1000`).
* **Resolución DNS (`dig` y `resolvectl`):**
  * `dig +short google.com` resuelve correctamente (`192.XXX.XX.XXX`).
  * Servidor DNS actual (`Current DNS Server`): `192.XXX.XX.X` (con respaldo `fe**::****:****:****:****`).

## Capítulo 9 (Parte 2) y Capítulo 10: Sockets (`ss`) y Servicios de Red (`systemd`)

- **Puertos y sockets (`ss -tulpn` / `sudo ss -tulpn`):**
  - Sin `sudo` se listan puertos TCP (`LISTEN`) y UDP (`UNCONN`), pero la columna `Process` permanece vacía en sockets de servicios del sistema.
  - Con `sudo ss -tulpn` se identifican procesos y PIDs: `sshd` (PID `1338`) y `systemd` (PID `1`) en TCP `:22` (`0.0.0.0` y `[::]`), `systemd-resolve` en `:XX` (`127.X.X.XX%lo` y `127.X.X.XX`), `avahi-daemon` en UDP `:XXXX` y puertos altos, `chronyd` en `127.X.X.X:XXX` / `[::1]:XXX`, y `NetworkManager` en UDP `:XXX`.
- **Servicios gestionados por `systemd`:**
  - `systemctl is-active ssh systemd-resolved chronyd` confirma las tres unidades en estado `active`.
  - `systemctl status ssh` muestra `enabled`, `active (running)`, `Main PID: 1338` y `TriggeredBy: ssh.socket`.

## Capítulo 10: Servicios de Red con `systemd` y `journalctl`

- **Servicios y sockets activos:** `systemctl list-units --type=service --state=running` y `systemctl list-sockets --state=listening` muestran demonios en ejecución (`ssh.service`, `chrony.service`, `systemd-resolved.service`, `NetworkManager.service`, `docker.service`) y sockets en escucha.
- **Bitácora por unidad:** `journalctl -u ssh.service -n 15 --no-pager` expone arranques, puertos de escucha, transiciones entre arranques (`-- Boot --`) y aperturas de sesión.
- **Gestión y verificación:** `systemctl status chrony.service`, `sudo systemctl reload-or-restart chrony.service` y `systemctl is-active chrony.service` confirman el estado `active` del servicio de tiempo.

### Ejemplos de uso de `bash/net_check.sh`

```bash
./bash/net_check.sh
./bash/net_check.sh example.com chrony.service
./bash/net_check.sh ejemplo-invalido.test servicio-inexistente.service

## Capítulo 11 (Parte 2): Script de Mantenimiento (Disco, Logs y Resumen)

- **Script creado:** `bash/maintenance.sh`
- **Validación en `Desarrollo01`:**
  - Uso de disco en `/` (`df -h /`): `11%` (`20G` / `195G`), dentro del umbral por defecto (`80%`) y de prueba (`50%`).
  - Servicios verificados con `systemctl is-active --quiet`: `ssh.service`, `chrony.service` y `systemd-resolved.service` activos.
  - Revisión de errores recientes con `journalctl -p err -n <N> --no-pager` y registro continuo en `maintenance.log` mediante `tee -a`.
  - Resumen con contadores de advertencias/errores y códigos de salida diferenciados (`0` saludable, `2` crítico).

### Ejemplos de uso de `bash/maintenance.sh`

./bash/maintenance.sh
./bash/maintenance.sh 50 5
tail -n 20 ~/scripts/maintenance.log