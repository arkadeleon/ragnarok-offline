//
//  StarEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Ambient field of drifting, pulsing, six-frame twinkling star sprites.
final class StarEffect: ParticleEffect {
    private struct Star {
        let particle: Particle
        var angle0: Int = 0
        var target0: Int = 0
        var angle2: Int = 0
        var target2: Int = 0
        var lifetime: Int = 300
        var textureIndex: Int = 1
        var baseScale: Float = 20.0
        var phase: Int = 0
    }

    private var stars: [Star] = []

    override func open(context: EffectTickContext) {
        stars.removeAll()
        stars.reserveCapacity(260)

        for ring in 0..<65 {
            for index in 0..<4 {
                let particle = Particle(position: position)
                particle.effectID = effectID
                particle.groupIndex = 1
                particle.columnIndex = index
                particle.rowIndex = ring

                var star = Star(particle: particle)
                setupStar(&star)
                stars.append(star)
            }
        }
    }

    override func close() {
        stars.removeAll()
    }

    override func evaluateIsAlive() -> Bool {
        actorExists
    }

    override func onProcess(context: EffectTickContext) {
        let pitchRadians = context.world.cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        let rotation = EffectSpace.rotationX(radians: pitchRadians)

        for index in stars.indices {
            stars[index].particle.position = position
            advanceTexture(at: index)
            updateAlpha(at: index)
            updatePosition(at: index)
            updateScale(at: index)
            let particleScale = stars[index].particle.scale
            stars[index].particle.transform = rotation * EffectSpace.makeScaleMatrix(particleScale, particleScale, 1.0)
            stars[index].particle.elapsedFrames += 1
        }
    }

    override func collectParticles(into collector: inout EffectPrimitiveBatchCollector, context: EffectRenderContext) {
        for star in stars where star.particle.alpha > 0 {
            star.particle.collect(
                into: &collector,
                context: context,
                usesTransformDirectly: false,
                uvTop: 0.0,
                uvBottom: 1.0,
                uvLeft: 0.0,
                uvRight: 1.0,
                depthTest: true
            )
        }
    }

    private func setupStar(_ star: inout Star) {
        let particle = star.particle
        particle.elapsedFrames = 0
        particle.alpha = 0

        star.angle0 = Int.random(in: 0..<360)
        star.target0 = Int.random(in: 0..<360)
        star.angle2 = Int.random(in: 0..<360)
        star.target2 = Int.random(in: 0..<360)
        star.lifetime = Int.random(in: 0..<200) + 300
        star.textureIndex = 1
        star.baseScale = Float(Int.random(in: 0..<20)) + 20.0
        star.phase = Int.random(in: 0..<360)
        particle.setTexture("effect\\star01.bmp")

        var offsetZ = Float(Int.random(in: 0..<200) + 25)
        let offsetY = Float(Int.random(in: 0..<10)) + 80.0
        var offsetX = Float(Int.random(in: 0..<200) + 25)
        if Int.random(in: 0..<2) == 0 {
            offsetX = -offsetX
        }
        if Int.random(in: 0..<2) == 0 {
            offsetZ = -offsetZ
        }
        particle.offset = [offsetX, offsetY, offsetZ]
    }

    private func advanceTexture(at index: Int) {
        let particle = stars[index].particle
        guard particle.elapsedFrames % 14 == 0 else {
            return
        }

        var texture = stars[index].textureIndex + 1
        if texture > 6 {
            texture = 1
        }
        stars[index].textureIndex = texture
        particle.setTexture("effect\\star0\(texture).bmp")
    }

    private func updateAlpha(at index: Int) {
        let particle = stars[index].particle
        var alpha = Int(particle.alpha)
        if particle.elapsedFrames < 80 {
            alpha += 3
        }
        if particle.elapsedFrames > stars[index].lifetime {
            alpha -= 1
            if alpha <= 0 {
                setupStar(&stars[index])
                alpha = 0
            }
        }
        particle.alpha = UInt8(clamping: alpha)
    }

    private func updatePosition(at index: Int) {
        let (angle0, target0) = stepAnglePair(current: stars[index].angle0, target: stars[index].target0)
        stars[index].angle0 = angle0
        stars[index].target0 = target0

        let (angle2, target2) = stepAnglePair(current: stars[index].angle2, target: stars[index].target2)
        stars[index].angle2 = angle2
        stars[index].target2 = target2

        let particle = stars[index].particle
        var offset = particle.offset
        offset.x += EffectSpace.sine(degrees: angle0) * 0.05
        offset.z += EffectSpace.sine(degrees: angle2) * 0.05
        particle.offset = offset
        particle.position = [offset.x + position.x, offset.y, offset.z + position.z]
    }

    private func stepAnglePair(current: Int, target: Int) -> (Int, Int) {
        var current = current
        var target = target
        if target > current {
            current = min(current + 1, 359)
            if current > target {
                target = current > 0 ? Int.random(in: 0..<current) : 0
            }
        } else {
            current = max(current - 1, 0)
            if current <= target {
                target = 359 - (current > 0 ? Int.random(in: 0..<current) : 0)
            }
        }
        return (current, target)
    }

    private func updateScale(at index: Int) {
        var phase = stars[index].phase + 1
        if phase >= 360 {
            phase -= 360
        }
        if phase < 0 {
            phase = 0
        }
        let baseScale = stars[index].baseScale
        stars[index].particle.scale = baseScale * EffectSpace.sine(degrees: phase) * 0.05 + baseScale
        stars[index].phase = phase
    }
}
