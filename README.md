<div align="center">

![iQOO Z10x Charge Boost banner](banner.png)

# ⚡ iQOO Z10x Charge Boost (I2404)

### 44W VFCS · 8000 mA native ceiling · Battery-first thermal policy · OriginOS 6

[![Device](https://img.shields.io/badge/Device-iQOO%20Z10x%20(I2404)-1f6feb?style=for-the-badge)](https://github.com/maloy20071008-cmd/i2404-charge-boost)
[![Platform](https://img.shields.io/badge/SoC-Dimensity%207300%20(MT6878)-0a7d8c?style=for-the-badge)](https://github.com/maloy20071008-cmd/i2404-charge-boost)
[![Root](https://img.shields.io/badge/Root-KernelSU%20%7C%20APatch%20%7C%20Magisk-2ea043?style=for-the-badge)](https://github.com/maloy20071008-cmd/i2404-charge-boost)
[![Version](https://img.shields.io/badge/Version-v5.8.14%20Guard%20Fix-ffb000?style=for-the-badge)](https://github.com/maloy20071008-cmd/i2404-charge-boost/releases/latest)
[![Play Integrity](https://img.shields.io/badge/System%20overlay-Zero%20mounts-30d158?style=for-the-badge)](https://github.com/maloy20071008-cmd/i2404-charge-boost)

</div>

**iQOO Z10x Charge Boost** is a KernelSU / APatch / Magisk module that unlocks and stabilizes the native **8000 mA** VFCS charging ceiling on the **iQOO Z10x Global (I2404 / PD2445F_EX / MediaTek Dimensity 7300 / MT6878 / OriginOS 6)** while keeping the battery pack below its thermal limit. The **iQOO Z10x China (V2445A / PD2445M / OriginOS 5)** is community-tested on the same MT6878 `vfcs_class` path.

The module is **userspace-only**: it controls the existing `vfcs_class/fchg_fcc_ma` sysfs node and never modifies the device tree, kernel image, or system partitions. Its leading design rule is **battery first** — full speed below **44.5 °C**, one clean step to **6305 mA (~30 W)** at **44.5 °C**, and a stable return to **8000 mA** once the pack cools to **44.0 °C**.

---

## 🔋 Battery-first thermal policy

| Guard | Trigger | Request | Release / notes |
|---|---|---|---|
| **Battery guard (normal limiter)** | Pack ≥ **44.5 °C** | **6305 mA** (~30 W) | Back to **8000 mA** after pack ≤ **44.0 °C** for **40 s**; after rapid re-trigger within 5 min, ≤ **43.5 °C** for **60 s** |
| **Battery guard (full speed)** | Pack < **44.5 °C** | **8000 mA** | Never requests above the DT ceiling |
| **Board guard (emergency only)** | **58.0 / 59.3 / 60.6 °C** | Staged step-down | Release / handback at **62.0 °C** |
| **Charger-IC guard (emergency only)** | Soft **58.0 °C**, hard **60.0 °C** | **6305 mA** / **4392 mA** | Release at **61.5 °C** |
| **USB-C guard** | **50.0 °C** | **6305 mA** | Guard clears at **48.0 °C**; hard handback at **54.0 °C** |
| **Hard backstop** | **45.0 °C** pack DT band | Firmware limit | Hardware protection remains in force |
| **Turbo Sprint** | Manual / Auto below limit-10 % | **8000 mA** | Releases at SOC > 95 %, pack ≥ 45 °C, or board ≥ 55 °C |

- **Auto is battery-first (v5.8.5) with limit-following fast band (v5.8.8):** Auto runs full **Turbo Sprint (8000 mA)** until **10 % below the active charge limit** (limit 90 % → fast to 80 %, limit 100 % → fast to 90 %), then **Cool Cruise (6305 mA)** for the final 10 %. Cool Cruise is also selected at **battery ≥ 44.5 °C**. Shell, charger-IC, and board temperatures are emergency backstops only.
- **Cool Cruise release:** battery-only — exits when the pack is **≤ 44.0 °C**; the final-10 % SOC band still holds it, and an unreadable pack sensor holds the current mode.
- **No sawtooth (v5.8.12):** a single 8000 → 6305 mA step with a 40 s release hold, plus a thermal-relapse latch — re-crossing 44.5 °C within 5 min of a release requires **≤ 43.5 °C held for 60 s** before returning to 8000 mA.
- **Spike rejection:** median-filtered pack temperature and single-sample spike rejection prevent a noisy sensor read from collapsing the request.

> [!WARNING]
> Root access is required. Charging remains subject to firmware policy, charger negotiation, cable quality, and ambient temperature. The module never raises the 8000 mA DT ceiling and keeps hardware/emergency thermal protections active, but you use it at your own risk.

---

## ✨ Features

- **Native 8000 mA request** through `/sys/class/vfcs_class/fchg_fcc_ma` with request-vs-readback diagnostics.
- **Sensor-led Auto mode:** Turbo Sprint until 10 % below the charge limit (90 % limit → fast to 80 %); Cool Cruise for the final 10 % or battery ≥ 44.5 °C.
- **Turbo Sprint:** one-tap full-current mode for a single session; clears on unplug so it never carries over.
- **Charge Cool Mode (v5.8.10 / v5.8.13):** automatic per-session mode that dims the screen, pauses mobile data and hotspot, and quiets background apps while charging; can be toggled off for the current session and restores everything on unplug. A same-boot daemon/service restart while charging preserves the applied state instead of flapping it off and on.
- **Charge limits & stop SOC:** configurable 40–100 % stop threshold with clean handback to stock control.
- **Per-app bypass & bypass floor:** pause boosting for chosen apps or below a selected SOC.
- **Adapter-class learning & stable ramp:** learns the charger's capability conservatively and steps up through native current levels (`6305 → 7600 → 8000 mA`) only after stable protocol checks.
- **Protocol / VBUS sag recovery:** distinguishes protocol loss from sustained input-voltage sag and uses bounded 10 / 30 / 60 s cooldowns.
- **False-unplug protection (v5.8.2):** checks VBUS, USB present/online, and 1 s confirmation so charge-pump phase changes and 5 V ↔ 9 V/11 V handshakes never drop the request.
- **Freeze-proof supervision (v5.6.4):** daemon migrates itself into a writable, unfrozen cgroup; watchdog checks heartbeat and real liveness every 60 s.
- **Play Integrity clean layout (v5.7.0 / v5.8.3):** engine lives in `core/bin` with `skip_mount` (zero files over `/system`); debugfs is only touched inside a private mount namespace (`unshare -m` + `rprivate`), so nothing leaks into `/proc/1/mountinfo`.
- **Liquid Glass WebUI (v5.8.6):** single-file control panel with iOS 18-inspired light/dark/auto themes and Vietnamese / English / Russian / Simplified Chinese UI, atomic `status.json` cache, and `SIGUSR1` wake so saved settings apply immediately.
- **TempRoot helpers (v5.8.4):** manual `start_temproot.sh` / `stop_temproot.sh` for temp-root sessions, with stale lock/PID-reuse recovery.
- **Action button & diagnostics:** hardware-key Action menu, log export (`logdump.sh`), vote-log inspection, and live thermal/power path diagnosis.
- **Variant detection (v5.8.11 / v5.8.13):** identifies Global I2404, China V2445 family / PD2445 project (community-tested), or unknown models in live JSON, health output, and the WebUI device card; Global is matched first.
- **Thermal-relapse latch & quiet health (v5.8.12):** prevents 8000 ↔ 6305 mA sawtooth with a deeper re-release cool-down, aligns Auto mode/reason/live JSON with the persisted guard tier, and cuts hot-path/health CPU with cached static probes and fewer subshell forks.
- **Restart hardening (v5.8.13):** Charge Cool Mode state is scoped to the current boot and preserved across same-boot daemon/service restarts while charging; the watchdog now uses its intended 120 s heartbeat staleness window so one slow sample cannot trigger a false hung-daemon kill.
- **Smart Guard fix (v5.8.14):** restores the Balanced / Charger-IC / Shell threshold definitions dropped in v5.8.12, fixing the Node 0 mA / stock-only ~17–21 W regression, and hardens threshold comparisons against empty values.

---

## 📱 Hardware facts (I2404 / MT6878 / OriginOS 6)

| Item | Value |
|---|---|
| Device | iQOO Z10x Global (I2404 / PD2445F_EX) |
| Community-tested variant | iQOO Z10x China (V2445A / PD2445M) — OriginOS 5 (Android 15), ~7000 mA reported |
| SoC | MediaTek Dimensity 7300 (MT6878) |
| OS | OriginOS 6 (Global) / OriginOS 5 (China) |
| Control node | `/sys/class/vfcs_class/fchg_fcc_ma` |
| Device DT current ceiling | **8000 mA** |
| VBUS max / float voltage | 11000 mV / 4480 mV |
| Native current steps | 3187 / 4392 / 6305 / 7600 / 8000 mA |
| Module version | `3578-I2404-v5.8.14-guardfix` (versionCode `36340`) |
| Module ID | `i2404_charge_boost` |

**Built for iQOO Z10x Global (I2404).** Community-tested on the China variant **iQOO Z10x V2445A (PD2445M) / OriginOS 5**, where the same `vfcs_class/fchg_fcc_ma` path reached ~7000 mA. CN users should keep the same 8000 mA ceiling and battery-first thermal policy; there is no CN-specific current calibration yet. Do not flash on V2352A, V2507A, V2425A, or other vivo/iQOO models.

---

## 📦 Installation

1. Download the latest release zip: [`iQOO_Z10x_Charge_Boost_I2404_v5.8.14_GuardFix.zip`](https://github.com/maloy20071008-cmd/i2404-charge-boost/releases/latest/download/iQOO_Z10x_Charge_Boost_I2404_v5.8.14_GuardFix.zip).
2. Open **KernelSU / KernelSU-Next / SukiSU / APatch / Magisk** → **Modules** → install the zip.
3. **Reboot** (recommended) or run the TempRoot start helper below.
4. Open the module **WebUI** or press the module **Action** button to select a profile. **Auto-Adaptive** is the recommended default.

> The module starts boosting according to the saved profile; if the profile is Stock (3), switch to **Auto-Adaptive**, **Aggressive**, or **Balanced** in the WebUI/Action menu.

### TempRoot / manual start & stop

For temp-root sessions where the KernelSU boot service is unavailable:

```sh
# Start daemon + watchdog (root shell)
su -c 'sh /data/adb/modules/i2404_charge_boost/start_temproot.sh'

# Stop everything and release the control node
su -c 'sh /data/adb/modules/i2404_charge_boost/stop_temproot.sh'
```

`start_temproot.sh` verifies uid 0 and the presence of `fchg_fcc_ma`, drops a stale service lock only when its PID is not a real `service.sh`, launches `service.sh`, waits for the daemon, and prints status. `stop_temproot.sh` stops the watchdog and daemon and returns `fchg_fcc_ma` to `0`. Neither script mounts debugfs globally or touches `/system`.

### Quick CLI

```sh
BOOST=/data/adb/modules/i2404_charge_boost/core/bin/vfcs_boost

su -c "sh $BOOST status"      # live status
su -c "sh $BOOST getjson"     # JSON snapshot (also refreshes status.json)
su -c "sh /data/adb/modules/i2404_charge_boost/logdump.sh"  # export diagnostics
```

---

## 🗂 Repository layout

The repository root **is** the module root, so the source can be inspected, forked, or zipped directly:

```text
.
├── module.prop              # module metadata (id, version, description)
├── customize.sh             # installer hook & permission setup
├── service.sh               # zero-fork watchdog and service supervision
├── core/bin/vfcs_boost      # main engine (plain /system/bin/sh, ~9k lines)
├── webroot/index.html       # WebUI (single-file HTML/CSS/JS)
├── webroot/banner.png       # WebUI banner
├── banner.png               # repository / module banner
├── action.sh                # hardware-key Action menu
├── start_temproot.sh        # TempRoot manual start helper
├── stop_temproot.sh         # TempRoot manual stop helper
├── logdump.sh               # diagnostic log exporter
├── uninstall.sh             # cleanup on uninstall
├── skip_mount               # prevents /system overlay
├── LICENSE                  # MIT license
└── changelog.md             # full version history
```

Release artifacts are attached to **GitHub Releases**. Source changes are tracked in Git; the module has no compiled binaries — `core/bin/vfcs_boost` is a readable shell script.

---

## 🧾 Recent changes — v5.8.14 Guard Fix

- **Node 0 mA / stock-only charging fixed:** v5.8.12's zero-fork refactor accidentally dropped the `BAL_*`, `CHG_IC_SOFT/HARD/RELEASE` and `SHELL_*` threshold definitions. The resulting empty `CHG_IC_RELEASE` made the device shell treat the charger-IC release test as true at every temperature, so the daemon returned `rc=3` / `Overheat released(stock)`, released the node to `0 mA`, and charging fell back to stock ~17–21 W. All thresholds are restored to the exact pre-removal values.
- **Verified live:** node ramps `0 → 6305 → 7600 → 8000 mA`, ~36.9 W input and +7.46 A battery at 27% SOC / 36.8 °C, with `health` clean and Charge Cool Mode preserved across the restart.
- **Fail-safe hardening:** charger-IC, USB-C, shell and Balanced/Auto-Balanced threshold checks now require non-empty values, so a missing constant cannot fail open.
- **Safety unchanged:** 8000 mA DT ceiling, 44.5 °C → 6305 mA / 44.0 °C release guard with rapid-relapse ≤ 43.5 °C/60 s hold, 45.0 °C hard ceiling, Auto limit-following fast band, and emergency board/IC/USB-C guards.
- **UI/translations:** branding bumped to v5.8.14 Guard Fix in all four languages (vi/en/ru/zh) and the installer output.

### Previous release — v5.8.13 Steady Cool

- **No Cool Mode flap on restart:** Charge Cool Mode state is tied to the current boot; a same-boot daemon or service restart while charging keeps brightness, mobile-data and hotspot changes applied. Boot from a prior session, unplug, pause, stop, restore, Stock and uninstall still restore everything.
- **Watchdog tolerance:** heartbeat staleness now uses the intended **120 s** threshold with alternating 60 s marks (zero-fork), and the daemon beats between slow Cool Mode commands, preventing a false “heartbeat stalled” kill/restart and duplicate-daemon sweep.
- **CN detection broadening:** Global `I2404` / `PD2445F*` is matched first; CN OTA props `V2445*` and the `PD2445` project (`V2445EA`, `PD2445`, `PD2445MA`) now classify as `cn_v2445a` (community-tested) instead of unknown.
- **Safety unchanged:** 8000 mA DT ceiling, 44.5 °C → 6305 mA / 44.0 °C release guard, 45.0 °C hard ceiling, Auto limit-following fast band, and emergency board/IC/USB-C guards.
- **UI/translations:** branding bumped to v5.8.13 Steady Cool in all four languages (vi/en/ru/zh).

### Previous release — v5.8.12 Stable Guard

- **Sawtooth latch:** if the pack re-enters the 44.5 °C guard within 300 s of a release, it stays on the 6305 mA step until it cools to **≤ 43.5 °C for 60 s**.
- **Guard/mode sync:** battery guard is evaluated before Auto selection; Auto mode, mode reason, and live JSON `effMode` follow the persisted guard tier and charge limit.
- **CPU & health:** quiet `health` stderr, cached static DT/aging/device probes, and no-fork hot-path helpers significantly lower daemon CPU.
- **Safety unchanged:** 8000 mA DT ceiling, 45.0 °C hard ceiling, 44.5 °C → 6305 mA step, Auto limit-following fast band, and emergency board/IC/USB-C guards.
- **UI/translations:** branding bumped to v5.8.12 Stable Guard in all four languages (vi/en/ru/zh).

### Previous release — v5.8.11 CN Compat

- **Variant detection:** identifies Global I2404, China V2445A (community-tested), or unknown models in live JSON, `health`, and the WebUI device card.
- **CN note:** documents the CN V2445A / OriginOS 5 community report (~7000 mA) and marks it community-tested; Global I2404 remains the native target.
- **Safety unchanged:** no changes to 8000 mA ceiling, 44.5 °C/44.0 °C battery guard, 45 °C hard ceiling, Auto band, or emergency guards.
- **UI/translations:** variant badge and device details in all four languages (vi/en/ru/zh).

### Previous release — v5.8.10 Auto Cool

- **Charge Cool Mode is now automatic:** it arms on every charge session without a tap; the WebUI button disables it for the current session only.
- **Safety unchanged:** brightness/data/hotspot restore on unplug, toggle off, stop/restore, and boot recovery; 8000 mA ceiling and thermal guards untouched.
- **UI/translations:** auto-on note and toast in all four languages (vi/en/ru/zh); branding bumped to v5.8.10 Auto Cool.

### Previous release — v5.8.9 Cool Mode

- **Charge Cool Mode:** optional, default-off WebUI toggle that lowers screen brightness, pauses mobile data and Wi-Fi hotspot, and drops cached background apps once while charging; everything is restored on off/unplug/boot.
- **Safety unchanged:** no change to 8000 mA ceiling, 44.5 °C/44.0 °C battery guard, 45 °C hard ceiling, Auto fast band, or emergency guards.
- **UI/translations:** Charge Cool Mode button, status note, and toast in all four languages (vi/en/ru/zh); branding bumped to v5.8.9 Cool Mode.

### Previous release — v5.8.8 Limit Band

- **Auto fast-charge band follows the active charge limit:** 8000 mA Turbo Sprint runs until 10 % below the limit — limit 90 % → fast to 80 %, limit 100 % → fast to 90 % (85 % → 75 %, 95 % → 85 %, 80 % → 70 %).
- **Cool Cruise runs in the final 10 %:** at the band end Auto switches to the 6305 mA (~30 W) Cool Cruise ceiling instead of waiting for hardcoded 90 % SOC.
- **Battery-first safety unchanged:** 44.5 °C → 6305 mA, release at 44.0 °C after 40 s, 45 °C hard ceiling, 8000 mA DT ceiling, and emergency board/IC/USB-C guards.
- **UI/translations:** Auto description, mode reasons, and thermNote updated in all four languages (vi/en/ru/zh); branding bumped to v5.8.8 Limit Band.

### Previous release — v5.8.7 44C Release

- Battery guard release floor raised from 40.0 °C to 44.0 °C (40 s hold / 0.2 °C noise tolerance); Auto Cool Cruise release follows the same floor.

### Previous release — v5.8.6 Liquid Glass (WebUI)

- iOS 18 Liquid Glass theme (auto/dark/light) and 4-language UI (vi/en/ru/zh); header language sheet + Advanced language card; full static/dynamic translation.
- UI-only: charging engine identical to v5.8.5. Fixed the vote-log button and preview notice; chart placeholder re-translates on language switch.

### Previous release — v5.8.5 Battery Auto

- Auto selects **Cool Cruise only for SOC ≥ 90 % or battery ≥ 44.5 °C**; Auto Cool Cruise release is battery-only at **≤ 44.0 °C** (was 40.0 °C before v5.8.7).
- Removed early shell/IC/board/trend Auto triggers; emergency board (58–62 °C) and charger-IC (58–61.5 °C) guards remain backstops only.
- Battery guard: 8000 mA below 44.5 °C, 6305 mA at 44.5 °C, release at 44.0 °C after 40 s; 45 °C hard ceiling.

Older versions (v5.8.4 TempRoot, v5.8.3 Hardened, v5.8.2 Plug Guard, v5.8.1 Battery-First, v5.8.0 Pack Hysteresis, v5.7.0 Integrity Layout, and the full v5.4–v5.6 series) are documented in [`changelog.md`](changelog.md).

---

## 🙏 Credits

- **Upstream lineage:** ported and adapted from the iQOO Charge Boost engine lineage (Base: **V2507A v3578**).
- **Upstream WebUI & hardening reference:** `huyzxr/v2352a-charge-boost-vi` — Liquid Glass visual layer and 4-language WebUI structure ported for I2404; private mount namespace isolation, atomic status cache refresh, `SIGUSR1` wake, and false-unplug fixes adapted for I2404.
- **I2404 native adaptation:** battery-first thermal policy, vfcs_class direct control, freeze-proof supervision, TempRoot helpers, and WebUI adjustments built and validated for the iQOO Z10x (I2404).

---

## 📄 License

MIT License — see [`LICENSE`](LICENSE). Copyright (c) 2026 maloy20071008-cmd.

---

## ⚠️ Disclaimer

This is an unofficial community module. It is not affiliated with or endorsed by vivo / iQOO. Rooting and modifying charging behavior carry risk; the authors provide no warranty and accept no liability for device damage, battery degradation, or data loss. Always verify thermal behavior on your own device and stop using the module if temperatures or charging behavior look abnormal.
