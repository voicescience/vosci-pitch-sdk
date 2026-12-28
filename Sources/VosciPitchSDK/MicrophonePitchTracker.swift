import AVFoundation
import Foundation

/// Why `MicrophonePitchTracker` could not start, or stopped on its own.
public enum MicrophonePitchTrackerError: Error, Equatable, Sendable {
    case permissionDenied
    /// There is no microphone to read from.
    case noInput
    /// A call, Siri or another app took the audio. Call `start()` again when it is over.
    case interrupted
    /// The audio device changed, for example a headset was unplugged. `start()` uses the new one.
    case routeChanged
}

/// Layer 2: Optional plug-and-play `AVAudioEngine` microphone wrapper.
///
/// On iOS it sets the app's `AVAudioSession` to play and record in measurement mode, so that the
/// system does not process the voice, and deactivates the session when it stops.
public final class MicrophonePitchTracker {
    private let queue: DispatchQueue
    private let baseConfig: PitchTrackerConfig
    private let lock = NSRecursiveLock()
    private var tracker: PitchTracker?
    /// Present only while capturing. Each start takes a new engine, which has the current device's format.
    private var audioEngine: AVAudioEngine?
    private var observers: [NSObjectProtocol] = []
    private var awaitingPermission = false

    public var onFrames: (([PitchFrame]) -> Void)?
    public var onProvisional: ((ProvisionalPitch) -> Void)?
    /// Capture that was running, or was waiting for permission, has stopped.
    public var onError: ((Error) -> Void)?

    public init(
        config: PitchTrackerConfig = PitchTrackerConfig(sampleRate: 48_000),
        callbackQueue: DispatchQueue = .main
    ) {
        self.baseConfig = config
        self.queue = callbackQueue
    }

    deinit {
        stop()
    }

    public var licenseInfo: LicenseInfo? {
        lock.withLock { tracker?.licenseInfo }
    }

    public func setVibratoAware(_ enabled: Bool) {
        lock.withLock { tracker?.vibratoAware = enabled }
    }

    public func reset() {
        lock.withLock { tracker?.reset() }
    }

    /// Starts capture. On iOS, if the user has not yet answered the microphone question, this asks
    /// it and returns; capture starts on a yes, and `onError` reports anything else.
    public func start() throws {
        lock.lock()
        defer { lock.unlock() }
        guard audioEngine == nil, !awaitingPermission else { return }
        #if os(iOS)
        switch AVCaptureDevice.authorizationStatus(for: .audio) {
        case .authorized:
            break
        case .notDetermined:
            awaitingPermission = true
            AVCaptureDevice.requestAccess(for: .audio) { [weak self] granted in
                DispatchQueue.main.async { self?.permissionAnswered(granted) }
            }
            return
        default:
            throw MicrophonePitchTrackerError.permissionDenied
        }
        #endif
        try startCapture()
    }

    public func stop() {
        lock.lock()
        defer { lock.unlock() }
        awaitingPermission = false
        guard let engine = audioEngine else { return }
        audioEngine = nil
        observers.forEach(NotificationCenter.default.removeObserver)
        observers = []
        Self.release(engine, tapped: true)
        if let tail = tracker?.finish(), !tail.isEmpty {
            let deliver = onFrames
            queue.async { deliver?(tail) }
        }
    }

    static func checkInput(sampleRate: Double, channelCount: AVAudioChannelCount) throws {
        // Installing a tap with such a format raises an exception that Swift cannot catch.
        guard sampleRate > 0, channelCount > 0 else { throw MicrophonePitchTrackerError.noInput }
    }

