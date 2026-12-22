//
//  RSMModelTreeBuilder.swift
//  RagnarokRenderAssets
//
//  Created by Leon Li on 2026/6/3.
//

import RagnarokCore
import RagnarokFileFormats
import simd

/// Builds an `RSMModelNode` tree, bounding box, and center-correction offset from a parsed `RSM`.
final class RSMModelTreeBuilder {
    struct Result {
        let rootNode: RSMModelNode?
        let nodes: [RSMModelNode]
        let boundingBox: RSMModelBoundingBox
        let assetTransformMatrix: simd_float4x4
    }

    let rsm: RSM

    init(rsm: RSM) {
        self.rsm = rsm
    }

    func build() -> Result {
        // Step 1: Create builders, one per RSM node, in file order.
        let rootName = rsm.rootNodeNames.first ?? rsm.nodes.first?.name

        let builders: [RSMModelNodeBuilder] = rsm.nodes.map { rsmNode in
            let positionKeyframes = rsmNode.positionKeyframes.map(RSMModelPositionKeyframe.init(from:))
            return RSMModelNodeBuilder(
                rsmNode: rsmNode,
                positionKeyframes: positionKeyframes
            )
        }

        // Step 2: Wire parent/children references by name.
        let buildersByName = Dictionary(grouping: builders, by: { $0.rsmNode.name })
        for builder in builders {
            let parentName = builder.rsmNode.parentName
            guard parentName != builder.rsmNode.name,
                  let parents = buildersByName[parentName] else {
                continue
            }
            for parent in parents where parent.rsmNode.name != parent.rsmNode.parentName {
                parent.children.append(builder)
                builder.parent = parent
            }
        }

        // Step 3: DFS-assign indices starting from the root.
        let rootBuilder = builders.first(where: { $0.rsmNode.name == rootName })
        var nextIndex = 0
        func assignIndex(_ builder: RSMModelNodeBuilder) {
            builder.index = nextIndex
            nextIndex += 1
            for child in builder.children {
                assignIndex(child)
            }
        }
        if let rootBuilder {
            assignIndex(rootBuilder)
        }
        // Assign indices to any remaining parentless subtrees not reachable from the root.
        for builder in builders where builder.index < 0 && builder.parent == nil {
            assignIndex(builder)
        }
        // Assign indices to any still-unindexed nodes (e.g. malformed cyclic parent refs).
        for builder in builders where builder.index < 0 {
            builder.index = nextIndex
            nextIndex += 1
        }

        // Step 4: Compute per-node rest-pose world transforms by DFS.
        var worldTransforms = [simd_float4x4](repeating: matrix_identity_float4x4, count: builders.count)
        func computeWorldTransforms(_ builder: RSMModelNodeBuilder, parentChildrenWorld: simd_float4x4) {
            let local = restPoseTransformForChildren(builder.rsmNode)
            let transform = local
                * matrix_translate(matrix_identity_float4x4, builder.rsmNode.offset)
                * simd_float4x4(builder.rsmNode.transformMatrix)
            let worldChildren = parentChildrenWorld * local
            let world = parentChildrenWorld * transform
            worldTransforms[builder.index] = world
            for child in builder.children {
                computeWorldTransforms(child, parentChildrenWorld: worldChildren)
            }
        }
        if let rootBuilder {
            computeWorldTransforms(rootBuilder, parentChildrenWorld: matrix_identity_float4x4)
        }
        for builder in builders where builder.parent == nil && builder !== rootBuilder {
            computeWorldTransforms(builder, parentChildrenWorld: matrix_identity_float4x4)
        }

        // Step 5: Compute the model bounding box and asset-level transform.
        var boundingBox = RSMModelBoundingBox()
        for builder in builders {
            let M = worldTransforms[builder.index]
            for vertex in builder.rsmNode.vertices {
                let p = M * SIMD4<Float>(vertex, 1)
                for i in 0..<3 {
                    boundingBox.min[i] = Swift.min(boundingBox.min[i], p[i])
                    boundingBox.max[i] = Swift.max(boundingBox.max[i], p[i])
                }
            }
        }
        let centerCorrectionMatrix = matrix_translate(
            matrix_identity_float4x4,
            [
                -boundingBox.center[0],
                -boundingBox.max[1],
                -boundingBox.center[2],
            ]
        )
        let assetTransformMatrix: simd_float4x4
        if rsm.version >= "2.2" {
            var rsm2Transform = matrix_identity_float4x4
            rsm2Transform = matrix_scale(rsm2Transform, [1, -1, 1])
            if let rootBuilder {
                rsm2Transform = matrix_translate(rsm2Transform, rootBuilder.rsmNode.offset)
            }
            rsm2Transform = matrix_translate(rsm2Transform, [0, boundingBox.range[1], 0])
            rsm2Transform = matrix_translate(rsm2Transform, boundingBox.center)
            assetTransformMatrix = rsm2Transform * centerCorrectionMatrix
        } else {
            assetTransformMatrix = centerCorrectionMatrix
        }

        // Step 6: Compile per-node meshes in node-local space.
        for builder in builders {
            builder.meshes = compileNodeMeshes(
                rsmNode: builder.rsmNode,
                shadeType: rsm.shadeType,
                alpha: rsm.alpha,
                positionMatrix: matrix_identity_float4x4,
                normalMatrix: matrix_identity_float4x4
            )
        }

        // Step 7: Materialize the immutable node tree.
        var nodesByIndex = [RSMModelNode?](repeating: nil, count: builders.count)
        func materialize(_ builder: RSMModelNodeBuilder) -> RSMModelNode {
            let childNodes = builder.children.map(materialize)
            let node = RSMModelNode(
                index: builder.index,
                name: builder.rsmNode.name,
                children: childNodes,
                vertices: builder.rsmNode.vertices,
                textureVertices: builder.rsmNode.textureVertices,
                faces: builder.rsmNode.faces,
                textures: builder.rsmNode.textures,
                position: builder.rsmNode.position,
                rotationAngle: builder.rsmNode.rotationAngle,
                rotationAxis: builder.rsmNode.rotationAxis,
                scale: builder.rsmNode.scale,
                offset: builder.rsmNode.offset,
                transformMatrix: builder.rsmNode.transformMatrix,
                positionKeyframes: builder.positionKeyframes,
                rotationKeyframes: builder.rsmNode.rotationKeyframes,
                scaleKeyframes: builder.rsmNode.scaleKeyframes,
                meshes: builder.meshes
            )
            for child in childNodes {
                child.parent = node
            }
            nodesByIndex[builder.index] = node
            return node
        }
        let rootNode = rootBuilder.map(materialize)
        for builder in builders where builder.parent == nil && builder !== rootBuilder {
            _ = materialize(builder)
        }
        let nodes = nodesByIndex.compactMap(\.self)

        return Result(
            rootNode: rootNode,
            nodes: nodes,
            boundingBox: boundingBox,
            assetTransformMatrix: assetTransformMatrix
        )
    }
}

