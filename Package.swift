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
            url: "https://github.com/voicescience/vosci-pitch-sdk/releases/download/0.2.0/VosciPitchFFI-0.2.0.xcframework.zip",
            checksum: "d57fa4cfc63a6bc713a50c5c89336db354924c8d624accd1ec97b368e4c6f4e4"
        ),
        .target(
            name: "VosciPitchSDK",
            dependencies: ["VosciPitchFFI"],
            linkerSettings: [
                .linkedFramework("CoreFoundation"),
                .linkedFramework("AVFoundation"),
            ]
        ),
    ]
)
