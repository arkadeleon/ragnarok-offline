//
//  EffectSpace.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/20.
//

import Foundation
import simd

/// Bridges between the unified Y-up world coordinate space (`1 GAT cell = 1.0`)
/// and the native Ragnarok client effect space (`1 GAT cell = 5.0`, Y-down, Z-inverted).
public enum EffectSpace: Sendable {
    public static let worldToEffectScale: Float = 5.0
    public static let effectToWorldScale: Float = 0.2

    /// Exact pi approximation used by the official client (`ClientAngles.cpp`).
    static let clientPi: Float = 3.141592

    // MARK: - Coordinate Conversions

    public static func toEffectPosition(_ world: SIMD3<Float>) -> SIMD3<Float> {
        [
            world.x * worldToEffectScale,
            -world.y * worldToEffectScale,
            -world.z * worldToEffectScale
        ]
    }

    public static func toWorldPosition(_ effect: SIMD3<Float>) -> SIMD3<Float> {
        [
            effect.x * effectToWorldScale,
            -effect.y * effectToWorldScale,
            -effect.z * effectToWorldScale
        ]
    }

    public static func toEffectVector(_ world: SIMD3<Float>) -> SIMD3<Float> {
        toEffectPosition(world)
    }

    public static func toWorldVector(_ effect: SIMD3<Float>) -> SIMD3<Float> {
        toWorldPosition(effect)
    }

    public static func toEffectHeight(_ worldY: Float) -> Float {
        -worldY * worldToEffectScale
    }

    public static func toWorldHeight(_ effectY: Float) -> Float {
        -effectY * effectToWorldScale
    }

    public static func toEffectDistance(_ worldDistance: Float) -> Float {
        worldDistance * worldToEffectScale
    }

    public static func toWorldDistance(_ effectDistance: Float) -> Float {
        effectDistance * effectToWorldScale
    }

    // MARK: - XZ Planar Geometry & Headings

    /// Computes the `0..<360` degree heading matching `atan2(dx, -dz)` used by `RagEffect` directional projectiles.
    static func heading(fromX x: Float, fromZ z: Float, toX targetX: Float, toZ targetZ: Float) -> Float {
        let deltaX = targetX - x
        let deltaZ = targetZ - z
        var angle = (atan2f(deltaX, -deltaZ) / clientPi) * 180.0
        if angle >= 360.0 {
            angle -= 360.0
        }
        if angle < 0.0 {
            angle += 360.0
        }
        return angle
    }

    static func heading(from: SIMD3<Float>, to: SIMD3<Float>) -> Float {
        heading(fromX: from.x, fromZ: from.z, toX: to.x, toZ: to.z)
    }

    static func distanceXZ(from: SIMD3<Float>, to: SIMD3<Float>) -> Float {
        let dx = to.x - from.x
        let dz = to.z - from.z
        return sqrtf(dz * dz + dx * dx)
    }

    /// Converts an effect-space XZ displacement into a `0..<360` degree angle matching `DirectionAngle(dx, dz)` (`atan2(dz, dx)`).
    static func directionAngle(dx: Float, dz: Float) -> Float {
        guard dx != 0 || dz != 0 else {
            return 0
        }
        var degrees = atan2f(dz, dx) / clientPi * 180.0
        if degrees < 0 {
            degrees += 360.0
        }
        return degrees
    }

    /// Mirrors `Get_Angle(dx, dy)` using `cosTable` lookup, returning an integer degree in `0...360`.
    static func angle(dx: Float, dy: Float) -> Int16 {
        let length = sqrtf(dx * dx + dy * dy)
        guard length > 0 else {
            return 0
        }

        let normalX = dx / length
        let normalY = dy / length

        for index in 0...180 {
            if normalX >= cosTable[index] {
                return normalY >= 0 ? Int16(index) : Int16(360 - index)
            }
        }

        return 180
    }

    // MARK: - 720-Step Half-Degree Trigonometric Tables (0...719, 0.5° per step)

    static let halfDegreeSinTable: [Float] = {
        (0..<720).map { index in
            let radians = (Float(index) * 0.5) / 180.0 * clientPi
            return sinf(radians)
        }
    }()

    static let halfDegreeCosTable: [Float] = {
        (0..<720).map { index in
            let radians = (Float(index) * 0.5) / 180.0 * clientPi
            return cosf(radians)
        }
    }()

