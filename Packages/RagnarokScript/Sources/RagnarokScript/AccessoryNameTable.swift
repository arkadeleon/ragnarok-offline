//
//  AccessoryNameTable.swift
//  RagnarokScript
//
//  Created by Leon Li on 2026/11/29.
//

import RagnarokLua
import RagnarokResources

final public class AccessoryNameTable: Resource {
    private let namesByAccessoryID: [Int : String]

    public init(namesByAccessoryID: [Int : String] = [:]) {
        self.namesByAccessoryID = namesByAccessoryID
    }

    public func accessoryName(forAccessoryID accessoryID: Int) -> String? {
        namesByAccessoryID[accessoryID]
    }
}

extension ResourceManager {
    public func accessoryNameTable() async -> AccessoryNameTable {
        await cachedResource(forIdentifier: "AccessoryNameTable") { [self] in
            let loader = AccessoryNameTableLoader()
            return await loader.accessoryNameTable(using: self)
        }
    }
}

private struct AccessoryNameTableLoader {
    private let scriptNames = [
        "AccessoryId",
        "accName_F",
        "accName",
    ]

    func accessoryNameTable(using resourceManager: ResourceManager) async -> AccessoryNameTable {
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
            function GetAccessoryIDs()
                local ids = {}
                if AccNameTable ~= nil then
                    for key, _ in pairs(AccNameTable) do
                        if type(key) == "number" then
                            ids[#ids + 1] = key
                        end
                    end
                    table.sort(ids)
                end
                return ids
            end
            """)
        } catch {
            logger.warning("\(error)")
            return AccessoryNameTable()
        }

        let accessoryIDs = call("GetAccessoryIDs", with: [], in: context).arrayValue ?? []
        var namesByAccessoryID: [Int : String] = [:]
        namesByAccessoryID.reserveCapacity(accessoryIDs.count)

        for accessoryID in accessoryIDs.compactMap(\.intValue) {
            let result = call("ReqAccName", with: [.number(Double(accessoryID))], in: context).koreanStringValue
            if let result, !result.isEmpty {
                namesByAccessoryID[accessoryID] = result
            }
        }

        return AccessoryNameTable(namesByAccessoryID: namesByAccessoryID)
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
