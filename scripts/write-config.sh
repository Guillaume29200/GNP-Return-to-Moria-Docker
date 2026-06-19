#!/bin/bash
set -e
SERVER_DIR="/opt/games/server"
CONFIG_DIR="/opt/games/config"
CFG_FILE="${CONFIG_DIR}/MoriaServerConfig.ini"
PERMISSIONS_FILE="${CONFIG_DIR}/MoriaServerPermissions.txt"
RULES_FILE="${CONFIG_DIR}/MoriaServerRules.txt"
mkdir -p "$CONFIG_DIR" /opt/games/saves "$SERVER_DIR/Moria/Saved/SaveGamesDedicated"

python3 - <<'PYINI'
import os
from pathlib import Path

def env(name, default=""):
    return os.getenv(name, default)

def q(value: str) -> str:
    value = str(value).replace('"', "'")
    return f'"{value}"'

world_name = env("GNP_WORLD_NAME", "GNP Moria World")
optional_filename = env("GNP_OPTIONAL_WORLD_FILENAME", "")
password = env("GNP_SERVER_PASSWORD", "")
world_type = env("GNP_WORLD_TYPE", "campaign").lower()
seed = env("GNP_WORLD_SEED", "random")
difficulty = env("GNP_DIFFICULTY", "normal").lower()

cfg = f"""[Main]
; If a password is specified, players will need to enter a password to join the server.
; Case-sensitive. Recommended max length: 20 characters.
OptionalPassword={password}

[World]
; Name of the saved world to load. If it doesn't exist, create it with the properties defined in [World.Create].
Name={q(world_name)}
; Optional .sav filename, useful when multiple worlds have the same display name.
OptionalFileName={optional_filename}

[World.Create]
; Type: campaign or sandbox. Used only for newly created worlds.
Type={world_type}
; Seed: random or integer. Used only for newly created worlds.
Seed={seed}
; Difficulty: story, solo, normal, hard, custom. Used only for newly created worlds.
Difficulty.Preset={difficulty}
Difficulty.Custom.CombatDifficulty={env('GNP_DIFFICULTY_COMBAT', 'default')}
Difficulty.Custom.EnemyAggression={env('GNP_DIFFICULTY_ENEMY_AGGRESSION', 'high')}
Difficulty.Custom.SurvivalDifficulty={env('GNP_DIFFICULTY_SURVIVAL', 'default')}
Difficulty.Custom.MiningDrops={env('GNP_DIFFICULTY_MINING_DROPS', 'default')}
Difficulty.Custom.WorldDrops={env('GNP_DIFFICULTY_WORLD_DROPS', 'default')}
Difficulty.Custom.HordeFrequency={env('GNP_DIFFICULTY_HORDE_FREQUENCY', 'default')}
Difficulty.Custom.SiegeFrequency={env('GNP_DIFFICULTY_SIEGE_FREQUENCY', 'default')}
Difficulty.Custom.PatrolFrequency={env('GNP_DIFFICULTY_PATROL_FREQUENCY', 'default')}

[Host]
; Leave empty to bind all adapters.
ListenAddress={env('GNP_LISTEN_ADDRESS', '')}
; Default engine port is 7777.
ListenPort={env('GNP_LISTEN_PORT', '7777')}
; auto, local, or a specific public IP/domain.
AdvertiseAddress={env('GNP_ADVERTISE_ADDRESS', 'auto')}
; -1 uses ListenPort. Use another value only if Docker/NAT exposes a different public port.
AdvertisePort={env('GNP_ADVERTISE_PORT', '-1')}
InitialConnectionRetryTime={env('GNP_INITIAL_CONNECTION_RETRY_TIME', '60')}
AfterDisconnectionRetryTime={env('GNP_AFTER_DISCONNECTION_RETRY_TIME', '600')}

[Console]
Enabled={env('GNP_CONSOLE_ENABLED', 'true').lower()}

[Performance]
ServerFPS={env('GNP_SERVER_FPS', '60')}
LoadedAreaLimit={env('GNP_LOADED_AREA_LIMIT', '12')}
"""
Path("/opt/games/config/MoriaServerConfig.ini").write_text(cfg, encoding="utf-8")
PYINI

if [ ! -f "$PERMISSIONS_FILE" ]; then
    cat > "$PERMISSIONS_FILE" <<'EOP'
# MoriaServerPermissions.txt
# Le serveur ajoutera automatiquement les joueurs connus.
# À modifier serveur arrêté si besoin.
EOP
fi

if [ -n "${GNP_SERVER_RULES:-}" ]; then
    printf '%s\n' "${GNP_SERVER_RULES}" | head -c 1024 > "$RULES_FILE"
elif [ ! -f "$RULES_FILE" ]; then
    echo "Bienvenue sur le serveur Return to Moria de GameNodePanel." > "$RULES_FILE"
fi

# Le serveur lit ces fichiers dans son dossier racine. On garde /opt/games/config comme source persistante GNP.
ln -sf "$CFG_FILE" "$SERVER_DIR/MoriaServerConfig.ini"
ln -sf "$PERMISSIONS_FILE" "$SERVER_DIR/MoriaServerPermissions.txt"
ln -sf "$RULES_FILE" "$SERVER_DIR/MoriaServerRules.txt"

echo "✅ Configuration générée : ${CFG_FILE}"
echo "✅ Permissions        : ${PERMISSIONS_FILE}"
echo "✅ Règles serveur     : ${RULES_FILE}"
