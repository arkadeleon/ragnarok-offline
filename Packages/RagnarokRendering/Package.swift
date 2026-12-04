// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "RagnarokRendering",
    platforms: [
        .macOS(.v13),
        .iOS(.v16),
    ],
    products: [
        .library(
            name: "RagnarokRendering",
            targets: ["RagnarokRendering"]
        ),
    ],
    dependencies: [
        .package(path: "../RagnarokCore"),
    ],
    targets: [
        .target(
            name: "RagnarokRendering",
            dependencies: [
                "RagnarokCore",
            ]
        ),
        .testTarget(
            name: "RagnarokRenderingTests",
            dependencies: ["RagnarokRendering"]
        ),
    ]
)
