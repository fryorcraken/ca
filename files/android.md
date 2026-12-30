## Android apps in this environment

- Before calling a change to an app done, use it in the emulator: follow the `verify-android-app` skill. If it is not among your skills, read `/opt/ca/skills/verify-android-app/SKILL.md`.
- The SDK is in `/opt/android-sdk` (`ANDROID_HOME`).
- Without KVM the emulator takes 5 to 6 minutes to boot. Run `ca-android start` as soon as you know you will need it, and build in the meantime.
