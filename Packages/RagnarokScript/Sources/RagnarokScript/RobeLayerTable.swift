//
//  RobeLayerTable.swift
//  RagnarokScript
//
//  Created by Leon Li on 2026/11/29.
//

import RagnarokLua
import RagnarokResources

final public class RobeLayerTable: Resource {
    public struct FrameKey: Hashable, Sendable {
        public var jobID: Int
        public var actionIndex: Int
        public var frameIndex: Int

        public init(jobID: Int, actionIndex: Int, frameIndex: Int) {
            self.jobID = jobID
            self.actionIndex = actionIndex
            self.frameIndex = frameIndex
        }
    }

    private let layerSizeTypesByRobeID: [Int : Int]
    private let inheritedJobIDs: [Int : Int]
    private let bigFemaleBehindFrames: Set<FrameKey>
    private let bigMaleBehindFrames: Set<FrameKey>
    private let smallFemaleBehindFrames: Set<FrameKey>
    private let smallMaleBehindFrames: Set<FrameKey>

    public init(
        layerSizeTypesByRobeID: [Int : Int] = [:],
        inheritedJobIDs: [Int : Int] = [:],
        bigFemaleBehindFrames: Set<FrameKey> = [],
        bigMaleBehindFrames: Set<FrameKey> = [],
        smallFemaleBehindFrames: Set<FrameKey> = [],
        smallMaleBehindFrames: Set<FrameKey> = []
    ) {
        self.layerSizeTypesByRobeID = layerSizeTypesByRobeID
        self.inheritedJobIDs = inheritedJobIDs
        self.bigFemaleBehindFrames = bigFemaleBehindFrames
        self.bigMaleBehindFrames = bigMaleBehindFrames
        self.smallFemaleBehindFrames = smallFemaleBehindFrames
        self.smallMaleBehindFrames = smallMaleBehindFrames
    }

    public func drawOnTop(
        forRobeID robeID: Int,
        genderID: Int,
        jobID: Int,
        actionIndex: Int,
        frameIndex: Int
    ) -> Bool {
        let isSmall = layerSizeTypesByRobeID[robeID] == 1
        let isFemale = genderID == 0
        let behindFrames = switch (isSmall, isFemale) {
        case (true, true): smallFemaleBehindFrames
        case (true, false): smallMaleBehindFrames
        case (false, true): bigFemaleBehindFrames
        case (false, false): bigMaleBehindFrames
        }

        let resolvedJobID = inheritedJobIDs[jobID] ?? jobID
        let key = FrameKey(jobID: resolvedJobID, actionIndex: actionIndex, frameIndex: frameIndex)
        return !behindFrames.contains(key)
    }
}

extension ResourceManager {
    public func robeLayerTable() async -> RobeLayerTable {
        await cachedResource(forIdentifier: "RobeLayerTable") { [self] in
            let loader = RobeLayerTableLoader()
            return await loader.robeLayerTable(using: self)
        }
    }
}

private struct RobeLayerTableLoader {
    private let scriptPaths: [ResourcePath] = [
        ["SkillInfoz", "jobinheritlist"],
        ["DataInfo", "SpriteRobeId"],
        ["SprEditInfo", "2DLayerDir_F"],
        ["SprEditInfo", "_New_2DLayerDir_F"],
        ["SprEditInfo", "_New_BigLayerDir_male"],
        ["SprEditInfo", "_New_BigLayerDir_female"],
        ["SprEditInfo", "_New_SmallLayerDir_male"],
        ["SprEditInfo", "_New_SmallLayerDir_female"],
    ]

