// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "RagnarokShaders",
    products: [
        .library(
            name: "RagnarokShaders",
            targets: ["RagnarokShaders"]
        ),
    ],
    targets: [
        .target(
            name: "RagnarokShaders",
            resources: [
                .process("Sprite/SpriteShaders.metal"),
                .process("TargetSelector/TargetSelectorShaders.metal"),
                .process("Tile/TileShaders.metal"),
            ]
        ),
        .testTarget(
            name: "RagnarokShadersTests",
            dependencies: ["RagnarokShaders"]
        ),
    ]
)
