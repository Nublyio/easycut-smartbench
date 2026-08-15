# CLAUDE.md — SmartBench-konsollen (Nubly CNC-fork)

Konsoll-programvaren som kjører **Yeti Tool SmartBench**-CNC-en (eierstyrt, ikke kommersielt).
Yeti gikk konkurs; Trend kjøpte aktiva; **ingen flere programvareoppdateringer kommer**. Alle
Yeti-repoer er offentlige og **GPL-3.0**, så fork + endre + kjøre egen build er eksplisitt tillatt.
Forkene ligger nå under GitHub-org-en **Nublyio**. Mål: **vedlikeholde stacken selv i det uendelige,
så forbedre den — og til slutt rebrande til Nubly.**

> **Les `docs/HANDOFF.md` FØRST.** Den er den fulle historiske konteksten (maskinvare, feil-tilstand,
> kjente bugs, testoppsett, plan). Dette dokumentet destillerer + operasjonaliserer den. Ved tvil:
> handoff-en er grunnlaget, `brain/` er den løpende kunnskapen.

## ⚠️ Aller viktigst: dette styrer en fysisk maskin
Denne koden driver en **spindel og en bevegelig portal**. Bevegelse, jog, homing og seriell-protokoll
er **sikkerhetskritisk**. Anta ALDRI at en endring i motion/jog/protokoll er «kosmetisk».
- Enhver endring som rører `src/asmcnc/comms/serial_connection.py` eller `yeti_grbl_protocol` MÅ
  verifiseres mot en **Arduino Mega 2560 med YetiGrbl** FØR den går nær den ekte maskinen.
- **Kjør ALDRI virtuell hardware-modus med den ekte maskinen tilkoblet.**
- Rør ALDRI `src/asmcnc/production/` uten at eier eksplisitt ber om det (flasher firmware + driver QC-jigger).
- Ta en full `dd`-image av SD-kortet før noe endres på selve konsollen.

## Orientering for en fersk økt (les dette først)
- **Hva:** SmartBench-konsollens UI-app — **Python 2.7 + Kivy 1.10.1**, kode under `src/asmcnc/`.
  Entry point `src/main.py`. Konsoll = **Raspberry Pi 3B+** (Raspbian Stretch-era image).
- **Kontrollkort:** **ATmega2560** med YetiGrbl, over **GPIO UART `/dev/ttyAMA0`** (ikke USB).
  `Cmport` er hardkodet i `src/main.py` (nå `'COM3'` for desktop-test mot en Arduino).
- **Hvor ting bor:** kilde i `src/asmcnc/` · plan/kontekst i `docs/HANDOFF.md` · beslutningslogg i
  `brain/decisions/` · løpende kunnskap i `brain/knowledge/` · åpne spørsmål i `brain/OPEN_QUESTIONS.md`
  · konvensjoner/feller i `brain/conventions.md` + `brain/pitfalls.md`.
- **Økosystem-kart:** `brain/knowledge/ecosystem-map.md` (hvilke repoer hører sammen, hva som er forks).
- **Bug-backlog:** `brain/knowledge/bug-backlog.md`.

## Steg 1 (nåværende mål — eier-definert)
**«Få kontroll over koden, og fikse én ekte bug — verifisert og funker.»** Konkret:
1. **Gjenopprett konsollen** — «incorrect shutdown»-skjermen (handoff §4b): flagg-fiks først,
   deretter touch-diagnose. (Eier kjører diagnose-stegene fysisk; vi støtter.)
2. **Jog-runaway-fiks** (handoff §5.1, bug-backlog B1) — liten, selvstendig, testbar mot en Arduino.
   **Dette er den gode «første PR».** Sikkerhetsrelevant (axis kjører til limit hvis release tapes).
3. «Ferdig» på steg 1 = bug reprodusert + fikset + **verifisert mot virtuell hardware** (Arduino Mega
   med grbl), ingen regresjon i UI-flyten, oppsummert for eier.

Etter steg 1 (rekkefølge i handoff §7): MQTT→Home Assistant · Python 3 / Kivy 2-port · skjerm-bytte ·
UI-redesign. **Rebrand til Nubly + repo-sammenslåing** kommer som egen fase (se under).

## Arbeidsmåte (ikke til forhandling)
- **Sikkerhet over alt.** Se ⚠-seksjonen. Motion/jog/homing/protokoll-endringer gjennom
  `cnc-safety-reviewer`-agenten FØR merge, og verifisert mot Arduino før ekte maskin.
