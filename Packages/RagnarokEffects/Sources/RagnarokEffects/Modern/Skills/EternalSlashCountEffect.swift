//
//  EternalSlashCountEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Overhead Eternal Slash combo counter STR (`ef_eternal_slash_count`).
@MainActor
public final class EternalSlashCountEffect: ParticleEffect {
    private var emitter: STRParticle?

    public override func open(context: EffectTickContext) {
        emitter = nil
        guard (1...5).contains(effectLevel) else {
            return
        }

        let particle = STRParticle(position: position)
        particle.load(String(format: "eternal_slash\\eternal_slash_count\\eternal_slash_count_%02d.str", effectLevel))
        particle.offset = SIMD3<Float>(0.0, -25.0, 0.0)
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
        emitter.position = position + emitter.offset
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
