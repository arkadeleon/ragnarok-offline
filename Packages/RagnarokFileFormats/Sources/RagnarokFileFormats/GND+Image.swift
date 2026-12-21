//
//  GND+Image.swift
//  RagnarokFileFormats
//
//  Created by Leon Li on 2026/9/7.
//

import CoreGraphics
import Foundation

extension GND {
    public func lightmapImage() -> CGImage? {
        let lightmapWidth = Int(self.lightmapWidth)
        let lightmapHeight = Int(self.lightmapHeight)

        let width = Int(self.width) * lightmapWidth
        let height = Int(self.height) * lightmapHeight
        guard width > 0, height > 0 else {
            return nil
        }

        var data: [UInt8] = Array(repeating: 0, count: width * height * 4)

        for y in 0..<Int(self.height) {
            for x in 0..<Int(self.width) {
                let cube = cubes[x + y * Int(self.width)]
                guard cube.topTileIndex > -1 else {
                    continue
                }

                let tile = tiles[Int(cube.topTileIndex)]
                let lightmapIndex = Int(tile.lightmapIndex)
                guard lightmaps.indices.contains(lightmapIndex) else {
                    continue
                }

                let lightmap = lightmaps[lightmapIndex]

                for pixelY in 0..<lightmapHeight {
                    for pixelX in 0..<lightmapWidth {
                        let pixelIndex = pixelX + pixelY * lightmapWidth
                        let specular = lightmap.specular[pixelIndex]

                        // The map's y grows northwards, but the image's rows grow downwards.
                        let row = height - 1 - (y * lightmapHeight + pixelY)
                        let index = ((x * lightmapWidth + pixelX) + row * width) * 4
                        data[index + 0] = specular.red
                        data[index + 1] = specular.green
                        data[index + 2] = specular.blue
                        data[index + 3] = 255
                    }
                }
            }
        }

        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
        let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.last.rawValue).union(.byteOrder32Big)

        guard let provider = CGDataProvider(data: Data(data) as CFData) else {
            return nil
        }

        let image = CGImage(
            width: width,
            height: height,
            bitsPerComponent: 8,
            bitsPerPixel: 32,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: bitmapInfo,
            provider: provider,
            decode: nil,
            shouldInterpolate: false,
            intent: .defaultIntent
        )
        return image
    }

    public func shadowmapImage() -> CGImage? {
        let lightmapWidth = Int(self.lightmapWidth)
        let lightmapHeight = Int(self.lightmapHeight)

        let width = Int(self.width) * lightmapWidth
        let height = Int(self.height) * lightmapHeight
        guard width > 0, height > 0 else {
            return nil
        }

        var data: [UInt8] = Array(repeating: 0, count: width * height)

        for y in 0..<Int(self.height) {
            for x in 0..<Int(self.width) {
                let cube = cubes[x + y * Int(self.width)]
                guard cube.topTileIndex > -1 else {
                    continue
                }

                let tile = tiles[Int(cube.topTileIndex)]
                let lightmapIndex = Int(tile.lightmapIndex)
                guard lightmaps.indices.contains(lightmapIndex) else {
                    continue
                }

                let lightmap = lightmaps[lightmapIndex]

                for pixelY in 0..<lightmapHeight {
                    for pixelX in 0..<lightmapWidth {
                        let pixelIndex = pixelX + pixelY * lightmapWidth
                        let intensity = lightmap.intensity[pixelIndex]

                        // The map's y grows northwards, but the image's rows grow downwards.
                        let row = height - 1 - (y * lightmapHeight + pixelY)
                        let index = (x * lightmapWidth + pixelX) + row * width
                        data[index] = intensity
                    }
                }
            }
        }

        let colorSpace = CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!
        let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue)

        guard let provider = CGDataProvider(data: Data(data) as CFData) else {
            return nil
        }

        let image = CGImage(
            width: width,
            height: height,
            bitsPerComponent: 8,
            bitsPerPixel: 8,
            bytesPerRow: width,
            space: colorSpace,
            bitmapInfo: bitmapInfo,
            provider: provider,
            decode: nil,
            shouldInterpolate: false,
            intent: .defaultIntent
        )
        return image
    }
}
