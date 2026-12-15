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