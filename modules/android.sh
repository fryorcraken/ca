# shellcheck shell=bash
# Android SDK, and an emulator an agent can drive with ca-android.
#
# Packages are fetched with curl, not sdkmanager: it is faster in parallel, and
# curl always honours the cloud's HTTPS proxy, which Java may not.
api="${CA_ANDROID_API:-34}"          # emulator image
abi="${CA_ANDROID_ABI:-x86_64}"
platform="${CA_ANDROID_PLATFORM:-36}" # compileSdk
build_tools="${CA_ANDROID_BUILD_TOOLS:-36.0.0}"
sdk=/opt/android-sdk
repo=https://dl.google.com/android/repository

link_bin ca-android
install_skill verify-android-app

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
if ! fetch "$repo/repository2-3.xml" "$work/repo.xml"; then
  echo "Cannot reach dl.google.com. Add it to the environment's allowed domains."
  exit 1
fi
fetch "$repo/sys-img/aosp_atd/sys-img2-3.xml" "$work/img.xml"

# Print "URL SHA1" of a package's newest stable Linux archive.
archive() { # XML PACKAGE BASE_URL
  python3 - "$@" <<'PY'
import sys, xml.etree.ElementTree as ET
xml, path, base = sys.argv[1:]
for pkg in ET.parse(xml).getroot().iter("remotePackage"):
    channel = pkg.find("channelRef")
    if pkg.get("path") != path or (channel is not None and channel.get("ref") != "channel-0"):
        continue
    for a in pkg.iter("archive"):
        if a.findtext("host-os") in (None, "linux") and a.findtext("host-arch") in (None, "x64"):
            print(f"{base}/{a.findtext('complete/url')} {a.findtext('complete/checksum')}")
            sys.exit()
sys.exit(f"no stable package {path}")
PY
}

install() { # XML PACKAGE BASE_URL DEST
  local dest="$sdk/$4" url sum tmp
  if [ -d "$dest" ]; then echo "have $2"; return; fi
  read -r url sum < <(archive "$1" "$2" "$3")
  tmp="$(mktemp -d -p "$work")"
  fetch "$url" "$tmp/a.zip"
  echo "$sum  $tmp/a.zip" | sha1sum -c --quiet -
  mkdir -p "$(dirname "$dest")" "$tmp/out"
  unzip -q "$tmp/a.zip" -d "$tmp/out"
  rm "$tmp/a.zip"
  # The system image is 8 GB, much of it zeros; the cloud disk is 30 GB.
  find "$tmp/out" -name system.img -exec fallocate --dig-holes {} \;
  mv "$tmp/out"/* "$dest" # each archive holds a single directory
  echo "installed $2"
}

pids=()
install "$work/repo.xml" platform-tools "$repo" platform-tools & pids+=($!)
install "$work/repo.xml" emulator "$repo" emulator & pids+=($!)
install "$work/repo.xml" "platforms;android-$platform" "$repo" "platforms/android-$platform" & pids+=($!)
install "$work/repo.xml" "build-tools;$build_tools" "$repo" "build-tools/$build_tools" & pids+=($!)
install "$work/img.xml" "system-images;android-$api;aosp_atd;$abi" "$repo/sys-img/aosp_atd" \
  "system-images/android-$api/aosp_atd/$abi" & pids+=($!)
for p in "${pids[@]}"; do wait "$p"; done

# Accepts the Android SDK licence, so Gradle can add other SDK packages.
mkdir -p "$sdk/licenses"
printf '\n%s' 24333f8a63b6825ea9c5514f83c2829b004d1fee >"$sdk/licenses/android-sdk-license"

ln -sf "$sdk/platform-tools/adb" "$CA_BIN/adb"
printf '%s\n' "$api $abi" >"$sdk/ca-image"
