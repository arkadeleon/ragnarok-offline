//
//  RobeNameTable.swift
//  RagnarokScript
//
//  Created by Leon Li on 2026/11/29.
//

import RagnarokLua
import RagnarokResources

final public class RobeNameTable: Resource {
    private let namesByRobeID: [Int : String]
    private let englishNamesByRobeID: [Int : String]
    private let topLayerRobeIDs: Set<Int>

    public init(
        namesByRobeID: [Int : String] = [:],
        englishNamesByRobeID: [Int : String] = [:],
        topLayerRobeIDs: Set<Int> = []
    ) {
        self.namesByRobeID = namesByRobeID
        self.englishNamesByRobeID = englishNamesByRobeID
        self.topLayerRobeIDs = topLayerRobeIDs
    }

    public func robeName(forRobeID robeID: Int, checkEnglish: Bool = false) -> String? {
        if checkEnglish {
            englishNamesByRobeID[robeID]
        } else {
            namesByRobeID[robeID]
        }
    }

    public func isTopLayer(forRobeID robeID: Int) -> Bool {
        topLayerRobeIDs.contains(robeID)
    }
}

extension ResourceManager {
    public func robeNameTable() async -> RobeNameTable {
        await cachedResource(forIdentifier: "RobeNameTable") { [self] in
            let loader = RobeNameTableLoader()
            return await loader.robeNameTable(using: self)
        }
    }
}

private struct RobeNameTableLoader {
    private let scriptNames = [
        "SpriteRobeId",
        "SpriteRobeName_F",
        "SpriteRobeName",
    ]

    func robeNameTable(using resourceManager: ResourceManager) async -> RobeNameTable {
        let context = LuaContext()

        for scriptName in scriptNames {
            guard let script = await resourceManager.script(at: ["DataInfo", scriptName]) else {
                continue
            }

            do {
                try context.load(script)
            } catch {
                logger.warning("\(error)")
            }
        }

        do {
            try context.evaluate("""
            function GetRobeIDs()
                local seen = {}
                local ids = {}
                local function addID(id)
                    if type(id) == "number" and not seen[id] then
                        seen[id] = true
                        ids[#ids + 1] = id
                    end
                end
                if RobeNameTable ~= nil then
                    for key, _ in pairs(RobeNameTable) do
                        addID(key)
                    end
                end
                if RobeNameTable_Eng ~= nil then
                    for key, _ in pairs(RobeNameTable_Eng) do
                        addID(key)
                    end
                end
                if RobeTopLayer ~= nil then
                    for _, id in ipairs(RobeTopLayer) do
                        addID(id)
                    end
                end
                table.sort(ids)
                return ids
            end
            """)
        } catch {
            logger.warning("\(error)")
            return RobeNameTable()
        }

        let robeIDs = call("GetRobeIDs", with: [], in: context).arrayValue ?? []
        var namesByRobeID: [Int : String] = [:]
        var englishNamesByRobeID: [Int : String] = [:]
        var topLayerRobeIDs: Set<Int> = []
        namesByRobeID.reserveCapacity(robeIDs.count)
        englishNamesByRobeID.reserveCapacity(robeIDs.count)

        for robeID in robeIDs.compactMap(\.intValue) {
            let id = LuaValue.number(Double(robeID))

            if let name = call("ReqRobSprName_V2", with: [id, .boolean(false)], in: context).koreanStringValue,
               !name.isEmpty {
                namesByRobeID[robeID] = name
            }

            if let englishName = call("ReqRobSprName_V2", with: [id, .boolean(true)], in: context).koreanStringValue,
               !englishName.isEmpty {
                englishNamesByRobeID[robeID] = englishName
            }

            if call("IsTopLayer", with: [id], in: context).booleanValue == true {
                topLayerRobeIDs.insert(robeID)
            }
        }

        return RobeNameTable(
            namesByRobeID: namesByRobeID,
            englishNamesByRobeID: englishNamesByRobeID,
            topLayerRobeIDs: topLayerRobeIDs
        )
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
