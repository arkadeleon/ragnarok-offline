//
//  RotateBgEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Rotating storm-ring backdrop combined with four layered cloud ribbons.
final class RotateBgEffect: ParticleEffect {
    private struct RingElement {
        let particle: Particle
        let initialRadius: Float
        let initialHeight: Float
        let heightStep: Float
        var phase: Int
    }

    private struct SegmentElement {
        let particle: Particle
        let height: Float
        let tilt: Int
        var angle: Float
        var angleSpan: Int
    }

    private var ringHeight: Float = 0.0
    private var ringRadius: Float = 0.0
    private var ringAngle: Int = 0

    private var segmentScale: Float = 0.0
    private var segmentAngle: Int = 0
    private var segmentSpan: Int = 0
    private var segmentAlpha: Int = 0
    private var segmentReady: Bool = false
    private var previousPoints: (SIMD3<Float>, SIMD3<Float>) = (.zero, .zero)

    private var rings: [RingElement] = []
    private var segments: [SegmentElement] = []

    override func open(context: EffectTickContext) {
        rings.removeAll()
        segments.removeAll()
        ringHeight = 0.0
        ringRadius = 0.0
        ringAngle = 0
        segmentScale = 0.0
        segmentAngle = 0
        segmentSpan = 0
        segmentAlpha = 0
        segmentReady = false
        previousPoints = (.zero, .zero)

        createRings()
        createSegments()
    }

    override func close() {
        rings.removeAll()
        segments.removeAll()
    }

    override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    override func onProcess(context: EffectTickContext) {
        for index in rings.indices {
            rings[index].particle.position = position
            updateRing(at: index)
            rings[index].particle.elapsedFrames += 1
        }

        for index in segments.indices {
            segments[index].particle.position = position
            updateSegment(at: index)
            segments[index].particle.elapsedFrames += 1
        }
    }

    override func collectParticles(into collector: inout EffectPrimitiveBatchCollector, context: EffectRenderContext) {
        for ring in rings where ring.particle.alpha > 0 {
            ring.particle.collect(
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

    private func createRings() {
        for ringIndex in 0..<2 {
            let start = Int.random(in: 0..<360)
            for columnIndex in 0..<10 {
                let particle = Particle(position: position)
                particle.effectID = effectID
                particle.groupIndex = 1
                particle.columnIndex = columnIndex
                particle.rowIndex = ringIndex
                particle.setTexture("effect\\storm2.tga")
                particle.alpha = 0
                particle.scale = 2.0
                particle.setColor(50, 50, 255)

                rings.append(
                    RingElement(
                        particle: particle,
                        initialRadius: 40.0,
                        initialHeight: 30.0,
                        heightStep: 5.0,
                        phase: start
                    )
                )
            }
        }
    }

    private func createSegments() {
        for layer in 0..<4 {
            let startAngle = Float(layer * 90)
            let tilt = Int.random(in: 0..<21) + 80
            let height = 28.0 - Float(layer) * 5.0
            let scale = 7.0 - Float(layer)

            for columnIndex in 0..<21 {
                let particle = Particle(position: position)
                particle.effectID = effectID
                particle.groupIndex = 2
                particle.columnIndex = columnIndex
                particle.rowIndex = layer
                particle.setTexture("effect\\cloud11.tga")
                particle.alpha = 0
                particle.scale = scale

                segments.append(
                    SegmentElement(
                        particle: particle,
                        height: height,
                        tilt: tilt,
                        angle: startAngle,
                        angleSpan: 30
                    )
                )
            }
        }
    }

    private func updateRing(at index: Int) {
        let particle = rings[index].particle
        var alpha = Int(particle.alpha)
        if frame > 60 {
            alpha -= 1
        } else if frame <= 40 {
            alpha += 1
        }
        alpha = min(max(alpha, 0), 255)
        particle.alpha = UInt8(alpha)

        guard alpha > 0 else {
            return
        }

        let column = particle.columnIndex
        if column == 0 {
            ringHeight = -rings[index].initialHeight
            ringRadius = rings[index].initialRadius
            let step = Int.random(in: 0..<3)
            ringAngle = (rings[index].phase + 3 + step) % 360
            rings[index].phase = ringAngle
        } else {
            ringHeight += rings[index].heightStep
            ringRadius -= (2.2 - Float(column) * 0.2) * particle.scale
        }

        let rotationAngle = (column * 45 + ringAngle) % 360
        let rotation = EffectSpace.rotationX(radians: 1.570796)
            * EffectSpace.rotationZ(radians: Float(rotationAngle) / 180.0 * EffectSpace.clientPi)
        let scale = EffectSpace.makeScaleMatrix(ringRadius * 0.5, ringRadius * 0.5, 1.0)
        let translation = EffectSpace.makeTranslationMatrix([0.0, ringHeight, 0.0])
        particle.transform = translation * rotation * scale
    }

    private func updateSegment(at index: Int) {
        let particle = segments[index].particle
        let column = particle.columnIndex

        if column == 0 {
            segmentAngle = Int(segments[index].angle)
            segmentSpan = segments[index].angleSpan
            segmentAlpha = Int(particle.alpha)
            segmentScale = particle.scale
            segmentReady = true
        } else if !segmentReady {
            return
        }

        segmentAngle += 5
        segments[index].angle = Float(segmentAngle % 360)

        segmentSpan += 3
        if segmentSpan > 180 {
            segmentSpan = 180
        }
        segments[index].angleSpan = segmentSpan

        if particle.elapsedFrames <= 12 {
            segmentAlpha += 1
            particle.alpha = UInt8(min(max(segmentAlpha, 0), 255))
        } else {
            segmentScale += 0.1
            particle.scale = segmentScale
            if particle.elapsedFrames > 50 {
                segmentAlpha = max(segmentAlpha - 1, 0)
                particle.alpha = UInt8(min(segmentAlpha, 255))
            }
        }

        updateSegmentVertices(at: index)
    }

    private func updateSegmentVertices(at index: Int) {
        let particle = segments[index].particle
        let column = particle.columnIndex
        let span = segments[index].angleSpan
        let rotation = segments[index].angle

        var vertexAngle = Int(Float(Int(Float(span) / 21.0) * column) + rotation) % 360
        if span == 360 && column == 20 {
            vertexAngle = Int(rotation)
        }

        let cosine = EffectSpace.cosine(degrees: vertexAngle)
        let sine = EffectSpace.sine(degrees: vertexAngle)
        let tilt = segments[index].tilt
        let phaseCosine = EffectSpace.cosine(degrees: tilt)
        let phaseSine = EffectSpace.sine(degrees: tilt)
        let tiltX = phaseCosine * cosine
        let tiltZ = phaseCosine * sine

        let scale = particle.scale
        let edge0 = SIMD3<Float>(scale * cosine, -segments[index].height, scale * sine)
        let edge1 = SIMD3<Float>(edge0.x + tiltX, edge0.y - phaseSine, edge0.z + tiltZ)

        var vertices = particle.localVertices
        vertices.3 = edge0
        vertices.1 = edge1
        if column != 0 {
            vertices.0 = previousPoints.1
            vertices.2 = previousPoints.0
        }
        particle.localVertices = vertices

        previousPoints = (edge0, edge1)
    }
}
