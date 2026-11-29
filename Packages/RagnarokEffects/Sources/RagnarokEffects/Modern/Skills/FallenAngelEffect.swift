//
//  FallenAngelEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Falling feather STR dash effect (`ef_fallen_angel`).
@MainActor
public final class FallenAngelEffect: ParticleEffect {
    private var emitter: STRParticle?
    private var startPosition: SIMD3<Float> = .zero

    public override func open(context: EffectTickContext) {
        startPosition = position
        let particle = STRParticle(position: position)
        particle.load("RL_fallen_angel\\Penne.str")
        particle.renderMode = .screen
        emitter = particle
    }

    public override func close() {
        emitter = nil
    }

    public override func evaluateIsAlive() -> Bool {
        guard let emitter else {
            return false
        }
        return emitter.life >= 0
    }

    public override func onProcess(context: EffectTickContext) {
        guard let emitter else {
            return
        }
        let dx = startPosition.x - position.x
        let dz = startPosition.z - position.z
        let length = hypotf(dx, dz)
        if length > 0 {
            let inv = 1.0 / length
            emitter.position.x += dx * inv * 0.09
            emitter.position.z += dz * inv * 0.09
        }
        emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
    }

    public override func collectSTRPayloads(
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
