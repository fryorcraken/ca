# shellcheck shell=bash
version="${CA_RUST_VERSION:-1.98.1}"
if ! command -v rustup >/dev/null; then
  fetch https://static.rust-lang.org/rustup/dist/x86_64-unknown-linux-gnu/rustup-init /tmp/rustup-init
  chmod +x /tmp/rustup-init
  /tmp/rustup-init -y --no-modify-path --default-toolchain none
  rm /tmp/rustup-init
  ln -sf "${CARGO_HOME:-$HOME/.cargo}"/bin/* "$CA_BIN/"
fi
rustup toolchain install "$version" --profile minimal --component rustfmt,clippy --no-self-update
rustup default "$version"
cargo --version
