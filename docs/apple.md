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
    .package(url: "https://github.com/voicescience/vosci-pitch-sdk", from: "0.2.1"),
],
```

It needs iOS 15 or macOS 13. Macs and the Simulator may be Apple silicon or Intel. Get a key for your bundle ID at https://developers.voicescience.org/sdk/. For the microphone, add `NSMicrophoneUsageDescription` to your `Info.plist`.

## Privacy manifest

The package includes `PrivacyInfo.xcprivacy`: no tracking, the file-timestamp API reason `C617.1`, and the start-up message described in the licence as unlinked "other data" for analytics. Commercial and Enterprise keys send no message. If you link the XCFramework yourself, add the copy inside it to your app.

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
mic.onError = { error in
    print("capture stopped:", error)
}
try mic.start()
// ...
mic.stop()
```

On iOS `start()` sets the app's `AVAudioSession` to `.playAndRecord` in `.measurement` mode, mixing with other audio, and asks for the microphone if the user has not been asked. In that case it returns first and captures after a yes. An interruption or a device that goes away stops capture and calls `onError`; call `start()` again to resume.
