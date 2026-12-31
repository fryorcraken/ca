# shellcheck shell=bash
# logos-scaffold (`lgs`): the latest release on crates.io.
root=/opt/logos-scaffold

# Unoptimised, which builds much faster: lgs mostly runs other programs. And at
# low priority, to leave the processor to the Basecamp download. Does nothing
# if the latest is already there.
CARGO_PROFILE_DEV_DEBUG=0 nice -n 19 cargo install logos-scaffold --locked --debug --bin lgs --root "$root"
link_bin lgs
ln -sfn "$CA_DIR/bin/lgs" "$CA_BIN/logos-scaffold"
"$root/bin/lgs" --version

# What lgs needs to build the LEZ wallet and look after a localnet.
missing=()
for p in pkgconf libpcsclite-dev lsof procps; do
  dpkg-query -W -f='${Status}' "$p" 2>/dev/null | grep -q 'ok installed' || missing+=("$p")
done
if [ "${#missing[@]}" -gt 0 ]; then
  export DEBIAN_FRONTEND=noninteractive
  apt-get update -qq || true
  apt-get install -y -qq --no-install-recommends "${missing[@]}"
fi