    static func halfDegreeSine(_ halfDegrees: Int) -> Float {
        let wrapped = ((halfDegrees % 720) + 720) % 720
        return halfDegreeSinTable[wrapped]
    }

    static func halfDegreeCosine(_ halfDegrees: Int) -> Float {
        let wrapped = ((halfDegrees % 720) + 720) % 720
        return halfDegreeCosTable[wrapped]
    }

    // MARK: - ClientAngles.cpp 722-Entry Integer-Degree Trigonometric Tables

    /// Mirrors `g_radTable[722]` from `ClientAngles.cpp`:
    /// indices `0...360` hold positive angles in radians; `361...721` hold their negations.
    static let radTable: [Float] = {
        var table = [Float](repeating: 0, count: 722)
        for index in 0...360 {
            let angle = Float(index) / 180.0 * clientPi
            table[index] = angle
            table[index + 361] = -angle
        }
        return table
    }()

    /// Mirrors `g_sinTable[722]` from `ClientAngles.cpp`.
    static let sinTable: [Float] = {
        var table = [Float](repeating: 0, count: 722)
        for index in 0...360 {
            let value = sinf(radTable[index])
            table[index] = value
            table[index + 361] = -value
        }
        return table
    }()

    /// Mirrors `g_cosTable[722]` from `ClientAngles.cpp`.
    static let cosTable: [Float] = {
        var table = [Float](repeating: 0, count: 722)
        for index in 0...360 {
            let value = cosf(radTable[index])
            table[index] = value
            table[index + 361] = value
        }
        return table
    }()

    @inline(__always)
    private static func wrapClientDegrees(_ degrees: Int) -> Int {
        if degrees > 360 || degrees < -360 {
            return degrees % 360
        }
        return degrees
    }

    /// Mirrors `GetRadian(int degrees)` from `ClientAngles.cpp`, preserving negative index lookup.
    static func radian(degrees: Int) -> Float {
        let wrapped = wrapClientDegrees(degrees)
        if wrapped < 0 {
            return radTable[361 - wrapped]
        }
        return radTable[wrapped]
    }

    /// Mirrors `ClientSine(int degrees)` from `ClientAngles.cpp`, preserving negative index lookup.
    static func sine(degrees: Int) -> Float {
        let wrapped = wrapClientDegrees(degrees)
        if wrapped < 0 {
            return sinTable[361 - wrapped]
        }
        return sinTable[wrapped]
    }

    /// Mirrors `ClientCosine(int degrees)` from `ClientAngles.cpp`, preserving negative index lookup.
    static func cosine(degrees: Int) -> Float {
        let wrapped = wrapClientDegrees(degrees)
        if wrapped < 0 {
            return cosTable[361 - wrapped]
        }
        return cosTable[wrapped]
    }

    // MARK: - Affine & Rotation Matrices (X -> Y -> Z order)

    /// Column-vector matrix equivalent of `matrix::MakeXRotation(radians)` in `AffineMatrix.cpp`.
    static func rotationX(radians: Float) -> simd_float4x4 {
        let c = cosf(radians)
        let s = sinf(radians)
        return simd_float4x4(columns: (
            [1, 0, 0, 0],
            [0, c, s, 0],
            [0, -s, c, 0],
            [0, 0, 0, 1]
        ))
    }

    /// Column-vector matrix equivalent of `matrix::MakeYRotation(radians)` in `AffineMatrix.cpp`.
    static func rotationY(radians: Float) -> simd_float4x4 {
        let c = cosf(radians)
        let s = sinf(radians)
        return simd_float4x4(columns: (
            [c, 0, -s, 0],
            [0, 1, 0, 0],
            [s, 0, c, 0],
            [0, 0, 0, 1]
        ))
    }

    /// Column-vector matrix equivalent of `matrix::MakeZRotation(radians)` in `AffineMatrix.cpp`.
    static func rotationZ(radians: Float) -> simd_float4x4 {
        let c = cosf(radians)
        let s = sinf(radians)
        return simd_float4x4(columns: (
            [c, s, 0, 0],
            [-s, c, 0, 0],
            [0, 0, 1, 0],
            [0, 0, 0, 1]
        ))
    }

