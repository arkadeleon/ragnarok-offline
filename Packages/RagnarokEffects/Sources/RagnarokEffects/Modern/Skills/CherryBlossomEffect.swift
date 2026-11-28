//
//  CherryBlossomEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Drifting cherry blossom petal billboard cloud.
@MainActor
public final class CherryBlossomEffect: ParticleEffect {
    private struct PetalState {
        let particle: Particle
        var offset: SIMD3<Float>
        var angleX: Float
        var angleZ: Float
        var targetAngleX: Float
        var targetAngleZ: Float
    }

    private var petals: [PetalState] = []

    public override func open(context: EffectTickContext) {
        for row in 0..<4 {
            for column in 0..<4 {
                let particle = Particle(position: position)
                particle.setTexture("effect\\cherry_circle.bmp")
                particle.effectID = effectID
                particle.columnIndex = column
                particle.rowIndex = row
                particle.groupIndex = 2
                particle.scale = 0.55
                particle.alpha = 0
                particle.sourceBlend = EffectBlendFactor.sourceAlpha.rawValue
                particle.destinationBlend = EffectBlendFactor.one.rawValue

                let petal = PetalState(
                    particle: particle,
                    offset: SIMD3<Float>(0, Float(Int.random(in: 0..<100)), 0),
                    angleX: Float(Int.random(in: 0..<360)),
                    angleZ: Float(Int.random(in: 0..<360)),
                    targetAngleX: Float(Int.random(in: 0..<360)),
                    targetAngleZ: Float(Int.random(in: 0..<360))
                )
                petals.append(petal)
            }
        }
    }

    public override func close() {
        petals.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let pitchRadians = context.world.cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        let rotX = EffectSpace.rotationX(radians: EffectSpace.clientPi - pitchRadians)

        for index in petals.indices {
            let particle = petals[index].particle
            particle.position = position

            let speed: Float = 0.15
            if petals[index].offset.y < 0.0 {
                if petals[index].offset.y < -30.0 {
                    petals[index].offset = SIMD3<Float>(0, Float(Int.random(in: 0..<100)), 0)
                    petals[index].angleX = Float(Int.random(in: 0..<360))
                    petals[index].angleZ = Float(Int.random(in: 0..<360))
                    petals[index].targetAngleX = Float(Int.random(in: 0..<360))
                    petals[index].targetAngleZ = Float(Int.random(in: 0..<360))
                    particle.alpha = 0
                } else {
                    var angleX = petals[index].angleX
                    var targetAngleX = petals[index].targetAngleX
                    advanceOscillatingAngle(current: &angleX, target: &targetAngleX)
                    petals[index].angleX = angleX
                    petals[index].targetAngleX = targetAngleX

                    var angleZ = petals[index].angleZ
                    var targetAngleZ = petals[index].targetAngleZ
                    advanceOscillatingAngle(current: &angleZ, target: &targetAngleZ)
                    petals[index].angleZ = angleZ
                    petals[index].targetAngleZ = targetAngleZ

                    petals[index].offset.x += speed * EffectSpace.sine(degrees: Int(petals[index].angleX))
                    petals[index].offset.z += speed * EffectSpace.sine(degrees: Int(petals[index].angleZ))

                    if petals[index].offset.y < -20.0 {
                        particle.alpha = UInt8(clamping: Int(particle.alpha) - 4)
                    } else if particle.alpha != 255 {
                        particle.alpha = 255
                    }
                }
            }

            petals[index].offset.y -= speed

            let translation = ParticleMath.makeTranslationMatrix(petals[index].offset)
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
        for petal in petals {
            for _ in 0..<2 {
                petal.particle.render(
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
