//
//  MappillarEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Rotating four-layer translucent blue light pillar emerging from the ground.
final class MappillarEffect: ParticleEffect {
    private struct PillarSegment {
        let particle: Particle
        let baseAngle: Float
        var speedParameter: Float
    }

    private var segments: [PillarSegment] = []

    override func open(context: EffectTickContext) {
        segments.removeAll()
        segments.reserveCapacity(88)

        var lastPoint0: SIMD3<Float> = .zero
        var lastPoint1: SIMD3<Float> = .zero

        for ring in 0..<4 {
            let baseAngle = Float(ring * 90)
            let radius = Float(ring) * 0.5 + 11.0
            let initialSpeed: Float = 120.0
            let spread = initialSpeed * EffectSpace.cosine(degrees: 89)
            let height = initialSpeed * EffectSpace.sine(degrees: 89)

            for segment in 0...21 {
                let particle = Particle(position: position)
                particle.setTexture("effect\\ring_blue.tga")
                particle.effectID = effectID
                particle.columnIndex = segment
                particle.rowIndex = ring
                particle.groupIndex = 1
                particle.alpha = 70
                particle.setColor(100, 100, 255)
                particle.scale = radius
                particle.elapsedFrames = ring * 30

                let angle: Int
                if segment == 20 {
                    angle = Int(baseAngle)
                } else {
                    angle = (18 * segment + Int(baseAngle)) % 360
                }

                let cosine = EffectSpace.cosine(degrees: angle)
                let sine = EffectSpace.sine(degrees: angle)
                let point0: SIMD3<Float> = [radius * cosine, 0.0, radius * sine]
                let point1: SIMD3<Float> = [
                    point0.x + spread * cosine,
                    -height,
                    point0.z + spread * sine,
                ]

                if segment >= 1 && segment <= 20 {
                    particle.localVertices = (lastPoint1, point1, lastPoint0, point0)
                } else {
                    particle.localVertices = (.zero, .zero, .zero, .zero)
                }

                lastPoint0 = point0
                lastPoint1 = point1

                segments.append(
                    PillarSegment(
                        particle: particle,
                        baseAngle: baseAngle,
                        speedParameter: initialSpeed
                    )
                )
            }
        }
    }

    override func close() {
        segments.removeAll()
    }

    override func evaluateIsAlive() -> Bool {
        actorExists
    }

    override func onProcess(context: EffectTickContext) {
        for index in segments.indices {
            segments[index].particle.position = position
            updateTransform(at: index)
            segments[index].particle.elapsedFrames += 1
        }
    }

    override func collectParticles(into collector: inout EffectPrimitiveBatchCollector, context: EffectRenderContext) {
        for segment in segments {
            let particle = segment.particle
            let column = particle.columnIndex
            guard column >= 1 && column <= 20 else {
                continue
            }

            particle.collect(
                into: &collector,
                context: context,
                usesTransformDirectly: false,
                uvTop: 0.0,
                uvBottom: 1.0,
                uvLeft: Float(column - 1) / 21.0,
                uvRight: Float(column) / 21.0,
                depthTest: true
            )
        }
    }

    private func updateTransform(at index: Int) {
        let particle = segments[index].particle
        if particle.rowIndex == 3 && particle.columnIndex == 21 && particle.elapsedFrames > 999 {
            return
        }

        let currentFrame = particle.elapsedFrames
        let angle = Int(segments[index].baseAngle - Float(currentFrame))

        if currentFrame >= 800 {
            segments[index].speedParameter = max(0.0, segments[index].speedParameter - 1.0)
        }

        let speed = segments[index].speedParameter
        var heightFactor: Float
        if currentFrame < 200 {
            heightFactor = 0.0
        } else if currentFrame <= 290 {
            heightFactor = EffectSpace.sine(degrees: currentFrame - 200) * speed
        } else {
            heightFactor = speed
        }
        if heightFactor < 0.0 {
            heightFactor = 0.0
        }

        particle.animationParameter = heightFactor
        let rotation = EffectSpace.rotationY(radians: Float(angle) / 180.0 * EffectSpace.clientPi)
        let scale = EffectSpace.makeScaleMatrix(1.0, heightFactor / 100.0 * 1.1, 1.0)
        particle.transform = scale * rotation
    }
}
