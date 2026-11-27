//
//  EZ2STREffectTable.swift
//  RagnarokResources
//
//  Created by Leon Li on 2026/11/27.
//

import Foundation
import RagnarokCore
import RagnarokFileFormats

final public class EZ2STREffectTable: Resource {
    public static let resourcePath = ResourcePath(components: ["data", "ContentData", "EffectData", "EZ2STREffect.bson"])

    public struct Entry: Equatable, Sendable {
        public let id: Int
        public let key: String
        public let displayName: String
        public let filePath: String
        public let offsetX: Float
        public let offsetY: Float
        public let isInfinite: Bool
        public let isFloor: Bool
        public let isAboveUI: Bool
        public let soundPath: String
        public let isSoundLoop: Bool
        public let quakeDelay: Int
        public let startDelayTime: Int
        public let isToGround: Bool
    }

    public let entries: [EZ2STREffectTable.Entry]
    private let entriesByID: [Int : EZ2STREffectTable.Entry]
    private let entriesByKey: [String : EZ2STREffectTable.Entry]

    public init(entries: [EZ2STREffectTable.Entry] = []) {
        self.entries = entries
        self.entriesByID = Dictionary(uniqueKeysWithValues: entries.map { ($0.id, $0) })
        self.entriesByKey = Dictionary(uniqueKeysWithValues: entries.map { ($0.key, $0) })
    }

    public convenience init(data: Data) throws {
        let bson = try BSON(data: data)
        self.init(bson: bson)
    }

    public convenience init(bson: BSON) {
        guard let table = bson.root["EZ2STREffect"]?.documentValue else {
            self.init(entries: [])
            return
        }

        // Entries are ordered lexicographically by UTF-8 key and assigned sequential IDs starting at 0,
        // skipping entries with an empty `FilePath`.
        let sortedRecords = table.sorted(by: { $0.key < $1.key })
        var entries: [EZ2STREffectTable.Entry] = []
        var seenKeys: Set<String> = []
        entries.reserveCapacity(sortedRecords.count)

        for (rawKey, rawValue) in sortedRecords {
            guard let node = rawValue.documentValue,
                  let rawFilePath = node["FilePath"]?.stringValue,
                  !rawFilePath.isEmpty else {
                continue
            }

            let normalizedKey = K2L(rawKey).lowercased()
            guard seenKeys.insert(normalizedKey).inserted else {
                continue
            }

            let entry = EZ2STREffectTable.Entry(
                id: entries.count,
                key: normalizedKey,
                displayName: rawKey,
                filePath: K2L(rawFilePath),
                offsetX: Float(node["PosX"]?.doubleValue ?? 0),
                offsetY: Float(node["PosY"]?.doubleValue ?? 0),
                isInfinite: node["IsInfinite"]?.boolValue ?? false,
                isFloor: node["IsFloor"]?.boolValue ?? false,
                isAboveUI: node["IsAboveUI"]?.boolValue ?? false,
                soundPath: K2L(node["SoundPath"]?.stringValue ?? ""),
                isSoundLoop: node["IsSoundLoop"]?.boolValue ?? false,
                quakeDelay: node["QuakeDelay"]?.intValue ?? -1,
                startDelayTime: node["StartDelayTime"]?.intValue ?? 0,
                isToGround: node["IsToGround"]?.boolValue ?? false
            )
            entries.append(entry)
        }

        self.init(entries: entries)
    }

    public func entry(forID id: Int) -> EZ2STREffectTable.Entry? {
        entriesByID[id]
    }

    public func entry(named name: String) -> EZ2STREffectTable.Entry? {
        entriesByKey[K2L(name).lowercased()]
    }
}

extension ResourceManager {
    public func ez2strEffectTable() async -> EZ2STREffectTable {
        await cache.resource(forIdentifier: "EZ2STREffectTable") { [self] in
            do {
                let data = try await contentsOfResource(at: EZ2STREffectTable.resourcePath)
                return try EZ2STREffectTable(data: data)
            } catch {
                logger.warning("\(error)")
                return EZ2STREffectTable()
            }
        }
    }
}
