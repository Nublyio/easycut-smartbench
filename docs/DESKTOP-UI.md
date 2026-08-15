# Kjøre SmartBench-UI-et på Mac-en (Nivå 1 desktop click-through)

Mål: få konsoll-UI-et opp på denne Mac-en (arm64, macOS 26.4) så eier kan **klikke seg gjennom
skjermene med mus** (mus = touch) og se på appen — uten den ekte maskinen, uten en Arduino.

Dette dokumentet er **research + plan**. Docker er ikke installert ennå, så Dockerfilen under er et
**verifisert-på-papir førsteutkast** som vi itererer på når Docker er på plass. `docker/`-filene hører
sammen med dette dokumentet.

> Sikkerhet: dette er ren UI-kjøring uten seriell/maskinvare. Ingen `cnc-safety-reviewer`-port trengs
> for selve oppsettet. Men **aldri** pek dette miljøet på den ekte maskinen (det er Nivå 2, egen rigg).

---

## 1. Kan appen i det hele tatt nå en klikkbar skjerm uten maskinvare? — JA

Sporet gjennom boot-flyten. På `darwin`/desktop:

- **`main.py`** greiner på `sys.platform`: hopper over Pi-config, Ansible og autostart. Setter vindu
  1280×800. `Cmport = 'COM3'` (finnes ikke på Mac → ingen tilkobling, som forventet).
- **`serial_connection.establish_connection`** (darwin-grenen): leter etter `/dev/tty.usbmodem*`,
  finner ingen, logger «No arduino connected», `suppress_error_screens=True`, fortsetter. `self.s`
  forblir `None`, `is_connected()` = False. Ingen krasj.
- **`screen_starting_smartbench.on_enter`**: har en egen `elif sys.platform == "darwin"`-fallback som
  scheduler `next_screen` etter 1s **selv uten kontroller**. → **B2-oppstartshangen gjelder IKKE på Mac**
  (kun på Pi). Bra for oss.
- **`console_utils.correct_shutdown()`** returnerer True på et ferskt desktop-oppsett (ingen
  `correct_shutdown=False`-linje i `config.txt`) → **incorrect-shutdown-skjermen (B0) legges ikke til**.
- **`pigpio`** er `try/except`-guardet (`router_machine.py:16`). **`matplotlib`** brukes kun i
  `production/` + én kalibreringsskjerm — **ikke** i hoved-UI-import-kjeden.

**Resultat:** startsekvensen på desktop blir kort — `starting_smartbench` → `safety` → **lobby**, og
derfra er hele UI-et klikkbart. Det som «henger» på den ekte konsollen (B0) er et *touch-hardware*-
problem, ikke kode — med mus på desktop er skjermen klikkbar.

## 2. Runtime — hvorfor Docker + VNC

- Maskinen: **arm64, macOS 26.4, ingen Python 2, ingen Docker.**
- **Py2.7 + Kivy 1.10.1 (2018) bygger ikke rent nativt på Apple Silicon** (Kivy 1.10 er før arm64-mac-
  støtte; py2.7 er EOL). Native pyenv+Homebrew-vei = mye yak-shaving, høy risiko. Droppet.
- **Docker med gammel Linux-base** gir et reproduserbart py2.7/Kivy1.10-miljø (bonus: samme rigg kan
  senere kjøre py3-bygg side om side for å diffe py2→py3-porten).
- **Rendering:** Kivy trenger OpenGL. To alternativer:
  - **X11-forwarding via XQuartz** — upålitelig for Kivy (indirekte GLX ofte deaktivert, SDL2/GLES-feil).
    Ikke anbefalt.
  - **Xvfb (virtuell skjerm) + software-GL (Mesa llvmpipe) + VNC** — robust, GL-uavhengig av verten.
    **Anbefalt.** Eier ser UI-et via en VNC-klient og klikker med mus.

### Hvordan eier ser UI-et (velg én — begge kan settes opp)
- **A. macOS innebygd skjermdeling:** åpne `vnc://localhost:5900` (Finder → Gå → Koble til tjener).
  Ingen ekstra installasjon. Enklest for «se og klikke».
- **B. Nettleser (noVNC):** åpne `http://localhost:6080`. Ingen VNC-klient nødvendig; fint for
  skjermdeling/opptak. Krever at containeren kjører websockify/noVNC.

## 3. Fremgangsmåte (steg for steg)

1. **Installer Docker Desktop for Mac (Apple Silicon).** ← *krever eier* (admin-passord + lisens-aksept;
   jeg kan ikke installere systemprogramvare). Verifiser: `docker --version`.
2. **Bygg imaget:** `bash docker/run.sh build` (bygger arm64-native py2.7 + Kivy + Xvfb + VNC).
   *Første build tar tid og vil sannsynligvis kreve et par iterasjoner på apt/pip-pinner — se §5.*
3. **Kjør:** `bash docker/run.sh up` → starter Xvfb, x11vnc, (noVNC) og appen.
4. **Koble til:** `vnc://localhost:5900` (A) eller `http://localhost:6080` (B). Klikk gjennom lobbyen.
5. **Stopp:** `bash docker/run.sh down`.

## 4. Fallgruver (kjente, håndtert i utkastet)

- **`main.py:168` kjører `git remote set-url origin …` ved import.** Bind-monterer vi vertens repo live,
  klobbrer dette vår ekte `origin`. **Tiltak:** første click-through **kopierer repoet inn i imaget**
  (ingen bind-mount). Når vi senere vil redigere live, bind-monterer vi og guarder linja for desktop.
- **`Cmport='COM3'`** finnes ikke på Linux/Mac → ingen tilkobling (ønsket for Nivå 1). For å simulere en
  ekte grbl (så flere skjermer «lever») hører Nivå 2 til (Arduino), ikke hit.
- **Tunge/Pi-only krav i `requirements.txt`** (`pigpio`, `ansible`, `paramiko`, `pika`, `influxdb`,
  `PyMySQL`, `matplotlib`) trengs ikke for UI-click-through. Utkastet installerer en **slanket subset**
  (Kivy, Cython, pyserial, requests, six, python-dateutil, pytz, numpy) for å holde builden rask og robust.
- **Kivy-versjon:** hvis 1.10.1 ikke kompilerer mot base-SDL2, er **Kivy 1.11.1** (siste py2-kompatible)
  en trygg fallback for ren UI-titting. Noter avvik; vi kjører uansett den ekte 1.10.1 på Pi-en.

## 5. Åpne beslutninger / risiko

- **Base-image:** `debian:bullseye` (har `python2.7`, arm64, støttet lenger) vs. `debian:buster`
  (matcher Pi-eraen bedre, men EOL → arkiv-apt-kilder). Utkast bruker bullseye for robusthet.
- **Build vil trolig kreve iterasjon** på nøyaktige apt-/pip-versjoner (py2 pip = maks 20.3.4,
  Cython < 3). Dette er normalt for et 2018-stack; vi finner pinnene sammen når Docker er installert.
- **Ytelse:** llvmpipe er software-rendering → UI-et blir litt tregt, men fullt klikkbart. Godt nok for
  gjennomgang.

## 6. Neste steg
Når Docker er installert av eier: kjør `docker/run.sh build`, iterér på pinner til imaget bygger, verifiser
at lobbyen rendrer over VNC, og oppdater `docs/TESTING.md` §Nivå-1 med det bekreftede oppsettet.
