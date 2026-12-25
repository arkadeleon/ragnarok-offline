//
//  RSMModelCompiler.swift
//  RagnarokRenderAssets
//
//  Created by Leon Li on 2026/6/3.
//

import Foundation
import RagnarokCore
import RagnarokFileFormats
import simd

/// Compiles a parsed `RSM` into a unified, backend-agnostic `RSMModelNode` array, animation, and bounds.
struct RSMModelCompiler {
    struct Output {
        let nodes: [RSMModelNode]
        let rootNodeIndices: [Int]
        let boundingBox: RSMModelBoundingBox
        let assetTransformMatrix: simd_float4x4
        let animation: RSMModelAnimation?
        let volumes: [RSM.Volume]
    }

    private final class NodeBuilder {
        let rsmNode: RSM.Node
        let resourceMatrix: simd_float4x4

        weak var parent: NodeBuilder?
        var children: [NodeBuilder] = []

        var index: Int = -1
        var localMatrix: simd_float4x4 = matrix_identity_float4x4
        var restMatrix: simd_float4x4 = matrix_identity_float4x4
        var restTransform: RSMModelNodeTransform = .identity
        var meshes: [RSMModelMesh] = []

        init(rsmNode: RSM.Node) {
            self.rsmNode = rsmNode
            self.resourceMatrix = matrix_translate(matrix_identity_float4x4, rsmNode.offset) * simd_float4x4(rsmNode.transformMatrix)
        }

        func assignIndex(_ nextIndex: inout Int) {
            guard index < 0 else {
                return
            }
            index = nextIndex
            nextIndex += 1
            for child in children {
                child.assignIndex(&nextIndex)
            }
        }
    }

    private struct MeshBucketKey: Hashable {
        let textureIndex: Int
        let isTwoSided: Bool
    }

    let rsm: RSM

    private var isLegacyV1: Bool {
        rsm.version < "2.1"
    }

