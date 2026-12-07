//
//  WeaponNameTable.swift
//  RagnarokScript
//
//  Created by Leon Li on 2026/11/29.
//

import RagnarokLua
import RagnarokResources

final public class WeaponNameTable: Resource {
    private let namesByWeaponID: [Int : String]
    private let realWeaponIDsByWeaponID: [Int : Int]

    public init(
        namesByWeaponID: [Int : String] = [:],
        realWeaponIDsByWeaponID: [Int : Int] = [:]
    ) {
        self.namesByWeaponID = namesByWeaponID
        self.realWeaponIDsByWeaponID = realWeaponIDsByWeaponID
    }

    public func weaponName(forWeaponID weaponID: Int) -> String? {
        namesByWeaponID[weaponID]
    }

    public func realWeaponID(forWeaponID weaponID: Int) -> Int {
        realWeaponIDsByWeaponID[weaponID] ?? weaponID
    }
}

extension ResourceManager {
    public func weaponNameTable() async -> WeaponNameTable {
        await cachedResource(forIdentifier: "WeaponNameTable") { [self] in
            let loader = WeaponNameTableLoader()
            return await loader.weaponNameTable(using: self)
        }
    }
}

private struct WeaponNameTableLoader {
    private let scriptNames = [
        "WeaponTable",
        "WeaponTable_F",
    ]

    func weaponNameTable(using resourceManager: ResourceManager) async -> WeaponNameTable {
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
            function GetWeaponIDs()
                local ids = {}
                if WeaponNameTable ~= nil then
                    for key, _ in pairs(WeaponNameTable) do
                        if type(key) == "number" then
                            ids[#ids + 1] = key
                        end
                    end
                    table.sort(ids)
                end
                return ids
            end
            function GetExpansionWeaponIDs()
                local ids = {}
                if Expansion_Weapon_IDs ~= nil then
                    for key, _ in pairs(Expansion_Weapon_IDs) do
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
            return WeaponNameTable()
        }

        let weaponIDs = call("GetWeaponIDs", with: [], in: context).arrayValue ?? []
        var namesByWeaponID: [Int : String] = [:]
        namesByWeaponID.reserveCapacity(weaponIDs.count)

        for weaponID in weaponIDs.compactMap(\.intValue) {
            let result = call("ReqWeaponName", with: [.number(Double(weaponID))], in: context).koreanStringValue
            if let result, !result.isEmpty {
                namesByWeaponID[weaponID] = result
            }
        }

        let expansionWeaponIDs = call("GetExpansionWeaponIDs", with: [], in: context).arrayValue ?? []
        var realWeaponIDsByWeaponID: [Int : Int] = [:]
        realWeaponIDsByWeaponID.reserveCapacity(expansionWeaponIDs.count)

        for weaponID in expansionWeaponIDs.compactMap(\.intValue) {
            if let realWeaponID = call("GetRealWeaponId", with: [.number(Double(weaponID))], in: context).intValue {
                realWeaponIDsByWeaponID[weaponID] = realWeaponID
            }
        }

        return WeaponNameTable(
            namesByWeaponID: namesByWeaponID,
            realWeaponIDsByWeaponID: realWeaponIDsByWeaponID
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
