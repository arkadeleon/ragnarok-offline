//
//  RSW.swift
//  RagnarokFileFormats
//
//  Created by Leon Li on 2020/5/19.
//

import BinaryIO
import Foundation
import RagnarokCore

public struct RSW: FileFormat {
    public var header: String
    public var version: FileFormatVersion
    public var buildNumber: UInt32?
    public var flag: UInt8
    public var groundName: String
    public var terrainName: String
    public var sourceName: String
    public var water: RSW.Water?
    public var light: RSW.Light
    public var bounds: RSW.Bounds
    public var models: [RSW.Objects.Model] = []
    public var lights: [RSW.Objects.Light] = []
    public var sounds: [RSW.Objects.Sound] = []
    public var effects: [RSW.Objects.Effect] = []
    public var spatialTree: RSW.SpatialTree?

    public init(from decoder: BinaryDecoder) throws {
        header = try decoder.decode(String.self, lengthOfBytes: 4, encoding: .ascii)
        guard header == "GRSW" else {
            throw FileFormatError.invalidHeader(header, expected: "GRSW")
        }

        let major = try decoder.decode(UInt8.self)
        let minor = try decoder.decode(UInt8.self)
        version = FileFormatVersion(major: major, minor: minor)

        if version >= "2.5" {
            buildNumber = try decoder.decode(UInt32.self)
        } else {
            buildNumber = nil
        }

        if version >= "2.2" {
            flag = try decoder.decode(UInt8.self)
        } else {
            flag = 0
        }

        // Unused legacy INI filename.
        _ = try decoder.decode(String.self, lengthOfBytes: 40, encoding: .ascii)
        groundName = try decoder.decode(String.self, lengthOfBytes: 40, encoding: .ascii)
        if version >= "1.4" {
            terrainName = try decoder.decode(String.self, lengthOfBytes: 40, encoding: .ascii)
        } else {
            terrainName = ""
        }
        sourceName = try decoder.decode(String.self, lengthOfBytes: 40, encoding: .ascii)

        if version < "2.6" {
            water = try decoder.decode(RSW.Water.self, configuration: version)
        } else {
            water = nil
        }

        light = try decoder.decode(RSW.Light.self, configuration: version)

        bounds = try decoder.decode(RSW.Bounds.self, configuration: version)

        if version >= "2.7", let buildNumber, buildNumber >= 221 {
            let count = try decoder.decode(Int32.self)
            for _ in 0..<count {
                // Unknown data
                _ = try decoder.decode(Int32.self)
            }
        }

        let objectCount = try decoder.decode(Int32.self)

        for _ in 0..<objectCount {
            let objectType = try RSW.Objects.ObjectType(rawValue: decoder.decode(Int32.self))
            switch objectType {
            case .model:
                let configuration = RSW.Objects.Model.BinaryDecodingConfiguration(
                    version: version,
                    buildNumber: buildNumber
                )
                let model = try decoder.decode(RSW.Objects.Model.self, configuration: configuration)
                models.append(model)
            case .light:
                let light = try decoder.decode(RSW.Objects.Light.self, configuration: version)
                lights.append(light)
            case .sound:
                let sound = try decoder.decode(RSW.Objects.Sound.self, configuration: version)
                sounds.append(sound)
            case .effect:
                let effect = try decoder.decode(RSW.Objects.Effect.self, configuration: version)
                effects.append(effect)
            default:
                break
            }
        }

        if version >= "2.1" {
            spatialTree = try decoder.decode(RSW.SpatialTree.self, configuration: 0)
        } else {
            spatialTree = nil
        }
    }
}

extension RSW {
    public struct Water: BinaryDecodableWithConfiguration, Sendable {
        public var level: Float
        public var type: Int32
        public var waveHeight: Float
        public var waveSpeed: Float
        public var wavePitch: Float
        public var animationSpeed: Int32

        public init(from decoder: BinaryDecoder, configuration version: FileFormatVersion) throws {
            if version >= "1.3" {
                level = try decoder.decode(Float.self)
            } else {
                level = 0
            }

            if version >= "1.8" {
                type = try decoder.decode(Int32.self)
                waveHeight = try decoder.decode(Float.self)
                waveSpeed = try decoder.decode(Float.self)
                wavePitch = try decoder.decode(Float.self)
            } else {
                type = 0
                waveHeight = 1
                waveSpeed = 2
                wavePitch = 50
            }

            if version >= "1.9" {
                animationSpeed = try decoder.decode(Int32.self)
            } else {
                animationSpeed = 3
            }
        }
    }
}

