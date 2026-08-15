# Testing — SmartBench-konsollen (uten den ekte maskinen)

To nivåer, begge støttet av eksisterende kode (handoff §6). **Aldri kjør virtuell hardware-modus med den
ekte maskinen tilkoblet.**

## Nivå 1 — UI-only på desktop (for UI- og MQTT-arbeid)
`src/main.py` greiner på `sys.platform`. På `darwin`/`win32` hoppes Pi-spesifikk config-sjekk, Ansible og
autostart over, og oppstartssekvensen advancer uten kontroller. Godt nok for all UI-logikk og MQTT-arbeid.

**Py2.7 + Kivy 1.10.1 kjører IKKE rent på moderne macOS.** Bruk et **Docker-image med en gammel base** (gir
også et reproduserbart miljø for å sammenligne py2- og py3-bygg side om side senere).

> STATUS: Docker-testmiljøet er **ikke satt opp/verifisert ennå** — det er en egen oppgave (se
> `brain/OPEN_QUESTIONS.md`). Skisse: en Dockerfile på en gammel Debian/Ubuntu-base med Python 2.7 +
> Kivy 1.10.1 + SDL2-avhengigheter, X11-forwarding (eller en offscreen/`xvfb`-provider) for å rendre UI-et,
> og `pip install -r requirements.txt`. `Cmport` i `src/main.py` styrer serieport-målet.

## Nivå 2 — Virtuell hardware (KREVES for protokoll/jog-endringer)
Flash **YetiGrbl til en bar Arduino Mega 2560** og pek konsollen på den (`Cmport` øverst i `src/main.py`,
nå `'COM3'`). Da svarer en EKTE grbl — nødvendig for å validere enhver protokoll-/jog-endring
(f.eks. at jog-cancel `0x85` faktisk sendes og at aksen stopper).

Bygg firmware fra `../grbl-Mega` (velg riktig gren/hex-variant for board-revisjonen — se
`brain/pitfalls.md`), bootloader fra `../optiboot`. Flash-kommando (som produksjonskoden bruker):
```
avrdude -patmega2560 -cwiring -P<port> -b115200 -D -Uflash:w:GRBL*.hex:i
```

Advarsler (fra upstream README): uten limit switches feiler homing og deler av appen kan krasje. Dette er
en TEST-rigg — hold den fysisk adskilt fra den ekte maskinen.

## «Ferdig»-krav (jf. `.claude/agents/verifier.md`)
- UI-endring: observert oppførsel bekreftet i nivå-1 desktop-modus (skjermbilde/logg).
- Motion/jog/protokoll: verifisert i nivå 2 mot Arduino-grbl — ikke antatt.
- Reproduser bugen FØR fiks, bekreft borte ETTER (gjør handlingen på nytt). Grønne enhetstester alene
  beviser ikke en GUI/hardware-bug.
- Alt som krever fysisk Pi/maskin: eier utfører; flagg tydelig som «krever eier».
