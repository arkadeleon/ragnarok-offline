//
//  TriangleShotArrow.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Linear fast-traveling STR arrow (`ef_new_triangleshot_arrow`).
final class TriangleShotArrow: ParticleEffect {
    var delayMilliseconds: Int = 0

    private var arrow: STRParticle?
    private var currentPosition: SIMD3<Float> = .zero
    private var originPosition: SIMD3<Float> = .zero
    private var stepDelta: SIMD3<Float> = .zero
    private var speed: Float = 1.0
    private var step: Int = 0

    override func open(context: EffectTickContext) {
        let (origin, destination) = directionalEndpoints()
        currentPosition = origin
        let strPath = context.usesMinimalEffects
            ? "mineffect\\new_triangleshot\\new_triangleshot_arrow\\new_triangleshot_arrow.str"
            : "new_triangleshot\\new_triangleshot_arrow\\new_triangleshot_arrow.str"

        let emitter = STRParticle(position: currentPosition)
        emitter.load(strPath)
        emitter.isLooping = true
        emitter.renderMode = .screen
        arrow = emitter

        speed = 1.0
        step = 0
        currentPosition.y -= 10.0

        var target = destination
        target.y -= 10.0

        let delta = target - currentPosition
        let length = simd_length(delta)
        stepDelta = delta * 0.125
        if length > 0 && length < 40.0 {
            speed = 40.0 / length
            stepDelta *= speed
        }

        if length > 0 {
            currentPosition += (delta / length) * 4.0
        }
        originPosition = currentPosition
        position = currentPosition

        let angleRadians = atan2f(target.z - currentPosition.z, target.x - currentPosition.x)
        var yaw = context.world.cameraYawDegrees + angleRadians / EffectSpace.clientPi * 180.0
        if yaw < 0 {
            yaw += 360.0
        }
        emitter.transform.angle = 360.0 - yaw
    }

    override func close() {
        arrow = nil
    }

    override func evaluateIsAlive() -> Bool {
        Float(step) <= 8.0 / speed
    }

    override func onProcess(context: EffectTickContext) {
        if delayMilliseconds > 0 {
            delayMilliseconds -= 16
            return
        }

        if let arrow {
            currentPosition = originPosition + stepDelta * Float(step)
            position = currentPosition
            arrow.position = currentPosition
            arrow.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }

        step += 1
    }

    override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        guard let arrow,
              let payload = arrow.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) else {
            return []
        }
        return [payload]
    }
}
