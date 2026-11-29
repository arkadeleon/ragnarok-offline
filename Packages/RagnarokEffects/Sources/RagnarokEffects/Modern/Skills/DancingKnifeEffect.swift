//
//  DancingKnifeEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Two-stage Shadow Cross Dancing Knife STR effect (`ef_dancing_knife`).
@MainActor
public final class DancingKnifeEffect: ParticleEffect {
    private var firstEmitters: [STRParticle] = []
    private var secondEmitters: [STRParticle] = []
    private var spawnedSecond: Bool = false

    public override func open(context: EffectTickContext) {
        firstEmitters.removeAll()
        secondEmitters.removeAll()
        spawnedSecond = false

        let bottom = STRParticle(position: position)
        bottom.load("dancing_knife\\dancing_knife_bottom\\dancing_knife_skill_bottom_01.str")
        bottom.renderMode = .screen

        let main = STRParticle(position: position)
        main.load("dancing_knife\\dancing_knife\\dancing_knife_skill_01.str")
        main.renderMode = .screen

        firstEmitters = [bottom, main]
        events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\SHC_DANCING_KNIFE.wav"))
    }

    public override func close() {
        firstEmitters.removeAll()
        secondEmitters.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let shifted = SIMD3<Float>(position.x, position.y - 12.0, position.z)

        for emitter in firstEmitters {
            emitter.position = shifted
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
        firstEmitters.removeAll { $0.life < 0 }

        if firstEmitters.isEmpty && !spawnedSecond {
            spawnedSecond = true
            let bottom = STRParticle(position: shifted)
            bottom.load("dancing_knife\\dancing_knife_bottom\\dancing_knife_skill_bottom_02.str")
            bottom.isLooping = true
            bottom.renderMode = .screen

            let main = STRParticle(position: shifted)
            main.load("dancing_knife\\dancing_knife\\dancing_knife_skill_02.str")
            main.isLooping = true
            main.renderMode = .screen

            secondEmitters = [bottom, main]
        }

        for emitter in secondEmitters {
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
        var payloads: [STREffectRenderer.RenderPayload] = []
        for emitter in firstEmitters {
            if let payload = emitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) {
                payloads.append(payload)
            }
        }
        for emitter in secondEmitters {
            if let payload = emitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) {
                payloads.append(payload)
            }
        }
        return payloads
    }
}
