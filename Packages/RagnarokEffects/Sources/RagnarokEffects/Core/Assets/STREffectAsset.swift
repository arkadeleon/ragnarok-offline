//
//  STREffectAsset.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/20.
//

import Metal
import RagnarokRendering

public struct STREffectAsset: @unchecked Sendable {
    public let animation: STREffectAnimation
    public let textures: [String : any MTLTexture]

    public init(animation: STREffectAnimation, textures: [String : any MTLTexture]) {
        self.animation = animation
        self.textures = textures
    }

    public init(device: any MTLDevice, animation: STREffectAnimation) {
        var textures: [String : any MTLTexture] = [:]
        for (textureName, textureImage) in animation.textureImages {
            if let texture = MetalTextureFactory.makeTexture(from: textureImage, device: device, label: textureName) {
                textures[textureName] = texture
            }
        }
        self.animation = animation
        self.textures = textures
    }
}
