//
//  EternalSlashAttackEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Dual-layer Eternal Slash STR strike (`ef_eternal_slash`).
@MainActor
public final class EternalSlashAttackEffect: ParticleEffect {
    private var emitters: [STRParticle] = []

    public override func open(context: EffectTickContext) {
        let bottom = STRParticle(position: position)
        bottom.load("eternal_slash\\eternal_slash_bottom\\eternal_slash_bottom.str")
        bottom.offset = SIMD3<Float>(0.0, -13.0, 0.0)
        bottom.renderMode = .screen

        let main = STRParticle(position: position)
        main.load("eternal_slash\\eternal_slash\\eternal_slash.str")
        main.offset = SIMD3<Float>(0.0, -13.0, 0.0)
        main.renderMode = .screen

        emitters = [bottom, main]
    }

    public override func close() {
        emitters.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !emitters.isEmpty
    }

    public override func onProcess(context: EffectTickContext) {
        for emitter in emitters {
            emitter.position = position + emitter.offset
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
        emitters.removeAll { $0.life < 0 }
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
