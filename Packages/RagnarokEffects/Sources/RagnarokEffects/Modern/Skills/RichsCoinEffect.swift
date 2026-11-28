//
//  RichsCoinEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Orbiting Rebellion coins with additional glow halos when `coinCount > 5` (`ef_rl_b_trap`).
@MainActor
public final class RichsCoinEffect: ParticleEffect {
    public var coinCount: Int = 0

    private var coins: [Particle] = []
    private var lights: [Particle] = []

    public override func open(context: EffectTickContext) {
        rebuildParticles()
    }

    public override func close() {
        coins.removeAll()
        lights.removeAll()
    }

    public func setCoinCount(_ count: Int) {
        guard coinCount != count else {
            return
        }
        coinCount = count
        rebuildParticles()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let cameraYaw = context.world.cameraYawDegrees

        for particle in coins {
            particle.animationParameter += 0.015
            let angle = particle.animationParameter
            particle.position = SIMD3<Float>(
                position.x + sinf(angle) * 7.0,
                position.y - 10.0,
                position.z + cosf(angle) * 7.0
            )

            var degrees = angle / EffectSpace.clientPi * 180.0 - cameraYaw
            if degrees > 360.0 {
                degrees = Float(Int(degrees) % 360)
            }
            while degrees < 0.0 {
                degrees += 360.0
            }

            let frameIndex = Int(degrees / 36.0)
            particle.setTexture("effect\\rl_richs_coin_b\\rcoin\(frameIndex % 5 + 1).bmp")
            particle.elapsedFrames += 1
        }

        for light in lights {
            light.animationParameter += 0.015
            let angle = light.animationParameter
            light.position = SIMD3<Float>(
                position.x + sinf(angle) * 7.0,
                position.y - 10.0,
                position.z + cosf(angle) * 7.0
            )
            light.elapsedFrames += 1
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for particle in coins {
            particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false
            )
        }
        for light in lights {
            light.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false
            )
        }
    }

    private func rebuildParticles() {
        coins.removeAll()
        lights.removeAll()
        guard coinCount > 0 else {
            return
        }

        let visibleCoins = min(coinCount, 5)
        for index in 0..<visibleCoins {
            let particle = Particle(position: position)
            particle.setTexture("effect\\rl_richs_coin_b\\rcoin1.bmp")
            particle.animationParameter = Float((360 / visibleCoins) * index) / 180.0 * EffectSpace.clientPi - 10.0
            coins.append(particle)
        }

        if coinCount > 5 {
            let lightCount = coinCount - 5
            for index in 0..<lightCount {
                let light = Particle(position: position)
                light.setTexture("effect\\rl_richs_coin_b\\light.bmp")
                light.animationParameter = Float(index * 72) / 180.0 * EffectSpace.clientPi - 10.0
                light.scale = 1.5
                light.transform = ParticleMath.makeScaleMatrix(1.5, 1.5, 1.0)
                light.alpha = 70
                lights.append(light)
            }
        }
    }
}
