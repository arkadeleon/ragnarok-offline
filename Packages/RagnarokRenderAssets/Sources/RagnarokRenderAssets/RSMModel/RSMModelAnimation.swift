//
//  RSMModelAnimation.swift
//  RagnarokRenderAssets
//
//  Created by Leon Li on 2026/12/21.
//

import Foundation
import RagnarokCore
import RagnarokFileFormats
import simd

public struct RSMModelTextureTransform: Sendable, Equatable {
    public static let identity = RSMModelTextureTransform(uOffset: 0, vOffset: 0, uScale: 1, vScale: 1, rotation: 0)

    public var uOffset: Float
    public var vOffset: Float
    public var uScale: Float
    public var vScale: Float
    public var rotation: Float
}

public struct RSMModelPose: Sendable {
    public var nodeWorldMatrices: [simd_float4x4]
    public var textureTransforms: [[Int : RSMModelTextureTransform]]
}

public struct RSMModelKeyframe<Value: Sendable>: Sendable {
    public var frame: Int32
    public var value: Value
}

public struct RSMModelNodeTrack: Sendable {
    public let positionKeyframes: [RSMModelKeyframe<SIMD3<Float>>]
    public let rotationKeyframes: [RSMModelKeyframe<simd_quatf>]
    public let scaleKeyframes: [RSMModelKeyframe<SIMD3<Float>>]
    public let textureAnimations: [RSM.Node.TextureAnimation]

    public var hasTransformKeyframes: Bool {
        !positionKeyframes.isEmpty || !rotationKeyframes.isEmpty || !scaleKeyframes.isEmpty
    }

    public var hasTextureAnimations: Bool {
        !textureAnimations.isEmpty
    }

    public var hasAnyKeyframes: Bool {
        hasTransformKeyframes || hasTextureAnimations
    }

    public init(
        positionKeyframes: [RSMModelKeyframe<SIMD3<Float>>] = [],
        rotationKeyframes: [RSMModelKeyframe<simd_quatf>] = [],
        scaleKeyframes: [RSMModelKeyframe<SIMD3<Float>>] = [],
        textureAnimations: [RSM.Node.TextureAnimation] = []
    ) {
        self.positionKeyframes = positionKeyframes
        self.rotationKeyframes = rotationKeyframes
        self.scaleKeyframes = scaleKeyframes
        self.textureAnimations = textureAnimations
    }
}

/// Immutable RSM animation data and stateless sampler shared across Metal and RealityKit backends.
public struct RSMModelAnimation: Sendable {
    public let framesPerSecond: Float
    public let durationInFrames: Int32
    /// Indexed in parallel with `RSMModelRenderAsset.nodes`.
    public let tracks: [RSMModelNodeTrack]

    public var durationInSeconds: Double {
        guard framesPerSecond > 0, durationInFrames > 0 else {
            return 0
        }
        return Double(durationInFrames) / Double(framesPerSecond)
    }

    public func sampleLocalTransform(for node: RSMModelNode, atFrame frame: Double) -> RSMModelNodeTransform {
        guard node.index < tracks.count else {
            return node.restTransform
        }

        let track = tracks[node.index]
        guard track.hasTransformKeyframes else {
            return node.restTransform
        }

        let position = sampleVector3(track.positionKeyframes, atFrame: frame, rest: node.restTransform.position)
        let scale = sampleVector3(track.scaleKeyframes, atFrame: frame, rest: .one)
        if track.rotationKeyframes.isEmpty {
            return RSMModelNodeTransform(
                position: position,
                rotation: node.restTransform.rotation,
                scale: node.restTransform.scale * scale
            )
        } else {
            let rotation = sampleRotation(track.rotationKeyframes, atFrame: frame, rest: node.restTransform.rotation)
            return RSMModelNodeTransform(position: position, rotation: rotation, scale: scale)
        }
    }

    func sampleLocalMatrix(
        localMatrix: simd_float4x4,
        restTransform: RSMModelNodeTransform,
        forNodeAt nodeIndex: Int,
        atFrame frame: Double
    ) -> simd_float4x4 {
        guard nodeIndex < tracks.count, tracks[nodeIndex].hasTransformKeyframes else {
            return localMatrix
        }

        let track = tracks[nodeIndex]
        let position = sampleVector3(track.positionKeyframes, atFrame: frame, rest: restTransform.position)
        let scale = sampleVector3(track.scaleKeyframes, atFrame: frame, rest: .one)
        if track.rotationKeyframes.isEmpty {
            var matrix = localMatrix
            matrix.columns.0 *= scale.x
            matrix.columns.1 *= scale.y
            matrix.columns.2 *= scale.z
            matrix.columns.3 = SIMD4<Float>(position, 1)
            return matrix
        } else {
            let rotation = sampleRotation(track.rotationKeyframes, atFrame: frame, rest: restTransform.rotation)
            return RSMModelNodeTransform(position: position, rotation: rotation, scale: scale).matrix
        }
    }

    public func sampleLocalMatrix(for node: RSMModelNode, atFrame frame: Double) -> simd_float4x4 {
        guard node.index < tracks.count, tracks[node.index].hasTransformKeyframes else {
            return node.restMatrix
        }

        return sampleLocalMatrix(
            localMatrix: node.localMatrix,
            restTransform: node.restTransform,
            forNodeAt: node.index,
            atFrame: frame
        )
    }

