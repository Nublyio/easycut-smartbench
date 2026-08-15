# Session Handoff — Yeti SmartBench / Nubly CNC-fork (2026-08-13)

Til en ny Claude Code-økt som overtar. Kort om hva som er gjort, hvor vi står, og hva som er neste steg.
For full dybde: les `CLAUDE.md` + `docs/HANDOFF.md` + `brain/` i dette repoet.

## Hva dette er
Eier (Kjetil) selv-vedlikeholder programvaren til sin **Yeti Tool SmartBench**-CNC. Yeti gikk konkurs,
Trend kjøpte aktiva, ingen flere oppdateringer. Alle Yeti-repoer er GPL-3.0 og er forket inn i GitHub-org-en
**`Nublyio`**. Bruk er **privat/eierstyrt, ikke-kommersiell** (skal aldri selges/distribueres). Mål:
holde stacken i live → forbedre → til slutt rebrande til **Nubly**.

⚠️ **Denne koden styrer en fysisk spindel + bevegelig portal. Motion/jog/homing/protokoll er
sikkerhetskritisk. Anta aldri at en slik endring er kosmetisk.** Se `CLAUDE.md`.

## Miljø / hvor ting ligger
- Alt klonet lokalt til `/Users/macmini/Projects/` på en Mac mini. GitHub-bruker: `kjetilsen`, org `Nublyio`.
- **Primærrepo:** `/Users/macmini/Projects/easycut-smartbench` (konsoll-UI, **Python 2.7 + Kivy 1.10.1**,
  kode i `src/asmcnc/`, entry `src/main.py`). Gren `master`, `upstream` → `YetiTool/easycut-smartbench`.
- 9 repoer ble klonet i forrige økt (alle `Nublyio`-repoer uten `nubly`/`ha`-prefiks):
  `easycut-smartbench`, `console-raspi3b-plus-platform`, `smartbench-version-manager`, `grbl-Mega`,
  `optiboot`, `flurry`, `yeti-ftp-client`, `DTI_Read`, `smartbench-firmware-artefacts`.

## Hva som ble gjort i denne økten
1. Klonet de 9 repoene over.
2. Satte opp **agentisk scaffolding i `easycut-smartbench`** (alle NYE, UCOMMITTET filer — `master` urørt):
   - `CLAUDE.md` — prosjekt-anker (sikkerhet, py2.7/Kivy, steg 1, jernregler, økosystem, rebrand-fase).
   - `docs/HANDOFF.md` — den opprinnelige kontekst-handoff-en (maskinvare, feil-tilstand, kjente bugs, plan).
   - `docs/TESTING.md` — to testnivåer (desktop-UI via Docker + virtuell hardware = Arduino Mega m/YetiGrbl).
   - `brain/conventions.md`, `brain/pitfalls.md`, `brain/OPEN_QUESTIONS.md`
   - `brain/knowledge/ecosystem-map.md`, `brain/knowledge/bug-backlog.md`
   - `brain/decisions/0001..0003` (fork/selv-vedlikehold · bli på Pi 3B+ · sammenslåing utsatt)
   - `.claude/agents/`: `cnc-safety-reviewer`, `kivy-python-implementer`, `debugger`, `verifier`

## Nåværende tilstand (viktig)
- Scaffolding-filene er **ikke committet og ikke pushet**. `master` er ren.
- **Ingen GitHub-issues opprettet** ennå.
- **Ingen kode-endringer** gjort i selve appen ennå. Ingen bug er fikset ennå.
- Docker-testmiljøet (py2.7/Kivy1.10 desktop) er **ikke satt opp/verifisert** — egen oppgave.

