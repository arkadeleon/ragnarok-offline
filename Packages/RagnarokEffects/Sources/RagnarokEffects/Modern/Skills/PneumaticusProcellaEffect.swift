//
//  PneumaticusProcellaEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Looping target ring paired with 40 staggered Cardinal storm strikes (`ef_pneumaticus_procella`).
@MainActor
public final class PneumaticusProcellaEffect: ParticleEffect {
    private var targetEmitter: STRParticle?
    private var strikeEmitters: [STRParticle] = []

    public override func open(context: EffectTickContext) {
        strikeEmitters.removeAll()

        let baseScale: Float
        switch effectLevel {
        case 1...3:
            baseScale = 0.6
        case 4...6:
            baseScale = 0.8
        case 10:
            baseScale = 1.2
        default:
            baseScale = 1.0
        }

        let target = STRParticle(position: position)
        target.load("pneumaticusprocella\\pneumaticusprocella_target\\pneumaticusprocella_target.str")
        target.isLooping = true
        target.scale = baseScale
        target.renderMode = .screen
        targetEmitter = target

        let spreadScale = baseScale + 0.6
        let offsetsX: [Float] = [-12.0, -6.0, 0.0, 0.0, 6.0, 12.0]
        let offsetsZ: [Float] = [-12.0, -10.0, -6.0, -4.0, 0.0, 4.0, 6.0, 10.0, 12.0]

        for index in 0..<40 {
            let x = spreadScale * offsetsX[Int.random(in: 0..<offsetsX.count)]
            let z = spreadScale * offsetsZ[Int.random(in: 0..<offsetsZ.count)]
            let delay = Int.random(in: 0..<200) + (index + (index / 10) * 20) * 100
            let variant = max(1, Int.random(in: 0..<4))

            let strike = STRParticle(position: position)
            strike.load("pneumaticusprocella\\pneumaticusprocella\\pneumaticusprocella_\(variant).str")
            strike.delayMilliseconds = delay
            strike.offset = SIMD3<Float>(x, -25.0, z)
            strike.renderMode = .screen
            strikeEmitters.append(strike)
        }

        events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\CD_PNEUMATICUS_PROCELLA.wav"))
    }

    public override func close() {
        targetEmitter = nil
        strikeEmitters.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        targetEmitter?.position = position
        targetEmitter?.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)

        for emitter in strikeEmitters {
            emitter.position = position + emitter.offset
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
        strikeEmitters.removeAll { $0.life < 0 }
    }

    public override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        var payloads: [STREffectRenderer.RenderPayload] = []
        if let targetEmitter,
           let payload = targetEmitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) {
            payloads.append(payload)
        }
        for emitter in strikeEmitters {
            if let payload = emitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) {
                payloads.append(payload)
            }
        }
        return payloads
    }
}
