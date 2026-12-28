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

It needs no bundler settings. It works with Vite, webpack 5, Next.js and a plain `<script type="module">`
from a CDN. The WASM is built into the package.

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

Call `createMicrophoneTracker` from a tap or click: Safari starts audio only there.

- `stop()` turns the microphone off and frees the tracker. It is safe to call more than once.
- To stop a tracker that is still starting, pass an `AbortSignal` as `signal`. The promise then rejects.
- If starting fails, the promise rejects and the microphone is released.
- `onError` is called when a running tracker stops by itself: the worklet crashed or the microphone went away.
- A stream or `AudioContext` that you pass in stays yours: the tracker doesn't stop or close it.

`onFrame` delivers settled frames. `onProvisional` delivers one live reading for each new analysis frame,
about 100 a second.

## Files, CDNs and Content-Security-Policy

- WebAssembly needs `'wasm-unsafe-eval'` in `script-src`.
- The audio worklet is a file of its own, `dist/worklet-processor.js`, loaded from wherever the package is.
- `blob:` in `script-src` is needed in two cases only: where that file can't be loaded from its own address
  (some development servers), and on a `localhost` page that loads the SDK from another origin, such as a CDN.
- To serve the files yourself, copy them to your site and pass their addresses: `workletUrl` for the worklet,
  and `wasmModule` for `@vosci/pitch-sdk/wasm` if you'd rather not use the built-in copy.

## Node

`createPitchTracker` loads in Node with no settings. A web licence names websites and Node has none, so there
is no pitch there. For programs outside a browser, use the desktop SDK.

## Licensing & Telemetry

- Unrestricted on `localhost`, `127.0.0.1`, `::1`, and `*.localhost`, going by where the page really is.
- Paid Commercial/Enterprise tokens disable the disclosed init ping completely.
- The licence token is checked on the page and again inside the worklet. Without a valid one there is no pitch, and the console says why.
- `license()` on either tracker reports what was decided: `status` is `"local_dev"`, `"valid"`, `"grace_period"`
  or `"unlicensed"`, and `warning` is the message to show. Only `"unlicensed"` gives no pitch.
- Free/Eval builds emit a single non-blocking init ping (`{ host, sdk_version, tier, platform: "wasm" }`) per page session.
- Audio never leaves the device.
