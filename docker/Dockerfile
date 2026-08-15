# ============================================================================
#  SmartBench UI — Nivå 1 desktop click-through (py2.7 + Kivy 1.10.1)
#  FØRSTEUTKAST — ikke bygd/verifisert ennå (Docker ikke installert på verten).
#  Se docs/DESKTOP-UI.md. Forvent iterasjon på apt/pip-pinner ved første build.
#
#  Renderer via Xvfb + Mesa llvmpipe (software-GL) og eksponerer VNC (5900)
#  + noVNC (6080). Repoet KOPIERES inn (ikke bind-mount) pga. main.py:168 som
#  kjører `git remote set-url origin ...` ved import.
# ============================================================================
FROM debian:bullseye

ENV DEBIAN_FRONTEND=noninteractive

# --- System- og build-avhengigheter --------------------------------------
# Slanket subset: kun det UI-import-kjeden trenger (ikke pigpio/ansible/pika/…).
RUN apt-get update && apt-get install -y --no-install-recommends \
      python2.7 python2.7-dev \
      build-essential pkg-config git curl ca-certificates \
      libsdl2-dev libsdl2-image-dev libsdl2-mixer-dev libsdl2-ttf-dev \
      libgl1-mesa-dev libgles2-mesa-dev libgl1-mesa-dri libglu1-mesa mesa-utils \
      xvfb x11vnc novnc websockify \
    && rm -rf /var/lib/apt/lists/*

# --- pip for Python 2.7 (siste støttede = 20.3.4) ------------------------
RUN curl -sSL https://bootstrap.pypa.io/pip/2.7/get-pip.py -o /tmp/get-pip.py \
    && python2.7 /tmp/get-pip.py "pip==20.3.4" "setuptools==44.1.1" "wheel==0.37.1" \
    && rm /tmp/get-pip.py

# --- Python-avhengigheter (UI-subset) ------------------------------------
# Cython må være < 3 for å bygge Kivy 1.10.1. Bytt Kivy==1.10.1 -> 1.11.1
# HVIS 1.10.1 ikke kompilerer mot bullseye-SDL2 (se docs/DESKTOP-UI.md §4).
RUN python2.7 -m pip install --no-cache-dir \
      "Cython==0.29.32" \
      "Kivy==1.10.1" \
      "pyserial==3.2.1" \
      "requests==2.27.1" \
      "six==1.16.0" \
      "python-dateutil==2.8.2" \
      "pytz==2023.3" \
      "numpy==1.16.6"

# --- Applikasjonskode (KOPIERT, ikke montert) ----------------------------
WORKDIR /app
COPY . /app

# --- Kjøremiljø: software-GL + Kivy ip desktop ----------------------------
ENV DISPLAY=:0 \
    LIBGL_ALWAYS_SOFTWARE=1 \
    GALLIUM_DRIVER=llvmpipe \
    KIVY_WINDOW=sdl2 \
    KIVY_GL_BACKEND=gl \
    KIVY_NO_ARGS=1

EXPOSE 5900 6080

COPY docker/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