    func compile() -> RSMModelCompiler.Output {
        // Step 1: Create builders in file order.
        let builders = rsm.nodes.map(NodeBuilder.init(rsmNode:))

        // Step 2: Wire parent/child references by name.
        let buildersByName = Dictionary(grouping: builders, by: { $0.rsmNode.name })
        for builder in builders {
            let parentName = builder.rsmNode.parentName
            guard !parentName.isEmpty,
                  parentName != builder.rsmNode.name,
                  let parents = buildersByName[parentName] else {
                continue
            }
            if let parent = parents.first(where: { $0.rsmNode.name != $0.rsmNode.parentName }) {
                parent.children.append(builder)
                builder.parent = parent
            }
        }

        // Step 3: Collect root builders (v1 uses single root; v2 uses all rootNodeNames).
        var rootBuilders: [NodeBuilder] = []
        var visitedRootIDs: Set<ObjectIdentifier> = []
        for rootName in rsm.rootNodeNames {
            if let rootBuilder = builders.first(where: { $0.rsmNode.name == rootName }),
               visitedRootIDs.insert(ObjectIdentifier(rootBuilder)).inserted {
                rootBuilders.append(rootBuilder)
            }
        }
        if rootBuilders.isEmpty, let firstBuilder = builders.first {
            rootBuilders.append(firstBuilder)
            visitedRootIDs.insert(ObjectIdentifier(firstBuilder))
        }

        // Step 4: DFS-assign flat indices so parentIndex < childIndex always holds.
        var nextIndex = 0
        for rootBuilder in rootBuilders {
            rootBuilder.assignIndex(&nextIndex)
        }
        for builder in builders where builder.index < 0 && builder.parent == nil {
            rootBuilders.append(builder)
            builder.assignIndex(&nextIndex)
        }
        for builder in builders where builder.index < 0 {
            builder.assignIndex(&nextIndex)
        }

        let orderedBuilders = builders.sorted(by: { $0.index < $1.index })

        // Step 5: Compute unified base local transforms (v1 baked vertices vs v2 localTransform).
        for builder in orderedBuilders {
            if isLegacyV1 {
                let rotation: simd_quatf
                if let firstRotation = builder.rsmNode.rotationKeyframes.first {
                    rotation = firstRotation.quaternion
                } else {
                    rotation = simd_quatf(angle: builder.rsmNode.rotationAngle, axis: builder.rsmNode.rotationAxis)
                }
                let restTransform = RSMModelNodeTransform(
                    position: builder.rsmNode.position,
                    rotation: rotation,
                    scale: builder.rsmNode.scale
                )
                builder.restTransform = restTransform
                builder.localMatrix = restTransform.matrix
            } else {
                let localMatrix: simd_float4x4
                if let parent = builder.parent {
                    localMatrix = parent.resourceMatrix.inverse * builder.resourceMatrix
                } else {
                    localMatrix = builder.resourceMatrix
                }
                builder.localMatrix = localMatrix
                builder.restTransform = decomposeTRS(localMatrix)
            }
        }

        // Step 6: Compile per-node meshes (with v1 vertex baking, multi-smoothing normals, and unified winding).
        let shadeType = RSM.ShadingType(rawValue: rsm.shadeType) ?? .none
        var bakedVerticesByNode = [[SIMD3<Float>]](repeating: [], count: orderedBuilders.count)
        for builder in orderedBuilders {
            let vertices: [SIMD3<Float>]
            if isLegacyV1 {
                let transform = builder.resourceMatrix
                vertices = builder.rsmNode.vertices.map { vertex in
                    let transformed = transform * SIMD4<Float>(vertex, 1)
                    return [transformed.x, transformed.y, transformed.z]
                }
            } else {
                vertices = builder.rsmNode.vertices
            }
            bakedVerticesByNode[builder.index] = vertices

            builder.meshes = compileNodeMeshes(
                rsmNode: builder.rsmNode,
                vertices: vertices,
                shadeType: shadeType,
                alpha: rsm.alpha,
                flipWinding: !isLegacyV1
            )
        }

        // Step 7: Build animation tracks and evaluate frame-0 pose before computing bounds.
        let tracks = orderedBuilders.map { builder in
            var positionKeyframes = builder.rsmNode.positionKeyframes.map {
                RSMModelKeyframe(frame: $0.frame, value: $0.position)
            }
            var rotationKeyframes = builder.rsmNode.rotationKeyframes.map {
                RSMModelKeyframe(frame: $0.frame, value: $0.quaternion)
            }
            var scaleKeyframes = builder.rsmNode.scaleKeyframes.map {
                RSMModelKeyframe(frame: $0.frame, value: $0.scale)
            }

            if isLegacyV1 {
                if !rotationKeyframes.isEmpty, builder.rsmNode.scale != .one {
                    scaleKeyframes = [RSMModelKeyframe(frame: 0, value: builder.rsmNode.scale)]
                }
            } else {
                if positionKeyframes.count >= 2, positionKeyframes[0].frame > 0 {
                    positionKeyframes.insert(
                        RSMModelKeyframe(frame: 0, value: builder.restTransform.position),
                        at: 0
                    )
                }
                if rotationKeyframes.count >= 2, rotationKeyframes[0].frame > 0 {
                    rotationKeyframes.insert(
                        RSMModelKeyframe(frame: 0, value: builder.restTransform.rotation),
                        at: 0
                    )
                }
                if scaleKeyframes.count >= 2, scaleKeyframes[0].frame > 0 {
                    scaleKeyframes.insert(
                        RSMModelKeyframe(frame: 0, value: .one),
                        at: 0
                    )
                }
            }

            return RSMModelNodeTrack(
                positionKeyframes: positionKeyframes,
                rotationKeyframes: rotationKeyframes,
                scaleKeyframes: scaleKeyframes,
                textureAnimations: builder.rsmNode.textureAnimations
            )
        }

        let hasAnyAnimation = tracks.contains(where: \.hasAnyKeyframes)
        let animation: RSMModelAnimation?
        if hasAnyAnimation {
            animation = RSMModelAnimation(
                framesPerSecond: rsm.framesPerSecond,
                durationInFrames: rsm.animationLength,
                tracks: tracks
            )
        } else {
            animation = nil
        }

        for builder in orderedBuilders {
            if let animation {
                builder.restMatrix = animation.sampleLocalMatrix(
                    localMatrix: builder.localMatrix,
                    restTransform: builder.restTransform,
                    forNodeAt: builder.index,
                    atFrame: 0
                )
            } else {
                builder.restMatrix = builder.localMatrix
            }
        }

        // Step 8: Compute rest-pose world transforms & bounding box.
        var worldTransforms = [simd_float4x4](repeating: matrix_identity_float4x4, count: orderedBuilders.count)
        for builder in orderedBuilders {
            let parentWorld: simd_float4x4
            if let parent = builder.parent {
                parentWorld = worldTransforms[parent.index]
            } else {
                parentWorld = matrix_identity_float4x4
            }
            worldTransforms[builder.index] = parentWorld * builder.restMatrix
        }

        var boundingBox = RSMModelBoundingBox()
        for builder in orderedBuilders {
            let worldMatrix = worldTransforms[builder.index]
            for vertex in bakedVerticesByNode[builder.index] {
                let point = worldMatrix * SIMD4<Float>(vertex, 1)
                for axis in 0..<3 {
                    boundingBox.min[axis] = min(boundingBox.min[axis], point[axis])
                    boundingBox.max[axis] = max(boundingBox.max[axis], point[axis])
                }
            }
        }
        if !boundingBox.min.x.isFinite {
            boundingBox.min = .zero
            boundingBox.max = .zero
        }

        // Step 9: Compute model-level assetTransformMatrix (v1 center offset; v2 Y-flip).
        let assetTransformMatrix: simd_float4x4
        if isLegacyV1 {
            assetTransformMatrix = matrix_translate(
                matrix_identity_float4x4,
                [
                    -boundingBox.center[0],
                    -boundingBox.max[1],
                    -boundingBox.center[2],
                ]
            )
        } else {
            assetTransformMatrix = matrix_scale(matrix_identity_float4x4, [1, -1, 1])
        }

        // Step 10: Materialize immutable flat nodes.
        let nodes = orderedBuilders.map { builder in
            RSMModelNode(
                index: builder.index,
                parentIndex: builder.parent?.index,
                name: builder.rsmNode.name,
                localMatrix: builder.localMatrix,
                restMatrix: builder.restMatrix,
                restTransform: builder.restTransform,
                meshes: builder.meshes
            )
        }

        let volumes: [RSM.Volume] = rsm.volumes.map { volume in
            var adjusted = volume
            if isLegacyV1, rsm.version >= "1.3", adjusted.flag == 0 {
                adjusted.size.x += 3
                adjusted.size.z += 3
            }
            return adjusted
        }

        return RSMModelCompiler.Output(
            nodes: nodes,
            rootNodeIndices: rootBuilders.map(\.index),
            boundingBox: boundingBox,
            assetTransformMatrix: assetTransformMatrix,
            animation: animation,
            volumes: volumes
        )
    }

