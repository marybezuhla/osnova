#!/usr/bin/env bash
# Takes the store screenshots on a running emulator: installs the debug APK and the two voices, sets the
# reading place and bookmarks (DemoActivity), and photographs the eight store screens in Ukrainian and in
# English into fastlane/.../phoneScreenshots, in the order people see them: home with «Continue», an
# article, reading aloud, search, sharing a quote, home at night, the themes, About.
# Then, for review only (review/, never in the store): a narrow phone with a large font and a tablet.
#   bash scripts/screenshots/shoot.sh path/to/app-debug.apk path/to/voices
set -euo pipefail
APK="$1"; VOICES="$2"; PKG=ua.osnova; HERE="$(cd "$(dirname "$0")" && pwd)"; ROOT="$HERE/../.."
TMP="$(mktemp -d)"

adb install -r "$APK" >/dev/null
# The voices, as if downloaded and picked in the app (the same files, checked by the workflow)
for f in uk-tetiana.onnx en-cori.onnx; do
  adb push "$VOICES/$f" /data/local/tmp/$f >/dev/null
  adb shell run-as $PKG sh -c "'mkdir -p files/voices && cp /data/local/tmp/$f files/voices/$f'"
  adb shell rm /data/local/tmp/$f
done
adb shell run-as $PKG ls -l files/voices

# A tidy status bar: fixed clock, full battery, no notifications.
adb shell settings put global sysui_demo_allowed 1
demo() { adb shell am broadcast -a com.android.systemui.demo -e command "$@" >/dev/null; }
# 24-hour time, so the clock reads 14:05 in English too
adb shell settings put system time_12_24 24
statusbar() {
  demo enter; demo clock -e hhmm 1405; demo battery -e level 100 -e plugged false
  demo network -e wifi show -e level 4; demo network -e mobile show -e level 4; demo notifications -e visible false
}
statusbar

dump() { adb shell rm -f /sdcard/ui.xml >/dev/null 2>&1 || true; rm -f "$TMP/ui.xml"; adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 || true; adb pull /sdcard/ui.xml "$TMP/ui.xml" >/dev/null 2>&1 || true; }
tap() {
  for i in 1 2 3 4 5; do
    dump
    if XY=$(python3 "$HERE/find.py" "$TMP/ui.xml" "$1"); then adb shell input tap $XY; sleep 2; return 0; fi
    sleep 2
  done
  echo "::error::'$1' not found on screen"; grep -o 'text="[^"]\{1,40\}\|content-desc="[^"]\{1,40\}' "$TMP/ui.xml" | head -40 || true
  return 1
}
shot() { sleep 2; adb exec-out screencap -p > "$OUT/$1.png"; echo "shot $LANG_DIR/$1"; }
up() { adb shell input swipe 540 1900 540 900 800; sleep 2; }
# Scrolls until the label is on screen, then brings it up near the top.
to_top() {  # label [target y]
  local TARGET="${2:-380}"
  for i in $(seq 1 15); do
    dump
    if XY=$(python3 "$HERE/find.py" "$TMP/ui.xml" "$1"); then
      Y=${XY#* }
      # Too near the bottom edge: a drag from there is the system's «Home» gesture, so scroll first
      if [ "$Y" -gt 2000 ]; then up; continue; fi
      if [ "$Y" -gt $((TARGET + 40)) ]; then adb shell input swipe 540 "$Y" 540 "$TARGET" 1500; fi
      sleep 2; return 0
    fi
    up
  done
  grep -o 'text="[^"]\{1,40\}' "$TMP/ui.xml" | head -40 || true
  echo "::error::'$1' not found while scrolling"; return 1
}
back() { adb shell input keyevent KEYCODE_BACK; sleep 2; }
# The reading place and bookmarks (and a word for the search), then Osnova afresh
setup() { adb shell am force-stop $PKG; adb shell am start -W -n $PKG/.DemoActivity "$@" >/dev/null; sleep 3; }
start_app() { adb shell am force-stop $PKG; adb shell am start -W -n $PKG/.ui.MainActivity >/dev/null; sleep 6; }

s() { grep -o "name=\"$2\">[^<]*" "$ROOT/app/src/main/res/$1/strings.xml" | cut -d'>' -f2 | sed "s/\\\\'/'/g"; }

run() {
  local LOCALE="$1" RES="$3" WORD="$4"; LANG_DIR="$2"
  OUT="$ROOT/fastlane/metadata/android/$LANG_DIR/images/phoneScreenshots"
  rm -rf "$OUT"; mkdir -p "$OUT"
  adb shell am force-stop $PKG
  # The whole phone in this language, as people have it (a restart of the Android framework).
  adb root >/dev/null; sleep 3
  adb shell "setprop persist.sys.locale $LOCALE; setprop ctl.restart zygote"
  sleep 10; adb wait-for-device
  for i in $(seq 1 60); do [ "$(adb shell getprop sys.boot_completed | tr -d '\r')" = 1 ] && break; sleep 3; done
  sleep 15
  statusbar; adb shell cmd uimode night no >/dev/null

  # Article 3 (life and dignity): reading aloud, then sharing a quote from it
  setup --es last a:3; start_app
  tap "$(s $RES continue_reading)"; sleep 2
  # (the Ukrainian voice takes longer to start on the emulator)
  tap "$(s $RES read_aloud_start)"; sleep 25
  shot 03_read_aloud
  tap "$(s $RES read_stop)"
  tap "$(s $RES share)"; sleep 2
  shot 05_share
  back; back

  # Home, where reading stopped at Article 24 (equality), then that article
  setup --es last a:24 --es clip "$WORD"; start_app
  shot 01_home
  tap "$(s $RES continue_reading)"; sleep 2
  shot 02_article
  back

  # Search: the word pasted in (adb cannot type it), the keyboard put away
  tap "$(s $RES search_hint)"; sleep 1
  adb shell input keyevent KEYCODE_PASTE; sleep 3
  dump; grep -q "$WORD" "$TMP/ui.xml" || { adb shell input keycombination 113 50; sleep 3; }
  dump; grep -q "$WORD" "$TMP/ui.xml" || echo "::warning::the search word did not paste"
  back; sleep 2
  shot 04_search

  # Home at night, with the default night theme
  setup --es last a:24; adb shell cmd uimode night yes >/dev/null; start_app
  shot 06_home_night
  adb shell cmd uimode night no >/dev/null; start_app

  # The themes, then About
  tap "$(s $RES settings)"
  to_top "$(s $RES look_mode)" 470
  shot 07_themes
  up; up; tap "$(s $RES about_osnova)"; sleep 2
  shot 08_about
  back; back
}

run uk-UA uk values-uk "свобода"
run en-US en-US values "freedom"

# For review only: a narrow phone with the largest font, and a tablet in landscape (not for the store)
OUT="$ROOT/review"; mkdir -p "$OUT"; LANG_DIR=review
setup --es last a:24; adb shell wm size 720x1520; adb shell wm density 320; adb shell settings put system font_scale 1.3
start_app; shot narrow_big_font_home
tap "$(s values continue_reading)"; sleep 2; shot narrow_big_font_article
adb shell settings put system font_scale 1.0; adb shell wm size 2560x1600; adb shell wm density 320
start_app; shot tablet_home
tap "$(s values continue_reading)"; sleep 2; shot tablet_article
adb shell wm size reset; adb shell wm density reset
