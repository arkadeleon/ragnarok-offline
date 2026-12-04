// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "RagnarokGame",
    defaultLocalization: "en",
    platforms: [
        .macOS(.v15),
        .iOS(.v18),
        .visionOS(.v2),
    ],
    products: [
        .library(
            name: "RagnarokGame",
            targets: ["RagnarokGame"]
        ),
    ],
    dependencies: [
        .package(path: "../RagnarokConstants"),
        .package(path: "../RagnarokCore"),
        .package(path: "../RagnarokEffects"),
        .package(path: "../RagnarokFileFormats"),
        .package(path: "../RagnarokLocalization"),
        .package(path: "../RagnarokModels"),
        .package(path: "../RagnarokNetwork"),
        .package(path: "../RagnarokPackets"),
        .package(path: "../RagnarokRenderAssets"),
        .package(path: "../RagnarokRendering"),
        .package(path: "../RagnarokResources"),
        .package(path: "../RagnarokScript"),
        .package(path: "../RagnarokSprites"),
        .package(path: "../RagnarokWorld"),
    ],
    targets: [
        .target(
            name: "RagnarokGame",
            dependencies: [
                "RagnarokConstants",
                "RagnarokCore",
                "RagnarokEffects",
                "RagnarokFileFormats",
                "RagnarokLocalization",
                "RagnarokModels",
                "RagnarokNetwork",
                "RagnarokPackets",
                "RagnarokRenderAssets",
                "RagnarokRendering",
                "RagnarokResources",
                "RagnarokScript",
                "RagnarokSprites",
                "RagnarokWorld",
            ],
            resources: [
                .process("Engine/Rendering/SpriteShaders.metal"),
                .process("Engine/Rendering/TargetSelectorShaders.metal"),
                .process("Engine/Rendering/TileShaders.metal"),
            ]
        ),
        .testTarget(
            name: "RagnarokGameTests",
            dependencies: ["RagnarokGame"]
        ),
    ]
)
