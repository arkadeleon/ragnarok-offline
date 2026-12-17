//
//  ParticleMath.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/27.
//

import Foundation
import simd

/// Random sampling helpers shared by particle effects.
enum ParticleMath {
    /// Generates a random float in `[minValue, maxValue]` quantized to 0.1 steps.
    static func randomRange(_ minValue: Float, _ maxValue: Float) -> Float {
        let low = min(minValue, maxValue)
        let high = max(minValue, maxValue)
        let steps = Int(((high - low) * 10.0).rounded(.towardZero))
        guard steps > 0 else {
            return low
        }
        let sample = Int.random(in: 0...steps)
        return low + Float(sample) * 0.1
    }

    /// Generates a random point uniformly distributed on a horizontal disc centered at `center`.
    static func randomDiscPoint(center: SIMD3<Float>, radius: Float) -> SIMD3<Float> {
        let angle = Float.random(in: 0..<(2.0 * EffectSpace.clientPi))
        let distance = sqrtf(Float.random(in: 0...1)) * max(0, radius)
        return [
            center.x + cosf(angle) * distance,
            center.y,
            center.z + sinf(angle) * distance
        ]
    }
}
