//
//  RSMModelAnimator.swift
//  RagnarokRenderAssets
//
//  Created by Leon Li on 2026/6/3.
//

import Foundation
import RagnarokCore
import RagnarokFileFormats
import RagnarokShaders
import simd

/// Stateful keyframe animator that evaluates and caches per-node bone matrices for an RSM model.
public struct RSMModelAnimator {
    public let asset: RSMModelRenderAsset

    public private(set) var currentFrame: Double = 0
    public private(set) var boneMatrices: [ModelBoneUniforms]

    private var worldTransforms: [simd_float4x4]

    public init(asset: RSMModelRenderAsset) {
        self.asset = asset

        let nodeCount = asset.nodes.count
        self.worldTransforms = [simd_float4x4](repeating: matrix_identity_float4x4, count: nodeCount)
        self.boneMatrices = [ModelBoneUniforms](
            repeating: ModelBoneUniforms(
                boneMatrix: matrix_identity_float4x4,
                boneNormalMatrix: matrix_identity_float3x3
            ),
            count: nodeCount
        )

        evaluateCurrentFrame()
    }

    /// Advances the animation by one fixed tick at `tickRate` Hz and updates `boneMatrices` in place.
    public mutating func step(tickRate: Double = 60) {
        let animationLength = Double(asset.animationLength)
        guard animationLength > 0, tickRate > 0 else {
            return
        }

        let frameStep = Double(asset.fps) / tickRate
        var nextFrame = (currentFrame + frameStep).truncatingRemainder(dividingBy: animationLength)
        if nextFrame < 0 {
            nextFrame += animationLength
        }
        currentFrame = nextFrame
        evaluateCurrentFrame()
    }

    /// Evaluates `boneMatrices` in place for `currentFrame`.
    /// `asset.nodes` is DFS-ordered (parents before children), so a single forward sweep suffices.
    private mutating func evaluateCurrentFrame() {
        for node in asset.nodes {
            let parentWorldTransform: simd_float4x4
            if let parent = node.parent {
                parentWorldTransform = worldTransforms[parent.index]
            } else {
                parentWorldTransform = matrix_identity_float4x4
            }

            let localTransform = localTransform(for: node, atFrame: currentFrame)
            let transform = localTransform
                * matrix_translate(matrix_identity_float4x4, node.offset)
                * simd_float4x4(node.transformMatrix)

            worldTransforms[node.index] = parentWorldTransform * localTransform

            let boneMatrix = parentWorldTransform * transform
            boneMatrices[node.index] = ModelBoneUniforms(
                boneMatrix: boneMatrix,
                boneNormalMatrix: simd_float3x3(boneMatrix).inverse.transpose
            )
        }
    }

    private func localTransform(for node: RSMModelNode, atFrame frame: Double) -> simd_float4x4 {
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

    private func interpolatedPosition(for node: RSMModelNode, atFrame frame: Double) -> SIMD3<Float> {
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

    private func interpolatedRotation(for node: RSMModelNode, atFrame frame: Double) -> simd_quatf {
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

    private func interpolatedScale(for node: RSMModelNode, atFrame frame: Double) -> SIMD3<Float> {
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
