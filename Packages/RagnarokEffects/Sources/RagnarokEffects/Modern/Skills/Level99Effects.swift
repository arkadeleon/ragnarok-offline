//
//  Level99Effects.swift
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

/// Rising blue light orbs accompanying the level 99 aura (`ef_level99_orb1`).
@MainActor
public final class Level99Orb1Effect: ParticleEffect {
    private struct OrbState {
        let particle: Particle
        var offset: SIMD3<Float>
        var angleX: Float
        var angleZ: Float
        var targetAngleX: Float
        var targetAngleZ: Float
    }

    private var orbs: [OrbState] = []

    public override func open(context: EffectTickContext) {
        for row in 0..<4 {
            for column in 0..<4 {
                let particle = Particle(position: position)
                particle.setTexture("effect\\whitelight.tga")
                particle.effectID = effectID
                particle.columnIndex = column
                particle.rowIndex = row
                particle.groupIndex = 2
                particle.scale = 1.8
                particle.alpha = 0
                particle.setColor(80, 80, 255)
                particle.sourceBlend = EffectBlendFactor.sourceAlpha.rawValue
                particle.destinationBlend = EffectBlendFactor.one.rawValue

                orbs.append(OrbState(
                    particle: particle,
                    offset: SIMD3<Float>(0, Float(Int.random(in: 0..<100)), 0),
                    angleX: Float(Int.random(in: 0..<360)),
                    angleZ: Float(Int.random(in: 0..<360)),
                    targetAngleX: Float(Int.random(in: 0..<360)),
                    targetAngleZ: Float(Int.random(in: 0..<360))
                ))
            }
        }
    }

    public override func close() {
        orbs.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let pitchRadians = context.world.cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        let rotX = EffectSpace.rotationX(radians: -pitchRadians)

        for index in orbs.indices {
            let particle = orbs[index].particle
            particle.position = position

            let speed: Float = 0.15
            if orbs[index].offset.y < 0.0 {
                if orbs[index].offset.y < -30.0 {
                    orbs[index].offset = SIMD3<Float>(0, Float(Int.random(in: 0..<100)), 0)
                    orbs[index].angleX = Float(Int.random(in: 0..<360))
                    orbs[index].angleZ = Float(Int.random(in: 0..<360))
                    orbs[index].targetAngleX = Float(Int.random(in: 0..<360))
                    orbs[index].targetAngleZ = Float(Int.random(in: 0..<360))
                    particle.alpha = 0
                } else {
                    var angleX = orbs[index].angleX
                    var targetAngleX = orbs[index].targetAngleX
                    advanceOscillatingAngle(current: &angleX, target: &targetAngleX)
                    orbs[index].angleX = angleX
                    orbs[index].targetAngleX = targetAngleX

                    var angleZ = orbs[index].angleZ
                    var targetAngleZ = orbs[index].targetAngleZ
                    advanceOscillatingAngle(current: &angleZ, target: &targetAngleZ)
                    orbs[index].angleZ = angleZ
                    orbs[index].targetAngleZ = targetAngleZ

                    orbs[index].offset.x += speed * EffectSpace.sine(degrees: Int(orbs[index].angleX))
                    orbs[index].offset.z += speed * EffectSpace.sine(degrees: Int(orbs[index].angleZ))

                    if orbs[index].offset.y < -20.0 {
                        particle.alpha = UInt8(clamping: Int(particle.alpha) - 4)
                    } else if particle.alpha != 255 {
                        particle.alpha = 255
                    }
                }
            }

            orbs[index].offset.y -= speed

            let translation = ParticleMath.makeTranslationMatrix(orbs[index].offset)
            let scale = ParticleMath.makeScaleMatrix(particle.scale, particle.scale, 1.0)
            particle.transform = translation * rotX * scale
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
        for orb in orbs {
            for _ in 0..<2 {
                orb.particle.render(
                    into: &collector,
                    world: world,
                    assets: assets,
                    usesTransformDirectly: false,
                    depthTest: true
                )
            }
        }
    }

    private func advanceOscillatingAngle(current: inout Float, target: inout Float) {
        let currentInt = Int(current)
        let delta = Int(target) - currentInt
        current = Float(currentInt + (delta > 0 ? 3 : -2))
        if abs(delta) < 3 {
            let bound = max(0, currentInt)
            let randomStep = bound > 0 ? Int.random(in: 0..<bound) : 0
            if delta > 0 {
                target = Float(randomStep)
            } else {
                target = Float(359 - randomStep)
            }
        }
    }
}

/// Rising white circle particles accompanying the level 99 aura (`ef_level99_orb2`).
@MainActor
public final class Level99Orb2Effect: ParticleEffect {
    private struct OrbState {
        let particle: Particle
        var offset: SIMD3<Float>
        var angleX: Float
        var angleZ: Float
        var targetAngleX: Float
        var targetAngleZ: Float
    }

