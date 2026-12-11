#!/usr/bin/env bash
# =============================================================================
# 05 — VSFTPD : installation et utilisateurs virtuels
# Les comptes FTP sont "virtuels" : ils n'existent que pour le FTP, pas comme
# utilisateurs Linux. Ils agissent tous sous un compte technique : vsftpd.
# =============================================================================
set -euo pipefail

# --- 1. Installer ------------------------------------------------------------
sudo apt install -y vsftpd db-util        # serveur FTP + outil Berkeley DB
find / -name pam_userdb.so 2>/dev/null    # module PAM qui lira la base (1 ligne attendue)

# --- 2. Compte technique -----------------------------------------------------
# IMPORTANT : lui donner un dossier qui EXISTE (-d), sinon vsftpd renvoie
# "500 OOPS: cannot change directory: /home/vsftpd" (voir docs/06-depannage.md)
id vsftpd || sudo useradd --system -d /var/www/html --shell /usr/sbin/nologin vsftpd

# --- 3. Les 3 comptes --------------------------------------------------------
# Fichier texte : un nom, puis son mot de passe, sans ligne vide.
# Modèle (mots de passe NON fournis) : configs/vsftpd/virtual_users.txt.example
sudo mkdir -p /etc/vsftpd
sudo nano /etc/vsftpd/virtual_users.txt

# --- 4. Base de données protégée --------------------------------------------
sudo rm -f /etc/vsftpd/virtual_users.db
sudo db_load -T -t hash -f /etc/vsftpd/virtual_users.txt /etc/vsftpd/virtual_users.db
sudo chmod 600 /etc/vsftpd/virtual_users.txt /etc/vsftpd/virtual_users.db  # lisible par root seul
sudo ls -l /etc/vsftpd                   # les deux fichiers : -rw-------
