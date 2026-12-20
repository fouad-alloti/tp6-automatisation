#!/usr/bin/env bash
# Provisioning VM web : Nginx (idempotent)
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

PKGS="nginx netcat-openbsd"
MISSING=""
for p in $PKGS; do
  dpkg -s "$p" >/dev/null 2>&1 || MISSING="$MISSING $p"
done

if [ -n "$MISSING" ]; then
  echo "Installation de :$MISSING"
  apt-get update -qq
  apt-get install -y -qq $MISSING
else
  echo "Paquets déjà installés, rien à faire."
fi

systemctl enable --now nginx
