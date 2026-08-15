# Økosystem-kart — Nubly CNC-fork (SmartBench)

Alle repoene ble forket fra `YetiTool/*` (GPL-3.0) inn i `Nublyio/*`. Klonet lokalt til
`/Users/macmini/Projects/`. Grupperingene under styrer hva som scaffoldes/slås sammen når.

## Grupper

### A. Konsoll-klyngen (hører sammen — sammenslåings-kandidater)
Disse tre henger logisk sammen; versjons-matrisen finnes KUN fordi de er separate repoer.
Slås eventuelt sammen SENERE (via `git subtree`, historikk-bevarende, først når maskinen kjører).
- **`easycut-smartbench`** — **PRIMÆR.** Konsoll-UI, Python 2.7 + Kivy 1.10.1, kode i `src/asmcnc/`.
  Alle de kjente buggene bor her. Agentisk oppsett er startet her.
- **`console-raspi3b-plus-platform`** — Pi-image-bygg: Raspbian, systemd-autostart, silent boot,
  Ansible-oppdaterings-flyt.
- **`smartbench-version-manager`** — tre tekstfiler med gyldige app/plattform-versjonspar
  (`platform-software-matrix.txt` m.fl.). Konsollen resolver versjons-info over nett ved boot.

### B. Firmware-forkene (MÅ forbli separate)
Ekte forks av upstream-prosjekter — sammenslåing ville ofre framtidige upstream-merges.
- **`grbl-Mega`** — YetiGrbl, grbl-fork på kontrollkortet (ATmega2560). Grener verdt å beholde:
  `YetiTool`, `SB2`, `SB2SingleXZ`, `SmartBench2-dev`, `Mega1280`, `WDT`, `edge` (default lokalt = `edge`).
  **Kritisk for steg 1:** kompiler herfra + flash til en bar Arduino Mega for å teste jog-fiksen.
- **`optiboot`** — AVR-bootloader for kontrollkortet. Trengs for å flashe firmware.

### C. Perifert / referanse (standalone)
- **`flurry`** — Yetis SERVER-side telemetri-mottaker (`src/rabbit_receiver.py`). Tjenesten er nede;
  kun referanse for MQTT→Home-Assistant-arbeidet (handoff §8).
- **`yeti-ftp-client`** — C#/.NET fil/oppdaterings-overføring. Perifert.
- **`DTI_Read`** — (uavklart rolle; sjekk innhold ved behov — se OPEN_QUESTIONS).
- **`smartbench-firmware-artefacts`** — TOM (kun LICENSE + README). Firmware kompileres fra `grbl-Mega`.

## «Hvilke 3 repoer er viktig først?» (eier usikker — 2026-08-13)
To gyldige triader avhengig av linse:
- **For STEG 1 (fikse + verifisere en bug):** `easycut-smartbench` (buggen) + `grbl-Mega` + `optiboot`
  (firmware å teste mot). Dette er den operative trioen NÅ.
- **For SAMMENSLÅING/rebrand senere:** `easycut-smartbench` + `console-raspi3b-plus-platform` +
  `smartbench-version-manager` (klynge A).
Beslutning: scaffold `easycut-smartbench` fullt nå (steg 1 skjer der); pek på firmware-paret for testing;
utsett klynge-A-sammenslåing til ADR 0003-betingelsene er møtt.

## Lokale stier
`/Users/macmini/Projects/{easycut-smartbench, console-raspi3b-plus-platform, smartbench-version-manager,
grbl-Mega, optiboot, flurry, yeti-ftp-client, DTI_Read, smartbench-firmware-artefacts}`.
Hver har `upstream` → `YetiTool/*` (bekreftet på easycut-smartbench).