    // MARK: - Matrix Decomposition

    private func decomposeTRS(_ matrix: simd_float4x4) -> RSMModelNodeTransform {
        let position: SIMD3<Float> = [matrix.columns.3.x, matrix.columns.3.y, matrix.columns.3.z]

        let col0: SIMD3<Float> = [matrix.columns.0.x, matrix.columns.0.y, matrix.columns.0.z]
        let col1: SIMD3<Float> = [matrix.columns.1.x, matrix.columns.1.y, matrix.columns.1.z]
        let col2: SIMD3<Float> = [matrix.columns.2.x, matrix.columns.2.y, matrix.columns.2.z]

        var sx = simd_length(col0)
        let sy = simd_length(col1)
        let sz = simd_length(col2)

        let upper = simd_float3x3(col0, col1, col2)
        if simd_determinant(upper) < 0 {
            sx = -sx
        }

        let r0 = sx != 0 ? col0 / sx : [1, 0, 0]
        let r1 = sy != 0 ? col1 / sy : [0, 1, 0]
        let r2 = sz != 0 ? col2 / sz : [0, 0, 1]
        let rotation = simd_quatf(simd_float3x3(r0, r1, r2))

        return RSMModelNodeTransform(
            position: position,
            rotation: rotation,
            scale: [sx, sy, sz]
        )
    }

    // MARK: - Mesh & Normal Compilation

