#!/usr/bin/env bash
# Captures every prototype screen (day and night) via deep links + adb.
# Usage: tool/capture.sh [output_dir]   (device/emulator must be connected)
set -euo pipefail
OUT="${1:-$(dirname "$0")/../../slides/screens}"
mkdir -p "$OUT"
PKG=com.grupo7.caminhar
WAIT="${WAIT:-6}"

shot() { # name query
  adb shell am start -W -a android.intent.action.VIEW \
    -d "'caminhar://app/demo?$2'" "$PKG" >/dev/null
  sleep "$WAIT"
  adb exec-out screencap -p > "$OUT/$1.png"
  echo "  $1.png"
}

adb shell settings put global window_animation_scale 1 >/dev/null || true
adb shell svc power stayon true >/dev/null || true
adb shell input keyevent KEYCODE_WAKEUP >/dev/null || true
for theme in night day; do
  if [ "$theme" = night ]; then time=2140; else time=1410; fi
  # Slides use the light theme; "night" = 21:40 (Noturno Seguro profile).
  q="theme=light&time=$time&scenario=ufabc"
  # Walking screens use a short walk near UFABC (Teatro Municipal, ~2 km).
  w="theme=light&time=$time&scenario=teatro"
  echo "== $theme"
  shot "t1_home_$theme"        "screen=t1&$q"
  shot "t2_routes_$theme"      "screen=t2&$w"
  shot "profile_editor_$theme" "screen=profile&$w"
  shot "t3_orientation_$theme" "screen=t3&$w"
  shot "t4_navigation_$theme"  "screen=t4&$w"
  shot "t5_warning_$theme"     "screen=t5&$w"
  shot "t6_bus_$theme"         "screen=t6&$q"
  shot "t6_bus_detail_$theme"  "screen=t6&bus=abd-284&$q"
done
