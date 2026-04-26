#!/bin/bash
# vps-setup.sh — Configuración inicial del VPS (ejecutar UNA sola vez)
set -e

DEPLOY_DIR="/var/www/CODE-PC-VPS"
REPO_URL="https://github.com/tiendasinnovarhogar-png/tiendas-innovar-hogar.git"
DEPLOY_PUBKEY="ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIyT5t8P4CZsvLTQFEjvFbZTjDDapwj7fA9fBkXYQGi7 github-actions-deploy"

echo "========================================"
echo " Tiendas Innovar Hogar — VPS Setup"
echo " $(date '+%Y-%m-%d %H:%M:%S')"
echo "========================================"

echo "[1/6] Actualizando paquetes..."
sudo apt-get update -qq

echo "[2/6] Instalando nginx y git..."
sudo apt-get install -y nginx git

echo "[3/6] Creando directorio de deploy..."
sudo mkdir -p "$DEPLOY_DIR"
sudo chown ubuntu:ubuntu "$DEPLOY_DIR"

echo "[4/6] Clonando repositorio..."
if [ -d "$DEPLOY_DIR/.git" ]; then
  cd "$DEPLOY_DIR" && git pull
else
  git clone "$REPO_URL" "$DEPLOY_DIR"
fi
sudo chown -R www-data:www-data "$DEPLOY_DIR"

echo "[5/6] Configurando Nginx..."
sudo tee /etc/nginx/sites-available/innovar-hogar > /dev/null <<'NGINX'
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    server_name _;

    root /var/www/CODE-PC-VPS;
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }

    # Cache estáticos
    location ~* \.(css|js|png|jpg|jpeg|gif|ico|svg)$ {
        expires 7d;
        add_header Cache-Control "public, immutable";
    }
}
NGINX

sudo rm -f /etc/nginx/sites-enabled/default
sudo ln -sf /etc/nginx/sites-available/innovar-hogar /etc/nginx/sites-enabled/
sudo nginx -t && sudo systemctl reload nginx && sudo systemctl enable nginx

echo "[6/6] Agregando llave SSH de deploy..."
mkdir -p ~/.ssh
chmod 700 ~/.ssh
echo "$DEPLOY_PUBKEY" >> ~/.ssh/authorized_keys
sort -u ~/.ssh/authorized_keys -o ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys

echo ""
echo "✅ VPS configurado exitosamente."
echo "   Sitio disponible en: http://57.128.197.97"
echo "========================================"
