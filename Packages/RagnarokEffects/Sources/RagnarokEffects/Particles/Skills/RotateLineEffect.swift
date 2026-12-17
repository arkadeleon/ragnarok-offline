//
//  RotateLineEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokConstants
import RagnarokRendering
import simd

/// Swirling 4-ring cloud ribbon vortex (`ef_rotate_line_gray`, `ef_rotate_line_blue`).
final class RotateLineEffect: ParticleEffect {
    private struct Segment {
        let particle: Particle
        let height: Float
        let ribbonHeight: Float
        let tilt: Int
        var angle: Float
        var spread: Int
    }

    private var currentScale: Float = 0.0
    private var currentAngle: Int = 0
    private var currentSpread: Int = 0
    private var currentAlpha: Int = 0
    private var started: Bool = false
    private var previous: (SIMD3<Float>, SIMD3<Float>) = (.zero, .zero)
    private var segments: [Segment] = []

    override func open(context: EffectTickContext) {
        currentScale = 0.0
        currentAngle = 0
        currentSpread = 0
        currentAlpha = 0
        started = false
        previous = (.zero, .zero)
        segments.removeAll()

        for ring in 0..<4 {
            let startAngle = Float(ring * 90)
            let tilt = Int.random(in: 0..<21) + 80
            let baseScale = 7.0 - Float(ring)
            let height = 28.0 - Float(ring) * 5.0

            for column in 0..<21 {
                let particle = Particle(position: position)
                particle.effectID = effectID
                particle.groupIndex = 1
                particle.columnIndex = column
                particle.rowIndex = ring
                particle.setTexture("effect\\cloud11.tga")
                particle.alpha = 50
                particle.scale = baseScale
                applyStyle(to: particle)

                segments.append(
                    Segment(
                        particle: particle,
                        height: height,
                        ribbonHeight: 3.0,
                        tilt: tilt,
                        angle: startAngle,
                        spread: 30
                    )
                )
            }
        }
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
        for segment in segments {
            let column = segment.particle.columnIndex
            guard column > 0, segment.particle.alpha > 0 else {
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

    private func applyStyle(to particle: Particle) {
        switch effectID {
        case .ef_rotate_line_gray:
            particle.setColor(50, 50, 50)
            particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
        case .ef_rotate_line_blue:
            particle.setColor(100, 100, 255)
            particle.scale += 3.0
        default:
            break
        }
    }

    private func updateSegment(at index: Int) {
        let particle = segments[index].particle
        let column = particle.columnIndex

        if column == 0 {
            currentAngle = Int(segments[index].angle)
            currentSpread = segments[index].spread
            currentAlpha = Int(particle.alpha)
            currentScale = particle.scale
            started = true
        } else if !started {
            return
        }

        currentAngle += 5
        segments[index].angle = Float(currentAngle % 360)

        currentSpread += 3
        if currentSpread > 180 {
            currentSpread = 180
        }
        segments[index].spread = currentSpread

        if particle.elapsedFrames <= 12 {
            currentAlpha += 1
            particle.alpha = UInt8(min(max(currentAlpha, 0), 255))
        } else {
            currentScale += 0.1
            particle.scale = currentScale
            if particle.elapsedFrames > 50 {
                currentAlpha = max(currentAlpha - 1, 0)
                particle.alpha = UInt8(min(currentAlpha, 255))
            }
        }

        updateVertices(at: index)
    }

    private func updateVertices(at index: Int) {
        let particle = segments[index].particle
        let column = particle.columnIndex
        let spread = segments[index].spread
        let rotation = segments[index].angle

        var vertexAngle = Int(Float(Int(Float(spread) / 21.0) * column) + rotation) % 360
        if spread == 360 && column == 20 {
            vertexAngle = Int(rotation)
        }

        let cosine = EffectSpace.cosine(degrees: vertexAngle)
        let sine = EffectSpace.sine(degrees: vertexAngle)
        let tilt = segments[index].tilt
        let tiltCosine = EffectSpace.cosine(degrees: tilt)
        let tiltSine = EffectSpace.sine(degrees: tilt)

        let offsetX = tiltCosine * cosine
        let offsetZ = tiltCosine * sine
        let inner = SIMD3<Float>(
            cosine * particle.scale,
            -segments[index].height,
            sine * particle.scale
        )
        let outer = SIMD3<Float>(
            inner.x + offsetX,
            segments[index].ribbonHeight - tiltSine + inner.y,
            inner.z + offsetZ
        )

        var vertices = particle.localVertices
        vertices.3 = inner
        vertices.1 = outer
        if column != 0 {
            vertices.0 = previous.1
            vertices.2 = previous.0
        }
        particle.localVertices = vertices

        previous = (inner, outer)
    }
}