    private func compileNodeMeshes(
        rsmNode: RSM.Node,
        vertices: [SIMD3<Float>],
        shadeType: RSM.ShadingType,
        alpha: UInt8,
        flipWinding: Bool
    ) -> [RSMModelMesh] {
        let faceCount = rsmNode.faces.count
        guard faceCount > 0, !rsmNode.textures.isEmpty else {
            return []
        }

        let faceNormals = computeFaceNormals(faces: rsmNode.faces, vertices: vertices)
        let cornerNormals: [SIMD3<Float>]
        switch shadeType {
        case .none:
            cornerNormals = [SIMD3<Float>](repeating: [0, -1, 0], count: faceCount * 3)
        case .flat:
            var normals: [SIMD3<Float>] = []
            normals.reserveCapacity(faceCount * 3)
            for faceNormal in faceNormals {
                normals.append(faceNormal)
                normals.append(faceNormal)
                normals.append(faceNormal)
            }
            cornerNormals = normals
        case .smooth:
            cornerNormals = computeSmoothNormals(faces: rsmNode.faces, faceNormals: faceNormals)
        }

        var bucketOrder: [MeshBucketKey] = []
        var verticesByBucket: [MeshBucketKey : [RSMModelVertex]] = [:]
        let alphaFloat = Float(alpha) / 255
        let cornerOrder = flipWinding ? [0, 2, 1] : [0, 1, 2]

        for (faceIndex, face) in rsmNode.faces.enumerated() {
            let textureIndex = Int(face.textureIndex) % rsmNode.textures.count
            let key = MeshBucketKey(textureIndex: textureIndex, isTwoSided: face.twoSided != 0)
            if verticesByBucket[key] == nil {
                bucketOrder.append(key)
                verticesByBucket[key] = []
            }

            for corner in cornerOrder {
                let positionIndex = Int(face.vertexIndices[corner])
                let textureVertexIndex = Int(face.textureVertexIndices[corner])

                let textureCoordinate: SIMD2<Float>
                let shadeFactor: Float
                if textureVertexIndex < rsmNode.textureVertices.count {
                    let textureVertex = rsmNode.textureVertices[textureVertexIndex]
                    textureCoordinate = [textureVertex.u, textureVertex.v]
                    shadeFactor = textureVertex.shaded != 0 ? 0.5 : 1
                } else {
                    textureCoordinate = .zero
                    shadeFactor = 1
                }

                let vertex = RSMModelVertex(
                    position: vertices[positionIndex],
                    normal: cornerNormals[faceIndex * 3 + corner],
                    textureCoordinate: textureCoordinate,
                    alpha: alphaFloat,
                    shadeFactor: shadeFactor
                )
                verticesByBucket[key]?.append(vertex)
            }
        }

        return bucketOrder.compactMap { key in
            guard let bucketVertices = verticesByBucket[key], !bucketVertices.isEmpty else {
                return nil
            }
            return RSMModelMesh(
                textureIndex: key.textureIndex,
                textureName: rsmNode.textures[key.textureIndex],
                isTwoSided: key.isTwoSided,
                vertices: bucketVertices
            )
        }
    }

    private func computeFaceNormals(faces: [RSM.Face], vertices: [SIMD3<Float>]) -> [SIMD3<Float>] {
        faces.map { face in
            let v0 = vertices[Int(face.vertexIndices[0])]
            let v1 = vertices[Int(face.vertexIndices[1])]
            let v2 = vertices[Int(face.vertexIndices[2])]
            let normal = calcNormal(v0, v1, v2)
            if normal.x.isFinite && normal.y.isFinite && normal.z.isFinite {
                return normal
            }
            return [0, -1, 0]
        }
    }

    /// Computes per-face-corner smooth normals using shared smoothing groups, matching `ModelMesh::CalculateNormals`.
    private func computeSmoothNormals(faces: [RSM.Face], faceNormals: [SIMD3<Float>]) -> [SIMD3<Float>] {
        var adjacentFacesByVertex: [UInt16 : [Int]] = [:]
        for (faceIndex, face) in faces.enumerated() {
            adjacentFacesByVertex[face.vertexIndices[0], default: []].append(faceIndex)
            adjacentFacesByVertex[face.vertexIndices[1], default: []].append(faceIndex)
            adjacentFacesByVertex[face.vertexIndices[2], default: []].append(faceIndex)
        }

        var cornerNormals = [SIMD3<Float>](repeating: .zero, count: faces.count * 3)

        for (faceIndex, face) in faces.enumerated() {
            for corner in 0..<3 {
                let vertexIndex = face.vertexIndices[corner]
                guard let neighbors = adjacentFacesByVertex[vertexIndex] else {
                    continue
                }

                var sum: SIMD3<Float> = .zero
                for neighborIndex in neighbors {
                    let otherFace = faces[neighborIndex]
                    if sharesSmoothingGroup(face.smoothing, otherFace.smoothing) {
                        sum += faceNormals[neighborIndex]
                    }
                }

                let lengthSquared = simd_length_squared(sum)
                if lengthSquared > 0 {
                    cornerNormals[faceIndex * 3 + corner] = sum * (1 / sqrtf(lengthSquared))
                } else {
                    cornerNormals[faceIndex * 3 + corner] = faceNormals[faceIndex]
                }
            }
        }

        return cornerNormals
    }

    private func sharesSmoothingGroup(_ lhs: [Int32], _ rhs: [Int32]) -> Bool {
        for group in lhs where rhs.contains(group) {
            return true
        }
        return false
    }
}
