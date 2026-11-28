//
//  RotateEffects.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Orbiting kunai item trail (`ef_rotate_huumaranka`).
@MainActor
public final class RotateItemEffect: ParticleEffect {
    private var particles: [Particle] = []

    public override func open(context: EffectTickContext) {
        particles.removeAll()
        let texturePath = K2L("유저인터페이스\\item\\쿠나이_독.bmp")

        for col in 0..<4 {
            let particle = Particle(position: position)
            particle.columnIndex = col
            particle.setTexture(texturePath)
            particle.scale = 2.5
            particle.setColor(255, 200, 255)
            particle.angleY = 360.0
            particle.starState.speed = 0.4
            particle.starState.radius = 13.0
            particle.alpha = 255
            particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
            particles.append(particle)
        }
    }

    public override func close() {
        particles.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    public override func onProcess(context: EffectTickContext) {
        guard frame >= 5, !particles.isEmpty else {
            return
        }

        let lead = particles[0]
        lead.angleY = Float((Int(lead.angleY) + 18) % 360)

        for index in 1..<particles.count {
            let current = particles[index]
            let prev = particles[index - 1]
            current.angleY = Float((Int(prev.angleY) - 5 + 360) % 360)
            let drop = (index == 1) ? 150 : 25
            current.alpha = UInt8(max(Int(prev.alpha) - drop, 0))
        }

        let pitchRadians = -(context.world.cameraPitchDegrees / 180.0 * EffectSpace.clientPi)
        let rotX = EffectSpace.rotationX(radians: pitchRadians)

        for particle in particles {
            particle.position = position
            let angleDeg = Int(particle.angleY)
            let radius = particle.starState.radius
            let offset = SIMD3<Float>(
                radius * EffectSpace.cosine(degrees: angleDeg),
                -8.0,
                radius * EffectSpace.sine(degrees: angleDeg)
            )
            let scaleMatrix = ParticleMath.makeScaleMatrix(particle.scale, particle.scale, 1.0)
            let rotY = EffectSpace.rotationY(radians: EffectSpace.radian(degrees: angleDeg + 45))
            let translation = ParticleMath.makeTranslationMatrix(offset)
            particle.transform = translation * rotY * rotX * scaleMatrix
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        guard frame >= 5 else {
            return
        }
        for particle in particles where particle.alpha > 0 {
            particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false
            )
        }
    }
}

/// Swirling 4-ring cloud ribbon vortex (`ef_rotate_line_gray`, `ef_rotate_line_blue`).
@MainActor
public final class RotateLineEffect: ParticleEffect {
    private var rings: [RotatingCloudRing] = []

    public override func open(context: EffectTickContext) {
        rings.removeAll()
        let isBlue = (effectID == .ef_rotate_line_blue)
        let startAngles = [0, 90, 180, 270]

        for (ringIndex, startAngle) in startAngles.enumerated() {
            var ring = RotatingCloudRing(
                angleDegrees: Float(startAngle),
                tiltDegrees: Float(Int.random(in: 0..<21) + 80),
                spreadDegrees: 30.0,
                scale: Float(7 - ringIndex) + (isBlue ? 3.0 : 0.0),
                height: Float(28 - ringIndex * 5),
                ribbonHeight: 3.0,
                alpha: 50,
                red: isBlue ? 100 : 50,
                green: isBlue ? 100 : 50,
                blue: isBlue ? 255 : 50,
                destinationBlend: isBlue ? EffectBlendFactor.one.rawValue : EffectBlendFactor.oneMinusSourceAlpha.rawValue
            )
            ring.elapsedFrames = 0
            rings.append(ring)
        }
    }