private final class RSMModelNodeBuilder {
    let rsmNode: RSM.Node
    var positionKeyframes: [RSMModelPositionKeyframe]
    weak var parent: RSMModelNodeBuilder?
    var children: [RSMModelNodeBuilder] = []
    var index: Int = -1
    var meshes: [RSMModelNodeMesh] = []

    init(
        rsmNode: RSM.Node,
        positionKeyframes: [RSMModelPositionKeyframe]
    ) {
        self.rsmNode = rsmNode
        self.positionKeyframes = positionKeyframes
    }
}

// MARK: - Rest-pose helpers

private func restPoseTransformForChildren(_ node: RSM.Node) -> simd_float4x4 {
    var m = matrix_identity_float4x4
    m = matrix_translate(m, node.position)
    let quaternion: simd_quatf
    if node.rotationKeyframes.isEmpty {
        quaternion = simd_quatf(angle: node.rotationAngle, axis: node.rotationAxis)
    } else {
        quaternion = node.rotationKeyframes[0].quaternion
    }
    m *= simd_float4x4(quaternion)
    m = matrix_scale(m, node.scale)
    return m
}

// MARK: - Node mesh compilation

private func compileNodeMeshes(
    rsmNode: RSM.Node,
    shadeType: Int32,
    alpha: UInt8,
    positionMatrix: simd_float4x4,
    normalMatrix: simd_float4x4
) -> [RSMModelNodeMesh] {
    var shadeGroup = [[SIMD3<Float>]](repeating: [], count: 32)
    var shadeGroupUsed = [Bool](repeating: false, count: 32)

    var vertices: [SIMD3<Float>] = []
    vertices.reserveCapacity(rsmNode.vertices.count)
    for vertex in rsmNode.vertices {
        let transformed = positionMatrix * SIMD4<Float>(vertex, 1)
        vertices.append([transformed.x, transformed.y, transformed.z])
    }

    var faceNormals = [SIMD3<Float>](repeating: .zero, count: rsmNode.faces.count)

    var verticesByTexture = [Int32 : [RSMModelVertex]]()
    for textureIndex in 0..<rsmNode.textures.count {
        verticesByTexture[Int32(textureIndex)] = []
    }

    switch shadeType {
    case RSM.ShadingType.none.rawValue:
        calcNormal_NONE(out: &faceNormals)
        generate_mesh_FLAT(
            rsmNode: rsmNode,
            vert: vertices,
            norm: faceNormals,
            alpha: alpha,
            mesh: &verticesByTexture
        )
    case RSM.ShadingType.flat.rawValue:
        calcNormal_FLAT(
            rsmNode: rsmNode,
            out: &faceNormals,
            normalMat: normalMatrix,
            groupUsed: &shadeGroupUsed
        )
        generate_mesh_FLAT(
            rsmNode: rsmNode,
            vert: vertices,
            norm: faceNormals,
            alpha: alpha,
            mesh: &verticesByTexture
        )
    case RSM.ShadingType.smooth.rawValue:
        calcNormal_FLAT(
            rsmNode: rsmNode,
            out: &faceNormals,
            normalMat: normalMatrix,
            groupUsed: &shadeGroupUsed
        )
        calcNormal_SMOOTH(
            rsmNode: rsmNode,
            normal: faceNormals,
            groupUsed: shadeGroupUsed,
            group: &shadeGroup
        )
        generate_mesh_SMOOTH(
            rsmNode: rsmNode,
            vert: vertices,
            shadeGroup: shadeGroup,
            alpha: alpha,
            mesh: &verticesByTexture
        )
    default:
        break
    }

    return rsmNode.textures.enumerated().map { (textureIndex, textureName) in
        RSMModelNodeMesh(
            textureName: textureName,
            vertices: verticesByTexture[Int32(textureIndex)] ?? []
        )
    }
}

