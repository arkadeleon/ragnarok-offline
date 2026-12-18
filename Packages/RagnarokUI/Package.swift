// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "RagnarokUI",
    platforms: [
        .macOS(.v15),
        .iOS(.v18),
        .visionOS(.v2),
    ],
    products: [
        .library(
            name: "RagnarokUI",
            targets: ["RagnarokUI"]
        ),
    ],
    targets: [
        .target(
            name: "RagnarokUI"
        ),
        .testTarget(
            name: "RagnarokUITests",
            dependencies: ["RagnarokUI"]
        ),
    ]
)