    func robeLayerTable(using resourceManager: ResourceManager) async -> RobeLayerTable {
        let context = LuaContext()

        for scriptPath in scriptPaths {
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
            local function collectIntMap(tbl)
                local result = {}
                if type(tbl) ~= "table" then
                    return result
                end
                local n = 0
                for key, value in pairs(tbl) do
                    if type(key) == "number" and type(value) == "number" then
                        n = n + 1
                        result[n] = key
                        n = n + 1
                        result[n] = value
                    end
                end
                return result
            end

            local function collectLayerDir(tbl)
                local result = {}
                if type(tbl) ~= "table" then
                    return result
                end
                local n = 0
                for jobID, actions in pairs(tbl) do
                    if type(jobID) == "number" and type(actions) == "table" then
                        for actNum, motions in pairs(actions) do
                            if type(actNum) == "number" and type(motions) == "table" then
                                local idx = 1
                                local motInfo = motions[idx]
                                while motInfo ~= nil do
                                    if type(motInfo) == "number" then
                                        n = n + 1
                                        result[n] = jobID
                                        n = n + 1
                                        result[n] = actNum
                                        n = n + 1
                                        result[n] = motInfo
                                    end
                                    idx = idx + 1
                                    motInfo = motions[idx]
                                end
                            end
                        end
                    end
                end
                return result
            end

            function GetLayerSizeTypeEntries()
                return collectIntMap(LayerSizeTypeList)
            end

            function GetInheritedJobEntries()
                return collectIntMap(LAYER_ALL_TABLE_LIST)
            end

            function GetBigFemaleLayerDirEntries()
                return collectLayerDir(_New_BigLayerDir_F)
            end

            function GetBigMaleLayerDirEntries()
                return collectLayerDir(_New_BigLayerDir_M)
            end

            function GetSmallFemaleLayerDirEntries()
                return collectLayerDir(_New_SmallLayerDir_F)
            end

            function GetSmallMaleLayerDirEntries()
                return collectLayerDir(_New_SmallLayerDir_M)
            end
            """)
        } catch {
            logger.warning("\(error)")
            return RobeLayerTable()
        }

        let layerSizeTypesByRobeID = intMap(from: call("GetLayerSizeTypeEntries", with: [], in: context))
        let inheritedJobIDs = intMap(from: call("GetInheritedJobEntries", with: [], in: context))
        let bigFemaleBehindFrames = frameKeys(from: call("GetBigFemaleLayerDirEntries", with: [], in: context))
        let bigMaleBehindFrames = frameKeys(from: call("GetBigMaleLayerDirEntries", with: [], in: context))
        let smallFemaleBehindFrames = frameKeys(from: call("GetSmallFemaleLayerDirEntries", with: [], in: context))
        let smallMaleBehindFrames = frameKeys(from: call("GetSmallMaleLayerDirEntries", with: [], in: context))

        return RobeLayerTable(
            layerSizeTypesByRobeID: layerSizeTypesByRobeID,
            inheritedJobIDs: inheritedJobIDs,
            bigFemaleBehindFrames: bigFemaleBehindFrames,
            bigMaleBehindFrames: bigMaleBehindFrames,
            smallFemaleBehindFrames: smallFemaleBehindFrames,
            smallMaleBehindFrames: smallMaleBehindFrames
        )
    }

    private func intMap(from value: LuaValue) -> [Int : Int] {
        guard let values = value.arrayValue, values.count >= 2 else {
            return [:]
        }

        var map: [Int : Int] = [:]
        map.reserveCapacity(values.count / 2)

        for index in stride(from: 0, to: values.count - 1, by: 2) {
            if let key = values[index].intValue,
               let mapped = values[index + 1].intValue {
                map[key] = mapped
            }
        }

        return map
    }

    private func frameKeys(from value: LuaValue) -> Set<RobeLayerTable.FrameKey> {
        guard let values = value.arrayValue, values.count >= 3 else {
            return []
        }

        var keys: Set<RobeLayerTable.FrameKey> = []
        keys.reserveCapacity(values.count / 3)

        for index in stride(from: 0, to: values.count - 2, by: 3) {
            if let jobID = values[index].intValue,
               let actionIndex = values[index + 1].intValue,
               let frameIndex = values[index + 2].intValue {
                keys.insert(RobeLayerTable.FrameKey(jobID: jobID, actionIndex: actionIndex, frameIndex: frameIndex))
            }
        }

        return keys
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
