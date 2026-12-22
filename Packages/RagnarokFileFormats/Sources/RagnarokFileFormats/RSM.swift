//
//  RSM.swift
//  RagnarokFileFormats
//
//  Created by Leon Li on 2020/5/12.
//

import BinaryIO
import Foundation
import RagnarokCore
import simd

public struct RSM: FileFormat {
    public var header: String
    public var version: FileFormatVersion
    public var framesPerSecond: Float
    public var animationLength: Int32
    public var shadeType: Int32
    public var alpha: UInt8
    public var rootNodeNames: [String] = []
    public var nodes: [RSM.Node] = []
    public var volumes: [RSM.Volume] = []

    public init(from decoder: BinaryDecoder) throws {
        header = try decoder.decode(String.self, lengthOfBytes: 4, encoding: .ascii)
        guard header == "GRSM" else {
            throw FileFormatError.invalidHeader(header, expected: "GRSM")
        }

        let major = try decoder.decode(UInt8.self)
        let minor = try decoder.decode(UInt8.self)
        version = FileFormatVersion(major: major, minor: minor)
        guard version >= "1.1" else {
            throw FileFormatError.unsupportedVersion(version.description)
        }

        framesPerSecond = 1000
        animationLength = try decoder.decode(Int32.self)

        shadeType = try decoder.decode(Int32.self)

        if version >= "1.4" {
            alpha = try decoder.decode(UInt8.self)
        } else {
            alpha = 255
        }

        var textures: [String] = []

        if version >= "2.3" {
            framesPerSecond = try decoder.decode(Float.self)

            let rootNodeCount = try decoder.decode(Int32.self)
            for _ in 0..<rootNodeCount {
                let nodeNameLength = try decoder.decode(Int32.self)
                let rootNodeName = try decoder.decode(String.self, lengthOfBytes: Int(nodeNameLength), encoding: .dosKorean, fallbackEncoding: .isoLatin1)
                rootNodeNames.append(rootNodeName)
            }
        } else if version >= "2.1" {
            framesPerSecond = try decoder.decode(Float.self)

            let textureCount = try decoder.decode(Int32.self)
            for _ in 0..<textureCount {
                let textureNameLength = try decoder.decode(Int32.self)
                let textureName = try decoder.decode(String.self, lengthOfBytes: Int(textureNameLength), encoding: .dosKorean, fallbackEncoding: .isoLatin1)
                textures.append(textureName)
            }

            let rootNodeCount = try decoder.decode(Int32.self)
            for _ in 0..<rootNodeCount {
                let nodeNameLength = try decoder.decode(Int32.self)
                let rootNodeName = try decoder.decode(String.self, lengthOfBytes: Int(nodeNameLength), encoding: .dosKorean, fallbackEncoding: .isoLatin1)
                rootNodeNames.append(rootNodeName)
            }
        } else {
            // Reserved
            _ = try decoder.decode([UInt8].self, count: 16)

            let textureCount = try decoder.decode(Int32.self)
            for _ in 0..<textureCount {
                let textureName = try decoder.decode(String.self, lengthOfBytes: 40, encoding: .dosKorean, fallbackEncoding: .isoLatin1)
                textures.append(textureName)
            }

            let rootNodeName = try decoder.decode(String.self, lengthOfBytes: 40, encoding: .dosKorean, fallbackEncoding: .isoLatin1)
            rootNodeNames.append(rootNodeName)
        }

        let nodeCount = try decoder.decode(Int32.self)
        for _ in 0..<nodeCount {
            let configuration = RSM.Node.BinaryDecodingConfiguration(version: version, textures: textures)
            let node = try decoder.decode(RSM.Node.self, configuration: configuration)
            nodes.append(node)
        }

        if rootNodeNames.isEmpty, let firstNode = nodes.first {
            rootNodeNames.append(firstNode.name)
        }

        if version >= "1.2", decoder.bytesRemaining > 0 {
            let volumeCount = try decoder.decode(Int32.self)
            for _ in 0..<volumeCount {
                let volume = try decoder.decode(RSM.Volume.self, configuration: version)
                volumes.append(volume)
            }
        }
    }
}

