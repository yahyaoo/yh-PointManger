#!/bin/sh
# PortMaster 商店升级后可能覆盖 mod_Ubuntu.txt，需重新运行本脚本或 PM_repair。
progdir=$(cd "$(dirname "$0")" && pwd)
out="$progdir/pm_install_runtime.txt"
runtime_dir="$progdir/pm_runtimes"
target_dir="/roms/ports/PortMaster/libs"
{
echo "== PortMaster runtime install"
date
echo "source: $runtime_dir"
echo "target: $target_dir"
mkdir -p "$target_dir" 2>&1
if [ ! -d "$runtime_dir" ]; then
  echo "FAIL: runtime directory missing"
else
  found=0
  for source in "$runtime_dir"/*.squashfs; do
    [ -f "$source" ] || continue
    found=1
    name=$(basename "$source")
    target="$target_dir/$name"
    source_size=$(wc -c < "$source" | tr -d ' ')
    if [ -f "$target" ]; then
      target_size=$(wc -c < "$target" | tr -d ' ')
      if [ "$source_size" = "$target_size" ]; then
        echo "SKIP: $name already exists with matching size ($source_size bytes)"
        continue
      fi
    fi
    if cp "$source" "$target"; then
      target_size=$(wc -c < "$target" | tr -d ' ')
      if [ "$source_size" = "$target_size" ]; then
        echo "OK: installed $name ($target_size bytes)"
      else
        echo "FAIL: copied size mismatch for $name"
      fi
    else
      echo "FAIL: copy failed for $name"
    fi
  done
  [ "$found" -eq 1 ] || echo "FAIL: no squashfs runtimes found"
fi
echo "== Weston display fix"
weston_mod="/roms/ports/PortMaster/mod_Ubuntu.txt"
if [ ! -f "$weston_mod" ]; then
  echo "skipped: $weston_mod does not exist"
elif grep -q 'PM_repair weston fix' "$weston_mod"; then
  echo "ok: Weston display fix already present"
else
  if {
    printf '\n'
    printf '%s\n' '# PM_repair weston fix: use stock EGL and SDL for Weston ports'
    printf '%s\n' 'if [ -e /usr/lib/libEGL.so.1 ] && [ -e /usr/lib/libSDL2-2.0.so.0 ]; then'
    printf '%s\n' '  export CRUSTY_LIBEGL=/usr/lib/libEGL.so.1'
    printf '%s\n' '  export CRUSTY_LIBSDL=/usr/lib/libSDL2-2.0.so.0'
    printf '%s\n' 'fi'
  } >> "$weston_mod"; then
    echo "FIXED: Weston display variables appended to $weston_mod"
  else
    echo "FAIL: could not update $weston_mod"
  fi
fi
} > "$out" 2>&1
exit 0
