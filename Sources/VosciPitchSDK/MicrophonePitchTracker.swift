import AVFoundation
import Foundation

/// Layer 2: Optional plug-and-play `AVAudioEngine` microphone wrapper.
public final class MicrophonePitchTracker {
    private let audioEngine = AVAudioEngine()
    private let queue: DispatchQueue
    private var tracker: PitchTracker?
    private let baseConfig: PitchTrackerConfig
    private var isRunning = false

    public var onFrames: (([PitchFrame]) -> Void)?
    public var onProvisional: ((ProvisionalPitch) -> Void)?

    public init(
        config: PitchTrackerConfig = PitchTrackerConfig(sampleRate: 48_000),
        callbackQueue: DispatchQueue = .main
    ) {
        self.baseConfig = config
        self.queue = callbackQueue
    }

    public var licenseInfo: LicenseInfo? {
        tracker?.licenseInfo
    }

    public func setVibratoAware(_ enabled: Bool) {
        tracker?.vibratoAware = enabled
    }

    public func reset() {
        tracker?.reset()
    }

    public func start() throws {
        guard !isRunning else { return }
        let inputNode = audioEngine.inputNode
        let inputFormat = inputNode.outputFormat(forBus: 0)
        let sr = Float(inputFormat.sampleRate > 0 ? inputFormat.sampleRate : Double(baseConfig.sampleRate))

        var cfg = baseConfig
        cfg.sampleRate = sr
        let newTracker = PitchTracker(config: cfg)
        self.tracker = newTracker

        inputNode.installTap(onBus: 0, bufferSize: 1024, format: inputFormat) { [weak self] buffer, _ in
            guard let self = self, let tracker = self.tracker else { return }
            let frameLength = Int(buffer.frameLength)
            guard frameLength > 0, let channelData = buffer.floatChannelData else { return }

            let frames: [PitchFrame]
            if inputFormat.channelCount == 1 {
                let ptr = UnsafeBufferPointer(start: channelData[0], count: frameLength)
                frames = tracker.process(ptr)
            } else {
                let channels = Int(inputFormat.channelCount)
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
                self.queue.async {
                    if !frames.isEmpty {
                        self.onFrames?(frames)
                    }
                    if let live = live {
                        self.onProvisional?(live)
                    }
                }
            }
        }

        audioEngine.prepare()
        try audioEngine.start()
        isRunning = true
    }

    public func stop() {
        guard isRunning else { return }
        audioEngine.inputNode.removeTap(onBus: 0)
        audioEngine.stop()
        if let tail = tracker?.finish(), !tail.isEmpty {
            queue.async { [weak self] in
                self?.onFrames?(tail)
            }
        }
        isRunning = false
    }
}
