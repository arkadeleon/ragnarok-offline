//
//  HealSpEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Three concentric rotating blue SP recovery cylinders with rising sparkle sprites.
final class HealSpEffect: ParticleEffect {
    private struct RingSegment {
        let particle: Particle
        let innerRadius: Float
        let outerRadius: Float
        let spinSpeed: Float
        let endFrame: Int
        let maxAlpha: Int
        var fadeStep: Float
        var angle: Float
        var alphaValue: Float
    }

    private struct Sparkle {
        let sprite: SpriteParticle
        let radius: Float
        let angle: Float
        let acceleration: Float
        let delay: Int
        var lift: Float
        var fade: Float
        var velocity: SIMD3<Float>
    }

    private var rings: [RingSegment] = []
    private var sparkles: [Sparkle] = []
    private var holdFrame: Int = 80
    private var alphaLevel: Int = 0

    override func open(context: EffectTickContext) {
        effectLifetime = 100
        holdFrame = 80
        alphaLevel = 0
        rings.removeAll()
        sparkles.removeAll()

        addRing(inner: 2.5, outer: 2.5, height: 15.0, maxAlpha: 16)
        addRing(inner: 3.5, outer: 3.5, height: 25.0, maxAlpha: 32)
        addRing(inner: 4.5, outer: 4.5, height: 35.0, maxAlpha: 64)
    }

    override func close() {
        rings.removeAll()
        sparkles.removeAll()
    }

    override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    override func onProcess(context: EffectTickContext) {
        if frame % 2 == 0 {
            spawnSparkle()
        }

        for index in rings.indices {
            updateRing(at: index)
            rings[index].particle.elapsedFrames += 1
        }

        var nextSparkles: [Sparkle] = []
        nextSparkles.reserveCapacity(sparkles.count)
        for var sparkle in sparkles {
            guard sparkle.sprite.isActive else {
                continue
            }
            updateSparkle(&sparkle)
            sparkle.sprite.elapsedFrames += 1
            sparkle.sprite.advanceFrame(assets: context.assets)
            nextSparkles.append(sparkle)
        }
        sparkles = nextSparkles
    }

    override func collectParticles(into collector: inout EffectPrimitiveBatchCollector, context: EffectRenderContext) {
        for ring in rings where ring.particle.alpha > 0 {
            collectRing(ring, into: &collector, context: context)
        }

        for sparkle in sparkles where sparkle.sprite.alpha > 0 {
            sparkle.sprite.collect(into: &collector, context: context)
        }
    }

    private func addRing(inner: Float, outer: Float, height: Float, maxAlpha: Int) {
        let fadeStep = Float(maxAlpha) / 30.0
        for segment in 0..<10 {
            let particle = Particle(position: position)
            particle.effectID = effectID
            particle.columnIndex = segment
            particle.rowIndex = 0
            particle.groupIndex = 1
            particle.scale = height
            particle.alpha = 0
            particle.setColor(32, 176, 232)
            particle.setTexture("effect\\alpha_down.tga")

            rings.append(
                RingSegment(
                    particle: particle,
                    innerRadius: inner,
                    outerRadius: outer,
                    spinSpeed: 5.0,
                    endFrame: holdFrame,
                    maxAlpha: maxAlpha,
                    fadeStep: fadeStep,
                    angle: 0.0,
                    alphaValue: 0.0
                )
            )
        }
    }

    private func spawnSparkle() {
        let angle = Float(Int.random(in: 0..<360))
        let rotation = EffectSpace.rotationY(radians: EffectSpace.radian(degrees: Int(angle)))
        let initialVelocity = EffectSpace.transformPoint([0.0, 0.0, 3.0], by: rotation)

        let sprite = SpriteParticle(position: position, renderOptions: 1)
        sprite.life = 0.5
        sprite.scale = 0.55
        sprite.flags = 1
        sprite.alpha = 254
        sprite.setSprite("이팩트\\particle2.spr")
        sprite.setAction("이팩트\\particle2.act")

        sparkles.append(
            Sparkle(
                sprite: sprite,
                radius: 3.0,
                angle: angle,
                acceleration: 0.02666667,
                delay: 20,
                lift: -1.2,
                fade: 0.0,
                velocity: initialVelocity
            )
        )
    }

    private func updateRing(at index: Int) {
        var fade = rings[index].fadeStep
        let spin = rings[index].spinSpeed
        let endFrame = rings[index].endFrame
        let maxAlpha = rings[index].maxAlpha
        let alpha = rings[index].alphaValue
        let angle = spin + rings[index].angle
        let nextAngle = angle + spin

        if frame == endFrame {
            let remaining = max(1, effectLifetime - frame)
            fade = -(alpha / Float(remaining))
        }

        let level = min(max(alpha + fade, 0.0), Float(maxAlpha))
        alphaLevel = Int(level)

        rings[index].fadeStep = fade
        rings[index].angle = nextAngle
        rings[index].alphaValue = level
        rings[index].particle.alpha = UInt8(clamping: alphaLevel)
        rings[index].particle.transform = EffectSpace.rotationY(
            radians: EffectSpace.radian(degrees: Int(angle))
        )
    }

    private func updateSparkle(_ sparkle: inout Sparkle) {
        let lift = sparkle.acceleration + sparkle.lift
        sparkle.lift = lift
        sparkle.velocity.y += lift

        let rotation = EffectSpace.rotationY(radians: EffectSpace.radian(degrees: Int(sparkle.angle)))
        let point = EffectSpace.transformPoint([0.0, 0.0, sparkle.radius], by: rotation)
        sparkle.sprite.position = point + sparkle.velocity + position

        let elapsed = sparkle.sprite.elapsedFrames
        let alpha = Float(sparkle.sprite.alpha)
        let level: Float
        if frame < holdFrame {
            if elapsed == sparkle.delay {
                let remaining = max(1, 30 - elapsed)
                sparkle.fade = -(alpha / Float(remaining))
            }
            level = min(max(alpha + sparkle.fade, 0.0), 255.0)
        } else {
            level = Float(alphaLevel)
        }

        sparkle.sprite.alpha = UInt8(clamping: Int(level))
    }

    private func collectRing(
        _ ring: RingSegment,
        into collector: inout EffectPrimitiveBatchCollector,
        context: EffectRenderContext
    ) {
        let particle = ring.particle
        let segment = particle.columnIndex
        let height = particle.scale
        let outer = ring.outerRadius
        let inner = ring.innerRadius
        let startCos = EffectSpace.cosine(degrees: segment * 36)
        let startSin = EffectSpace.sine(degrees: segment * 36)
        let endCos = EffectSpace.cosine(degrees: segment * 36 + 36)
        let endSin = EffectSpace.sine(degrees: segment * 36 + 36)

        particle.localVertices = (
            [startCos * outer, 0.0, startSin * outer],
            [endCos * outer, 0.0, endSin * outer],
            [startCos * inner, -height, startSin * inner],
            [endCos * inner, -height, endSin * inner]
        )

        let left = Float(segment % 4) * 0.25
        particle.collect(
            into: &collector,
            context: context,
            usesTransformDirectly: false,
            uvTop: 1.0,
            uvBottom: 0.0,
            uvLeft: left,
            uvRight: left + 0.25,
            depthTest: true
        )
    }
}
