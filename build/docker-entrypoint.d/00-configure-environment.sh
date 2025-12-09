#!/bin/sh

set -e

echo "=== Verifying NGINX directories and files ==="

# --- 1. Directory: /etc/nginx/conf.d ---
if [ ! -d "/etc/nginx/conf.d" ]; then
    echo "[MISSING] /etc/nginx/conf.d → deploying"
    cp -af /opt/nginx/conf.d /etc/nginx
else
    echo "[OK] /etc/nginx/conf.d exists"
fi

# --- 1. Directory: /etc/nginx/conf.d ---
if [ ! -d "/var/log/nginx" ]; then
    echo "[MISSING] /var/log/nginx → creating"
    mkdir -p /var/log/nginx
else
    echo "[OK] /var/log/nginx exists"
fi

# --- 2. fastcgi.conf ---
if [ ! -f "/etc/nginx/fastcgi.conf" ]; then
    echo "[MISSING] /etc/nginx/fastcgi.conf → deploying"
    cp -af /opt/nginx/fastcgi.conf /etc/nginx
else
    echo "[OK] /etc/nginx/fastcgi.conf exists"
fi

# --- 3. fastcgi_params ---
if [ ! -f "/etc/nginx/fastcgi_params" ]; then
    echo "[MISSING] /etc/nginx/fastcgi_params → deploying"
    cp -af /opt/nginx/fastcgi_params /etc/nginx
else
    echo "[OK] /etc/nginx/fastcgi_params exists"
fi

# --- 4. mime.types ---
if [ ! -f "/etc/nginx/mime.types" ]; then
    echo "[MISSING] /etc/nginx/mime.types → deploying"
    cp -af /opt/nginx/mime.types /etc/nginx
else
    echo "[OK] /etc/nginx/mime.types exists"
fi

# --- 5. modules symlink ---
if [ ! -L "/etc/nginx/modules" ]; then
    echo "[MISSING] /etc/nginx/modules symlink → recreating"
    ln -sfn /usr/lib/nginx/modules /etc/nginx/modules
else
    echo "[OK] /etc/nginx/modules symlink exists"
fi

# --- 6. nginx.conf ---
if [ ! -f "/etc/nginx/nginx.conf" ]; then
    echo "[MISSING] /etc/nginx/nginx.conf → deploying"
    cp -af /opt/nginx/nginx.conf /etc/nginx
else
    echo "[OK] /etc/nginx/nginx.conf exists"
fi

# --- 7. scgi_params ---
if [ ! -f "/etc/nginx/scgi_params" ]; then
    echo "[MISSING] /etc/nginx/scgi_params → deploying"
    cp -af /opt/nginx/scgi_params /etc/nginx
else
    echo "[OK] /etc/nginx/scgi_params exists"
fi

# --- 8. uwsgi_params ---
if [ ! -f "/etc/nginx/uwsgi_params" ]; then
    echo "[MISSING] /etc/nginx/uwsgi_params → deploying"
    cp -af /opt/nginx/uwsgi_params /etc/nginx
else
    echo "[OK] /etc/nginx/uwsgi_params exists"
fi

echo "=== All NGINX paths verified ==="
