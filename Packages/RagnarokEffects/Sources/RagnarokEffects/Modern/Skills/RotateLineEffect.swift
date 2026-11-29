//
//  RotateLineEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Swirling 4-ring cloud ribbon vortex (`ef_rotate_line_gray`, `ef_rotate_line_blue`).
@MainActor
public final class RotateLineEffect: ParticleEffect {
    private var rings: [RotatingCloudRing] = []

    public override func open(context: EffectTickContext) {
        rings.removeAll()
        let isBlue = (effectID == .ef_rotate_line_blue)
        let startAngles = [0, 90, 180, 270]

        for (ringIndex, startAngle) in startAngles.enumerated() {
            var ring = RotatingCloudRing(
                angleDegrees: Float(startAngle),
                tiltDegrees: Float(Int.random(in: 0..<21) + 80),
                spreadDegrees: 30.0,
                scale: Float(7 - ringIndex) + (isBlue ? 3.0 : 0.0),
                height: Float(28 - ringIndex * 5),
                ribbonHeight: 3.0,
                alpha: 50,
                red: isBlue ? 100 : 50,
                green: isBlue ? 100 : 50,
                blue: isBlue ? 255 : 50,
                destinationBlend: isBlue ? EffectBlendFactor.one.rawValue : EffectBlendFactor.oneMinusSourceAlpha.rawValue
            )
            ring.elapsedFrames = 0
            rings.append(ring)
        }
    }

    public override func close() {
        rings.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    public override func onProcess(context: EffectTickContext) {
        for index in rings.indices {
            rings[index].advance()
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for ring in rings {
            ring.render(
                at: position,
                into: &collector,
                world: world,
                assets: assets
            )
        }
    }
}
