#!/usr/bin/env bash
# =============================================================================
# 01 — Nom de la machine et réseau fixe
# Serveur : SRV-WEB (Debian 13) — VLAN 50 Serveurs
# À lancer depuis la CONSOLE VMware (une coupure SSH est possible pendant le
# changement d'adresse).
# =============================================================================
set -euo pipefail

# --- 1. Nom de la machine ----------------------------------------------------
sudo hostnamectl set-hostname SRV-WEB          # nom réseau de la machine
sudo sed -i 's/^127\.0\.1\.1.*/127.0.1.1\tSRV-WEB/' /etc/hosts   # nom local cohérent

# --- 2. Adresse IP fixe et serveurs DNS --------------------------------------
# /etc/resolv.conf est GÉNÉRÉ par resolvconf : on règle donc les DNS ici,
# dans /etc/network/interfaces, sinon ils seraient écrasés au redémarrage.
sudo cp /etc/network/interfaces /etc/network/interfaces.bak   # sauvegarde
sudo cp ../configs/network/interfaces /etc/network/interfaces  # IP .50.10, passerelle .254, DNS = DC-01 / DC-02

# --- 3. Appliquer -------------------------------------------------------------
echo "Redémarrage pour appliquer le réseau..."
sudo reboot

# Après redémarrage, vérifier :
#   hostname               -> SRV-WEB
#   ip a                   -> 192.168.50.10/24 sur ens33
#   ip route               -> default via 192.168.50.254
#   cat /etc/resolv.conf   -> nameserver 192.168.50.1 / 192.168.50.2
