//
//  SphereWindEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Spherical multi-band swirling wind ribbons around an actor.
final class SphereWindEffect: ParticleEffect {
    private struct Segment {
        let particle: Particle
        let tilt: Int
        let radius: Float
        let spread: Int
        let spin: Float
        let yOffset: Float
        var angle: Float
    }

    private var lastEdges: (SIMD3<Float>, SIMD3<Float>) = (.zero, .zero)
    private var segments: [Segment] = []

    override func open(context: EffectTickContext) {
        segments.removeAll()
        lastEdges = (.zero, .zero)

        for start in stride(from: 0, to: 45, by: 9) {
            createRings(start: start)
        }
    }

    override func close() {
        segments.removeAll()
    }

    override func evaluateIsAlive() -> Bool {
        actorExists
    }

    override func onProcess(context: EffectTickContext) {
        let counterYaw = EffectSpace.rotationY(
            radians: context.world.cameraYawDegrees / -180.0 * EffectSpace.clientPi
        )

        for index in segments.indices {
            let particle = segments[index].particle
            particle.position = position

            var value = segments[index].angle + segments[index].spin
            if value >= 360.0 {
                value -= 360.0
            }
            segments[index].angle = value

            particle.transform = counterYaw
            updateVertices(at: index)
            particle.elapsedFrames += 1
        }
    }

    override func collectParticles(into collector: inout EffectPrimitiveBatchCollector, context: EffectRenderContext) {
        for segment in segments {
            let column = segment.particle.columnIndex
            guard column > 0 else {
                continue
            }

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

    private func createRings(start: Int) {
        let rawID = effectID.rawValue
        for ring in 0..<4 {
            let tilt = ring * 45 + start
            let radius = Float(Int.random(in: 0..<11)) * 0.2 + 4.0
            let rotation = Float(Int.random(in: 0..<360))
            let spread = Int.random(in: 0..<91) + 180
            let spin = Float(Int.random(in: 0..<4) + 3)

            for column in 0..<21 {
                let particle = Particle(position: position)
                particle.effectID = effectID
                particle.columnIndex = column
                particle.rowIndex = ring
                particle.groupIndex = 1
                particle.scale = 14.0
                particle.alpha = 100

                if rawID == 346 {
                    particle.setTexture("effect\\blue_ivy.bmp")
                    particle.setColor(100, 100, 255)
                } else if rawID == 394 {
                    particle.setTexture("effect\\fire_ivy.bmp")
                    particle.setColor(255, 100, 100)
                }

                segments.append(
                    Segment(
                        particle: particle,
                        tilt: tilt,
                        radius: radius,
                        spread: spread,
                        spin: spin,
                        yOffset: -14.0,
                        angle: rotation
                    )
                )
            }
        }
    }

    private func updateVertices(at index: Int) {
        let particle = segments[index].particle
        let column = particle.columnIndex
        let spread = segments[index].spread
        let rotation = segments[index].angle

        let vertexAngle = Int(Float(Int(Float(spread) / 20.0) * column) + rotation) % 360
        let tilt = segments[index].tilt
        let scale = particle.scale

        let cosTilt = EffectSpace.cosine(degrees: tilt)
        let sinTilt = EffectSpace.sine(degrees: tilt)
        let cosAngle = EffectSpace.cosine(degrees: vertexAngle)
        let sinAngle = EffectSpace.sine(degrees: vertexAngle)

        let center = SIMD3<Float>(
            cosTilt * scale * cosAngle,
            sinTilt * scale * cosAngle,
            scale * sinAngle
        )
        let radius = segments[index].radius
        let halfWidth = SIMD3<Float>(
            -sinTilt * radius,
            cosTilt * radius,
            0.0
        )
        let offset = SIMD3<Float>(0.0, segments[index].yOffset, 0.0)
        let edgeBottom = center + halfWidth + offset
        let edgeTop = center - halfWidth + offset

        var vertices = particle.localVertices
        vertices.1 = edgeTop
        vertices.3 = edgeBottom
        if column != 0 {
            vertices.0 = lastEdges.1
            vertices.2 = lastEdges.0
        }
        particle.localVertices = vertices

        lastEdges = (edgeBottom, edgeTop)
    }
}
