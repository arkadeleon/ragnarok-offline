//
//  STR.swift
//  RagnarokFileFormats
//
//  Created by Leon Li on 2020/5/19.
//

import BinaryIO
import Foundation
import RagnarokCore

public struct STR: FileFormat {
    public var header: String
    public var version: Int32
    public var fps: Int32
    public var maxFrame: Int32
    public var layers: [STR.Layer] = []

    public init(from decoder: BinaryDecoder) throws {
        header = try decoder.decode(String.self, lengthOfBytes: 4, encoding: .ascii)
        guard header == "STRM" else {
            throw FileFormatError.invalidHeader(header, expected: "STRM")
        }

        version = try decoder.decode(Int32.self)
        guard version == 148 else {
            throw FileFormatError.unsupportedVersion("\(version)")
        }

        fps = try decoder.decode(Int32.self)
        maxFrame = try decoder.decode(Int32.self)

        let layerCount = try decoder.decode(Int32.self)

        _ = try decoder.decode([UInt8].self, count: 16)

        for _ in 0..<layerCount {
            let layer = try decoder.decode(STR.Layer.self)
            layers.append(layer)
        }
    }
}

extension STR {
    public struct Layer: BinaryDecodable, Sendable {
        public var textures: [String] = []
        public var keyframes: [STR.Keyframe] = []

        public init(from decoder: BinaryDecoder) throws {
            let textureCount = try decoder.decode(Int32.self)
            for _ in 0..<textureCount {
                let texture = try decoder.decode(String.self, lengthOfBytes: 128, encoding: .dosKorean, fallbackEncoding: .isoLatin1)
                textures.append(texture)
            }

            let keyframeCount = try decoder.decode(Int32.self)
            for _ in 0..<keyframeCount {
                let keyframe = try decoder.decode(STR.Keyframe.self)
                keyframes.append(keyframe)
            }
        }
    }
}

extension STR {
    public struct Keyframe: BinaryDecodable, Sendable {
        public var frameIndex: Int32
        public var type: UInt32
        public var position: SIMD2<Float>
        public var uv: SIMD8<Float>
        public var xy: SIMD8<Float>
        public var textureIndex: Float
        public var animationType: UInt32
        public var animationDelta: Float
        public var angle: Float
        public var color: SIMD4<Float>
        public var sourceAlpha: UInt32
        public var destinationAlpha: UInt32
        public var multiTexturePreset: UInt32

        public init(from decoder: BinaryDecoder) throws {
            frameIndex = try decoder.decode(Int32.self)
            type = try decoder.decode(UInt32.self)
            position = try [
                decoder.decode(Float.self),
                decoder.decode(Float.self),
            ]
            uv = try [
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
            ]
            xy = try [
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
            ]
            textureIndex = try decoder.decode(Float.self)
            animationType = try decoder.decode(UInt32.self)
            animationDelta = try decoder.decode(Float.self)
            angle = try decoder.decode(Float.self)
            color = try [
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
            ]
            sourceAlpha = try decoder.decode(UInt32.self)
            destinationAlpha = try decoder.decode(UInt32.self)
            multiTexturePreset = try decoder.decode(UInt32.self)
        }
    }
}