extension RSM {
    public enum ShadingType: Int32, Sendable {
        case none = 0
        case flat = 1
        case smooth = 2
    }
}

extension RSM {
    public struct Node: BinaryDecodableWithConfiguration, Sendable {
        public struct BinaryDecodingConfiguration {
            public var version: FileFormatVersion
            public var textures: [String]
        }

        public struct TextureVertex: Sendable {
            public var shaded: UInt32
            public var u: Float
            public var v: Float
        }

        public var name: String
        public var parentName: String

        public var textures: [String] = []

        public var transformMatrix: simd_float3x3
        public var offset: SIMD3<Float>
        public var position: SIMD3<Float>
        public var rotationAngle: Float
        public var rotationAxis: SIMD3<Float>
        public var scale: SIMD3<Float>

        public var vertices: [SIMD3<Float>] = []
        public var textureVertices: [RSM.Node.TextureVertex] = []

        public var faces: [RSM.Face] = []

        public var scaleKeyframes: [RSM.Node.ScaleKeyframe] = []
        public var rotationKeyframes: [RSM.Node.RotationKeyframe] = []
        public var positionKeyframes: [RSM.Node.PositionKeyframe] = []
        public var textureAnimations: [RSM.Node.TextureAnimation] = []

        public init(from decoder: BinaryDecoder, configuration: BinaryDecodingConfiguration) throws {
            let version = configuration.version

            if version >= "2.1" {
                let nameLength = try decoder.decode(Int32.self)
                name = try decoder.decode(String.self, lengthOfBytes: Int(nameLength), encoding: .dosKorean, fallbackEncoding: .isoLatin1)

                let parentNameLength = try decoder.decode(Int32.self)
                parentName = try decoder.decode(String.self, lengthOfBytes: Int(parentNameLength), encoding: .dosKorean, fallbackEncoding: .isoLatin1)
            } else {
                name = try decoder.decode(String.self, lengthOfBytes: 40, encoding: .dosKorean, fallbackEncoding: .isoLatin1)
                parentName = try decoder.decode(String.self, lengthOfBytes: 40, encoding: .dosKorean, fallbackEncoding: .isoLatin1)
            }

            if version >= "2.3" {
                let textureCount = try decoder.decode(Int32.self)
                for _ in 0..<textureCount {
                    let textureNameLength = try decoder.decode(Int32.self)
                    let textureName = try decoder.decode(String.self, lengthOfBytes: Int(textureNameLength), encoding: .dosKorean, fallbackEncoding: .isoLatin1)
                    textures.append(textureName)
                }
            } else {
                let textureCount = try decoder.decode(Int32.self)
                for _ in 0..<textureCount {
                    let textureIndex = try decoder.decode(Int32.self)
                    let textureName = configuration.textures[Int(textureIndex)]
                    textures.append(textureName)
                }
            }

            let col0: SIMD3<Float> = try [
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
            ]
            let col1: SIMD3<Float> = try [
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
            ]
            let col2: SIMD3<Float> = try [
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
            ]
            transformMatrix = simd_float3x3(col0, col1, col2)

            offset = try [
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
            ]

            if version >= "2.1" {
                position = [0, 0, 0]
                rotationAngle = 0
                rotationAxis = [0, 0, 0]
                scale = [1, 1, 1]
            } else {
                position = try [
                    decoder.decode(Float.self),
                    decoder.decode(Float.self),
                    decoder.decode(Float.self),
                ]
                rotationAngle = try decoder.decode(Float.self)
                rotationAxis = try [
                    decoder.decode(Float.self),
                    decoder.decode(Float.self),
                    decoder.decode(Float.self),
                ]
                scale = try [
                    decoder.decode(Float.self),
                    decoder.decode(Float.self),
                    decoder.decode(Float.self),
                ]
            }

            let vertexCount = try decoder.decode(Int32.self)
            for _ in 0..<vertexCount {
                let vertex: SIMD3<Float> = try [
                    decoder.decode(Float.self),
                    decoder.decode(Float.self),
                    decoder.decode(Float.self),
                ]
                vertices.append(vertex)
            }

            let textureVertexCount = try decoder.decode(Int32.self)
            for _ in 0..<textureVertexCount {
                let shaded: UInt32
                if version >= "1.2" {
                    shaded = try decoder.decode(UInt32.self)
                } else {
                    shaded = 0xffffffff
                }
                let u = try decoder.decode(Float.self)
                let v = try decoder.decode(Float.self)
                let textureVertex = RSM.Node.TextureVertex(shaded: shaded, u: u, v: v)
                textureVertices.append(textureVertex)
            }

            let faceCount = try decoder.decode(Int32.self)
            for _ in 0..<faceCount {
                let face = try decoder.decode(RSM.Face.self, configuration: version)
                faces.append(face)
            }

            if version >= "2.1" {
                let scaleKeyframeCount = try decoder.decode(Int32.self)
                for _ in 0..<scaleKeyframeCount {
                    let keyframe = try decoder.decode(RSM.Node.ScaleKeyframe.self)
                    scaleKeyframes.append(keyframe)
                }
            }

            let rotationKeyframeCount = try decoder.decode(Int32.self)
            for _ in 0..<rotationKeyframeCount {
                let keyframe = try decoder.decode(RSM.Node.RotationKeyframe.self)
                rotationKeyframes.append(keyframe)
            }

            if version >= "2.1" {
                let positionKeyframeCount = try decoder.decode(Int32.self)
                for _ in 0..<positionKeyframeCount {
                    let keyframe = try decoder.decode(RSM.Node.PositionKeyframe.self)
                    positionKeyframes.append(keyframe)
                }
            }

            if version >= "2.3" {
                let textureAnimationCount = try decoder.decode(Int32.self)
                for _ in 0..<textureAnimationCount {
                    let textureAnimation = try decoder.decode(RSM.Node.TextureAnimation.self)
                    textureAnimations.append(textureAnimation)
                }
            }
        }
    }
}

