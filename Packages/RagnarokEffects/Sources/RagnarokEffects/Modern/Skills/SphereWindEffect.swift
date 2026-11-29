//
//  SphereWindEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import Metal
import RagnarokRendering
import simd

/// Spherical multi-band swirling wind ribbons around an actor.
@MainActor
public final class SphereWindEffect: ParticleEffect {
    private var bands: [SphereWindBand] = []
    private var texturePath: String = "effect\\blue_ivy.bmp"
    private var tintColor: (UInt8, UInt8, UInt8) = (100, 100, 255)

    public override func open(context: EffectTickContext) {
        bands.removeAll()
        if effectID.rawValue == 394 {
            texturePath = "effect\\fire_ivy.bmp"
            tintColor = (255, 100, 100)
        } else {
            texturePath = "effect\\blue_ivy.bmp"
            tintColor = (100, 100, 255)
        }

        let startAngles = [0, 9, 18, 27, 36]
        for startAngle in startAngles {
            for ringIndex in 0..<4 {
                let band = SphereWindBand(
                    angleDegrees: Float((startAngle + ringIndex * 90) % 360),
                    tiltDegrees: Float(ringIndex * 45 + startAngle),
                    scale: 14.0,
                    yOffset: -14.0,
                    ribbonRadius: Float(Int.random(in: 0..<11)) * 0.2 + 4.0,
                    spreadDegrees: Float(Int.random(in: 0..<91) + 180),
                    spinSpeed: Float(Int.random(in: 0..<4) + 3),
                    alpha: 100,
                    elapsedFrames: 0
                )
                bands.append(band)
            }
        }
    }

    public override func close() {
        bands.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        for index in bands.indices {
            bands[index].angleDegrees = (bands[index].angleDegrees + bands[index].spinSpeed).truncatingRemainder(dividingBy: 360.0)
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        let texture = assets?.texture(atPath: texturePath)
        if assets != nil && texture == nil {
            return
        }
        for band in bands {
            band.render(
                at: position,
                texture: texture,
                tint: tintColor,
                into: &collector,
                world: world
            )
        }
    }
}
