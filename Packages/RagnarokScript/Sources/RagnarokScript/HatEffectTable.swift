//
//  HatEffectTable.swift
//  RagnarokScript
//
//  Created by Leon Li on 2026/11/27.
//

import Foundation
import RagnarokLua
import RagnarokResources

final public class HatEffectTable: Resource {
    public enum EffectType: Int, Equatable, Sendable {
        case effectState = 0
        case hat = 1
        case pair = 2
        case footprintPNG = 3
        case footprintSTR = 4
    }

    public struct Entry: Equatable, Sendable {
        public let hatEffectID: Int
        public let name: String?
        public let resourceName: String
        public let offsetX: Double
        public let offsetY: Int
        public let isAttachedToHead: Bool
        public let adjustsSizeWhenShrinkState: Bool
        public let adjustsPositionWhenShrinkState: Bool
        public let ignoresRidingHeight: Bool
        public let effectType: HatEffectTable.EffectType
        public let builtInEffectID: Int?

        public var displayName: String {
            if let name, !name.isEmpty {
                return name
            }
            return "HAT_EF_\(hatEffectID)"
        }
    }

    public struct FootprintPNGInfo: Equatable, Sendable {
        public let hatEffectID: Int
        public let leftFile: String
        public let rightFile: String
        public let scale: Double
        public let alpha: Int
        public let duration: Int
        public let stride: Double
    }

    public struct FootprintSTRInfo: Equatable, Sendable {
        public let hatEffectID: Int
        public let bottomLeftFile: String
        public let bottomRightFile: String
        public let topLeftFile: String
        public let topRightFile: String
        public let bottomScale: Double
        public let topScale: Double
        public let topHeight: Double
        public let stride: Double
        public let gap: Double
        public let adjustsAngle: Bool
    }

    public let entries: [HatEffectTable.Entry]
    public let effectTypesByHatEffectID: [Int : HatEffectTable.EffectType]
    public let builtInEffectIDsByHatEffectID: [Int : Int]
    public let effectHatItemIDs: Set<Int>
    public let footprintPNGInfosByHatEffectID: [Int : HatEffectTable.FootprintPNGInfo]
    public let footprintSTRInfosByHatEffectID: [Int : HatEffectTable.FootprintSTRInfo]

    private let entriesByHatEffectID: [Int : HatEffectTable.Entry]

    public init(
        entries: [HatEffectTable.Entry] = [],
        effectTypesByHatEffectID: [Int : EffectType] = [:],
        builtInEffectIDsByHatEffectID: [Int : Int] = [:],
        effectHatItemIDs: Set<Int> = [],
        footprintPNGInfosByHatEffectID: [Int : FootprintPNGInfo] = [:],
        footprintSTRInfosByHatEffectID: [Int : FootprintSTRInfo] = [:]
    ) {
        self.entries = entries
        self.entriesByHatEffectID = Dictionary(uniqueKeysWithValues: entries.map { ($0.hatEffectID, $0) })
        self.effectTypesByHatEffectID = effectTypesByHatEffectID
        self.builtInEffectIDsByHatEffectID = builtInEffectIDsByHatEffectID
        self.effectHatItemIDs = effectHatItemIDs
        self.footprintPNGInfosByHatEffectID = footprintPNGInfosByHatEffectID
        self.footprintSTRInfosByHatEffectID = footprintSTRInfosByHatEffectID
    }

    public func entry(forHatEffectID hatEffectID: Int) -> HatEffectTable.Entry? {
        entriesByHatEffectID[hatEffectID]
    }

    public func effectType(forHatEffectID hatEffectID: Int) -> EffectType? {
        effectTypesByHatEffectID[hatEffectID]
    }

    public func builtInEffectID(forHatEffectID hatEffectID: Int) -> Int? {
        builtInEffectIDsByHatEffectID[hatEffectID]
    }

    public func isEffectHatItem(_ itemID: Int) -> Bool {
        effectHatItemIDs.contains(itemID)
    }