extension RSM {
    public struct Face: BinaryDecodableWithConfiguration, Sendable {
        public var vertexIndices: SIMD3<UInt16>
        public var textureVertexIndices: SIMD3<UInt16>
        public var textureIndex: UInt16
        public var padding: UInt16
        public var twoSided: UInt32
        public var smoothing: [Int32] = []

        public init(from decoder: BinaryDecoder, configuration version: FileFormatVersion) throws {
            var length: UInt32 = 0
            if version >= "2.2" {
                length = try decoder.decode(UInt32.self)
            }

            vertexIndices = try [
                decoder.decode(UInt16.self),
                decoder.decode(UInt16.self),
                decoder.decode(UInt16.self),
            ]
            textureVertexIndices = try [
                decoder.decode(UInt16.self),
                decoder.decode(UInt16.self),
                decoder.decode(UInt16.self),
            ]
            textureIndex = try decoder.decode(UInt16.self)
            padding = try decoder.decode(UInt16.self)
            twoSided = try decoder.decode(UInt32.self)

            if version >= "2.2" {
                let remainingBytes = Int(length) - 20
                if remainingBytes > 0 {
                    let smoothingCount = remainingBytes / 4
                    for _ in 0..<smoothingCount {
                        let smooth = try decoder.decode(Int32.self)
                        smoothing.append(smooth)
                    }
                    let trailingBytes = remainingBytes % 4
                    if trailingBytes > 0 {
                        _ = try decoder.decode([UInt8].self, count: trailingBytes)
                    }
                }
            } else if version >= "1.2" {
                let smooth = try decoder.decode(Int32.self)
                smoothing = [smooth]
            } else {
                smoothing = [0]
            }
        }
    }
}

