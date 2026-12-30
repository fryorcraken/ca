## Android apps in this environment

- Before calling a change to an app done, use it in the emulator: see the `verify-android-app` skill.
- The SDK is in `/opt/android-sdk` (`ANDROID_HOME`).
- Without KVM the emulator takes 5 to 6 minutes to boot. Run `ca-android start` as soon as you know you will need it, and build in the meantime.