- **Små, reviewbare commits på topic-grener. Én bekymring per gren.** Aldri rett på `master`.
- **Behold `upstream`-remote** (peker på `YetiTool/…`) på hver fork, så framtidige Trend-slipp kan diffes.
  (`easycut-smartbench` har den allerede.)
- **Ekte verifisering, ikke antakelser.** UI-endringer verifiseres i den kjørende appen (desktop-modus
  eller på Pi-en). Protokoll-endringer mot ekte grbl. «Bygger» ≠ «funker».
- **Bevar GPL-3.0-headere og upstream-copyright** i filer du rører (privat bruk er urestriktert, men vi
  roter ikke til lisens-historikken).
- **Les Brain før, skriv Brain etter.** Ny lærdom om maskinen/protokollen/Kivy-fellene → `brain/`.
  Én-oppgave-én-gren med tydelig «ferdig»-kriterium.

## Teknisk landskap (kort — detaljer i `docs/HANDOFF.md`)
- **Språk/rammeverk:** Python **2.7**, Kivy **1.10.1**. `str` er **bytes** i py2 — kritisk for
  byte-pakking/CRC i grbl-protokollen (hovedfaren i py3-porten senere).
- **Plattform-branching:** `src/main.py` greiner på `sys.platform`. På `darwin`/`win32` hoppes
  Pi-spesifikk config, Ansible og autostart over, og oppstartssekvensen går videre uten kontroller →
  **UI kan kjøres og testes på desktop** (via Docker, py2.7/Kivy1.10 kjører ikke rent på moderne macOS).
- **Serienummer = grbl `$50`** i kontrollkortets EEPROM; siste to sifre = produktkode som styrer hvilke
  UI-features som slås på. Identifikasjon, ikke lisens. Nytt kort → `$50=0` → `UNKNOWN` → UI feiler til satt.
- **Testnivåer (handoff §6):** (1) UI-only på desktop; (2) virtuell hardware = Arduino Mega med YetiGrbl
  som `Cmport` peker på. Se `docs/TESTING.md`.

## Rebrand + sammenslåing (senere fase — eier-styrt)
- **Rebrand til Nubly:** trademarks («Yeti», «SmartBench», «EasyCut») er IKKE dekket av GPL. Privat bruk
  er fri, men når vi rebrander gjør vi samtidig UI-endringer for å gjøre det til Nubly. Eier bryr seg ikke
  om lisens-videresalg (skal aldri selges/distribueres) — men vi bevarer GPL-headere uansett.
- **Sammenslåing:** `easycut-smartbench` + `console-raspi3b-plus-platform` + `smartbench-version-manager`
  hører logisk sammen (versjons-matrisen finnes KUN fordi de er separate). `grbl-Mega` + `optiboot` MÅ
  forbli separate (upstream-forks; sammenslåing ofrer upstream-merges). Hvis/ når vi slår sammen: bruk
  `git subtree` for å bevare historikk, og FØRST etter at maskinen kjører (konsollen resolver versjons-info
  over nett ved boot via disse stiene). Detaljer: `brain/knowledge/ecosystem-map.md` + ADR 0003.

## Jernregler
- Aldri rett på `master`. Alt via topic-gren.
- Sikkerhets-porten (`cnc-safety-reviewer`) er obligatorisk på motion/jog/homing/serial/protokoll.
- Verifiser protokoll-endringer mot Arduino FØR ekte maskin. Aldri virtuell modus + ekte maskin samtidig.
- `dd`-image før endringer på konsollens SD-kort.
- Ikke rør `src/asmcnc/production/` uten eksplisitt bestilling.
- Behold `upstream`-remote + GPL-headere.

## Pekere
- Handoff: `docs/HANDOFF.md` · Testing: `docs/TESTING.md` · Kunnskap: `brain/` · Beslutninger:
  `brain/decisions/` · Åpne spørsmål: `brain/OPEN_QUESTIONS.md` · Agenter: `.claude/agents/`
- Kode: `src/asmcnc/` (UI `skavaUI/`, comms `comms/`, oppstart `apps/start_up_sequence/`)
- Firmware å teste mot: `../grbl-Mega` (YetiGrbl) + `../optiboot` (bootloader)
