# Changelog

Full version history for **iQOO Z10x Charge Boost (I2404)**.


## Hardware Facts (I2404 / MT6878 / OriginOS 6)

- Device DT current ceiling: 8000mA; VBUS max 11000mV; float voltage 4480mV.
- Native current steps: 3187 / 4392 / 6305 / 7600 / 8000mA.


## Safety

Userspace sysfs control only. Thermal and protocol guards remain enabled by default. The module does not alter the device tree or kernel image; actual charging remains subject to system policy and charger negotiation.


## v5.8.14 Guard Fix

- **Fixes Node 0 mA / stock-only charging regression from v5.8.12–v5.8.13:** restores the Smart Guard threshold block (`BAL_*`, `CHG_IC_SOFT/HARD/RELEASE`, `SHELL_*`) accidentally dropped by the v5.8.12 zero-fork refactor. With `CHG_IC_RELEASE` empty, the device shell evaluated `[ tiC -ge "" ]` as true, so the daemon returned `rc=3` / `Overheat released(stock)` even at ~30–35 °C, released the node to stock (`0 mA`, ~17–21 W), and never injected `DCHG_FCC`.
- **Live verified after fix:** node ramped `0 → 6305 → 7600 → 8000 mA`, input `36.9 W` (`9.29 V / 3971 mA`), battery `+7.46 A` at SOC 27% / battery 36.8 °C, with `health` reporting `ERR_BYTES=0` and Charge Cool Mode preserved across the restart.
- **Hardening:** charger-IC release/soft/hard, USB-C, shell, and Balanced/Auto-Balanced threshold checks now require non-empty values so a missing constant cannot fail open.
- **Safety unchanged:** 8000 mA DT ceiling, 44.5 °C → 6305 mA step, 44.0 °C/40 s release with the rapid-relapse ≤ 43.5 °C/60 s hold, 45.0 °C hard ceiling, Auto limit-following fast band, and emergency board/IC/USB-C guards.
- **UI/installer branding:** bumped to v5.8.14 Guard Fix in module metadata, installer output, and all four WebUI languages (vi/en/ru/zh).


## v5.4.1

- Saves a learned higher adapter-class step only after the request remains successfully applied for 30 seconds.


## v5.4.3 Peak Request

- Upgrades legacy 6305mA profile defaults to the calibrated 8000mA device ceiling. Auto requests Turbo Sprint below 90% when cool; Cool Cruise starts at 90% or earlier when thermal conditions call for it.
- Adds mode-reason reporting, transition logs, and clearer separation of module request/readback, measured power, and historical kernel-vote diagnostics.
- Adds session thermal-trend detection and coarse adapter-class learning. A learned cap only constrains requests and is probed upward one native step after 120 seconds of stable protocol; a successful higher step is saved after a 30-second hold.
- Initial recovery ramp required three stable checks per native step; v5.4.4 reduced this to two.


## v5.5.0 Error-Aware Recovery

- Distinguishes protocol loss from sustained VBUS sag in recovery diagnostics. Repeated incidents trigger bounded 10/30/60-second cooldowns; the incident count clears after two stable minutes.


## v5.5.1 Stability Update

- Fixes the thermal trend sampling window so it evaluates across actual 8–20-second intervals.
- Thermal recovery steps down one tier after readings remain 1.5°C below that tier's threshold for the configured hold. Renewed heat cancels recovery; protective step-up remains immediate.
- Labels adapter-input measurements as Input Power in the WebUI.


## v5.5.2 Tidy Build

- Consolidates historical release notes and updates stale WebUI version labels. Charging behavior is unchanged from v5.5.1.


## v5.5.3 Path Trace

- Adds live VBUS/IBUS and battery-side current/power telemetry to the diagnostic card.
- Classifies likely thermal, charge-limit, high-voltage taper, missing-request, or downstream negotiation/voter limits without claiming an unverified cause.
- Does not change current requests, thermal thresholds, or recovery behavior.


## v5.5.4 Stable Path Adaptation

- Uses a rolling 3-sample median of VBUS/IBUS for the sag guard, filtering brief input telemetry spikes before reacting.
- Adapter learning promotion now requires the existing 30-second probe hold plus three consecutive live samples with input and battery current present and at least 75% of their probe-start values; thermal activity or a VBUS drop prevents promotion.
- These checks only delay upward learning when evidence is weak; they do not lower the device ceiling or bypass safety controls.


