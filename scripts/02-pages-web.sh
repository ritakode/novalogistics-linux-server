#!/usr/bin/env bash
# =============================================================================
# 02 — Pages des deux sites
# Chaque site a son propre dossier. Le sous-dossier "upload" est celui que
# les comptes FTP pourront modifier (étape 06).
# =============================================================================
set -euo pipefail

for SITE in vitrine intranet; do
  sudo mkdir -p /var/www/html/$SITE/upload                      # dossier du site
  sudo cp ../sites/$SITE/index.html /var/www/html/$SITE/upload/ # page d'accueil
done

# Vérification : le grand titre de chaque page doit mentionner NovaLogistics
grep -h '<h1' /var/www/html/vitrine/upload/index.html /var/www/html/intranet/upload/index.html
