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

/// Four-wave staggered flying stem spear sprite volley (`ef_su_sv_stemspear_effect`).
final class StemSpearEffect: ParticleEffect {
    private struct SpearState {
        let particle: SpriteParticle
        let directionDegrees: Float
        let stepSpeed: Float
        var travelled: SIMD3<Float>
    }

    private var spears: [SpearState] = []
    private var launchPosition: SIMD3<Float> = .zero

    override func open(context: EffectTickContext) {
        effectLifetime = 16
        let (origin, destination) = directionalEndpoints()
        launchPosition = origin
        let dx = destination.x - origin.x
        let dz = destination.z - origin.z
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
            let particle = SpriteParticle(position: origin, renderOptions: 0x101)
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

    override func close() {
        spears.removeAll()
    }

    override func evaluateIsAlive() -> Bool {
        spears.contains { $0.particle.elapsedFrames < effectLifetime }
    }

    override func onProcess(context: EffectTickContext) {
        let yaw = context.world.cameraYawDegrees

        for index in spears.indices {
            let particle = spears[index].particle
            if particle.elapsedFrames >= 0 {
                syncTargetPosition(world: context.world)
                particle.angle = spears[index].directionDegrees - yaw

                let originPosition = (ownerObjectID != nil && ownerObjectID == targetObjectID) ? launchPosition : position
                let delta = targetPosition - originPosition
                let length = simd_length(delta)
                if length > 0 {
                    spears[index].travelled += (delta / length) * spears[index].stepSpeed
                }

                particle.position = [
                    originPosition.x + spears[index].travelled.x,
                    originPosition.y - 10.0,
                    originPosition.z + spears[index].travelled.z
                ]

                if frame >= 10 {
                    particle.alpha = UInt8(clamping: Int(particle.alpha) - 40)
                }
                particle.advanceFrame(assets: context.assets)
            }
            particle.elapsedFrames += 1
        }
    }

    override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for spear in spears {
            if spear.particle.elapsedFrames > 0 && spear.particle.elapsedFrames < effectLifetime {
                spear.particle.collect(into: &collector, assets: assets)
            }
        }
    }
}