## v5.5.5 Consistent Ramp

- After the initial ramp, later upward request changes advance one native step only after three consecutive stable input/battery checks with no active thermal tier or voltage-sag event.
- Downward thermal/protocol safety responses remain immediate; the 8000mA ceiling and all existing caps are unchanged.


## v5.5.6 Battery 45C

- Moves module battery-temperature derating onset from 40.5C to 45.0C, with staged caps at 46.0C and 47.0C and custom-control handoff at 48.0C.
- Aligns Auto/Cool Cruise, thermal trend eligibility, and Turbo Sprint battery triggers with 45.0C. Board, charger IC, USB-C, protocol, and OEM thermal protections remain active.


## v5.8.13 Steady Cool

- **Charge Cool Mode survives same-boot restarts while charging:** the state file now records the kernel boot ID. If the daemon or service restarts while the charger is still online in the same boot, the applied brightness, mobile-data and hotspot state is kept instead of being restored and re-applied ~50 s later. Previous-boot state, unplug, pause, stop, restore, Stock and uninstall still restore the original settings.
- **No false hung-daemon restarts:** the watchdog now actually uses the intended **120 s** heartbeat staleness threshold via two alternating 60 s mark files (zero-fork), instead of requiring a beat in the previous 60 s window. The daemon also beats between blocking Cool Mode commands. This prevents a slow sample/Cool Mode command from causing a false “heartbeat stalled” SIGKILL, duplicate-daemon sweep and restart churn.
- **CN variant detection broadened:** match Global `I2404` / `PD2445F*` first, then CN `V2445*` / `PD2445*` (`V2445EA`, `PD2445`, `PD2445MA` CN OTA props) as `cn_v2445a`; unknown models still fall back to `unknown`. No CN-specific current calibration is added.
- **Safety unchanged:** 8000 mA DT ceiling, 44.5 °C → 6305 mA step, 44.0 °C/40 s release with the v5.8.12 rapid-relapse ≤ 43.5 °C/60 s hold, 45.0 °C hard ceiling, Auto limit-following fast band, and emergency board/IC/USB-C guards.
- **UI/translations:** branding bumped to v5.8.13 Steady Cool in all four languages (vi/en/ru/zh).


## v5.8.12 Stable Guard

- Stops **8000 ↔ 6305 mA sawtooth**: if the pack re-crosses the 44.5 °C guard within 300 s of a release, the guard stays on the 6305 mA step and requires a deeper cool-down (**≤ 43.5 °C held for 60 s**) before returning to 8000 mA.
- Battery guard now runs before Auto mode selection; Auto, mode reason, and live JSON effective mode all derive from the persisted guard tier and active charge limit, so daemon and WebUI stay in sync during cool-down.
- Health output is quiet on stderr, skips repeated static DT/aging/device probes, and the hot path avoids extra subshell forks (substantially lower daemon CPU).
- Charging limits and safety policy are unchanged: 8000 mA DT ceiling, 44.5 °C → 6305 mA trigger, 44.0 °C/40 s release with the rapid-relapse deep cool-down, 45.0 °C hard ceiling, Auto fast band to 10 % below the limit, and emergency board/IC/USB-C guards.


## v5.8.11 CN Compat

- Adds **iQOO Z10x variant detection**: Global `I2404` (`PD2445F_EX`) is native, China `V2445A` (`PD2445M`) is marked **community-tested**, and unknown models are flagged as unverified.
- Exposes `model` and `variant` in live JSON `dev` and health output (`device_model`, `device_variant`); the WebUI device card now reflects the detected variant and shows a Community badge for V2445A.
- Documents the CN **V2445A on OriginOS 5** community report (~7000 mA reached on the same MT6878 `vfcs_class/fchg_fcc_ma` path).
- No charging logic or safety-limit changes: 8000 mA DT ceiling, 44.5 °C/44.0 °C battery guard, 45 °C hard ceiling, Auto band, and emergency guards are identical.
- Branding bumped to v5.8.11 CN Compat.


## v5.8.10 Auto Cool

