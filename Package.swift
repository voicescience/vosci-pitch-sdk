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
            url: "https://github.com/voicescience/vosci-pitch-sdk/releases/download/0.1.0/VosciPitchFFI-0.1.0.xcframework.zip",
            checksum: "42a2079a11f0524226988740c91df42732b65c9272dfe2e7c6d8bc37e80f6928"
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
