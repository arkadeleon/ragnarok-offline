//
//  GravityControlEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokConstants
import RagnarokCore
import RagnarokRendering
import simd

/// Gravity levitation effect with looping STR aura and target vertical lift (`ef_gravity_control`, `ef_block_seal_gravity_control`).
final class GravityControlEffect: ParticleEffect {
    private var emitter: STRParticle?
    private var heightOffset: Float = 0.0
    private let minimumHeightOffset: Float = -20.0
    private weak var lastWorld: (any EffectWorldContext)?

    override func open(context: EffectTickContext) {
        lastWorld = context.world
        heightOffset = 0.0
        emitter = nil

        switch effectID {
        case .ef_gravity_control:
            let particle = STRParticle(position: position)
            particle.isLooping = true
            particle.load("WL_TELEKINESIS_INTENSE.str")
            particle.renderMode = .screen
            emitter = particle
        case .ef_block_seal_gravity_control:
            retained = true
        default:
            break
        }
    }

    override func close() {
        emitter = nil
        if effectID == .ef_gravity_control, let world = lastWorld {
            world.playSound(
                named: K2L("effect\\t_공격력.wav"),
                atWorldPosition: EffectSpace.toWorldPosition(position),
                delay: 0
            )
        }
    }

    override func evaluateIsAlive() -> Bool {
        actorExists
    }

    override func onProcess(context: EffectTickContext) {
        lastWorld = context.world
        heightOffset = max(heightOffset - 0.5, minimumHeightOffset)

        if let targetID = ownerObjectID ?? targetObjectID {
            context.world.applyTargetModifier(
                .spriteOffset([0, -heightOffset], durationTicks: 2),
                to: targetID
            )
        }

        if let emitter {
            emitter.position = position
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
    }

    override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        guard let emitter,
              let payload = emitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) else {
            return []
        }
        return [payload]
    }
}
