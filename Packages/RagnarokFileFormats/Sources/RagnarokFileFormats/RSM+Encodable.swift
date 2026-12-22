//
//  RSM+Encodable.swift
//  RagnarokFileFormats
//
//  Created by Leon Li on 2024/10/16.
//

extension RSM: Encodable {
    enum CodingKeys: String, CodingKey {
        case header
        case version
        case animationLength
        case framesPerSecond
        case shadeType
        case alpha
        case rootNodeNames
        case nodes
        case volumes
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(header, forKey: .header)
        try container.encode(version.description, forKey: .version)
        try container.encode(animationLength, forKey: .animationLength)
        try container.encode(framesPerSecond, forKey: .framesPerSecond)
        try container.encode(shadeType, forKey: .shadeType)
        try container.encode(alpha, forKey: .alpha)
        try container.encode(rootNodeNames, forKey: .rootNodeNames)
        try container.encode(nodes, forKey: .nodes)
        try container.encode(volumes, forKey: .volumes)
    }
}

extension RSM.Node: Encodable {
    enum CodingKeys: String, CodingKey {
        case name
        case parentName
        case textures
        case transformMatrix
        case offset
        case position
        case rotationAngle
        case rotationAxis
        case scale
        case vertices
        case textureVertices
        case faces
        case scaleKeyframes
        case rotationKeyframes
        case positionKeyframes
        case textureAnimations
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(name, forKey: .name)
        try container.encode(parentName, forKey: .parentName)
        try container.encode(textures, forKey: .textures)
        try container.encode([transformMatrix.columns.0, transformMatrix.columns.1, transformMatrix.columns.2], forKey: .transformMatrix)
        try container.encode(offset, forKey: .offset)
        try container.encode(position, forKey: .position)
        try container.encode(rotationAngle, forKey: .rotationAngle)
        try container.encode(rotationAxis, forKey: .rotationAxis)
        try container.encode(scale, forKey: .scale)
        try container.encode(vertices, forKey: .vertices)
        try container.encode(textureVertices, forKey: .textureVertices)
        try container.encode(faces, forKey: .faces)
        try container.encode(scaleKeyframes, forKey: .scaleKeyframes)
        try container.encode(rotationKeyframes, forKey: .rotationKeyframes)
        try container.encode(positionKeyframes, forKey: .positionKeyframes)
        try container.encode(textureAnimations, forKey: .textureAnimations)
    }
}

extension RSM.Node.TextureVertex: Encodable {
    enum CodingKeys: String, CodingKey {
        case shaded
        case u
        case v
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(shaded, forKey: .shaded)
        try container.encode(u, forKey: .u)
        try container.encode(v, forKey: .v)
    }
}

extension RSM.Node.ScaleKeyframe: Encodable {
    enum CodingKeys: String, CodingKey {
        case frame
        case scale
        case data
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(frame, forKey: .frame)
        try container.encode(scale, forKey: .scale)
        try container.encode(data, forKey: .data)
    }
}

extension RSM.Node.RotationKeyframe: Encodable {
    enum CodingKeys: String, CodingKey {
        case frame
        case quaternion
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(frame, forKey: .frame)
        try container.encode(quaternion.vector, forKey: .quaternion)
    }
}

extension RSM.Node.PositionKeyframe: Encodable {
    enum CodingKeys: String, CodingKey {
        case frame
        case position
        case data
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(frame, forKey: .frame)
        try container.encode(position, forKey: .position)
        try container.encode(data, forKey: .data)
    }
}

extension RSM.Node.TextureAnimation: Encodable {
    enum CodingKeys: String, CodingKey {
        case textureIndex
        case channels
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(textureIndex, forKey: .textureIndex)
        try container.encode(channels, forKey: .channels)
    }
}

extension RSM.Node.TextureChannel: Encodable {
    enum CodingKeys: String, CodingKey {
        case id
        case keyframes
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id.rawValue, forKey: .id)
        try container.encode(keyframes, forKey: .keyframes)
    }
}

extension RSM.Node.TextureKeyframe: Encodable {
    enum CodingKeys: String, CodingKey {
        case frame
        case value
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(frame, forKey: .frame)
        try container.encode(value, forKey: .value)
    }
}

extension RSM.Face: Encodable {
    enum CodingKeys: String, CodingKey {
        case vertexIndices
        case textureVertexIndices
        case textureIndex
        case padding
        case twoSided
        case smoothing
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(vertexIndices, forKey: .vertexIndices)
        try container.encode(textureVertexIndices, forKey: .textureVertexIndices)
        try container.encode(textureIndex, forKey: .textureIndex)
        try container.encode(padding, forKey: .padding)
        try container.encode(twoSided, forKey: .twoSided)
        try container.encode(smoothing, forKey: .smoothing)
    }
}

extension RSM.Volume: Encodable {
    enum CodingKeys: String, CodingKey {
        case size
        case position
        case rotation
        case flag
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(size, forKey: .size)
        try container.encode(position, forKey: .position)
        try container.encode(rotation, forKey: .rotation)
        try container.encode(flag, forKey: .flag)
    }
}
