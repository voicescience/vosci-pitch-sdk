# Changelog: VoSci Pitch SDK for iOS & macOS

## 0.2.1

- Commercial and Enterprise keys now keep working for 365 days after their end date, up from 60.
- iOS: `MicrophonePitchTracker` now sets up and activates the audio session, and asks for the microphone. An unusable input is an error instead of a crash, and `start()` works again after a failure.
- Interruptions and device changes stop capture and are reported through the new `onError`.
- Intel Macs and the Intel Simulator are supported: the libraries now hold x86_64 as well as arm64.
- Includes an Apple privacy manifest, `PrivacyInfo.xcprivacy`.
- Licence version 3 states where the SDK runs without a key, and which packages send the start-up message.
