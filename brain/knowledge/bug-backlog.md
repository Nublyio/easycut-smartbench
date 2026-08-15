# Bug-backlog — SmartBench-konsollen

Fra kode-lesing (handoff §5) + feil-tilstand (§4). Prioritert. Én bug = én topic-gren = én PR.
«Ferdig» = reprodusert + fikset + verifisert (desktop UI og/eller Arduino-grbl) + ingen regresjon.

## B0 — Konsoll gjenoppretting: «incorrect shutdown»-loop (handoff §4b) · steg 1
Konsollen stopper på «incorrect shutdown»-advarselen; knappen ser ut til å ikke gjøre noe.
- **Rotårsak-loop:** `correct_shutdown=False` i `src/config.txt` settes kun `True` ved ren
  shutdown fra lobbyen. Maskinen når aldri lobbyen → aldri ren shutdown → skjermen kommer hver boot.
- **Ikke app-logikk:** knapp-handleren kaller bare `next_in_sequence()`, ingen guards. Hang er trolig
  **touch-input** (dette er FØRSTE skjerm i boot som krever touch; skjermen ble byttet av eier tidligere).
- **Diagnose (eier kjører fysisk):** (1) sett `correct_shutdown=True` via SD-kort → hopper over skjermen;
  (2) henger neste touch-skjerm → touch er død, bekreft med USB-mus; (3) sjekk `/boot/config.txt`-overlay
  + `~/.kivy/config.ini [input]`, `evtest`, `/proc/bus/input/devices`.
- **`dd`-image FØR noe røres.**

## B1 — Jog-runaway (handoff §5.1) · PRIORITET 1, sikkerhet · «god første PR»
`asmcnc/skavaUI/widget_z_move_nudge.py` (+ søsken XY/move-widgets).
- `on_press` → `jog_z()` (i `free`-modus: jog TIL akse-limit). `on_release` → `quit_jog_z()` som er det
  ENESTE som sender grbls realtime jog-cancel `0x85` (`router_machine.quit_jog()`).
- Tapes/koalesceres release (skjer ved raske gjentatte trykk på touch) → cancel sendes aldri → aksen
  kjører til limit. **Reprodusert av eier.**
- Forverrende: `quit_jog_z()` sender cancel KUN når `jogMode` er `free`/`job`, og re-leser `jogMode` fra
  en annen skjerm ved release. Endres modus mellom press og release → cancel hoppes helt over.
- **Fiks-retning:** send `quit_jog()` UBETINGET ved release (redundant `0x85` er harmløst); fang jog-modus
  ved PRESS og bruk den ved release; watchdog (fri jog uten release innen få hundre ms → auto-cancel);
  debounce så press/release ikke overlapper.
- **Verifisering:** MÅ testes mot Arduino Mega + grbl (0x85-adferd). Gjennom `cnc-safety-reviewer`.

## B2 — Oppstarts-hang uten kontroller-tilkobling (handoff §5.2)
`apps/start_up_sequence/screens/screen_starting_smartbench.py`: `on_enter` scheduler overgang til neste
skjerm KUN hvis `self.m.s.is_connected()`. På Pi uten seriell → ingenting scheduleres → henger for alltid.
På `win32`/`darwin` går den videre uansett. **Fiks:** timeout-fallback så UI alltid når lobbyen.

## B3 — Oppløsnings-spesialtilfelle (handoff §5.3)
`main.py` ~linje 174: hardkodet `Window.height if Window.height == 480 else Window.height - 32`.
Rydd før skjerm-bytte (steg 5). Lav prioritet nå.

## Ikke-bug, men planlagt (handoff §7–8)
- MQTT → Home Assistant (§8): bytt pika/AMQP-publish mot `paho-mqtt` (py2.7-kompatibel 1.5.1), HA MQTT
  discovery + LWT. Isolert fra maskinstyring, lav risiko. Etter steg 1.
- Python 3 / Kivy 2-port: gjør på EKSISTERENDE Pi med kjent-god baseline å diffe mot. Hovedfare:
  `str`=bytes i py2, ikke i py3, i grbl byte-pakking/CRC.
