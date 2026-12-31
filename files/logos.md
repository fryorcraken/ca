## Logos modules in this environment

- **First, before any Nix command:** run `ca-session-start` in the repository, with a 10-minute timeout. It fetches the Nix sources GitHub refuses, and finishes Basecamp if the setup could not. Do it once per repository and session.
- Before calling a change to a Basecamp app done, use it in the running app: follow the `verify-basecamp-app` skill. If it is not among your skills, read `/opt/ca/skills/verify-basecamp-app/SKILL.md`.
- GitHub refuses source archives here, so a Nix `github:` input only works once `ca-nix-prefetch` has put it in the store. `ca-session-start` does this for the repository's `flake.lock` files. After changing a lock, or on a 403 from `github.com/.../archive` or `api.github.com`, run `ca-nix-prefetch [DIR]`.
- An unlocked ref such as `github:logos-co/foo` cannot be resolved here. Use `git+https://github.com/logos-co/foo?shallow=1`, also in `nix flake update` and `--override-input`.
- `LOGOS_BASECAMP_DEV` points to a prebuilt Basecamp master that `nix run .` and `nix run .#ui-tests` use. Unset it and set `LOGOS_BASECAMP` to test against another version.
- `lgs` (logos-scaffold) is installed, in its latest release. Its Basecamp commands work here; what it needs for LEZ programs beyond that (`r0vm`, `cargo-risczero`) is not. If it rejects the version of `scaffold.toml`, the project needs `lgs init` to move to this release: ask the user first, because it changes the project's pins.
