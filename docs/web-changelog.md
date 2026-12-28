# Changelog: VoSci Pitch SDK for the web

## 0.2.1

- Fixed: the SDK failed to start in Vite's development server.
- No bundler settings are needed. It works with Vite, webpack 5, Next.js and a plain `<script type="module">` from a CDN. The WASM is now built into the package, which makes the download larger.
- `stop()` turns the microphone off and frees the tracker, and can be called more than once. If starting fails, the microphone is released.
- New options: `signal` stops a tracker that is still starting, and `onError` reports one that stops by itself.
- Removed: the `@vosci/pitch-sdk/worklet` entry. `createMicrophoneTracker` loads the worklet itself, and `workletUrl` takes the address of your own copy.
- Commercial and Enterprise keys now keep working for 365 days after their end date, up from 60.
- Licence version 3 states where the SDK runs without a key, and which packages send the start-up message.
