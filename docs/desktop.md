# VoSci Pitch SDK — Desktop C ABI & Unity

Live singing pitch for desktop apps and Unity, on the device: pitch, voicing and whether vibrato is happening, 100 times a second.

Download `vosci-pitch-sdk-desktop-<version>.zip` from https://github.com/voicescience/vosci-pitch-sdk/releases. It holds:

- `include/vosci_pitch.h`, the C header
- `lib/macos/libvosci_pitch.dylib` (Apple silicon), `lib/windows/vosci_pitch.dll` (x64) and `lib/linux/libvosci_pitch.so` (x64)
- `unity/`, the C# wrapper with an optional microphone component

Get a key at https://developers.voicescience.org/sdk/. Give your app an ID when you ask for it, such as `com.example.app`: a key that names only websites does not work in desktop apps. Without a key there is no pitch; a 30-day evaluation key is free.

Audio never leaves the device, and the desktop and Unity libraries make no network requests.

## Unity

1. Copy `unity/Runtime/VosciPitchTracker.cs` into `Assets/`.
2. Copy the library for each platform into `Assets/Plugins/`. For Android, use the folders in `vosci-pitch-sdk-unity-android-<version>.zip`, under `Assets/Plugins/Android/`.
3. Add `VosciMicrophoneBehaviour` to a scene object and set its `LicenseKey`, or call `VosciPitchTracker.Process` with your own audio.

## C Quickstart

```c
#include "vosci_pitch.h"

VosciPitchConfig cfg = vosci_pitch_config_default(48000.0f);
VosciPitchHandle *tracker = vosci_pitch_create(&cfg, "vosci_sdk_v1...");

VosciPitchFrame frames[64];
size_t count = vosci_pitch_process(tracker, mono_pcm, num_samples, frames, 64);

/* Toggle vibrato balancing at runtime (0 = raw settled pitch only). */
vosci_pitch_set_vibrato_aware(tracker, 0);

vosci_pitch_destroy(tracker);
```
