// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "RagnarokSprites",
    platforms: [
        .macOS(.v13),
        .iOS(.v16),
    ],
    products: [
        .library(
            name: "RagnarokSprites",
            targets: ["RagnarokSprites"]
        ),
    ],
    dependencies: [
        .package(path: "../RagnarokConstants"),
        .package(path: "../RagnarokCore"),
        .package(path: "../RagnarokFileFormats"),
        .package(path: "../RagnarokResources"),
        .package(path: "../RagnarokScript"),
    ],
    targets: [
        .target(
            name: "RagnarokSprites",
            dependencies: [
                "RagnarokConstants",
                "RagnarokCore",
                "RagnarokFileFormats",
                "RagnarokResources",
                "RagnarokScript",
            ]
        ),
        .testTarget(
            name: "RagnarokSpritesTests",
            dependencies: ["RagnarokSprites"]
        ),
    ]
)
