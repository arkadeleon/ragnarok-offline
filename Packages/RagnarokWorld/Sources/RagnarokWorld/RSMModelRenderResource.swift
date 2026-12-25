//
//  RSMModelRenderResource.swift
//  RagnarokWorld
//
//  Created by Leon Li on 2026/3/23.
//

import Metal
import RagnarokCore
import RagnarokRenderAssets
import RagnarokRendering
import simd

struct RSMModelInstanceUniforms {
    var modelMatrix: simd_float4x4
    var normalMatrix: simd_float3x3
    var tintColor: SIMD4<Float>
}

struct RSMModelBoneUniforms {
    var boneMatrix: simd_float4x4
    var boneNormalMatrix: simd_float3x3
}

public class RSMModelRenderResource {
    private struct BatchKey: Hashable {
        var playbackMode: RSMModelPlaybackMode
        var animationSpeedBits: UInt32
        var isReversed: Bool
    }

    struct InstanceBatch {
        var isReversed: Bool
        var instanceCount: Int
        var instanceBuffer: (any MTLBuffer)?
        var playbackState: RSMModelPlaybackState?
        var boneUniforms: [RSMModelBoneUniforms]
        var textureTransforms: [[Int : RSMModelTextureTransform]]
    }

    let geometry: RSMModelGeometry
    var light: WorldLight

    private(set) var batches: [RSMModelRenderResource.InstanceBatch]

    public init(
        device: any MTLDevice,
        geometry: RSMModelGeometry,
        instances: [RSMModelInstance],
        light: WorldLight
    ) {
        self.geometry = geometry
        self.light = light

        let hasAnimation = geometry.animation != nil
        var batchOrder: [BatchKey] = []
        var instancesByBatch: [BatchKey : [RSMModelInstance]] = [:]

        for instance in instances {
            let playbackMode: RSMModelPlaybackMode = hasAnimation ? instance.playbackMode : .none
            let speedBits: UInt32 = playbackMode == .none ? 0 : instance.animationSpeed.bitPattern
            let key = BatchKey(
                playbackMode: playbackMode,
                animationSpeedBits: speedBits,
                isReversed: instance.isReversed
            )
            if instancesByBatch[key] == nil {
                batchOrder.append(key)
                instancesByBatch[key] = []
            }
            instancesByBatch[key]?.append(instance)
        }

        self.batches = batchOrder.compactMap { key in
            guard let batchInstances = instancesByBatch[key], !batchInstances.isEmpty else {
                return nil
            }

            let instanceUniforms = batchInstances.map { instance in
                let modelMatrix = instance.matrix * geometry.assetTransformMatrix
                return RSMModelInstanceUniforms(
                    modelMatrix: modelMatrix,
                    normalMatrix: simd_float3x3(modelMatrix).inverse.transpose,
                    tintColor: .one
                )
            }
            let instanceBuffer = device.makeBuffer(
                bytes: instanceUniforms,
                length: instanceUniforms.count * MemoryLayout<RSMModelInstanceUniforms>.stride,
                options: []
            )

            let playbackState: RSMModelPlaybackState?
            let boneUniforms: [RSMModelBoneUniforms]
            let textureTransforms: [[Int : RSMModelTextureTransform]]

            if let animation = geometry.animation, key.playbackMode != .none {
                let state = RSMModelPlaybackState(
                    animation: animation,
                    playbackMode: key.playbackMode,
                    speed: Float(bitPattern: key.animationSpeedBits)
                )
                let pose = animation.evaluatePose(nodes: geometry.assetNodes, atFrame: state.currentFrame)
                playbackState = state
                boneUniforms = pose.nodeWorldMatrices.map { worldMatrix in
                    RSMModelBoneUniforms(
                        boneMatrix: worldMatrix,
                        boneNormalMatrix: simd_float3x3(worldMatrix).inverse.transpose
                    )
                }
                textureTransforms = pose.textureTransforms
            } else {
                playbackState = nil
                boneUniforms = geometry.restBoneUniforms
                textureTransforms = geometry.restTextureTransforms
            }

            return InstanceBatch(
                isReversed: key.isReversed,
                instanceCount: batchInstances.count,
                instanceBuffer: instanceBuffer,
                playbackState: playbackState,
                boneUniforms: boneUniforms,
                textureTransforms: textureTransforms
            )
        }
    }

    public func tick() {
        guard let animation = geometry.animation else {
            return
        }

        for index in batches.indices {
            guard var playbackState = batches[index].playbackState, !playbackState.isFinished else {
                continue
            }
            playbackState.step(tickRate: FrameTimer.defaultTickRate)
            batches[index].playbackState = playbackState

            let pose = animation.evaluatePose(nodes: geometry.assetNodes, atFrame: playbackState.currentFrame)
            batches[index].boneUniforms = pose.nodeWorldMatrices.map { worldMatrix in
                RSMModelBoneUniforms(
                    boneMatrix: worldMatrix,
                    boneNormalMatrix: simd_float3x3(worldMatrix).inverse.transpose
                )
            }
            batches[index].textureTransforms = pose.textureTransforms
        }
    }
}
