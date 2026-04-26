# Tiendas Innovar Hogar — Sitio Web

Sitio web profesional con pipeline de auto-deploy: **PC → GitHub → VPS**.

## Estructura del proyecto

```
/
├── index.html              # Página principal
├── styles.css              # Estilos
├── deploy.sh               # Script de deploy manual en el VPS
├── README.md               # Este archivo
└── .github/
    └── workflows/
        └── deploy.yml      # GitHub Actions — auto-deploy en cada push
```

---

## PASOS DE CONFIGURACIÓN (una sola vez)

### PASO 1 — Crear repositorio en GitHub

1. Ve a [github.com/new](https://github.com/new)
2. Nombre: `tiendas-innovar-hogar` (o el que prefieras)
3. Visibilidad: **Public** o **Private** (ambas funcionan)
4. No agregues README ni .gitignore (ya los tenemos)
5. Clic en **Create repository**

### PASO 2 — Subir el proyecto desde tu PC

Abre una terminal en esta carpeta (`C:\Users\kortm\OneDrive\Documents\EyA\CLAUDE`) y ejecuta:

```bash
git init
git add .
git commit -m "feat: sitio web inicial Tiendas Innovar Hogar"
git branch -M main
git remote add origin https://github.com/tiendasinnovarhogar-png/tiendas-innovar-hogar.git
git push -u origin main
```

> Reemplaza `TU_USUARIO` con tu nombre de usuario de GitHub.

### PASO 3 — Configurar la llave SSH para el VPS

En tu PC, genera una llave SSH dedicada para el deploy:

```bash
ssh-keygen -t ed25519 -C "github-actions-deploy" -f ~/.ssh/deploy_key -N ""
```

Esto crea dos archivos:
- `~/.ssh/deploy_key` → **llave privada** (va a GitHub Secrets)
- `~/.ssh/deploy_key.pub` → **llave pública** (va al VPS)

### PASO 4 — Agregar la llave pública al VPS

Conectate al VPS y agrega la llave pública:

```bash
# Desde tu PC:
ssh ubuntu@57.128.197.97

# Ya dentro del VPS:
mkdir -p ~/.ssh
echo "PEGA_AQUI_EL_CONTENIDO_DE_deploy_key.pub" >> ~/.ssh/authorized_keys
chmod 700 ~/.ssh
chmod 600 ~/.ssh/authorized_keys
```

Para ver el contenido de la llave pública en tu PC:
```bash
cat ~/.ssh/deploy_key.pub
```

### PASO 5 — Agregar los Secrets en GitHub

En tu repositorio de GitHub: **Settings → Secrets and variables → Actions → New repository secret**

Agrega estos 3 secrets:

| Nombre       | Valor                              |
|--------------|------------------------------------|
| `VPS_HOST`   | `57.128.197.97`                    |
| `VPS_USER`   | `ubuntu`                           |
| `VPS_SSH_KEY`| Contenido completo de `deploy_key` (llave privada, empieza con `-----BEGIN...`) |

### PASO 6 — Configurar Nginx en el VPS

Conectate al VPS y configura Nginx:

```bash
ssh ubuntu@57.128.197.97

# Instalar Nginx si no está instalado
sudo apt update && sudo apt install -y nginx git

# Crear directorio de deploy
sudo mkdir -p /var/www/CODE-PC-VPS
sudo chown ubuntu:ubuntu /var/www/CODE-PC-VPS

# Configurar sitio en Nginx
sudo nano /etc/nginx/sites-available/innovar-hogar
```

Contenido del archivo de configuración Nginx:

```nginx
server {
    listen 80;
    server_name 57.128.197.97;

    root /var/www/CODE-PC-VPS;
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }
}
```

```bash
# Activar el sitio
sudo ln -s /etc/nginx/sites-available/innovar-hogar /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx
```

### PASO 7 — Verificar el pipeline

Haz cualquier cambio en `index.html`, guarda, y ejecuta:

```bash
git add .
git commit -m "test: verificar auto-deploy"
git push
```

Ve a **GitHub → Actions** y verás el workflow ejecutándose. En 30 segundos el cambio estará en `http://57.128.197.97`.

---

## Flujo de trabajo diario

Una vez configurado, el ciclo es simplemente:

```bash
# Editar archivos con Claude o manualmente, luego:
git add .
git commit -m "descripción del cambio"
git push
# GitHub Actions despliega automáticamente al VPS ✅
```

---

## Solución de problemas

**El deploy falla con error de autenticación SSH**
→ Verifica que `VPS_SSH_KEY` contiene la llave privada completa (incluyendo las líneas `-----BEGIN` y `-----END`).

**Nginx devuelve 403 Forbidden**
→ Ejecuta en el VPS: `sudo chown -R www-data:www-data /var/www/CODE-PC-VPS`

**El sitio no se actualiza**
→ Verifica que el workflow en GitHub Actions terminó sin errores. Revisa los logs en la pestaña Actions.
