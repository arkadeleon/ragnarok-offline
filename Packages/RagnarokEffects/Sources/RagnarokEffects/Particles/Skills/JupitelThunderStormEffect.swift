//
//  JupitelThunderStormEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Projectile lightning orb followed by a staggered multi-quadrant thunderbolt storm (`ef_hn_jupitel_thunder_storm`).
final class JupitelThunderStormEffect: ParticleEffect {
    private var ball: STRParticle?
    private var bolts: [STRParticle] = []
    private var startPosition: SIMD3<Float> = .zero
    private var destinationPosition: SIMD3<Float> = .zero
    private let travelDuration: Int = 10

    override func open(context: EffectTickContext) {
        let (origin, destination) = directionalEndpoints()
        startPosition = origin
        destinationPosition = destination
        bolts.removeAll()

        let ballParticle = STRParticle(position: startPosition)
        ballParticle.load("HYPER_NOVICE\\HN_JUPITEL_THUNDER_STORM\\jupitel_thunder_storm_ball\\jupitel_thunder_storm_ball.str")
        ballParticle.renderMode = .screen
        ballParticle.transform.angle = ParticleMath.screenAngle(
            from: startPosition,
            to: destinationPosition,
            cameraYawDegrees: context.world.cameraYawDegrees,
            cameraPitchDegrees: context.world.cameraPitchDegrees
        )
        ball = ballParticle

        let level = max(1, effectLevel)
        let lastDelay = ((level - 1) / 2 + 6) * 150
        let rings = (level - 1) / 4
        let range = Float(rings * 10 + 25) * 0.5
        let corners: [(Float, Float)] = [(-1, 1), (1, 1), (-1, -1), (1, -1)]

        var time = 80
        while time <= lastDelay {
            for (cornerIndex, corner) in corners.enumerated() {
                let randX = Float.random(in: 0...max(0, range))
                let randZ = Float.random(in: 0...max(0, range))
                let variant = Int.random(in: 0..<3)
                let boltPath = String(
                    format: "HYPER_NOVICE\\HN_JUPITEL_THUNDER_STORM\\jupitel_thunder_storm\\jupitel_thunder_storm_%02d.str",
                    variant
                )
                let boltPosition = SIMD3<Float>(
                    destinationPosition.x + corner.0 * (randX + 0.5),
                    destinationPosition.y - 15.0,
                    destinationPosition.z + corner.1 * (randZ + 0.5)
                )

                let bolt = STRParticle(position: boltPosition)
                bolt.load(boltPath)
                bolt.renderMode = .screen
                bolt.delayMilliseconds = time
                bolts.append(bolt)

                if cornerIndex == 0 {
                    events.append(
                        ParticleEffectEvent(
                            kind: .sound,
                            frame: time / 16 + 1,
                            text: "effect\\HYPER_NOVICE\\hu_jupitel_thunder_storm.wav"
                        )
                    )
                }
            }
            time += 80
        }
    }

    override func close() {
        ball = nil
        bolts.removeAll()
    }

    override func evaluateIsAlive() -> Bool {
        ball != nil || !bolts.isEmpty
    }

    override func onProcess(context: EffectTickContext) {
        if let ball {
            let progress = min(1.0, Float(frame) / Float(travelDuration))
            ball.position = simd_mix(startPosition, destinationPosition, SIMD3<Float>(repeating: progress))
            ball.transform.angle = ParticleMath.screenAngle(
                from: startPosition,
                to: destinationPosition,
                cameraYawDegrees: context.world.cameraYawDegrees,
                cameraPitchDegrees: context.world.cameraPitchDegrees
            )
            ball.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
            if frame >= travelDuration || ball.life < 0 {
                self.ball = nil
            }
        }

        for bolt in bolts {
            bolt.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
        bolts.removeAll { $0.life < 0 }
    }

    override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        var payloads: [STREffectRenderer.RenderPayload] = []
        if let ball,
           let payload = ball.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) {
            payloads.append(payload)
        }
        for bolt in bolts {
            if let payload = bolt.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) {
                payloads.append(payload)
            }
        }
        return payloads
    }
}
