#!/bin/sh
# Read-only: show why CRUSTY_LIBEGL/CRUSTY_LIBSDL are wrong for Godot ports. Result: pm_godot_diag.txt next to this script.
progdir=$(cd "$(dirname "$0")" && pwd)
out="$progdir/pm_godot_diag.txt"
pm=/roms/ports/PortMaster
{
echo "== date"; date
echo "== mod_Ubuntu.txt (full, with line numbers)"
ls -la "$pm/mod_Ubuntu.txt" 2>&1
cat -n "$pm/mod_Ubuntu.txt" 2>&1
echo "== weston fix marker present?"
grep -c 'PM_repair weston fix' "$pm/mod_Ubuntu.txt" 2>&1
echo "== who sets CRUSTY_LIBEGL / CRUSTY_LIBSDL in PortMaster files"
grep -n -E 'CRUSTY_LIB(EGL|SDL)' "$pm"/*.txt "$pm"/mod_* 2>&1
echo "== PM_repair result on this card"
cat "$progdir/pm_repair.txt" 2>&1 | sed -n '1,40p'
echo "== libs"
ls -la "$pm/libs" 2>&1
echo "== EGL candidates"
ls -la /usr/lib/libEGL.so.1 /lib/aarch64-linux-gnu/libEGL.so /usr/lib/aarch64-linux-gnu/libEGL.so.1 2>&1
echo "== is westonwrap re-sourcing control.txt, and what does it do with CRUSTY_*"
mkdir -p /tmp/pm_godot_diag
w=$(ls "$pm"/libs/weston_pkg*.squashfs 2>/dev/null | head -1)
if [ -n "$w" ] && mount -t squashfs -o loop "$w" /tmp/pm_godot_diag 2>&1; then
  grep -n -E 'source |CRUSTY_LIB(EGL|SDL)|mod_' /tmp/pm_godot_diag/westonwrap.sh 2>&1
  umount /tmp/pm_godot_diag 2>&1
fi
rmdir /tmp/pm_godot_diag 2>/dev/null
} > "$out" 2>&1
exit 0