    private var orbs: [OrbState] = []

    public override func open(context: EffectTickContext) {
        for row in 0..<4 {
            for column in 0..<4 {
                let particle = Particle(position: position)
                particle.setTexture("effect\\freezing_circle.bmp")
                particle.effectID = effectID
                particle.columnIndex = column
                particle.rowIndex = row
                particle.groupIndex = 2
                particle.scale = 0.55
                particle.alpha = 0
                particle.sourceBlend = EffectBlendFactor.sourceAlpha.rawValue
                particle.destinationBlend = EffectBlendFactor.one.rawValue

                orbs.append(OrbState(
                    particle: particle,
                    offset: SIMD3<Float>(0, Float(Int.random(in: 0..<100)), 0),
                    angleX: Float(Int.random(in: 0..<360)),
                    angleZ: Float(Int.random(in: 0..<360)),
                    targetAngleX: Float(Int.random(in: 0..<360)),
                    targetAngleZ: Float(Int.random(in: 0..<360))
                ))
            }
        }
    }

    public override func close() {
        orbs.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let pitchRadians = context.world.cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        let rotX = EffectSpace.rotationX(radians: EffectSpace.clientPi - pitchRadians)

        for index in orbs.indices {
            let particle = orbs[index].particle
            particle.position = position

            let speed: Float = 0.15
            if orbs[index].offset.y < 0.0 {
                if orbs[index].offset.y < -30.0 {
                    orbs[index].offset = SIMD3<Float>(0, Float(Int.random(in: 0..<100)), 0)
                    orbs[index].angleX = Float(Int.random(in: 0..<360))
                    orbs[index].angleZ = Float(Int.random(in: 0..<360))
                    orbs[index].targetAngleX = Float(Int.random(in: 0..<360))
                    orbs[index].targetAngleZ = Float(Int.random(in: 0..<360))
                    particle.alpha = 0
                } else {
                    var angleX = orbs[index].angleX
                    var targetAngleX = orbs[index].targetAngleX
                    advanceOscillatingAngle(current: &angleX, target: &targetAngleX)
                    orbs[index].angleX = angleX
                    orbs[index].targetAngleX = targetAngleX

                    var angleZ = orbs[index].angleZ
                    var targetAngleZ = orbs[index].targetAngleZ
                    advanceOscillatingAngle(current: &angleZ, target: &targetAngleZ)
                    orbs[index].angleZ = angleZ
                    orbs[index].targetAngleZ = targetAngleZ

                    orbs[index].offset.x += speed * EffectSpace.sine(degrees: Int(orbs[index].angleX))
                    orbs[index].offset.z += speed * EffectSpace.sine(degrees: Int(orbs[index].angleZ))

                    if orbs[index].offset.y < -20.0 {
                        particle.alpha = UInt8(clamping: Int(particle.alpha) - 4)
                    } else if particle.alpha != 255 {
                        particle.alpha = 255
                    }
                }
            }

            orbs[index].offset.y -= speed

            let translation = ParticleMath.makeTranslationMatrix(orbs[index].offset)
            let scale = ParticleMath.makeScaleMatrix(particle.scale, particle.scale, 1.0)
            particle.transform = translation * rotX * scale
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
        for orb in orbs {
            for _ in 0..<2 {
                orb.particle.render(
                    into: &collector,
                    world: world,
                    assets: assets,
                    usesTransformDirectly: false,
                    depthTest: true
                )
            }
        }
    }

    private func advanceOscillatingAngle(current: inout Float, target: inout Float) {
        let currentInt = Int(current)
        let delta = Int(target) - currentInt
        current = Float(currentInt + (delta > 0 ? 3 : -2))
        if abs(delta) < 3 {
            let bound = max(0, currentInt)
            let randomStep = bound > 0 ? Int.random(in: 0..<bound) : 0
            if delta > 0 {
                target = Float(randomStep)
            } else {
                target = Float(359 - randomStep)
            }
        }
    }
}
