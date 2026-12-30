#!/system/bin/sh
# iQOO Z10x Charge Boost (I2404) · Installer Hook (Play Integrity Clean)
# v5.7.0: main program lives in core/bin (no system/ overlay, skip_mount)

set_perm "$MODPATH/core/bin/vfcs_boost" 0 0 0755
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/action.sh" 0 0 0755
set_perm "$MODPATH/logdump.sh" 0 0 0755
set_perm "$MODPATH/uninstall.sh" 0 0 0755
set_perm "$MODPATH/start_temproot.sh" 0 0 0755
set_perm "$MODPATH/stop_temproot.sh" 0 0 0755

# 从旧布局升级：清掉上一次安装残留的 system/bin 挂载源（新版不再需要）
rm -rf "$MODPATH/system" 2>/dev/null

ui_print "=========================================="
ui_print "  iQOO Z10x Charge Boost (I2404)"
ui_print "  Version : v5.8.12 Stable Guard"
ui_print "  Channel : vfcs_class/fchg_fcc_ma"
ui_print "  Thermal : 44.5C -> 6305mA, release 44.0C/40s (relapse 43.5C/60s); Auto fast to limit-10%, Cool Cruise last 10%; board/IC emergency 58-60C"
ui_print "  Layout  : core/bin (skip_mount, 0 system overlay)"
ui_print "  TempRoot: sh start_temproot.sh | sh stop_temproot.sh"
ui_print "=========================================="
