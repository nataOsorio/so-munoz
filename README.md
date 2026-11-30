# so-munoz — Mi servidor en producción

## Qué es
Este proyecto es la implementación de un servidor Ubuntu Server para la asignatura de Infraestructura de Sistemas Operativos. El servidor corre en VirtualBox y permite administrar usuarios, permisos, un servicio web de estado, almacenamiento LVM, respaldos automáticos, contenedores Docker y medidas de hardening. 

Se accede mediante SSH desde el equipo host usando el reenvío de puertos:
`ssh natalia@127.0.0.1 -p 2222`

## Reconstruir desde cero
Los scripts y configuraciones están diseñados para que cualquiera pueda reconstruir el servidor. 

### 1. Instalación y SSH con llaves
- **Qué se hizo:** Se configuró el acceso por SSH mediante el reenvío de puertos de VirtualBox (2222 → 22).
- **Script:** `scripts/01-ssh.sh`
- **Comprobación:** `ssh natalia@127.0.0.1 -p 2222` funciona correctamente.

### 2. Usuarios, grupos, `/srv/proyecto`, sudo y SSH sin contraseña
- **Qué se hizo:** Se crearon los grupos `desarrollo` y `auditoria`. El usuario `nat_dev` pertenece al grupo de desarrollo y tiene sudo restringido solo para reiniciar SSH. Se creó la carpeta `/srv/proyecto/codigo` con permisos SGID (2770) y ACLs para el grupo de auditoría.
- **Script:** `scripts/usuarios.sh`
- **Sudo:** `config/sudoers.d/nat_dev`
- **Comprobación:** `sudo -l -U nat_dev` muestra solo el permiso de `systemctl restart ssh`. `ls -l /srv/proyecto` muestra `drwxrws---+`.

### 3. Límite de procesos
- **Qué se hizo:** Se configuró un límite de 50 procesos para el grupo de desarrollo para prevenir ataques de denegación de servicio (fork bombs).
- **Script:** `scripts/04-limites.sh`
- **Configuración:** `/etc/security/limits.d/90-equipo.conf`

### 4. Servicio `estado`, UFW y actualizaciones automáticas
- **Qué se hizo:** Se creó un servicio web con Python que corre sin privilegios de root (usuario `nobody`), con reinicio automático y límites de memoria. Se habilitó el firewall UFW permitiendo solo SSH y se activaron las actualizaciones de seguridad automáticas.
- **Script:** `scripts/04-servicio.sh` y `scripts/03-firewall.sh`
- **Configuración:** `config/estado.service` y `config/20auto-upgrades`
- **Comprobación:** `systemctl is-enabled estado` (enabled), `sudo systemctl kill -s KILL estado` (revive automáticamente). `sudo ufw status` (active).

### 5. Discos, LVM, fstab, respaldo y restauración
- **Qué se hizo:** Se agregaron dos discos de 5GB, se creó un volumen LVM (`datos/respaldos`) montado con opciones restrictivas (`nodev,nosuid,noexec`). Se programó un respaldo diario automático a las 2:00 AM usando `rsync` y enlaces duros para ahorrar espacio.
- **Scripts:** `scripts/almacenamiento.sh`, `scripts/respaldo.sh`, `scripts/restaurar.sh`
- **Configuración:** `config/fstab-respaldos.txt`, `config/respaldo.service`, `config/respaldo.timer`
- **Comprobación:** `findmnt /srv/respaldos` (muestra las opciones). `systemctl list-timers respaldo.timer` (activo).

### 6. Docker y `scripts/contenedor.sh`
- **Qué se hizo:** Se instaló Docker y se desplegó el contenedor `estado-c` con la aplicación de estado. El contenedor corre sin privilegios (`--user 65534:65534`), es de solo lectura (`--read-only`), tiene límite de memoria (128MB) y está publicado solo en `127.0.0.1` para evitar accesos externos.
- **Script:** `scripts/06-docker.sh` y `scripts/contenedor.sh`
- **Comprobación:** `sudo docker exec estado-c id` (uid=65534). `sudo docker stats --no-stream estado-c` (límite 128MiB).

## Comprobar que funciona
| Comando | Resultado comprobado |
|---|---|
| `ssh natalia@127.0.0.1 -p 2222` | Acceso exitoso |
| `systemctl is-active estado` | `active` |
| `sudo systemctl kill -s KILL estado && sleep 4 && systemctl is-active estado` | `active` (revive) |
| `sudo -l -U nat_dev` | Solo `systemctl restart ssh` |
| `ls -l /srv/proyecto` | `drwxrws---+` |
| `findmnt -no OPTIONS /srv/respaldos` | `nodev,nosuid,noexec` |
| `systemctl list-timers respaldo.timer` | Próxima ejecución programada |
| `sudo docker exec estado-c id` | `uid=65534(nobody)` |
| `sudo docker stats --no-stream estado-c` | Límite de `128MiB` |
| `sudo ufw status` | `active` |

### Prueba de Restauración (Demostrada)
Se realizó la prueba de borrar el archivo `/srv/proyecto/codigo/app.py` y restaurarlo desde el respaldo. Los permisos se mantuvieron idénticos usando `getfacl` antes y después, y `rsync -aAX` para la restauración.

## SUID encontrados
Se ejecutó el comando de búsqueda de binarios SUID:
`sudo find / -xdev -perm -4000 -type f 2>/dev/null | grep -v -E '^/usr/bin|^/usr/lib'`

- **Archivos encontrados fuera de las rutas habituales:** Principalmente archivos dentro de `/var/lib/containerd/`, que pertenecen a las capas internas de los contenedores Docker (no afectan al sistema anfitrión y son esperados por el uso de Docker).
- **Binarios del sistema:** `/usr/bin/passwd`, `/usr/bin/sudo`, `/usr/bin/chsh`, etc., que son necesarios para el funcionamiento del sistema operativo.

## Hardening
Se realizó una auditoría con Lynis antes y después de aplicar las mejoras.
- **Índice de línea base:** 61
- **Índice final:** 64

Los informes se encuentran en `docs/lynis-linea-base.txt` y `docs/lynis-final.txt`.

### Cambio 1: DEB-0280 (libpam-tmpdir)
- **Qué se cambió:** Instalación del paquete `libpam-tmpdir`.
- **Por qué:** Para aislar los archivos temporales de cada usuario en su propio directorio, mitigando ataques de enlaces simbólicos.
- **Cómo se comprobó:** Lynis cerró la sugerencia y el sistema operó con normalidad.

### Cambio 2: PKGS-7394 (apt-show-versions)
- **Qué se cambió:** Instalación del paquete `apt-show-versions`.
- **Por qué:** Para tener un mejor control de las versiones de los paquetes instalados.
- **Cómo se comprobó:** El comando funciona y Lynis cerró la sugerencia.

### Cambio 3: SSH-7408 (Opciones de SSH)
- **Qué se cambió:** Se modificó `/etc/ssh/sshd_config.d/10-endurecimiento.conf` con `MaxAuthTries 3`, `X11Forwarding no`, `LogLevel VERBOSE` y `ClientAliveCountMax 2`.
- **Por qué:** Reducir los intentos de autenticación (fuerza bruta) y desactivar el reenvío gráfico X11.
- **Cómo se comprobó:** `sudo sshd -t` no arrojó errores y el servicio se reinició correctamente, manteniendo el acceso.
