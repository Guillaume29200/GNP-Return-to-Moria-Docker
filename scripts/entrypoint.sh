#!/bin/bash
set -e
export TZ="${GNP_TZ:-Europe/Paris}"
export HOME=/home/gnp
export WINEPREFIX="${WINEPREFIX:-/opt/wine}"
export DISPLAY="${DISPLAY:-:99}"
mkdir -p /opt/steam /opt/games/server /opt/games/config /opt/games/saves /opt/games/backups "$WINEPREFIX"
chown -R gnp:gnp /opt/steam /opt/games "$WINEPREFIX" /home/gnp || true

if ! pgrep -f "Xvfb ${DISPLAY}" >/dev/null 2>&1; then
    Xvfb "${DISPLAY}" -screen 0 1024x768x16 >/tmp/xvfb.log 2>&1 &
    sleep 2
fi

echo "============================================================"
echo "⛏️  GameNodePanel - Return to Moria Docker Image"
echo "============================================================"
echo "🌍 Monde       : ${GNP_WORLD_NAME:-GNP Moria World}"
echo "👥 Joueurs     : 8 max simultanés, limite jeu"
echo "🌐 Port        : ${GNP_LISTEN_PORT:-7777}/udp + tcp"
echo "📢 Advertise   : ${GNP_ADVERTISE_ADDRESS:-auto}:${GNP_ADVERTISE_PORT:--1}"
echo "💾 Config      : /opt/games/config"
echo "🍷 Wineprefix  : ${WINEPREFIX}"
echo "============================================================"

if [ ! -x /opt/steam/steamcmd.sh ]; then
    gosu gnp /scripts/install-steamcmd.sh
fi

if [ "${GNP_GAME_UPDATE:-true}" = "true" ] || [ ! -f /opt/games/server/MoriaServer.exe ]; then
    gosu gnp /scripts/install-moria.sh
fi

if [ ! -f "${WINEPREFIX}/.gnp_wine_ready" ]; then
    gosu gnp /scripts/prepare-wine.sh
fi

gosu gnp /scripts/write-config.sh
exec gosu gnp /scripts/start-server.sh