extension RSM.Node {
    public struct ScaleKeyframe: BinaryDecodable, Sendable {
        public var frame: Int32
        public var scale: SIMD3<Float>
        public var data: Float

        public init(from decoder: BinaryDecoder) throws {
            frame = try decoder.decode(Int32.self)
            scale = try [
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
            ]
            data = try decoder.decode(Float.self)
        }
    }

    public struct RotationKeyframe: BinaryDecodable, Sendable {
        public var frame: Int32
        public var quaternion: simd_quatf

        public init(from decoder: BinaryDecoder) throws {
            frame = try decoder.decode(Int32.self)
            quaternion = try simd_quatf(
                ix: decoder.decode(Float.self),
                iy: decoder.decode(Float.self),
                iz: decoder.decode(Float.self),
                r: decoder.decode(Float.self)
            )
        }
    }

    public struct PositionKeyframe: BinaryDecodable, Sendable {
        public var frame: Int32
        public var position: SIMD3<Float>
        public var data: Float

        public init(from decoder: BinaryDecoder) throws {
            frame = try decoder.decode(Int32.self)
            position = try [
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
            ]
            data = try decoder.decode(Float.self)
        }
    }

    public struct TextureAnimation: BinaryDecodable, Sendable {
        public var textureIndex: Int32
        public var channels: [RSM.Node.TextureChannel] = []

        public init(from decoder: BinaryDecoder) throws {
            textureIndex = try decoder.decode(Int32.self)

            let channelCount = try decoder.decode(Int32.self)
            for _ in 0..<channelCount {
                let channel = try decoder.decode(RSM.Node.TextureChannel.self)
                channels.append(channel)
            }
        }
    }

    public struct TextureChannel: BinaryDecodable, Sendable {
        public struct ID: RawRepresentable, Hashable, Sendable {
            /// U offset (default `0`).
            public static let uOffset = ID(rawValue: 0)
            /// V offset (default `0`).
            public static let vOffset = ID(rawValue: 1)
            /// U scale (default `1`).
            public static let uScale = ID(rawValue: 2)
            /// V scale (default `1`).
            public static let vScale = ID(rawValue: 3)
            /// Rotation angle in radians around UV center `(0.5, 0.5)` (default `0`).
            public static let rotation = ID(rawValue: 4)

            public var rawValue: Int32

            public init(rawValue: Int32) {
                self.rawValue = rawValue
            }
        }

        public var id: ID
        public var keyframes: [RSM.Node.TextureKeyframe] = []

        public init(from decoder: BinaryDecoder) throws {
            let rawID = try decoder.decode(Int32.self)
            id = ID(rawValue: rawID)

            let keyframeCount = try decoder.decode(Int32.self)
            for _ in 0..<keyframeCount {
                let keyframe = try decoder.decode(RSM.Node.TextureKeyframe.self)
                keyframes.append(keyframe)
            }
        }
    }

    public struct TextureKeyframe: BinaryDecodable, Sendable {
        public var frame: Int32
        public var value: Float

        public init(from decoder: BinaryDecoder) throws {
            frame = try decoder.decode(Int32.self)
            value = try decoder.decode(Float.self)
        }
    }
}

extension RSM {
    public struct Volume: BinaryDecodableWithConfiguration, Sendable {
        public var size: SIMD3<Float>
        public var position: SIMD3<Float>
        public var rotation: SIMD3<Float>
        public var flag: Int32

        public init(from decoder: BinaryDecoder, configuration version: FileFormatVersion) throws {
            size = try [
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
            ]
            position = try [
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
            ]
            rotation = try [
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
            ]

            if version >= "2.1" {
                // Skip runtime-cached corners (8 * 12), transform (48), and inverseTransform (48)
                _ = try decoder.decode([UInt8].self, count: 192)
                flag = try decoder.decode(Int32.self)
            } else if version >= "1.3" {
                flag = try decoder.decode(Int32.self)
            } else {
                flag = 0
            }
        }
    }
}
