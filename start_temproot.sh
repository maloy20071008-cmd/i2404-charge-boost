#!/system/bin/sh
# iQOO Z10x (I2404) Charge Boost - TempRoot / manual start helper.
# Safe to run after gaining root; does not mount debugfs globally and does
# not touch /system. The daemon uses private-namespace debugfs if ever needed.

MODDIR=$(CDPATH= cd -- "$(dirname -- "$0")" 2>/dev/null && pwd)
[ -n "$MODDIR" ] || MODDIR="/data/adb/modules/i2404_charge_boost"
BOOST="$MODDIR/core/bin/vfcs_boost"
[ -x "$BOOST" ] || BOOST="$MODDIR/system/bin/vfcs_boost"

if [ "$(id -u 2>/dev/null)" != "0" ]; then
	echo "[ERR] Run as root (uid=0)"
	exit 1
fi

NODE=/sys/class/vfcs_class/fchg_fcc_ma
if [ ! -e "$NODE" ]; then
	echo "[ERR] $NODE not found - is this an iQOO Z10x (I2404 / V2445A)?"
	exit 1
fi

chmod 0755 "$BOOST" "$MODDIR/service.sh" 2>/dev/null

# TempRoot sessions can leave a service lock from an earlier boot whose PID
# was later reused. Drop it only when it does not belong to service.sh.
SVC_PID=""
read -r SVC_PID < /data/adb/i2404_charge_boost.lock/service/pid 2>/dev/null
case "$SVC_PID" in
	''|*[!0-9]*) ;;
	*)
		if kill -0 "$SVC_PID" 2>/dev/null; then
			_c=""
			IFS= read -r _c < "/proc/$SVC_PID/cmdline" 2>/dev/null || :
			case "$_c" in
				*service.sh*) ;;
				*) rm -rf /data/adb/i2404_charge_boost.lock/service 2>/dev/null ;;
			esac
		else
			rm -rf /data/adb/i2404_charge_boost.lock/service 2>/dev/null
		fi
		;;
esac

nohup sh "$MODDIR/service.sh" >/dev/null 2>&1 &

PID=""
i=0
while [ "$i" -lt 12 ]; do
	sleep 1
	i=$((i + 1))
	PID=$(cat /data/adb/i2404_charge_boost.pid 2>/dev/null)
	[ -n "$PID" ] && kill -0 "$PID" 2>/dev/null && break
	PID=""
done

if [ -n "$PID" ]; then
	echo "[OK] i2404_charge_boost running (daemon PID=$PID)"
	sh "$BOOST" status 2>/dev/null | head -n 16
else
	echo "[INFO] service.sh started. If profile is Stock(3), switch to a boost profile in WebUI/Action."
fi
