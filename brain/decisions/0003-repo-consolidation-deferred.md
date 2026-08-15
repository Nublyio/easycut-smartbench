# ADR 0003 — Repo-sammenslåing utsatt (og hvordan når vi gjør det)

**Status:** Vedtatt (utsatt-beslutning, fra handoff §7).

## Kontekst
Konsoll-klyngen består av tre separate repoer: `easycut-smartbench`, `console-raspi3b-plus-platform`,
`smartbench-version-manager`. Versjons-matrisen (`smartbench-version-manager`) finnes KUN fordi de er
separate. Eier vil rebrande til Nubly og «slå sammen det som er relevant» (antar minst 3 hører sammen).

## Beslutning
**Utsett** sammenslåing. Kriterier/metode når det gjøres:
- **Først etter at maskinen kjører** — konsollen resolver versjons-info over nett ved boot via disse
  repo-stiene; å endre strukturen før baseline er stabil er risikabelt.
- **Bruk `git subtree`** (ikke bare kopiering) for å bevare historikk.
- **`grbl-Mega` og `optiboot` slås ALDRI inn** — de er ekte forks av upstream-prosjekter; sammenslåing
  ville ofre framtidige upstream-merges. De forblir separate repoer.

## Konsekvenser
- Steg 1 skjer i `easycut-smartbench` alene (+ firmware-paret til testing). Ingen struktur-endring nå.
- Rebrand + sammenslåing er en egen, senere fase med egen ADR når betingelsene er møtt.
- Se `brain/knowledge/ecosystem-map.md` for hvilke repoer som er i hvilken gruppe.