    public func sampleTextureTransforms(forNodeAt nodeIndex: Int, atFrame frame: Double) -> [Int : RSMModelTextureTransform] {
        guard nodeIndex < tracks.count else {
            return [:]
        }

        let textureAnimations = tracks[nodeIndex].textureAnimations
        guard !textureAnimations.isEmpty else {
            return [:]
        }

        var result: [Int : RSMModelTextureTransform] = [:]
        for animation in textureAnimations {
            var transform = RSMModelTextureTransform.identity
            for channel in animation.channels {
                guard let value = sampleTextureChannel(channel.keyframes, atFrame: frame) else {
                    continue
                }
                switch channel.id {
                case .uOffset:
                    transform.uOffset = value
                case .vOffset:
                    transform.vOffset = value
                case .uScale:
                    transform.uScale = value
                case .vScale:
                    transform.vScale = value
                case .rotation:
                    transform.rotation = value
                default:
                    break
                }
            }
            result[Int(animation.textureIndex)] = transform
        }
        return result
    }

    /// Evaluates node world matrices and per-node texture UV transforms in a single DFS forward sweep.
    public func evaluatePose(nodes: [RSMModelNode], atFrame frame: Double) -> RSMModelPose {
        var nodeWorldMatrices = [simd_float4x4](repeating: matrix_identity_float4x4, count: nodes.count)
        var textureTransforms = [[Int : RSMModelTextureTransform]](repeating: [:], count: nodes.count)

        for node in nodes {
            let parentWorldTransform: simd_float4x4
            if let parentIndex = node.parentIndex {
                parentWorldTransform = nodeWorldMatrices[parentIndex]
            } else {
                parentWorldTransform = matrix_identity_float4x4
            }

            let localMatrix = sampleLocalMatrix(for: node, atFrame: frame)
            nodeWorldMatrices[node.index] = parentWorldTransform * localMatrix
            textureTransforms[node.index] = sampleTextureTransforms(forNodeAt: node.index, atFrame: frame)
        }

        return RSMModelPose(
            nodeWorldMatrices: nodeWorldMatrices,
            textureTransforms: textureTransforms
        )
    }

    // MARK: - Track Sampling

    private func sampleVector3(
        _ keyframes: [RSMModelKeyframe<SIMD3<Float>>],
        atFrame frame: Double,
        rest: SIMD3<Float>
    ) -> SIMD3<Float> {
        if keyframes.isEmpty {
            return rest
        }
        if keyframes.count == 1 || frame <= Double(keyframes[0].frame) {
            return keyframes[0].value
        }
        if frame >= Double(keyframes[keyframes.count - 1].frame) {
            return keyframes[keyframes.count - 1].value
        }

        let index = keyframeSegmentIndex(count: keyframes.count, frameAt: { Double(keyframes[$0].frame) }, targetFrame: frame)
        let a = keyframes[index]
        let b = keyframes[index + 1]
        let span = Double(b.frame) - Double(a.frame)
        let t = span > 0 ? Float((frame - Double(a.frame)) / span) : 0
        return a.value + (b.value - a.value) * t
    }

    private func sampleRotation(
        _ keyframes: [RSMModelKeyframe<simd_quatf>],
        atFrame frame: Double,
        rest: simd_quatf
    ) -> simd_quatf {
        if keyframes.isEmpty {
            return rest
        }
        if keyframes.count == 1 || frame <= Double(keyframes[0].frame) {
            return keyframes[0].value
        }
        if frame >= Double(keyframes[keyframes.count - 1].frame) {
            return keyframes[keyframes.count - 1].value
        }

        let index = keyframeSegmentIndex(count: keyframes.count, frameAt: { Double(keyframes[$0].frame) }, targetFrame: frame)
        let a = keyframes[index]
        let b = keyframes[index + 1]
        let span = Double(b.frame) - Double(a.frame)
        let t = span > 0 ? Float((frame - Double(a.frame)) / span) : 0
        return simd_slerp(a.value, b.value, t)
    }

    private func sampleTextureChannel(
        _ keyframes: [RSM.Node.TextureKeyframe],
        atFrame frame: Double
    ) -> Float? {
        guard !keyframes.isEmpty else {
            return nil
        }
        if keyframes.count == 1 || frame <= Double(keyframes[0].frame) {
            return keyframes[0].value
        }
        if frame >= Double(keyframes[keyframes.count - 1].frame) {
            return keyframes[keyframes.count - 1].value
        }

        let index = keyframeSegmentIndex(count: keyframes.count, frameAt: { Double(keyframes[$0].frame) }, targetFrame: frame)
        let a = keyframes[index]
        let b = keyframes[index + 1]
        let span = Double(b.frame) - Double(a.frame)
        let t = span > 0 ? Float((frame - Double(a.frame)) / span) : 0
        return a.value + (b.value - a.value) * t
    }

    private func keyframeSegmentIndex(
        count: Int,
        frameAt: (Int) -> Double,
        targetFrame: Double
    ) -> Int {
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
        return min(max(low, 0), count - 2)
    }
}
