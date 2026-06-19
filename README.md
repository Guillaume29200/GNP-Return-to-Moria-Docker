# ⛏️ The Lord of the Rings: Return to Moria Dedicated Server - GNP Standard

## 📌 Description

Image Docker dédiée au serveur **The Lord of the Rings: Return to Moria**, standardisée pour l’écosystème **GameNodePanel (GNP)**.

Le serveur dédié officiel est distribué via SteamCMD avec l’AppID `3349480`. Le dépôt officiel est **Windows uniquement**, donc cette image utilise **Wine + Xvfb** pour l’exécuter dans un conteneur Linux.

---

## 🚀 Features

- Installation / mise à jour via SteamCMD
- AppID serveur dédié : `3349480`
- Forçage du dépôt Windows SteamCMD
- Exécution via Wine + Xvfb
- Génération automatique de `MoriaServerConfig.ini`
- Génération automatique de `MoriaServerPermissions.txt`
- Génération automatique de `MoriaServerRules.txt`
- Variables GNP unifiées (`GNP_*`)
- Volumes persistants pour SteamCMD, fichiers serveur, config, saves, backups et Wine
- Logs filtrés pour éviter le spam Wine
- Compatible avec l’approche Docker de GameNodePanel

---

## ⚠️ Points importants Return to Moria

Le serveur dédié doit être lancé une première fois pour générer ses fichiers, mais cette image écrit directement les fichiers principaux côté GNP avant lancement.

Le jeu affiche un **code d’invitation** dans la console lorsque le serveur est prêt. Les joueurs peuvent aussi rejoindre via IP/port depuis les options avancées du jeu.

Limite importante : le jeu accepte **8 joueurs connectés simultanément**. Il n’y a pas de variable max players à exposer côté GNP.

Port officiel par défaut :

```txt
7777/udp -> port principal du serveur
7777/tcp -> exposé aussi par sécurité, certains panneaux/hébergeurs l’ouvrent avec l’UDP
```

---

## 📁 Structure GNP

```txt
/opt/steam             -> SteamCMD
/opt/games/server      -> Fichiers serveur Return to Moria
/opt/games/config      -> MoriaServerConfig.ini, permissions, rules, logs
/opt/games/saves       -> Dossier réservé GNP pour exports/backups
/opt/games/backups     -> Backups éventuels côté GNP
/opt/wine              -> Wineprefix persistant
```

Les sauvegardes natives du jeu restent dans le dossier serveur, notamment :

```txt
/opt/games/server/Moria/Saved/SaveGamesDedicated
```

Comme `/opt/games/server` est persistant, les mondes restent conservés.

---

## ⚙️ Variables d’environnement GNP

```env
GNP_STEAM_APP_ID=3349480
GNP_WORLD_NAME=GNP Moria World
GNP_SERVER_PASSWORD=
GNP_OPTIONAL_WORLD_FILENAME=
GNP_WORLD_TYPE=campaign
GNP_WORLD_SEED=random
GNP_DIFFICULTY=normal
GNP_LISTEN_PORT=7777
GNP_ADVERTISE_ADDRESS=auto
GNP_ADVERTISE_PORT=-1
GNP_CONSOLE_ENABLED=true
GNP_SERVER_FPS=60
GNP_LOADED_AREA_LIMIT=12
GNP_SERVER_RULES=Bienvenue sur le serveur Return to Moria de GameNodePanel.
```

Valeurs utiles :

```txt
GNP_WORLD_TYPE       : campaign, sandbox
GNP_DIFFICULTY       : story, solo, normal, hard, custom
GNP_WORLD_SEED       : random ou nombre entier
GNP_SERVER_FPS       : 60 recommandé, 30 si CPU faible
GNP_LOADED_AREA_LIMIT: 4 à 32, défaut 12
```

`GNP_ADVERTISE_PORT=-1` signifie que le serveur annonce le même port que `GNP_LISTEN_PORT`. À modifier uniquement si le port public Docker/NAT est différent du port interne.

---

## 🧪 Build local

```bash
docker build -t slymer29/gnp-return-to-moria:latest .
```

## ▶️ Lancement avec Docker Compose

```bash
docker compose up -d
```

```bash
docker logs -f gnp-return-to-moria
```

## 📤 Push Docker Hub

```bash
docker login
docker build -t slymer29/gnp-return-to-moria:latest .
docker push slymer29/gnp-return-to-moria:latest
```

Tag versionné :

```bash
docker tag slymer29/gnp-return-to-moria:latest slymer29/gnp-return-to-moria:0.1.0-alpha
docker push slymer29/gnp-return-to-moria:0.1.0-alpha
```

---

## 🧩 Exemple d’intégration GNP

```env
game_runtime_type=docker
docker_image=slymer29/gnp-return-to-moria:latest
default_port=7777
query_port=
max_players=8
```

---

## ✅ Résumé technique

```txt
Jeu        : The Lord of the Rings: Return to Moria
Serveur    : Dedicated Server officiel Steam
AppID      : 3349480
OS serveur : Windows uniquement côté dépôt officiel
Runtime    : Wine + Xvfb
Port       : 7777/udp, 7777/tcp
Binaire    : MoriaServer.exe
Config     : /opt/games/config/MoriaServerConfig.ini
Rules      : /opt/games/config/MoriaServerRules.txt
Permissions: /opt/games/config/MoriaServerPermissions.txt
```

---

## ⚠️ Notes de test GNP

À valider avant passage en stable :

```txt
[ ] Build Docker OK
[ ] SteamCMD télécharge bien l'AppID 3349480
[ ] Wine lance MoriaServer.exe
[ ] MoriaServerConfig.ini bien pris en compte
[ ] Code invitation visible dans les logs
[ ] Connexion directe IP/port OK
[ ] Sauvegarde persistante OK
[ ] Redémarrage OK
[ ] Stop propre depuis Docker/GNP
```
