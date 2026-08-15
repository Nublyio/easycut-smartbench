# SmartBench Fork — Context Handoff

> Kilde: chat-handoff fra eier (Kjetil) skrevet med Claude tidligere. Lagt inn uendret som
> primær kontekst-kilde for en agent som starter uten forhistorie. `CLAUDE.md` og `brain/`
> destillerer og opererer på dette; ved tvil er dette dokumentet fasit på det historiske grunnlaget.

---
## 1. Situation
- Hardware: Yeti Tool **SmartBench** CNC (owner-operated, not commercial).
- Yeti Tool went bankrupt. Trend acquired the assets. **No software updates are coming.**
- All Yeti repos are public and **GPL-3.0**, so forking, modifying and running our own
  build is explicitly permitted.
- Forks now live under the GitHub org **Nublyio**. Goal: self-maintain the software
  stack indefinitely, then improve it.
- Trademarks ("Yeti", "SmartBench", "EasyCut") are *not* covered by GPL. If anything is
  ever published or distributed, it must be rebranded. Private use is unrestricted.

## 2. Repos
| Repo | What it is |
|---|---|
| `easycut-smartbench` | The console UI application. **Primary repo.** Python 2.7 + Kivy 1.10.1, code under `src/asmcnc/` |
| `console-raspi3b-plus-platform` | Raspberry Pi image build: Raspbian, systemd autostart, silent boot, Ansible update flow |
| `grbl-Mega` | YetiGrbl — the grbl fork running on the machine's control board (ATmega2560). Branches worth keeping: `YetiTool`, `SB2`, `SB2SingleXZ`, `SmartBench2-dev`, `Mega1280`, `WDT`, `edge` |
| `optiboot` | AVR bootloader for the control board. Needed to flash firmware |
| `flurry` | Yeti's *server-side* telemetry receiver (`src/rabbit_receiver.py`). Reference only — the hosted service is gone |
| `yeti-ftp-client` | C#/.NET, file/update transfer. Peripheral |
| `smartbench-version-manager` | Three text files defining valid app/platform version pairs, incl. `platform-software-matrix.txt` |

`smartbench-firmware-artefacts` exists but is **empty** — one commit, LICENSE + README only.
Firmware must be compiled from `grbl-Mega` source.

## 3. Physical / platform facts
- Console: **Raspberry Pi 3B+**, Raspbian Stretch era image. Staying on this board
  (a Pi 5 move was considered and dropped — see §7).
- Control board: **ATmega2560** running YetiGrbl, connected over **GPIO UART at
  `/dev/ttyAMA0`**, not USB. `serial_connection.py` probes both `ttyUSB*` and `ttyAMA*`.
- Firmware flashing (as done by the production code):
  ```
  avrdude -patmega2560 -cwiring -P/dev/ttyAMA0 -b115200 -D -Uflash:w:GRBL*.hex:i
  ```
  Hex naming: `GRBL1_*`, `GRBL2_*_4`, `GRBL2_*_5` — the variant depends on the stepper
  driver revision of the board.
- **Machine serial number is grbl setting `$50`**, stored in the control board's EEPROM.
  The last two digits encode the product code, which determines which features the UI
  enables. It is machine identification, not a licence. A replacement board ships with
  `$50 = 0` → product code `UNKNOWN` → UI misbehaves until it is set.

## 4. Current fault state
Two independent problems. Do not conflate them.

**a) Hardware:** spindle and the spindle control PCB are faulty and need replacing.
Not yet done; parts availability from Trend is uncertain. All software work below is
possible without this being fixed.

**b) Console won't reach the menu:** it stops on the **"incorrect shutdown"** warning
screen. The button is visible; pressing it appears to do nothing.
Root cause analysis so far:
- The screen appears because `correct_shutdown` in `src/config.txt` is `False`. That flag
  is only set `True` on a clean shutdown from the lobby. The machine never reaches the
  lobby → never shuts down cleanly → the screen returns every boot. Self-sustaining loop.
- The button handler itself is trivial: it calls `next_in_sequence()`, no guards, no
  waits. So the hang is **not** application logic.
- The console's touchscreen was replaced by the owner some time ago (it worked after
  that). This is the **first screen in the boot flow that requires a touch at all** —
  everything before it advances on a timer. Prime suspect: touch input configuration.

**Untested diagnostic steps** (owner will run these; results not yet known):
1. Set `correct_shutdown=True` in `/home/pi/easycut-smartbench/src/config.txt` via the SD
   card → should skip the screen entirely on next boot.
2. If it then hangs on the *next* screen (safety warning, also needs a press) → touch is
   dead. Confirm with a USB mouse.
3. If touch is the fault: check the display overlay in `/boot/config.txt` and the
   `[input]` section of `~/.kivy/config.ini`; verify the device with `evtest` and
   `/proc/bus/input/devices`.

**Take a full `dd` image of the working SD card before touching anything.**

## 5. Known bugs found by code reading

### 5.1 Jog runaway (priority 1 — safety relevant)
In `asmcnc/skavaUI/widget_z_move_nudge.py` (and the sibling XY/move widgets):
- `on_press` → `jog_z()`; in `free` mode this issues a jog **to the axis limit**.
- `on_release` → `quit_jog_z()`, which is the only thing that sends grbl's realtime
  jog-cancel `0x85` (`router_machine.quit_jog()`).
If the release event is lost or coalesced — which happens with rapid repeated taps on a
touchscreen — the cancel is never sent and the axis keeps travelling to the limit. The
owner has reproduced this in practice: the machine behaves as if the button were held.
Aggravating factor: `quit_jog_z()` only sends the cancel when `jogMode` is `free` or
`job`, and it re-reads `jogMode` from another screen at release time. If the mode changed
between press and release, the cancel is skipped entirely while a free jog is running.

