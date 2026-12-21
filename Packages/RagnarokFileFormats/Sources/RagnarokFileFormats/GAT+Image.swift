//
//  GAT+Image.swift
//  RagnarokFileFormats
//
//  Created by Leon Li on 2023/11/19.
//

import CoreGraphics
import Foundation

extension GAT {
    public func image() -> CGImage? {
        let columns = Int(columns)
        let rows = Int(rows)

        let colorSpace = CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!

        let byteOrder = CGBitmapInfo.byteOrderDefault
        let alphaInfo = CGImageAlphaInfo.none
        let bitmapInfo = CGBitmapInfo(rawValue: byteOrder.rawValue | alphaInfo.rawValue)

        var data = Data(count: columns * rows)

        for row in 0..<rows {
            for column in 0..<columns {
                let cellIndex = column + row * columns
                let pixelIndex = column + (rows - 1 - row) * columns

                if column < 2 || column > columns - 3 || row < 2 || row > rows - 3 {
                    data[pixelIndex] = 153
                    continue
                }

                let cell = cells[cellIndex]
                switch cell.type {
                case .blocked:
                    data[pixelIndex] = 153
                case .cliff:
                    data[pixelIndex] = 70
                default:
                    data[pixelIndex] = 25
                }
            }
        }

        guard let provider = CGDataProvider(data: data as CFData) else {
            return nil
        }

        let image = CGImage(
            width: columns,
            height: rows,
            bitsPerComponent: 8,
            bitsPerPixel: 8,
            bytesPerRow: columns,
            space: colorSpace,
            bitmapInfo: bitmapInfo,
            provider: provider,
            decode: nil,
            shouldInterpolate: true,
            intent: .defaultIntent
        )
        return image
    }
}
