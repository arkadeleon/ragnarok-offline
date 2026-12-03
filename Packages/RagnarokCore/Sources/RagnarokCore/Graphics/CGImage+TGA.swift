//
//  CGImage+TGA.swift
//  RagnarokCore
//
//  Created by Leon Li on 2026/12/3.
//

import CoreGraphics
import Foundation

public func CGImageCreateWithTGAData(_ data: Data) -> CGImage? {
    guard data.count >= 18 else {
        return nil
    }

    var width = 0
    var height = 0
    var output: Data?

    data.withUnsafeBytes { rawBuffer in
        let src = rawBuffer.bindMemory(to: UInt8.self)
        let idLength = Int(src[0])
        let colorMapType = src[1]
        let imageType = src[2]
        let w = Int(UInt16(src[12]) | (UInt16(src[13]) << 8))
        let h = Int(UInt16(src[14]) | (UInt16(src[15]) << 8))
        let bitsPerPixel = src[16]
        let descriptor = src[17]

        guard colorMapType == 0,
              imageType == 2 || imageType == 10,
              w > 0, h > 0,
              bitsPerPixel == 24 || bitsPerPixel == 32 else {
            return
        }

        let bytesPerPixel = Int(bitsPerPixel) / 8
        let pixelCount = w * h
        var offset = 18 + idLength
        guard offset <= src.count else {
            return
        }

        let topToBottom = (descriptor & 0x20) != 0
        let rightToLeft = (descriptor & 0x10) != 0

        var pixels = Data(count: pixelCount * 4)
        let decoded: Bool = pixels.withUnsafeMutableBytes { dstRaw in
            let dst = dstRaw.bindMemory(to: UInt8.self)

            @inline(__always)
            func writePixel(at pixelIndex: Int, b: UInt8, g: UInt8, r: UInt8, a: UInt8) {
                let srcY = pixelIndex / w
                let srcX = pixelIndex % w
                let dstY = topToBottom ? srcY : (h - 1 - srcY)
                let dstX = rightToLeft ? (w - 1 - srcX) : srcX
                let dstOffset = (dstY * w + dstX) * 4
                dst[dstOffset] = b
                dst[dstOffset + 1] = g
                dst[dstOffset + 2] = r
                dst[dstOffset + 3] = a
            }

            if imageType == 2 {
                guard offset + pixelCount * bytesPerPixel <= src.count else {
                    return false
                }
                for pixelIndex in 0..<pixelCount {
                    let b = src[offset]
                    let g = src[offset + 1]
                    let r = src[offset + 2]
                    let a: UInt8 = bytesPerPixel == 4 ? src[offset + 3] : 255
                    offset += bytesPerPixel
                    writePixel(at: pixelIndex, b: b, g: g, r: r, a: a)
                }
                return true
            } else {
                var pixelIndex = 0
                while pixelIndex < pixelCount {
                    guard offset < src.count else {
                        return false
                    }
                    let packet = src[offset]
                    offset += 1
                    let runLength = Int(packet & 0x7F) + 1
                    guard pixelIndex + runLength <= pixelCount else {
                        return false
                    }
                    if (packet & 0x80) != 0 {
                        guard offset + bytesPerPixel <= src.count else {
                            return false
                        }
                        let b = src[offset]
                        let g = src[offset + 1]
                        let r = src[offset + 2]
                        let a: UInt8 = bytesPerPixel == 4 ? src[offset + 3] : 255
                        offset += bytesPerPixel
                        for _ in 0..<runLength {
                            writePixel(at: pixelIndex, b: b, g: g, r: r, a: a)
                            pixelIndex += 1
                        }
                    } else {
                        guard offset + runLength * bytesPerPixel <= src.count else {
                            return false
                        }
                        for _ in 0..<runLength {
                            let b = src[offset]
                            let g = src[offset + 1]
                            let r = src[offset + 2]
                            let a: UInt8 = bytesPerPixel == 4 ? src[offset + 3] : 255
                            offset += bytesPerPixel
                            writePixel(at: pixelIndex, b: b, g: g, r: r, a: a)
                            pixelIndex += 1
                        }
                    }
                }
                return true
            }
        }

        if decoded {
            width = w
            height = h
            output = pixels
        }
    }

    guard let output, width > 0, height > 0 else {
        return nil
    }

    let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
    let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.first.rawValue | CGImageByteOrderInfo.order32Little.rawValue)
    guard let provider = CGDataProvider(data: output as CFData) else {
        return nil
    }

    return CGImage(
        width: width,
        height: height,
        bitsPerComponent: 8,
        bitsPerPixel: 32,
        bytesPerRow: width * 4,
        space: colorSpace,
        bitmapInfo: bitmapInfo,
        provider: provider,
        decode: nil,
        shouldInterpolate: true,
        intent: .defaultIntent
    )
}
