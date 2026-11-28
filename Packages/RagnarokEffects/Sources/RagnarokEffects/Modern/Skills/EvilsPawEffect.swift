//
//  EvilsPawEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Animated 20-frame billboard effect configurable by map effect scripts.
@MainActor
public final class EvilsPawEffect: ParticleEffect {
    public var offset: SIMD3<Float> = SIMD3<Float>(0, -40, 0)
    public var size: Int = 50
    public var frameDelay: Int = 5

    private var particle: Particle?
    private var textureIndex: Int = 0
    private var delayCounter: Int = 5

    private static let texturePaths: [String] = [
        "effect\\1-1.tga",
        "effect\\1-2.tga",
        "effect\\1-3.tga",
        "effect\\1-4.tga",
        "effect\\1-5.tga",
        "effect\\1-6.tga",
        "effect\\1-7.tga",
        "effect\\1-8.tga",
        "effect\\1-9.tga",
        "effect\\1-10.tga",
        "effect\\2-1.tga",
        "effect\\2-2.tga",
        "effect\\2-3.tga",
        "effect\\2-4.tga",
        "effect\\2-5.tga",
        "effect\\2-6.tga",
        "effect\\2-7.tga",
        "effect\\2-8.tga",
        "effect\\2-9.tga",
        "effect\\2-10.tga",
    ]

    public override func open(context: EffectTickContext) {
        let particle = Particle(position: position + offset)
        particle.effectID = effectID
        particle.columnIndex = 0
        particle.rowIndex = 0
        particle.groupIndex = 1
        particle.scale = Float(size)
        particle.setColor(255, 255, 255)
        particle.alpha = 255
        particle.sourceBlend = EffectBlendFactor.sourceAlpha.rawValue
        particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
        particle.setTexture(Self.texturePaths[0])
        self.particle = particle
        textureIndex = 0
        delayCounter = frameDelay
    }

    public override func close() {
        particle = nil
    }

    public override func resetParticles() {
        textureIndex = 0
        delayCounter = frameDelay
        guard let particle else {
            return
        }
        particle.scale = Float(size)
        particle.position = position + offset
        particle.setTexture(Self.texturePaths[0])
        particle.elapsedFrames = 0
    }

    public override func evaluateIsAlive() -> Bool {
        true
    }

    public override func onProcess(context: EffectTickContext) {
        guard let particle else {
            return
        }

        if delayCounter > 0 {
            delayCounter -= 1
        } else {
            delayCounter = frameDelay
            textureIndex = (textureIndex + 1) % Self.texturePaths.count
            particle.setTexture(Self.texturePaths[textureIndex])
        }

        particle.position = position + offset
        particle.scale = Float(size)

        let pitchRadians = context.world.cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        let rotX = EffectSpace.rotationX(radians: -pitchRadians)
        let rotZ = EffectSpace.rotationZ(radians: EffectSpace.clientPi)
        let scale = ParticleMath.makeScaleMatrix(particle.scale, particle.scale, 1.0)
        particle.transform = rotX * rotZ * scale
        particle.elapsedFrames += 1
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        guard let particle else {
            return
        }
        particle.render(
            into: &collector,
            world: world,
            assets: assets,
            usesTransformDirectly: false,
            depthTest: true
        )
    }
}
