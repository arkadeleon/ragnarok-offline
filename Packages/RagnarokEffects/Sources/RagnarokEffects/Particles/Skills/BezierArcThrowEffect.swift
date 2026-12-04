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
class BezierArcThrowEffect: ParticleEffect {
    var strPath: String {
        ""
    }

    private var particle: STRParticle?
    private var launchPosition: SIMD3<Float> = .zero
    private var progress: Float = 1.0
    private var isActiveState: Bool = true

    func setTarget(_ target: SIMD3<Float>) {
        targetPosition = target
    }

    override func open(context: EffectTickContext) {
        let (origin, destination) = directionalEndpoints()
        let emitter = STRParticle(position: origin)
        emitter.load(strPath)
        emitter.isLooping = true
        emitter.renderMode = .screen
        particle = emitter

        launchPosition = origin
        targetPosition = destination
        progress = 1.0
        isActiveState = true
    }

    override func close() {
        particle = nil
    }

    override func evaluateIsAlive() -> Bool {
        isActiveState
    }

    override func onProcess(context: EffectTickContext) {
        guard isActiveState else {
            return
        }
        guard actorExists, let particle else {
            isActiveState = false
            return
        }

        if let targetObjectID, let targetState = context.world.targetState(for: targetObjectID) {
            targetPosition = targetState.effectPosition
        }

        let originPosition = (ownerObjectID != nil && ownerObjectID == targetObjectID) ? launchPosition : position
        let yaw = context.world.cameraYawDegrees
        let pitch = context.world.cameraPitchDegrees
        let viewDelta = ParticleMath.effectDeltaToViewSpace(
            targetPosition - originPosition,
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

    override func collectSTRPayloads(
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
