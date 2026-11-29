//
//  PetitioEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Dual-layer Cardinal Petitio STR impact with camera quake (`ef_petitio`).
@MainActor
public final class PetitioEffect: ParticleEffect {
    private var emitters: [STRParticle] = []

    public override func open(context: EffectTickContext) {
        let bottom = STRParticle(position: position)
        bottom.load("petitio\\petitio_bottom\\petitio_bottom.str")
        bottom.renderMode = .screen

        let main = STRParticle(position: position)
        main.load("petitio\\petitio\\petitio.str")
        main.renderMode = .screen

        emitters = [bottom, main]
        events.append(ParticleEffectEvent(kind: .quake, frame: 6))
        events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\CD_PETITIO.wav"))
    }

    public override func close() {
        emitters.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !emitters.isEmpty
    }

    public override func onProcess(context: EffectTickContext) {
        let shifted = SIMD3<Float>(position.x, position.y - 12.0, position.z)
        for emitter in emitters {
            emitter.position = shifted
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
