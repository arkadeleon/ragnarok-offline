// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "RagnarokServerConfiguration",
    defaultLocalization: "en",
    platforms: [
        .macOS(.v13),
        .iOS(.v16),
    ],
    products: [
        .library(
            name: "RagnarokServerConfiguration",
            targets: ["RagnarokServerConfiguration"]
        ),
    ],
    targets: [
        .target(
            name: "RagnarokServerConfiguration",
            resources: [
                .process("Resources"),
            ]
        ),
        .testTarget(
            name: "RagnarokServerConfigurationTests",
            dependencies: ["RagnarokServerConfiguration"]
        ),
    ]
)
