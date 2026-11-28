//
//  StarEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Twinkling orbiting star sprites around an actor.
@MainActor
public final class StarEffect: ParticleEffect {
    private var stars: [Particle] = []

    public override func open(context: EffectTickContext) {
        stars.removeAll()
        for index in 0..<8 {
            let star = Particle(position: position)
            star.setTexture(String(format: "effect\\star%02d.bmp", (index % 4) + 1))
            star.scale = 2.0
            star.alpha = 220
            star.angleY = Float(index * 45)
            stars.append(star)
        }
    }

    public override func close() {
        stars.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let pitchRadians = context.world.cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        let rotX = EffectSpace.rotationX(radians: pitchRadians)
        for star in stars {
            star.angleY = (star.angleY + 3.0).truncatingRemainder(dividingBy: 360.0)
            let radians = star.angleY / 180.0 * EffectSpace.clientPi
            star.position = SIMD3<Float>(
                position.x + cosf(radians) * 9.0,
                position.y - 12.0,
                position.z + sinf(radians) * 9.0
            )
            star.transform = rotX * ParticleMath.makeScaleMatrix(star.scale, star.scale, 1.0)
            star.elapsedFrames += 1
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for star in stars {
            star.render(into: &collector, world: world, assets: assets, usesTransformDirectly: false)
        }
    }
}
