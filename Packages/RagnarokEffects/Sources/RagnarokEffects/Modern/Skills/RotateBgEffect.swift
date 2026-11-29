//
//  RotateBgEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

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
