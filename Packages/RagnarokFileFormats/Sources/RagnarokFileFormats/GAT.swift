//
//  GAT.swift
//  RagnarokFileFormats
//
//  Created by Leon Li on 2020/5/16.
//

import BinaryIO
import Foundation

public struct GAT: FileFormat {
    public var header: String
    public var version: FileFormatVersion
    public var columns: Int32
    public var rows: Int32
    public var cells: [GAT.Cell] = []

    public init(from decoder: BinaryDecoder) throws {
        header = try decoder.decode(String.self, lengthOfBytes: 4, encoding: .ascii)
        guard header == "GRAT" else {
            throw FileFormatError.invalidHeader(header, expected: "GRAT")
        }

        let major = try decoder.decode(UInt8.self)
        let minor = try decoder.decode(UInt8.self)
        version = FileFormatVersion(major: major, minor: minor)

        guard version >= "1.0" else {
            throw FileFormatError.unsupportedVersion(version.description)
        }

        columns = try decoder.decode(Int32.self)
        rows = try decoder.decode(Int32.self)

        for _ in 0..<(columns * rows) {
            let cell = try decoder.decode(GAT.Cell.self, configuration: version)
            cells.append(cell)
        }
    }
}

extension GAT {
    public struct CellType: RawRepresentable, Hashable, Sendable {
        public static let blocked = GAT.CellType(rawValue: 1)
        public static let cliff = GAT.CellType(rawValue: 5)

        public var rawValue: UInt32

        public init(rawValue: UInt32) {
            self.rawValue = rawValue
        }
    }

    public struct Cell: BinaryDecodableWithConfiguration, Sendable {
        public var bottomLeftAltitude: Float
        public var bottomRightAltitude: Float
        public var topLeftAltitude: Float
        public var topRightAltitude: Float
        public var type: GAT.CellType

        public var averageAltitude: Float {
            (bottomLeftAltitude + bottomRightAltitude + topLeftAltitude + topRightAltitude) / 4
        }

        public var isWalkable: Bool {
            type != .blocked && type != .cliff
        }

        public init(from decoder: BinaryDecoder, configuration version: FileFormatVersion) throws {
            bottomLeftAltitude = try decoder.decode(Float.self)
            bottomRightAltitude = try decoder.decode(Float.self)
            topLeftAltitude = try decoder.decode(Float.self)
            topRightAltitude = try decoder.decode(Float.self)

            var rawType = try decoder.decode(UInt32.self)
            if version >= "1.3" {
                rawType &= 0x7FFFFFFF
            }
            type = GAT.CellType(rawValue: rawType)
        }
    }
}

extension GAT {
    public func cellAt(column: Int, row: Int) -> GAT.Cell? {
        guard column >= 0, column < Int(columns), row >= 0, row < Int(rows) else {
            return nil
        }

        let index = column + row * Int(columns)
        return cells[index]
    }
}