private func calcNormal_NONE(out: inout [SIMD3<Float>]) {
    for index in 0..<out.count {
        out[index].y = -1
    }
}

private func calcNormal_FLAT(
    rsmNode: RSM.Node,
    out: inout [SIMD3<Float>],
    normalMat: simd_float4x4,
    groupUsed: inout [Bool]
) {
    for (faceIndex, face) in rsmNode.faces.enumerated() {
        let faceNormal = calcNormal(
            rsmNode.vertices[Int(face.vertexIndices[0])],
            rsmNode.vertices[Int(face.vertexIndices[1])],
            rsmNode.vertices[Int(face.vertexIndices[2])]
        )

        let transformedNormal = normalMat * SIMD4<Float>(faceNormal, 1)
        out[faceIndex] = [transformedNormal.x, transformedNormal.y, transformedNormal.z]

        if let firstSmoothGroup = face.smoothing.first {
            let smoothGroupIndex = Int(firstSmoothGroup)
            if smoothGroupIndex >= 0 && smoothGroupIndex < 32 {
                groupUsed[smoothGroupIndex] = true
            }
        }
    }
}

private func calcNormal_SMOOTH(
    rsmNode: RSM.Node,
    normal: [SIMD3<Float>],
    groupUsed: [Bool],
    group: inout [[SIMD3<Float>]]
) {
    for smoothGroupIndex in 0..<32 where groupUsed[smoothGroupIndex] {
        group[smoothGroupIndex] = [SIMD3<Float>](repeating: .zero, count: rsmNode.vertices.count)
    }

    for (faceIndex, face) in rsmNode.faces.enumerated() {
        guard let firstSmoothGroup = face.smoothing.first else {
            continue
        }
        let smoothGroupIndex = Int(firstSmoothGroup)
        guard smoothGroupIndex >= 0 && smoothGroupIndex < 32 && groupUsed[smoothGroupIndex] else {
            continue
        }

        let faceNormal = normal[faceIndex]
        guard faceNormal.x.isFinite && faceNormal.y.isFinite && faceNormal.z.isFinite else {
            continue
        }

        let i0 = Int(face.vertexIndices[0])
        let i1 = Int(face.vertexIndices[1])
        let i2 = Int(face.vertexIndices[2])

        group[smoothGroupIndex][i0] += faceNormal
        if i1 != i0 {
            group[smoothGroupIndex][i1] += faceNormal
        }
        if i2 != i0 && i2 != i1 {
            group[smoothGroupIndex][i2] += faceNormal
        }
    }

    for smoothGroupIndex in 0..<32 where groupUsed[smoothGroupIndex] {
        for vertexIndex in group[smoothGroupIndex].indices {
            let v = group[smoothGroupIndex][vertexIndex]
            let lengthSquared = simd_length_squared(v)
            if lengthSquared > 0 {
                group[smoothGroupIndex][vertexIndex] = v * (1 / sqrtf(lengthSquared))
            }
        }
    }
}

