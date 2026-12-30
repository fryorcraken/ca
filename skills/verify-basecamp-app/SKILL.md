---
name: verify-basecamp-app
description: Run a Logos Basecamp app (a Qt/QML ui_qml module) headless and use it as a person would, by clicking, typing and taking screenshots. Use after building or changing a Basecamp module, to confirm that the feature works in the real app.
---

# Verify a Basecamp app

`ca-basecamp` drives the app through the QML inspector built into Basecamp. No display is needed.

1. From the module's repository, start it. The first run builds the module, so it can take minutes; run it in the background.

   ```sh
   ca-basecamp start              # nix run . , with the prebuilt Basecamp
   ca-basecamp start nix run .#x  # or any other command that opens the app
   ```

   To run Basecamp itself: `ca-basecamp start /opt/basecamp-dev/bin/logos-basecamp-dev --module "$(nix build .#install --no-link --print-out-paths)"`.

2. Look before acting: `ca-basecamp shot /tmp/before.png`, then read the image. `ca-basecamp texts` and `ca-basecamp list` say what is on screen.

   **The screenshot decides what a user can see and reach.** The inspector also reads and clicks elements hidden under a dialog or overlay, so `texts`, `wait` and `click` can succeed on something the user cannot get to. A fresh Basecamp opens on a "Welcome to Basecamp" overlay: `ca-basecamp click "Let's go"` and follow it until the screenshot shows the app.

3. Do what the user would do for the feature you changed:

   ```sh
   ca-basecamp click "Create"
   ca-basecamp type "hello"
   ca-basecamp wait "Created" 30
   ca-basecamp shot /tmp/after.png
   ```

   Click a text field before typing into it. `ca-basecamp raw COMMAND JSON` reaches every inspector command, such as `getProperties`, `setProperty` and `evaluate`.

4. Check the outcome, not only the click: read the screenshot, and look for QML errors with `ca-basecamp log 200 | grep -iE 'error|warning|qml'`. A click that succeeds says nothing about the backend call it made.

5. Try one failure too (empty input, a missing peer), then `ca-basecamp stop`.

To keep the check, write it as `tests/ui-tests.mjs` with the framework in `$LOGOS_QT_MCP/test-framework/framework.mjs`, and run it with `nix run .#ui-tests`.

For two instances at once, give each its own `QML_INSPECTOR_PORT` and its own `--user-dir`.

Report what you did and saw, with the screenshots. If the app would not start, say so; do not present a build or unit tests as a check of the app.
