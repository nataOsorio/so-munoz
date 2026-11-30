#!/usr/bin/env bash
sudo tee /etc/security/limits.d/90-equipo.conf > /dev/null <<'INNER'
@desarrollo hard nproc 50
@desarrollo soft nproc 50
INNER
