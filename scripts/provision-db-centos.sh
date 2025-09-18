#!/usr/bin/env bash
set -e

MYSQL_ROOT_PWD="${1:-RootPwd!2025}"
MYSQL_DB_NAME="${2:-demo_db}"
MYSQL_APP_USER="${3:-appuser}"
MYSQL_APP_PWD="${4:-AppPwd!2025}"

echo "[DB] dnf update + outils"
sudo dnf -y update
sudo dnf -y install wget curl

echo "[DB] Installer MySQL 8 (repo officiel)"
sudo rpm -Uvh https://repo.mysql.com/mysql80-community-release-el9-1.noarch.rpm || true
sudo dnf -y install mysql-community-server

echo "[DB] Démarrer MySQL"
sudo systemctl enable mysqld
sudo systemctl start mysqld

# Récupère mot de passe temporaire (premier démarrage)
TMP_PWD=$(sudo grep 'temporary password' /var/log/mysqld.log | awk '{print $NF}' || true)

# Autoriser connexions externes (bind 0.0.0.0)
echo "[DB] bind-address=0.0.0.0"
sudo tee /etc/my.cnf.d/bind-address.cnf >/dev/null <<EOF
[mysqld]
bind-address=0.0.0.0
EOF
sudo systemctl restart mysqld

# Si password temporaire existe, on le remplace par notre root pwd et on simplifie la politique
if [ -n "$TMP_PWD" ]; then
  echo "[DB] Set root password + retirer validate_password"
  mysql --connect-expired-password -uroot -p"$TMP_PWD" <<SQL
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PWD}';
UNINSTALL PLUGIN validate_password;
SQL
fi

# Créer DB + user + table + data
echo "[DB] Créer DB, user, table, data"
mysql -uroot -p"${MYSQL_ROOT_PWD}" <<SQL
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DB_NAME}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS '${MYSQL_APP_USER}'@'%' IDENTIFIED BY '${MYSQL_APP_PWD}';
GRANT ALL PRIVILEGES ON \`${MYSQL_DB_NAME}\`.* TO '${MYSQL_APP_USER}'@'%';
FLUSH PRIVILEGES;

USE \`${MYSQL_DB_NAME}\`;
CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(100) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT IGNORE INTO users (nom, email) VALUES
('Alice Martin', 'alice@example.com'),
('Youssef Haddad', 'youssef@example.com'),
('Sara B.', 'sara.b@example.com'),
('Amine L.', 'amine.l@example.com'),
('Nora E.', 'nora@example.com'),
('Hicham R.', 'hicham.r@example.com'),
('Fatima Z.', 'fatima.z@example.com'),
('Omar K.', 'omar.k@example.com'),
('Salma T.', 'salma.t@example.com'),
('Reda M.', 'reda.m@example.com');
SQL

echo "[DB] Redémarrer MySQL"
sudo systemctl restart mysqld

echo "[DB] OK -> mysql -h 127.0.0.1 -P 3307 -u ${MYSQL_APP_USER} -p${MYSQL_APP_PWD} ${MYSQL_DB_NAME}"
