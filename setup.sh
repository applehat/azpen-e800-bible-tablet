#!/bin/bash
# Turns an Azpen E800 "Bible tablet" into a simple Lectern tablet.
#   ./setup.sh [lectern.apk]   set it up (without an APK, downloads the newest Lectern if it is missing)
#   ./setup.sh --undo          put the original apps, settings and Home screen back
set -e
export MSYS_NO_PATHCONV=1
APK=; UNDO=
case "$1" in --undo) UNDO=1 ;; "") ;; *) [ -f "$1" ] || { echo "no such file: $1" >&2; exit 1; }
  APK=$(cd "$(dirname "$1")" && pwd)/$(basename "$1") ;; esac
cd "$(dirname "$0")"; . ./tools.sh

LECTERN=com.lectern
HELPER=com.biblehome
OLD_BIBLE=com.papa.bible
# Updaters (no Wi-Fi to use them), factory tests, and the QR scanner (no camera).
# Two of the tests also offer themselves as Home screens.
UNUSED="com.dajingtech.update com.otauc.aiot.tbx.fota com.softwinner.update
  com.clock.pt1.keeptesting com.djgd.testmode com.softwinner.runin
  com.softwinner.dragonatt com.softwinner.awlogsettings com.softwinner.qrscanner"

sh_() { "$ADB" shell "$@" </dev/null | tr -d '\r'; }
[ "$("$ADB" get-state 2>/dev/null | tr -d '\r')" = device ] || die "connect one tablet with USB debugging allowed"
MODEL=$(sh_ getprop ro.product.model)
[ "$MODEL" = E800 ] || [ -n "$FORCE" ] || die "this is a '$MODEL', not an E800; set FORCE=1 to go on anyway"
has() { sh_ pm list packages "$1" | grep -qx "package:$1"; }
home_is() { sh_ cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME | grep -q "$1"; }
# Lectern's own switch for offering itself as the Home screen.
offer_home() { sh_ am broadcast -f 32 -n $LECTERN/.app.Setup --ez home $1 | grep -q result=1 || die "this Lectern is too old; use 1.0 or later"; }

if [ -n "$UNDO" ]; then
  for p in $OLD_BIBLE $UNUSED; do if has $p; then sh_ pm enable $p; fi; done
  sh_ cmd package set-home-activity $OLD_BIBLE/.MainActivity
  if has $LECTERN; then offer_home false; fi
  sh_ settings put secure sysui_qs_tiles internet,bt,rotation,screenrecord,qr_code_scanner,saver
  if has $HELPER; then "$ADB" uninstall $HELPER; fi
  sh_ locksettings set-disabled false
  for k in window_animation_scale transition_animation_scale; do sh_ settings put global $k 1.0; done
  sh_ settings delete global animator_duration_scale
  home_is $OLD_BIBLE || echo "note: the old Bible app is not the Home screen; choose one in Android's settings" >&2
  echo "Original setup restored. Lectern was left installed."
else
  if [ -z "$APK" ] && ! has $LECTERN; then
    mkdir -p build; APK=$PWD/build/lectern.apk
    curl -fL -o "$APK" https://github.com/solafide-dev/lectern/releases/latest/download/lectern.apk
  fi
  if [ -n "$APK" ]; then "$ADB" install -r "$(toolpath "$APK")"; fi
  offer_home true
  sh_ cmd package set-home-activity $LECTERN/.Home
  home_is $LECTERN || die "Lectern could not become the Home screen; nothing else was changed"
  [ -f build/bible-home.apk ] || ./build.sh
  "$ADB" install -r build/bible-home.apk
  for p in $OLD_BIBLE $UNUSED; do if has $p; then sh_ pm disable-user --user 0 $p; fi; done
  # The brightness slider is always there; these are the buttons under it.
  sh_ "settings put secure sysui_qs_tiles 'custom($HELPER/.SoundTile),night,reduce_brightness'"
  sh_ locksettings set-disabled true
  for k in window_animation_scale transition_animation_scale animator_duration_scale; do sh_ settings put global $k 0.5; done
  sh_ cmd alarm set-time "$(date +%s)000"
  sh_ input keyevent HOME
  echo "Tablet set up."
fi
# Android saves app changes about ten seconds late; a restart before then loses them.
echo "Saving..."; sleep 12; sh_ sync
echo "Done. You can restart or unplug the tablet now."
