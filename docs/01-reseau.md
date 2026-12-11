# 01 — Réseau, nom et DNS

## Objectif
Placer le serveur Linux dans le **VLAN 50 Serveurs** défini par le binôme réseau, avec une adresse fixe pour que les postes le retrouvent toujours.

| Élément | Valeur |
|---|---|
| Nom | `SRV-WEB` |
| Système | Debian 13 (VM VMware, clone de mon serveur du TP NovaTech) |
| Adresse | `192.168.50.10/24` |
| Passerelle | `192.168.50.254` (routeur R1) |
| DNS | `192.168.50.1` (DC-01), `192.168.50.2` (DC-02) |
| Domaine | `novalogistics.local` |

## Pourquoi un clone ?
Le serveur du TP NovaTech avait déjà Apache, HTTPS et SSH. J'en ai fait un **clone complet** VMware pour garder l'original intact, puis j'ai tout adapté à NovaLogistics (nom, IP, sites, certificats).

## Configuration
Fichier : [`configs/network/interfaces`](../configs/network/interfaces)

```text
auto ens33
iface ens33 inet static
    address 192.168.50.10/24
    gateway 192.168.50.254
    dns-nameservers 192.168.50.1 192.168.50.2
    dns-search novalogistics.local
```

- `static` : adresse fixe, pas de DHCP
- `dns-nameservers` : DC-01 interrogé en premier, DC-02 en secours
- `dns-search` : permet d'écrire `intranet` au lieu du nom complet

> ⚠️ Sur cette machine, `/etc/resolv.conf` est **généré par `resolvconf`**. Le modifier à la main ne sert à rien : il est réécrit au redémarrage. Les DNS se règlent dans `interfaces`.

## Côté Windows (fait par la personne AD DS)
Deux enregistrements **A** dans la zone `novalogistics.local`, sur DC-01 :

| Nom | Nom complet | Adresse |
|---|---|---|
| `www` | `www.novalogistics.local` | `192.168.50.10` |
| `intranet` | `intranet.novalogistics.local` | `192.168.50.10` |

Les deux noms pointent vers **la même IP** : c'est Apache qui choisit le site selon le nom demandé.

## Vérification
```bash
hostname          # SRV-WEB
ip a              # 192.168.50.10/24 sur ens33
ip route          # default via 192.168.50.254
cat /etc/resolv.conf
getent hosts www.novalogistics.local   # 192.168.50.10 une fois le DNS prêt
```
