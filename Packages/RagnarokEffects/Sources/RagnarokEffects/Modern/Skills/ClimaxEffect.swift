//
//  ClimaxEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Looping Climax aura paired with a level-specific bottom STR (`ef_climax`).
@MainActor
public final class ClimaxEffect: ParticleEffect {
    private var emitters: [STRParticle] = []

    public override func open(context: EffectTickContext) {
        retained = true
        emitters.removeAll()

        let main = STRParticle(position: position)
        main.load("climax\\climax\\climax.str")
        main.isLooping = true
        main.renderMode = .screen
        emitters.append(main)

        if (1...5).contains(effectLevel) {
            let bottom = STRParticle(position: position)
            bottom.load("climax\\climax_bottom\\climax_bottom_\(effectLevel).str")
            bottom.isLooping = true
            bottom.renderMode = .screen
            emitters.append(bottom)
        }

        events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\AG_CLIMAX.wav"))
    }

    public override func close() {
        emitters.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let viewOffset = ParticleMath.viewOffsetToEffectOffset(
            SIMD3<Float>(0, -10.0, 0),
            cameraYawDegrees: context.world.cameraYawDegrees,
            cameraPitchDegrees: context.world.cameraPitchDegrees
        )
        let shifted = position + viewOffset

        for emitter in emitters {
            emitter.position = shifted
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
    }

    public override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        emitters.compactMap { emitter in
            emitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world)
        }
    }
}
