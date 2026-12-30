# shellcheck shell=bash
# Nix with flakes and the Logos binary caches. The cloud image may already ship
# Nix; otherwise install it single-user, which needs no daemon.
version=2.35.2
sha256=9adda97297d9e8ab360df95c729eabff4f4f93d6db091953c3a68f29e3fb130c
export USER="${USER:-root}"

mkdir -p /etc/nix
conf=/etc/nix/nix.conf
touch "$conf"
if [ -d /nix/var/nix/profiles/default/bin ]; then
  bin=/nix/var/nix/profiles/default/bin
else
  bin="$HOME/.nix-profile/bin"
  # Read by the installer: build as root, without a nixbld group.
  grep -q '^build-users-group' "$conf" || echo 'build-users-group =' >>"$conf"
  if [ ! -x "$bin/nix" ]; then
    fetch "https://releases.nixos.org/nix/nix-$version/install" /tmp/nix-install
    echo "$sha256  /tmp/nix-install" | sha256sum -c --quiet -
    sh /tmp/nix-install --no-daemon --yes --no-modify-profile
    rm /tmp/nix-install
  fi
fi
ln -sf "$bin"/* "$CA_BIN/"

# Both keys were checked against live signatures on 2026-12-30. The `public:`
# key in logos-basecamp's flake.nix (l4HrXg...) does not match that cache.
sed -i '/^# BEGIN ca$/,/^# END ca$/d' "$conf"
cat >>"$conf" <<'CONF'
# BEGIN ca
experimental-features = nix-command flakes
extra-substituters = https://cache.nix.logos.co/public https://cache.nix.logos.co/ci
extra-trusted-public-keys = public:zaDAOkd+E3cQyFm9J7qejQYd9HoLJc1SJvnk68hNWeI= ci:X+0FRwBzGnCKlopUJn2PR6xfiP2hnFAW90ruKaLumng=
fallback = true
sandbox = false
connect-timeout = 10
max-substitution-jobs = 32
http-connections = 64
# END ca
CONF
# Behind the cloud's HTTPS proxy only the system bundle has the right CA.
if [ -f /etc/ssl/certs/ca-certificates.crt ]; then
  sed -i 's|^# END ca$|ssl-cert-file = /etc/ssl/certs/ca-certificates.crt\n&|' "$conf"
fi

link_bin ca-nix-prefetch
nix --version
