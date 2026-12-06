//
//  SpriteDrawable.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/6/23.
//

import Metal
import RagnarokModels
import simd

struct SpriteDrawable {
    struct Layer {
        var vertices: [SpriteVertex]
        var texture: any MTLTexture
    }

    let objectID: GameObjectID
    var worldPosition: SIMD3<Float>
    var groundLight: SIMD3<Float>
    var isVisible: Bool
    var isAfterimage: Bool = false
    var layers: [SpriteDrawable.Layer]
}
