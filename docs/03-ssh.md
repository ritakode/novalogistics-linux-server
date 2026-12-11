# 03 — SSH sécurisé

## Rôle
Administrer le serveur depuis un poste Windows, sans passer par la console VMware (et pouvoir copier-coller les commandes).

## Configuration
[`configs/ssh/10-novalogistics.conf`](../configs/ssh/10-novalogistics.conf)

```text
PermitRootLogin no
```

- Le compte `root` ne peut **jamais** se connecter à distance.
- On se connecte avec un compte nominatif (`adminweb`), puis on utilise `sudo` pour les tâches d'administration : chaque action est rattachée à une personne.
- Le réglage est placé dans `sshd_config.d/` : le fichier d'origine reste intact.

## Vérification
```bash
sudo sshd -t                 # syntaxe : aucune sortie = OK
systemctl is-active ssh      # active
```

Depuis Windows (PowerShell) :
```powershell
ssh adminweb@192.168.50.10   # connexion acceptée
ssh root@192.168.50.10       # Permission denied
```

## Pour aller plus loin
- `AllowUsers adminweb` : seuls les comptes listés peuvent se connecter
- Authentification **par clé** et `PasswordAuthentication no`
- Pare-feu : SSH accessible seulement depuis le VLAN Informatique (`192.168.40.0/24`)
