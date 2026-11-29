//
//  GaleStormEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Swirling windstorm and arrow barrage STR spawner scaled by skill level (`ef_gale_storm`).
@MainActor
public final class GaleStormEffect: ParticleEffect {
    private var emitters: [STRParticle] = []
    private var cellCount: Int = 5

    public override func open(context: EffectTickContext) {
        emitters.removeAll()
        let table = [5, 5, 5, 5, 7, 7, 7, 9, 9, 11]
        let clampedIndex = max(0, min(max(1, effectLevel) - 1, table.count - 1))
        cellCount = table[clampedIndex]
    }

    public override func close() {
        emitters.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        if frame > effectLifetime && emitters.isEmpty {
            return false
        }
        return actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        if frame <= effectLifetime {
            let stormInterval = max(1, 100 / cellCount)
            if frame % stormInterval == 0 {
                spawnStorm()
            }
            let arrowInterval = max(1, 30 / cellCount)
            if frame % arrowInterval == 0 {
                spawnArrow()
            }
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

    private func randomCellPosition() -> SIMD3<Float> {
        let span = cellCount * 5
        let offsetX = Float(Int.random(in: 0...span)) - Float(span) * 0.5
        let offsetZ = Float(Int.random(in: 0...span)) - Float(span) * 0.5
        return SIMD3<Float>(position.x + offsetX, position.y, position.z + offsetZ)
    }

    private func spawnStorm() {
        let storm = STRParticle(position: randomCellPosition())
        storm.load("galestorm\\galestorm\\galestorm.str")
        storm.renderMode = .screen
        emitters.append(storm)
    }

    private func spawnArrow() {
        let arrow = STRParticle(position: randomCellPosition())
        arrow.load("galestorm\\galestorm_arrow\\galestorm_arrow.str")
        arrow.renderMode = .screen
        emitters.append(arrow)

        if Int.random(in: 0..<7) == 0 {
            events.append(ParticleEffectEvent(kind: .sound, frame: frame + 1, text: "effect\\WH_GALESTORM.wav"))
        }
    }
}
