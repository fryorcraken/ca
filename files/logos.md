## Logos modules in this environment

- Before calling a change to a Basecamp app done, use it in the running app: see the `verify-basecamp-app` skill.
- GitHub refuses source archives here, so a Nix `github:` input only works once `ca-nix-prefetch` has put it in the store. A hook does this for the repository's `flake.lock` files when a session starts. After changing a lock, or on a 403 from `github.com/.../archive` or `api.github.com`, run `ca-nix-prefetch [DIR]`.
- An unlocked ref such as `github:logos-co/foo` cannot be resolved here. Use `git+https://github.com/logos-co/foo?shallow=1`, also in `nix flake update` and `--override-input`.
- `LOGOS_BASECAMP_DEV` points to a prebuilt Basecamp master that `nix run .` and `nix run .#ui-tests` use. Unset it and set `LOGOS_BASECAMP` to test against another version.
