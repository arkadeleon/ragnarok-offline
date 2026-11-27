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

        public var displayName: String {
            if let name, !name.isEmpty {
                return name
            }
            return "HAT_EF_\(hatEffectID)"
        }
    }

    public let entries: [HatEffectTable.Entry]
    private let entriesByHatEffectID: [Int : HatEffectTable.Entry]

    public init(entries: [HatEffectTable.Entry] = []) {
        self.entries = entries
        self.entriesByHatEffectID = Dictionary(uniqueKeysWithValues: entries.map { ($0.hatEffectID, $0) })
    }

    public func entry(forHatEffectID hatEffectID: Int) -> HatEffectTable.Entry? {
        entriesByHatEffectID[hatEffectID]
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
                local ids = {}
                if hatEffectTable ~= nil then
                    for key, _ in pairs(hatEffectTable) do
                        if type(key) == "number" then
                            ids[#ids + 1] = key
                        end
                    end
                    table.sort(ids)
                end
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
            """)
        } catch {
            logger.warning("\(error)")
            return HatEffectTable()
        }

        let hatEffectIDs = call("GetHatEffectIDs", with: [], in: context).arrayValue ?? []
        let entries: [HatEffectTable.Entry] = hatEffectIDs.compactMap(\.intValue).compactMap { hatEffectID in
            let id = LuaValue.number(Double(hatEffectID))
            guard let resourceName = call("GetHatEfResName", with: [id], in: context).stringValue,
                  !resourceName.isEmpty else {
                return nil
            }

            let rawName = call("GetHatEffectName", with: [id], in: context).stringValue
            let name = rawName?.isEmpty == false ? rawName : nil

            let offsetX = call("GetHatEfPosX", with: [id], in: context).numberValue ?? 0
            let offsetY = call("GetHatEfPos", with: [id], in: context).intValue ?? 0
            let isAttachedToHead = call("IsAttachedToHead", with: [id], in: context).booleanValue ?? false
            let adjustsSizeWhenShrinkState = call("IsAdjustSizeWhenShrinkState", with: [id], in: context).booleanValue ?? false
            let adjustsPositionWhenShrinkState = call("IsAdjustPositionWhenShrinkState", with: [id], in: context).booleanValue ?? false
            let ignoresRidingHeight = call("IsIgnoredRidingState_Include_AttachedToHead", with: [id], in: context).booleanValue ?? false

            return HatEffectTable.Entry(
                hatEffectID: hatEffectID,
                name: name,
                resourceName: resourceName,
                offsetX: offsetX,
                offsetY: offsetY,
                isAttachedToHead: isAttachedToHead,
                adjustsSizeWhenShrinkState: adjustsSizeWhenShrinkState,
                adjustsPositionWhenShrinkState: adjustsPositionWhenShrinkState,
                ignoresRidingHeight: ignoresRidingHeight
            )
        }

        return HatEffectTable(entries: entries)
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
