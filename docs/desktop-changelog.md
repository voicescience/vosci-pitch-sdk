# Changelog: VoSci Pitch SDK for Desktop and Unity

## 0.2.1

- Commercial and Enterprise keys now keep working for 365 days after their end date, up from 60.
- Unity: `VosciMicrophoneBehaviour` can now be added to a scene. It is in its own file, `unity/Runtime/VosciMicrophoneBehaviour.cs`; copy both files.
- Unity: the component asks for microphone permission on Android and iOS, and reports a missing microphone through `Failed`.
- Unity: the Android 64-bit libraries now load on devices with 16 KB memory pages.
- Intel Macs are supported: the macOS libraries are now universal.
- Licence version 3 states where the SDK runs without a key, and which packages send the start-up message.
