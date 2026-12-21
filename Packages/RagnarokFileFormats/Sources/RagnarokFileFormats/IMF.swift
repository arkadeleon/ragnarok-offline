//
//  IMF.swift
//  RagnarokFileFormats
//
//  Created by Leon Li on 2025/3/14.
//

import BinaryIO
import Foundation

public struct IMF: FileFormat {
    public var version: Float
    public var checksum: Int32
    public var layers: [IMF.Layer] = []

    public init(from decoder: BinaryDecoder) throws {
        version = try decoder.decode(Float.self)
        guard version >= 1.01 else {
            throw FileFormatError.unsupportedVersion("\(version)")
        }

        checksum = try decoder.decode(Int32.self)

        let maxLayer = try decoder.decode(Int32.self)
        if maxLayer >= 0 {
            for _ in 0...maxLayer {
                let layer = try decoder.decode(IMF.Layer.self)
                layers.append(layer)
            }
        }
    }
}

extension IMF {
    public struct Layer: BinaryDecodable, Sendable {
        public var actions: [IMF.Action] = []

        public init(from decoder: BinaryDecoder) throws {
            let actionCount = try decoder.decode(Int32.self)

            for _ in 0..<actionCount {
                let action = try decoder.decode(IMF.Action.self)
                actions.append(action)
            }
        }
    }
}

extension IMF {
    public struct Action: BinaryDecodable, Sendable {
        public var motions: [IMF.Motion] = []

        public init(from decoder: BinaryDecoder) throws {
            let motionCount = try decoder.decode(Int32.self)

            for _ in 0..<motionCount {
                let motion = try decoder.decode(IMF.Motion.self)
                motions.append(motion)
            }
        }
    }
}

extension IMF {
    public struct Motion: BinaryDecodable, Sendable {
        public var priority: Int32
        public var cx: Int32
        public var cy: Int32

        public init(from decoder: BinaryDecoder) throws {
            priority = try decoder.decode(Int32.self)
            cx = try decoder.decode(Int32.self)
            cy = try decoder.decode(Int32.self)
        }
    }
}

extension IMF {
    public func priority(at indexPath: IndexPath) -> Int32? {
        let layerIndex = indexPath[0]
        let actionIndex = indexPath[1]
        let motionIndex = indexPath[2]

        guard layers.indices.contains(layerIndex) else {
            return nil
        }

        let layer = layers[layerIndex]
        guard layer.actions.indices.contains(actionIndex) else {
            return nil
        }

        let action = layer.actions[actionIndex]
        guard action.motions.indices.contains(motionIndex) else {
            return nil
        }

        let motion = action.motions[motionIndex]
        return motion.priority
    }
}
