//
//  RSMModelNode.swift
//  RagnarokRenderAssets
//
//  Created by Leon Li on 2026/6/3.
//

import RagnarokCore
import simd

public struct RSMModelVertex: Sendable {
    public var position: SIMD3<Float>
    public var normal: SIMD3<Float>
    public var textureCoordinate: SIMD2<Float>
    public var alpha: Float
    public var shadeFactor: Float
}

public struct RSMModelMesh: Sendable {
    public var textureIndex: Int
    public var textureName: String
    public var isTwoSided: Bool
    public var vertices: [RSMModelVertex]
}

public struct RSMModelNodeTransform: Sendable {
    public static let identity = RSMModelNodeTransform(
        position: .zero,
        rotation: simd_quatf(ix: 0, iy: 0, iz: 0, r: 1),
        scale: .one
    )

    public var position: SIMD3<Float>
    public var rotation: simd_quatf
    public var scale: SIMD3<Float>

    public var matrix: simd_float4x4 {
        var transform = matrix_identity_float4x4
        transform = matrix_translate(transform, position)
        transform *= simd_float4x4(rotation)
        transform = matrix_scale(transform, scale)
        return transform
    }
}

public struct RSMModelNode: Sendable {
    public var index: Int
    public var parentIndex: Int?
    public var name: String

    /// Resource base local transform relative to parent (or model root).
    public var localMatrix: simd_float4x4
    /// Frame-0 evaluated local transform relative to parent (or model root).
    public var restMatrix: simd_float4x4
    /// Decomposed `localMatrix` TRS used as the fallback/start keyframe for animation tracks.
    public var restTransform: RSMModelNodeTransform

    public var meshes: [RSMModelMesh]
}
