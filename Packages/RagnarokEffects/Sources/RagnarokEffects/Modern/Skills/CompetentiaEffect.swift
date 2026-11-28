//
//  CompetentiaEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Ten scattered looping ground-height STR cast particles (`ef_unk_1851`).
@MainActor
public final class CompetentiaEffect: ParticleEffect {
    private var emitters: [STRParticle] = []
    private var remainingLifetimeTicks: Int?

    public override func open(context: EffectTickContext) {
        emitters.removeAll()
        remainingLifetimeTicks = nil

        for _ in 0..<10 {
            var point = ParticleMath.randomDiscPoint(center: position, radius: 50.0)
            point.y = context.world.terrainHeight(atEffectX: point.x, effectZ: point.z)

            let emitter = STRParticle(position: point)
            emitter.load("competentia\\competentia_cast_particle\\competentia_cast_particle.str")
            emitter.isLooping = true
            emitter.renderMode = .screen
            emitters.append(emitter)
        }

        events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\EF_BeginSpell.wav"))
    }

    public override func close() {
        emitters.removeAll()
    }

    public func setLifeTime(_ ticks: Int) {
        remainingLifetimeTicks = max(0, ticks)
    }

    public override func evaluateIsAlive() -> Bool {
        if let remainingLifetimeTicks, remainingLifetimeTicks <= 0 {
            return false
        }
        return !emitters.isEmpty
    }

    public override func onProcess(context: EffectTickContext) {
        if let remaining = remainingLifetimeTicks {
            remainingLifetimeTicks = max(0, remaining - 1)
        }

        for emitter in emitters {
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
