//
//  MagnumBreakEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Expanding ground shockwave rings and spinning spherical blast dome.
final class MagnumBreakEffect: ParticleEffect {
    private struct RingSegment {
        let particle: Particle
        let angle: Int
        let deceleration: Float
        let maxScale: Float
        var speed: Float
        var outerRadius: Float
    }

    private struct WavePatch {
        let particle: Particle
        let deceleration: Float
        let spinSpeed: Float
        var speed: Float
        var spin: Float
    }

    private var rings: [RingSegment] = []
    private var waves: [WavePatch] = []
    private var fadeStep: Float = 16.933333
    private var fadeFrame: Int = 15
    private var currentAlpha: Int = 0

    override func open(context: EffectTickContext) {
        effectLifetime = 30
        fadeStep = 16.933333
        fadeFrame = 15
        currentAlpha = 0
        rings.removeAll()
        waves.removeAll()

        addRings()
        addRings()
        addWaves()
    }

    override func close() {
        rings.removeAll()
        waves.removeAll()
    }

    override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    override func onProcess(context: EffectTickContext) {
        let ringRotation = EffectSpace.rotationX(radians: 1.570796)
        for index in rings.indices {
            advanceRing(at: index, rotation: ringRotation)
            rings[index].particle.elapsedFrames += 1
        }

        for index in waves.indices {
            advanceWave(at: index)
            waves[index].particle.elapsedFrames += 1
        }

        if frame == fadeFrame {
            let remaining = max(1, effectLifetime - frame)
            fadeStep = Float(-(currentAlpha / remaining))
        }

        currentAlpha = Int(Float(currentAlpha) + fadeStep)
        if currentAlpha < 0 {
            currentAlpha = 0
        } else if currentAlpha > 255 {
            currentAlpha = 255
        }
    }

    override func collectParticles(into collector: inout EffectPrimitiveBatchCollector, context: EffectRenderContext) {
        for ring in rings where ring.particle.alpha > 0 {
            collectRing(ring, into: &collector, context: context)
        }

        for wave in waves where wave.particle.alpha > 0 {
            collectWave(wave, into: &collector, context: context)
        }
    }

    private func addRings() {
        let growth = -(1.75 / Float(effectLifetime)) * 0.5

        for index in 0..<10 {
            let particle = Particle(position: position)
            particle.effectID = effectID
            particle.columnIndex = index
            particle.rowIndex = 0
            particle.groupIndex = 1
            particle.scale = 0.0
            particle.alpha = 0
            particle.setTexture("effect\\ring_yellow.tga")

            rings.append(
                RingSegment(
                    particle: particle,
                    angle: index * 36,
                    deceleration: growth,
                    maxScale: 12.0,
                    speed: 1.75,
                    outerRadius: 0.0
                )
            )
        }
    }

    private func addWaves() {
        let growth = -(1.15 / Float(effectLifetime)) * 0.5

        for tilt in stride(from: -90, through: 54, by: 36) {
            for angle in stride(from: 0, through: 324, by: 36) {
                let particle = Particle(position: position)
                particle.effectID = effectID
                particle.columnIndex = angle
                particle.rowIndex = tilt
                particle.groupIndex = 1
                particle.scale = 0.0
                particle.alpha = 0
                particle.setTexture("effect\\대폭발.tga")

                waves.append(
                    WavePatch(
                        particle: particle,
                        deceleration: growth,
                        spinSpeed: 3.0,
                        speed: 1.15,
                        spin: 0.0
                    )
                )
            }
        }
    }

    private func advanceRing(at index: Int, rotation: simd_float4x4) {
        let speed = max(0.0, rings[index].deceleration + rings[index].speed)
        let particle = rings[index].particle
        let scale = min(rings[index].maxScale, speed + particle.scale)

        rings[index].speed = speed
        rings[index].outerRadius += speed
        particle.scale = scale
        particle.alpha = UInt8(clamping: currentAlpha)
        particle.transform = rotation
    }

    private func advanceWave(at index: Int) {
        let speed = waves[index].deceleration + waves[index].speed
        let particle = waves[index].particle

        waves[index].speed = speed
        waves[index].spin += waves[index].spinSpeed
        particle.scale += speed
        particle.alpha = UInt8(clamping: currentAlpha)
    }

    private func collectRing(
        _ ring: RingSegment,
        into collector: inout EffectPrimitiveBatchCollector,
        context: EffectRenderContext
    ) {
        let particle = ring.particle
        let outer = ring.outerRadius
        let inner = outer - particle.scale
        let cos0 = EffectSpace.cosine(degrees: ring.angle)
        let sin0 = EffectSpace.sine(degrees: ring.angle)
        let cos1 = EffectSpace.cosine(degrees: ring.angle + 36)
        let sin1 = EffectSpace.sine(degrees: ring.angle + 36)

        particle.localVertices = (
            [cos0 * inner, sin0 * inner, 0.0],
            [cos1 * inner, sin1 * inner, 0.0],
            [cos0 * outer, sin0 * outer, 0.0],
            [cos1 * outer, sin1 * outer, 0.0]
        )

        let left = Float(particle.columnIndex % 4) * 0.25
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

    private func collectWave(
        _ wave: WavePatch,
        into collector: inout EffectPrimitiveBatchCollector,
        context: EffectRenderContext
    ) {
        let particle = wave.particle
        let yaw = particle.columnIndex
        let pitch = particle.rowIndex
        let spin = Int(wave.spin)
        let yaw0 = EffectSpace.radian(degrees: spin + yaw)
        let pitch0 = EffectSpace.radian(degrees: pitch)
        let yaw1 = EffectSpace.radian(degrees: Int(Float(yaw + 36) + 0.25 + Float(spin)))
        let pitch1 = EffectSpace.radian(degrees: pitch + 36)

        let offset: SIMD3<Float> = [0.0, 0.0, particle.scale]
        let rotX0 = EffectSpace.rotationX(radians: pitch0)
        let rotX1 = EffectSpace.rotationX(radians: pitch1)
        let rotY0 = EffectSpace.rotationY(radians: yaw0)
        let rotY1 = EffectSpace.rotationY(radians: yaw1)

        let corner0 = EffectSpace.transformPoint(offset, by: rotY0 * rotX0)
        let corner1 = EffectSpace.transformPoint(offset, by: rotY1 * rotX0)
        let corner2 = EffectSpace.transformPoint(offset, by: rotY0 * rotX1)
        let corner3 = EffectSpace.transformPoint(offset, by: rotY1 * rotX1)
        particle.localVertices = (corner0, corner1, corner2, corner3)

        let column = Float(yaw / 36)
        let row = Float(Int((Float(pitch) + 90.0) / 36.0))
        let uvLeft = column * 0.1
        let uvTop = row * 0.2

        particle.collect(
            into: &collector,
            context: context,
            usesTransformDirectly: false,
            uvTop: uvTop,
            uvBottom: uvTop + 0.2,
            uvLeft: uvLeft,
            uvRight: uvLeft + 0.1,
            depthTest: true
        )
    }
}