- Charge Cool Mode now arms **automatically at the start of every charge session** (no WebUI tap required).
- The WebUI button still turns it off for the current session; that opt-out is session-only and resets on unplug or boot.
- On unplug, session reset, `cool_restore`, stop/restore, and boot, the original brightness, mobile-data state, and hotspot are restored.
- Charging behavior and all thermal/current limits are unchanged; version branding bumped to v5.8.10 Auto Cool.


## v5.8.9 Cool Mode

- Adds **Charge Cool Mode**: optional, default-off, per-session heat-reduction toggle in the WebUI. While charging it lowers screen brightness (saves/restores brightness and auto-brightness mode), pauses mobile data, pauses the Wi-Fi hotspot (restarts it from the saved SoftAp config), and drops cached background apps once (`am kill-all`).
- All changes are reversible: original brightness, mobile-data state, and hotspot are restored when turned off, when the charger is unplugged, on daemon stop/pause, and on boot recovery.
- Charging behavior is unchanged: 8000mA ceiling, 44.5C/44.0C battery guard, 45C hard ceiling, Auto fast band, and emergency guards remain identical. Charge Cool Mode only reduces phone heat so the pack reaches the guard later.
- WebUI adds the Charge Cool Mode button and note in all four languages (en/vi/ru/zh); version branding bumped to v5.8.9 Cool Mode.


## v5.8.8 Limit Band

- Auto fast-charge band now follows the active charge limit: Turbo Sprint (8000mA) runs until 10% below the limit (limit 90% -> fast to 80%, limit 100% -> fast to 90%; 85% -> 75%, 95% -> 85%, 80% -> 70%).
- Cool Cruise (6305mA) now applies in the final 10% before the charge limit, capped through AUTOBAL_CAP_MA and the voter/current ceilings. Previously Auto-Balanced kept 8000mA, so the cool-cruise state did not actually reduce the request.
- Battery-first guard unchanged: 8000mA below 44.5C, 6305mA at 44.5C, release at 44.0C after 40s, 45.0C hard ceiling, 8000mA DT ceiling, emergency board/IC/USB-C guards.
- WebUI Auto description, mode reasons, and thermNote updated in all four languages; version branding bumped to v5.8.8 Limit Band.

## v5.8.7 44C Release

- Battery guard release floor raised from **40.0C to 44.0C** (same 40s stable hold and 0.2C sensor-noise tolerance). Once the pack has stepped to 6305mA at 44.5C and cools back to 44.0C, the request returns to 8000mA instead of staying latched at ~30W all the way down to 40.0C (which is effectively unreachable while charging, since the pack cools only ~0.1C/min).
- The 44.5C step is retained: the firmware DT band at 45.0C drops to ~3187mA (~13W), so stepping 0.5C early keeps control at 6305mA and prevents the pack from touching 45.0C. The guard now only holds 6305mA in the 44.0-44.5C band.
- Auto Cool Cruise release follows the same battery-only 44.0C floor.
- WebUI thermNote text in all four languages updated to show the 44.0C release; version branding bumped to v5.8.7 Fast Release.
- No other engine changes: 8000mA DT ceiling, 45.0C hard ceiling, emergency board/IC/USB-C guards, TempRoot helpers, and v5.8.6 WebUI features remain.


## v5.8.6 Liquid Glass

UI-only release: the charging engine, thermal thresholds, and current limits are identical to v5.8.5.

- New iOS 18 "Liquid Glass" WebUI layer for light, dark, and auto themes, with the theme persisted locally and a header toggle that cycles auto/dark/light.
- 4-language interface: Vietnamese (Tiếng Việt), English, Russian (Русский), and Simplified Chinese (简体中文). Every static label and dynamic status/diagnostic string is translated, including inactive reasons, voter reasons, health/CPU reason lines, Android battery status, diagnostic placeholders, and the session chart placeholder.
- Header language button opens an action sheet; the Advanced page gains a Language card at the top. Language persists locally, honors a `?lang=` URL override, and defaults to English when the browser language is unsupported.
- iOS-style header actions, frosted floating bottom navigation, grouped glass cards, and updated v5.8.6 Liquid Glass branding across the title, engine header, footer, and banner alt text.
- Fixes the "Read recent DCHG_FCC log" button (its inline handler could not reach the IIFE-scoped function).
- Preview mode outside KernelSU now shows a clear preview notice and Standby state instead of a module script error; the session chart placeholder re-translates immediately on language switch.
- No engine changes: 8000mA DT ceiling, 44.5C -> 6305mA / 40.0C release battery guard, emergency board/IC backstops, TempRoot helpers, and all v5.8.5 behavior remain unchanged.