    private func startCapture() throws {
        let engine = AVAudioEngine()
        var tapped = false
        do {
            #if os(iOS)
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(
                .playAndRecord,
                mode: .measurement,
                options: [.defaultToSpeaker, .allowBluetoothA2DP, .mixWithOthers]
            )
            try session.setActive(true)
            #endif

            let inputNode = engine.inputNode
            let format = inputNode.outputFormat(forBus: 0)
            try Self.checkInput(sampleRate: format.sampleRate, channelCount: format.channelCount)

            var cfg = baseConfig
            cfg.sampleRate = Float(format.sampleRate)
            let newTracker = PitchTracker(config: cfg)
            tracker = newTracker

            inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
                self?.consume(buffer, with: newTracker)
            }
            tapped = true

            engine.prepare()
            try engine.start()
        } catch {
            Self.release(engine, tapped: tapped)
            throw error
        }
        audioEngine = engine
        observe(engine)
    }

    private static func release(_ engine: AVAudioEngine, tapped: Bool) {
        if tapped {
            engine.inputNode.removeTap(onBus: 0)
        }
        engine.stop()
        #if os(iOS)
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        #endif
    }

    private func consume(_ buffer: AVAudioPCMBuffer, with tracker: PitchTracker) {
        let frameLength = Int(buffer.frameLength)
        guard frameLength > 0, let channelData = buffer.floatChannelData else { return }

        let channels = Int(buffer.format.channelCount)
        let frames: [PitchFrame]
        if channels == 1 {
            frames = tracker.process(UnsafeBufferPointer(start: channelData[0], count: frameLength))
        } else {
            var mono = [Float](repeating: 0, count: frameLength)
            for c in 0..<channels {
                let src = channelData[c]
                for i in 0..<frameLength {
                    mono[i] += src[i]
                }
            }
            let inv = 1.0 / Float(channels)
            for i in 0..<frameLength {
                mono[i] *= inv
            }
            frames = tracker.process(mono)
        }

        let live = tracker.latestProvisional()
        if !frames.isEmpty || live != nil {
            queue.async { [weak self] in
                guard let self = self else { return }
                if !frames.isEmpty {
                    self.onFrames?(frames)
                }
                if let live = live {
                    self.onProvisional?(live)
                }
            }
        }
    }

    #if os(iOS)
    private func permissionAnswered(_ granted: Bool) {
        lock.lock()
        defer { lock.unlock() }
        // `stop()` was called while the question was on screen.
        guard awaitingPermission else { return }
        awaitingPermission = false
        do {
            guard granted else { throw MicrophonePitchTrackerError.permissionDenied }
            try startCapture()
        } catch {
            report(error)
        }
    }
    #endif

    private func observe(_ engine: AVAudioEngine) {
        // Handled later on the main queue: releasing an engine inside its own notification can deadlock.
        func on(_ name: Notification.Name, _ cause: @escaping (Notification, AVAudioEngine) -> MicrophonePitchTrackerError?) {
            observers.append(
                NotificationCenter.default.addObserver(forName: name, object: nil, queue: nil) { [weak self, weak engine] note in
                    DispatchQueue.main.async {
                        guard let self = self, let engine = engine, let error = cause(note, engine) else { return }
                        self.stop(engine, because: error)
                    }
                }
            )
        }

        // The engine stops itself when the device or its format changes.
        on(.AVAudioEngineConfigurationChange) { note, engine in
            (note.object as? AVAudioEngine) === engine && !engine.isRunning ? .routeChanged : nil
        }
        #if os(iOS)
        on(AVAudioSession.interruptionNotification) { note, _ in
            let type = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
            return type == AVAudioSession.InterruptionType.began.rawValue ? .interrupted : nil
        }
        on(AVAudioSession.mediaServicesWereResetNotification) { _, _ in .interrupted }
        on(AVAudioSession.routeChangeNotification) { note, _ in
            let reason = note.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt
            return reason == AVAudioSession.RouteChangeReason.oldDeviceUnavailable.rawValue ? .routeChanged : nil
        }
        #endif
    }

    private func stop(_ engine: AVAudioEngine, because error: MicrophonePitchTrackerError) {
        lock.lock()
        defer { lock.unlock() }
        guard engine === audioEngine else { return }
        stop()
        report(error)
    }

    private func report(_ error: Error) {
        let deliver = onError
        queue.async { deliver?(error) }
    }
}
