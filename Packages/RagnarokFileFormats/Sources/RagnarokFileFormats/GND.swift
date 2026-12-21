//
//  GND.swift
//  RagnarokFileFormats
//
//  Created by Leon Li on 2020/6/22.
//

import BinaryIO
import Foundation
import RagnarokCore

public struct GND: FileFormat {
    public var header: String
    public var version: FileFormatVersion
    public var width: Int32
    public var height: Int32
    public var zoom: Float
    public var textures: [String] = []
    public var lightmapWidth: UInt32
    public var lightmapHeight: UInt32
    public var lightmaps: [GND.Lightmap] = []
    public var surfaces: [GND.Surface] = []
    public var cubes: [GND.Cube] = []
    public var water: GND.Water?

    public init(from decoder: BinaryDecoder) throws {
        header = try decoder.decode(String.self, lengthOfBytes: 4, encoding: .ascii)
        guard header == "GRGN" else {
            throw FileFormatError.invalidHeader(header, expected: "GRGN")
        }

        let major = try decoder.decode(UInt8.self)
        let minor = try decoder.decode(UInt8.self)
        version = FileFormatVersion(major: major, minor: minor)
        guard version >= "1.7" else {
            throw FileFormatError.unsupportedVersion(version.description)
        }

        width = try decoder.decode(Int32.self)
        height = try decoder.decode(Int32.self)
        zoom = try decoder.decode(Float.self)

        let textureCount = try decoder.decode(Int32.self)
        let textureNameLength = try decoder.decode(UInt32.self)

        for _ in 0..<textureCount {
            let texture = try decoder.decode(String.self, lengthOfBytes: Int(textureNameLength), encoding: .dosKorean, fallbackEncoding: .isoLatin1)
            textures.append(texture)
        }

        let lightmapCount = try decoder.decode(Int32.self)
        lightmapWidth = try decoder.decode(UInt32.self)
        lightmapHeight = try decoder.decode(UInt32.self)

        // lightmapCells: number of map cells covered per lightmap (always 1 in official maps).
        _ = try decoder.decode(UInt32.self)

        let pixelsPerLightmap = Int(lightmapWidth * lightmapHeight)
        for _ in 0..<lightmapCount {
            let lightmap = try decoder.decode(GND.Lightmap.self, configuration: pixelsPerLightmap)
            lightmaps.append(lightmap)
        }

        let surfaceCount = try decoder.decode(Int32.self)
        for _ in 0..<surfaceCount {
            let surface = try decoder.decode(GND.Surface.self)
            surfaces.append(surface)
        }

        let cubeCount = width * height
        for _ in 0..<cubeCount {
            let cube = try decoder.decode(GND.Cube.self)
            cubes.append(cube)
        }

        if version >= "1.8" {
            water = try decoder.decode(GND.Water.self, configuration: version)
        }
    }
}

extension GND {
    public struct Lightmap: BinaryDecodableWithConfiguration, Sendable {
        public struct SpecularColor: BinaryDecodable, Sendable {
            public var red: UInt8
            public var green: UInt8
            public var blue: UInt8

            public init(from decoder: BinaryDecoder) throws {
                red = try decoder.decode(UInt8.self)
                green = try decoder.decode(UInt8.self)
                blue = try decoder.decode(UInt8.self)
            }
        }

        public var intensity: [UInt8]
        public var specular: [GND.Lightmap.SpecularColor]

        public init(from decoder: BinaryDecoder, configuration pixelCount: Int) throws {
            intensity = try decoder.decode([UInt8].self, count: pixelCount)
            specular = try decoder.decode([GND.Lightmap.SpecularColor].self, count: pixelCount)
        }
    }
}

extension GND {
    public struct Surface: BinaryDecodable, Sendable {
        public var u: SIMD4<Float>
        public var v: SIMD4<Float>
        public var textureIndex: Int16
        public var lightmapIndex: UInt16
        public var color: RGBAColor

