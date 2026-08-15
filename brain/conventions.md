# Conventions — SmartBench-konsollen (prosjekt-lokalt)

## Kode / språk
- **Python 2.7 + Kivy 1.10.1.** `str` er BYTES i py2. Kode i `src/asmcnc/` gjør byte-nivå pakking + CRC i
  grbl-protokollen — vær ekstremt varsom med strengtyper (blir hovedfaren i py3-porten senere).
- Behold eksisterende stil i filen du rører (dette er en fremmed kodebase vi arver, ikke vår egen).
- Bevar **GPL-3.0-headere** + upstream-copyright i filer du endrer.
- UI bruker `app.get_scaled_sp()` / `get_scaled_tuple()` for skalering — bruk disse, ikke hardkodede px.

## Git / arbeidsflyt
- Aldri commit til `master`. Topic-grener: `fix/…`, `feat/…`, `chore/…`. Én bekymring per gren.
- Behold `upstream`-remote (→ `YetiTool/*`) på hver fork. Diff mot upstream ved behov; ikke slett grener
  som listes i `brain/knowledge/ecosystem-map.md` (grbl-Mega-grenene).
- Små, reviewbare commits. Beskriv HVA + HVORFOR (dette er sikkerhetskritisk kode).
- PR-mal finnes (`pull_request_template.md`).

## Sikkerhet (utdypet i CLAUDE.md ⚠)
- Motion / jog / homing / `serial_connection.py` / `yeti_grbl_protocol` = sikkerhetskritisk →
  `cnc-safety-reviewer`-porten FØR merge + verifisert mot Arduino-grbl FØR ekte maskin.
- `src/asmcnc/production/` er urørlig uten eksplisitt bestilling.
- `dd`-image av SD-kort før endring på konsollen.

## Testing (detaljer i `docs/TESTING.md`)
- To nivåer: (1) UI-only desktop via Docker (py2.7/Kivy1.10), (2) virtuell hardware = Arduino Mega + grbl
  som `Cmport` peker på. Aldri virtuell modus + ekte maskin samtidig.
- Eksisterende tester i `tests/` (`automated_unit_tests`, `integration_tests`, `manual_tests`).
  Hver fikset bug bør få en regresjonstest der det er mulig.

## Kunnskaps-disiplin
- Les `brain/` + `docs/HANDOFF.md` før arbeid. Skriv ny lærdom til `brain/knowledge/` eller en ADR.
- Åpne beslutninger + ukjente → `brain/OPEN_QUESTIONS.md` (ikke gjett på maskinvare-fakta).