## Steg 1 (eier-definert mål)
«Få kontroll over koden og fikse én ekte bug — verifisert og funker.» Konkret backlog (`brain/knowledge/bug-backlog.md`):
- **B0 — konsoll-gjenoppretting:** stopper på «incorrect shutdown»-skjerm. Selv-opprettholdende
  `correct_shutdown=False`-loop + trolig touch-input-feil (skjerm byttet tidligere). Avhenger av eiers
  **fysiske diagnose** (SD-flagg → USB-mus → evtest). `dd`-image FØR endring.
- **B1 — jog-runaway (PRIORITET 1, sikkerhet, «god første PR»):** i
  `src/asmcnc/skavaUI/widget_z_move_nudge.py` (+ søsken). `on_press` jogger til limit; `on_release` er det
  eneste som sender grbl jog-cancel `0x85`. Tapes release (raske touch-trykk) → aksen kjører til limit.
  Forverret av at cancel er BETINGET på `jogMode` (re-lest fra annen skjerm ved release). **Fiks:** send
  cancel UBETINGET; fang modus ved press; watchdog + debounce. **MÅ verifiseres mot Arduino-grbl** før ekte maskin.
- **B2 — startup-hang:** `apps/start_up_sequence/screens/screen_starting_smartbench.py` scheduler neste skjerm
  KUN hvis `is_connected()` → Pi uten kontroller henger for alltid. Fiks: timeout-fallback.

Anbefalt første kode-oppgave: **B1** (kan startes uten fysisk tilgang; eier verifiserer mot Arduino).
B0 blokkeres av eiers fysiske diagnose.

## Testing (uten den ekte maskinen)
- **Nivå 1 — desktop-UI:** `main.py` greiner på `sys.platform`; `darwin`/`win32` kjører uten Pi/kontroller.
  Py2.7/Kivy1.10 trenger Docker (ikke satt opp ennå).
- **Nivå 2 — virtuell hardware:** flash YetiGrbl (fra `../grbl-Mega`, bootloader `../optiboot`) til en bar
  Arduino Mega 2560; pek `Cmport` i `src/main.py` (nå `'COM3'`) på den. **Aldri virtuell modus + ekte maskin samtidig.**

## Jernregler (fra `CLAUDE.md`)
- Aldri commit til `master`; topic-grener, én bekymring per gren; behold `upstream`-remote + GPL-headere.
- Motion/jog/homing/`serial_connection.py`/`yeti_grbl_protocol`-endringer → `cnc-safety-reviewer`-porten +
  verifisert mot Arduino FØR ekte maskin.
- Rør ikke `src/asmcnc/production/` uten eksplisitt bestilling. `dd`-image før endring på konsollens SD-kort.
- `$50`-produktkode i EEPROM = maskin-ID, ikke lisens. Py2 `str`=bytes (kritisk nær grbl-protokoll).

## Beslutninger om repo-gruppering (i `ecosystem-map.md`)
- **Steg-1-trio (fikse+verifisere):** `easycut-smartbench` + `grbl-Mega` + `optiboot`.
- **Sammenslåings-trio (senere rebrand):** `easycut-smartbench` + `console-raspi3b-plus-platform` +
  `smartbench-version-manager` (via `git subtree`, FØRST når maskinen kjører — ADR 0003).
- `grbl-Mega` + `optiboot` slås ALDRI sammen (upstream-forks).

## Åpne avgjørelser for eier (`brain/OPEN_QUESTIONS.md`)
1. Committe scaffoldingen til en gren (f.eks. `chore/agentic-setup`)?
2. Opprette GitHub-issues for B0/B1/B2?
3. Starte på B1 jog-runaway nå?
4. Rebrand-omfang/-tidspunkt + repo-sammenslåing (menneske-checkpoint).
5. `DTI_Read`-repoets rolle er uavklart — undersøk innhold ved behov.

## Første handling for ny agent
Les `CLAUDE.md` → `docs/HANDOFF.md` → `brain/knowledge/bug-backlog.md`. Avklar med eier hvilken av
avgjørelsene over som gjelder. Ikke rør motion-kode uten sikkerhets-porten + Arduino-verifisering.
