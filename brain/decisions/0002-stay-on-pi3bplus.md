# ADR 0002 — Bli på Raspberry Pi 3B+ (utsett Pi 5)

**Status:** Vedtatt (fra handoff §7).

## Kontekst
Konsollen er en Raspberry Pi 3B+ med et Raspbian Stretch-era image. En flytting til Pi 5 ble vurdert.

## Beslutning
**Bli på Pi 3B+** inntil videre. Utsett Pi 5-flytting bevisst.

## Begrunnelse
- `pigpio` (brukt i `asmcnc/comms/router_machine.py`, ikke bare produksjonskode) støtter ikke Pi 5s I/O-chip.
- UART-navngivingen endres på Pi 5.
- Pi 5 tvinger Python 3-porten til å være ferdig først.
Å koble disse tre risikoene sammen er ikke verdt det. Behold en kjent-god baseline å jobbe/diffe mot.

## Konsekvenser
Alt steg-1-arbeid (konsoll-gjenoppretting, jog-fiks) og py3-porten gjøres på eksisterende Pi/board.
