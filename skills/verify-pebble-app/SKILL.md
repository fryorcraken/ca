---
name: verify-pebble-app
description: Install a Pebble watchapp or watchface in emulated watches and use it as a person would, by pressing buttons, sending messages and taking screenshots. Use after building or changing a Pebble app, to confirm that the feature works on every watch model.
---

# Verify a Pebble app

`ca-pebble` runs headless emulated watches and drives them. Run it without arguments for every command.

| Watch | Model | Screen |
| --- | --- | --- |
| `emery` | Pebble Time 2 | 200 x 228, colour, touch |
| `gabbro` | Pebble Round 2 | 260 x 260, round, colour, touch |
| `flint` | Pebble 2 Duo | 144 x 168, black and white |

1. Build, and install on every model in the app's `targetPlatforms`. `all` uses the three at once; without a watch name, commands go to `emery`.

   ```sh
   pebble build
   ca-pebble all install     # boots the watches, then opens the app
   ca-pebble all shot        # /tmp/pebble-emery.png, -gabbro.png, -flint.png
   ```

2. Read each screenshot. Look for text that is cut off at the edge of the round screen, or unreadable without colour.

3. Do what the user would do for the feature you changed:

   ```sh
   ca-pebble all press down 2
   ca-pebble all press select
   ca-pebble all hold select        # long press
   ca-pebble all message Text=hello # from the phone, by the names in messageKeys
   ca-pebble all shot
   ```

   `message` sends digits as a signed integer and anything else as a string. For other types use `pebble send-app-message`. It does not tell whether the app took the message, so look at the screen.

4. Check the outcome: read the screenshots, and read `ca-pebble all logs` for errors and crashes. Try one failure too, such as a message the app does not expect, and press `back` once: it should leave the app or go up one screen.

More input is available from the tool, such as `pebble emu-battery`, `emu-tap`, `emu-accel` and `emu-app-config`. Give each `--emulator WATCH`, and do not add `--vnc`: it restarts the watch.

**The phone disconnecting cannot be tested here.** `pebble emu-bt-connection --connected no` succeeds, but the emulated watch reconnects at once and the app's connection handler is not called (seen with SDK 4.44). Say that this part is untested; do not present the command as a check.

If a watch misbehaves, run `ca-pebble WATCH wipe` and install again. Do not use `pebble wipe`, which clears all watches.

Report what you did and saw on each model, with the screenshots. If a watch would not boot, say so; do not present a build as a check of the app.
