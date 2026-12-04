//
//  SvgSpiritEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Charging savage spirit sprite projectile (`ef_su_svg_spirit_effect`).
final class SvgSpiritEffect: ParticleEffect {
    private var emitter: SpriteParticle?
    private var launchPosition: SIMD3<Float> = .zero
    private var directionDegrees: Float = 0.0
    private var stepSpeed: Float = 0.0
    private var travelled: SIMD3<Float> = .zero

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
        angle = 180.0 - angle
        if angle < 0 {
            angle += 360.0
        }
        directionDegrees = angle
        stepSpeed = hypotf(dx, dz) / Float(effectLifetime)
        travelled = .zero

        let particle = SpriteParticle(position: origin, renderOptions: 0x101)
        particle.effectID = effectID
        particle.columnIndex = 0
        particle.rowIndex = 0
        particle.groupIndex = 1
        particle.setSprite(K2L("몬스터\\svg_spirit.spr"))
        particle.setAction(K2L("몬스터\\svg_spirit.act"))
        emitter = particle
    }

    override func close() {
        emitter = nil
    }

    override func evaluateIsAlive() -> Bool {
        guard let emitter else {
            return false
        }
        return emitter.elapsedFrames < effectLifetime
    }

    override func onProcess(context: EffectTickContext) {
        guard let emitter else {
            return
        }

        if emitter.elapsedFrames >= 0 {
            syncTargetPosition(world: context.world)
            emitter.angle = directionDegrees - context.world.cameraYawDegrees

            let originPosition = (ownerObjectID != nil && ownerObjectID == targetObjectID) ? launchPosition : position
            let delta = targetPosition - originPosition
            let length = simd_length(delta)
            if length > 0 {
                travelled += (delta / length) * stepSpeed
            }

            emitter.position = [
                originPosition.x + travelled.x,
                originPosition.y - 10.0,
                originPosition.z + travelled.z
            ]

            if frame >= 10 {
                emitter.alpha = UInt8(clamping: Int(emitter.alpha) - 40)
            }
            emitter.advanceFrame(assets: context.assets)
        }

        emitter.elapsedFrames += 1
    }

    override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        guard let emitter,
              emitter.elapsedFrames > 0,
              emitter.elapsedFrames < effectLifetime else {
            return
        }
        emitter.collect(into: &collector, assets: assets)
    }
}
