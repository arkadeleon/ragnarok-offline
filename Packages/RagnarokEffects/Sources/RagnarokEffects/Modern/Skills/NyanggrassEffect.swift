//
//  NyanggrassEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Grid of looping Nyanggrass STR tufts scaled by skill level (`ef_su_lope`).
@MainActor
public final class NyanggrassEffect: ParticleEffect {
    private var emitters: [STRParticle] = []
    private var gridSize: Int = 0

    public override func open(context: EffectTickContext) {
        emitters.removeAll()
        switch effectLevel {
        case 1, 2:
            gridSize = 5
        case 3, 4:
            gridSize = 7
        case 5:
            gridSize = 9
        default:
            gridSize = 0
        }

        let half = gridSize / 2
        for row in 0..<gridSize {
            for col in 0..<gridSize {
                let pos = SIMD3<Float>(
                    position.x + Float((col - half) * 5),
                    position.y,
                    position.z + Float((row - half) * 5)
                )
                let emitter = STRParticle(position: pos)
                emitter.isLooping = true
                emitter.renderMode = .screen
                emitter.load("su_nyanggrass\\su_nyanggrass.str")
                emitters.append(emitter)
            }
        }
    }

    public override func close() {
        emitters.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        for emitter in emitters {
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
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
