---
name: verify-android-app
description: Install an Android app in an emulator and use it as a person would, by tapping, typing and taking screenshots. Use after building or changing an Android app, to confirm that the feature works in the running app.
---

# Verify an Android app

`ca-android` runs a headless emulator and drives it. Run it without arguments for every command.

1. Boot the emulator first, and build while it boots. Without KVM it takes minutes.

   ```sh
   ca-android start
   ./gradlew assembleDebug
   ca-android wait        # returns when it is usable; repeat it if it times out
   ```

2. Install and open the app. An app with native libraries needs the emulator's ABI: `cat /opt/android-sdk/ca-image` prints its API level and ABI.

   ```sh
   ca-android install app/build/outputs/apk/debug/app-debug.apk
   ca-android launch com.example.app
   ca-android expect "Welcome" 120
   ```

3. Look before acting: `ca-android shot /tmp/before.png`, then read the image. `ca-android texts` lists what is on screen, with positions.

4. Do what the user would do for the feature you changed:

   ```sh
   ca-android tap "Sign in"
   ca-android type "alice"
   ca-android key ENTER
   ca-android expect "Hello alice" 60
   ca-android shot /tmp/after.png
   ```

5. Check the outcome: read the screenshot, and look for crashes with `ca-android logs com.example.app`. Try one failure too, such as empty input, and press `ca-android key BACK` once.

Software emulation is slow: allow 5 to 6 minutes for the boot and about 20 seconds for each `texts`, `expect` or `tap TEXT`. `tap X Y` with positions from `texts` is quicker. Wait with `expect` instead of fixed sleeps, and do not report slowness as a bug in the app. Leave the emulator running between checks; `ca-android stop` frees its memory.

Report what you did and saw, with the screenshots. If the emulator would not boot, say so; do not present a build or unit tests as a check of the app.
