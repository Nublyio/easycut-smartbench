# Pitfalls — SmartBench-konsollen

Feller spesifikke for denne kodebasen/maskinen. Legg til nye etter hvert som de dukker opp.

- **`str`=bytes-fella (py2 → py3).** Grbl-protokoll-koden pakker bytes og regner CRC på `str`. I py3 er
  `str` unicode → alt brekker subtilt. Enhver protokoll-touch må testes mot ekte grbl (Arduino), ikke antas.
- **Touch-modig boot-flyt.** Skjermene FØR «incorrect shutdown» advancer på timer; den er FØRSTE som krever
  en touch. Henger konsollen der etter et skjerm-bytte → mistenk touch-input-config (`/boot/config.txt`
  overlay + `~/.kivy/config.ini [input]`), ikke app-logikk.
- **Selv-opprettholdende shutdown-loop.** `correct_shutdown` settes `True` KUN ved ren shutdown fra lobbyen.
  Når maskinen aldri når lobbyen kommer «incorrect shutdown» hver boot. Fiks flagget via SD for å bryte loopen.
- **Jog-cancel er betinget.** `quit_jog_z()` sender `0x85` KUN når `jogMode ∈ {free, job}`, og re-leser
  `jogMode` fra en annen skjerm ved release. Modus-endring mellom press/release → cancel hoppes → runaway.
  (Se bug B1.) Send cancel UBETINGET; fang modus ved press.
- **Startup-scheduler avhenger av tilkobling.** `screen_starting_smartbench.on_enter` scheduler neste skjerm
  KUN hvis `is_connected()`. Pi uten kontroller → evig hang. (Bug B2.) Alltid ha timeout-fallback.
- **Hardkodede porter/host-er.** `Cmport='COM3'` i `src/main.py` (desktop-test). Flurry-AMQP-host
  `sm-receiver.yetitool.com` er DØD — pika retryer i evig loop til den deaktiveres (MQTT-arbeidet §8).
- **`$50`-produktkode ≠ lisens.** Nytt kontrollkort → `$50=0` → produktkode `UNKNOWN` → UI feiler til satt.
  Det er maskin-ID i EEPROM, ikke kopisperre.
- **Firmware-hex-variant avhenger av board-revisjon.** `GRBL1_*` vs `GRBL2_*_4` vs `GRBL2_*_5` (stepper-driver-
  revisjon). Feil hex kan gi feil oppførsel. Kompiler fra `grbl-Mega`, ikke gjett.
- **Aldri virtuell hardware-modus med ekte maskin tilkoblet.** Uten limit switches feiler homing og deler av
  appen kan krasje.
