#!/bin/sh
progdir=$(cd "$(dirname "$0")" && pwd)
out="$progdir/pm_install_runtime.txt"
runtime_dir="$progdir/pm_runtimes"
data_home=${XDG_DATA_HOME:-$HOME/.local/share}
controlfolder=""
for candidate in \
  /opt/system/Tools/PortMaster \
  /opt/tools/PortMaster \
  "$data_home/PortMaster" \
  /roms/ports/PortMaster; do
  if [ -f "$candidate/control.txt" ]; then
    controlfolder="$candidate"
    break
  fi
done

if [ -z "$controlfolder" ]; then
  {
    echo "== PortMaster runtime install"
    date
    echo "source: $runtime_dir"
    echo "FAIL: no existing PortMaster installation with control.txt found"
  } > "$out" 2>&1
  exit 0
fi

target_dir="$controlfolder/libs"
{
echo "== PortMaster runtime install"
date
echo "source: $runtime_dir"
echo "PortMaster: $controlfolder"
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
} > "$out" 2>&1
exit 0
