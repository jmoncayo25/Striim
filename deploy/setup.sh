#!/bin/bash
# Ejecutar una sola vez en un Droplet Ubuntu 22.04 recién creado.
# Uso: bash setup.sh [URL_DEL_REPO]
set -euo pipefail

REPO_URL="${1:-}"
INSTALL_DIR="/opt/striim"

# ── Docker ────────────────────────────────────────────────────────────────────
echo ">>> Instalando Docker..."
curl -fsSL https://get.docker.com | sh
apt-get install -y docker-compose-plugin

# ── Clonar repositorio ────────────────────────────────────────────────────────
if [[ -z "$REPO_URL" ]]; then
  echo "ADVERTENCIA: no se proporcionó URL del repo."
  echo "  Ejecutá manualmente: git clone <URL> $INSTALL_DIR"
else
  echo ">>> Clonando $REPO_URL en $INSTALL_DIR..."
  git clone "$REPO_URL" "$INSTALL_DIR"
fi

# ── Directorios necesarios ────────────────────────────────────────────────────
mkdir -p "$INSTALL_DIR/striim/lib"

# ── Systemd ───────────────────────────────────────────────────────────────────
if [[ -f "$INSTALL_DIR/deploy/striim.service" ]]; then
  echo ">>> Registrando servicio systemd..."
  cp "$INSTALL_DIR/deploy/striim.service" /etc/systemd/system/striim.service
  systemctl daemon-reload
  systemctl enable striim
  echo "    Servicio habilitado (no iniciado aún)."
fi

# ── Instrucciones finales ─────────────────────────────────────────────────────
cat <<EOF

════════════════════════════════════════════════════════
  Setup completo. Pasos siguientes:
════════════════════════════════════════════════════════

  1. Copiar el driver Oracle desde tu máquina local:
       scp striim/lib/ojdbc8.jar root@$(hostname -I | awk '{print $1}'):$INSTALL_DIR/striim/lib/

  2. Crear el archivo de credenciales en el Droplet:
       nano $INSTALL_DIR/.env

     Contenido requerido:
       ORACLE_PASSWORD=...
       MONGO_INITDB_ROOT_USERNAME=...
       MONGO_INITDB_ROOT_PASSWORD=...
       STRIIM_FIRST_NAME=...
       STRIIM_LAST_NAME=...
       STRIIM_COMPANY_NAME=...
       STRIIM_COMPANY_EMAIL=...

  3. Autenticarse en Docker Hub (necesario para striim/evalversion):
       docker login

  4. Levantar el stack:
       cd $INSTALL_DIR && docker compose up -d

  5. Monitorear el arranque (Oracle tarda ~5 min la primera vez):
       docker compose logs -f

  Striim UI disponible en: http://$(hostname -I | awk '{print $1}'):9080
════════════════════════════════════════════════════════
EOF
