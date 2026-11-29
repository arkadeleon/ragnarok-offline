//
//  Level99Orb1Effect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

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
