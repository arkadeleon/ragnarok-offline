//
//  WorldViewData.swift
//  RagnarokScript
//
//  Created by Leon Li on 2026/8/30.
//

import CoreGraphics
import RagnarokCore
import RagnarokLua
import RagnarokResources

final public class WorldViewData: Resource {
    public struct World: Equatable, Sendable {
        public var name: String
        public var imageName: String
        public var groups: [WorldViewData.Group]
    }

    public struct Group: Equatable, Sendable {

        /// Shared identifier for maps in this group.
        /// Group indices below 100 represent dungeons with an entrance; 100 and up stand on their own.
        public var index: Int

        /// The dungeon entrance on the world map, if this group represents a dungeon.
        public var entrance: WorldViewData.DungeonEntrance?

        /// The maps belonging to this group.
        public var maps: [WorldViewData.Map]

        public var isDungeon: Bool {
            entrance != nil
        }
    }

    public struct Map: Equatable, Sendable {

        /// The map name with the rsw extension, such as `prontera.rsw`.
        public var mapName: String

        public var rect: WorldViewData.Rect

        public var name: String

        /// The monster level, such as `110`. Empty for towns.
        public var monsterLevel: String
    }

    public struct DungeonEntrance: Equatable, Sendable {
        public var rect: WorldViewData.Rect

        public var name: String

        /// The monster level range, such as `110~130`.
        public var monsterLevel: String
    }

    /// Where something is drawn, in pixels of the 1280x1024 world map image.
    public struct Rect: Equatable, Sendable {
        public var left: Int
        public var top: Int
        public var right: Int
        public var bottom: Int

        public var cgRect: CGRect {
            CGRect(
                x: left,
                y: top,
                width: right - left,
                height: bottom - top
            )
        }
    }

    public let worlds: [WorldViewData.World]

    init(worlds: [WorldViewData.World] = []) {
        self.worlds = worlds
    }
}

extension ResourceManager {
    public func worldViewData() async -> WorldViewData {
        await cachedResource(forIdentifier: "WorldViewData") { [self] in
            let loader = WorldViewDataLoader()
            return await loader.worldViewData(using: self)
        }
    }
}

private struct WorldViewDataLoader {
    private let scriptNames = [
        "worldviewdata_Language",
        "worldviewdata_list",
        "worldviewdata_table",
        "worldviewdata_f",
    ]

    func worldViewData(using resourceManager: ResourceManager) async -> WorldViewData {
        let context = LuaContext()

        for scriptName in scriptNames {
            guard let script = await resourceManager.script(at: ["worldviewdata", scriptName]) else {
                return WorldViewData()
            }

            do {
                try context.load(script)
            } catch {
                logger.warning("\(error)")
                return WorldViewData()
            }
        }

        do {
            try context.evaluate("""
            function QueryWorldList(index)
                local worldName, mapTable, fieldTable, imageName = queryWorld_List(index)
                if worldName == nil then
                    return nil
                end
                return { worldName, mapTable or "", fieldTable or "", imageName or "" }
            end
            function QueryMapTable(tableName, index)
                local groupIndex, mapName, left, top, right, bottom, name, monsterLevel = querymaptable_load(tableName, index)
                if mapName == nil then
                    return nil
                end
                return { groupIndex, mapName, left, top, right, bottom, name or "", monsterLevel or "" }
            end
            function QueryFieldTable(tableName, index)
                local groupIndex, left, top, right, bottom, name, monsterLevel = queryfieldtable_load(tableName, index)
                if name == nil then
                    return nil
                end
                return { groupIndex, left, top, right, bottom, name, monsterLevel or "" }
            end
            """)
        } catch {
            logger.warning("\(error)")
            return WorldViewData()
        }

        var worlds: [WorldViewData.World] = []
        var worldIndex = 1
        while let columns = call("QueryWorldList", with: [.number(Double(worldIndex))], in: context).arrayValue {
            if let world = world(from: columns, in: context) {
                worlds.append(world)
            }
            worldIndex += 1
        }

        return WorldViewData(worlds: worlds)
    }

    // A world is `{name, map table name, dungeon entrance table name, image name}`.
    private func world(from columns: [LuaValue], in context: LuaContext) -> WorldViewData.World? {
        guard columns.count >= 4,
              let name = columns[0].stringValue,
              let mapTableName = columns[1].stringValue,
              let fieldTableName = columns[2].stringValue,
              let imageName = columns[3].stringValue else {
            return nil
        }

        var groups: [WorldViewData.Group] = []
        var groupPositionsByIndex: [Int : Int] = [:]

        if !mapTableName.isEmpty {
            var index = 1
            while let entry = call("QueryMapTable", with: [.string(mapTableName), .number(Double(index))], in: context).arrayValue {
                if let (groupIndex, map) = mapEntry(from: entry) {
                    if let position = groupPositionsByIndex[groupIndex] {
                        groups[position].maps.append(map)
                    } else {
                        groupPositionsByIndex[groupIndex] = groups.count
                        groups.append(WorldViewData.Group(index: groupIndex, entrance: nil, maps: [map]))
                    }
                }
                index += 1
            }
        }

        if !fieldTableName.isEmpty {
            var index = 1
            while let entry = call("QueryFieldTable", with: [.string(fieldTableName), .number(Double(index))], in: context).arrayValue {
                if let (groupIndex, entrance) = dungeonEntranceEntry(from: entry),
                   let position = groupPositionsByIndex[groupIndex] {
                    groups[position].entrance = entrance
                }
                index += 1
            }
        }

        return WorldViewData.World(
            name: name,
            imageName: imageName,
            groups: groups
        )
    }

    // A map is `{group, map name, left, top, right, bottom, name, monster level}`.
    private func mapEntry(from columns: [LuaValue]) -> (Int, WorldViewData.Map)? {
        guard columns.count >= 8,
              let groupIndex = columns[0].intValue,
              let mapName = columns[1].stringValue,
              let rect = rect(from: columns[2...5]) else {
            return nil
        }

        let map = WorldViewData.Map(
            mapName: mapName,
            rect: rect,
            name: name(from: columns[6]),
            monsterLevel: columns[7].stringValue ?? ""
        )
        return (groupIndex, map)
    }

    // A dungeon entrance is `{group, left, top, right, bottom, name, monster level}`.
    private func dungeonEntranceEntry(from columns: [LuaValue]) -> (Int, WorldViewData.DungeonEntrance)? {
        guard columns.count >= 7,
              let groupIndex = columns[0].intValue,
              let rect = rect(from: columns[1...4]) else {
            return nil
        }

        let entrance = WorldViewData.DungeonEntrance(
            rect: rect,
            name: name(from: columns[5]),
            monsterLevel: columns[6].stringValue ?? ""
        )
        return (groupIndex, entrance)
    }

    private func rect(from columns: ArraySlice<LuaValue>) -> WorldViewData.Rect? {
        let edges = columns.compactMap(\.intValue)
        guard edges.count == 4 else {
            return nil
        }

        return WorldViewData.Rect(left: edges[0], top: edges[1], right: edges[2], bottom: edges[3])
    }

    private func name(from value: LuaValue) -> String {
        value.string(using: .dosKorean) ?? value.stringValue ?? ""
    }

    private func call(_ name: String, with arguments: [LuaValue], in context: LuaContext) -> LuaValue {
        do {
            return try context.call(name, with: arguments)
        } catch {
            logger.warning("\(error)")
            return .nil
        }
    }
}
