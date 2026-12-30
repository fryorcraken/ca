# shellcheck shell=bash
# Tools every profile needs. Most are already in the cloud image.
pkgs=(git jq shellcheck python3 curl xz-utils unzip)
missing=()
for p in "${pkgs[@]}"; do
  dpkg-query -W -f='${Status}' "$p" 2>/dev/null | grep -q 'ok installed' || missing+=("$p")
done
# The emulator links against X11 even with -no-window.
if grep -qx android "$CA_STATE/profiles"; then
  missing+=(libx11-6 libx11-xcb1 libxcb1 libxkbfile1 libpulse0 libgl1 libegl1 libnss3 libdbus-1-3 libdrm2 libgbm1)
fi
if [ "${#missing[@]}" -gt 0 ]; then
  export DEBIAN_FRONTEND=noninteractive
  # A stale third-party list must not stop the install.
  apt-get update -qq || true
  apt-get install -y -qq --no-install-recommends "${missing[@]}"
fi
link_bin ca-doctor