private func generate_mesh_FLAT(
    rsmNode: RSM.Node,
    vert: [SIMD3<Float>],
    norm: [SIMD3<Float>],
    alpha: UInt8,
    mesh: inout [Int32 : [RSMModelVertex]]
) {
    for (faceIndex, face) in rsmNode.faces.enumerated() {
        let textureIndex = face.textureIndex
        for vertexIndex in 0..<3 {
            let positionIndex = Int(face.vertexIndices[vertexIndex])
            let textureVertexIndex = Int(face.textureVertexIndices[vertexIndex])
            let textureVertex = rsmNode.textureVertices[textureVertexIndex]

            let vertex = RSMModelVertex(
                position: vert[positionIndex],
                normal: norm[faceIndex],
                textureCoordinate: [
                    textureVertex.u * 0.98 + 0.01,
                    textureVertex.v * 0.98 + 0.01,
                ],
                alpha: Float(alpha) / 255,
                shadeFactor: textureVertex.shaded != 0 ? 0.5 : 1
            )
            mesh[Int32(textureIndex), default: []].append(vertex)
        }
    }
}

private func generate_mesh_SMOOTH(
    rsmNode: RSM.Node,
    vert: [SIMD3<Float>],
    shadeGroup: [[SIMD3<Float>]],
    alpha: UInt8,
    mesh: inout [Int32 : [RSMModelVertex]]
) {
    for face in rsmNode.faces {
        let smoothGroupIndex = face.smoothing.first.map(Int.init)
        let normals: [SIMD3<Float>]?
        if let smoothGroupIndex, smoothGroupIndex >= 0 && smoothGroupIndex < 32 && !shadeGroup[smoothGroupIndex].isEmpty {
            normals = shadeGroup[smoothGroupIndex]
        } else {
            normals = nil
        }
        let textureIndex = face.textureIndex
        for vertexIndex in 0..<3 {
            let positionIndex = Int(face.vertexIndices[vertexIndex])
            let textureVertexIndex = Int(face.textureVertexIndices[vertexIndex])
            let textureVertex = rsmNode.textureVertices[textureVertexIndex]

            let vertex = RSMModelVertex(
                position: vert[positionIndex],
                normal: normals?[positionIndex] ?? [0, -1, 0],
                textureCoordinate: [
                    textureVertex.u * 0.98 + 0.01,
                    textureVertex.v * 0.98 + 0.01,
                ],
                alpha: Float(alpha) / 255,
                shadeFactor: textureVertex.shaded != 0 ? 0.5 : 1
            )
            mesh[Int32(textureIndex), default: []].append(vertex)
        }
    }
}
