//
//  HitLineEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Bouncing 3-sided golden spark trails radiating from an impact point.
final class HitLineEffect: ParticleEffect {
    private struct TrailSegment {
        let particle: Particle
        var brightness: Int
        var phaseParameter: Int
        var speedParameter: Float
        var halfTurns: [Int]
        var turns: [Float]
    }

    private var segments: [TrailSegment] = []

    override func open(context: EffectTickContext) {
        segments.removeAll()
        effectLifetime = 200
        for _ in 0..<4 {
            createLines()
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
            guard segment.brightness > 0, segment.particle.elapsedFrames > 0 else {
                continue
            }
            collectSegment(segment, into: &collector, context: context)
        }
    }

    private func createLines() {
        for line in 0..<4 {
            let delay = -Int.random(in: 0..<26)
            let brightness = Int.random(in: 0..<51) + 125
            let angle = Int.random(in: 0..<360)

            for segment in 0..<20 {
                let particle = Particle(position: position)
                particle.setTexture("effect\\white02.bmp")
                particle.effectID = effectID
                particle.rowIndex = line
                particle.columnIndex = segment
                particle.groupIndex = 4
                particle.elapsedFrames = delay
                particle.scale = 0.1

                segments.append(
                    TrailSegment(
                        particle: particle,
                        brightness: brightness,
                        phaseParameter: angle,
                        speedParameter: 14.0,
                        halfTurns: Array(repeating: 0, count: 21),
                        turns: Array(repeating: 0.0, count: 21)
                    )
                )
            }
        }
    }

    private func updateSegment(at index: Int) {
        let particle = segments[index].particle
        guard particle.elapsedFrames > 0 else {
            return
        }

        if particle.elapsedFrames > 35 {
            segments[index].brightness = max(segments[index].brightness - 5, 0)
        }

        var turn = segments[index].turns[0] + 8.0
        if turn > 180.0 {
            segments[index].halfTurns[0] += 1
            turn -= 180.0
        }
        segments[index].turns[0] = turn

        for step in 0..<20 {
            segments[index].turns[20 - step] = segments[index].turns[19 - step]
            segments[index].halfTurns[20 - step] = segments[index].halfTurns[19 - step]
        }
    }

    private func collectSegment(
        _ segment: TrailSegment,
        into collector: inout EffectPrimitiveBatchCollector,
        context: EffectRenderContext
    ) {
        let particle = segment.particle
        let column = particle.columnIndex
        let phase = segment.phaseParameter

        let point0 = trailPoint(for: segment, historyIndex: column, phase: phase)
        let point1 = trailPoint(for: segment, historyIndex: column + 1, phase: phase)

        let dx = point0.x - point1.x
        let dz = point0.z - point1.z
        let heading = (lineDirection(dx: dx, dz: dz) + 90) % 360

        var previousPoints: (SIMD3<Float>, SIMD3<Float>) = (.zero, .zero)
        var corner = 0

        for degree in stride(from: 0, through: 360, by: 120) {
            let side = particle.scale * EffectSpace.cosine(degrees: degree)
            let up = particle.scale * EffectSpace.sine(degrees: degree)
            let offset: SIMD3<Float> = [
                side * EffectSpace.cosine(degrees: heading),
                up,
                side * EffectSpace.sine(degrees: heading),
            ]
            let edge0 = offset + point0
            let edge1 = offset + point1

            particle.localVertices.1 = edge1
            particle.localVertices.3 = edge0

            if corner > 0 {
                particle.localVertices.0 = previousPoints.1
                particle.localVertices.2 = previousPoints.0
                let alpha = segment.brightness - column * 5
                if alpha > 0 {
                    particle.alpha = UInt8(clamping: alpha)
                    particle.setColor(255, 200, UInt8(clamping: column * 7 + 10))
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
                }
            }

            previousPoints = (edge0, edge1)
            corner += 1
        }
    }

    private func trailPoint(for segment: TrailSegment, historyIndex: Int, phase: Int) -> SIMD3<Float> {
        let count = segment.halfTurns[historyIndex]
        var distance: Float = 0.0
        var factor: Float = 1.0
        for _ in 0..<count {
            distance += segment.speedParameter * 2.0 * factor
            factor *= 0.7
        }

        let turn = segment.turns[historyIndex]
        if turn > 0.0 {
            distance += segment.speedParameter * factor * (turn / 90.0)
        }

        var scale: Float = 1.0
        for _ in 0..<count {
            scale *= 0.7
        }

        let y = -segment.speedParameter * EffectSpace.sine(degrees: Int(turn)) * 1.5 * scale
        let x = EffectSpace.cosine(degrees: phase) * distance
        let z = EffectSpace.sine(degrees: phase) * distance
        return [x, y, z]
    }

    private func lineDirection(dx: Float, dz: Float) -> Int {
        let length = sqrtf(dx * dx + dz * dz)
        guard length > 0.0 else {
            return 180
        }
        let cosine = dx / length
        let sine = dz / length
        for index in 0..<180 {
            if cosine >= EffectSpace.cosine(degrees: index) {
                return sine >= 0.0 ? index : 360 - index
            }
        }
        return 180
    }
}
