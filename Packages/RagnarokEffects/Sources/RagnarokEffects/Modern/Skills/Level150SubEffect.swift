//
//  Level150SubEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Secondary expanding shock rings accompanying high-level auras (`ef_level150_sub` .. `ef_level4th_sub`).
@MainActor
public final class Level150SubEffect: ParticleEffect {
    private struct RingState {
        let particle: Particle
        var angle: Float
        var size: Float
        let height: Float
        var alphaValue: Int
    }

    private var rings: [RingState] = []

    public func setDestinationBlend(_ blend: Int32) {
        guard blend != -1 else {
            return
        }
        for ring in rings {
            ring.particle.destinationBlend = blend
        }
    }

    public func setColor(_ red: UInt8, _ green: UInt8, _ blue: UInt8) {
        for ring in rings {
            ring.particle.setColor(red, green, blue)
        }
    }

    public override func open(context: EffectTickContext) {
        let palette: [(UInt8, UInt8, UInt8)] = [
            (105, 105, 255), (5, 5, 255), (55, 55, 255), (155, 155, 255),
            (255, 255, 105), (255, 255, 5), (255, 255, 55), (255, 255, 155),
            (255, 105, 105), (255, 5, 5), (255, 55, 55), (255, 155, 155),
        ]

        for ring in 0..<4 {
            for index in 0..<2 {
                let particle = Particle(position: position)
                particle.setTexture("effect\\emp shock.tga")
                particle.alpha = 200
                particle.effectID = effectID
                particle.columnIndex = index
                particle.rowIndex = ring
                particle.groupIndex = 1
                particle.elapsedFrames = -20 * ring

                switch effectID {
                case .ef_level150_sub:
                    let c = palette[ring]
                    particle.setColor(c.0, c.1, c.2)
                case .ef_level160_sub:
                    let c = palette[ring + 4]
                    particle.setColor(c.0, c.1, c.2)
                case .ef_level185_sub:
                    let c = palette[ring + 8]
                    particle.setColor(c.0, c.1, c.2)
                case .ef_level4th_sub:
                    particle.setColor(255, 155, 0)
                default:
                    break
                }

                rings.append(RingState(
                    particle: particle,
                    angle: Float(Int.random(in: 0..<360)),
                    size: 10.0,
                    height: 10.0,
                    alphaValue: 200
                ))
            }
        }
    }

    public override func close() {
        rings.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let yawDegrees = Int(context.world.cameraYawDegrees)

        for index in rings.indices {
            let particle = rings[index].particle
            particle.position = position

            if particle.elapsedFrames > 0 {
                var size = rings[index].size * 1.02
                if size > 20.0 {
                    var alpha = rings[index].alphaValue - 3
                    if alpha <= 0 {
                        alpha = 200
                        size = 10.0
                        rings[index].angle = Float(Int.random(in: 0..<360))
                    }
                    rings[index].alphaValue = alpha
                    particle.alpha = UInt8(clamping: alpha)
                }
                rings[index].size = size

                let angleDegrees = Int(rings[index].angle)
                let rotY = EffectSpace.rotationY(
                    radians: (Float(angleDegrees) - Float(yawDegrees)) / 180.0 * EffectSpace.clientPi
                )
                let scaling = ParticleMath.makeScaleMatrix(size * 0.5, size * 0.5, 1.0)
                let translation = ParticleMath.makeTranslationMatrix(SIMD3<Float>(0, -rings[index].height, 0))
                particle.transform = translation * rotY * scaling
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
        for ring in rings where ring.particle.elapsedFrames > 1 {
            ring.particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false,
                depthTest: true
            )
        }
    }
}
