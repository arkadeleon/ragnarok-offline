//
//  ElectricEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Expanding jagged 3-sided lightning bolt arcs radiating around a point.
final class ElectricEffect: ParticleEffect {
    private struct BoltParticle {
        let particle: Particle
        let phase: Int
        let spin: Float
        let tubeRadius: Float
    }

    private let arcBends: [Float] = {
        var bends = [Float](repeating: 0.0, count: 21)
        bends[20] = 9.0
        for index in stride(from: 20, through: 1, by: -1) {
            bends[index - 1] = min(bends[index] + 9.0, 180.0)
        }
        return bends
    }()

    private var angle: Int = 0
    private var path: (SIMD3<Float>, SIMD3<Float>) = (.zero, .zero)
    private var lastEdge: (SIMD3<Float>, SIMD3<Float>) = (.zero, .zero)
    private var tick: Int = 0
    private var bolts: [BoltParticle] = []

    override func open(context: EffectTickContext) {
        effectLifetime = 300
        angle = 0
        path = (.zero, .zero)
        lastEdge = (.zero, .zero)
        tick = 0
        bolts.removeAll()
        events.append(ParticleEffectEvent(kind: .sound, frame: 25, text: "effect\\T_전기.wav"))
    }

    override func close() {
        bolts.removeAll()
    }

    override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    override func onProcess(context: EffectTickContext) {
        if tick >= 20 && tick < 24 {
            addBolt(tilt: 0)
            addBolt(tilt: 180)
        }
        tick += 1

        let counterYaw = EffectSpace.rotationY(
            radians: context.world.cameraYawDegrees / -180.0 * EffectSpace.clientPi
        )

        for index in bolts.indices {
            let particle = bolts[index].particle
            particle.position = position

            let scale = particle.scale + 0.4
            particle.elapsedFrames += 1
            var alpha = scale > 15.0 ? Int(particle.alpha) - 2 : Int(particle.alpha)
            if particle.elapsedFrames <= 25 {
                alpha += 5 + Int.random(in: 0..<4)
            }
            particle.scale = scale
            particle.alpha = UInt8(min(max(alpha, 0), 255))
            particle.transform = counterYaw

            let segment = particle.columnIndex
            let strand = particle.groupIndex

            if strand == 0 {
                let phase = bolts[index].phase
                let spin = bolts[index].spin
                let cosPhase = EffectSpace.cosine(degrees: phase)
                let sinPhase = EffectSpace.sine(degrees: phase)

                let bend0 = arcBends[segment]
                let radius0 = bend0 / 90.0 * scale
                let p0 = SIMD3<Float>(
                    radius0 * cosPhase + Float(Int.random(in: 0..<7)) * 0.1 - 2.3,
                    -scale * EffectSpace.sine(degrees: Int(bend0)) * spin + Float(Int.random(in: 0..<7)) * 0.1 - 0.3,
                    radius0 * sinPhase + Float(Int.random(in: 0..<7)) * 0.1 - 0.3
                )

                let bend1 = arcBends[segment + 1]
                let radius1 = bend1 / 90.0 * scale
                let p1 = SIMD3<Float>(
                    radius1 * cosPhase + Float(Int.random(in: 0..<7)) * 0.1 - 2.3,
                    -scale * EffectSpace.sine(degrees: Int(bend1)) * spin + Float(Int.random(in: 0..<7)) * 0.1 - 0.3,
                    radius1 * sinPhase + Float(Int.random(in: 0..<7)) * 0.1 - 0.3
                )

                path = (p0, p1)
                let heading = Int(EffectSpace.angle(dx: p0.x - p1.x, dy: p0.z - p1.z))
                angle = (heading + 90) % 360
            }

            if segment >= 1 && segment <= 18 {
                let radius = bolts[index].tubeRadius
                let strandAngle = strand * 120
                let horizontal = radius * EffectSpace.cosine(degrees: strandAngle)
                let vertical = radius * EffectSpace.sine(degrees: strandAngle)
                let offsetX = horizontal * EffectSpace.cosine(degrees: angle)
                let offsetZ = horizontal * EffectSpace.sine(degrees: angle)

                let first = SIMD3<Float>(
                    offsetX + path.0.x,
                    vertical + path.0.y,
                    offsetZ + path.0.z
                )
                let second = SIMD3<Float>(
                    offsetX + path.1.x,
                    vertical + path.1.y,
                    offsetZ + path.1.z
                )

                var vertices = particle.localVertices
                vertices.1 = first
                vertices.3 = second
                if strand != 0 {
                    vertices.0 = lastEdge.0
                    vertices.2 = lastEdge.1
                }
                particle.localVertices = vertices

                lastEdge = (first, second)
            }
        }
    }

    override func collectParticles(into collector: inout EffectPrimitiveBatchCollector, context: EffectRenderContext) {
        for bolt in bolts {
            let particle = bolt.particle
            let segment = particle.columnIndex
            guard segment >= 1, segment <= 18, particle.groupIndex > 0 else {
                continue
            }

            let savedAlpha = particle.alpha
            let fadedAlpha = max(Int(savedAlpha) - segment * 5, 0)
            guard fadedAlpha > 0 else {
                continue
            }

            let channel = UInt8(min(segment * 6, 255))
            particle.alpha = UInt8(fadedAlpha)
            particle.setColor(channel, channel, 255)

            particle.collect(
                into: &collector,
                context: context,
                usesTransformDirectly: false,
                uvTop: Float(segment - 1) / 21.0,
                uvBottom: Float(segment) / 21.0,
                uvLeft: 0.0,
                uvRight: 1.0,
                depthTest: true
            )

            particle.alpha = savedAlpha
        }
    }

    private func addBolt(tilt: Int) {
        var phase = tilt
        for row in 0..<4 {
            let spin = Float(Int.random(in: 0..<11)) * 0.01
            for segment in 0..<20 {
                for strand in 0..<4 {
                    let particle = Particle(position: position)
                    particle.effectID = effectID
                    particle.groupIndex = strand
                    particle.columnIndex = segment
                    particle.rowIndex = row
                    particle.setTexture("effect\\elec1.tga")
                    particle.alpha = 0
                    particle.scale = 0.0

                    bolts.append(
                        BoltParticle(
                            particle: particle,
                            phase: phase,
                            spin: spin,
                            tubeRadius: 0.1
                        )
                    )
                }
            }
            phase += 45
        }
    }
}
