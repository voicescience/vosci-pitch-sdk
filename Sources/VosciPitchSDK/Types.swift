import Foundation

public struct PitchTrackerConfig: Sendable {
    public var sampleRate: Float
    public var floorHz: Float
    public var ceilingHz: Float
    public var silenceDbfs: Float
    /// When `true` (default), `pitchHz` balances vibrato around the perceived pitch center
    /// while `rawF0Hz` always retains the raw settled contour.
    /// When `false`, `pitchHz == rawF0Hz` and `vibratoActive == false`.
    public var vibratoAware: Bool
    /// Signed offline license token (`vosci_sdk_v1.<payload>.<sig>`).
    /// Needed everywhere but the iOS Simulator, debug builds included.
    public var licenseKey: String?
    /// Optional override endpoint for the disclosed Free/Eval init ping.
    public var pingEndpoint: URL?

    public init(
        sampleRate: Float,
        floorHz: Float = 50.0,
        ceilingHz: Float = 2000.0,
        silenceDbfs: Float = -60.0,
        vibratoAware: Bool = true,
        licenseKey: String? = nil,
        pingEndpoint: URL? = nil
    ) {
        self.sampleRate = sampleRate
        self.floorHz = floorHz
        self.ceilingHz = ceilingHz
        self.silenceDbfs = silenceDbfs
        self.vibratoAware = vibratoAware
        self.licenseKey = licenseKey
        self.pingEndpoint = pingEndpoint
    }
}

public struct PitchFrame: Equatable, Sendable {
    public let timeS: Double
    public let pitchHz: Float
    public let rawF0Hz: Float
    public let provisionalHz: Float
    public let strength: Float
    public let rmsDbfs: Float
    public let vibratoActive: Bool
    public let voiced: Bool
}

public struct ProvisionalPitch: Equatable, Sendable {
    public let timeS: Double
    public let pitchHz: Float
    public let rmsDbfs: Float
    public let voiced: Bool
}

public enum LicenseStatusCode: Int32, Equatable, Sendable {
    case localDev = 0
    case valid = 1
    case gracePeriod = 2
    case unlicensed = 3
}

public enum LicenseTier: Int32, Equatable, Sendable {
    case local = 0
    case eval = 1
    case community = 2
    case commercial = 3
    case enterprise = 4
    case unlicensed = 5

    var wireName: String {
        switch self {
        case .local: return "local"
        case .eval: return "eval"
        case .community: return "community"
        case .commercial: return "commercial"
        case .enterprise: return "enterprise"
        case .unlicensed: return "unlicensed"
        }
    }
}

public struct LicenseInfo: Equatable, Sendable {
    public let status: LicenseStatusCode
    public let tier: LicenseTier
    public let unrestricted: Bool
    public let shouldPingInit: Bool
    public let engineVersion: String
}