extension RSW {
    public struct Light: BinaryDecodableWithConfiguration, Sendable {
        public struct DiffuseColor: BinaryDecodable, Sendable {
            public var red: Float
            public var green: Float
            public var blue: Float

            public init(red: Float, green: Float, blue: Float) {
                self.red = red
                self.green = green
                self.blue = blue
            }

            public init(from decoder: BinaryDecoder) throws {
                red = try decoder.decode(Float.self)
                green = try decoder.decode(Float.self)
                blue = try decoder.decode(Float.self)
            }
        }

        public struct AmbientColor: BinaryDecodable, Sendable {
            public var red: Float
            public var green: Float
            public var blue: Float

            public init(red: Float, green: Float, blue: Float) {
                self.red = red
                self.green = green
                self.blue = blue
            }

            public init(from decoder: BinaryDecoder) throws {
                red = try decoder.decode(Float.self)
                green = try decoder.decode(Float.self)
                blue = try decoder.decode(Float.self)
            }
        }

        public var longitude: Int32
        public var latitude: Int32
        public var diffuse: RSW.Light.DiffuseColor
        public var ambient: RSW.Light.AmbientColor
        public var opacity: Float

        public init(from decoder: BinaryDecoder, configuration version: FileFormatVersion) throws {
            if version >= "1.5" {
                longitude = try decoder.decode(Int32.self)
                latitude = try decoder.decode(Int32.self)
                diffuse = try decoder.decode(RSW.Light.DiffuseColor.self)
                ambient = try decoder.decode(RSW.Light.AmbientColor.self)
            } else {
                longitude = 45
                latitude = 45
                diffuse = RSW.Light.DiffuseColor(red: 1, green: 1, blue: 1)
                ambient = RSW.Light.AmbientColor(red: 0.3, green: 0.3, blue: 0.3)
            }

            if version >= "1.7" {
                opacity = try decoder.decode(Float.self)
            } else {
                opacity = 1
            }
        }
    }
}

extension RSW {
    public struct Bounds: BinaryDecodableWithConfiguration, Sendable {
        public var top: Int32
        public var bottom: Int32
        public var left: Int32
        public var right: Int32

        public init(from decoder: BinaryDecoder, configuration version: FileFormatVersion) throws {
            if version >= "1.6" {
                top = try decoder.decode(Int32.self)
                bottom = try decoder.decode(Int32.self)
                left = try decoder.decode(Int32.self)
                right = try decoder.decode(Int32.self)
            } else {
                top = -500
                bottom = 500
                left = -500
                right = 500
            }
        }
    }
}

extension RSW {
    public enum Objects {
        public enum ObjectType: Int32 {
            case model = 1
            case light = 2
            case sound = 3
            case effect = 4
        }

        public struct Model: BinaryDecodableWithConfiguration, Sendable {
            public struct BinaryDecodingConfiguration {
                public var version: FileFormatVersion
                public var buildNumber: UInt32?
            }

            public var name: String
            public var animation: Int32
            public var animationSpeed: Float
            public var animationType: Int32
            public var flag: UInt8
            public var index: Int32
            public var modelName: String
            public var nodeName: String
            public var position: SIMD3<Float>
            public var rotation: SIMD3<Float>
            public var scale: SIMD3<Float>

            public init(from decoder: BinaryDecoder, configuration: BinaryDecodingConfiguration) throws {
                let version = configuration.version

                if version >= "1.3" {
                    name = try decoder.decode(String.self, lengthOfBytes: 40, encoding: .dosKorean, fallbackEncoding: .isoLatin1)
                    animation = try decoder.decode(Int32.self)
                    animationSpeed = try decoder.decode(Float.self)
                    animationType = try decoder.decode(Int32.self)

                    if version >= "2.6", version.major > 2 || (configuration.buildNumber ?? 0) >= 186 {
                        flag = try decoder.decode(UInt8.self)
                    } else {
                        flag = 0
                    }

                    if version >= "2.7" {
                        index = try decoder.decode(Int32.self)
                    } else {
                        index = -1
                    }

                    if animationSpeed > 100 || animationSpeed <= 0 {
                        animationSpeed = 1
                    }
                } else {
                    name = ""
                    animation = 0
                    animationSpeed = 1
                    animationType = 0
                    flag = 0
                    index = -1
                }

                modelName = try decoder.decode(String.self, lengthOfBytes: 80, encoding: .dosKorean, fallbackEncoding: .isoLatin1)
                nodeName = try decoder.decode(String.self, lengthOfBytes: 80, encoding: .dosKorean, fallbackEncoding: .isoLatin1)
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
                scale = try [
                    decoder.decode(Float.self),
                    decoder.decode(Float.self),
                    decoder.decode(Float.self),
                ]
            }
        }

