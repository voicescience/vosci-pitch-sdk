// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "VosciPitchSDK",
    platforms: [
        .iOS(.v15),
        .macOS(.v13),
    ],
    products: [
        .library(
            name: "VosciPitchSDK",
            targets: ["VosciPitchSDK"]
        ),
    ],
    targets: [
        .binaryTarget(
            name: "VosciPitchFFI",
            url: "https://github.com/voicescience/vosci-pitch-sdk/releases/download/0.2.1/VosciPitchFFI-0.2.1.xcframework.zip",
            checksum: "a25d28d269f5fbee834c037a4f9395dda268f4b4d4ba481ca840ca738b07d89a"
        ),
        .target(
            name: "VosciPitchSDK",
            dependencies: ["VosciPitchFFI"],
            resources: [.process("PrivacyInfo.xcprivacy")],
            linkerSettings: [
                .linkedFramework("CoreFoundation"),
                .linkedFramework("AVFoundation"),
            ]
        ),
    ]
)
