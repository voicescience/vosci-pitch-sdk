import Foundation

enum InitPing {
    private static let defaultEndpoint = URL(string: "https://developers.voicescience.org/v1/sdk/ping")!
    private static let lock = NSLock()
    private static var sentKeys = Set<String>()

    /// Disclosed, non-blocking, once-per-process init ping for Free/Eval builds only.
    /// Never runs when `shouldPingInit` is `false` (Debug/Simulator, Commercial, Enterprise).
    static func emitIfAllowed(
        shouldPingInit: Bool,
        tier: LicenseTier,
        bundleId: String,
        sdkVersion: String,
        endpoint: URL?
    ) {
        guard shouldPingInit else { return }

        let key = "\(bundleId)|\(tier.wireName)"
        lock.lock()
        let inserted = sentKeys.insert(key).inserted
        lock.unlock()
        guard inserted else { return }

        #if os(iOS)
        let platform = "ios"
        #else
        let platform = "desktop"
        #endif

        let payload: [String: String] = [
            "host": bundleId,
            "sdk_version": sdkVersion,
            "tier": tier.wireName,
            "platform": platform,
        ]
        guard let body = try? JSONSerialization.data(withJSONObject: payload) else {
            return
        }

        var request = URLRequest(url: endpoint ?? defaultEndpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = body
        request.timeoutInterval = 5

        let task = URLSession.shared.dataTask(with: request) { _, _, _ in }
        task.resume()
    }
}