Fix direction:
- Send `quit_jog()` unconditionally on release (a redundant `0x85` is harmless).
- Capture the jog mode at press time and use that captured value at release.
- Add a watchdog: a free jog with no release within a few hundred ms auto-cancels.
- Debounce so press/release pairs cannot overlap.

### 5.2 Startup hang with no controller connection
`apps/start_up_sequence/screens/screen_starting_smartbench.py`: `on_enter` only schedules
the transition to the next screen **if** `self.m.s.is_connected()`. On a Pi, with no serial
connection, nothing is scheduled at all and the console sits there permanently. On
`win32`/`darwin` it advances regardless. Add a timeout fallback so the UI always reaches
the lobby.

### 5.3 Resolution special case
`main.py` reads the actual screen resolution at startup and configures Kivy accordingly
(comments reference both `800x480` and `1280x800`), but line ~174 has a hardcoded
`Window.height if Window.height == 480 else Window.height - 32`. Clean this up before any
screen swap.

## 6. Testing without the machine
Both levels are supported by the existing code:
1. **UI only, on a desktop.** `main.py` branches on `sys.platform`; on `darwin`/`win32` it
   skips the Pi-specific config check, Ansible and autostart, and the startup sequence
   advances without a controller. Good enough for all UI and MQTT work.
2. **Virtual hardware.** Flash YetiGrbl to a bare Arduino Mega 2560 and point the console
   at it (`Cmport` is hardcoded near the top of `main.py`, currently `'COM3'`). This gives
   a real grbl that responds — required for validating any protocol change.
   Caveats from the upstream README: without limit switches homing fails and parts of the
   app can crash; **never run virtual mode with the real machine connected.**

Python 2.7 + Kivy 1.10.1 will not install cleanly on current macOS. Use a Docker image
with an old base instead — it also gives a reproducible environment for comparing the
py2 and py3 builds side by side later.

## 7. Planned work, in order
1. **Recover the console** — flag fix, then touch diagnosis (§4).
2. **Jog runaway fix** (§5.1). Small, self-contained, testable against an Arduino.
   Good first PR.
3. **MQTT → Home Assistant** (§8). Isolated from machine control, low risk.
4. **Python 3 / Kivy 2 port.** Do this on the *existing* Pi, where a known-good baseline
   exists to compare against.
5. **Screen swap** — target 1280x800 10.1", HDMI + USB touch (the old Raspbian image
   makes new DSI panels risky). The codebase already uses `app.get_scaled_sp()` /
   `get_scaled_tuple()` throughout, so scaling is largely handled.
6. **UI redesign.** Last, once everything underneath is stable.

Deferred, deliberately: moving to a Raspberry Pi 5. `pigpio` (used in
`asmcnc/comms/router_machine.py`, not just production code) does not support the Pi 5's
I/O chip, the UART naming changes, and a Pi 5 forces the Python 3 port to be complete
first. Not worth coupling those risks.

Also deferred: consolidating repos. `easycut-smartbench` + `console-raspi3b-plus-platform`
+ `smartbench-version-manager` logically belong together (the version matrix exists purely
*because* they are separate). `grbl-Mega` and `optiboot` must stay separate — they are
forks of upstream projects and merging them would forfeit upstream merges. If done later:
use `git subtree` to preserve history, and only after the machine is running, since the
console resolves version info over the network at boot using these paths.

## 8. Telemetry → Home Assistant
Yeti's browser status page was **cloud-hosted and is gone**. It cannot be restored. But the
data source is entirely local and already implemented.
- `asmcnc/comms/smartbench_flurry_database_connection.py` publishes over AMQP (`pika`) to
  a hardcoded host, `sm-receiver.yetitool.com`. One line.
- Full payload is sent every ~10 s while the machine is not idle; when idle only a
  keepalive goes out.
- Payload fields already include: `status`, `file_name`, `job_time`, `gcode_line`,
  `job_percent`, `overload_peak`, machine name/location, plus countdowns to next Z
  lubrication, spindle brush change and calibration.
- `flurry/src/rabbit_receiver.py` shows the intended consumer side — useful reference.

Plan:
- Leave `generate_full_payload_data()` untouched; replace only the publish call with
  `paho-mqtt` (pin a Python 2.7 compatible release, i.e. 1.5.1).
- Disable the pika connection, otherwise it retries against a dead host forever.
- Use Home Assistant MQTT discovery: one retained message per sensor to
  `homeassistant/sensor/<id>/config` with `state_topic` + `value_template`. No YAML needed.
- Set an LWT availability topic so HA shows *unavailable* instead of freezing on the last
  value.
- Change the loop to send the full payload even when idle, so values stay fresh.

A mobile app on top of this is a later goal; MQTT/HA first proves the pipeline end to end.

## 9. Rules for the agent
- **This software drives a machine with a spindle and a moving gantry.** Motion, jog,
  homing and protocol code is safety-critical. Never assume a change is cosmetic.
- Any change touching `serial_connection.py` or `yeti_grbl_protocol` must be validated
  against an Arduino Mega running grbl **before** it goes near the real machine. This is
  the main hazard in the Python 3 port: in py2 `str` is bytes, in py3 it is not, and this
  code does byte-level packing and CRC.
- Do not modify anything under `asmcnc/production/` unless explicitly asked — that code
  flashes firmware and drives factory QC jigs.
- Preserve GPL-3.0 headers and upstream copyright notices.
- Keep `upstream` as a remote on every fork, so any future Trend release can be diffed.
- Prefer small, reviewable commits on topic branches. One concern per branch.
