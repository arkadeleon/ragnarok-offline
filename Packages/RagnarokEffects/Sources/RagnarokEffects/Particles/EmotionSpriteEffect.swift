//
//  EmotionSpriteEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/12/31.
//

import Foundation
import RagnarokConstants
import simd

/// Overhead emotion bubble rendered from `emotion.spr` / `emotion.act`.
final class EmotionSpriteEffect: EffectInstance {
    let id: UUID
    let ownerObjectID: EffectTargetID?
    let attachmentKey: EffectAttachmentKey = .emotion

    var effectID: EffectID {
        .ef_none
    }

    private(set) var isAlive: Bool = true
    var forceRender: Bool = false
    let particle: SpriteParticle

    private let effectOffsetY: Float = -20

    init(
        id: UUID = UUID(),
        actionIndex: Int,
        isChatProhibit: Bool = false,
        worldPosition: SIMD3<Float>,
        ownerObjectID: EffectTargetID
    ) {
        self.id = id
        self.ownerObjectID = ownerObjectID

        var effectPosition = EffectSpace.toEffectPosition(worldPosition)
        effectPosition.y += effectOffsetY

        let particle = SpriteParticle(position: effectPosition, renderOptions: isChatProhibit ? 0 : 0x200)
        particle.setSprite("이팩트\\emotion.spr")
        particle.setAction("이팩트\\emotion.act")
        particle.animation = isChatProhibit ? 10 : actionIndex
        particle.frameDelay = 4.0
        particle.loopMode = isChatProhibit ? .loop : .oneTime
        particle.actorID = ownerObjectID
        if isChatProhibit {
            particle.frame = 15
            particle.red = 250
            particle.green = 80
            particle.blue = 80
            particle.alpha = 255
        }
        self.particle = particle
    }

    func tick(context: EffectTickContext) {
        guard isAlive else {
            return
        }

        if let ownerObjectID {
            guard let state = context.world.targetState(for: ownerObjectID) else {
                isAlive = false
                return
            }

            particle.position = [
                state.effectPosition.x,
                state.effectPosition.y + effectOffsetY,
                state.effectPosition.z,
            ]
        }

        particle.elapsedFrames += 1
        particle.advanceFrame(assets: context.assets)

        if !particle.isActive {
            isAlive = false
        }
    }

    func stop() {
        isAlive = false
    }

    func collect(into collector: inout EffectRenderCollector, context: EffectRenderContext) {
        guard isAlive, particle.elapsedFrames > 0 else {
            return
        }
        particle.collect(into: &collector.primitiveCollector, context: context)
    }
}
