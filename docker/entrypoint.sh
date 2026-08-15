#!/usr/bin/env bash
# Starter en virtuell skjerm (Xvfb) + VNC + noVNC, og kjører SmartBench-UI-et.
# FØRSTEUTKAST — se docs/DESKTOP-UI.md.
set -euo pipefail

SCREEN_W="${SCREEN_W:-1280}"
SCREEN_H="${SCREEN_H:-800}"

echo "[entrypoint] Starter Xvfb ${SCREEN_W}x${SCREEN_H} på :0 ..."
Xvfb :0 -screen 0 "${SCREEN_W}x${SCREEN_H}x24" -ac +extension GLX +render -noreset &
sleep 2

echo "[entrypoint] Starter x11vnc (port 5900, uten passord — kun localhost-mapping) ..."
x11vnc -display :0 -forever -shared -nopw -rfbport 5900 -quiet &
sleep 1

# noVNC (nettleser-tilgang på http://localhost:6080). Sti kan variere mellom distroer.
if [ -x /usr/share/novnc/utils/launch.sh ]; then
  echo "[entrypoint] Starter noVNC på port 6080 ..."
  /usr/share/novnc/utils/launch.sh --vnc localhost:5900 --listen 6080 &
elif command -v websockify >/dev/null 2>&1 && [ -d /usr/share/novnc ]; then
  echo "[entrypoint] Starter websockify+noVNC på port 6080 ..."
  websockify --web=/usr/share/novnc 6080 localhost:5900 &
else
  echo "[entrypoint] noVNC ikke funnet — bruk vnc://localhost:5900 i stedet."
fi
sleep 1

echo "[entrypoint] Starter SmartBench-UI-et (python2.7 main.py) ..."
cd /app/src
exec python2.7 main.py
