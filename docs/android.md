# VoSci Pitch SDK for Android

Live singing pitch on Android (`minSdk 23`), on the device: pitch, voicing and whether vibrato is happening, 100 times a second.

- **On the device:** audio never leaves it.
- **Runs without a key** in debug builds. A release build gives no pitch without one.
- **Zero forced permissions:** Layer 1 (`PitchTracker`) adds no permissions or runtime Android dependencies. Layer 2 (`MicrophonePitchTracker`) uses `AudioRecord` and expects the host app to request `android.permission.RECORD_AUDIO`.

## Installation

Download `vosci-pitch-sdk-android-<version>.aar` from https://github.com/voicescience/vosci-pitch-sdk/releases into `app/libs/` and add:

```kotlin
dependencies {
    implementation(files("libs/vosci-pitch-sdk-android-<version>.aar"))
}
```

Debug builds run without a key. For a release build, get a key for your application ID at https://developers.voicescience.org/sdk/.

## Layer 1: Pure `process(pcm)`

```kotlin
import org.voicescience.pitchsdk.PitchTracker
import org.voicescience.pitchsdk.PitchTrackerConfig

val tracker = PitchTracker(
    context = context,
    config = PitchTrackerConfig(
        sampleRate = 48_000f,
        vibratoAware = true, // set false for raw settled pitch only
        licenseKey = "vosci_sdk_v1...",
    ),
)

val frames = tracker.process(monoPcm)
val live = tracker.latestProvisional()
if (live != null && live.voiced) {
    println("live Hz: ${live.pitchHz}")
}

tracker.vibratoAware = false // toggle at runtime
val tail = tracker.finish()
tracker.close()
```

## Layer 2: Plug-and-Play Microphone (`AudioRecord`)

Requires `android.permission.RECORD_AUDIO` granted by your app:

```kotlin
import org.voicescience.pitchsdk.MicrophonePitchTracker
import org.voicescience.pitchsdk.PitchTrackerConfig

val mic = MicrophonePitchTracker(
    context = context,
    config = PitchTrackerConfig(
        sampleRate = 48_000f,
        licenseKey = "vosci_sdk_v1...",
    ),
)
mic.onFrames = { frames ->
    for (frame in frames) {
        if (frame.voiced) {
            println("${frame.timeS} ${frame.pitchHz} vibrato=${frame.vibratoActive}")
        }
    }
}
mic.onError = { error ->
    println("capture stopped: $error") // call start() to try again
}
mic.start()
// ...
mic.close()
```

## Disclosed Free/Eval Init Ping

On Free (`eval`, `community`) and unlicensed release builds, the SDK sends a single non-blocking, once-per-process POST to `https://developers.voicescience.org/v1/sdk/ping` containing only `{ host, sdk_version, tier, platform }`. Debug builds and paid Commercial/Enterprise keys never ping. Offline apps or apps without `INTERNET` permission ignore any failure silently.
