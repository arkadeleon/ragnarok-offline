//
//  CommonFloorEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Dual rotating ground circle floor effect (e.g. Ranger Unlimit).
@MainActor
public final class CommonFloorEffect: ParticleEffect {
    private struct FloorLayer {
        let particle: Particle
        var angle: Float
        var angularSpeed: Float
        var phase: Int
    }

    private var layers: [FloorLayer] = []
    private var needsResetOnOpen: Bool = false

    public func setColor(_ red: UInt8, _ green: UInt8, _ blue: UInt8) {
        for layer in layers {
            layer.particle.setColor(red, green, blue)
        }
    }

    public func setParticleTexture(_ texturePath: String) {
        for layer in layers {
            layer.particle.setTexture(texturePath)
        }
    }

    public override func open(context: EffectTickContext) {
        for index in 0..<2 {
            let initialAngle = index * 180
            let particle = Particle(position: position)
            particle.setTexture("effect\\ra_unlimit.tga")
            particle.effectID = effectID
            particle.columnIndex = index
            particle.rowIndex = 0
            particle.groupIndex = 1
            particle.alpha = 90
            particle.scale = 15.0
            particle.sourceBlend = EffectBlendFactor.sourceAlpha.rawValue
            particle.destinationBlend = EffectBlendFactor.one.rawValue

            layers.append(
                FloorLayer(
                    particle: particle,
                    angle: Float(initialAngle),
                    angularSpeed: 6.0,
                    phase: initialAngle
                )
            )
        }
        if needsResetOnOpen {
            needsResetOnOpen = false
            resetParticles()
        }
    }

    public override func close() {
        layers.removeAll()
    }

    public override func resetParticles() {
        guard !layers.isEmpty else {
            needsResetOnOpen = true
            return
        }
        for index in layers.indices {
            let particle = layers[index].particle
            particle.position = position
            particle.scale = scaleParameter
            layers[index].angle = Float(baseAngle)
            layers[index].phase = Int(Float(particle.rowIndex) * rotationParameter)
            particle.alpha = UInt8(clamping: Int(baseAlpha))
            particle.sourceBlend = EffectBlendFactor.sourceAlpha.rawValue
            particle.destinationBlend = EffectBlendFactor.one.rawValue
            particle.localVertices = (
                SIMD3<Float>(-1, 1, 1),
                SIMD3<Float>(1, 1, 1),
                SIMD3<Float>(-1, -1, 1),
                SIMD3<Float>(1, -1, 1)
            )
            particle.elapsedFrames = 0
        }
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let rotX = EffectSpace.rotationX(radians: 90.0 / 180.0 * EffectSpace.clientPi)

        for index in layers.indices {
            let particle = layers[index].particle
            particle.position = position

            var angle = Int(layers[index].angle + layers[index].angularSpeed)
            if angle >= 360 {
                angle -= 360
            } else if angle < 0 {
                angle += 360
            }
            layers[index].angle = Float(angle)

            let rotZ = EffectSpace.rotationZ(radians: Float(angle) / 180.0 * EffectSpace.clientPi)
            let scale = ParticleMath.makeScaleMatrix(particle.scale, particle.scale, 1.0)
            particle.transform = rotX * rotZ * scale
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
        for layer in layers {
            layer.particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false,
                depthTest: true
            )
        }
    }
}
