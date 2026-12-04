// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "RagnarokWorld",
    platforms: [
        .macOS(.v13),
        .iOS(.v16),
    ],
    products: [
        .library(
            name: "RagnarokWorld",
            targets: ["RagnarokWorld"]
        ),
    ],
    dependencies: [
        .package(path: "../RagnarokCore"),
        .package(path: "../RagnarokRenderAssets"),
        .package(path: "../RagnarokRendering"),
        .package(path: "../RagnarokShaders"),
    ],
    targets: [
        .target(
            name: "RagnarokWorld",
            dependencies: [
                "RagnarokCore",
                "RagnarokRenderAssets",
                "RagnarokRendering",
                "RagnarokShaders",
            ]
        ),
        .testTarget(
            name: "RagnarokWorldTests",
            dependencies: ["RagnarokWorld"]
        ),
    ]
)
