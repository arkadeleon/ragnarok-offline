//
//  SoulUnityEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Floating overhead Soul Unity emblem billboard (`ef_soul_unity`).
@MainActor
public final class SoulUnityEffect: ParticleEffect {
    public var isRiding: Bool = false
    private var particle: Particle?

    public override func open(context: EffectTickContext) {
        let quad = Particle(position: position)
        quad.setTexture("effect\\soul_unity\\soul_unity.bmp")
        quad.effectID = effectID
        quad.columnIndex = 1
        quad.rowIndex = 0
        quad.groupIndex = 1
        quad.scale = 2.5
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

        let offset = SIMD3<Float>(0, isRiding ? -20.0 : -15.0, 0)
        let pitchRadians = context.world.cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        let yawRadians = context.world.cameraYawDegrees / 180.0 * EffectSpace.clientPi
        let billboard = EffectSpace.rotationY(radians: yawRadians) * EffectSpace.rotationX(radians: pitchRadians)
        let rotatedOffset = EffectSpace.transformVector(offset, by: billboard)
        let worldPos = position + rotatedOffset

        let scaleMatrix = ParticleMath.makeScaleMatrix(particle.scale, particle.scale, 1.0)
        let translation = ParticleMath.makeTranslationMatrix(worldPos)
        particle.position = worldPos
        particle.transform = translation * billboard * scaleMatrix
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
            usesTransformDirectly: true,
            uvTop: 1.0,
            uvBottom: 0.0
        )
    }
}
