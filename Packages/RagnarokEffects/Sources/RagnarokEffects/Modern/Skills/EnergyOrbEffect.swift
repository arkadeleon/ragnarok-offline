//
//  EnergyOrbEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Orbiting spirit sphere / elemental orb effect (`ef_chookgi*`, `ef_ob_gensou`).
@MainActor
public final class EnergyOrbEffect: ParticleEffect {
    public private(set) var count: Int = 0
    public var mode: Int = 2

    private struct OrbParticle {
        let particle: Particle
        var angleDegrees: Float
        var speedParameter: Float
        var orbitRadius: Float
        var phaseParameter: Int
        var phaseStep: Float
        var heightOffset: Float
    }

    private var orbs: [OrbParticle] = []

    public override func open(context: EffectTickContext) {
        rebuildParticles()
    }

    public override func close() {
        orbs.removeAll()
    }

    public func setCount(_ value: Int) {
        guard count != value else {
            return
        }
        count = value
        rebuildParticles()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let pitchRadians = context.world.cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        let rotX = EffectSpace.rotationX(radians: EffectSpace.clientPi) * EffectSpace.rotationX(radians: pitchRadians)

        for index in orbs.indices {
            let particle = orbs[index].particle
            particle.position = position

            if particle.elapsedFrames <= 200 {
                particle.alpha = UInt8(min(Int(particle.alpha) + 1, 255))
            }

            var angle = orbs[index].speedParameter * 5.0 + orbs[index].angleDegrees
            if angle > 360.0 {
                angle -= 360.0
            }
            orbs[index].angleDegrees = angle

            if particle.alpha > 0 {
                let nextPhase = (orbs[index].phaseParameter + Int(orbs[index].phaseStep)) % 360
                orbs[index].phaseParameter = nextPhase

                let baseScale = particle.scale
                var pulse = baseScale * 0.1 * EffectSpace.sine(degrees: nextPhase)
                if mode > 1 && particle.columnIndex == 0 {
                    pulse += baseScale * 0.1
                }
                let size = baseScale + pulse
                let scaleMatrix = ParticleMath.makeScaleMatrix(size, size, size)

                let wave = EffectSpace.sine(degrees: nextPhase) * 0.6
                let angleIndex = Int(angle)
                let radius = wave + orbs[index].orbitRadius
                let offset = SIMD3<Float>(
                    radius * EffectSpace.cosine(degrees: angleIndex),
                    wave * orbs[index].phaseStep + orbs[index].heightOffset,
                    radius * EffectSpace.sine(degrees: angleIndex)
                )
                let translation = ParticleMath.makeTranslationMatrix(offset)
                particle.transform = translation * rotX * scaleMatrix
            }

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
        for orb in orbs where orb.particle.alpha > 0 {
            orb.particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false
            )
        }
    }

    private func rebuildParticles() {
        orbs.removeAll()
        guard count > 0, mode > 0 else {
            return
        }

        for row in 0..<count {
            let phase = Int.random(in: 0..<360)
            let phaseStep = Float(Int.random(in: 0..<3))

            for col in 0..<mode {
                let particle = Particle(position: position)
                particle.effectID = effectID
                particle.rowIndex = row
                particle.columnIndex = col
                particle.groupIndex = 1
                particle.setTexture("effect\\thunder_center.bmp")
                particle.alpha = 0
                particle.scale = 0.8
                if col == 0 {
                    particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
                }

                var speedParameter: Float = 0.15
                var orbitRadius: Float = 8.0
                var step = phaseStep
                var heightOffset: Float = -12.0

                switch effectID {
                case .ef_chookgi:
                    if col != 0 {
                        particle.setColor(255, 255, 0)
                    } else {
                        particle.setColor(0, 0, 255)
                    }
                case .ef_chookgi_fire:
                    particle.setTexture("effect\\FireOrb.bmp")
                    particle.scale = 2.3
                case .ef_chookgi_wind:
                    particle.setTexture("effect\\LightningOrb.bmp")
                    particle.scale = 2.3
                case .ef_chookgi_water:
                    particle.setTexture("effect\\WaterOrb.bmp")
                    particle.scale = 1.3
                case .ef_chookgi_ground:
                    particle.setTexture("effect\\StoneOrb.bmp")
                    particle.scale = 2.3
                case .ef_ob_gensou:
                    particle.setTexture("effect\\fog1.tga")
                    particle.scale = 6.0
                    speedParameter = 0.05
                    orbitRadius = 4.0
                    step = 0.0
                    heightOffset = -8.0
                    particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
                default:
                    break
                }

                orbs.append(
                    OrbParticle(
                        particle: particle,
                        angleDegrees: Float((360 / count) * row),
                        speedParameter: speedParameter,
                        orbitRadius: orbitRadius,
                        phaseParameter: phase,
                        phaseStep: step,
                        heightOffset: heightOffset
                    )
                )
            }
        }
    }
}
