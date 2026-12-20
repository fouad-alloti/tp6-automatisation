#!/usr/bin/env bash
# Provisioning VM db : MariaDB (idempotent)
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

: "${DB_PASSWORD:?La variable DB_PASSWORD doit être exportée sur la machine hôte}"

if ! dpkg -s mariadb-server >/dev/null 2>&1; then
  echo "Installation de MariaDB"
  apt-get update -qq
  apt-get install -y -qq mariadb-server
else
  echo "MariaDB déjà installé."
fi

# Par défaut MariaDB n'écoute que sur 127.0.0.1 : on l'ouvre sur l'IP privée
CONF=/etc/mysql/mariadb.conf.d/50-server.cnf
if grep -Eq '^bind-address\s*=\s*127\.0\.0\.1' "$CONF"; then
  sed -i -E 's/^bind-address\s*=.*/bind-address = 192.168.56.11/' "$CONF"
  echo "bind-address modifié, redémarrage de MariaDB"
  systemctl restart mariadb
fi
systemctl enable --now mariadb

# Base et utilisateur (IF NOT EXISTS = relançable sans erreur)
mysql -u root <<SQL
CREATE DATABASE IF NOT EXISTS tpdb;
CREATE USER IF NOT EXISTS 'tpuser'@'192.168.56.%' IDENTIFIED BY '${DB_PASSWORD}';
ALTER USER 'tpuser'@'192.168.56.%' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON tpdb.* TO 'tpuser'@'192.168.56.%';
FLUSH PRIVILEGES;
SQL
echo "Base tpdb et utilisateur tpuser prêts."