## v5.8.5 Battery-First Auto

- Auto mode now selects Cool Cruise only for SOC >= 90% or battery >= 44.5C. Shell (48/47.5C), charger-IC (52/51.5C), board (50/49C) and rapid-rise trend no longer trigger Cool Cruise or pin it during cooldown.
- Auto Cool Cruise release is battery-only: it exits once the pack is at or below 40.0C (matching the battery-guard release floor) or if the pack temperature is unreadable. SOC >= 90% still holds it.
- Removed the early 54.0/55.2/56.2/57.2/58.2C board voter tiers from Auto-Sprint/Auto-Balanced and Turbo Sprint; the saved 58-62C emergency tiers and the 44.5C battery guard are the active limiters.
- Disabled the thermal-slope Auto trigger so a fast rise on shell/IC/board cannot select Cool Cruise while the pack is still below 44.5C.
- Battery guard unchanged: 8000mA below 44.5C, one-step 6305mA at 44.5C, release at 40.0C after 40s; 45C hard ceiling and emergency board/IC guards unchanged.
- TempRoot helpers, false-unplug guards, debugfs namespace isolation, status cache refresh, SIGUSR1 wake, and watchdog fixes retained.


## v5.8.4 TempRoot

- Adds start_temproot.sh and stop_temproot.sh adapted for I2404, for temp-root sessions where KernelSU boot service auto-start is unavailable.
  * start_temproot.sh: checks uid=0 and fchg_fcc_ma, drops a stale service lock whose PID no longer belongs to service.sh, launches service.sh in the background, waits for the daemon, and prints status.
  * stop_temproot.sh: stops the watchdog and daemon, releases fchg_fcc_ma back to 0, and leaves no override latched.
- service.sh: take_svc_lock() now verifies the lock holder is actually service.sh via /proc/<pid>/cmdline, preventing a stale PID reused by another process from blocking startup after a reboot/temp-root session.
- Does not mount debugfs globally; private-namespace isolation remains. Charging policy, thermal thresholds, and current limits are unchanged from v5.8.3.


## v5.8.3 Hardened

- Private mount namespace for debugfs (from upstream v4.3.7): the engine re-execs itself under `unshare -m` when /sys/kernel/debug/pmic-votable is absent, and every debugfs mount goes through `_dbg_mount`, which makes /sys private before mounting. No debugfs mount can leak into the global namespace (/proc/1/mountinfo), protecting Play Integrity.
- getjson now rewrites status.json atomically on every call (from upstream v4.3.5), so the WebUI cache can never stay frozen at an old snapshot.
- SIGUSR1 daemon wake (from upstream v4.3.3): the main loop sleeps through an interruptible `sleep_wait`; the WebUI sends `kill -USR1 <daemon pid>` after a settings save so profile changes apply immediately instead of waiting out the 20s unplugged idle sleep. The 20s idle interval itself is unchanged (battery-friendly).
- Unchanged: 44.5C -> 6305mA / 40.0C release after 40s, emergency board/IC guards, 8000mA DT ceiling, 45C hardware backstop, false-unplug guards, watchdog fixes.


## v5.8.2 Plug Guard