    public override func close() {
        rings.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    public override func onProcess(context: EffectTickContext) {
        for index in rings.indices {
            rings[index].advance()
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for ring in rings {
            ring.render(
                at: position,
                into: &collector,
                world: world,
                assets: assets
            )
        }
    }
}

/// Combined rotating storm-quad backdrop and multi-layer cloud ribbons.
@MainActor
public final class RotateBgEffect: ParticleEffect {
    private var stormParticles: [Particle] = []
    private var rings: [RotatingCloudRing] = []

    public override func open(context: EffectTickContext) {
        stormParticles.removeAll()
        rings.removeAll()

        for ringIndex in 0..<2 {
            for col in 0..<10 {
                let particle = Particle(position: position)
                particle.rowIndex = ringIndex
                particle.columnIndex = col
                particle.setTexture("effect\\storm2.tga")
                particle.setColor(50, 50, 255)
                particle.scale = 2.0
                particle.starState.radius = 40.0
                particle.height = 30.0
                particle.angleY = Float((col * 36 + ringIndex * 18) % 360)
                particle.alpha = 180
                stormParticles.append(particle)
            }
        }

        let startAngles = [0, 90, 180, 270]
        for (layerIndex, startAngle) in startAngles.enumerated() {
            let ring = RotatingCloudRing(
                angleDegrees: Float(startAngle),
                tiltDegrees: Float(Int.random(in: 0..<21) + 80),
                spreadDegrees: 30.0,
                scale: Float(7 - layerIndex) + 3.0,
                height: Float(28 - layerIndex * 5),
                ribbonHeight: 3.0,
                alpha: 50,
                red: 100,
                green: 100,
                blue: 255,
                destinationBlend: EffectBlendFactor.one.rawValue
            )
            rings.append(ring)
        }
    }

    public override func close() {
        stormParticles.removeAll()
        rings.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    public override func onProcess(context: EffectTickContext) {
        for particle in stormParticles {
            particle.position = position
            particle.angleY = Float((Int(particle.angleY) + 5) % 360)
            let angleDeg = Int(particle.angleY)
            let radius = particle.starState.radius
            let yOffset = -(Float(particle.rowIndex) * particle.height * 0.5 + 10.0)
            let offset = SIMD3<Float>(
                radius * EffectSpace.cosine(degrees: angleDeg),
                yOffset,
                radius * EffectSpace.sine(degrees: angleDeg)
            )
            let scaleMatrix = ParticleMath.makeScaleMatrix(particle.scale, particle.scale, 1.0)
            let rotY = EffectSpace.rotationY(radians: EffectSpace.radian(degrees: angleDeg))
            let translation = ParticleMath.makeTranslationMatrix(offset)
            particle.transform = translation * rotY * scaleMatrix
        }

        for index in rings.indices {
            rings[index].advance()
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for particle in stormParticles {
            particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false
            )
        }
        for ring in rings {
            ring.render(
                at: position,
                into: &collector,
                world: world,
                assets: assets
            )
        }
    }
}

/// Shared 21-segment swirling cloud ribbon ring used by `RotateLineEffect`, `RotateBgEffect`, and `StormKickEffect`.
struct RotatingCloudRing {
    var angleDegrees: Float
    var tiltDegrees: Float
    var spreadDegrees: Float
    var scale: Float
    var height: Float
    var ribbonHeight: Float
    var alpha: Int
    var red: UInt8
    var green: UInt8
    var blue: UInt8
    var destinationBlend: Int32
    var elapsedFrames: Int = 0

    mutating func advance() {
        elapsedFrames += 1
        angleDegrees = Float((Int(angleDegrees) + 5) % 360)
        spreadDegrees = min(spreadDegrees + 3.0, 180.0)
        if elapsedFrames <= 12 {
            alpha = min(alpha + 1, 255)
        } else {
            scale += 0.1
            if elapsedFrames > 50 {
                alpha = max(alpha - 1, 0)
            }
        }
    }

    @MainActor
    func render(
        at origin: SIMD3<Float>,
        into collector: inout EffectPrimitiveBatchCollector,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        guard alpha > 0 else {
            return
        }

        let texture = assets?.texture(atPath: "effect\\cloud11.tga")
        if assets != nil && texture == nil {
            return
        }
        let renderState = EffectPrimitiveRenderState(
            srcBlend: .sourceAlpha,
            dstBlend: EffectBlendFactor(d3dBlend: destinationBlend),
            depthTest: true,
            depthWrite: false
        )
        let color = SIMD4<Float>(
            Float(red) / 255.0,
            Float(green) / 255.0,
            Float(blue) / 255.0,
            Float(alpha) / 255.0
        )

        let segments = 21
        let stepDegrees = spreadDegrees / Float(segments)
        let tiltRadians = (tiltDegrees - 90.0) / 180.0 * EffectSpace.clientPi
        let tiltMatrix = EffectSpace.rotationX(radians: tiltRadians)
        let halfRibbon = ribbonHeight * 0.5

        for seg in 1...segments {
            let a0 = (angleDegrees + Float(seg - 1) * stepDegrees) / 180.0 * EffectSpace.clientPi
            let a1 = (angleDegrees + Float(seg) * stepDegrees) / 180.0 * EffectSpace.clientPi

            let local0Top = SIMD3<Float>(cosf(a0) * scale, -halfRibbon, sinf(a0) * scale)
            let local1Top = SIMD3<Float>(cosf(a1) * scale, -halfRibbon, sinf(a1) * scale)
            let local1Bot = SIMD3<Float>(cosf(a1) * scale, halfRibbon, sinf(a1) * scale)
            let local0Bot = SIMD3<Float>(cosf(a0) * scale, halfRibbon, sinf(a0) * scale)

            let baseOffset = SIMD3<Float>(origin.x, origin.y - height, origin.z)
            let p0 = baseOffset + EffectSpace.transformVector(local0Top, by: tiltMatrix)
            let p1 = baseOffset + EffectSpace.transformVector(local1Top, by: tiltMatrix)
            let p2 = baseOffset + EffectSpace.transformVector(local1Bot, by: tiltMatrix)
            let p3 = baseOffset + EffectSpace.transformVector(local0Bot, by: tiltMatrix)

            let u0 = Float(seg - 1) / Float(segments)
            let u1 = Float(seg) / Float(segments)

            collector.appendEffectQuad(
                p0: p0,
                p1: p1,
                p2: p2,
                p3: p3,
                uv0: SIMD2<Float>(u0, 0.0),
                uv1: SIMD2<Float>(u1, 0.0),
                uv2: SIMD2<Float>(u1, 1.0),
                uv3: SIMD2<Float>(u0, 1.0),
                color0: color,
                color1: color,
                color2: color,
                color3: color,
                texture: texture,
                renderState: renderState,
                effectCenter: origin
            )
        }
    }
}
