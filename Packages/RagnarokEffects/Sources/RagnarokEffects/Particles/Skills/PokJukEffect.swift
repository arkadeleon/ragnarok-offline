//
//  PokJukEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Rising and bursting multi-color firework sparks with two-layer trailing quads.
final class PokJukEffect: ParticleEffect {
    private struct Spark {
        let particle: Particle
        var spinAngle: Int
        var heading: Int
        var phase: Int
        var speedParameter: Float
        var state: Int
        var beat: Int
        var delay: Int
        var trail: (SIMD3<Float>, SIMD3<Float>, SIMD3<Float>, SIMD3<Float>)
    }

    private var sparks: [Spark] = []

    override func open(context: EffectTickContext) {
        sparks.removeAll()
        spawnParticles()
    }

    override func close() {
        sparks.removeAll()
    }

    override func evaluateIsAlive() -> Bool {
        actorExists
    }

    override func onProcess(context: EffectTickContext) {
        for index in sparks.indices {
            sparks[index].particle.position = position
            updateSpark(at: index)
            sparks[index].particle.elapsedFrames += 1
        }
    }

    override func collectParticles(into collector: inout EffectPrimitiveBatchCollector, context: EffectRenderContext) {
        let yaw = 360 - Int(context.world.cameraYawDegrees)
        let pitch = (450 - Int(context.world.cameraPitchDegrees)) % 360
        let cosPitch = EffectSpace.cosine(degrees: pitch)
        let sinPitch = EffectSpace.sine(degrees: pitch)
        let cosYaw = EffectSpace.cosine(degrees: yaw)
        let sinYaw = EffectSpace.sine(degrees: yaw)

        for spark in sparks where spark.particle.alpha > 0 {
            let particle = spark.particle
            let originalAlpha = particle.alpha
            var shrink: Float = 0.0

            switch spark.beat {
            case 0:
                particle.setTexture("effect\\pok1.tga")
            case 1:
                particle.setTexture("effect\\pok3.tga")
            case 2:
                particle.setTexture("effect\\pok2.tga")
            default:
                break
            }

            particle.sourceBlend = EffectBlendFactor.sourceAlpha.rawValue
            particle.destinationBlend = EffectBlendFactor.one.rawValue

            for layer in 0..<2 {
                let radius = spark.speedParameter - shrink
                let base = layer == 0 ? spark.trail.0 : spark.trail.1

                let c0 = rotatedCorner(
                    angle: (spark.spinAngle) % 360,
                    radius: radius,
                    cosPitch: cosPitch,
                    sinPitch: sinPitch,
                    cosYaw: cosYaw,
                    sinYaw: sinYaw
                ) + base
                let c1 = rotatedCorner(
                    angle: (spark.spinAngle + 90) % 360,
                    radius: radius,
                    cosPitch: cosPitch,
                    sinPitch: sinPitch,
                    cosYaw: cosYaw,
                    sinYaw: sinYaw
                ) + base
                let c2 = rotatedCorner(
                    angle: (spark.spinAngle + 180) % 360,
                    radius: radius,
                    cosPitch: cosPitch,
                    sinPitch: sinPitch,
                    cosYaw: cosYaw,
                    sinYaw: sinYaw
                ) + base
                let c3 = rotatedCorner(
                    angle: (spark.spinAngle + 270) % 360,
                    radius: radius,
                    cosPitch: cosPitch,
                    sinPitch: sinPitch,
                    cosYaw: cosYaw,
                    sinYaw: sinYaw
                ) + base

                particle.localVertices = (c3, c0, c2, c1)

                var shown = Int(originalAlpha) / (layer + 1)
                if spark.beat != 0 {
                    shown /= 2
                }
                particle.alpha = UInt8(clamping: shown)
                particle.collect(
                    into: &collector,
                    context: context,
                    usesTransformDirectly: false,
                    uvTop: 0.0,
                    uvBottom: 1.0,
                    uvLeft: 0.0,
                    uvRight: 1.0,
                    depthTest: true
                )
                particle.alpha = originalAlpha
                shrink += layer == 0 ? 0.5 : 0.25
            }
        }
    }