- Backports four charging-stability fixes from the upstream v4.3.7 source; battery/thermal policy is byte-for-byte the v5.8.1 policy.
- False-unplug guard: read_online_fast() now checks usb/online, usb/present + VBUS >= 3.5V, and wireless/online before battery/status. A transient "Not charging" during a charge-pump phase change no longer looks like a cable pull (which released the node and slept 20s).
- 1s unplug confirmation: when the fast probe reports offline while a charge session was active, the daemon waits 1s and re-probes before releasing. FlashCharge 5V <-> 9V/11V handshake blips no longer drop the request.
- Charge-pump current-dip guard: in do_once(), a battery current below IBAT_MIN while online=1 is no longer treated as "not charging" if input power >= 3W or cms_class/fastchg_current_now >= 300mA. Prevents a false rc=4 handback during pump phase transitions.
- Plugged retry interval: rc=4 while ONLINE_FAST=1 retries in 2s instead of sleeping the 20s unplugged idle interval.
- service.sh watchdog fix: daemon_alive() no longer treats `read` EOF on NUL-separated /proc/<pid>/cmdline as "daemon dead". Previously the watchdog logged "daemon not running, restarting" and spawned `vfcs_boost start` ("Already running") every 60s even while the daemon was healthy.
- Unchanged: 44.5C -> 6305mA / 40.0C release after 40s, emergency board 58.0/59.3/60.6C, charger-IC 58.0/60.0C, 8000mA DT ceiling, 45.0C hardware backstop, 55C/0mA cutoff, spike rejection, release/pre-emption logic.


## v5.8.1 Battery-First

- Makes the 44.5C battery guard the only normal current limiter. The board thermal envelope moves from 55.0/56.3/57.6C (release 59.0C) to 58.0/59.3/60.6C (release 62.0C), and the charger-IC guard moves from 56.0/58.0C (release 59.5C) to 58.0/60.0C (release 61.5C).
- Those guards still step to 6305mA (~30W) and then 4392mA if the board/IC actually reaches the emergency tier, but they no longer fire while the pack is still at 42-43C. The 44.5C battery step can now be reached in a real charge.
- Why: with the old 55/56.3C board and 56/58C IC thresholds, the earlier guards capped the node before the pack reached 44.5C, so the new pack hysteresis was effectively dormant. The old thresholds were tuned for a 43.0C pack limit; the user's new limit needs the extra headroom.
- Unchanged: 8000mA DT ceiling, 45.0C hardware DT band, 55C/0mA cutoff, VBUS/protocol guards, USB-C guard, shell comfort indicator, 40s hold, spike rejection, and the release/pre-emption logic.
- Validation at 80-86% SOC after the change: node held 8000mA, pack 40.8-41.5C, board 49.6-52.8C, charger IC 50.8-54.1C; no early board/IC step.


## v5.8.0 Pack Hysteresis

- Battery guard is now a single two-state thermostat: hold the full 8000mA request below 44.5C, step once to 6305mA (~30W input) at 44.5C, and hold that until the pack cools to 40.0C for 40s, then release straight back to 8000mA.
- Retires the 43.0/43.3/43.5/43.7/44.0C five-tier ladder and its 42.2-43.4C release band. The old ladder was flapping 6305<->4392mA every 1-2 minutes at 43.0-43.6C; the new single step removes that sawtooth and lets the pack use its full margin below the 45.0C hard limit.
- A persisted guard tier from an older build is migrated to the new single 6305mA tier on startup; no stale L3/L4 state can survive the update.
- The 45.0C hardware DT band remains the hard backstop. Board, charger-IC, USB-C, protocol, and OEM protections are unchanged.
- No change to the 8000mA ceiling, the 40s hold, spike rejection, or the release/pre-emption safety logic.


## v5.7.0 Integrity Layout

- Moves the engine from system/bin to core/bin and adds skip_mount, so the module installs zero files over /system. On this device /system/bin is a KernelSU tmpfs overlay and the module's vfcs_boost was mounted there; removing that entry removes the module's only system-visible footprint.
- All launchers resolve core/bin first and fall back to system/bin, so an in-place upgrade over v5.6.x keeps working before the reboot that clears the stale mount.
- Adds customize.sh to set permissions, drop a leftover system/ tree from the old layout, and print a recognisable install banner.
- No charging changes whatsoever: 8000mA DT ceiling, 43.0C battery guard onset, guard tier caps, 45C hard ceiling, Turbo Sprint behaviour, and the 40s hold are all byte-identical to v5.6.6.
- Verified on device before release: the guard unit suite still passes, and the module runs from core/bin without any /system entry.


## v5.6.6 Charge Stability

