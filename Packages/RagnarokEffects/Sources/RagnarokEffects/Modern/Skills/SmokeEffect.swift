//
//  SmokeEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Rising chimney smoke effect rendered with rotating sprite puffs.
@MainActor
public final class SmokeEffect: ParticleEffect {
    private struct PuffState {
        let particle: SpriteParticle
        var velocity: SIMD3<Float> = .zero
        var spin: Float = 0.75
        var rotation: simd_float4x4 = matrix_identity_float4x4
    }

    private var puffs: [PuffState] = []
    private var visibleCount: Int = 1

    public override func open(context: EffectTickContext) {
        for index in 0..<4 {
            let particle = SpriteParticle(position: position, renderOptions: 1)
            particle.effectID = effectID
            particle.columnIndex = index
            particle.rowIndex = 0
            particle.groupIndex = 1
            puffs.append(PuffState(particle: particle))
        }
    }

    public override func close() {
        puffs.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        for index in puffs.indices {
            updatePuff(at: index, assets: context.assets)
            puffs[index].particle.elapsedFrames += 1
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for puff in puffs where puff.particle.columnIndex < visibleCount {
            puff.particle.render(into: &collector, assets: assets)
        }
    }

    private func updatePuff(at index: Int, assets: EffectAssetStore?) {
        let particle = puffs[index].particle
        let elapsed = particle.elapsedFrames

        if elapsed < 50 {
            let speed = particle.frameDelay
            let delta = EffectSpace.transformVector(
                SIMD3<Float>(0, 0, speed),
                by: puffs[index].rotation
            )
            puffs[index].velocity += delta
            particle.angle += puffs[index].spin
            if elapsed > 34 {
                particle.alpha = UInt8(clamping: Int(particle.alpha) - 15)
            }
        } else {
            particle.setSprite(K2L("이팩트\\굴뚝연기.spr"))
            particle.setAction(K2L("이팩트\\굴뚝연기.act"))
            particle.scale = 1.5
            puffs[index].spin = 0.75
            particle.frameDelay = Float(Int.random(in: 0..<3) + 3) / 10.0
            particle.elapsedFrames = 0
            puffs[index].velocity = .zero
            particle.flags = 1
            particle.alpha = 255

            let rotX = EffectSpace.rotationX(
                radians: Float(Int.random(in: 0..<30) + 75) / 180.0 * EffectSpace.clientPi
            )
            let rotY = EffectSpace.rotationY(
                radians: Float(Int.random(in: 0..<360)) / 180.0 * EffectSpace.clientPi
            )
            puffs[index].rotation = rotY * rotX
            visibleCount = max(1, Int(ParticleMath.randomRange(1.0, Float(puffs.count))))
        }

        let offset = SIMD3<Float>(
            puffs[index].velocity.x,
            puffs[index].velocity.y - 9.0,
            puffs[index].velocity.z
        )
        particle.position = position + offset
    }
}
