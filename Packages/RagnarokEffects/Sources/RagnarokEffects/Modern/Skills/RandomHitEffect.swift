//
//  RandomHitEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Cycling angled hit-slash STR for Second Faith / Second Judgement (`ef_second_faith_hit`, `ef_second_judgement`).
@MainActor
public final class RandomHitEffect: ParticleEffect {
    private static var nextVariantIndex: Int = 0
    private var emitter: STRParticle?

    public override func open(context: EffectTickContext) {
        let offsetsX: [Float] = [0.0, 4.0, -4.0]
        let offsetsY: [Float] = [-7.0, -6.0, -5.0]
        let angles: [Float] = [0.0, 320.0, 40.0]

        let index = Self.nextVariantIndex
        Self.nextVariantIndex = (index >= 2) ? 0 : (index + 1)

        let path: String
        switch effectID {
        case .ef_second_faith_hit:
            path = "4ig_secondfalth\\secondfalth_hit\\secondfalth_hit.str"
        case .ef_second_judgement:
            path = "4iq_secondjudgement\\secondjudgement\\secondjudgement.str"
        default:
            return
        }

        let particle = STRParticle(position: position)
        particle.load(path)
        particle.angle = angles[index]
        particle.offset = SIMD3<Float>(offsetsX[index], offsetsY[index], 0.0)
        particle.delayMilliseconds = index * 200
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