- Primes the battery guard from the live pack temperature when the daemon starts while a charge is already active (watchdog restart, module update, or manual restart). It no longer falls back to L0 and briefly requests 8000mA into a pack that is already at 43C. If the sensor is unreadable at startup, it keeps the persisted tier, or falls back to L2 (6305mA) when no tier was stored.
- Fixes startup session detection: last_online now starts from the real charger state, so a mid-charge daemon restart cannot trigger a false "new session" reset that cleared the guard and manual Turbo Sprint.
- Cool-down release now tolerates 0.2C of sensor noise above the release threshold instead of restarting the 40s hold, so 7600mA release happens on time without chasing a single noisy sample.
- An unreadable battery-temperature sample now holds the active guard tier and cap instead of silently releasing the guard.
- Unplug clears the persisted guard tier, so the WebUI does not show an active cap while unplugged and the next daemon start is clean.
- No change to the 45C ceiling, the 8000mA DT cap, the guard thresholds, or the 40s hold. v5.6.5 sprint/mode-reason fixes and v5.6.4 freeze-proof supervision remain.


## v5.6.5 Sprint Carryover Fix

- Manual Turbo Sprint no longer survives unplugging. The fast unplug path released the node but skipped v3_on_unplug(), so /data/adb/i2404_charge_boost.sprint stayed set and the next plug-in could start in Sprint mode.
- The fast path now runs v3_on_unplug() before sleeping (clears the sprint/fullonce/bypass one-shot flags and resets adapter/recovery state), and session_reset() also drops a leftover sprint flag for the daemon-started-unplugged case.
- Repaired v3_on_unplug()'s missing closing brace: v51_quiet_bg_heat() had been nested inside it, so the screen-off helper only existed after the first unplug of a boot. It is now defined at parse time.
- Unplug now also clears the cached mode reason, so the WebUI stops showing "Manual Turbo Sprint is selected" after the sprint flag has been cleared.
- No charging-curve changes: the v5.6.4 thermal envelope, battery guard, and cgroup self-healing are unchanged.
- 12-13 validation: 3->90% in 47m58s (5->90% 46m30s; 30->90% ~34m), peak input 38.1W, pack max 43.5C, board max 55.1C, no 6W floor or VBUS drops.


## v5.6.4 Freeze-Proof Supervisor

- Root cause of the silent 12-11 23:16 -> 12-12 14:43 log gap and the 44.8C pack spike: Android froze both the daemon and the watchdog inside the manager's app cgroup (cgroup.freeze=1, wchan=do_freezer_trap). kill -0 still returned success, so the watchdog treated a frozen daemon as alive; WebUI-triggered restarts landed back in the same freezable group.
- I2404 has no /sys/fs/cgroup/unfrozen. service.sh and vfcs_boost now choose the first writable, unfrozen cgroup from /unfrozen -> /system -> / (root), migrate at startup, re-check every loop, and move back on any drift. Both log only when they actually move.
- Watchdog health check no longer accepts "in an app cgroup" as healthy: path drift is corrected immediately, and freeze=1 still forces a restart.
- Full 30->90% session (2026-12-12, after the manual thaw): 41m37s, peak pack 43.3C, peak board/IC 56.3C, peak btb 61.8C, peak input 37.2W. From 62% to 90% the node held 8000mA for 38 samples, 7600mA for 27, 6305mA for 12; the only 4392mA steps were 16-60s call/charger-IC events. No 6W floor, no VBUS renegotiation, and the 90% handback released the node to 0.
- The daemon now migrates itself even when started from the WebUI/KernelSU manager, so a manual restart cannot leave it in a frozen group.


## v5.6.3 Fast & Cool

- Root cause of "charging really slow" at 20-45%: Auto-Balanced was entered by thermal hysteresis and then clamped the request to 6305mA, while the V3 voter cut it again to 3972-5107mA (~17-20W) at a board temperature of only 46.5C. Measured on 2026-12-11: the same pack held 7600mA at 40-42C, so the cap was far too conservative.
- Auto-Balanced no longer uses the low Balanced ceiling. It keeps the native 8000mA request and lets the battery guard (43.0C pack) and board guard decide when to step down.
- Board thermal envelope raised from 46.0/48.6/51.3/54.0C to 54.0/56.3/57.6/58.0C (warn/capA/capB/release). Charger-IC soft/hard raised from 52.0/55.0C to 56.0/58.0C. Hardware trip points are 119C; the pack remains the limiting sensor.
- Shell (skin) fast-charge entry raised from 46.0C to 48.0C; the shell guard no longer cancels upshifts on its own.
- Battery guard release hold raised from 20s to 40s, with wider recovery thresholds, so it stops flapping between 6305mA and 4392mA every minute near 43.3C.
- Measured result (2026-12-11): 8000mA held through 46-58% SOC (35-37W input) with the pack at 40.2-42.5C; at 59-62% the pack reached 43.0-43.3C and the guard settled at 7600/6305mA. No VBUS drops or charger renegotiation.


