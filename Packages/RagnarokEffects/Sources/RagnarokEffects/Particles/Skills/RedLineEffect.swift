//
//  RedLineEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Dual-layer rising red ribbon columns with staggered expansion and fade-out.
final class RedLineEffect: ParticleEffect {
    private struct LineSegment {
        let particle: Particle
        var angle: Float
        var angleParameter: Int
        var speedParameter: Float
        var phaseParameter: Int
    }

    private var lines: [LineSegment] = []
    private var previousPoints: (SIMD3<Float>, SIMD3<Float>) = (.zero, .zero)

    override func open(context: EffectTickContext) {
        lines.removeAll()
        createLines(layer: 0)
        createLines(layer: 1)
        effectLifetime = 75
    }

    override func close() {
        lines.removeAll()
    }

    override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    override func onProcess(context: EffectTickContext) {
        for index in lines.indices {
            lines[index].particle.position = position
            updateSegment(at: index)
            lines[index].particle.elapsedFrames += 1
        }
    }

    override func collectParticles(into collector: inout EffectPrimitiveBatchCollector, context: EffectRenderContext) {
        for segment in lines where segment.particle.columnIndex > 0 {
            let particle = segment.particle
            if particle.animationParameter == 0.0 {
                particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
                particle.setColor(255, 10, 10)
            } else {
                particle.destinationBlend = EffectBlendFactor.one.rawValue
                particle.setColor(255, 100, 100)
            }

            let column = particle.columnIndex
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

    private func createLines(layer: Int) {
        for row in 0..<4 {
            let life = Int.random(in: 0..<40) + 60
            let scale = Float(Int.random(in: 0..<11)) * 0.015 + 0.15
            let direction = Int.random(in: 0..<360)
            let directionX = EffectSpace.cosine(degrees: direction) * 5.0
            let directionZ = EffectSpace.sine(degrees: direction) * 5.0

            for segment in 0...21 {
                let particle = Particle(position: position)
                particle.setTexture("effect\\ring_red.tga")
                particle.effectID = effectID
                particle.rowIndex = row
                particle.columnIndex = segment
                particle.groupIndex = 3
                particle.alpha = 150
                particle.scale = scale
                particle.offset = [directionX, 0.0, directionZ]
                particle.elapsedFrames = life
                particle.animationParameter = Float(layer)

                lines.append(
                    LineSegment(
                        particle: particle,
                        angle: Float(row * 90),
                        angleParameter: 360,
                        speedParameter: 120.0,
                        phaseParameter: 90
                    )
                )
            }
        }
    }

    private func updateSegment(at index: Int) {
        let particle = lines[index].particle

        var spin = lines[index].angle + 1.0
        if spin >= 360.0 {
            spin -= 360.0
        }
        lines[index].angle = spin

        let age = particle.elapsedFrames
        if age >= 125 {
            particle.alpha = UInt8(max(Int(particle.alpha) - 15, 0))
            lines[index].speedParameter = max(lines[index].speedParameter - 5.0, 0.0)
        }

        let segment = particle.columnIndex
        var width: Float
        if age < 100 {
            width = 0.0
        } else if age <= 115 {
            width = EffectSpace.sine(degrees: (age - 100) * 6) * lines[index].speedParameter
        } else {
            width = lines[index].speedParameter
        }
        width = max(width, 0.0)

        let step = Int(Float(lines[index].angleParameter) / 20.0)
        let angleIndex = Int(Float(step * segment) + lines[index].angle) % 360
        let cosAngle = EffectSpace.cosine(degrees: angleIndex)
        let sinAngle = EffectSpace.sine(degrees: angleIndex)
        let flat = width * EffectSpace.cosine(degrees: lines[index].phaseParameter)
        let rise = width * EffectSpace.sine(degrees: lines[index].phaseParameter)

        var innerX = particle.scale * cosAngle
        let innerY: Float = 0.0
        var innerZ = particle.scale * sinAngle
        if particle.animationParameter == 1.0 {
            innerX *= 1.5
            innerZ *= 1.5
        }

        let inner: SIMD3<Float> = [
            innerX + particle.offset.x,
            innerY + particle.offset.y,
            innerZ + particle.offset.z,
        ]
        let outer: SIMD3<Float> = [
            flat * cosAngle + innerX + particle.offset.x,
            innerY - rise + particle.offset.y,
            flat * sinAngle + innerZ + particle.offset.z,
        ]

        particle.localVertices.3 = inner
        particle.localVertices.1 = outer
        if segment != 0 {
            particle.localVertices.0 = previousPoints.1
            particle.localVertices.2 = previousPoints.0
        }

        previousPoints = (inner, outer)
    }
}
