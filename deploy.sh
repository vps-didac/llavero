#!/usr/bin/env bash
#
# Despliegue de ESTE proyecto en el VPS. Lo ejecuta el despachador
# (/home/ubuntu/bin/deploy.sh) después de traer el código nuevo. También a mano:
#
#   ./deploy.sh                    registro cerrado (lo normal)
#   VW_REGISTRO=true ./deploy.sh   abre el registro para crear tu cuenta

set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

export VW_PORT="${VW_PORT:-8222}"
export VW_DATOS="${VW_DATOS:-/home/ubuntu/apps/datos/vaultwarden}"

if ! grep -qE '^DOMAIN=https://.' secrets.env 2>/dev/null; then
  echo "ERROR: falta DOMAIN=https://... en secrets.env (ver secrets.env.example)." >&2
  exit 1
fi

# Si no existe, Docker la crearía como root y el contenedor no podría escribir.
mkdir -p "$VW_DATOS"
chmod 700 "$VW_DATOS"

echo "==> docker compose up -d"
if ! docker compose up -d --remove-orphans --wait --wait-timeout 90; then
  docker compose logs --tail 25
  echo "ERROR: Vaultwarden no ha arrancado bien." >&2
  exit 1
fi
docker compose ps

echo "OK: Vaultwarden responde en http://127.0.0.1:$VW_PORT"
if [ "${VW_REGISTRO:-false}" = "true" ]; then
  echo "AVISO: registro ABIERTO. Crea tu cuenta y ejecuta ./deploy.sh para cerrarlo."
fi
