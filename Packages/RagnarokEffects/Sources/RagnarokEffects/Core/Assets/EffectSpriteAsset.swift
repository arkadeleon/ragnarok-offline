//
//  EffectSpriteAsset.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/25.
//

import Foundation
import Metal
import RagnarokFileFormats
import simd

final class EffectSpriteAsset: @unchecked Sendable {
    struct SpriteImage: @unchecked Sendable {
        let texture: (any MTLTexture)?
        let width: Int
        let height: Int

        init(texture: (any MTLTexture)?, width: Int, height: Int) {
            self.texture = texture
            self.width = width
            self.height = height
        }
    }

    struct Cell: Sendable {
        let offset: SIMD2<Float>
        let spriteIndex: Int32
        let spriteType: Int32
        let isMirrored: Bool
        let scale: SIMD2<Float>
        let rotationDegrees: Float
        let color: SIMD4<Float>

        init(
            offset: SIMD2<Float> = .zero,
            spriteIndex: Int32 = 0,
            spriteType: Int32 = 0,
            isMirrored: Bool = false,
            scale: SIMD2<Float> = SIMD2<Float>(1, 1),
            rotationDegrees: Float = 0,
            color: SIMD4<Float> = SIMD4<Float>(1, 1, 1, 1)
        ) {
            self.offset = offset
            self.spriteIndex = spriteIndex
            self.spriteType = spriteType
            self.isMirrored = isMirrored
            self.scale = scale
            self.rotationDegrees = rotationDegrees
            self.color = color
        }

        init(layer: ACT.Layer) {
            self.offset = SIMD2<Float>(Float(layer.offset.x), Float(layer.offset.y))
            self.spriteIndex = layer.spriteIndex
            self.spriteType = layer.spriteType
            self.isMirrored = (layer.isMirrored & 1) != 0
            self.scale = layer.scale
            self.rotationDegrees = Float(layer.rotationAngle)
            self.color = SIMD4<Float>(
                Float(layer.color.red) / 255.0,
                Float(layer.color.green) / 255.0,
                Float(layer.color.blue) / 255.0,
                Float(layer.color.alpha) / 255.0
            )
        }
    }

    struct Frame: Sendable {
        let cells: [Cell]

        init(cells: [Cell]) {
            self.cells = cells
        }
    }

    let actions: [[Frame]]
    let indexedSprites: [SpriteImage?]
    let rgbaSprites: [SpriteImage?]

    init(
        actions: [[Frame]],
        indexedSprites: [SpriteImage?],
        rgbaSprites: [SpriteImage?] = []
    ) {
        self.actions = actions
        self.indexedSprites = indexedSprites
        self.rgbaSprites = rgbaSprites
    }

    convenience init(
        act: ACT,
        indexedSprites: [SpriteImage?],
        rgbaSprites: [SpriteImage?]
    ) {
        let actions = act.actions.map { action in
            action.frames.map { frame in
                Frame(cells: frame.layers.map(Cell.init(layer:)))
            }
        }
        self.init(actions: actions, indexedSprites: indexedSprites, rgbaSprites: rgbaSprites)
    }

    func frameCount(forAction actionIndex: Int) -> Int {
        guard !actions.isEmpty else {
            return 0
        }
        let resolvedAction = actions.indices.contains(actionIndex) ? actionIndex : 0
        return actions[resolvedAction].count
    }

    func frame(actionIndex: Int, frameIndex: Int) -> Frame? {
        guard !actions.isEmpty else {
            return nil
        }
        let resolvedAction = actions.indices.contains(actionIndex) ? actionIndex : 0
        let frames = actions[resolvedAction]
        guard !frames.isEmpty else {
            return nil
        }
        let resolvedFrame = frames.indices.contains(frameIndex) ? frameIndex : (abs(frameIndex) % frames.count)
        return frames[resolvedFrame]
    }

    func spriteImage(spriteType: Int32, spriteIndex: Int32) -> SpriteImage? {
        guard spriteIndex >= 0 else {
            return nil
        }
        let index = Int(spriteIndex)
        if spriteType == 1 {
            guard rgbaSprites.indices.contains(index) else {
                return nil
            }
            return rgbaSprites[index]
        } else {
            guard indexedSprites.indices.contains(index) else {
                return nil
            }
            return indexedSprites[index]
        }
    }
}
