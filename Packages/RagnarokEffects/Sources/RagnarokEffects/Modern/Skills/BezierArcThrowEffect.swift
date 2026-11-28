//
//  BezierArcThrowEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Base class for curved quadratic-Bezier STR projectile throws from `position` to `targetPosition`.
@MainActor
open class BezierArcThrowEffect: ParticleEffect {
    open var strPath: String { "" }

    private var particle: STRParticle?
    public var targetPosition: SIMD3<Float> = .zero
    private var progress: Float = 1.0
    private var isActiveState: Bool = true

    public func setTarget(_ target: SIMD3<Float>) {
        targetPosition = target
    }

    open override func open(context: EffectTickContext) {
        let emitter = STRParticle(position: position)
        emitter.load(strPath)
        emitter.isLooping = true
        emitter.renderMode = .screen
        particle = emitter

        targetPosition = sourcePosition
        progress = 1.0
        isActiveState = true
    }

    open override func close() {
        particle = nil
    }

    open override func evaluateIsAlive() -> Bool {
        isActiveState
    }

    open override func onProcess(context: EffectTickContext) {
        guard isActiveState else {
            return
        }
        guard actorExists, let particle else {
            isActiveState = false
            return
        }

        if let sourceObjectID, let sourceState = context.world.targetState(for: sourceObjectID) {
            targetPosition = sourceState.effectPosition
        }

        let yaw = context.world.cameraYawDegrees
        let pitch = context.world.cameraPitchDegrees
        let viewDelta = ParticleMath.effectDeltaToViewSpace(
            targetPosition - position,
            cameraYawDegrees: yaw,
            cameraPitchDegrees: pitch
        )
        let rotationAngle: Float = viewDelta.x >= 0 ? 4.1887894 : 2.0943947
        let rotation = EffectSpace.rotationY(radians: rotationAngle)

        let liftedOrigin = position + ParticleMath.viewOffsetToEffectOffset(
            SIMD3<Float>(0, -10.0, 0),
            cameraYawDegrees: yaw,
            cameraPitchDegrees: pitch
        )

        progress -= 0.07

        let delta = targetPosition - liftedOrigin
        let rotated = EffectSpace.transformVector(delta, by: rotation)
        let control = targetPosition + rotated

        let u = 1.0 - progress
        particle.position = targetPosition * (u * u) + control * (2.0 * progress * u) + liftedOrigin * (progress * progress)
        particle.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)

        if progress <= 0.0 {
            self.particle = nil
        }
    }

    open override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        guard let particle, let payload = particle.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) else {
            return []
        }
        return [payload]
    }
}

/// Curved Bezier throw for Thundering Orb (`ef_unk_2441`).
@MainActor
public final class ThunderingOrbEffect: BezierArcThrowEffect {
    public override var strPath: String {
        "DRUID\\KR_THUNDERING_ORB\\thundering_orb_orb\\thundering_orb_small.str"
    }
}

/// Curved Bezier throw for Wind Bomb (`ef_unk_2468`).
@MainActor
public final class WindBombEffect: BezierArcThrowEffect {
    public override var strPath: String {
        "DRUID\\DR_WIND_BOMB\\wind_bomb_tornado\\wind_bomb_tornado.str"
    }
}
