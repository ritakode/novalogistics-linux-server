# 05 — Tests

Un bon test montre **ce qui marche** et **ce qui est refusé**. Script complet : [`scripts/07-tests.sh`](../scripts/07-tests.sh).

## Sur le serveur

| # | Test | Commande | Attendu | Résultat |
|---|---|---|---|---|
| 1 | Services actifs | `systemctl is-active ssh apache2 vsftpd` | 3 × `active` | ✅ |
| 2 | Syntaxe Apache | `apache2ctl configtest` | `Syntax OK` | ✅ |
| 3 | Vitrine en HTTPS | `curl -ks --resolve www...:443:127.0.0.1 https://www...` | titre `NovaLogistics` | ✅ |
| 4 | Intranet en HTTPS | idem avec `intranet` | titre `Intranet NovaLogistics` | ✅ |
| 5 | Redirection | `curl -sI http://www...` | `301 Moved Permanently` | ✅ |
| 6 | FTP **non chiffré** | `curl -u commercial ftp://127.0.0.1/` | **refusé** | ✅ |
| 7 | `commercial` liste son dossier | `curl -k --ssl-reqd -u commercial -l ftp://127.0.0.1/` | `upload` seulement | ✅ |
| 8 | `commercial` envoie dans la vitrine | `-T test.txt .../upload/` | 100 % envoyé | ✅ |
| 9 | `commercial` envoie hors de son dossier | `-T test.txt .../` | **refus `553`** | ✅ |
| 10 | `logistique` | `-l .../upload/` | `index.html` **sans** `test.txt` | ✅ |
| 11 | `informatique` | `-l .../` | `vitrine` et `intranet` | ✅ |

`--resolve` simule le DNS pour tester avant que les enregistrements des contrôleurs de domaine soient prêts.

## Depuis les postes clients (PC-01 / PC-02)

```powershell
ipconfig /all                              # DNS = 192.168.50.1 et .2
nslookup www.novalogistics.local           # 192.168.50.10
nslookup intranet.novalogistics.local      # 192.168.50.10
ssh adminweb@192.168.50.10
```
Puis dans le navigateur : `https://www.novalogistics.local` et `https://intranet.novalogistics.local` (avertissement de certificat auto-signé à accepter), et FileZilla en FTPS avec chaque compte.

Ces tests dépendent du réseau et du DNS montés par le reste du groupe.

## Lire les tests correctement
- Sans `-v`, `curl` n'affiche pas le mot de passe : ces captures sont publiables.
- Avec `-v`, le mot de passe apparaît **en clair** à l'écran : à garder pour le dépannage, jamais dans une présentation.
