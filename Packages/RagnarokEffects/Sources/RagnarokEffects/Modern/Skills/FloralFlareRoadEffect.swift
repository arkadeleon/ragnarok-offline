//
//  FloralFlareRoadEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Ground floral base paired with 15 staggered flare bursts (`ef_floral_flare_road`).
@MainActor
public final class FloralFlareRoadEffect: ParticleEffect {
    private var baseEmitter: STRParticle?
    private var flareEmitters: [STRParticle] = []

    public override func open(context: EffectTickContext) {
        flareEmitters.removeAll()

        let base = STRParticle(position: position)
        base.load("froral_flareroad\\froral_flareroad_bottom\\froral_flareroad_bottom.str")
        base.renderMode = .screen
        baseEmitter = base

        var delay = 0
        while delay < 4500 {
            let distX = Float(Int.random(in: 0..<20))
            let angleX = Int.random(in: 0..<360)
            let distZ = Float(Int.random(in: 0..<20))
            let angleZ = Int.random(in: 0..<360)
            let flarePos = SIMD3<Float>(
                position.x + EffectSpace.sine(degrees: angleX) * distX,
                position.y,
                position.z + EffectSpace.cosine(degrees: angleZ) * distZ
            )

            let flare = STRParticle(position: flarePos)
            flare.load("froral_flareroad\\froral_flareroad\\froral_flareroad.str")
            flare.delayMilliseconds = delay
            flare.renderMode = .screen
            flareEmitters.append(flare)

            events.append(ParticleEffectEvent(kind: .sound, frame: delay / 16, text: "effect\\AG_ALL_BLOOM.wav"))
            delay += 300
        }
    }

    public override func close() {
        baseEmitter = nil
        flareEmitters.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        baseEmitter?.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        for emitter in flareEmitters {
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
        flareEmitters.removeAll { $0.life < 0 }
    }

    public override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        var payloads: [STREffectRenderer.RenderPayload] = []
        if let baseEmitter,
           let payload = baseEmitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) {
            payloads.append(payload)
        }
        for emitter in flareEmitters {
            if let payload = emitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) {
                payloads.append(payload)
            }
        }
        return payloads
    }
}
