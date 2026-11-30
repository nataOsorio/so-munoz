#!/usr/bin/env bash
set -euo pipefail

# Detener y borrar el contenedor si ya existe
sudo docker stop estado-c 2>/dev/null || true
sudo docker rm estado-c 2>/dev/null || true

# Levantar el contenedor con restricciones y autoreinicio
sudo docker run -d --name estado-c \
  --restart always \
  --user 65534:65534 \
  --read-only \
  --cap-drop=ALL \
  --memory=128m \
  -p 127.0.0.1:8081:8080 \
  -v /srv/estado/app.py:/app.py:ro \
  python:alpine python /app.py
