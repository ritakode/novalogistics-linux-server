# NovaLogistics — Serveur Linux (Apache HTTPS · SSH · VSFTPD/FTPS)

> Projet de groupe ASR (Administration Systèmes et Réseaux), 4 personnes, décembre 2026.
> Ce dépôt documente **ma partie : le serveur Linux** de l'infrastructure NovaLogistics.

![Debian](https://img.shields.io/badge/Debian_13-0D0D0D?style=for-the-badge&logo=debian&logoColor=white)
![Apache](https://img.shields.io/badge/Apache2-0D0D0D?style=for-the-badge&logo=apache&logoColor=white)
![OpenSSL](https://img.shields.io/badge/OpenSSL-0D0D0D?style=for-the-badge&logo=openssl&logoColor=white)
![SSH](https://img.shields.io/badge/OpenSSH-0D0D0D?style=for-the-badge&logo=openbsd&logoColor=white)
![FTPS](https://img.shields.io/badge/VSFTPD_%2B_FTPS-0D0D0D?style=for-the-badge&logo=filezilla&logoColor=FFA682)
![VMware](https://img.shields.io/badge/VMware-0D0D0D?style=for-the-badge&logo=vmware&logoColor=white)

---

## Le contexte

**NovaLogistics** est une PME lyonnaise de transport et de logistique (30 collaborateurs, 6 services). Elle n'avait ni gestion centralisée, ni partages organisés, ni site interne. En une journée, notre groupe a conçu et monté une maquette complète de son système d'information :

| Rôle | Périmètre |
|---|---|
| Réseau (×2) | Cisco : VLAN, trunk, routage inter-VLAN, sécurisation |
| Windows Server | AD DS (annuaire), 2 contrôleurs de domaine, DNS, DHCP, partages, GPO |
| **Linux (moi)** | **Serveur web et transfert de fichiers : Apache2, HTTPS, SSH, VSFTPD en FTPS** |

## Ce que fait le serveur

```
VLAN 50 — Serveurs (192.168.50.0/24)          passerelle : R1 .254

  DC-01  .50.1   AD DS · DNS
  DC-02  .50.2   AD DS · DNS
  SRV-WEB .50.10  Debian 13
    ├── https://www.novalogistics.local        site vitrine
    ├── https://intranet.novalogistics.local   intranet
    ├── SSH                                    root interdit
    └── FTPS                                   3 comptes cloisonnés
```

| Service | Détail |
|---|---|
| **Réseau** | IP fixe `192.168.50.10/24`, passerelle `.254`, DNS = les deux contrôleurs de domaine |
| **Apache2** | 2 hôtes virtuels distingués par leur nom (`ServerName`) |
| **HTTPS** | 1 certificat auto-signé par site, redirection permanente HTTP → HTTPS (301) |
| **SSH** | Administration à distance, connexion `root` refusée |
| **VSFTPD** | Utilisateurs **virtuels** (n'existent que pour le FTP), base Berkeley DB + PAM |
| **FTPS** | Chiffrement **obligatoire** (connexion et données), ports passifs 30000–30999 |

### Qui peut modifier quoi (FTP)

| Compte FTP | Enfermé dans | Peut modifier |
|---|---|---|
| `commercial` | `/var/www/html/vitrine` | uniquement la vitrine |
| `logistique` | `/var/www/html/intranet` | uniquement l'intranet |
| `informatique` | `/var/www/html` | les deux sites |

## Organisation du dépôt

```
.
├── README.md
├── docs/
│   ├── 01-reseau.md              IP fixe, DNS, nom de la machine
│   ├── 02-apache-https.md        Les 2 sites, certificats, redirection
│   ├── 03-ssh.md                 Administration à distance sécurisée
│   ├── 04-vsftpd-ftps.md         Utilisateurs virtuels, cloisonnement, chiffrement
│   ├── 05-tests.md               Tests réussis ET tests refusés
│   └── 06-depannage.md           Les erreurs rencontrées et leur cause
├── scripts/                      Une étape = un script commenté
├── configs/                      Les fichiers de configuration finaux
└── sites/                        Les pages HTML des deux sites
```

## Le parcours en 6 étapes

| # | Étape | Script |
|---|---|---|
| 1 | Nom de la machine et réseau fixe | [`01-hostname-reseau.sh`](scripts/01-hostname-reseau.sh) |
| 2 | Pages des deux sites | [`02-pages-web.sh`](scripts/02-pages-web.sh) |
| 3 | Certificats et hôtes virtuels HTTPS | [`03-apache-https.sh`](scripts/03-apache-https.sh) |
| 4 | SSH sécurisé | [`04-ssh.sh`](scripts/04-ssh.sh) |
| 5 | VSFTPD : installation et comptes virtuels | [`05-vsftpd-comptes.sh`](scripts/05-vsftpd-comptes.sh) |
| 6 | VSFTPD : droits, cloisonnement, FTPS | [`06-vsftpd-ftps.sh`](scripts/06-vsftpd-ftps.sh) |
| ✓ | Vérifications automatiques | [`07-tests.sh`](scripts/07-tests.sh) |

## Les résultats

- ✅ Les deux sites répondent en HTTPS, chacun avec sa propre page
- ✅ `http://` renvoie un code **301** vers `https://`
- ✅ Connexion SSH depuis Windows, `root` refusé
- ✅ Le FTP **refuse** toute connexion non chiffrée
- ✅ `commercial` envoie un fichier dans la vitrine, **refus (553)** ailleurs
- ✅ `logistique` ne voit pas les fichiers de la vitrine
- ✅ `informatique` voit et administre les deux sites

Le détail, avec les commandes et les réponses attendues : [`docs/05-tests.md`](docs/05-tests.md).

## Ce que j'en retiens

- **Un nom suffit à séparer deux sites** sur une même IP : Apache choisit l'hôte virtuel grâce au `ServerName`.
- **Les utilisateurs virtuels** évitent de créer de vrais comptes Linux pour de simples dépôts de fichiers.
- **Lire la vraie erreur** : une connexion FTPS coupée cachait un `500 OOPS`, visible seulement en désactivant le chiffrement le temps d'un test local (voir [`06-depannage.md`](docs/06-depannage.md)).
- **Les fichiers générés** : `/etc/resolv.conf` est réécrit par `resolvconf`, les DNS se règlent donc dans `/etc/network/interfaces`.

## Pistes d'amélioration

- Certificats signés par une **autorité de certification interne** (AD CS) plutôt qu'auto-signés
- SSH par **clé** uniquement, avec `AllowUsers` limité aux administrateurs
- Pare-feu **UFW** limitant SSH et FTPS au VLAN Informatique
- Un **mot de passe différent et robuste** par compte FTP, avec rotation
- Sauvegarde planifiée (`cron`) des sites et des configurations

---

<sub>Projet réalisé dans le cadre de ma formation Administratrice Systèmes et Réseaux (titre RNCP niveau 6). Environnement de maquette : les mots de passe n'apparaissent nulle part dans ce dépôt.</sub>
