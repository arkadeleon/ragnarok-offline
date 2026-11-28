//
//  ParticleMath.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/27.
//

import Foundation
import simd

/// Math and random helpers shared by modern particle effects.
public enum ParticleMath {
    /// Generates a random float in `[minValue, maxValue]` quantized to 0.1 steps.
    public static func randomRange(_ minValue: Float, _ maxValue: Float) -> Float {
        let low = min(minValue, maxValue)
        let high = max(minValue, maxValue)
        let steps = Int(((high - low) * 10.0).rounded(.towardZero))
        guard steps > 0 else {
            return low
        }
        let sample = Int.random(in: 0..<steps)
        return low + Float(sample) * 0.1
    }

    /// Generates a random point on a horizontal disc centered at `center` with the given `radius`.
    public static func randomDiscPoint(center: SIMD3<Float>, radius: Float) -> SIMD3<Float> {
        let angle = Float.random(in: 0..<(2.0 * EffectSpace.clientPi))
        let distance = Float.random(in: 0...max(0, radius))
        return SIMD3<Float>(
            center.x + cosf(angle) * distance,
            center.y,
            center.z + sinf(angle) * distance
        )
    }

    @inlinable
    public static func makeScaleMatrix(_ sx: Float, _ sy: Float, _ sz: Float) -> simd_float4x4 {
        simd_float4x4(diagonal: SIMD4<Float>(sx, sy, sz, 1))
    }

    @inlinable
    public static func makeTranslationMatrix(_ offset: SIMD3<Float>) -> simd_float4x4 {
        var matrix = matrix_identity_float4x4
        matrix.columns.3 = SIMD4<Float>(offset.x, offset.y, offset.z, 1)
        return matrix
    }

    /// Converts an effect-space XZ displacement into a `0..<360` degree heading matching `DirectionAngle(dx, dz)`.
    public static func directionAngle(dx: Float, dz: Float) -> Float {
        guard dx != 0 || dz != 0 else {
            return 0
        }
        var degrees = atan2f(dz, dx) / EffectSpace.clientPi * 180.0
        if degrees < 0 {
            degrees += 360.0
        }
        return degrees
    }

    /// Transforms a camera-view-space offset into effect space (mathematically equivalent to
    /// `inverse * (view * origin + offset) - origin` since camera translation cancels out).
    public static func viewOffsetToEffectOffset(
        _ viewOffset: SIMD3<Float>,
        cameraYawDegrees: Float,
        cameraPitchDegrees: Float
    ) -> SIMD3<Float> {
        let yawRadians = cameraYawDegrees / 180.0 * EffectSpace.clientPi
        let pitchRadians = -cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        let rotation = EffectSpace.rotationY(radians: yawRadians) * EffectSpace.rotationX(radians: pitchRadians)
        return EffectSpace.transformVector(viewOffset, by: rotation)
    }

    /// Transforms an effect-space displacement into camera-view space (`+X` right, `+Y` down on screen).
    public static func effectDeltaToViewSpace(
        _ delta: SIMD3<Float>,
        cameraYawDegrees: Float,
        cameraPitchDegrees: Float
    ) -> SIMD3<Float> {
        let yawRadians = cameraYawDegrees / 180.0 * EffectSpace.clientPi
        let pitchRadians = -cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        let rotation = EffectSpace.rotationX(radians: -pitchRadians) * EffectSpace.rotationY(radians: -yawRadians)
        return EffectSpace.transformVector(delta, by: rotation)
    }

    /// Computes the `0...360` degree screen-plane angle from `from` to `to` given the camera orientation.
    public static func screenAngle(
        from: SIMD3<Float>,
        to: SIMD3<Float>,
        cameraYawDegrees: Float,
        cameraPitchDegrees: Float
    ) -> Float {
        let viewDelta = effectDeltaToViewSpace(
            to - from,
            cameraYawDegrees: cameraYawDegrees,
            cameraPitchDegrees: cameraPitchDegrees
        )
        let length = hypotf(viewDelta.x, viewDelta.y)
        guard length > 0 else {
            return 0
        }
        let clamped = min(max(viewDelta.x / length, -1.0), 1.0)
        let degrees = acosf(clamped) / EffectSpace.clientPi * 180.0
        return viewDelta.y < 0 ? 360.0 - degrees : degrees
    }
}
