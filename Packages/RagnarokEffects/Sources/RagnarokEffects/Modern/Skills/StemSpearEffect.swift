//
//  StemSpearEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Four-wave staggered flying stem spear sprite volley (`ef_unk_1100`).
@MainActor
public final class StemSpearEffect: ParticleEffect {
    private struct SpearState {
        let particle: SpriteParticle
        let directionDegrees: Float
        let stepSpeed: Float
        var travelled: SIMD3<Float>
    }

    private var spears: [SpearState] = []

    public override func open(context: EffectTickContext) {
        effectLifetime = 16
        let dx = sourcePosition.x - position.x
        let dz = sourcePosition.z - position.z
        var angle = atan2f(dx, -dz) / EffectSpace.clientPi * 180.0
        if angle < 0 {
            angle += 360.0
        }
        var heading = 180.0 - angle
        if heading < 0 {
            heading += 360.0
        }
        let distance = hypotf(dx, dz)
        let stepSpeed = distance / Float(effectLifetime)

        for index in 0..<4 {
            let particle = SpriteParticle(position: position, renderOptions: 0x101)
            particle.effectID = effectID
            particle.columnIndex = index
            particle.rowIndex = 0
            particle.groupIndex = 1
            particle.setSprite(K2L("이팩트\\sv_stemspear\\sv_stemspear.spr"))
            particle.setAction(K2L("이팩트\\sv_stemspear\\sv_stemspear.act"))
            particle.elapsedFrames = -(effectLifetime / 4) * index

            spears.append(SpearState(
                particle: particle,
                directionDegrees: heading,
                stepSpeed: stepSpeed,
                travelled: .zero
            ))
        }
    }

    public override func close() {
        spears.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        spears.contains { $0.particle.elapsedFrames < effectLifetime }
    }

    public override func onProcess(context: EffectTickContext) {
        let yaw = context.world.cameraYawDegrees

        for index in spears.indices {
            let particle = spears[index].particle
            if particle.elapsedFrames >= 0 {
                syncSourcePosition(world: context.world)
                particle.angle = spears[index].directionDegrees - yaw

                let delta = sourcePosition - position
                let length = simd_length(delta)
                if length > 0 {
                    spears[index].travelled += (delta / length) * spears[index].stepSpeed
                }

                particle.position = SIMD3<Float>(
                    position.x + spears[index].travelled.x,
                    position.y - 10.0,
                    position.z + spears[index].travelled.z
                )

                if frame >= 10 {
                    particle.alpha = UInt8(clamping: Int(particle.alpha) - 40)
                }
                particle.advanceFrame(assets: context.assets)
            }
            particle.elapsedFrames += 1
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for spear in spears {
            if spear.particle.elapsedFrames > 0 && spear.particle.elapsedFrames < effectLifetime {
                spear.particle.render(into: &collector, assets: assets)
            }
        }
    }
}
