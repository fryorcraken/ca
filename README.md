# Cloud Agents Setup script

A modular script to setup cloud agent to work on my various domains.

It prepares a [Claude Code cloud environment](https://code.claude.com/docs/en/cloud-environments) so that agents can build an app *and use it as a person would* to check their work.

| Option | Installs | Agents check their work with |
| --- | --- | --- |
| `logos` | Nix with the Logos caches, Rust 1.98.1, [logos-scaffold](https://github.com/logos-co/scaffold) (`lgs`, the latest release), a prebuilt Basecamp with its QML inspector | `ca-basecamp`: click, type and take screenshots in the real app, headless |
| `android` | Android SDK, an emulator image | `ca-android`: the same, in an emulator |
| `pebble` | Pebble SDK 4.44 and its tool, with emulated watches: Time 2, Round 2 and 2 Duo | `ca-pebble`: press buttons, send messages and take screenshots, on all three at once |
| *(always)* | [pstack](https://github.com/cursor/plugins/tree/main/pstack) and [its model choices](files/pstack-models.md) | |
| `no-pstack` | leaves pstack out | |

## Configure Claude Code cloud

### 1. Open the dialog

On [claude.ai/code](https://claude.ai/code), start a new session but do not send a message. Select the environment selector, the first control in the row under the message box, then **New environment**.

To change an existing environment, hover over its row in the same list and select the settings icon.

### 2. Network access

Select **Limited**, keep **Allow package managers** checked, and paste the block for your option into **Allowed domains**, one domain per line. For several options, paste each block.

For `logos`:

```
github.com
raw.githubusercontent.com
cache.nix.logos.co
fsn1.your-objectstorage.com
cache.nixos.org
releases.nixos.org
static.rust-lang.org
index.crates.io
static.crates.io
```

For `android`:

```
github.com
raw.githubusercontent.com
dl.google.com
```

For `pebble`:

```
github.com
raw.githubusercontent.com
sdk.repebble.com
developer.repebble.com
```

`developer.repebble.com` is the documentation, for the agent to read. `dash.repebble.com` is not needed: the script gets the SDK from `sdk.repebble.com` and checks it against known hashes.

Five of these are never allowed by default: `cache.nix.logos.co` (prebuilt Logos packages), `fsn1.your-objectstorage.com` (where that cache redirects every download; without it Nix would have to compile everything), `dl.google.com` (the Android SDK, and most of what Gradle gets from `maven.google.com`), and the two `repebble.com` hosts. The [docs](https://code.claude.com/docs/en/cloud-environments) list the others as allowed by **Allow package managers**, but [measurements in real sessions](https://github.com/pr0d1r2/claudinix/blob/main/docs/FACTS.md) found several refused until added by name. Listing them again does no harm.

### 3. Setup script

Paste this into **Setup script**, and put the options you want on the last line. They must match the domains you allowed in step 2:

```bash
#!/bin/bash
set -e
[ -d /opt/ca ] || git clone --depth 1 https://github.com/fryorcraken/ca /opt/ca
git -C /opt/ca pull --ff-only || true
/opt/ca/setup.sh logos
```

| Last line | Result |
| --- | --- |
| `/opt/ca/setup.sh logos` | Logos and pstack |
| `/opt/ca/setup.sh android` | Android and pstack |
| `/opt/ca/setup.sh pebble` | Pebble and pstack |
| `/opt/ca/setup.sh logos android` | both and pstack |
| `/opt/ca/setup.sh logos no-pstack` | Logos only |

### 4. Environment variables and plugins

Leave **Environment variables** empty: the script sets what it needs.

To use pstack's commands, such as `/poteto-mode`, add the plugin to your claude.ai account. Cloud sessions load plugins from there; [the docs](https://code.claude.com/docs/en/plugins/install) do not count on one installed by a script:

1. On [claude.ai/customize/plugins](https://claude.ai/customize/plugins), select **Add**, then **Add marketplace**, and enter `cursor/plugins`.
2. Add **pstack** from that marketplace.
3. Start a new session.

This applies to your whole account, including environments set up with `no-pstack`. Without it, pstack still works by asking for it in words ("use poteto mode"): the script installs its files and tells the agent where they are.

Do not put secrets in the script or the variables. Anyone who uses the environment can read them.

### 5. Save and check

Select **Add environment** (or **Save changes**), pick the environment in the selector, and start a session with:

> Run `ca-doctor` and show me its output.

It checks the installed tools and the main download hosts, and names what is missing.

To use the environment from the terminal with `claude --cloud`, choose it once with `/remote-env`.

### Updating

The result is cached for about two days if setup takes less than about five minutes. Changing the setup script or the allowed domains rebuilds it. To pick up a change in this repository sooner, edit the setup script; a comment such as `# rebuild 1` is enough. Only new sessions get the new version.

## Use it in a project

A [project](https://code.claude.com/docs/en/claude-projects) on claude.ai runs its threads in one environment. For a new or an existing project:

1. In **Project settings > Environment**, choose the environment configured above, and add the repositories you work on.
2. Add the instruction from [Prepare a Logos repository](#prepare-a-logos-repository) to each Logos repository's `CLAUDE.md`. Threads read that file, but do not run the repository's hooks.
3. Start a new thread. Threads that are already running keep their old setup.
4. Check it with:

   > Without fixing anything, run `ca-doctor` and show me its full output. Then tell me whether you had already run `ca-session-start`, and whether you have a `poteto-mode` skill.

## When something fails

`setup.sh` exits 0 even if a module fails, because a failing setup script can stop the session from starting. The agent is told about the failure in `/root/.claude/CLAUDE.md`, and the logs are in `/var/lib/ca`. To retry inside a session: `/opt/ca/setup.sh logos`. Only an unknown option exits non-zero.

Modules share a deadline of 280 seconds (`CA_DEADLINE`), so that the environment is cached. `logos` downloads the most: `logos android` took 212 seconds on 4 cores with a fast connection, and hit the deadline with a slow one (4 MB/s). If Basecamp is cut off, `ca-session-start` finishes it in the background of each session. Separate environments for `logos` and `android` leave more room. `pebble` adds little: alone, it took 24 seconds with a fast connection (240 MB).

## Prepare a Logos repository

`ca-session-start` must run once per session in a Logos repository, before Nix is used. The setup tells the agent so in the VM's own `CLAUDE.md`. To make sure, commit both of these to the repository.

In `CLAUDE.md`, which sessions and project threads read:

```markdown
- In a Claude cloud session, before any Nix command, run `ca-session-start` in this repository if it is installed (`command -v ca-session-start`), with a 10-minute timeout. Do it once per session.
```

In `.claude/settings.json`, a hook that runs it without relying on the agent. It does nothing on machines without this setup:

```json
{
  "hooks": {
    "SessionStart": [
      {
        "hooks": [
          { "type": "command", "command": "! command -v ca-session-start >/dev/null || ca-session-start", "timeout": 600 }
        ]
      }
    ]
  }
}
```

The hook does not run in sessions with several repositories or in a project's threads. Hooks written by a setup script do not run at all.

## Add an option

1. Write `modules/NAME.sh`. It runs as root under `set -euo pipefail`, with the helpers in [`lib/common.sh`](lib/common.sh).
2. Write `files/NAME.md`: what an agent should know, added to its instructions.
3. Add the name in [`setup.sh`](setup.sh).

## Tests

- `tests/android.sh`, after `setup.sh android`, builds a small app, then installs and uses it in the emulator.
- `tests/pebble.sh`, after `setup.sh pebble`, does the same on the three watches, in about 40 seconds. Give it a directory to keep the screenshots.

## Notes

- **Nix and GitHub.** The cloud refuses the source archives that Nix `github:` inputs download. `ca-nix-prefetch` fetches the same revisions over git and adds them to the Nix store, where Nix finds them by hash. The agent is told to run `ca-session-start`, which does this for the repository, before using Nix.
- **Emulator without KVM.** `ca-android` uses KVM if the VM has it and software emulation otherwise. On 4 cores without KVM, an API 34 emulator took 5 to 6 minutes to boot, and each look at the screen or tap by text about 20 seconds. Host rendering crashes there, so Android renders itself.
- **Cache keys.** The `public:` key in logos-basecamp's `flake.nix` does not match `cache.nix.logos.co/public`. The ones in [`modules/nix.sh`](modules/nix.sh) do, checked against live signatures.
- **logos-scaffold.** Always the latest release. It refuses a `scaffold.toml` from an older one: run `lgs init` in the project to migrate it. `lgs` runs through [a wrapper](bin/lgs) that makes Nix fetch `github:` flakes over git.
- **Pebble and Bluetooth.** An agent cannot test the phone disconnecting. `pebble emu-bt-connection --connected no` succeeds, but with SDK 4.44 the emulated watch reconnects at once and the app is never told.
- The `android` option accepts the Android SDK licence. The `pebble` option accepts Pebble's [terms of use](https://developer.repebble.com/legal/terms-of-use/index.html) and [developer licence](https://developer.repebble.com/legal/sdk-license/index.html).
- `CA_ANDROID_API`, `CA_ANDROID_ABI`, `CA_ANDROID_PLATFORM`, `CA_ANDROID_BUILD_TOOLS` and `CA_RUST_VERSION` change versions; set them in front of `setup.sh`.
