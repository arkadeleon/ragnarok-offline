//
//  STREffectAsset.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/20.
//

import CoreGraphics
import Metal
import RagnarokFileFormats
import RagnarokRendering

public struct STREffectAsset: @unchecked Sendable {
    public struct Frame: Sendable {
        public let sprites: [STREffectAsset.Sprite]

        public init(sprites: [STREffectAsset.Sprite]) {
            self.sprites = sprites
        }
    }

    public struct Sprite: Sendable {
        public let uv: SIMD8<Float>
        public let xy: SIMD8<Float>
        public let textureName: String

        public let position: SIMD2<Float>
        public let angle: Float
        public let color: SIMD4<Float>
        public let sourceAlpha: Int32
        public let destinationAlpha: Int32
        public let multiTexturePreset: Int32

        public init(
            uv: SIMD8<Float>,
            xy: SIMD8<Float>,
            textureName: String,
            position: SIMD2<Float>,
            angle: Float,
            color: SIMD4<Float>,
            sourceAlpha: Int32,
            destinationAlpha: Int32,
            multiTexturePreset: Int32
        ) {
            self.uv = uv
            self.xy = xy
            self.textureName = textureName
            self.position = position
            self.angle = angle
            self.color = color
            self.sourceAlpha = sourceAlpha
            self.destinationAlpha = destinationAlpha
            self.multiTexturePreset = multiTexturePreset
        }
    }

    public let str: STR
    public let textures: [String : any MTLTexture]

    public init(str: STR, textures: [String : any MTLTexture]) {
        self.str = str
        self.textures = textures
    }

    public init(device: any MTLDevice, str: STR, textureImages: [String : CGImage]) {
        var textures: [String : any MTLTexture] = [:]
        for (textureName, textureImage) in textureImages {
            if let texture = MetalTextureFactory.makeTexture(from: textureImage, device: device, label: textureName) {
                textures[textureName] = texture
            }
        }
        self.str = str
        self.textures = textures
    }
}