        public init(from decoder: BinaryDecoder) throws {
            u = try [
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
            ]
            v = try [
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
                decoder.decode(Float.self),
            ]

            textureIndex = try decoder.decode(Int16.self)
            lightmapIndex = try decoder.decode(UInt16.self)

            let blue = try decoder.decode(UInt8.self)
            let green = try decoder.decode(UInt8.self)
            let red = try decoder.decode(UInt8.self)
            let alpha = try decoder.decode(UInt8.self)
            color = RGBAColor(red: red, green: green, blue: blue, alpha: alpha)
        }
    }
}

extension GND {
    public struct Cube: BinaryDecodable, Sendable {
        public var bottomLeftAltitude: Float
        public var bottomRightAltitude: Float
        public var topLeftAltitude: Float
        public var topRightAltitude: Float

        public var topSurfaceIndex: Int32
        public var frontSurfaceIndex: Int32
        public var rightSurfaceIndex: Int32

        public var lowestAltitude: Float {
            [bottomLeftAltitude, bottomRightAltitude, topLeftAltitude, topRightAltitude].max()!
        }

        public init(from decoder: BinaryDecoder) throws {
            bottomLeftAltitude = try decoder.decode(Float.self)
            bottomRightAltitude = try decoder.decode(Float.self)
            topLeftAltitude = try decoder.decode(Float.self)
            topRightAltitude = try decoder.decode(Float.self)

            topSurfaceIndex = try decoder.decode(Int32.self)
            frontSurfaceIndex = try decoder.decode(Int32.self)
            rightSurfaceIndex = try decoder.decode(Int32.self)
        }
    }
}

extension GND {
    public struct Water: BinaryDecodableWithConfiguration, Sendable {
        public struct Zone: BinaryDecodable, Sendable {
            public var level: Float
            public var type: Int32
            public var waveHeight: Float
            public var waveSpeed: Float
            public var wavePitch: Float
            public var animationSpeed: Int32

            public init(
                level: Float,
                type: Int32,
                waveHeight: Float,
                waveSpeed: Float,
                wavePitch: Float,
                animationSpeed: Int32
            ) {
                self.level = level
                self.type = type
                self.waveHeight = waveHeight
                self.waveSpeed = waveSpeed
                self.wavePitch = wavePitch
                self.animationSpeed = animationSpeed
            }

            public init(from decoder: BinaryDecoder) throws {
                level = try decoder.decode(Float.self)
                type = try decoder.decode(Int32.self)
                waveHeight = try decoder.decode(Float.self)
                waveSpeed = try decoder.decode(Float.self)
                wavePitch = try decoder.decode(Float.self)
                animationSpeed = try decoder.decode(Int32.self)
            }
        }

        public var level: Float
        public var type: Int32
        public var waveHeight: Float
        public var waveSpeed: Float
        public var wavePitch: Float
        public var animationSpeed: Int32
        public var splitWidth: Int32
        public var splitHeight: Int32
        public var zones: [GND.Water.Zone] = []

        public init(from decoder: BinaryDecoder, configuration version: FileFormatVersion) throws {
            level = try decoder.decode(Float.self)
            type = try decoder.decode(Int32.self)
            waveHeight = try decoder.decode(Float.self)
            waveSpeed = try decoder.decode(Float.self)
            wavePitch = try decoder.decode(Float.self)
            animationSpeed = try decoder.decode(Int32.self)
            splitWidth = try decoder.decode(Int32.self)
            splitHeight = try decoder.decode(Int32.self)

            let zoneCount = splitWidth * splitHeight
            if version == "1.8" {
                for _ in 0..<zoneCount {
                    let level = try decoder.decode(Float.self)
                    let zone = GND.Water.Zone(
                        level: level,
                        type: type,
                        waveHeight: waveHeight,
                        waveSpeed: waveSpeed,
                        wavePitch: wavePitch,
                        animationSpeed: animationSpeed
                    )
                    zones.append(zone)
                }
            } else if version >= "1.9" {
                for _ in 0..<zoneCount {
                    let zone = try decoder.decode(GND.Water.Zone.self)
                    zones.append(zone)
                }
            }
        }
    }
}
