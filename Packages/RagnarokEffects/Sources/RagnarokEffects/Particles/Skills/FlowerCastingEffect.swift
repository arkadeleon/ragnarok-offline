//
//  FlowerCastingEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Dual-tier blooming blue petal ribbon casting aura.
final class FlowerCastingEffect: ParticleEffect {
    private struct RingSegment {
        let particle: Particle
        var angle: Float
        var angleParameter: Int
        var speedParameter: Float
        var baseSpeedParameter: Float
        var phaseParameter: Int
    }

    private var segments: [RingSegment] = []
    private var lastPoints: (SIMD3<Float>, SIMD3<Float>) = (.zero, .zero)

    override func open(context: EffectTickContext) {
        segments.removeAll()
        effectLifetime = 400
        events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\T_안락한마법.wav"))

        addRing(kind: 0)
        addRing(kind: 1)
    }

    override func close() {
        segments.removeAll()
    }

    override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    override func onProcess(context: EffectTickContext) {
        for index in segments.indices {
            segments[index].particle.position = position
            updateSegment(at: index)
            segments[index].particle.elapsedFrames += 1
        }
    }

    override func collectParticles(into collector: inout EffectPrimitiveBatchCollector, context: EffectRenderContext) {
        for segment in segments where segment.particle.columnIndex > 0 {
            let column = segment.particle.columnIndex
            segment.particle.collect(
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

    private func addRing(kind: Int) {
        for ring in 0..<4 {
            let scale: Float
            let phaseParameter: Int
            let speedParameter: Float
            let baseAngle: Float

            if kind == 0 {
                switch ring {
                case 0:
                    scale = 4.5
                    phaseParameter = 85
                    speedParameter = 27.0
                    baseAngle = 0.0
                case 1:
                    scale = 5.0
                    phaseParameter = 80
                    speedParameter = 28.0
                    baseAngle = 90.0
                case 2:
                    scale = 5.5
                    phaseParameter = 70
                    speedParameter = 29.0
                    baseAngle = 180.0
                default:
                    scale = 5.0
                    phaseParameter = 75
                    speedParameter = 30.0
                    baseAngle = 270.0
                }
            } else {
                switch ring {
                case 0:
                    scale = 5.5
                    phaseParameter = 50
                    speedParameter = 30.0
                    baseAngle = 90.0
                case 1:
                    scale = 6.0
                    phaseParameter = 55
                    speedParameter = 29.0
                    baseAngle = 180.0
                case 2:
                    scale = 6.5
                    phaseParameter = 65
                    speedParameter = 28.0
                    baseAngle = 270.0
                default:
                    scale = 6.0
                    phaseParameter = 60
                    speedParameter = 27.0
                    baseAngle = 0.0
                }
            }

            for segment in 0..<21 {
                let particle = Particle(position: position)
                particle.effectID = effectID
                particle.columnIndex = segment
                particle.rowIndex = ring
                particle.groupIndex = 1
                particle.setTexture("effect\\ring_blue.tga")
                particle.alpha = 0
                particle.scale = scale
                particle.setColor(100, 100, 255)
                particle.animationParameter = 0.0

                segments.append(
                    RingSegment(
                        particle: particle,
                        angle: baseAngle,
                        angleParameter: 315,
                        speedParameter: speedParameter,
                        baseSpeedParameter: speedParameter,
                        phaseParameter: phaseParameter
                    )
                )
            }
        }
    }

    private func updateSegment(at index: Int) {
        let particle = segments[index].particle
        let age = particle.elapsedFrames
        guard age > 0 else {
            return
        }

        let phase = age % 90
        let speedParameter = EffectSpace.sine(degrees: phase * 4) * 2.5 + segments[index].baseSpeedParameter
        segments[index].speedParameter = speedParameter

        if age > 110 {
            particle.alpha = UInt8(max(Int(particle.alpha) - 1, 0))
        } else if age < 20 {
            particle.alpha = UInt8(min(Int(particle.alpha) + 5, 180))
        }

        let segment = particle.columnIndex
        var radius = EffectSpace.sine(degrees: segment * 9) * speedParameter
        if age <= 90 {
            radius *= EffectSpace.sine(degrees: age)
        }
        radius = max(radius, 0.0)

        let step = Int(Float(segments[index].angleParameter) / 20.0)
        let angleIndex = Int(Float(step * segment) + segments[index].angle) % 360
        let tilt = segments[index].phaseParameter
        let cosine = EffectSpace.cosine(degrees: angleIndex)
        let sine = EffectSpace.sine(degrees: angleIndex)
        let spread = radius * EffectSpace.cosine(degrees: tilt)
        let height = radius * EffectSpace.sine(degrees: tilt)

        let inner: SIMD3<Float> = [
            particle.scale * cosine,
            0.0,
            particle.scale * sine,
        ]
        let outer: SIMD3<Float> = [
            inner.x + spread * cosine,
            -height,
            inner.z + spread * sine,
        ]

        particle.localVertices.3 = inner
        particle.localVertices.1 = outer
        if segment != 0 {
            particle.localVertices.0 = lastPoints.1
            particle.localVertices.2 = lastPoints.0
        }

        lastPoints = (inner, outer)
    }
}
