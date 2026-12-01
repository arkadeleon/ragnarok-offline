// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "RagnarokEffects",
    platforms: [
        .macOS(.v13),
        .iOS(.v16),
    ],
    products: [
        .library(
            name: "RagnarokEffects",
            targets: ["RagnarokEffects"]
        ),
    ],
    dependencies: [
        .package(path: "../RagnarokConstants"),
        .package(path: "../RagnarokCore"),
        .package(path: "../RagnarokFileFormats"),
        .package(path: "../RagnarokRenderAssets"),
        .package(path: "../RagnarokRendering"),
        .package(path: "../RagnarokResources"),
        .package(path: "../RagnarokScript"),
    ],
    targets: [
        .target(
            name: "RagnarokEffects",
            dependencies: [
                "RagnarokConstants",
                "RagnarokCore",
                "RagnarokFileFormats",
                "RagnarokRenderAssets",
                "RagnarokRendering",
                "RagnarokResources",
                "RagnarokScript",
            ],
            resources: [
                .process("Core/Rendering/STREffectShaders.metal"),
                .process("Core/Rendering/EffectPrimitiveShaders.metal"),
            ]
        ),
        .testTarget(
            name: "RagnarokEffectsTests",
            dependencies: ["RagnarokEffects"]
        ),
    ]
)
