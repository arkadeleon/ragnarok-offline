//
//  PAL.swift
//  RagnarokFileFormats
//
//  Created by Leon Li on 2020/7/1.
//

import BinaryIO
import Foundation

public struct PAL: FileFormat {
    public var colors: [RGBAColor] = []

    public init(from decoder: BinaryDecoder) throws {
        for _ in 0..<256 {
            let red = try decoder.decode(UInt8.self)
            let green = try decoder.decode(UInt8.self)
            let blue = try decoder.decode(UInt8.self)
            _ = try decoder.decode(UInt8.self)

            let color: RGBAColor
            if red >= 0xFE && green < 0x04 && blue >= 0xFE {
                color = RGBAColor(red: 8, green: 8, blue: 8, alpha: 0)
            } else {
                color = RGBAColor(red: red, green: green, blue: blue, alpha: 255)
            }
            colors.append(color)
        }
    }
}
