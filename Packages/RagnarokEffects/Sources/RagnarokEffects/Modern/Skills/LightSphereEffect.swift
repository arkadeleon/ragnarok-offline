//
//  LightSphereEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Glowing pulsing light core with radiating spherical rays (`ef_lightsphere_sun`, `ef_lightsphere_moon`, `ef_lightsphere_star`).
@MainActor
public final class LightSphereEffect: ParticleEffect {
    private struct RayParticle {
        let particle: Particle
        let pitchDegrees: Int
        let yawDegrees: Int
        var phaseDegrees: Int
        let axisMode: Int
        let heightOffset: Float
    }

    private var spheres: [Particle] = []
    private var rays: [RayParticle] = []

    public override func open(context: EffectTickContext) {
        spheres.removeAll()
        rays.removeAll()
        createSphereParticles()
        createRayParticles(axisMode: 0)
        createRayParticles(axisMode: 1)
    }

    public override func close() {
        spheres.removeAll()
        rays.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        spheres.contains { $0.alpha > 0 } || rays.contains { $0.particle.alpha > 0 }
    }

    public override func onProcess(context: EffectTickContext) {
        let pitchRadians = context.world.cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        let rotX = EffectSpace.rotationX(radians: pitchRadians)

        for particle in spheres {
            particle.position = position
            if particle.elapsedFrames < 300 {
                particle.alpha = UInt8(min(Int(particle.alpha) + 1, 255))
            } else {
                particle.alpha = UInt8(max(Int(particle.alpha) - 1, 0))
            }

            let spin = (Int(particle.animationParameter) + 2) % 360
            particle.animationParameter = Float(spin)
            let size = particle.scale * EffectSpace.sine(degrees: spin) * 0.05 + particle.scale

            let scaleMatrix = ParticleMath.makeScaleMatrix(size, size, 1.0)
            let translation = ParticleMath.makeTranslationMatrix(SIMD3<Float>(0, -10.0, 0))
            particle.transform = translation * rotX * scaleMatrix
            particle.elapsedFrames += 1
        }

        for index in rays.indices {
            let particle = rays[index].particle
            particle.position = position

            if particle.scale < 10.0 {
                particle.scale *= 1.02
            }
            if particle.elapsedFrames > 500 {
                particle.alpha = UInt8(max(Int(particle.alpha) - 1, 0))
            }

            let phase = (rays[index].phaseDegrees + 1 + Int.random(in: 0..<2)) % 360
            rays[index].phaseDegrees = phase

            let pitch = rays[index].pitchDegrees
            let yaw = rays[index].yawDegrees
            let heightOffset = rays[index].heightOffset
            let radius = particle.scale * EffectSpace.sine(degrees: phase) + particle.scale
            let flat = radius * EffectSpace.cosine(degrees: pitch)
            let tip = SIMD3<Float>(
                flat * EffectSpace.cosine(degrees: yaw),
                radius * EffectSpace.sine(degrees: pitch) - heightOffset,
                flat * EffectSpace.sine(degrees: yaw)
            )

            let base1: SIMD3<Float>
            let base2: SIMD3<Float>
            if rays[index].axisMode == 0 {
                base1 = SIMD3<Float>(-0.5, -heightOffset, 0.0)
                base2 = SIMD3<Float>(0.5, -heightOffset, 0.0)
            } else {
                base1 = SIMD3<Float>(0.0, -heightOffset, -0.5)
                base2 = SIMD3<Float>(0.0, -heightOffset, 0.5)
            }

            particle.localVertices = (tip, tip, base1, base2)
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
        for particle in spheres where particle.alpha > 0 {
            particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false
            )
        }
        for ray in rays where ray.particle.alpha > 0 {
            ray.particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false
            )
        }
    }

    private func createSphereParticles() {
        for col in 0..<4 {
            let particle = Particle(position: position)
            particle.setTexture("effect\\thunder_center.bmp")
            particle.effectID = effectID
            particle.columnIndex = col
            particle.rowIndex = 0
            particle.groupIndex = 1
            particle.scale = 3.5
            particle.alpha = 1
            particle.animationParameter = 0.0

            switch effectID {
            case .ef_lightsphere_sun:
                particle.setColor(0xFF, 0x7C, 0x80)
            case .ef_lightsphere_moon:
                particle.setColor(0xFF, 0xFF, 0x37)
            case .ef_lightsphere_star:
                particle.setColor(0x3B, 0xCC, 0xFF)
            default:
                break
            }

            spheres.append(particle)
        }
    }

    private func createRayParticles(axisMode: Int) {
        for row in 0..<4 {
            for col in 0..<80 {
                let particle = Particle(position: position)
                particle.setTexture("effect\\white02.bmp")
                particle.effectID = effectID
                particle.columnIndex = col
                particle.rowIndex = row
                particle.groupIndex = 1
                particle.alpha = 40
                particle.scale = 1.0

                let variant = Int.random(in: 0..<2)
                switch effectID {
                case .ef_lightsphere_sun:
                    if variant == 0 {
                        particle.setColor(0xFF, 0x7C, 0x80)
                    } else {
                        particle.setColor(0xFF, 0x4A, 0x4E)
                    }
                case .ef_lightsphere_moon:
                    if variant == 0 {
                        particle.setColor(0xFF, 0xFF, 0x9B)
                    } else {
                        particle.setColor(0xFF, 0xFF, 0x37)
                    }
                case .ef_lightsphere_star:
                    if variant == 0 {
                        particle.setColor(0x3B, 0xCC, 0xFF)
                    } else {
                        particle.setColor(0x6D, 0x9A, 0xFF)
                    }
                default:
                    if variant == 0 {
                        particle.setColor(0x69, 0x69, 0xFF)
                    } else {
                        particle.setColor(0x37, 0x37, 0xFF)
                    }
                }

                rays.append(
                    RayParticle(
                        particle: particle,
                        pitchDegrees: Int.random(in: 0..<360),
                        yawDegrees: Int.random(in: 0..<360),
                        phaseDegrees: Int.random(in: 0..<360),
                        axisMode: axisMode,
                        heightOffset: 10.0
                    )
                )
            }
        }
    }
}
