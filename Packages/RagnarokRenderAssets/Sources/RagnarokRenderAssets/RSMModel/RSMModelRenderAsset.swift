//
//  RSMModelRenderAsset.swift
//  RagnarokRenderAssets
//
//  Created by Leon Li on 2026/3/21.
//

import CoreGraphics
import RagnarokCore
import RagnarokFileFormats
import simd

public struct RSMModelBoundingBox: Sendable {
    public var min: SIMD3<Float> = [.infinity, .infinity, .infinity]
    public var max: SIMD3<Float> = [-.infinity, -.infinity, -.infinity]

    public var range: SIMD3<Float> {
        (max - min) / 2
    }

    public var center: SIMD3<Float> {
        (min + max) / 2
    }
}

public struct RSMModelRenderAsset {
    public var name: String
    public var version: FileFormatVersion
    public var nodes: [RSMModelNode]
    public var rootNodeIndices: [Int]
    public var boundingBox: RSMModelBoundingBox
    public var assetTransformMatrix: simd_float4x4
    public var shadeType: RSM.ShadingType
    public var animation: RSMModelAnimation?
    public var volumes: [RSM.Volume]
    public var textureImages: [String : CGImage]

    public var hasAnyAnimation: Bool {
        animation != nil
    }

    public init(name: String, rsm: RSM, textureImages: [String : CGImage]) {
        self.name = name
        self.version = rsm.version
        self.shadeType = RSM.ShadingType(rawValue: rsm.shadeType) ?? .none
        self.textureImages = textureImages

        let compiler = RSMModelCompiler(rsm: rsm)
        let output = compiler.compile()

        self.nodes = output.nodes
        self.rootNodeIndices = output.rootNodeIndices
        self.boundingBox = output.boundingBox
        self.assetTransformMatrix = output.assetTransformMatrix
        self.animation = output.animation
        self.volumes = output.volumes
    }
}
