import Foundation
import os
import VosciPitchC

/// Layer 1: Pure `process(pcm)` vibrato-aware pitch tracker with zero OS audio-session dependencies.
///
/// Safe to use from several threads: audio arrives on one while the interface resets or reads on another.
public final class PitchTracker {
    public static let sdkVersion = "0.1.0"

    private static let logger = Logger(subsystem: "org.voicescience.pitchsdk", category: "license")
    private static let warnLock = NSLock()
    private static var loggedWarnings = Set<String>()

    private let lock = NSLock()
    private let handle: OpaquePointer
    private let cachedLicense: LicenseInfo
    private let cachedWarning: String?
    private var frameScratch: [VosciPitchFrame]

    public static var engineVersion: String {
        guard let ptr = vosci_pitch_engine_version() else { return "unknown" }
        return String(cString: ptr)
    }

    public init(config: PitchTrackerConfig) {
        var cCfg = vosci_pitch_config_default(config.sampleRate)
        cCfg.floor_hz = config.floorHz
        cCfg.ceiling_hz = config.ceilingHz
        cCfg.silence_dbfs = config.silenceDbfs
        cCfg.vibrato_aware = config.vibratoAware ? 1 : 0

        let created: OpaquePointer?
        if let key = config.licenseKey {
            created = key.withCString { cKey in
                vosci_pitch_create(&cCfg, cKey)
            }
        } else {
            created = vosci_pitch_create(&cCfg, nil)
        }
        precondition(created != nil, "vosci_pitch_create returned nil")
        let handle = created!
        self.handle = handle
        self.frameScratch = Array(
            repeating: VosciPitchFrame(
                time_s: 0,
                pitch_hz: 0,
                raw_f0_hz: 0,
                provisional_hz: 0,
                strength: 0,
                rms_dbfs: 0,
                vibrato_active: 0,
                voiced: 0
            ),
            count: 64
        )

        let rawInfo = vosci_pitch_license_info(handle)
        let license = LicenseInfo(
            status: LicenseStatusCode(rawValue: rawInfo.status_code) ?? .unlicensedGrace,
            tier: LicenseTier(rawValue: rawInfo.tier) ?? .unlicensed,
            unrestricted: rawInfo.unrestricted != 0,
            shouldPingInit: rawInfo.should_ping_init != 0,
            engineVersion: Self.engineVersion
        )
        self.cachedLicense = license

        let warn = Self.readString { buf, len in vosci_pitch_warning(handle, buf, len) }
        self.cachedWarning = warn.isEmpty ? nil : warn
        if let w = self.cachedWarning {
            Self.logWarningOnce(w)
        }

        let bundleId = Self.readString { buf, len in vosci_pitch_bundle_id(handle, buf, len) }
        InitPing.emitIfAllowed(
            shouldPingInit: license.shouldPingInit,
            tier: license.tier,
            bundleId: bundleId,
            sdkVersion: Self.sdkVersion,
            endpoint: config.pingEndpoint
        )
    }

    deinit {
        vosci_pitch_destroy(handle)
    }

    public var licenseInfo: LicenseInfo {
        cachedLicense
    }

    public var warning: String? {
        cachedWarning
    }

    public var vibratoAware: Bool {
        get { lock.withLock { vosci_pitch_vibrato_aware(handle) != 0 } }
        set { lock.withLock { vosci_pitch_set_vibrato_aware(handle, newValue ? 1 : 0) } }
    }

    /// Push mono Float32 PCM samples and return all newly settled 10 ms frames.
    public func process(_ samples: [Float]) -> [PitchFrame] {
        guard !samples.isEmpty else { return [] }
        return samples.withUnsafeBufferPointer { buf in
            process(buf)
        }
    }

    /// Zero-copy overload for real-time audio callbacks.
    public func process(_ buffer: UnsafeBufferPointer<Float>) -> [PitchFrame] {
        guard let base = buffer.baseAddress, buffer.count > 0 else { return [] }
        lock.lock()
        defer { lock.unlock() }
        var out: [PitchFrame] = []
        let first = frameScratch.withUnsafeMutableBufferPointer { dst in
            vosci_pitch_process(handle, base, UInt(buffer.count), dst.baseAddress, UInt(dst.count))
        }
        appendFrames(count: Int(first), into: &out)
        drainRemaining(into: &out)
        return out
    }

    /// Flush remaining lookahead frames at the end of an utterance or recording.
    public func finish() -> [PitchFrame] {
        lock.lock()
        defer { lock.unlock() }
        var out: [PitchFrame] = []
        let first = frameScratch.withUnsafeMutableBufferPointer { dst in
            vosci_pitch_finish(handle, dst.baseAddress, UInt(dst.count))
        }
        appendFrames(count: Int(first), into: &out)
        drainRemaining(into: &out)
        return out
    }

    /// Instant, zero-lookahead pitch reading for live UI cursors.
    public func latestProvisional() -> ProvisionalPitch? {
        lock.lock()
        defer { lock.unlock() }
        var raw = VosciProvisionalPitch(time_s: 0, pitch_hz: 0, rms_dbfs: 0, voiced: 0)
        guard vosci_pitch_latest_provisional(handle, &raw) != 0 else {
            return nil
        }
        return ProvisionalPitch(
            timeS: raw.time_s,
            pitchHz: raw.pitch_hz,
            rmsDbfs: raw.rms_dbfs,
            voiced: raw.voiced != 0
        )
    }

    public func reset() {
        lock.withLock { vosci_pitch_reset(handle) }
    }

    private func drainRemaining(into out: inout [PitchFrame]) {
        while vosci_pitch_pending_frames(handle) > 0 {
            let n = frameScratch.withUnsafeMutableBufferPointer { dst in
                vosci_pitch_drain(handle, dst.baseAddress, UInt(dst.count))
            }
            if n == 0 { break }
            appendFrames(count: Int(n), into: &out)
        }
    }

    private func appendFrames(count: Int, into out: inout [PitchFrame]) {
        guard count > 0 else { return }
        out.reserveCapacity(out.count + count)
        for i in 0..<count {
            let f = frameScratch[i]
            out.append(
                PitchFrame(
                    timeS: f.time_s,
                    pitchHz: f.pitch_hz,
                    rawF0Hz: f.raw_f0_hz,
                    provisionalHz: f.provisional_hz,
                    strength: f.strength,
                    rmsDbfs: f.rms_dbfs,
                    vibratoActive: f.vibrato_active != 0,
                    voiced: f.voiced != 0
                )
            )
        }
    }

    private static func readString(_ call: (UnsafeMutablePointer<CChar>?, UInt) -> UInt) -> String {
        let needed = Int(call(nil, 0))
        guard needed > 0 else { return "" }
        var buf = [CChar](repeating: 0, count: needed + 1)
        _ = buf.withUnsafeMutableBufferPointer { ptr in
            call(ptr.baseAddress, UInt(ptr.count))
        }
        return String(cString: buf)
    }

    private static func logWarningOnce(_ message: String) {
        warnLock.lock()
        let isNew = loggedWarnings.insert(message).inserted
        warnLock.unlock()
        if isNew {
            logger.warning("\(message, privacy: .public)")
        }
    }
}
