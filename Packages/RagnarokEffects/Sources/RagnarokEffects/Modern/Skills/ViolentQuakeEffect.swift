//
//  ViolentQuakeEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Ground-shaking STR eruptions for Violent Quake (`ef_violentquake`) and All Bloom (`ef_unk_1798`).
@MainActor
public final class ViolentQuakeEffect: ParticleEffect {
    private var emitters: [STRParticle] = []

    public override func open(context: EffectTickContext) {
        emitters.removeAll()

        switch effectID {
        case .ef_violentquake:
            let variant = Int.random(in: 1...3)
            let path = String(format: "violentquake\\violentquake\\violentquake_%02d.str", variant)
            let emitter = STRParticle(position: position)
            emitter.load(path)
            emitter.renderMode = .screen
            emitters.append(emitter)
            events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\AG_VIOLENT_QUAKE.wav"))

        case .ef_unk_1798:
            let variant = Int.random(in: 1...2)
            let bottomPath = String(format: "allbloom\\allbloom_bomb\\allbloom_bomb%02d_bottom.str", variant)
            let mainPath = String(format: "allbloom\\allbloom_bomb\\allbloom_bomb%02d.str", variant)

            let bottom = STRParticle(position: position)
            bottom.load(bottomPath)
            bottom.renderMode = .screen

            let main = STRParticle(position: position)
            main.load(mainPath)
            main.renderMode = .screen

            emitters = [bottom, main]
            events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\AG_ALL_BLOOM.wav"))

        default:
            break
        }
    }

    public override func close() {
        emitters.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !emitters.isEmpty
    }

    public override func onProcess(context: EffectTickContext) {
        let viewOffset = (effectID == .ef_violentquake)
            ? ParticleMath.viewOffsetToEffectOffset(
                SIMD3<Float>(0, -8.0, 0),
                cameraYawDegrees: context.world.cameraYawDegrees,
                cameraPitchDegrees: context.world.cameraPitchDegrees
            )
            : .zero

        for emitter in emitters {
            emitter.position = position + viewOffset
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
