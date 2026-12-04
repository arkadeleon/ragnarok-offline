//
//  CartCannon.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Linear fast-traveling STR shell (`ef_new_cart_cannon`).
final class CartCannon: ParticleEffect {
    var delayMilliseconds: Int = 0

    private var particle: STRParticle?
    private var currentPosition: SIMD3<Float> = .zero
    private var startPosition: SIMD3<Float> = .zero
    private var stepDelta: SIMD3<Float> = .zero
    private var speed: Float = 1.0
    private var currentStep: Int = 0

    override func open(context: EffectTickContext) {
        let (origin, destination) = directionalEndpoints()
        currentPosition = origin
        let strPath = context.usesMinimalEffects
            ? "mineffect\\new_cart_cannon\\new_cart_cannon\\new_cart_cannon.str"
            : "new_cart_cannon\\new_cart_cannon\\new_cart_cannon.str"

        let emitter = STRParticle(position: currentPosition)
        emitter.load(strPath)
        emitter.isLooping = true
        emitter.renderMode = .screen
        particle = emitter

        speed = 1.0
        currentStep = 0
        currentPosition.y -= 10.0

        var target = destination
        target.y -= 10.0

        let delta = target - currentPosition
        let length = simd_length(delta)
        stepDelta = delta / 10.0
        if length > 0 && length < 40.0 {
            speed = 40.0 / length
            stepDelta *= speed
        }

        if length > 0 {
            let moved = currentPosition + (delta / length) * 4.0
            currentPosition = moved
        }
        startPosition = currentPosition
        position = currentPosition

        let angleRadians = atan2f(target.z - currentPosition.z, target.x - currentPosition.x)
        var yaw = context.world.cameraYawDegrees + angleRadians / EffectSpace.clientPi * 180.0
        if yaw < 0 {
            yaw += 360.0
        }
        yaw = 270.0 - yaw
        if yaw < 0 {
            yaw += 360.0
        }
        emitter.transform.angle = yaw
    }

    override func close() {
        particle = nil
    }

    override func evaluateIsAlive() -> Bool {
        Float(currentStep) <= 10.0 / speed
    }

    override func onProcess(context: EffectTickContext) {
        if delayMilliseconds > 0 {
            delayMilliseconds -= 16
            return
        }

        if let particle {
            currentPosition = startPosition + stepDelta * Float(currentStep)
            position = currentPosition
            particle.position = currentPosition
            particle.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }

        currentStep += 1
    }

    override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        guard let particle,
              let payload = particle.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) else {
            return []
        }
        return [payload]
    }
}
