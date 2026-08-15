#!/usr/bin/env bash
# Hjelper for å bygge/kjøre SmartBench-UI-et på desktop (Nivå 1 click-through).
# FØRSTEUTKAST — krever at Docker Desktop er installert. Se docs/DESKTOP-UI.md.
set -euo pipefail

IMAGE="smartbench-ui:dev"
NAME="smartbench-ui"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

cmd="${1:-help}"
case "$cmd" in
  build)
    # Bygger fra repo-roten så COPY . tar med src/. .dockerignore holder builden slank.
    docker build -f "${REPO_ROOT}/docker/Dockerfile" -t "${IMAGE}" "${REPO_ROOT}"
    ;;
  up)
    docker rm -f "${NAME}" >/dev/null 2>&1 || true
    docker run -d --name "${NAME}" -p 5900:5900 -p 6080:6080 "${IMAGE}"
    echo "Kjører. Koble til:"
    echo "  • macOS skjermdeling:  vnc://localhost:5900"
    echo "  • Nettleser (noVNC):   http://localhost:6080/vnc.html"
    echo "Logger:  bash docker/run.sh logs"
    ;;
  logs)   docker logs -f "${NAME}" ;;
  sh)     docker exec -it "${NAME}" bash ;;
  down)   docker rm -f "${NAME}" >/dev/null 2>&1 || true; echo "Stoppet." ;;
  *)
    echo "Bruk: bash docker/run.sh {build|up|logs|sh|down}"
    ;;
esac
