//
//  BindTrapEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Ground-aligned trap marker quad scaled by trap tier (`ef_bind_trap1`, `ef_bind_trap2`, `ef_bind_trap3`).
@MainActor
public final class BindTrapEffect: ParticleEffect {
    private var particle: Particle?

    public override func open(context: EffectTickContext) {
        effectLifetime = 8000

        let tierIndex: Float
        switch effectID {
        case .ef_bind_trap1:
            tierIndex = 0.0
        case .ef_bind_trap2:
            tierIndex = 1.0
        case .ef_bind_trap3:
            tierIndex = 2.0
        default:
            tierIndex = 0.0
        }

        let quad = Particle(position: position)
        quad.setTexture("effect\\hero_011.tga")
        quad.scale = tierIndex * 6.0 + 9.0
        quad.alpha = 255
        quad.sourceBlend = EffectBlendFactor.sourceAlpha.rawValue
        quad.destinationBlend = EffectBlendFactor.one.rawValue
        particle = quad
    }

    public override func close() {
        particle = nil
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        guard let particle else {
            return
        }
        particle.position = position

        let yawRadians = -(context.world.cameraYawDegrees / 180.0 * EffectSpace.clientPi)
        let rotY = EffectSpace.rotationY(radians: yawRadians)
        let rotX = EffectSpace.rotationX(radians: EffectSpace.clientPi * 0.5)
        let scaleMatrix = ParticleMath.makeScaleMatrix(particle.scale, particle.scale, 1.0)
        let offsetMatrix = ParticleMath.makeTranslationMatrix(SIMD3<Float>(0, -0.5, 0))
        particle.transform = offsetMatrix * rotY * rotX * scaleMatrix
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        particle?.render(
            into: &collector,
            world: world,
            assets: assets,
            usesTransformDirectly: false
        )
    }
}
