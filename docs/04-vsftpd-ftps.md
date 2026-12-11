# 04 — VSFTPD : comptes virtuels, cloisonnement et FTPS

## Le besoin
Chaque service met à jour **son** site, et seulement le sien.

| Compte | Dossier racine | Peut modifier |
|---|---|---|
| `commercial` | `/var/www/html/vitrine` | la vitrine |
| `logistique` | `/var/www/html/intranet` | l'intranet |
| `informatique` | `/var/www/html` | les deux |

## Le principe
```
 FileZilla ──FTPS──▶ vsftpd ──PAM──▶ base virtual_users.db  (qui est qui ?)
                        │
                        ├── agit sous le compte technique "vsftpd"
                        └── enferme chaque compte dans son local_root (chroot)
```

- **Utilisateurs virtuels** : ils n'existent que dans une petite base Berkeley DB, pas dans `/etc/passwd`. Pas de vrais comptes Linux à créer pour de simples dépôts de fichiers.
- **PAM** (*Pluggable Authentication Modules*) : le module `pam_userdb.so` vérifie le mot de passe dans cette base.
- **Compte technique `vsftpd`** : tous les comptes virtuels agissent sous lui. Il est propriétaire des dossiers `upload`.
- **chroot** : chaque compte est enfermé dans son dossier et ne peut pas remonter.

## Étapes
1. **Installer** `vsftpd` et `db-util`
2. **Compte technique** `vsftpd`, sans shell, **avec un dossier existant** (`-d /var/www/html`)
3. **Base des comptes** : fichier texte (nom / mot de passe) → `db_load` → `chmod 600`
4. **Droits** : `chown -R vsftpd:vsftpd` sur les dossiers `upload`
5. **Un fichier par compte** dans `/etc/vsftpd/users/` : `local_root=...`
6. **PAM** : `/etc/pam.d/vsftpd-virtual`
7. **Certificat** dédié au FTP
8. **Configuration** : [`configs/vsftpd/vsftpd.conf`](../configs/vsftpd/vsftpd.conf)

## Les réglages clés
| Option | Effet |
|---|---|
| `anonymous_enable=NO` | aucun accès anonyme |
| `guest_enable=YES` + `guest_username=vsftpd` | les comptes virtuels agissent sous `vsftpd` |
| `virtual_use_local_privs=YES` | ils peuvent écrire là où `vsftpd` le peut |
| `user_config_dir` | applique le `local_root` propre à chaque compte |
| `chroot_local_user=YES` | enfermement dans le dossier |
| `local_umask=022` | les fichiers envoyés restent lisibles par Apache |
| `ssl_enable=YES` | active FTPS |
| `force_local_logins_ssl` / `force_local_data_ssl` | chiffrement **obligatoire** des identifiants et des fichiers |
| `require_ssl_reuse=NO` | évite une déconnexion fréquente avec FileZilla |
| `pasv_min_port` / `pasv_max_port` | plage de ports passifs, à ouvrir dans un pare-feu |

> vsftpd n'accepte pas les commentaires en fin de ligne : chaque commentaire est sur sa propre ligne.

## Sécurité des mots de passe
- La base et le fichier texte sont en `600` : lisibles par `root` uniquement.
- Aucun mot de passe n'est publié dans ce dépôt ([modèle](../configs/vsftpd/virtual_users.txt.example)).
- Pendant la maquette, les trois comptes avaient le même mot de passe : en production, il en faut **un différent et robuste par compte**, sinon le cloisonnement ne protège plus rien.

## Côté client (FileZilla)
- Protocole : **FTP**, chiffrement : **Connexion FTP explicite sur TLS**
- Hôte : `192.168.50.10`, port `21`
- Accepter le certificat auto-signé à la première connexion
