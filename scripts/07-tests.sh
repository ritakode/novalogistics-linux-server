#!/usr/bin/env bash
# =============================================================================
# 07 — Vérifications sur le serveur
# Les mots de passe FTP sont demandés à chaque test (rien n'est écrit en clair).
# Sans l'option -v, curl n'affiche pas le mot de passe : captures publiables.
# =============================================================================

echo "== Services =="
systemctl is-active ssh apache2 vsftpd          # 3 x "active"

echo "== Les 2 sites en HTTPS (DNS simulé avec --resolve) =="
for NOM in www intranet; do
  curl -ks --resolve $NOM.novalogistics.local:443:127.0.0.1 \
       https://$NOM.novalogistics.local | grep '<h1'
done

echo "== Redirection HTTP -> HTTPS (301 attendu) =="
curl -sI --resolve www.novalogistics.local:80:127.0.0.1 \
     http://www.novalogistics.local | head -n 1

echo "== FTP non chiffré : REFUS attendu =="
curl -m 20 -u commercial -l ftp://127.0.0.1/ || echo "-> refusé, OK"

echo "== commercial envoie dans la vitrine : RÉUSSITE attendue =="
echo "test" > ~/test.txt
curl -k --ssl-reqd -m 20 -u commercial -T ~/test.txt ftp://127.0.0.1/upload/

echo "== commercial envoie hors de son dossier : REFUS 553 attendu =="
curl -k --ssl-reqd -m 20 -u commercial -T ~/test.txt ftp://127.0.0.1/ || echo "-> refusé, OK"

echo "== logistique ne doit PAS voir test.txt (elle est dans l'intranet) =="
curl -k --ssl-reqd -m 20 -u logistique -l ftp://127.0.0.1/upload/

echo "== informatique voit les deux sites =="
curl -k --ssl-reqd -m 20 -u informatique -l ftp://127.0.0.1/
