//
//  SkillEffectInfoTable.swift
//  RagnarokScript
//
//  Created by Leon Li on 2026/11/30.
//

import Foundation
import RagnarokLua
import RagnarokResources

final public class SkillEffectInfoTable: Resource {
    public struct Entry: Equatable, Sendable {
        public let skillID: Int
        public let beginEffectID: Int?
        public let waveFileName: String?
        public let effectIDs: [Int]
        public let isOnTarget: Bool
        public let targetWaveFileName: String?
        public let targetEffectIDs: [Int]
        public let groundEffectIDs: [Int]
    }

    public let entries: [SkillEffectInfoTable.Entry]
    private let entriesBySkillID: [Int : SkillEffectInfoTable.Entry]

    public init(entries: [SkillEffectInfoTable.Entry] = []) {
        let sortedEntries = entries.sorted { $0.skillID < $1.skillID }
        self.entries = sortedEntries
        self.entriesBySkillID = Dictionary(uniqueKeysWithValues: sortedEntries.map { ($0.skillID, $0) })
    }

    public func entry(forSkillID skillID: Int) -> SkillEffectInfoTable.Entry? {
        entriesBySkillID[skillID]
    }
}

extension ResourceManager {
    public func skillEffectInfoTable() async -> SkillEffectInfoTable {
        await cachedResource(forIdentifier: "SkillEffectInfoTable") { [self] in
            let loader = SkillEffectInfoTableLoader()
            return await loader.skillEffectInfoTable(using: self)
        }
    }
}

private struct SkillEffectInfoTableLoader {
    private let prerequisiteScriptPaths: [ResourcePath] = [
        ["SkillInfoz", "SkillID"],
        ["SkillEffectInfo", "EffectID"],
        ["SkillEffectInfo", "ActorState"],
    ]

    private let effectInfoScriptPaths: [ResourcePath] = [
        ["SkillEffectInfo", "SkillEffectInfoList"],
        ["SkillEffectInfo", "SkillEffectInfo_F"],
    ]

    func skillEffectInfoTable(using resourceManager: ResourceManager) async -> SkillEffectInfoTable {
        let context = LuaContext()

        for scriptPath in prerequisiteScriptPaths {
            guard let script = await resourceManager.script(at: scriptPath) else {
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
            __beforeSkillEffectInfoGlobals = {}
            for name, _ in pairs(_G) do
                __beforeSkillEffectInfoGlobals[name] = true
            end
            """)
        } catch {
            logger.warning("\(error)")
            return SkillEffectInfoTable()
        }

        for scriptPath in effectInfoScriptPaths {
            guard let script = await resourceManager.script(at: scriptPath) else {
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
            function GetSkillEffectInfoSkillIDs()
                local seen = {}
                local ids = {}
                local function tryAdd(id)
                    if type(id) == "number" and not seen[id] and HaveSkillEffectInfo ~= nil and HaveSkillEffectInfo(id) then
                        seen[id] = true
                        ids[#ids + 1] = id
                    end
                end
                for name, value in pairs(_G) do
                    if not __beforeSkillEffectInfoGlobals[name] and type(value) == "table" then
                        for key, _ in pairs(value) do
                            tryAdd(key)
                        end
                    end
                end
                if type(SKID) == "table" then
                    for _, value in pairs(SKID) do
                        tryAdd(value)
                    end
                end
                table.sort(ids)
                return ids
            end

            function GetSkillEffectInfoEntry(skillID)
                if HaveSkillEffectInfo == nil or not HaveSkillEffectInfo(skillID) then
                    return nil
                end

                local beginEffectID = -1
                if GetBeginEffectID ~= nil then
                    beginEffectID = GetBeginEffectID(skillID) or -1
                end

                local waveFileName = ""
                if GetEffectWaveFileName ~= nil then
                    waveFileName = GetEffectWaveFileName(skillID) or ""
                end

                local effectIDs = {}
                if GetEffectNum ~= nil and GetEffectID ~= nil then
                    local count = GetEffectNum(skillID) or 0
                    for index = 1, count do
                        local effectID = GetEffectID(skillID, index)
                        if type(effectID) == "number" and effectID >= 0 then
                            effectIDs[#effectIDs + 1] = effectID
                        end
                    end
                end

                local isOnTarget = false
                if IsOnTarget ~= nil then
                    isOnTarget = IsOnTarget(skillID) == true
                end

                local targetWaveFileName = ""
                if GetTargetEffectWaveFileName ~= nil then
                    targetWaveFileName = GetTargetEffectWaveFileName(skillID) or ""
                end

                local targetEffectIDs = {}
                if GetTargetEffectNum ~= nil and GetTargetEffectID ~= nil then
                    local count = GetTargetEffectNum(skillID) or 0
                    for index = 1, count do
                        local effectID = GetTargetEffectID(skillID, index)
                        if type(effectID) == "number" and effectID >= 0 then
                            targetEffectIDs[#targetEffectIDs + 1] = effectID
                        end
                    end
                end

                local groundEffectIDs = {}
                if GetGroundEffectNum ~= nil and GetGroundEffectID ~= nil then
                    local count = GetGroundEffectNum(skillID) or 0
                    for index = 1, count do
                        local effectID = GetGroundEffectID(skillID, index)
                        if type(effectID) == "number" and effectID >= 0 then
                            groundEffectIDs[#groundEffectIDs + 1] = effectID
                        end
                    end
                end

                return {
                    beginEffectID,
                    waveFileName,
                    effectIDs,
                    isOnTarget,
                    targetWaveFileName,
                    targetEffectIDs,
                    groundEffectIDs,
                }
            end
            """)
        } catch {
            logger.warning("\(error)")
            return SkillEffectInfoTable()
        }

        let skillIDs = call("GetSkillEffectInfoSkillIDs", with: [], in: context).arrayValue ?? []
        var entries: [SkillEffectInfoTable.Entry] = []
        entries.reserveCapacity(skillIDs.count)

        for skillID in skillIDs.compactMap(\.intValue) {
            guard let columns = call("GetSkillEffectInfoEntry", with: [.number(Double(skillID))], in: context).arrayValue,
                  columns.count >= 7 else {
                continue
            }

            let rawBeginEffectID = columns[0].intValue ?? -1
            let beginEffectID = rawBeginEffectID > 0 ? rawBeginEffectID : nil

            let rawWaveFileName = columns[1].koreanStringValue
            let waveFileName = rawWaveFileName?.isEmpty == false ? rawWaveFileName : nil

            let effectIDs = (columns[2].arrayValue ?? []).compactMap(\.intValue).filter { $0 >= 0 }
            let isOnTarget = columns[3].booleanValue ?? false

            let rawTargetWaveFileName = columns[4].koreanStringValue
            let targetWaveFileName = rawTargetWaveFileName?.isEmpty == false ? rawTargetWaveFileName : nil

            let targetEffectIDs = (columns[5].arrayValue ?? []).compactMap(\.intValue).filter { $0 >= 0 }
            let groundEffectIDs = (columns[6].arrayValue ?? []).compactMap(\.intValue).filter { $0 >= 0 }

            entries.append(
                SkillEffectInfoTable.Entry(
                    skillID: skillID,
                    beginEffectID: beginEffectID,
                    waveFileName: waveFileName,
                    effectIDs: effectIDs,
                    isOnTarget: isOnTarget,
                    targetWaveFileName: targetWaveFileName,
                    targetEffectIDs: targetEffectIDs,
                    groundEffectIDs: groundEffectIDs
                )
            )
        }

        return SkillEffectInfoTable(entries: entries)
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