        public struct Light: BinaryDecodableWithConfiguration, Sendable {
            public var name: String
            public var position: SIMD3<Float>
            public var diffuseRed: Int32
            public var diffuseGreen: Int32
            public var diffuseBlue: Int32
            public var range: Float

            public init(from decoder: BinaryDecoder, configuration version: FileFormatVersion) throws {
                name = try decoder.decode(String.self, lengthOfBytes: 80, encoding: .dosKorean, fallbackEncoding: .isoLatin1)
                position = try [
                    decoder.decode(Float.self),
                    decoder.decode(Float.self),
                    decoder.decode(Float.self),
                ]
                diffuseRed = try decoder.decode(Int32.self)
                diffuseGreen = try decoder.decode(Int32.self)
                diffuseBlue = try decoder.decode(Int32.self)
                range = try decoder.decode(Float.self)
            }
        }

        public struct Sound: BinaryDecodableWithConfiguration, Sendable {
            public var name: String
            public var filename: String
            public var position: SIMD3<Float>
            public var volume: Float
            public var width: Int32
            public var height: Int32
            public var range: Float
            public var cycle: Float

            public init(from decoder: BinaryDecoder, configuration version: FileFormatVersion) throws {
                name = try decoder.decode(String.self, lengthOfBytes: 80, encoding: .dosKorean, fallbackEncoding: .isoLatin1)
                filename = try decoder.decode(String.self, lengthOfBytes: 80, encoding: .dosKorean, fallbackEncoding: .isoLatin1)
                position = try [
                    decoder.decode(Float.self),
                    decoder.decode(Float.self),
                    decoder.decode(Float.self),
                ]
                volume = try decoder.decode(Float.self)
                width = try decoder.decode(Int32.self)
                height = try decoder.decode(Int32.self)
                range = try decoder.decode(Float.self)

                if version >= "2.0" {
                    cycle = try decoder.decode(Float.self)
                } else {
                    cycle = 4
                }
            }
        }

        public struct Effect: BinaryDecodableWithConfiguration, Sendable {
            public var name: String
            public var position: SIMD3<Float>
            public var id: Int32
            public var delay: Float
            public var parameters: SIMD4<Float>

            public init(from decoder: BinaryDecoder, configuration version: FileFormatVersion) throws {
                name = try decoder.decode(String.self, lengthOfBytes: 80, encoding: .dosKorean, fallbackEncoding: .isoLatin1)
                position = try [
                    decoder.decode(Float.self),
                    decoder.decode(Float.self),
                    decoder.decode(Float.self),
                ]
                id = try decoder.decode(Int32.self)
                delay = try decoder.decode(Float.self)
                parameters = try [
                    decoder.decode(Float.self),
                    decoder.decode(Float.self),
                    decoder.decode(Float.self),
                    decoder.decode(Float.self),
                ]
            }
        }
    }
}

extension RSW {
    public struct SpatialTree: BinaryDecodableWithConfiguration, Sendable {
        public var maximum: SIMD3<Float>
        public var minimum: SIMD3<Float>
        public var halfSize: SIMD3<Float>
        public var center: SIMD3<Float>
        public var children: [RSW.SpatialTree]

        public init(from decoder: BinaryDecoder, configuration depth: Int) throws {
            maximum = try [
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
            ]
            minimum = try [
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
            ]
            halfSize = try [
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
            ]
            center = try [
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
            ]

            if depth < 5 {
                var children: [RSW.SpatialTree] = []
                children.reserveCapacity(4)
                for _ in 0..<4 {
                    let child = try decoder.decode(RSW.SpatialTree.self, configuration: depth + 1)
                    children.append(child)
                }
                self.children = children
            } else {
                children = []
            }
        }
    }
}
