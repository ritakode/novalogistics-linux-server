#!/usr/bin/env bash
# =============================================================================
# 06 — VSFTPD : droits, cloisonnement par service et FTPS
# =============================================================================
set -euo pipefail

# --- 1. Droits ---------------------------------------------------------------
# Seuls les dossiers "upload" deviennent modifiables par le FTP.
sudo chown -R vsftpd:vsftpd /var/www/html/vitrine/upload /var/www/html/intranet/upload

# --- 2. Un dossier par compte (chroot) ---------------------------------------
sudo mkdir -p /etc/vsftpd/users
sudo cp ../configs/vsftpd/users/* /etc/vsftpd/users/
#   commercial   -> local_root=/var/www/html/vitrine
#   logistique   -> local_root=/var/www/html/intranet
#   informatique -> local_root=/var/www/html

# --- 3. Authentification PAM sur la base virtuelle --------------------------
sudo cp ../configs/vsftpd/vsftpd-virtual.pam /etc/pam.d/vsftpd-virtual

# --- 4. Certificat FTPS ------------------------------------------------------
sudo openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
  -keyout /etc/ssl/private/vsftpd.key -out /etc/ssl/certs/vsftpd.crt \
  -subj "/CN=srv-web.novalogistics.local"

# --- 5. Configuration --------------------------------------------------------
sudo cp /etc/vsftpd.conf /etc/vsftpd.conf.bak
sudo cp ../configs/vsftpd/vsftpd.conf /etc/vsftpd.conf
sudo systemctl restart vsftpd
systemctl is-active vsftpd                # doit répondre "active"
