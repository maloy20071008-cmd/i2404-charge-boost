#!/system/bin/sh
# iQOO Z10x (I2404) Charge Boost - TempRoot / manual stop helper.
# Stops the watchdog and daemon, releases fchg_fcc_ma, and leaves no
# module override latched.

MODDIR=$(CDPATH= cd -- "$(dirname -- "$0")" 2>/dev/null && pwd)
[ -n "$MODDIR" ] || MODDIR="/data/adb/modules/i2404_charge_boost"
BOOST="$MODDIR/core/bin/vfcs_boost"
[ -x "$BOOST" ] || BOOST="$MODDIR/system/bin/vfcs_boost"

if [ "$(id -u 2>/dev/null)" != "0" ]; then
	echo "[ERR] Run as root (uid=0)"
	exit 1
fi

# Stop the watchdog only if the lock PID is really service.sh (PID reuse guard).
SVC_PID=""
read -r SVC_PID < /data/adb/i2404_charge_boost.lock/service/pid 2>/dev/null
case "$SVC_PID" in
	''|*[!0-9]*) ;;
	*)
		if kill -0 "$SVC_PID" 2>/dev/null; then
			_c=""
			IFS= read -r _c < "/proc/$SVC_PID/cmdline" 2>/dev/null || :
			case "$_c" in
				*service.sh*)
					kill "$SVC_PID" 2>/dev/null
					sleep 1
					kill -9 "$SVC_PID" 2>/dev/null
					;;
			esac
		fi
		;;
esac
rm -rf /data/adb/i2404_charge_boost.lock/service 2>/dev/null

if [ -x "$BOOST" ]; then
	sh "$BOOST" stop >/dev/null 2>&1
	sh "$BOOST" cool_restore >/dev/null 2>&1
fi
rm -f /data/adb/i2404_charge_boost.cool /data/adb/i2404_charge_boost.cool_off 2>/dev/null

# Belt-and-braces: make sure the MTK control node is back at 0.
NODE=/sys/class/vfcs_class/fchg_fcc_ma
if [ -w "$NODE" ]; then
	cur=$(cat "$NODE" 2>/dev/null)
	[ "$cur" != "0" ] && echo 0 > "$NODE" 2>/dev/null
fi

echo "[OK] i2404_charge_boost stopped; fchg_fcc_ma=$(cat "$NODE" 2>/dev/null)"
