//
//  CGImage+Data.swift
//  RagnarokCore
//
//  Created by Leon Li on 2024/2/23.
//

import Accelerate
import AVFoundation
import CoreGraphics
import ImageIO

public func CGImageCreateWithRagnarokImageData(_ data: Data, fileExtension: String) -> CGImage? {
    var image: CGImage?
    if fileExtension.lowercased() == "tga" {
        image = CGImageCreateWithTGAData(data)
    }
    if image == nil, let imageSource = CGImageSourceCreateWithData(data as CFData, nil) {
        image = CGImageSourceCreateImageAtIndex(imageSource, 0, nil)
    }

    guard let image else {
        return nil
    }

    return image.removingMagentaPixels() ?? image
}

extension CGImage {
    public func resizing(_ size: CGSize) -> CGImage? {
        let availableRect = AVMakeRect(
            aspectRatio: CGSize(width: width, height: height),
            insideRect: CGRect(origin: .zero, size: size)
        )
        let targetSize = availableRect.size

        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
        let bitmapInfo = CGImageAlphaInfo.premultipliedFirst.rawValue | CGImageByteOrderInfo.order32Little.rawValue

        guard let context = CGContext(
            data: nil,
            width: Int(targetSize.width),
            height: Int(targetSize.height),
            bitsPerComponent: 8,
            bytesPerRow: Int(targetSize.width) * 4,
            space: colorSpace,
            bitmapInfo: bitmapInfo
        ) else {
            return nil
        }

        let rect = CGRect(x: 0, y: 0, width: targetSize.width, height: targetSize.height)
        context.draw(self, in: rect)

        let image = context.makeImage()
        return image
    }
}

extension CGImage {
    public func unpremultiplyingAlpha() -> CGImage? {
        guard alphaInfo == .premultipliedFirst || alphaInfo == .premultipliedLast else {
            return self
        }

        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
        let premultipliedBitmapInfo = CGImageAlphaInfo.premultipliedFirst.rawValue | CGImageByteOrderInfo.order32Little.rawValue

        guard let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: premultipliedBitmapInfo
        ) else {
            return nil
        }

        let rect = CGRect(x: 0, y: 0, width: CGFloat(width), height: CGFloat(height))
        context.draw(self, in: rect)

        let pixelCount = width * height
        guard let pixels = context.data?.bindMemory(to: Pixel_8888.self, capacity: pixelCount) else {
            return nil
        }

        for i in 0..<pixelCount {
            let a = pixels[i].3
            if a == 0 {
                pixels[i] = (0, 0, 0, 0)
            } else if a < 255 {
                let alpha = Int(a)
                pixels[i].0 = UInt8(min(255, (Int(pixels[i].0) * 255 + alpha / 2) / alpha))
                pixels[i].1 = UInt8(min(255, (Int(pixels[i].1) * 255 + alpha / 2) / alpha))
                pixels[i].2 = UInt8(min(255, (Int(pixels[i].2) * 255 + alpha / 2) / alpha))
            }
        }

        let straightBitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.first.rawValue | CGImageByteOrderInfo.order32Little.rawValue)
        let data = Data(bytes: pixels, count: pixelCount * 4)
        guard let provider = CGDataProvider(data: data as CFData) else {
            return nil
        }

        return CGImage(
            width: width,
            height: height,
            bitsPerComponent: 8,
            bitsPerPixel: 32,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: straightBitmapInfo,
            provider: provider,
            decode: nil,
            shouldInterpolate: true,
            intent: .defaultIntent
        )
    }
}

extension CGImage {
    public func removingMagentaPixels() -> CGImage? {
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
        let bitmapInfo = CGImageAlphaInfo.premultipliedFirst.rawValue | CGImageByteOrderInfo.order32Little.rawValue

        guard let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: bitmapInfo
        ) else {
            return nil
        }

        let rect = CGRect(x: 0, y: 0, width: CGFloat(width), height: CGFloat(height))
        context.draw(self, in: rect)

        let pixelCount = width * height
        guard let pixels = context.data?.bindMemory(to: Pixel_8888.self, capacity: pixelCount) else {
            return nil
        }

        // Remove magenta pixels in straight-alpha space.
        for i in 0..<pixelCount {
            let alpha = Int(pixels[i].3)
            guard alpha > 0 else {
                pixels[i] = (0, 0, 0, 0)
                continue
            }

            let blue: Int
            let green: Int
            let red: Int
            if alpha == 255 {
                blue = Int(pixels[i].0)
                green = Int(pixels[i].1)
                red = Int(pixels[i].2)
            } else {
                blue = min(255, (Int(pixels[i].0) * 255 + alpha / 2) / alpha)
                green = min(255, (Int(pixels[i].1) * 255 + alpha / 2) / alpha)
                red = min(255, (Int(pixels[i].2) * 255 + alpha / 2) / alpha)
            }

            if red >= 0xF0 && green < 0x10 && blue >= 0xF0 {
                pixels[i] = (0, 0, 0, 0)
            }
        }

        let image = context.makeImage()
        return image
    }
}
