#!/usr/bin/env bash
set -euo pipefail

# 1. Crear grupos
groupadd desarrollo || true
groupadd auditoria || true

# 2. Crear usuarios
useradd -m -s /bin/bash -G desarrollo nat_dev || true
useradd -m -s /bin/bash -G auditoria auditor || true

# 3. Crear carpeta y aplicar SGID
mkdir -p /srv/proyecto/codigo
chown root:desarrollo /srv/proyecto/codigo
chmod 2770 /srv/proyecto/codigo

# 4. Aplicar ACLs
setfacl -m g:auditoria:rx /srv/proyecto/codigo
setfacl -d -m g:auditoria:rx /srv/proyecto/codigo

# 5. Configurar sudo mínimo para nat_dev
echo "nat_dev ALL=(ALL) /bin/systemctl restart ssh" > /etc/sudoers.d/nat_dev
chmod 440 /etc/sudoers.d/nat_dev

echo "Configuración de usuarios completada."
