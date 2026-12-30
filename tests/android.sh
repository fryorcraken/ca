#!/usr/bin/env bash
# Build a small app without Gradle and use it in the emulator with ca-android.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
sdk="${ANDROID_HOME:-/opt/android-sdk}"
ca="$here/../bin/ca-android"
last() { printf "%s\n" "$@" | sort -V | tail -n 1; }
tools="$(last "$sdk"/build-tools/*)"
platform="$(last "$sdk"/platforms/*)"
work="$(mktemp -d)"; trap 'rm -rf "$work"' EXIT
cd "$work"
"$tools/aapt2" link -o app.apk -I "$platform/android.jar" --manifest "$here/android-app/AndroidManifest.xml"
javac -nowarn --release 11 -cp "$platform/android.jar" -d classes "$here/android-app/Main.java"
"$tools/d8" --min-api 24 --lib "$platform/android.jar" --output . classes/com/example/ca/*.class
python3 -c 'import zipfile; zipfile.ZipFile("app.apk", "a").write("classes.dex")'
"$tools/zipalign" 4 app.apk aligned.apk
keytool -genkeypair -keystore k -storepass android -alias a -keyalg RSA -dname CN=ca >/dev/null 2>&1
"$tools/apksigner" sign --ks k --ks-pass pass:android aligned.apk
echo "built"

[ "$("$ca" status)" != stopped ] || "$ca" start
"$ca" wait 540
"$ca" install aligned.apk
"$ca" launch com.example.ca
"$ca" expect Greet 180
"$ca" tap "Your name"
"$ca" type "cloud agent"
"$ca" tap Greet
"$ca" expect "Hello cloud agent" 60
"$ca" shot "${1:-/tmp/ca-android-test.png}"
echo "PASS"
