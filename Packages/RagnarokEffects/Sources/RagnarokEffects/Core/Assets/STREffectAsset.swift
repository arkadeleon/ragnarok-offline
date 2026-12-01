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
    struct Frame: Sendable {
        let sprites: [STREffectAsset.Sprite]
    }

    struct Sprite: Sendable {
        let uv: SIMD8<Float>
        let xy: SIMD8<Float>
        let textureName: String

        let position: SIMD2<Float>
        let angle: Float
        let color: SIMD4<Float>
        let sourceAlpha: Int32
        let destinationAlpha: Int32
        let multiTexturePreset: Int32
    }

    let str: STR
    let textures: [String : any MTLTexture]

    init(str: STR, textures: [String : any MTLTexture]) {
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
