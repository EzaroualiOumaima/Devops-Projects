#!/usr/bin/env bash
set -e

echo "[WEB] apt update + install nginx git"
sudo apt-get update -y
sudo apt-get install -y nginx git

WEB_ROOT="/var/www/html"

# Si le dossier sync est vide, on déploie un petit site de démo
if [ -z "$(ls -A "$WEB_ROOT" 2>/dev/null || true)" ]; then
  echo "[WEB] Dossier /var/www/html vide -> déploiement site de démo"
  sudo rm -rf /tmp/site-demo || true
#   git clone --depth=1 https://github.com/mdn/beginner-html-site-styled /tmp/site-demo
  sudo cp -a /tmp/site-demo/* "$WEB_ROOT"/
fi

sudo chown -R www-data:www-data "$WEB_ROOT"

echo "[WEB] Nginx on"
sudo systemctl enable nginx
sudo systemctl restart nginx

echo "[WEB] OK -> http://localhost:8080"