    public func footprintPNGInfo(forHatEffectID hatEffectID: Int) -> FootprintPNGInfo? {
        footprintPNGInfosByHatEffectID[hatEffectID]
    }

    public func footprintSTRInfo(forHatEffectID hatEffectID: Int) -> FootprintSTRInfo? {
        footprintSTRInfosByHatEffectID[hatEffectID]
    }
}

extension ResourceManager {
    public func hatEffectTable() async -> HatEffectTable {
        await cachedResource(forIdentifier: "HatEffectTable") { [self] in
            let loader = HatEffectTableLoader()
            return await loader.hatEffectTable(using: self)
        }
    }
}

private struct HatEffectTableLoader {
    private let scriptNames = [
        "HatEffectIDs",
        "EffectHatItemTable",
        "HatEffectInfo",
        "FootPrintEffectInfo",
        "HatEffect_F",
    ]

    func hatEffectTable(using resourceManager: ResourceManager) async -> HatEffectTable {
        let context = LuaContext()

        do {
            try context.evaluate("""
            __beforeHatEffectGlobals = {}
            for name, _ in pairs(_G) do
                __beforeHatEffectGlobals[name] = true
            end
            """)
        } catch {
            logger.warning("\(error)")
            return HatEffectTable()
        }

        for scriptName in scriptNames {
            guard let script = await resourceManager.script(at: ["HatEffectInfo", scriptName]) else {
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
            function GetHatEffectIDs()
                local seen = {}
                local ids = {}
                local function addID(id)
                    if type(id) == "number" and not seen[id] then
                        seen[id] = true
                        ids[#ids + 1] = id
                    end
                end
                if hatEffectTable ~= nil then
                    for key, _ in pairs(hatEffectTable) do
                        addID(key)
                    end
                end
                if HatEffectID ~= nil then
                    for _, id in pairs(HatEffectID) do
                        addID(id)
                    end
                end
                for name, value in pairs(_G) do
                    if not __beforeHatEffectGlobals[name] and type(value) == "table" and name ~= "HatEffectID" then
                        for key, _ in pairs(value) do
                            if type(key) == "number" and GetEffectType ~= nil then
                                local effectType = GetEffectType(key)
                                if type(effectType) == "number" and (hatEffectTable ~= nil and hatEffectTable[key] ~= nil or effectType == 3 or effectType == 4) then
                                    addID(key)
                                end
                            end
                        end
                    end
                end
                table.sort(ids)
                return ids
            end

            function GetHatEffectName(hatEffectID)
                if HatEffectID ~= nil then
                    for name, id in pairs(HatEffectID) do
                        if id == hatEffectID then
                            return name
                        end
                    end
                end
                return nil
            end

            function GetEffectHatItemIDs()
                if IsEffectHatItem == nil then
                    return {}
                end
                local seen = {}
                local ids = {}
                local function tryAdd(id)
                    if type(id) == "number" and not seen[id] and IsEffectHatItem(id) == true then
                        seen[id] = true
                        ids[#ids + 1] = id
                    end
                end
                for _, tableName in ipairs({ "effectHatItemTable", "EffectHatItemTable", "hatEffectItemTable" }) do
                    local tbl = _G[tableName]
                    if type(tbl) == "table" then
                        for key, value in pairs(tbl) do
                            tryAdd(key)
                            tryAdd(value)
                        end
                    end
                end
                for name, value in pairs(_G) do
                    if not __beforeHatEffectGlobals[name] and type(value) == "table" and name ~= "hatEffectTable" and name ~= "HatEffectID" then
                        for key, entry in pairs(value) do
                            tryAdd(key)
                            tryAdd(entry)
                        end
                    end
                end
                table.sort(ids)
                return ids
            end

            function GetFootprintPNGInfo(hatEffectID)
                local leftFile, rightFile = "", ""
                if GetFootprintPngFile ~= nil then
                    leftFile, rightFile = GetFootprintPngFile(hatEffectID)
                end
                local scale = 1.0
                if GetFootprintPngScale ~= nil then
                    scale = GetFootprintPngScale(hatEffectID) or 1.0
                end
                local alpha = 255
                if GetFootprintPngAplha ~= nil then
                    alpha = GetFootprintPngAplha(hatEffectID) or 255
                end
                local duration = 0
                if GetFootprintPngDuration ~= nil then
                    duration = GetFootprintPngDuration(hatEffectID) or 0
                end
                local stride = 50.0
                if GetFootprintStride ~= nil then
                    stride = GetFootprintStride(hatEffectID) or 50.0
                end
                return {
                    leftFile or "",
                    rightFile or "",
                    scale,
                    alpha,
                    duration,
                    stride,
                }
            end

            function GetFootprintSTRInfo(hatEffectID)
                local bottomLeftFile, bottomRightFile = "", ""
                if GetFootprintStrFileBottom ~= nil then
                    bottomLeftFile, bottomRightFile = GetFootprintStrFileBottom(hatEffectID)
                end
                local topLeftFile, topRightFile = "", ""
                if GetFootprintStrFileTop ~= nil then
                    topLeftFile, topRightFile = GetFootprintStrFileTop(hatEffectID)
                end
                local bottomScale, topScale = 1.0, 1.0
                if GetFootprintStrScale ~= nil then
                    bottomScale, topScale = GetFootprintStrScale(hatEffectID)
                end
                local topHeight = 0.0
                if GetFootprintStrTopHeight ~= nil then
                    topHeight = GetFootprintStrTopHeight(hatEffectID) or 0.0
                end
                local stride = 50.0
                if GetFootprintStride ~= nil then
                    stride = GetFootprintStride(hatEffectID) or 50.0
                end
                local gap = 2.0
                if GetFootprintStrGap ~= nil then
                    gap = GetFootprintStrGap(hatEffectID) or 2.0
                end
                local adjustsAngle = false
                if IsFootprintStrAdjustAngle ~= nil then
                    adjustsAngle = IsFootprintStrAdjustAngle(hatEffectID) == true
                end
                return {
                    bottomLeftFile or "",
                    bottomRightFile or "",
                    topLeftFile or "",
                    topRightFile or "",
                    bottomScale or 1.0,
                    topScale or 1.0,
                    topHeight,
                    stride,
                    gap,
                    adjustsAngle,
                }
            end
            """)
        } catch {
            logger.warning("\(error)")
            return HatEffectTable()
        }

        let hatEffectIDs = call("GetHatEffectIDs", with: [], in: context).arrayValue ?? []
        var entries: [HatEffectTable.Entry] = []
        var effectTypesByHatEffectID: [Int : HatEffectTable.EffectType] = [:]
        var builtInEffectIDsByHatEffectID: [Int : Int] = [:]
        var footprintPNGInfosByHatEffectID: [Int : HatEffectTable.FootprintPNGInfo] = [:]
        var footprintSTRInfosByHatEffectID: [Int : HatEffectTable.FootprintSTRInfo] = [:]

        for hatEffectID in hatEffectIDs.compactMap(\.intValue) {
            let id = LuaValue.number(Double(hatEffectID))

            let rawEffectType = call("GetEffectType", with: [id], in: context).intValue
            let effectType = rawEffectType.flatMap(HatEffectTable.EffectType.init(rawValue:))
            if let effectType {
                effectTypesByHatEffectID[hatEffectID] = effectType
            }

            let rawBuiltInEffectID = call("GetHatEffectID", with: [id], in: context).intValue
            let builtInEffectID = rawBuiltInEffectID.flatMap { $0 > 0 ? $0 : nil }
            if let builtInEffectID {
                builtInEffectIDsByHatEffectID[hatEffectID] = builtInEffectID
            }

            if effectType == .footprintPNG,
               let columns = call("GetFootprintPNGInfo", with: [id], in: context).arrayValue,
               columns.count >= 6 {
                let leftFile = columns[0].koreanStringValue ?? ""
                let rightFile = columns[1].koreanStringValue ?? ""
                if !leftFile.isEmpty || !rightFile.isEmpty {
                    footprintPNGInfosByHatEffectID[hatEffectID] = HatEffectTable.FootprintPNGInfo(
                        hatEffectID: hatEffectID,
                        leftFile: leftFile,
                        rightFile: rightFile,
                        scale: columns[2].numberValue ?? 1.0,
                        alpha: columns[3].intValue ?? 255,
                        duration: columns[4].intValue ?? 0,
                        stride: columns[5].numberValue ?? 50.0
                    )
                }
            }

            if effectType == .footprintSTR,
               let columns = call("GetFootprintSTRInfo", with: [id], in: context).arrayValue,
               columns.count >= 10 {
                let bottomLeftFile = columns[0].koreanStringValue ?? ""
                let bottomRightFile = columns[1].koreanStringValue ?? ""
                let topLeftFile = columns[2].koreanStringValue ?? ""
                let topRightFile = columns[3].koreanStringValue ?? ""
                if !bottomLeftFile.isEmpty || !bottomRightFile.isEmpty || !topLeftFile.isEmpty || !topRightFile.isEmpty {
                    footprintSTRInfosByHatEffectID[hatEffectID] = HatEffectTable.FootprintSTRInfo(
                        hatEffectID: hatEffectID,
                        bottomLeftFile: bottomLeftFile,
                        bottomRightFile: bottomRightFile,
                        topLeftFile: topLeftFile,
                        topRightFile: topRightFile,
                        bottomScale: columns[4].numberValue ?? 1.0,
                        topScale: columns[5].numberValue ?? 1.0,
                        topHeight: columns[6].numberValue ?? 0.0,
                        stride: columns[7].numberValue ?? 50.0,
                        gap: columns[8].numberValue ?? 2.0,
                        adjustsAngle: columns[9].booleanValue ?? false
                    )
                }
            }

            guard let resourceName = call("GetHatEfResName", with: [id], in: context).koreanStringValue,
                  !resourceName.isEmpty else {
                continue
            }

            let rawName = call("GetHatEffectName", with: [id], in: context).koreanStringValue
            let name = rawName?.isEmpty == false ? rawName : nil

            let offsetX = call("GetHatEfPosX", with: [id], in: context).numberValue ?? 0
            let offsetY = call("GetHatEfPos", with: [id], in: context).intValue ?? 0
            let isAttachedToHead = call("IsAttachedToHead", with: [id], in: context).booleanValue ?? false
            let adjustsSizeWhenShrinkState = call("IsAdjustSizeWhenShrinkState", with: [id], in: context).booleanValue ?? false
            let adjustsPositionWhenShrinkState = call("IsAdjustPositionWhenShrinkState", with: [id], in: context).booleanValue ?? false
            let ignoresRidingHeight = call("IsIgnoredRidingState_Include_AttachedToHead", with: [id], in: context).booleanValue ?? false

            entries.append(
                HatEffectTable.Entry(
                    hatEffectID: hatEffectID,
                    name: name,
                    resourceName: resourceName,
                    offsetX: offsetX,
                    offsetY: offsetY,
                    isAttachedToHead: isAttachedToHead,
                    adjustsSizeWhenShrinkState: adjustsSizeWhenShrinkState,
                    adjustsPositionWhenShrinkState: adjustsPositionWhenShrinkState,
                    ignoresRidingHeight: ignoresRidingHeight,
                    effectType: effectType ?? .hat,
                    builtInEffectID: builtInEffectID
                )
            )
        }

        let effectHatItemIDs = Set(
            (call("GetEffectHatItemIDs", with: [], in: context).arrayValue ?? [])
                .compactMap(\.intValue)
        )

        return HatEffectTable(
            entries: entries,
            effectTypesByHatEffectID: effectTypesByHatEffectID,
            builtInEffectIDsByHatEffectID: builtInEffectIDsByHatEffectID,
            effectHatItemIDs: effectHatItemIDs,
            footprintPNGInfosByHatEffectID: footprintPNGInfosByHatEffectID,
            footprintSTRInfosByHatEffectID: footprintSTRInfosByHatEffectID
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
