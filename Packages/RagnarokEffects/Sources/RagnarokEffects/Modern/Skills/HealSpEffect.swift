//
//  HealSpEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Rising blue SP recovery column and sparkle sprites.
@MainActor
public final class HealSpEffect: ParticleEffect {
    private var column: Particle?
    private var sparkles: [SpriteParticle] = []

    public override func open(context: EffectTickContext) {
        effectLifetime = 100
        sparkles.removeAll()

        let beam = Particle(position: position)
        beam.setTexture("effect\\alpha_down.tga")
        beam.setColor(80, 140, 255)
        beam.scale = 6.0
        beam.alpha = 200
        column = beam

        let sprPath = K2L("이팩트\\particle2.spr")
        let actPath = K2L("이팩트\\particle2.act")
        for _ in 0..<8 {
            let spot = ParticleMath.randomDiscPoint(center: position, radius: 5.0)
            let sparkle = SpriteParticle(position: spot)
            sparkle.setSprite(sprPath)
            sparkle.setAction(actPath)
            sparkle.alpha = 220
            sparkles.append(sparkle)
        }
    }

    public override func close() {
        column = nil
        sparkles.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    public override func onProcess(context: EffectTickContext) {
        if let column {
            column.position = SIMD3<Float>(position.x, position.y - 10.0, position.z)
            column.alpha = UInt8(max(Int(column.alpha) - 2, 0))
            column.transform = ParticleMath.makeScaleMatrix(column.scale, 14.0, 1.0)
            column.elapsedFrames += 1
        }

        for sparkle in sparkles {
            sparkle.position.y -= 0.35
            sparkle.alpha = UInt8(max(Int(sparkle.alpha) - 3, 0))
            sparkle.elapsedFrames += 1
            sparkle.advanceFrame(assets: context.assets)
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        if let column, column.alpha > 0 {
            column.render(into: &collector, world: world, assets: assets, usesTransformDirectly: false)
        }
        for sparkle in sparkles where sparkle.alpha > 0 {
            sparkle.render(into: &collector, assets: assets)
        }
    }
}
