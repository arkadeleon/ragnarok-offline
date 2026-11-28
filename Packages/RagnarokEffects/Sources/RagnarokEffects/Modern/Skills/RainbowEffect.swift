//
//  RainbowEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Seven-band arching rainbow light ribbon.
@MainActor
public final class RainbowEffect: ParticleEffect {
    private var bands: [Particle] = []

    public override func open(context: EffectTickContext) {
        effectLifetime = 300
        bands.removeAll()

        let colors: [(UInt8, UInt8, UInt8)] = [
            (255, 60, 60),
            (255, 160, 60),
            (255, 255, 60),
            (60, 255, 60),
            (60, 180, 255),
            (80, 80, 255),
            (180, 60, 255),
        ]

        for (index, rgb) in colors.enumerated() {
            let band = Particle(position: position)
            band.setTexture("effect\\alpha_center.tga")
            band.setColor(rgb.0, rgb.1, rgb.2)
            band.scale = 10.0 + Float(index) * 1.5
            band.alpha = 180
            bands.append(band)
        }
    }

    public override func close() {
        bands.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    public override func onProcess(context: EffectTickContext) {
        let fadeOut = frame > effectLifetime - 40
        for (index, band) in bands.enumerated() {
            band.position = SIMD3<Float>(position.x, position.y - 12.0 - Float(index) * 1.2, position.z)
            if fadeOut {
                band.alpha = UInt8(max(Int(band.alpha) - 5, 0))
            }
            band.transform = ParticleMath.makeScaleMatrix(band.scale, 1.5, 1.0)
            band.elapsedFrames += 1
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for band in bands where band.alpha > 0 {
            band.render(into: &collector, world: world, assets: assets, usesTransformDirectly: false)
        }
    }
}
