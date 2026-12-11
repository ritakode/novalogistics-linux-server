#!/usr/bin/env bash
# =============================================================================
# 04 — SSH sécurisé
# Administration à distance depuis Windows (PowerShell ou PuTTY).
# =============================================================================
set -euo pipefail

sudo apt install -y openssh-server

# Fichier dédié dans sshd_config.d : la configuration d'origine reste intacte
sudo cp ../configs/ssh/10-novalogistics.conf /etc/ssh/sshd_config.d/

sudo sshd -t                     # vérifie la syntaxe (aucune sortie = OK)
sudo systemctl restart ssh
systemctl is-active ssh          # doit répondre "active"

# Test depuis un poste Windows :
#   ssh adminweb@192.168.50.10   -> connexion acceptée
#   ssh root@192.168.50.10       -> "Permission denied"
