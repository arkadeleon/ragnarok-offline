//
//  CloudKillEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Rising toxic cloud sprite grid (`ef_cloud_kill`).
final class CloudKillEffect: ParticleEffect {
    private struct CloudPuff {
        let particle: SpriteParticle
        let origin: SIMD3<Float>
        let acceleration: Float
        let spin: Float
        let fadeFrame: Int
        let lifetimeFrames: Int
        var velocity: SIMD3<Float>
        var fadeStep: Float
    }

    private let particleLifetimeFrames = 10
    private let spriteLifetimeFrames = 40
    private let riseRotation = EffectSpace.rotationX(radians: EffectSpace.radian(degrees: 90))

    private var emitting: Bool = true
    private var centerParticles: [CloudPuff] = []
    private var gridSprites: [CloudPuff] = []

    override func open(context: EffectTickContext) {
        effectLifetime = 9999
        emitting = true
        centerParticles.removeAll()
        gridSprites.removeAll()
    }

    override func close() {
        centerParticles.removeAll()
        gridSprites.removeAll()
    }

    override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    override func onProcess(context: EffectTickContext) {
        if emitting && frame % 5 == 0 {
            addCenterParticle()
        }

        centerParticles.removeAll { !$0.particle.isActive }
        for index in centerParticles.indices {
            updatePuff(&centerParticles[index], assets: context.assets)
        }

        if emitting && frame % 9 == 0 {
            addGridSprites()
        }

        gridSprites.removeAll { !$0.particle.isActive }
        for index in gridSprites.indices {
            updatePuff(&gridSprites[index], assets: context.assets)
        }

        if emitting && !actorExists {
            emitting = false
            effectLifetime = frame + 50
        }
    }

    override func collectParticles(into collector: inout EffectPrimitiveBatchCollector, context: EffectRenderContext) {
        for puff in centerParticles where puff.particle.alpha > 0 {
            puff.particle.collect(into: &collector, context: context)
        }
        for puff in gridSprites where puff.particle.alpha > 0 {
            puff.particle.collect(into: &collector, context: context)
        }
    }

    private func addCenterParticle() {
        let particle = SpriteParticle(position: position, renderOptions: 1)
        let speed = Float(Int.random(in: 0..<20) + 20) / 80.0
        let acceleration = -(speed / 10.0) * 0.5

        particle.frameDelay = speed
        particle.scale = 0.8
        particle.alpha = 70
        particle.setSprite("이팩트\\particle3.spr")
        particle.setAction("이팩트\\particle3.act")
        particle.life = Float(particleLifetimeFrames) / 60.0

        centerParticles.append(
            CloudPuff(
                particle: particle,
                origin: .zero,
                acceleration: acceleration,
                spin: 3.0,
                fadeFrame: 8,
                lifetimeFrames: particleLifetimeFrames,
                velocity: .zero,
                fadeStep: 25.4
            )
        )
    }

    private func addGridSprites() {
        let spritePath = "이팩트\\particle3.spr"
        let actionPath = "이팩트\\particle3.act"

        for gridZ in stride(from: -10, through: 10, by: 4) {
            for gridX in stride(from: -10, through: 10, by: 4) {
                let particle = SpriteParticle(position: position, renderOptions: 1)
                let yaw = Int.random(in: 0..<360)
                let distance = Float(Int.random(in: 0..<6) + 2)
                let yawRotation = EffectSpace.rotationY(radians: EffectSpace.radian(degrees: yaw))
                let origin = EffectSpace.transformVector([0.0, 0.0, distance], by: yawRotation)
                    + [Float(gridX), 0.0, Float(gridZ)]

                let speed = Float(Int.random(in: 0..<30) + 30) / 100.0
                let acceleration = -(speed / 40.0) * 0.5
                let scale = Float(Int.random(in: 0..<50) + 40) / 170.0

                particle.frameDelay = speed
                particle.scale = scale
                particle.alpha = 0
                particle.setSprite(spritePath)
                particle.setAction(actionPath)
                particle.life = Float(spriteLifetimeFrames) / 60.0

                gridSprites.append(
                    CloudPuff(
                        particle: particle,
                        origin: origin,
                        acceleration: acceleration,
                        spin: 3.0,
                        fadeFrame: 32,
                        lifetimeFrames: spriteLifetimeFrames,
                        velocity: .zero,
                        fadeStep: 25.4
                    )
                )
            }
        }
    }

    private func updatePuff(_ puff: inout CloudPuff, assets: EffectAssetStore?) {
        let particle = puff.particle
        let speed = puff.acceleration + particle.frameDelay
        particle.frameDelay = speed

        let stepVelocity = EffectSpace.transformVector([0.0, 0.0, speed], by: riseRotation)
        puff.velocity += stepVelocity
        particle.position = position + puff.origin + puff.velocity
        particle.angle += puff.spin

        let age = particle.elapsedFrames
        let currentAlpha = Float(particle.alpha)
        if age == puff.fadeFrame {
            puff.fadeStep = -(currentAlpha / Float(max(1, puff.lifetimeFrames - age)))
        }

        let nextAlpha = min(max(currentAlpha + puff.fadeStep, 0.0), 254.0)
        particle.alpha = UInt8(nextAlpha)
        particle.elapsedFrames += 1
        particle.advanceFrame(assets: assets)
    }
}
