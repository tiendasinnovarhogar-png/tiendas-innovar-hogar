#!/bin/bash
# deploy.sh — Script de actualización en el VPS
# Se ejecuta automáticamente desde GitHub Actions después de cada push.
# También puede ejecutarse manualmente: bash deploy.sh

set -e

DEPLOY_DIR="/var/www/CODE-PC-VPS"
REPO_URL="https://github.com/tiendasinnovarhogar-png/tiendas-innovar-hogar.git"
BRANCH="main"

echo "========================================"
echo " Tiendas Innovar Hogar — Deploy Script"
echo " $(date '+%Y-%m-%d %H:%M:%S')"
echo "========================================"

# Si el directorio ya existe, hacer pull; si no, clonar
if [ -d "$DEPLOY_DIR/.git" ]; then
  echo "[1/3] Actualizando repositorio..."
  cd "$DEPLOY_DIR"
  git fetch origin
  git reset --hard origin/$BRANCH
else
  echo "[1/3] Clonando repositorio por primera vez..."
  git clone -b $BRANCH "$REPO_URL" "$DEPLOY_DIR"
  cd "$DEPLOY_DIR"
fi

echo "[2/3] Ajustando permisos..."
chown -R www-data:www-data "$DEPLOY_DIR" 2>/dev/null || true
find "$DEPLOY_DIR" -type f -name "*.html" -exec chmod 644 {} \;
find "$DEPLOY_DIR" -type f -name "*.css"  -exec chmod 644 {} \;
find "$DEPLOY_DIR" -type f -name "*.js"   -exec chmod 644 {} \;

echo "[3/3] Recargando Nginx..."
systemctl reload nginx 2>/dev/null || true

echo ""
echo "✅ Deploy completado exitosamente."
echo "   Sitio disponible en: http://57.128.197.97"
echo "========================================"
