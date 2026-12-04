//
//  AcidifiedThrow.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokConstants
import RagnarokRendering
import simd

/// Curved quadratic-Bezier elemental throw followed by a three-layer STR ground impact.
final class AcidifiedThrow: ParticleEffect {
    private var projectileEmitter: STRParticle?
    private var impactEmitters: [STRParticle?] = [nil, nil, nil]
    private var launchPosition: SIMD3<Float> = .zero
    private var impactPosition: SIMD3<Float> = .zero
    private var trajectoryTime: Float = 1.0
    private var isActiveState: Bool = true

    override func open(context: EffectTickContext) {
        let (origin, destination) = directionalEndpoints()
        let paths = strPaths(for: effectID)
        let projectile = STRParticle(position: origin)
        projectile.load(paths.projectile)
        projectile.isLooping = true
        projectile.renderMode = .screen
        projectileEmitter = projectile

        let impact0 = STRParticle(position: destination)
        impact0.load(paths.impactMain)
        impact0.renderMode = .screen

        let impact1 = STRParticle(position: destination)
        impact1.load(paths.impactBottom)
        impact1.renderMode = .screen

        let impact2 = STRParticle(position: destination)
        impact2.load(paths.impactWater)
        impact2.renderMode = .screen

        impactEmitters = [impact0, impact1, impact2]
        launchPosition = origin
        impactPosition = destination
        trajectoryTime = 1.0
        isActiveState = true
    }

    override func close() {
        projectileEmitter = nil
        impactEmitters = [nil, nil, nil]
    }

    override func evaluateIsAlive() -> Bool {
        isActiveState
    }

    override func onProcess(context: EffectTickContext) {
        guard actorExists else {
            isActiveState = false
            return
        }

        if let targetObjectID, let targetState = context.world.targetState(for: targetObjectID) {
            impactPosition = targetState.effectPosition
        }

        if let projectile = projectileEmitter {
            let originPosition = (ownerObjectID != nil && ownerObjectID == targetObjectID) ? launchPosition : position
            let yaw = context.world.cameraYawDegrees
            let pitch = context.world.cameraPitchDegrees
            let viewDelta = ParticleMath.effectDeltaToViewSpace(
                impactPosition - originPosition,
                cameraYawDegrees: yaw,
                cameraPitchDegrees: pitch
            )
            let rotationAngle: Float = viewDelta.x >= 0 ? 4.1887894 : 2.0943947
            let rotation = EffectSpace.rotationY(radians: rotationAngle)

            let liftedOrigin = originPosition + ParticleMath.viewOffsetToEffectOffset(
                [0, -10.0, 0],
                cameraYawDegrees: yaw,
                cameraPitchDegrees: pitch
            )

            trajectoryTime -= 0.07

            let delta = impactPosition - liftedOrigin
            let rotated = EffectSpace.transformVector(delta, by: rotation)
            let control = impactPosition + rotated

            projectile.position = pointOnCurve(
                start: impactPosition,
                control: control,
                end: liftedOrigin,
                t: trajectoryTime
            )
            projectile.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)

            if trajectoryTime <= 0.0 {
                projectileEmitter = nil
                let soundWorldPos = EffectSpace.toWorldPosition(impactPosition)
                context.world.playSound(
                    named: "effect\\BO_ACIDIFIED_ZONE.wav",
                    atWorldPosition: soundWorldPos,
                    delay: 0
                )
                if let elementalSound = elementalSoundName(for: effectID) {
                    context.world.playSound(
                        named: elementalSound,
                        atWorldPosition: soundWorldPos,
                        delay: 0
                    )
                }
            }
            return
        }

        var activeCount = 0
        for index in impactEmitters.indices {
            guard let emitter = impactEmitters[index] else {
                continue
            }
            if emitter.life < 0 {
                impactEmitters[index] = nil
                continue
            }
            emitter.position = [
                impactPosition.x - 1.0,
                impactPosition.y - 14.0,
                impactPosition.z
            ]
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
            if emitter.life < 0 {
                impactEmitters[index] = nil
            } else {
                activeCount += 1
            }
        }

        if activeCount == 0 {
            isActiveState = false
        }
    }

    override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        if let projectile = projectileEmitter {
            if let payload = projectile.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) {
                return [payload]
            }
            return []
        }

        return impactEmitters.compactMap { emitter in
            emitter?.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world)
        }
    }

    private func pointOnCurve(
        start: SIMD3<Float>,
        control: SIMD3<Float>,
        end: SIMD3<Float>,
        t: Float
    ) -> SIMD3<Float> {
        let u = 1.0 - t
        return start * (u * u) + control * (2.0 * t * u) + end * (t * t)
    }

    private func strPaths(
        for effectID: EffectID
    ) -> (projectile: String, impactMain: String, impactBottom: String, impactWater: String) {
        switch effectID {
        case .ef_acidified_zone_fire:
            return (
                "acidified_zone_fire\\acidified_zone_fire_c\\acidified_zone_fire_c.str",
                "acidified_zone_fire\\acidified_zone_fire_b\\acidified_zone_fire_b.str",
                "acidified_zone_fire\\acidified_zone_fire_b_bottom\\acidified_zone_fire_b_bottom.str",
                "acidified_zone_fire\\acidified_zone_fire_water\\acidified_zone_fire_water.str"
            )
        case .ef_acidified_zone_water:
            return (
                "acidified_zone_water\\acidified_zone_water_c\\acidified_zone_water_c.str",
                "acidified_zone_water\\acidified_zone_water_b\\acidified_zone_water_b.str",
                "acidified_zone_water\\acidified_zone_water_b_bottom\\acidified_zone_water_b_bottom.str",
                "acidified_zone_water\\acidified_zone_water_water\\acidified_zone_water_water.str"
            )
        case .ef_acidified_zone_wind:
            return (
                "acidified_zone_wind\\acidified_zone_wind_c\\acidified_zone_wind_c.str",
                "acidified_zone_wind\\acidified_zone_wind_b\\acidified_zone_wind_b.str",
                "acidified_zone_wind\\acidified_zone_wind_b_bottom\\acidified_zone_wind_b_bottom.str",
                "acidified_zone_wind\\acidified_zone_wind_water\\acidified_zone_wind_water.str"
            )
        default:
            return (
                "acidified_zone_ground\\acidified_zone_ground_c\\acidified_zone_ground_c.str",
                "acidified_zone_ground\\acidified_zone_ground_b\\acidified_zone_ground_b.str",
                "acidified_zone_ground\\acidified_zone_ground_b_bottom\\acidified_zone_ground_b_bottom.str",
                "acidified_zone_ground\\acidified_zone_ground_water\\acidified_zone_ground_water.str"
            )
        }
    }

    private func elementalSoundName(for effectID: EffectID) -> String? {
        switch effectID {
        case .ef_acidified_zone_fire: "effect\\BO_ACIDIFIED_ZONE_FIRE.wav"
        case .ef_acidified_zone_water: "effect\\BO_ACIDIFIED_ZONE_WATER.wav"
        case .ef_acidified_zone_wind: "effect\\BO_ACIDIFIED_ZONE_WIND.wav"
        case .ef_acidified_zone_ground: "effect\\BO_ACIDIFIED_ZONE_GROUND.wav"
        default: nil
        }
    }
}
