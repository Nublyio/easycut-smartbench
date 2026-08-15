# Åpne spørsmål — SmartBench-konsollen

Beslutninger/ukjente som krever eier-input eller undersøkelse. Ikke gjett på maskinvare-fakta.

## Menneske-checkpoint (eier avgjør)
- **Rebrand-omfang + tidspunkt.** Når rebrander vi Yeti/SmartBench/EasyCut → Nubly, og hvilke UI-endringer
  gjøres samtidig? (Eier: privat bruk, ingen distribusjon; GPL-headere bevares uansett.) → egen fase, ADR senere.
- **Repo-sammenslåing.** Slå sammen konsoll-klyngen (easycut + console-raspi + version-manager) via `git subtree`?
  Betingelse: FØRST etter at maskinen kjører (ADR 0003). Eier bekrefter når.
- **Firmware-flashing på ekte kort.** Enhver flashing av det ekte ATmega2560 = irreversibelt/maskinvare →
  eier utfører fysisk. Vi bygger/leverer hex + instruksjoner.

## Undersøk (agent kan avklare)
- **`DTI_Read`-repoets rolle.** Uklart hva det er / om det hører til CNC-stacken. Sjekk innhold før noe antas.
- **Touch-fiks (bug B0).** Avhenger av eiers fysiske diagnose-resultater (SD-flagg → USB-mus → evtest).
  Ikke løsbart fra kode alene.
- **Docker-testmiljø for py2.7/Kivy1.10.** Nøyaktig base-image + Kivy-avhengigheter som kjører UI-et på
  desktop. Egen oppgave (se `docs/TESTING.md`); ikke ferdig verifisert ennå.
- **Hvilken grbl-gren/hex** matcher eiers faktiske kontrollkort-revisjon (for jog-fiks-verifisering på Arduino)?

## Utsatt (bevisst)
- Raspberry Pi 5-flytting. `pigpio` støtter ikke Pi 5s I/O-chip; UART-navngiving endres; tvinger py3-port
  ferdig først. Ikke koble disse risikoene. (ADR 0002.)
