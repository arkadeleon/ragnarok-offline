//
//  FuumaShouakuEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Flying shuriken STR projectile that transitions into a looping trap at its destination (`ef_ss_fuumashouaku`).
final class FuumaShouakuEffect: ParticleEffect {
    private var projectile: STRParticle?
    private var groundLoop: STRParticle?
    private var startPosition: SIMD3<Float> = .zero
    private var destinationPosition: SIMD3<Float> = .zero
    private var travelFrames: Int = 1

    override func open(context: EffectTickContext) {
        retained = true
        let (origin, destination) = directionalEndpoints()
        startPosition = origin
        destinationPosition = destination
        groundLoop = nil

        let distance = simd_distance(startPosition, destinationPosition)
        travelFrames = max(1, Int(distance * 0.5))

        let flying = STRParticle(position: startPosition)
        flying.load("SHINKIRO_SHIRANUI\\SS_FUUMASHOUAKU\\fuumashouaku\\fuumashouaku.str")
        flying.renderMode = .screen
        flying.transform.angle = ParticleMath.screenAngle(
            from: startPosition,
            to: destinationPosition,
            cameraYawDegrees: context.world.cameraYawDegrees,
            cameraPitchDegrees: context.world.cameraPitchDegrees
        )
        projectile = flying
    }

    override func close() {
        projectile = nil
        groundLoop = nil
    }

    override func evaluateIsAlive() -> Bool {
        actorExists
    }

    override func onProcess(context: EffectTickContext) {
        if let projectile {
            let progress = min(1.0, Float(frame) / Float(travelFrames))
            projectile.position = simd_mix(startPosition, destinationPosition, SIMD3<Float>(repeating: progress))
            projectile.transform.angle = ParticleMath.screenAngle(
                from: startPosition,
                to: destinationPosition,
                cameraYawDegrees: context.world.cameraYawDegrees,
                cameraPitchDegrees: context.world.cameraPitchDegrees
            )
            projectile.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)

            if frame >= travelFrames || projectile.life < 0 {
                self.projectile = nil
                let loop = STRParticle(position: destinationPosition)
                loop.load("SHINKIRO_SHIRANUI\\SS_FUUMASHOUAKU\\fuumashouaku_00\\fuumashouaku_00.str")
                loop.isLooping = true
                loop.renderMode = .screen
                groundLoop = loop

                context.world.playSound(
                    named: "effect\\SHINKIRO_SHIRANUI\\SS_FUUMASHOUAKU.wav",
                    atWorldPosition: EffectSpace.toWorldPosition(destinationPosition),
                    delay: 0
                )
            }
        } else if let groundLoop {
            groundLoop.position = destinationPosition
            groundLoop.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
    }

    override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        if let projectile,
           let payload = projectile.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) {
            return [payload]
        }
        if let groundLoop,
           let payload = groundLoop.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) {
            return [payload]
        }
        return []
    }
}
