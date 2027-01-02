# shellcheck shell=bash
# The Pebble SDK, and emulated watches an agent can drive with ca-pebble.
#
# The SDK comes from sdk.repebble.com. `pebble sdk install VERSION` would ask
# dash.repebble.com, which sends it on to a storage host with a generated name.
# Installing prints Pebble's terms of use and developer licence, and accepts them.
tool=5.5.1
sdk=4.44
core_sum=f9ce98a335edb3a2b172a4432978bb03f7d434818ac87941486cb8e3b8003fd7
toolchain_sum=052a9e8018dd2e8dc0b0c0fc5dc5f41a23f215af2d9e2739200a82e9cd94e3a4

link_bin ca-pebble
link_bin pebble
install_skill verify-pebble-app

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
get() { # FILE SHA256
  fetch "https://sdk.repebble.com/releases/$sdk/$1" "$work/$1" ||
    { echo "Cannot download from sdk.repebble.com. Is it in the environment's allowed domains?"; return 1; }
  echo "$2  $work/$1" | sha256sum -c --quiet -
}

data="$HOME/.local/share/pebble-sdk/SDKs/$sdk"
pids=()
if [ ! -x "$data/toolchain/bin/qemu-pebble" ]; then
  get sdk-core.tar.gz "$core_sum" & pids+=($!)
  get toolchain-linux-x86_64.tar.gz "$toolchain_sum" & pids+=($!)
fi

# The SDK makes its virtual environment with uv too.
command -v uv >/dev/null || pip3 install -q --root-user-action=ignore --break-system-packages uv
# Use a Python that is there: uv would download one from GitHub's releases.
UV_PYTHON_DOWNLOADS=never UV_TOOL_DIR=/opt/pebble-tool UV_TOOL_BIN_DIR=/opt/pebble-tool/bin \
  uv tool install -q --python '>=3.10,<3.14' "pebble-tool==$tool"

for p in "${pids[@]}"; do wait "$p"; done
if [ "${#pids[@]}" -gt 0 ]; then
  rm -rf "$data" # left by an install that was cut off
  # It takes the toolchain from the same folder.
  "$CA_DIR/bin/pebble" sdk install "$work/sdk-core.tar.gz" </dev/null
fi
missing="$(ldd "$data/toolchain/bin/qemu-pebble" | grep 'not found' || true)"
[ -z "$missing" ] || { echo "The emulator lacks libraries:"; echo "$missing"; exit 1; }
