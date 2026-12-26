#!/bin/bash
# Builds the helper app, build/bible-home.apk, with only the Android SDK and a JDK.
set -e
cd "$(dirname "$0")"; . ./tools.sh; build_tools
JAR=$(ls "$SDK"/platforms/*/android.jar 2>/dev/null | sort -V | tail -1)
[ -n "$JAR" ] || die "no Android platform installed"
JAR=$(toolpath "$JAR")
rm -rf build/helper; mkdir -p build/helper/classes
"$J/javac" -nowarn -Xlint:-deprecation --release 11 -cp "$JAR" -d build/helper/classes src/com/biblehome/*.java
"$J/java" -cp "$(toolpath "$BT/lib/d8.jar")" com.android.tools.r8.D8 --min-api 26 --lib "$JAR" \
  --output build/helper build/helper/classes/com/biblehome/*.class
"$BT/aapt2" link -o build/helper/u.apk -I "$JAR" --manifest AndroidManifest.xml
"$J/jar" uf build/helper/u.apk -C build/helper classes.dex
sign build/helper/u.apk build/bible-home.apk
echo "built build/bible-home.apk"
