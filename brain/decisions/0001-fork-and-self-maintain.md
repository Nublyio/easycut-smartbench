# ADR 0001 — Fork og selv-vedlikehold av SmartBench-stacken

**Status:** Vedtatt (grunnlag, fra handoff).

## Kontekst
Yeti Tool (produsenten av SmartBench-CNC-en) gikk konkurs; Trend kjøpte aktiva. Ingen flere
programvareoppdateringer kommer. Alle Yeti-repoer er offentlige og GPL-3.0.

## Beslutning
Fork alle relevante Yeti-repoer inn i GitHub-org-en `Nublyio` og **vedlikehold stacken selv**.
Behold `upstream`-remote (→ `YetiTool/*`) på hver fork for å kunne diffe mot ev. framtidige Trend-slipp.
Bruk er **privat, eierstyrt, ikke-kommersiell** — skal aldri selges/distribueres.

## Konsekvenser
- Fork/endre/kjøre egen build er eksplisitt tillatt av GPL-3.0. Vi bevarer GPL-headere + upstream-copyright.
- Trademarks (Yeti/SmartBench/EasyCut) er IKKE dekket av GPL. Privat bruk fri; ved ev. distribusjon (ikke
  planlagt) må det rebrandes. Rebrand til Nubly gjøres uansett som egen fase for eiers egen del.
- Vi eier vedlikeholds-ansvaret: ingen offisiell support, alt går via disse forkene.
