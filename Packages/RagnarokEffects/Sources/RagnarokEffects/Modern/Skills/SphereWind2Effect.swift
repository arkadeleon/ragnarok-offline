//
//  SphereWind2Effect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import Metal
import RagnarokRendering
import simd

/// Expanding pink spherical wind ribbon burst with fade-in and fade-out.
@MainActor
public final class SphereWind2Effect: ParticleEffect {
    private var bands: [SphereWindBand] = []

    public override func open(context: EffectTickContext) {
        effectLifetime = 200
        bands.removeAll()
        events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\EF_Blessing.wav"))

        let startAngles = [0, 9, 18, 27, 36]
        for startAngle in startAngles {
            for ringIndex in 0..<4 {
                let band = SphereWindBand(
                    angleDegrees: Float((startAngle + ringIndex * 90) % 360),
                    tiltDegrees: Float(ringIndex * 45 + startAngle),
                    scale: 5.0,
                    yOffset: -10.0,
                    ribbonRadius: Float(Int.random(in: 0..<11)) * 0.2 + 2.0,
                    spreadDegrees: Float(Int.random(in: 0..<91) + 180),
                    spinSpeed: Float(Int.random(in: 0..<4) + 3),
                    alpha: 0,
                    elapsedFrames: -Int.random(in: 0..<20)
                )
                bands.append(band)
            }
        }
    }

    public override func close() {
        bands.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    public override func onProcess(context: EffectTickContext) {
        for index in bands.indices {
            bands[index].elapsedFrames += 1
            guard bands[index].elapsedFrames >= 0 else {
                continue
            }
            bands[index].scale *= 1.01
            bands[index].angleDegrees = (bands[index].angleDegrees + 1.0).truncatingRemainder(dividingBy: 360.0)
            if bands[index].elapsedFrames <= 25 {
                bands[index].alpha = min(bands[index].alpha + 2, 255)
            } else if bands[index].elapsedFrames > 70 {
                bands[index].alpha = max(bands[index].alpha - 2, 0)
            }
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        let texture = assets?.texture(atPath: "effect\\fire_ivy.bmp")
        if assets != nil && texture == nil {
            return
        }
        for band in bands where band.elapsedFrames >= 0 && band.alpha > 0 {
            band.render(
                at: position,
                texture: texture,
                tint: (255, 89, 182),
                into: &collector,
                world: world
            )
        }
    }
}
