//
//  StormKickEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Stacked rotating whirlwind quads and dual-layer cloud ribbons (`ef_stormkick`, `ef_stormkick8`).
@MainActor
public final class StormKickEffect: ParticleEffect {
    private var stormParticles: [Particle] = []
    private var rings: [RotatingCloudRing] = []

    public override func open(context: EffectTickContext) {
        stormParticles.removeAll()
        rings.removeAll()

        let color: (UInt8, UInt8, UInt8)
        switch effectID {
        case .ef_stormkick:
            effectLifetime = 100
            color = (50, 50, 255)
            events.append(ParticleEffectEvent(kind: .sound, frame: 5, text: K2L("effect\\T_회오리차기.wav")))
        case .ef_stormkick2:
            effectLifetime = 100
            color = (120, 200, 255)
            events.append(ParticleEffectEvent(kind: .sound, frame: 5, text: "ice_titan_attack.wav"))
        case .ef_stormkick6:
            effectLifetime = 100
            color = (200, 120, 255)
            events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\REVERBERATION.wav"))
        case .ef_stormkick7:
            effectLifetime = 1000
            color = (255, 255, 180)
        case .ef_stormkick8:
            effectLifetime = 60
            color = (255, 255, 50)
        default:
            effectLifetime = 100
            color = (50, 50, 255)
        }

        let stormDestinationBlend: Int32
        switch effectID {
        case .ef_stormkick2, .ef_stormkick7:
            stormDestinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
        default:
            stormDestinationBlend = EffectBlendFactor.one.rawValue
        }

        for index in 0..<10 {
            let particle = Particle(position: position)
            particle.columnIndex = index
            particle.setTexture("effect\\storm2.tga")
            particle.setColor(color.0, color.1, color.2)
            particle.scale = 5.0 + Float(index) * 1.2
            particle.height = Float(index) * 3.0 + 2.0
            particle.angleY = Float((index * 36) % 360)
            particle.alpha = 200
            particle.destinationBlend = stormDestinationBlend
            stormParticles.append(particle)
        }

        let startAngles = [0, 90, 180, 270]
        for layer in 0..<2 {
            for (ringIndex, startAngle) in startAngles.enumerated() {
                let ring = RotatingCloudRing(
                    angleDegrees: Float((startAngle + layer * 45) % 360),
                    tiltDegrees: Float(Int.random(in: 0..<21) + 80),
                    spreadDegrees: 30.0,
                    scale: Float(7 - ringIndex) + Float(layer) * 3.0,
                    height: Float(24 - ringIndex * 4 + layer * 6),
                    ribbonHeight: 3.0,
                    alpha: 60,
                    red: color.0,
                    green: color.1,
                    blue: color.2,
                    destinationBlend: EffectBlendFactor.one.rawValue
                )
                rings.append(ring)
            }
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
        let fadeOut = frame > max(0, effectLifetime - 25)

        for particle in stormParticles {
            particle.position = position
            particle.angleY = Float((Int(particle.angleY) + 12) % 360)
            if fadeOut {
                particle.alpha = UInt8(max(Int(particle.alpha) - 8, 0))
            }

            let scaleMatrix = ParticleMath.makeScaleMatrix(particle.scale, particle.scale, 1.0)
            let rotX = EffectSpace.rotationX(radians: EffectSpace.clientPi * 0.5)
            let rotY = EffectSpace.rotationY(radians: EffectSpace.radian(degrees: Int(particle.angleY)))
            let translation = ParticleMath.makeTranslationMatrix(SIMD3<Float>(0, -particle.height, 0))
            particle.transform = translation * rotY * rotX * scaleMatrix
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
        for particle in stormParticles where particle.alpha > 0 {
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
