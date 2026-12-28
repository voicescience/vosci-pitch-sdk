# Changelog: VoSci Pitch SDK for Android

## 0.2.1

- Fixed: creating a tracker threw a `NullPointerException` on 64-bit ARM phones running Android 11 or later, which closed apps that didn't catch it. 0.2.0 can't be used on those phones. The Unity Android library was not affected.
- Commercial and Enterprise keys now keep working for 365 days after their end date, up from 60.
- `MicrophonePitchTracker` no longer leaks a tracker on each restart. If the microphone stops being readable it now stops and calls `onError`, instead of looping.
- The 64-bit libraries now load on devices with 16 KB memory pages, as Google Play requires. This also covers the Unity Android libraries.
- Licence version 3 states where the SDK runs without a key, and which packages send the start-up message.
