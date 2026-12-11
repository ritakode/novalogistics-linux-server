# 02 — Apache2 : deux sites en HTTPS

## Le besoin
| Site | Nom | Contenu |
|---|---|---|
| Vitrine | `www.novalogistics.local` | entreprise, transport, prestations, qualité, contact |
| Intranet | `intranet.novalogistics.local` | procédures de livraison, infos internes, sécurité, actualités |

Accessibles **en interne uniquement**, et **chiffrés**.

## Les dossiers
```
/var/www/html/
├── vitrine/upload/index.html
└── intranet/upload/index.html
```
Le sous-dossier `upload` est la racine du site ; c'est aussi lui que le FTP pourra modifier.

## Les certificats
Un certificat **auto-signé** par site :

```bash
sudo openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
  -keyout /etc/ssl/private/nova-vitrine.key \
  -out    /etc/ssl/certs/nova-vitrine.crt \
  -subj "/CN=www.novalogistics.local" \
  -addext "subjectAltName=DNS:www.novalogistics.local"
```

| Option | Rôle |
|---|---|
| `req -x509` | certificat signé par nous-mêmes |
| `-nodes` | clé sans mot de passe : Apache démarre sans intervention |
| `rsa:2048` | taille de la clé |
| `-days 365` | validité d'un an |
| `subjectAltName` | le nom exact protégé, exigé par les navigateurs récents |

Le navigateur affiche un avertissement : normal, aucune autorité reconnue n'a signé le certificat.

## Les hôtes virtuels
[`configs/apache/nova-vitrine.conf`](../configs/apache/nova-vitrine.conf)

```apache
<VirtualHost *:80>
    ServerName www.novalogistics.local
    Redirect permanent / https://www.novalogistics.local/
</VirtualHost>

<VirtualHost *:443>
    ServerName www.novalogistics.local
    DocumentRoot /var/www/html/vitrine/upload
    SSLEngine on
    SSLCertificateFile    /etc/ssl/certs/nova-vitrine.crt
    SSLCertificateKeyFile /etc/ssl/private/nova-vitrine.key
</VirtualHost>
```

- **Port 80** : ne sert aucune page, il **redirige** (code 301) vers HTTPS
- **Port 443** : le site chiffré
- `ServerName` : c'est lui qui permet d'avoir deux sites sur une seule IP

## Activation
```bash
sudo a2enmod ssl
sudo a2dissite vitrine vitrine-ssl intranet intranet-ssl support support-ssl   # anciens sites NovaTech
sudo a2ensite nova-vitrine nova-intranet
sudo apache2ctl configtest     # Syntax OK
sudo systemctl restart apache2
```

Le message `AH00558: Could not reliably determine the server's fully qualified domain name` est un avertissement sans gravité.