    private func spawnParticles() {
        sparks.reserveCapacity(640)
        let initialPoint: SIMD3<Float> = [-15.0, 0.0, 0.0]

        for row in 0..<4 {
            for column in 0..<160 {
                let particle = Particle(position: position)
                particle.effectID = effectID
                particle.columnIndex = column
                particle.rowIndex = row
                particle.groupIndex = 1
                particle.elapsedFrames = -300 - Int.random(in: 0..<50)
                particle.alpha = 0
                particle.scale = Float(Int.random(in: 0..<100)) * 0.004 + 0.4
                applyRandomColor(to: particle)

                sparks.append(
                    Spark(
                        particle: particle,
                        spinAngle: Int.random(in: 0..<360),
                        heading: Int.random(in: 0..<360),
                        phase: Int.random(in: 0..<360),
                        speedParameter: 2.0,
                        state: 0,
                        beat: 0,
                        delay: Int.random(in: 0..<4) * 20,
                        trail: (initialPoint, initialPoint, initialPoint, initialPoint)
                    )
                )
            }
        }
    }

    private func applyRandomColor(to particle: Particle) {
        switch Int.random(in: 0..<5) {
        case 0:
            particle.setColor(70, 70, 255)
        case 1:
            particle.setColor(255, 70, 70)
        case 2:
            particle.setColor(70, 255, 70)
        case 3:
            particle.setColor(255, 255, 90)
        default:
            particle.setColor(255, 70, 255)
        }
    }

    private func updateSpark(at index: Int) {
        let particle = sparks[index].particle
        let age = particle.elapsedFrames
        guard age > 0 else {
            return
        }

        if age % 3 == 0 {
            sparks[index].trail.3 = sparks[index].trail.2
            sparks[index].trail.2 = sparks[index].trail.1
            sparks[index].trail.1 = sparks[index].trail.0
        }

        let delay = sparks[index].delay
        if delay + 160 <= age && age <= delay + 180 {
            let phaseBeat = age % 20
            if phaseBeat == 15 || phaseBeat == 19 {
                sparks[index].beat = 1
            } else if phaseBeat == 17 {
                sparks[index].beat = 2
            } else {
                sparks[index].beat = 0
            }
        } else {
            sparks[index].beat = 0
        }

        sparks[index].spinAngle = (sparks[index].spinAngle + 5) % 360

        if sparks[index].state == 0 {
            sparks[index].trail.0.y -= 0.25
            if age > 154 {
                sparks[index].state = 1
                particle.alpha = 250
            }
        } else if sparks[index].state == 1 {
            let heading = sparks[index].heading
            let speed = particle.scale
            let phase = sparks[index].phase
            let flat = speed * EffectSpace.cosine(degrees: heading)
            let deltaX = flat * EffectSpace.cosine(degrees: phase)
            let deltaY = speed * EffectSpace.sine(degrees: heading) + 0.02
            let deltaZ = flat * EffectSpace.sine(degrees: phase)
            sparks[index].trail.0 += [deltaX, deltaY, deltaZ]
            particle.scale = speed * 0.98

            let alpha = Int(particle.alpha)
            let step = Int.random(in: 0..<2) == 0 ? 2 : 1
            particle.alpha = UInt8(max(alpha - step, 0))
        }

        if age > 2000 {
            particle.elapsedFrames = 0
            sparks[index].phase = Int.random(in: 0..<360)
            particle.scale = Float(Int.random(in: 0..<100)) * 0.004 + 0.4
            sparks[index].trail.0 = [-15.0, 0.0, 0.0]
            sparks[index].state = 0
        }
    }

    private func rotatedCorner(
        angle: Int,
        radius: Float,
        cosPitch: Float,
        sinPitch: Float,
        cosYaw: Float,
        sinYaw: Float
    ) -> SIMD3<Float> {
        let x0 = radius * EffectSpace.cosine(degrees: angle)
        let z0 = radius * EffectSpace.sine(degrees: angle)

        let y1 = z0 * sinPitch
        let z1 = z0 * cosPitch

        let x2 = x0 * cosYaw - z1 * sinYaw
        let z2 = z1 * cosYaw + x0 * sinYaw
        return [x2, y1, z2]
    }
}
