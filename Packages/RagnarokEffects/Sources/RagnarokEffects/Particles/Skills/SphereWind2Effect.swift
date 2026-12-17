//
//  SphereWind2Effect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Expanding pink spherical wind ribbon burst with fade-in and fade-out.
final class SphereWind2Effect: ParticleEffect {
    private struct Segment {
        let particle: Particle
        let radius: Float
        let spread: Int
        let spin: Float
        let yOffset: Float
        var tilt: Int
        var angle: Float
    }

    private var lastPoints: (SIMD3<Float>, SIMD3<Float>) = (.zero, .zero)
    private var segments: [Segment] = []

    override func open(context: EffectTickContext) {
        effectLifetime = 200
        segments.removeAll()
        lastPoints = (.zero, .zero)
        events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\EF_Blessing.wav"))

        for baseAngle in stride(from: 0, to: 45, by: 9) {
            createRings(baseAngle: baseAngle)
        }
    }

    override func close() {
        segments.removeAll()
    }

    override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    override func onProcess(context: EffectTickContext) {
        guard !segments.isEmpty else {
            return
        }

        for index in segments.indices {
            let particle = segments[index].particle
            particle.position = position

            if particle.elapsedFrames > 0 {
                var alpha = Int(particle.alpha)
                if particle.elapsedFrames <= 25 {
                    alpha += 2
                } else if particle.elapsedFrames > 70 {
                    alpha -= 2
                }
                alpha = min(max(alpha, 0), 255)
                particle.alpha = UInt8(alpha)

                let scale = particle.scale * 1.01
                particle.scale = scale

                let oldTilt = segments[index].tilt
                segments[index].tilt = oldTilt + (oldTilt + 1 < 360 ? 1 : -359)

                var rotation = segments[index].angle + segments[index].spin
                if rotation >= 360.0 {
                    rotation -= 360.0
                }
                segments[index].angle = rotation

                let column = particle.columnIndex
                let step = Int(Float(segments[index].spread) / 20.0)
                let pitch = Int(Float(step * column) + segments[index].angle) % 360
                let tilt = segments[index].tilt
                let radius = segments[index].radius

                let cosTilt = EffectSpace.cosine(degrees: tilt)
                let sinTilt = EffectSpace.sine(degrees: tilt)
                let cosPitch = EffectSpace.cosine(degrees: pitch)
                let sinPitch = EffectSpace.sine(degrees: pitch)

                let center = SIMD3<Float>(
                    scale * cosTilt * cosPitch,
                    scale * sinTilt * cosPitch,
                    scale * sinPitch
                )
                let halfWidth = SIMD3<Float>(
                    -(sinTilt * radius),
                    radius * cosTilt,
                    0.0
                )
                let offset = SIMD3<Float>(0.0, segments[index].yOffset, 0.0)
                let edgeTop = center - halfWidth + offset
                let edgeBottom = center + halfWidth + offset

                var vertices = particle.localVertices
                vertices.1 = edgeTop
                vertices.3 = edgeBottom
                if column != 0 {
                    vertices.0 = lastPoints.1
                    vertices.2 = lastPoints.0
                }
                particle.localVertices = vertices

                lastPoints = (edgeBottom, edgeTop)
            }

            particle.elapsedFrames += 1
        }
    }

    override func collectParticles(into collector: inout EffectPrimitiveBatchCollector, context: EffectRenderContext) {
        for segment in segments {
            let particle = segment.particle
            let column = particle.columnIndex
            guard particle.elapsedFrames > 0, column > 0, particle.alpha > 0 else {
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

    private func createRings(baseAngle: Int) {
        for ring in 0..<4 {
            let tilt = ring * 45 + baseAngle
            let delay = -Int.random(in: 0..<20)
            let radius = Float(Int.random(in: 0..<11)) * 0.2 + 2.0
            let rotation = Float(Int.random(in: 0..<360))
            let spread = Int.random(in: 0..<91) + 180
            let spin = Float(Int.random(in: 0..<4) + 3)

            for column in 0..<21 {
                let particle = Particle(position: position)
                particle.effectID = effectID
                particle.columnIndex = column
                particle.rowIndex = ring
                particle.groupIndex = 1
                particle.elapsedFrames = delay
                particle.scale = 5.0
                particle.alpha = 0
                particle.setTexture("effect\\fire_ivy.bmp")
                particle.setColor(255, 89, 182)

                segments.append(
                    Segment(
                        particle: particle,
                        radius: radius,
                        spread: spread,
                        spin: spin,
                        yOffset: -10.0,
                        tilt: tilt,
                        angle: rotation
                    )
                )
            }
        }
    }
}
