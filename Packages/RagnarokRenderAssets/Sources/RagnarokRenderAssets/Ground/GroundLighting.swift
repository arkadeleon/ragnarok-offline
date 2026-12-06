//
//  GroundLighting.swift
//  RagnarokRenderAssets
//
//  Created by Leon Li on 2026/9/5.
//

import Foundation
import RagnarokFileFormats
import simd

public struct GroundLighting: Sendable {
    private struct CornerSample {
        var alpha: UInt8
        var red: UInt8
        var green: UInt8
        var blue: UInt8
    }

    private let width: Int
    private let height: Int
    private let lighting: [SIMD3<Float>]

    public init(gat: GAT, gnd: GND) {
        let gndWidth = Int(gnd.width)
        let gndHeight = Int(gnd.height)
        let lightingWidth = gndWidth * 2
        let lightingHeight = gndHeight * 2

        self.width = lightingWidth
        self.height = lightingHeight

        guard gndWidth > 0, gndHeight > 0 else {
            self.lighting = []
            return
        }

        let lightmap = gnd.lightmap
        let sliceWidth = Int(lightmap.sliceWidth)
        let sliceHeight = Int(lightmap.sliceHeight)
        let sliceCount = Int(lightmap.sliceCount)

        // Matches the 4 quadrant sample coordinates (9, 13, 41, 45) in an 8x8 lightmap slice.
        let sampleCoords: [(Int, Int)] = [
            (min(1, max(sliceWidth - 1, 0)), min(1, max(sliceHeight - 1, 0))),
            (min(5, max(sliceWidth - 1, 0)), min(1, max(sliceHeight - 1, 0))),
            (min(1, max(sliceWidth - 1, 0)), min(5, max(sliceHeight - 1, 0))),
            (min(5, max(sliceWidth - 1, 0)), min(5, max(sliceHeight - 1, 0))),
        ]

        var sliceCorners: [[CornerSample]] = []
        sliceCorners.reserveCapacity(sliceCount)
        for slice in 0..<sliceCount {
            var corners: [CornerSample] = []
            corners.reserveCapacity(4)
            for (sx, sy) in sampleCoords {
                let idx = lightmap.pixelIndex(inSlice: slice, x: sx, y: sy)
                let alpha = lightmap.shadowmapPixels[idx]
                let color = lightmap.lightmapPixels[idx]
                corners.append(CornerSample(alpha: alpha, red: color.red, green: color.green, blue: color.blue))
            }
            sliceCorners.append(corners)
        }

        func lightmapSample(column: Int, row: Int) -> CornerSample {
            let gndX = column >> 1
            let gndY = row >> 1
            guard column >= 0, gndX < gndWidth, row >= 0, gndY < gndHeight else {
                return CornerSample(alpha: 255, red: 255, green: 255, blue: 255)
            }

            let cube = gnd.cubes[gndX + gndY * gndWidth]
            guard cube.topSurfaceIndex > -1 else {
                return CornerSample(alpha: 255, red: 255, green: 255, blue: 255)
            }

            let slice = Int(gnd.surfaces[Int(cube.topSurfaceIndex)].lightmapIndex)
            guard slice >= 0, slice < sliceCorners.count else {
                return CornerSample(alpha: 255, red: 255, green: 255, blue: 255)
            }

            let cornerIndex = (column & 1) + ((row & 1) << 1)
            return sliceCorners[slice][cornerIndex]
        }

        let offsets: [(Int, Int)] = [(0, 0), (0, -1), (0, 1), (1, 0), (-1, 0)]
        var lighting = [SIMD3<Float>](repeating: .one, count: lightingWidth * lightingHeight)

        let gatWidth = Int(gat.width)
        let gatHeight = Int(gat.height)

        for row in 0..<lightingHeight {
            for column in 0..<lightingWidth {
                let gndX = column >> 1
                let gndY = row >> 1
                let cube = gnd.cubes[gndX + gndY * gndWidth]
                let minimumAltitude = min(
                    cube.bottomLeftAltitude,
                    cube.bottomRightAltitude,
                    cube.topLeftAltitude,
                    cube.topRightAltitude
                )

                let averageAltitude: Float
                if column < gatWidth, row < gatHeight {
                    averageAltitude = gat.tileAt(x: column, y: row).averageAltitude
                } else {
                    averageAltitude = 0
                }

                guard averageAltitude >= minimumAltitude - 2.5 else {
                    continue
                }

                var alphaSum = 0
                var redSum = 0
                var greenSum = 0
                var blueSum = 0

                for (dx, dy) in offsets {
                    let sample = lightmapSample(column: column + dx, row: row + dy)
                    alphaSum += Int(sample.alpha)
                    redSum += Int(sample.red)
                    greenSum += Int(sample.green)
                    blueSum += Int(sample.blue)
                }

                let alpha = (Float(alphaSum) / 5) / 255
                var red = (Float(redSum) / 5) * 0.0078125 + alpha
                var green = (Float(greenSum) / 5) * 0.0078125 + alpha
                var blue = (Float(blueSum) / 5) * 0.0078125 + alpha

                let largest = max(red, max(green, blue))
                if largest > 1 {
                    red /= largest
                    green /= largest
                    blue /= largest
                }

                lighting[column + row * lightingWidth] = [red, green, blue]
            }
        }

        self.lighting = lighting
    }

    /// Ground lighting color (RGB, 0...1) reaching map cell `x`, `y`, combining shadow alpha and lightmap RGB.
    public func lightColor(x: Float, y: Float) -> SIMD3<Float> {
        guard !lighting.isEmpty else {
            return .one
        }

        let column = Int(floor(x))
        let row = Int(floor(y))
        guard column >= 0, column < width, row >= 0, row < height else {
            return .one
        }

        return lighting[column + row * width]
    }
}
