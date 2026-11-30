# so-munoz - Mi servidor en producción

## Qué es
Servidor Ubuntu configurado con roles de usuario separados, servicio web `estado`, firewall (ufw) y actualizaciones automáticas, volumen LVM para respaldos automáticos y un contenedor Docker aislado. Se accede vía `ssh natalia@127.0.0.1 -p 2222`.

## Reconstruir desde cero
1. **Instalación y SSH:** Configuración inicial de llaves y alias (`Host srv`).
2. **Usuarios y permisos:** Ejecutar `scripts/usuarios.sh` (crea grupos `desarrollo` y `auditoria`, usuarios `nat_dev` y `auditor`, carpeta `/srv/proyecto/codigo` con SGID 2770, ACLs y sudo restrictivo para `nat_dev`).
3. **Límite de procesos:** Configurado directamente en el servicio `estado` (`TasksMax=10`).
4. **Servicio estado:** Copiar `config/estado.service` a `/etc/systemd/system/` y activarlo. Configurar `ufw` con `sudo ufw allow ssh && sudo ufw enable`. Instalar `unattended-upgrades`.
5. **Almacenamiento:** Agregar dos discos de 5GB en la VM. Crear el volumen LVM y montarlo usando `config/fstab-respaldos.txt`. Copiar `scripts/respaldo.sh` a `/usr/local/sbin/` (con permisos 750). Copiar `config/respaldo.service` y `config/respaldo.timer` a `/etc/systemd/system/` y activar el timer.
6. **Docker:** Ejecutar `scripts/contenedor.sh` para levantar el contenedor `estado-c`.

## Comprobar que funciona
- `sudo -l -U nat_dev` (Debe mostrar solo el permiso para reiniciar ssh)
- `ls -l /srv/proyecto` (Debe mostrar `drwxrws---+`)
- `systemctl is-enabled estado` (Debe decir `enabled`)
- `findmnt -no OPTIONS /srv/respaldos` (Debe mostrar `nodev,nosuid,noexec`)
- `systemctl list-timers respaldo.timer --no-pager`
- `sudo docker exec estado-c id` (Debe mostrar `uid=65534(nobody)`)
- `curl -s http://127.0.0.1:8081/ | head -3`

## SUID encontrados
Se ejecutó el comando `sudo find / -xdev -perm -4000 -type f 2>/dev/null | grep -v -E '^/usr/bin|^/usr/lib'` y no se encontraron binarios SUID sospechosos fuera de las rutas estándar del sistema.
## Hardening
Índice de Lynis: línea base 61 → final 64.

### Cambio 1: DEB-0280 (libpam-tmpdir)
- **Qué se cambió:** Instalación del paquete `libpam-tmpdir`.
- **Por qué:** Para aislar los archivos temporales de cada usuario en su propio directorio y evitar ataques de enlaces simbólicos en `/tmp`.
- **Cómo se comprobó:** Lynis ya no marcó la sugerencia y el sistema operó con normalidad.

### Cambio 2: PKGS-7394 (apt-show-versions)
- **Qué se cambió:** Instalación del paquete `apt-show-versions`.
- **Por qué:** Para tener un mejor control de las versiones de los paquetes instalados y detectar actualizaciones pendientes de forma más clara.
- **Cómo se comprobó:** El comando `apt-show-versions` funciona y Lynis cerró la sugerencia.

### Cambio 3: SSH-7408 (Opciones de SSH)
- **Qué se cambió:** Creación del archivo `/etc/ssh/sshd_config.d/10-endurecimiento.conf` con `MaxAuthTries 3`, `X11Forwarding no`, `LogLevel VERBOSE` y `ClientAliveCountMax 2`.
- **Por qué:** Limitar los intentos de autenticación a 3 reduce ataques de fuerza bruta. Desactivar el reenvío X11 elimina un vector de ataque gráfico.
- **Cómo se comprobó:** `sudo sshd -t` no arrojó errores, el servicio se reinició sin problemas y logré conectarme de nuevo por SSH.
