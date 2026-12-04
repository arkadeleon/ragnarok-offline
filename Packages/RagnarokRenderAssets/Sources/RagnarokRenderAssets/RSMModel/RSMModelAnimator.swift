//
//  RSMModelAnimator.swift
//  RagnarokRenderAssets
//
//  Created by Leon Li on 2026/6/3.
//

import Foundation
import RagnarokCore
import RagnarokFileFormats
import simd

public struct RSMModelBoneUniforms: Sendable {
    public var boneMatrix: simd_float4x4
    public var boneNormalMatrix: simd_float3x3

    public init(
        boneMatrix: simd_float4x4,
        boneNormalMatrix: simd_float3x3
    ) {
        self.boneMatrix = boneMatrix
        self.boneNormalMatrix = boneNormalMatrix
    }
}

/// Stateful keyframe animator that evaluates and caches per-node bone matrices for an RSM model.
public struct RSMModelAnimator: Sendable {
    private struct AnimatedNode: Sendable {
        let index: Int
        let parentIndex: Int?
        let position: SIMD3<Float>
        let rotationAngle: Float
        let rotationAxis: SIMD3<Float>
        let scale: SIMD3<Float>
        let offset: SIMD3<Float>
        let transformMatrix: simd_float3x3
        let positionKeyframes: [RSMModelPositionKeyframe]
        let rotationKeyframes: [RSM.Node.RotationKeyframe]
        let scaleKeyframes: [RSM.Node.ScaleKeyframe]

        init(node: RSMModelNode) {
            self.index = node.index
            self.parentIndex = node.parent?.index
            self.position = node.position
            self.rotationAngle = node.rotationAngle
            self.rotationAxis = node.rotationAxis
            self.scale = node.scale
            self.offset = node.offset
            self.transformMatrix = node.transformMatrix
            self.positionKeyframes = node.positionKeyframes
            self.rotationKeyframes = node.rotationKeyframes
            self.scaleKeyframes = node.scaleKeyframes
        }
    }

    public let fps: Float
    public let animationLength: Int32

    public private(set) var currentFrame: Double = 0
    public private(set) var boneMatrices: [RSMModelBoneUniforms]

    private let nodes: [AnimatedNode]
    private var worldTransforms: [simd_float4x4]

    public init(asset: RSMModelRenderAsset) {
        self.fps = asset.fps
        self.animationLength = asset.animationLength
        self.nodes = asset.nodes.map(AnimatedNode.init(node:))

        let nodeCount = asset.nodes.count
        self.worldTransforms = [simd_float4x4](repeating: matrix_identity_float4x4, count: nodeCount)
        self.boneMatrices = [RSMModelBoneUniforms](
            repeating: RSMModelBoneUniforms(
                boneMatrix: matrix_identity_float4x4,
                boneNormalMatrix: matrix_identity_float3x3
            ),
            count: nodeCount
        )

        evaluateCurrentFrame()
    }

    /// Advances the animation by one fixed tick at `tickRate` Hz and updates `boneMatrices` in place.
    public mutating func step(tickRate: Double = 60) {
        let animationLength = Double(self.animationLength)
        guard animationLength > 0, tickRate > 0 else {
            return
        }

        let frameStep = Double(fps) / tickRate
        var nextFrame = (currentFrame + frameStep).truncatingRemainder(dividingBy: animationLength)
        if nextFrame < 0 {
            nextFrame += animationLength
        }
        currentFrame = nextFrame
        evaluateCurrentFrame()
    }

    /// Evaluates `boneMatrices` in place for `currentFrame`.
    /// `nodes` is DFS-ordered (parents before children), so a single forward sweep suffices.
    private mutating func evaluateCurrentFrame() {
        for node in nodes {
            let parentWorldTransform: simd_float4x4
            if let parentIndex = node.parentIndex {
                parentWorldTransform = worldTransforms[parentIndex]
            } else {
                parentWorldTransform = matrix_identity_float4x4
            }

            let localTransform = localTransform(for: node, atFrame: currentFrame)
            let transform = localTransform
                * matrix_translate(matrix_identity_float4x4, node.offset)
                * simd_float4x4(node.transformMatrix)

            worldTransforms[node.index] = parentWorldTransform * localTransform

            let boneMatrix = parentWorldTransform * transform
            boneMatrices[node.index] = RSMModelBoneUniforms(
                boneMatrix: boneMatrix,
                boneNormalMatrix: simd_float3x3(boneMatrix).inverse.transpose
            )
        }
    }

