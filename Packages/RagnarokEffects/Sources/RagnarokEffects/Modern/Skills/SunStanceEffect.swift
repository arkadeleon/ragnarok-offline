//
//  SunStanceEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Three orbiting celestial stance icons around an actor (`ef_sun_stance`, `ef_lunar_stance`, `ef_star_stance`, `ef_universe_stance`).
@MainActor
public final class SunStanceEffect: ParticleEffect {
    private var particles: [Particle] = []

    public override func open(context: EffectTickContext) {
        particles.removeAll()

        for index in 0..<3 {
            let particle = Particle(position: position)
            particle.effectID = effectID
            particle.columnIndex = 1
            particle.rowIndex = 0
            particle.groupIndex = 1
            particle.alpha = 255
            particle.scale = 3.0
            particle.animationParameter = Float(index) * 2.0943947

            switch effectID {
            case .ef_sun_stance:
                particle.setTexture("effect\\sun_stance\\sun_stance.tga")
            case .ef_lunar_stance:
                particle.setTexture("effect\\sun_stance\\lunar_stance.tga")
            case .ef_star_stance:
                particle.setTexture("effect\\sun_stance\\star_stance.tga")
            case .ef_universe_stance:
                if index == 0 {
                    particle.setTexture("effect\\sun_stance\\sun_stance.tga")
                } else if index == 1 {
                    particle.setTexture("effect\\sun_stance\\lunar_stance.tga")
                } else {
                    particle.setTexture("effect\\sun_stance\\star_stance.tga")
                }
            default:
                particle.setTexture("effect\\sun_stance\\sun_stance.tga")
            }

            particles.append(particle)
        }
    }

    public override func close() {
        particles.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let pitchRadians = context.world.cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        let rotX = EffectSpace.rotationX(radians: pitchRadians)

        for particle in particles {
            let scaleMatrix = ParticleMath.makeScaleMatrix(particle.scale, particle.scale, 1.0)
            particle.transform = rotX * scaleMatrix

            particle.animationParameter += 0.02
            let angle = particle.animationParameter
            particle.position = SIMD3<Float>(
                position.x + sinf(angle) * 8.0,
                position.y - 10.0,
                position.z + cosf(angle) * 8.0
            )
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for particle in particles {
            particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false
            )
        }
    }
}
