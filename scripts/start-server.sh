#!/bin/bash
set -e
export HOME=/home/gnp
export WINEPREFIX="${WINEPREFIX:-/opt/wine}"
export DISPLAY="${DISPLAY:-:99}"
export WINEDEBUG="${WINEDEBUG:--all}"
SERVER_DIR="/opt/games/server"
CONFIG_DIR="/opt/games/config"
FILTER_LOGS="${GNP_FILTER_WINE_LOGS:-true}"
EXTRA_ARGS="${GNP_EXTRA_ARGS:-}"
cd "$SERVER_DIR"

if [ ! -f "MoriaServer.exe" ]; then
    echo "❌ MoriaServer.exe introuvable dans ${SERVER_DIR}"
    exit 1
fi

ARGS=("MoriaServer.exe")
if [ -n "$EXTRA_ARGS" ]; then
    # shellcheck disable=SC2206
    EXTRA_ARRAY=( $EXTRA_ARGS )
    ARGS+=( "${EXTRA_ARRAY[@]}" )
fi

if [ "${GNP_AUTO_KEYPRESS:-false}" = "true" ]; then
    (
        for i in $(seq 1 20); do
            sleep 30
            xdotool key Return >/dev/null 2>&1 || true
        done
    ) &
fi

echo "🚀 Lancement Return to Moria Dedicated Server..."
echo "📄 Config : ${CONFIG_DIR}/MoriaServerConfig.ini"
echo "🌐 Port   : ${GNP_LISTEN_PORT:-7777}/udp + tcp"
echo "⚠️ Le code d'invitation sera affiché dans les logs console quand le serveur sera prêt."
touch /opt/games/config/server.log

if [ "$FILTER_LOGS" = "true" ]; then
    exec wine "${ARGS[@]}" 2>&1 | grep -vE "fixme:|winediag:|WARNING: Shader|Shader .* not supported|No mesh data available|Couldn.t create a Convex Mesh" | tee -a /opt/games/config/server.log
else
    exec wine "${ARGS[@]}" 2>&1 | tee -a /opt/games/config/server.log
fi
