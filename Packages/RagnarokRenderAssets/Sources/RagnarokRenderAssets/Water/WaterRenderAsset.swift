//
//  WaterRenderAsset.swift
//  RagnarokRenderAssets
//
//  Created by Leon Li on 2026/3/21.
//

import CoreGraphics
import RagnarokFileFormats
import simd

public struct WaterVertex: Sendable {
    public var position: SIMD3<Float>
    public var textureCoordinate: SIMD2<Float>
    public var waveIndex: Float

    public init(
        position: SIMD3<Float>,
        textureCoordinate: SIMD2<Float>,
        waveIndex: Float
    ) {
        self.position = position
        self.textureCoordinate = textureCoordinate
        self.waveIndex = waveIndex
    }
}

public struct WaterMesh {
    public var vertices: [WaterVertex] = []
}

public struct WaterParameters {
    public var level: Float
    public var type: Int32
    public var waveHeight: Float
    public var waveSpeed: Float
    public var wavePitch: Float
    public var animationSpeed: Int32
    public var opacity: Float

    /// Matches `GROUND_WATER_AMBIENT_LIT` (type 4) in the official client.
    public var isAmbientLit: Bool {
        type == 4
    }

    public init(gnd: GND, rsw: RSW) {
        // GND v1.8+ water overrides RSW water
        if let water = gnd.water {
            level = water.level
            type = water.type
            waveHeight = water.waveHeight
            waveSpeed = water.waveSpeed
            wavePitch = water.wavePitch
            animationSpeed = water.animationSpeed
        } else if let water = rsw.water {
            level = water.level
            type = water.type
            waveHeight = water.waveHeight
            waveSpeed = water.waveSpeed
            wavePitch = water.wavePitch
            animationSpeed = water.animationSpeed
        } else {
            level = 0
            type = 0
            waveHeight = 0
            waveSpeed = 0
            wavePitch = 0
            animationSpeed = 0
        }
        opacity = (type == 4 || type == 6) ? 1.0 : 144.0 / 255.0
    }
}

public struct WaterRenderAsset {
    public var mesh: WaterMesh
    public var parameters: WaterParameters
    public var textureImages: [CGImage]

    public init(gnd: GND, parameters: WaterParameters, textureImages: [CGImage]) {
        self.parameters = parameters
        self.textureImages = textureImages

        var vertices: [WaterVertex] = []

        let width = Int(gnd.width)
        let height = Int(gnd.height)

        for y in 0..<height {
            for x in 0..<width {
                let cell = gnd.cells[x + y * width]

                if cell.topTileIndex > -1 {
                    let tile = gnd.tiles[Int(cell.topTileIndex)]

                    if tile.textureIndex > -1, cell.lowestAltitude > parameters.level - parameters.waveHeight {
                        let u0 = Float(x & 3) * 0.25
                        let v0Coord = Float(y & 3) * 0.25
                        let u1 = Float((x & 3) + 1) * 0.25
                        let v1Coord = Float((y & 3) + 1) * 0.25

                        let diagonal = x + y
                        let firstWaveIndex = Float(diagonal - 1)
                        let middleWaveIndex = Float(diagonal)
                        let lastWaveIndex = Float(diagonal + 1)

                        let v0 = WaterVertex(
                            position: [(Float(x) + 0) * 2, -parameters.level / 5, -(Float(y) + 0) * 2],
                            textureCoordinate: [u0, v0Coord],
                            waveIndex: firstWaveIndex
                        )
                        let v1 = WaterVertex(
                            position: [(Float(x) + 1) * 2, -parameters.level / 5, -(Float(y) + 0) * 2],
                            textureCoordinate: [u1, v0Coord],
                            waveIndex: middleWaveIndex
                        )
                        let v2 = WaterVertex(
                            position: [(Float(x) + 1) * 2, -parameters.level / 5, -(Float(y) + 1) * 2],
                            textureCoordinate: [u1, v1Coord],
                            waveIndex: lastWaveIndex
                        )
                        let v3 = WaterVertex(
                            position: [(Float(x) + 1) * 2, -parameters.level / 5, -(Float(y) + 1) * 2],
                            textureCoordinate: [u1, v1Coord],
                            waveIndex: lastWaveIndex
                        )
                        let v4 = WaterVertex(
                            position: [(Float(x) + 0) * 2, -parameters.level / 5, -(Float(y) + 1) * 2],
                            textureCoordinate: [u0, v1Coord],
                            waveIndex: middleWaveIndex
                        )
                        let v5 = WaterVertex(
                            position: [(Float(x) + 0) * 2, -parameters.level / 5, -(Float(y) + 0) * 2],
                            textureCoordinate: [u0, v0Coord],
                            waveIndex: firstWaveIndex
                        )

                        vertices += [v0, v1, v2, v3, v4, v5]
                    }
                }
            }
        }

        mesh = WaterMesh(vertices: vertices)
    }
}
