#!/usr/bin/env bash
# =============================================================================
# 03 — Certificats et hôtes virtuels HTTPS
# Deux sites sur la même IP : Apache les distingue grâce à leur nom (ServerName).
# =============================================================================
set -euo pipefail

sudo apt install -y apache2 openssl
sudo a2enmod ssl                          # module de chiffrement HTTPS

# --- 1. Un certificat auto-signé par site ------------------------------------
#  req -x509      : certificat auto-signé (signé par nous-mêmes)
#  -nodes         : clé sans mot de passe, pour qu'Apache démarre seul
#  rsa:2048       : clé de 2048 bits ; -days 365 : valable un an
#  subjectAltName : le nom exact du site protégé (exigé par les navigateurs)
for SITE in vitrine intranet; do
  NOM=intranet.novalogistics.local
  [ "$SITE" = vitrine ] && NOM=www.novalogistics.local
  sudo openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
    -keyout /etc/ssl/private/nova-$SITE.key \
    -out    /etc/ssl/certs/nova-$SITE.crt \
    -subj "/CN=$NOM" -addext "subjectAltName=DNS:$NOM"
done

# --- 2. Hôtes virtuels -------------------------------------------------------
# Port 80 : redirection permanente (301) vers HTTPS
# Port 443 : site chiffré
sudo cp ../configs/apache/nova-vitrine.conf  /etc/apache2/sites-available/
sudo cp ../configs/apache/nova-intranet.conf /etc/apache2/sites-available/

# --- 3. Activer -------------------------------------------------------------
sudo a2dissite 000-default || true        # site par défaut d'Apache
sudo a2ensite nova-vitrine nova-intranet
sudo apache2ctl configtest                # doit afficher "Syntax OK"
sudo systemctl restart apache2
systemctl is-active apache2               # doit répondre "active"
