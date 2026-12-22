//
//  RSMModelInstance.swift
//  RagnarokRenderAssets
//
//  Created by Leon Li on 2026/12/21.
//

import RagnarokCore
import simd

public struct RSMModelInstance: Sendable {
    public static let identity = RSMModelInstance(position: .zero, rotation: .zero, scale: .one)

    public var position: SIMD3<Float>
    public var rotation: SIMD3<Float>
    public var scale: SIMD3<Float>
    public var worldTransform: simd_float4x4
    public var playbackMode: RSMModelPlaybackMode
    public var animationSpeed: Float

    public var isReversed: Bool {
        var reversed = scale.x < 0
        if scale.y < 0 {
            reversed.toggle()
        }
        if scale.z < 0 {
            reversed.toggle()
        }
        return reversed
    }

    public var matrix: simd_float4x4 {
        var matrix = worldTransform
        matrix = matrix_translate(matrix, [position[0], position[1], position[2]])
        matrix = matrix_rotate(matrix, radians(rotation[2]), [0, 0, 1])
        matrix = matrix_rotate(matrix, radians(rotation[0]), [1, 0, 0])
        matrix = matrix_rotate(matrix, radians(rotation[1]), [0, 1, 0])
        matrix = matrix_scale(matrix, scale)
        return matrix
    }

    public init(
        position: SIMD3<Float>,
        rotation: SIMD3<Float>,
        scale: SIMD3<Float>,
        worldTransform: simd_float4x4 = matrix_identity_float4x4,
        playbackMode: RSMModelPlaybackMode = .loop,
        animationSpeed: Float = 1
    ) {
        self.position = position
        self.rotation = rotation
        self.scale = scale
        self.worldTransform = worldTransform
        self.playbackMode = playbackMode
        self.animationSpeed = animationSpeed
    }
}