    /// Rotation matrix around an arbitrary axis by `radians`.
    static func rotation(axis: SIMD3<Float>, radians: Float) -> simd_float4x4 {
        let len = simd_length(axis)
        guard len > 1e-6 else {
            return matrix_identity_float4x4
        }
        let u = axis / len
        let c = cosf(radians)
        let s = sinf(radians)
        let t = 1.0 - c
        return simd_float4x4(
            [t * u.x * u.x + c, t * u.x * u.y + s * u.z, t * u.x * u.z - s * u.y, 0],
            [t * u.x * u.y - s * u.z, t * u.y * u.y + c, t * u.y * u.z + s * u.x, 0],
            [t * u.x * u.z + s * u.y, t * u.y * u.z - s * u.x, t * u.z * u.z + c, 0],
            [0, 0, 0, 1]
        )
    }

    /// Applies rotations in the client's X -> Y -> Z order (`v' = Rz * Ry * Rx * v`,
    /// matching row-vector `v' = v * Rx_row * Ry_row * Rz_row`).
    static func eulerRotationMatrix(x: Float, y: Float, z: Float) -> simd_float4x4 {
        rotationZ(radians: z) * rotationY(radians: y) * rotationX(radians: x)
    }

    /// Convenience overload taking integer degrees resolved through `radian(degrees:)`.
    static func eulerRotationMatrix(degreesX: Int, degreesY: Int, degreesZ: Int) -> simd_float4x4 {
        eulerRotationMatrix(
            x: radian(degrees: degreesX),
            y: radian(degrees: degreesY),
            z: radian(degrees: degreesZ)
        )
    }

    static func makeScaleMatrix(_ sx: Float, _ sy: Float, _ sz: Float) -> simd_float4x4 {
        simd_float4x4(diagonal: [sx, sy, sz, 1])
    }

    static func makeTranslationMatrix(_ offset: SIMD3<Float>) -> simd_float4x4 {
        var matrix = matrix_identity_float4x4
        matrix.columns.3 = [offset.x, offset.y, offset.z, 1]
        return matrix
    }

    static func transformPoint(_ point: SIMD3<Float>, by matrix: simd_float4x4) -> SIMD3<Float> {
        let result = matrix * SIMD4<Float>(point.x, point.y, point.z, 1)
        return [result.x, result.y, result.z]
    }

    static func transformVector(_ vector: SIMD3<Float>, by matrix: simd_float4x4) -> SIMD3<Float> {
        let result = matrix * SIMD4<Float>(vector.x, vector.y, vector.z, 0)
        return [result.x, result.y, result.z]
    }

    // MARK: - Camera View Space & Perspective Helpers

    /// Transforms a camera-view-space offset into effect space (mathematically equivalent to
    /// `inverse * (view * origin + offset) - origin` since camera translation cancels out).
    static func viewOffsetToEffectOffset(
        _ viewOffset: SIMD3<Float>,
        cameraYawDegrees: Float,
        cameraPitchDegrees: Float
    ) -> SIMD3<Float> {
        let yawRadians = cameraYawDegrees / 180.0 * clientPi
        let pitchRadians = -cameraPitchDegrees / 180.0 * clientPi
        let rotation = rotationY(radians: yawRadians) * rotationX(radians: pitchRadians)
        return transformVector(viewOffset, by: rotation)
    }

    /// Transforms an effect-space displacement into camera-view space (`+X` right, `+Y` down on screen).
    static func effectDeltaToViewSpace(
        _ delta: SIMD3<Float>,
        cameraYawDegrees: Float,
        cameraPitchDegrees: Float
    ) -> SIMD3<Float> {
        let yawRadians = cameraYawDegrees / 180.0 * clientPi
        let pitchRadians = -cameraPitchDegrees / 180.0 * clientPi
        let rotation = rotationX(radians: -pitchRadians) * rotationY(radians: -yawRadians)
        return transformVector(delta, by: rotation)
    }

    /// Computes the `0...360` degree screen-plane angle from `from` to `to` given the camera orientation.
    static func screenAngle(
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
        let degrees = acosf(clamped) / clientPi * 180.0
        return viewDelta.y < 0 ? 360.0 - degrees : degrees
    }

    /// Mirrors `CRenderer::ScaleDistance(float distance)` (`(viewport.scaleX * rhw) / 7.0f`).
    static func scaleDistance(_ reciprocalDepth: Float, viewportScaleX: Float) -> Float {
        (viewportScaleX * reciprocalDepth) / 7.0
    }
}
