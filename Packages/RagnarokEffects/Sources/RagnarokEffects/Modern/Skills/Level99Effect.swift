//
//  Level99Effect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Base level 99 blue aura with pulsing ground sparkles and three rotating rising ribbons.
@MainActor
public final class Level99Effect: ParticleEffect {
    private struct SparkleState {
        let particle: Particle
        var angle: Float
        var phase: Int
    }

    private struct RingSegmentState {
        let particle: Particle
        var angle: Float
    }

    private var sparkles: [SparkleState] = []
    private var rings: [RingSegmentState] = []
    private var previousRingBottom: SIMD3<Float> = .zero
    private var previousRingTop: SIMD3<Float> = .zero

    public func setColor(_ red: UInt8, _ green: UInt8, _ blue: UInt8) {
        for sparkle in sparkles {
            sparkle.particle.setColor(red, green, blue)
        }
        for ring in rings {
            ring.particle.setColor(red, green, blue)
        }
    }

    public func setParticleTexture(_ path: String) {
        for sparkle in sparkles {
            sparkle.particle.setTexture(path)
        }
        for ring in rings {
            ring.particle.setTexture(path)
        }
    }

    public override func open(context: EffectTickContext) {
        addSparkles()
        addRings()
    }

    public override func close() {
        sparkles.removeAll()
        rings.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let halfPi = EffectSpace.clientPi * 0.5

        for index in sparkles.indices {
            let particle = sparkles[index].particle
            particle.position = position

            var phase = sparkles[index].phase + 3
            if phase >= 360 {
                phase -= 360
            }
            sparkles[index].phase = phase

            let size = (EffectSpace.sine(degrees: phase) + 1.0) * (particle.scale * 0.1) + particle.scale
            let rotZ = EffectSpace.rotationZ(radians: sparkles[index].angle / 180.0 * EffectSpace.clientPi)
            let rotX = EffectSpace.rotationX(radians: halfPi)
            let scale = ParticleMath.makeScaleMatrix(size, size, 1.0)
            particle.transform = rotX * rotZ * scale
            particle.elapsedFrames += 1
        }

        for index in rings.indices {
            let particle = rings[index].particle
            particle.position = position

            let degrees = Float(Int(Float(particle.rowIndex) + rings[index].angle + 3.0))
            rings[index].angle = degrees
            particle.transform = EffectSpace.rotationY(radians: degrees / 180.0 * EffectSpace.clientPi)
            particle.elapsedFrames += 1
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for sparkle in sparkles {
            sparkle.particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false,
                depthTest: true
            )
        }

        for ring in rings {
            let segment = ring.particle.columnIndex
            guard segment > 0 else {
                continue
            }
            ring.particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false,
                uvTop: 0.0,
                uvBottom: 1.0,
                uvLeft: Float(segment - 1) / 21.0,
                uvRight: Float(segment) / 21.0,
                depthTest: true
            )
        }
    }

    private func addSparkles() {
        for index in 0..<2 {
            let particle = Particle(position: position)
            particle.setTexture("effect\\pikapika2.bmp")
            particle.effectID = effectID
            particle.columnIndex = index
            particle.rowIndex = 0
            particle.groupIndex = 1
            particle.alpha = 200
            particle.scale = 9.0
            sparkles.append(SparkleState(
                particle: particle,
                angle: Float(index * 22),
                phase: index * 180
            ))
        }
    }

    private func addRings() {
        let angleParameter: Float = 315.0
        let angleStep = Int(angleParameter / 20.0)
        var row = 0
        var startAngle = 0
        var tilt = 55

        while tilt > 40 {
            let speedParameter = 15.0 - Float(row) * 2.0
            let scale = Float(row) * 0.2 + 3.9

            for segment in 0...21 {
                let particle = Particle(position: position)
                particle.setTexture("effect\\ring_blue.tga")
                particle.effectID = effectID
                particle.columnIndex = segment
                particle.rowIndex = row
                particle.groupIndex = 3
                particle.alpha = 120
                particle.setColor(100, 100, 255)
                particle.scale = scale

                let radius = EffectSpace.sine(degrees: segment * 9) * speedParameter
                let angle = (angleStep * segment + startAngle) % 360
                let spread = radius * EffectSpace.cosine(degrees: tilt)
                let height = radius * EffectSpace.sine(degrees: tilt)
                let cosine = EffectSpace.cosine(degrees: angle)
                let sine = EffectSpace.sine(degrees: angle)

                let bottom = SIMD3<Float>(scale * cosine, 0.0, scale * sine)
                let top = SIMD3<Float>(
                    bottom.x + spread * cosine,
                    -height,
                    bottom.z + spread * sine
                )

                var vertices = particle.localVertices
                vertices.3 = bottom
                vertices.1 = top
                if segment != 0 {
                    vertices.0 = previousRingTop
                    vertices.2 = previousRingBottom
                }
                particle.localVertices = vertices

                previousRingBottom = bottom
                previousRingTop = top

                rings.append(RingSegmentState(
                    particle: particle,
                    angle: Float(startAngle)
                ))
            }

            row += 1
            startAngle += 90
            tilt -= 5
        }
    }
}