## v5.6.2 Guard Floor & Spike Fix

- Root cause of the recurring "charging collapses to ~6W": the battery guard's emergency tier requested 199mA, which the inject path clamps up to VOTE_FLOOR_MIN (1000mA). Measured at 1000mA the phone drew only ~6.6W input. The guard now floors at 1912mA (~8W) and the tier above at 3187mA (~13W), so it always keeps real charge current.
- Ignores a single wild battery-temperature sample. The v5.6.1 log showed one reading jump 33.1C -> 44.2C in 4s; that impossible spike slammed the guard from L0 to L5 and stalled the request. A rise of >=6.0C within 30s is now held for one round and accepted only if the next sample confirms it.
- Feeds the guard the same 3-sample median temperature the legacy state machine uses, so both ladders agree and neither reacts to one noisy read.
- Verified with a direct node sweep: 8000 / 7600 / 6305 / 4392 / 3187 / 1912 / 1000mA all stayed in "Charging" with the daemon stopped, so the charger is not rejecting low steps; the stall was the 1A floor plus the spike.


## v5.6.1 Speed & Stability

- Holds 8000mA until the battery reaches 43.0C. The guard now steps at 43.0 / 43.3 / 43.5 / 43.7 / 44.0C, keeping a full 1.0C margin below the 45.0C hard limit.
- Raises the Auto/Cool-Cruise board entry from 47.5C to 50.0C (release 49.0C), shell entry to 46.0C, and charger-IC entry to 52.0C. Board temperatures in the 46-48C range no longer pin the phone at 6305mA.
- Fixes the observed 6.2W drop around 45%: the old v5.5.6 Warn state requested 4392mA when the board crossed 45C, and the charger fell to ~6.5W. v5.6.0 raised the Warn cap to 7600mA; v5.6.1 moves the board threshold so the request stays at 8000mA during normal charging.
- WebUI status poll now also restarts a missing watchdog, not just a missing daemon.


## v5.6.0 Battery Guard

- Adds an independent battery-first guard that is applied after every SOC/mode/board/IC/USB/shell cap, so no other policy can push the request back over it.
- Escalates immediately in fixed current steps and recovers one tier at a time after a 20-second stable hold, so fast charging resumes after the pack cools.
- Auto/Cool-Cruise now resumes Turbo Sprint once the measured sources cool just below their entry thresholds (about 1C board hysteresis instead of 3C), instead of staying derated for the rest of the session. The battery guard remains the hard pack-temperature limiter.
- Detects a fast temperature rise (>=0.3C in 8-20s) and promotes one tier 0.3C before the next threshold. Promotion stops at that margin, so a sustained fast charge cannot ratchet several tiers ahead of the measured temperature.
- Fixes the no-op thermal fold: the installed profile uses the same 8000mA value in all five SOC segments, so folding one gear could never reduce current. The dedicated guard is value-independent, and the legacy Warn state now has an explicit 7600mA one-step cap.
- Fixes the daemon-death / latched-node mismatch: TERM/INT/HUP and normal exits now release fchg_fcc_ma, and the WebUI status poll auto-restarts a missing daemon (throttled), wakes a missing watchdog, or hands the node back if restart fails.
- Thermal/protocol release paths now really hand the MTK node back (vot_release could not clear fchg_fcc_ma), and a freshly started daemon releases any inherited non-zero request before re-engaging.
- Adds an explicit stop marker so a user-requested stop is not undone by the watchdog; start/resume/profile 1-2 clears it.
- Suppresses the per-poll getjson setup log spam (dev_class / aging / inject target) while keeping real daemon events.
- Board, charger IC, USB-C, protocol, and OEM thermal protections remain active.
