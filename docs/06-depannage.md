# 06 — Dépannage : ce qui a bloqué et pourquoi

## 1. FTPS : la connexion se coupe juste après le mot de passe

**Symptôme.** Avec FTPS activé, `curl` accepte le mot de passe puis la connexion est réinitialisée, sans message clair.

**Démarche.**
1. Vérifier les bases : `Verr Maj`, mot de passe, service `active` → tout est bon.
2. Hypothèse : le serveur envoie une erreur **non chiffrée** que le client ne peut pas lire.
3. Désactiver FTPS **le temps d'un test local uniquement** :
   ```bash
   sudo sed -i 's/^ssl_enable=YES/ssl_enable=NO/' /etc/vsftpd.conf
   sudo systemctl restart vsftpd
   curl -v -m 20 -u commercial -l ftp://127.0.0.1/
   ```
4. La vraie erreur apparaît :
   ```
   500 OOPS: cannot change directory: /home/vsftpd
   ```

**Cause.** Le compte technique `vsftpd` avait été créé **sans dossier** : Linux lui avait attribué `/home/vsftpd`, qui n'existe pas. vsftpd échouait avant même d'appliquer le dossier de chaque compte.

**Correction.**
```bash
sudo usermod -d /var/www/html vsftpd
getent passwd vsftpd          # la ligne contient /var/www/html
sudo sed -i 's/^ssl_enable=NO/ssl_enable=YES/' /etc/vsftpd.conf   # chiffrement réactivé
sudo systemctl restart vsftpd
```

**Leçon.** Quand un protocole chiffré cache l'erreur, la reproduire en clair, en local, puis rétablir le chiffrement.

## 2. vsftpd ne redémarre plus : `Could not connect`

**Cause.** Une faute de frappe : `local_route=` au lieu de `local_root=`. vsftpd refuse de démarrer avec une option inconnue.

**Correction.** `sudo sed -i 's/^local_route=/local_root=/' /etc/vsftpd.conf`, puis redémarrage.

**Leçon.** Après chaque modification : `systemctl is-active vsftpd`. Pour inspecter un fichier : `cat -A` montre les espaces et caractères invisibles.

## 3. Les DNS reviennent à `8.8.8.8` après redémarrage

**Cause.** `/etc/resolv.conf` est **généré automatiquement** par `resolvconf` (son en-tête l'indique). Les modifications manuelles sont écrasées.

**Correction.** Régler les DNS dans `/etc/network/interfaces` avec `dns-nameservers` et `dns-search`.

## 4. Travailler sur la bonne VM

**Risque.** Après un clone, deux VM presque identiques (`SRV-WEB-DEB`, `SRV-WEB-NT`) avec **la même IP**.

**Bonnes pratiques.** Renommer clairement le clone dans VMware, n'allumer qu'une des deux à la fois, vérifier `hostname` et `ip a` avant de modifier quoi que ce soit.

## 5. Avertissement `AH00558` d'Apache
Sans gravité : Apache ne trouve pas de nom global pour la machine. Les sites fonctionnent ; on peut le faire disparaître avec `ServerName SRV-WEB` dans `/etc/apache2/conf-available/servername.conf`.
