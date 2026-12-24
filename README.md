<div align="center">

![iQOO Z10x Charge Boost banner](banner.png)

# ⚡ iQOO Z10x Charge Boost (I2404)

### 44W VFCS · 8000 mA native ceiling · Battery-first thermal policy · OriginOS 6

[![Device](https://img.shields.io/badge/Device-iQOO%20Z10x%20(I2404)-1f6feb?style=for-the-badge)](https://github.com/maloy20071008-cmd/i2404-charge-boost)
[![Platform](https://img.shields.io/badge/SoC-Dimensity%207300%20(MT6878)-0a7d8c?style=for-the-badge)](https://github.com/maloy20071008-cmd/i2404-charge-boost)
[![Root](https://img.shields.io/badge/Root-KernelSU%20%7C%20APatch%20%7C%20Magisk-2ea043?style=for-the-badge)](https://github.com/maloy20071008-cmd/i2404-charge-boost)
[![Version](https://img.shields.io/badge/Version-v5.8.5%20Battery%20Auto-ffb000?style=for-the-badge)](https://github.com/maloy20071008-cmd/i2404-charge-boost/releases/latest)
[![Play Integrity](https://img.shields.io/badge/System%20overlay-Zero%20mounts-30d158?style=for-the-badge)](https://github.com/maloy20071008-cmd/i2404-charge-boost)

</div>

**iQOO Z10x Charge Boost** is a KernelSU / APatch / Magisk module that unlocks and stabilizes the native **8000 mA** VFCS charging ceiling on the **iQOO Z10x Global (I2404 / PD2445F_EX / MediaTek Dimensity 7300 / MT6878 / OriginOS 6)** while keeping the battery pack below its thermal limit.

The module is **userspace-only**: it controls the existing `vfcs_class/fchg_fcc_ma` sysfs node and never modifies the device tree, kernel image, or system partitions. Its leading design rule is **battery first** — full speed below **44.5 °C**, one clean step to **6305 mA (~30 W)** at **44.5 °C**, and a stable return to **8000 mA** only after the pack cools to **40.0 °C**.

---

## 🔋 Battery-first thermal policy

| Guard | Trigger | Request | Release / notes |
|---|---|---|---|
| **Battery guard (normal limiter)** | Pack ≥ **44.5 °C** | **6305 mA** (~30 W) | Back to **8000 mA** after pack ≤ **40.0 °C** for **40 s** |
| **Battery guard (full speed)** | Pack < **44.5 °C** | **8000 mA** | Never requests above the DT ceiling |
| **Board guard (emergency only)** | **58.0 / 59.3 / 60.6 °C** | Staged step-down | Release / handback at **62.0 °C** |
| **Charger-IC guard (emergency only)** | Soft **58.0 °C**, hard **60.0 °C** | **6305 mA** / **4392 mA** | Release at **61.5 °C** |
| **USB-C guard** | **50.0 °C** | **6305 mA** | Guard clears at **48.0 °C**; hard handback at **54.0 °C** |
| **Hard backstop** | **45.0 °C** pack DT band | Firmware limit | Hardware protection remains in force |
| **Turbo Sprint** | Manual / Auto below 90 % | **8000 mA** | Releases at SOC > 95 %, pack ≥ 45 °C, or board ≥ 55 °C |

- **Auto is battery-first (v5.8.5):** Auto chooses Turbo Sprint while cool and selects Cool Cruise only at **SOC ≥ 90 %** or **battery ≥ 44.5 °C**. Shell, charger-IC, and board temperatures are emergency backstops only — they no longer derate Auto early while the pack is cool.
- **Cool Cruise release:** battery-only — exits when the pack is **≤ 40.0 °C**; SOC ≥ 90 % still holds it, and an unreadable pack sensor holds the current mode.
- **No sawtooth:** a single 8000 → 6305 mA step with a 40 s release hold replaces the old multi-tier ladder that flapped between ~17 W and ~26 W.
- **Spike rejection:** median-filtered pack temperature and single-sample spike rejection prevent a noisy sensor read from collapsing the request.

> [!WARNING]
> Root access is required. Charging remains subject to firmware policy, charger negotiation, cable quality, and ambient temperature. The module never raises the 8000 mA DT ceiling and keeps hardware/emergency thermal protections active, but you use it at your own risk.

---

## ✨ Features

- **Native 8000 mA request** through `/sys/class/vfcs_class/fchg_fcc_ma` with request-vs-readback diagnostics.
- **Sensor-led Auto mode:** Turbo Sprint below 90 % when cool; Cool Cruise at ≥ 90 % SOC or battery ≥ 44.5 °C.
- **Turbo Sprint:** one-tap full-current mode for a single session; clears on unplug so it never carries over.
- **Charge limits & stop SOC:** configurable 40–100 % stop threshold with clean handback to stock control.
- **Per-app bypass & bypass floor:** pause boosting for chosen apps or below a selected SOC.
- **Adapter-class learning & stable ramp:** learns the charger's capability conservatively and steps up through native current levels (`6305 → 7600 → 8000 mA`) only after stable protocol checks.
- **Protocol / VBUS sag recovery:** distinguishes protocol loss from sustained input-voltage sag and uses bounded 10 / 30 / 60 s cooldowns.
- **False-unplug protection (v5.8.2):** checks VBUS, USB present/online, and 1 s confirmation so charge-pump phase changes and 5 V ↔ 9 V/11 V handshakes never drop the request.
- **Freeze-proof supervision (v5.6.4):** daemon migrates itself into a writable, unfrozen cgroup; watchdog checks heartbeat and real liveness every 60 s.
- **Play Integrity clean layout (v5.7.0 / v5.8.3):** engine lives in `core/bin` with `skip_mount` (zero files over `/system`); debugfs is only touched inside a private mount namespace (`unshare -m` + `rprivate`), so nothing leaks into `/proc/1/mountinfo`.
- **Fast WebUI:** single-file control panel served from `webroot/`, atomic `status.json` cache, and `SIGUSR1` wake so saved settings apply immediately.
- **TempRoot helpers (v5.8.4):** manual `start_temproot.sh` / `stop_temproot.sh` for temp-root sessions, with stale lock/PID-reuse recovery.
- **Action button & diagnostics:** hardware-key Action menu, log export (`logdump.sh`), vote-log inspection, and live thermal/power path diagnosis.

---

## 📱 Hardware facts (I2404 / MT6878 / OriginOS 6)

| Item | Value |
|---|---|
| Device | iQOO Z10x Global (I2404 / PD2445F_EX) |
| SoC | MediaTek Dimensity 7300 (MT6878) |
| OS | OriginOS 6 |
| Control node | `/sys/class/vfcs_class/fchg_fcc_ma` |
| Device DT current ceiling | **8000 mA** |
| VBUS max / float voltage | 11000 mV / 4480 mV |
| Native current steps | 3187 / 4392 / 6305 / 7600 / 8000 mA |
| Module version | `3578-I2404-v5.8.5-batteryauto` (versionCode `36250`) |
| Module ID | `i2404_charge_boost` |

**Only for iQOO Z10x (I2404).** Do not flash on V2352A, V2507A, V2425A, or other vivo/iQOO models.

---

## 📦 Installation

1. Download the latest release zip: [`iQOO_Z10x_Charge_Boost_I2404_v5.8.5_BatteryAuto.zip`](https://github.com/maloy20071008-cmd/i2404-charge-boost/releases/latest/download/iQOO_Z10x_Charge_Boost_I2404_v5.8.5_BatteryAuto.zip).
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
└── changelog.md             # full version history
```

Release artifacts are attached to **GitHub Releases**. Source changes are tracked in Git; the module has no compiled binaries — `core/bin/vfcs_boost` is a readable shell script.

---

## 🧾 Recent changes — v5.8.5 Battery Auto

- Auto mode selects **Cool Cruise only for SOC ≥ 90 % or battery ≥ 44.5 °C**. Shell (48 / 47.5 °C), charger-IC (52 / 51.5 °C), board (50 / 49 °C), and rapid-rise trend no longer trigger Cool Cruise or pin it during cooldown.
- Auto Cool Cruise release is **battery-only**: it exits once the pack is at or below **40.0 °C** (matching the battery-guard release floor); SOC ≥ 90 % still holds it, and an unreadable pack temperature holds the mode.
- Removed the early 54.0 / 55.2 / 56.2 / 57.2 / 58.2 °C board voter tiers from Auto-Sprint / Auto-Balanced and Turbo Sprint; the saved 58–62 °C emergency tiers and the 44.5 °C battery guard are the active limiters.
- Disabled the thermal-slope Auto trigger so a fast rise on shell/IC/board cannot select Cool Cruise while the pack is still below 44.5 °C.
- **Battery guard unchanged:** 8000 mA below 44.5 °C, one-step 6305 mA at 44.5 °C, release at 40.0 °C after 40 s; 45 °C hard ceiling and emergency board/IC guards unchanged.
- Retained: TempRoot helpers, false-unplug guards, debugfs namespace isolation, status cache refresh, SIGUSR1 wake, and watchdog fixes.

**Verified on I2404:** at 43.9 °C pack Auto held `auto_sprint` and the node at 8000 mA; at 44.5 °C it transitioned to `auto_bal reason=battery_warm` and the battery guard stepped to 6305 mA; after cooldown to 40.0 °C it returned to Auto Sprint; at SOC 90 % it cleanly entered Cool Cruise.

Older versions (v5.8.4 TempRoot, v5.8.3 Hardened, v5.8.2 Plug Guard, v5.8.1 Battery-First, v5.8.0 Pack Hysteresis, v5.7.0 Integrity Layout, and the full v5.4–v5.6 series) are documented in [`changelog.md`](changelog.md).

---

## 🙏 Credits

- **Upstream lineage:** ported and adapted from the iQOO Charge Boost engine lineage (Base: **V2507A v3578**).
- **Upstream hardening reference:** `huyzxr/v2352a-charge-boost-vi` — private mount namespace isolation, atomic status cache refresh, `SIGUSR1` wake, and false-unplug fixes adapted for I2404.
- **I2404 native adaptation:** battery-first thermal policy, vfcs_class direct control, freeze-proof supervision, TempRoot helpers, and WebUI adjustments built and validated for the iQOO Z10x (I2404).

---

## ⚠️ Disclaimer

This is an unofficial community module. It is not affiliated with or endorsed by vivo / iQOO. Rooting and modifying charging behavior carry risk; the authors provide no warranty and accept no liability for device damage, battery degradation, or data loss. Always verify thermal behavior on your own device and stop using the module if temperatures or charging behavior look abnormal.