    private func localTransform(for node: AnimatedNode, atFrame frame: Double) -> simd_float4x4 {
        let position = interpolatedPosition(for: node, atFrame: frame)
        let rotation = interpolatedRotation(for: node, atFrame: frame)
        let scale = interpolatedScale(for: node, atFrame: frame)

        var transform = matrix_identity_float4x4
        transform = matrix_translate(transform, position)
        transform *= simd_float4x4(rotation)
        transform = matrix_scale(transform, scale)
        return transform
    }

    // MARK: - Track interpolation

    private func interpolatedPosition(for node: AnimatedNode, atFrame frame: Double) -> SIMD3<Float> {
        let kfs = node.positionKeyframes
        if kfs.isEmpty {
            return node.position
        }
        if kfs.count == 1 || frame <= Double(kfs[0].frame) {
            return kfs[0].position
        }
        if frame >= Double(kfs[kfs.count - 1].frame) {
            return kfs[kfs.count - 1].position
        }
        let index = keyframeSegmentIndex(count: kfs.count, frameAt: { Double(kfs[$0].frame) }, targetFrame: frame)
        let a = kfs[index]
        let b = kfs[index + 1]
        let span = Double(b.frame) - Double(a.frame)
        let t = span > 0 ? (frame - Double(a.frame)) / span : 0
        return a.position + (b.position - a.position) * Float(t)
    }

    private func interpolatedRotation(for node: AnimatedNode, atFrame frame: Double) -> simd_quatf {
        let kfs = node.rotationKeyframes
        if kfs.isEmpty {
            return simd_quatf(angle: node.rotationAngle, axis: node.rotationAxis)
        }
        if kfs.count == 1 || frame <= Double(kfs[0].frame) {
            return kfs[0].quaternion
        }
        if frame >= Double(kfs[kfs.count - 1].frame) {
            return kfs[kfs.count - 1].quaternion
        }
        let index = keyframeSegmentIndex(count: kfs.count, frameAt: { Double(kfs[$0].frame) }, targetFrame: frame)
        let a = kfs[index]
        let b = kfs[index + 1]
        let span = Double(b.frame) - Double(a.frame)
        let t = span > 0 ? (frame - Double(a.frame)) / span : 0
        return simd_slerp(a.quaternion, b.quaternion, Float(t))
    }

    private func interpolatedScale(for node: AnimatedNode, atFrame frame: Double) -> SIMD3<Float> {
        let kfs = node.scaleKeyframes
        if kfs.isEmpty {
            return node.scale
        }
        if kfs.count == 1 || frame <= Double(kfs[0].frame) {
            return kfs[0].scale
        }
        if frame >= Double(kfs[kfs.count - 1].frame) {
            return kfs[kfs.count - 1].scale
        }
        let index = keyframeSegmentIndex(count: kfs.count, frameAt: { Double(kfs[$0].frame) }, targetFrame: frame)
        let a = kfs[index]
        let b = kfs[index + 1]
        let span = Double(b.frame) - Double(a.frame)
        let t = span > 0 ? (frame - Double(a.frame)) / span : 0
        return a.scale + (b.scale - a.scale) * Float(t)
    }

    private func keyframeSegmentIndex(count: Int, frameAt: (Int) -> Double, targetFrame: Double) -> Int {
        var low = 0
        var high = count - 2
        while low <= high {
            let mid = (low + high) / 2
            let midFrame = frameAt(mid)
            let nextFrame = frameAt(mid + 1)
            if targetFrame < midFrame {
                high = mid - 1
            } else if targetFrame > nextFrame {
                low = mid + 1
            } else {
                return mid
            }
        }
        return max(0, min(low, count - 2))
    }
}
