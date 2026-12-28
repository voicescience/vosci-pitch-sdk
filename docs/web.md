# `@vosci/pitch-sdk`

Live singing pitch in the browser, on the device: pitch, voicing and whether vibrato is happening, 100 times a second.

- **On the device:** audio never leaves it.
- **Zero runtime npm dependencies.**
- **Two layers:**
  1. Pure `process(pcm)` DSP core (`createPitchTracker`) with zero Web Audio API requirements.
  2. Plug-and-play `AudioWorklet` + microphone wrapper (`createMicrophoneTracker`).

## Install

```bash
npm install @vosci/pitch-sdk
```

It runs without a key on `localhost`. For a public site, get a key at https://developers.voicescience.org/sdk/.

## Layer 1: Pure `process(pcm)`

```ts
import { createPitchTracker } from "@vosci/pitch-sdk";

const tracker = await createPitchTracker({
  sampleRate: 48000,
  vibratoAware: true, // default; set false for raw settled pitch only
  licenseKey: "vosci_sdk_v1...", // optional on localhost / 127.0.0.1
});

const frames = tracker.process(monoFloat32Chunk);
const liveCursor = tracker.latestProvisional();

// Toggle vibrato balancing at runtime without recreating the tracker.
tracker.setVibratoAware(false);

const tail = tracker.finish();
tracker.dispose();
```

Each `PitchFrame` contains:
`{ timeS, pitchHz, rawF0Hz, provisionalHz, strength, rmsDbfs, vibratoActive, voiced }`.

## Layer 2: Plug-and-Play Microphone (`AudioWorklet`)

```ts
import { createMicrophoneTracker } from "@vosci/pitch-sdk";

const mic = await createMicrophoneTracker({
  licenseKey: "vosci_sdk_v1...",
  onFrame(frames) {
    for (const f of frames) {
      if (f.voiced) console.log(f.timeS, f.pitchHz, f.vibratoActive);
    }
  },
  onProvisional(live) {
    if (live.voiced) console.log("live:", live.pitchHz);
  },
});

await mic.stop();
```

## Licensing & Telemetry

- Unrestricted on `localhost`, `127.0.0.1`, `::1`, and `*.localhost`.
- Paid Commercial/Enterprise tokens disable the disclosed init ping completely.
- The licence token is checked on the page and again inside the worklet. Without a valid one there is no pitch, and the console says why.
- Free/Eval builds emit a single non-blocking init ping (`{ host, sdk_version, tier, platform: "wasm" }`) per page session.
- Audio never leaves the device.
