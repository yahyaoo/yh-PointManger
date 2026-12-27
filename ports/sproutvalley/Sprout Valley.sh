#!/bin/bash

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi
source "$controlfolder/control.txt"
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

GAMEDIR=/$directory/ports/sproutvalley
godot_runtime="godot_4.7.1"
godot_executable="godot471.$DEVICE_ARCH"
pck_filename="sproutvalley.pck"
gptk_filename="sproutvalley.gptk"

> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1
CONFDIR="$GAMEDIR/conf/"
$ESUDO mkdir -p "${CONFDIR}"

if [ ! -f "$GAMEDIR/gamedata/$pck_filename" ]; then
  pm_message "Game data is missing. Read gamedata/README.txt."
  exit 1
fi

weston_dir=/tmp/weston
$ESUDO mkdir -p "${weston_dir}"
weston_runtime="weston_pkg_0.2"
if [ ! -f "$controlfolder/libs/${weston_runtime}.squashfs" ]; then
  if [ ! -f "$controlfolder/harbourmaster" ]; then
    pm_message "This port requires PortMaster to install weston_pkg_0.2.squashfs."
    sleep 5
    exit 1
  fi
  $ESUDO $controlfolder/harbourmaster --quiet --no-check runtime_check "${weston_runtime}.squashfs"
fi
if [[ "$PM_CAN_MOUNT" != "N" ]]; then
  $ESUDO umount "${weston_dir}"
fi
$ESUDO mount "$controlfolder/libs/${weston_runtime}.squashfs" "${weston_dir}"

godot_dir=/tmp/godot
$ESUDO mkdir -p "${godot_dir}"
if [ ! -f "$controlfolder/libs/${godot_runtime}.squashfs" ]; then
  pm_message "Godot runtime is missing. Install godot_4.7.1.squashfs in PortMaster libs."
  sleep 5
  exit 1
fi
if [[ "$PM_CAN_MOUNT" != "N" ]]; then
  $ESUDO umount "${godot_dir}"
fi
$ESUDO mount "$controlfolder/libs/${godot_runtime}.squashfs" "${godot_dir}"

cd "$GAMEDIR" || exit 1

if [ -f "$GAMEDIR/force_gptokeyb2" ]; then
  if [ -f "$GAMEDIR/custom.gptk" ]; then
    active_gptk="$GAMEDIR/custom.gptk"
  else
    active_gptk="$GAMEDIR/$gptk_filename"
  fi
  echo "input mode: gptokeyb2 compatibility fallback; config: $active_gptk"
  $GPTOKEYB2 "$godot_executable" -c "$active_gptk" &
else
  echo "input mode: Godot native gamepad; gptokeyb2 disabled"
fi
pm_platform_helper "$godot_dir/$godot_executable"

$ESUDO "$weston_dir/westonwrap.sh" headless noop kiosk crusty_x11egl \
  LD_PRELOAD= XDG_DATA_HOME="$CONFDIR" "$godot_dir/$godot_executable" \
  --resolution "${DISPLAY_WIDTH}x${DISPLAY_HEIGHT}" -f \
  --rendering-driver opengl3_es --audio-driver ALSA --main-pack "$GAMEDIR/gamedata/$pck_filename"

$ESUDO "$weston_dir/westonwrap.sh" cleanup
if [[ "$PM_CAN_MOUNT" != "N" ]]; then
  $ESUDO umount "${weston_dir}"
  $ESUDO umount "${godot_dir}"
fi
pm_finish
