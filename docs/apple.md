# `VosciPitchSDK` (iOS & macOS)

Live singing pitch on iOS and macOS, on the device: pitch, voicing and whether vibrato is happening, 100 times a second.

- **On the device:** audio never leaves it.
- **Runs without a key** in the iOS Simulator. On a device or a Mac it gives no pitch without one; a 30-day evaluation key is free.
- **Two layers:**
  1. Pure `PitchTracker` (`process([Float])` / zero-copy `UnsafeBufferPointer<Float>`).
  2. Optional `MicrophonePitchTracker` (`AVAudioEngine`).

## Install

In Xcode choose File > Add Package Dependencies and enter `https://github.com/voicescience/vosci-pitch-sdk`, or add it to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/voicescience/vosci-pitch-sdk", from: "0.2.0"),
],
```

It needs iOS 15 or macOS 13, on Apple silicon. Get a key for your bundle ID at https://developers.voicescience.org/sdk/. For the microphone, add `NSMicrophoneUsageDescription` to your `Info.plist`.

## Layer 1: Pure `process(pcm)`

```swift
import VosciPitchSDK

let tracker = PitchTracker(
    config: PitchTrackerConfig(
        sampleRate: 48_000,
        vibratoAware: true, // set false for raw settled pitch only
        licenseKey: "vosci_sdk_v1..."
    )
)

let frames = tracker.process(monoSamples)
if let live = tracker.latestProvisional(), live.voiced {
    print("live Hz:", live.pitchHz)
}
tracker.vibratoAware = false // toggle at runtime
let tail = tracker.finish()
```

## Layer 2: Plug-and-Play Microphone (`AVAudioEngine`)

```swift
import VosciPitchSDK

let mic = MicrophonePitchTracker(
    config: PitchTrackerConfig(sampleRate: 48_000, licenseKey: "vosci_sdk_v1...")
)
mic.onFrames = { frames in
    for frame in frames where frame.voiced {
        print(frame.timeS, frame.pitchHz, frame.vibratoActive)
    }
}
try mic.start()
```
