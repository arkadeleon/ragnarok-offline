//
//  StatusSpriteEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/12/1.
//

import Foundation
import RagnarokConstants
import RagnarokCore
import RagnarokRendering
import simd

/// Built-in status sprite attachments rendered above or around an affected actor.
public enum StatusSpriteEffectKind: Sendable, Hashable, CaseIterable {
    case ice
    case iceBreak
    case smoke
    case stun
    case sleep
    case curse
    case silence
    case lassitude
    case misfortune

    var spritePath: String {
        switch self {
        case .ice, .iceBreak:
            K2L("이팩트\\얼음땡.spr")
        case .smoke:
            K2L("이팩트\\smoke.spr")
        case .stun:
            K2L("이팩트\\Status-stun.spr")
        case .sleep:
            K2L("이팩트\\Status-sleep.spr")
        case .curse:
            K2L("이팩트\\Status-curse.spr")
        case .silence, .lassitude, .misfortune:
            K2L("이팩트\\emotion.spr")
        }
    }

    var actionPath: String {
        switch self {
        case .ice, .iceBreak:
            K2L("이팩트\\얼음땡.act")
        case .smoke:
            K2L("이팩트\\smoke.act")
        case .stun:
            K2L("이팩트\\Status-stun.act")
        case .sleep:
            K2L("이팩트\\Status-sleep.act")
        case .curse:
            K2L("이팩트\\Status-curse.act")
        case .silence, .lassitude, .misfortune:
            K2L("이팩트\\emotion.act")
        }
    }

    var baseActionIndex: Int {
        switch self {
        case .iceBreak:
            1
        case .silence:
            10
        case .lassitude:
            5
        case .misfortune:
            28
        case .ice, .smoke, .stun, .sleep, .curse:
            0
        }
    }

    var followsOwner: Bool {
        switch self {
        case .iceBreak, .smoke:
            false
        case .ice, .stun, .sleep, .curse, .silence, .lassitude, .misfortune:
            true
        }
    }

    var loops: Bool {
        followsOwner
    }

    /// Vertical offset in native effect space (negative Y is upward).
    var effectOffsetY: Float {
        switch self {
        case .ice, .iceBreak, .smoke:
            0
        case .curse:
            -15
        case .stun, .sleep, .silence, .lassitude, .misfortune:
            -20
        }
    }

    var alpha: UInt8 {
        switch self {
        case .curse:
            127
        default:
            255
        }
    }

    var defaultDepthOffset: Float {
        switch self {
        case .ice, .iceBreak:
            0.001
        default:
            0
        }
    }

    var frameDelay: Float {
        switch self {
        case .iceBreak, .smoke:
            2.0
        default:
            4.0
        }
    }
}

/// Lightweight ACT/SPR effect for status overlays (freeze, stun, sleep, curse, silence, hiding smoke).
final class StatusSpriteEffect: EffectPrimitiveRenderable {
    let id: UUID
    let kind: StatusSpriteEffectKind
    let ownerObjectID: EffectTargetID?
    let attachmentKey: EffectAttachmentKey

    var effectID: EffectID {
        .ef_none
    }

    private(set) var isAlive: Bool = true
    let particle: SpriteParticle
    private weak var lastAssets: EffectAssetStore?

    init(
        id: UUID = UUID(),
        kind: StatusSpriteEffectKind,
        worldPosition: SIMD3<Float>,
        ownerObjectID: EffectTargetID? = nil,
        attachmentKey: EffectAttachmentKey = .untagged
    ) {
        self.id = id
        self.kind = kind
        self.ownerObjectID = ownerObjectID
        self.attachmentKey = attachmentKey

        var effectPosition = EffectSpace.toEffectPosition(worldPosition)
        effectPosition.y += kind.effectOffsetY

        let particle = SpriteParticle(position: effectPosition, renderOptions: 0x200)
        particle.setSprite(kind.spritePath)
        particle.setAction(kind.actionPath)
        particle.animation = kind.baseActionIndex
        particle.alpha = kind.alpha
        particle.depthOffset = kind.defaultDepthOffset
        particle.frameDelay = kind.frameDelay
        particle.loopMode = kind.loops ? .loop : .oneTime
        particle.actorID = ownerObjectID
        self.particle = particle
    }

    func tick(context: EffectTickContext) {
        guard isAlive else {
            return
        }

        lastAssets = context.assets

        if kind.followsOwner, let ownerObjectID {
            guard let state = context.world.targetState(for: ownerObjectID), state.isValid else {
                isAlive = false
                return
            }

            particle.position = [
                state.effectPosition.x,
                state.effectPosition.y + kind.effectOffsetY,
                state.effectPosition.z,
            ]

            if kind == .curse {
                var relative = (-context.world.cameraYawDegrees - state.facingAngle).truncatingRemainder(dividingBy: 360)
                if relative < 0 {
                    relative += 360
                }
                let direction = Int(relative / 45.0) % 8
                particle.animation = kind.baseActionIndex + direction
                particle.depthOffset = (2...5).contains(direction) ? 0.001 : -0.001
            }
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

    func collectPrimitiveBatches(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext
    ) {
        guard isAlive, particle.elapsedFrames > 0 else {
            return
        }
        particle.render(into: &collector, assets: lastAssets)
    }
}
