//
//  ForceRenderEffectTable.swift
//  RagnarokScript
//
//  Created by Leon Li on 2026/11/30.
//

import Foundation
import RagnarokLua
import RagnarokResources

final public class ForceRenderEffectTable: Resource {
    public let effectIDs: Set<Int>

    public init(effectIDs: Set<Int> = []) {
        self.effectIDs = effectIDs
    }

    public func isForceRenderEffect(_ effectID: Int) -> Bool {
        effectIDs.contains(effectID)
    }
}

extension ResourceManager {
    public func forceRenderEffectTable() async -> ForceRenderEffectTable {
        await cachedResource(forIdentifier: "ForceRenderEffectTable") { [self] in
            let loader = ForceRenderEffectTableLoader()
            return await loader.forceRenderEffectTable(using: self)
        }
    }
}

private struct ForceRenderEffectTableLoader {
    private let prerequisiteScriptPaths: [ResourcePath] = [
        ["SkillEffectInfo", "EffectID"],
    ]

    func forceRenderEffectTable(using resourceManager: ResourceManager) async -> ForceRenderEffectTable {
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
            __beforeForceRenderEffectGlobals = {}
            for name, _ in pairs(_G) do
                __beforeForceRenderEffectGlobals[name] = true
            end
            """)
        } catch {
            logger.warning("\(error)")
            return ForceRenderEffectTable()
        }

        guard let script = await resourceManager.script(at: ["EffectTool", "ForceRenderEffect"]) else {
            return ForceRenderEffectTable()
        }

        do {
            try context.load(script)
        } catch {
            logger.warning("\(error)")
            return ForceRenderEffectTable()
        }

        do {
            try context.evaluate("""
            function GetForceRenderEffectIDs()
                if IsForceRenderEffect == nil then
                    return {}
                end

                local seen = {}
                local ids = {}
                local function tryAdd(id)
                    if type(id) == "number" and not seen[id] and IsForceRenderEffect(id) == true then
                        seen[id] = true
                        ids[#ids + 1] = id
                    end
                end

                for name, value in pairs(_G) do
                    if not __beforeForceRenderEffectGlobals[name] and type(value) == "table" then
                        for key, entry in pairs(value) do
                            tryAdd(key)
                            tryAdd(entry)
                        end
                    end
                end

                if type(EFFECTID) == "table" then
                    for _, value in pairs(EFFECTID) do
                        tryAdd(value)
                    end
                end
                if type(EF) == "table" then
                    for _, value in pairs(EF) do
                        tryAdd(value)
                    end
                end

                for id = 0, 5000 do
                    tryAdd(id)
                end

                table.sort(ids)
                return ids
            end
            """)
        } catch {
            logger.warning("\(error)")
            return ForceRenderEffectTable()
        }

        let effectIDs = call("GetForceRenderEffectIDs", with: [], in: context)
            .arrayValue?
            .compactMap(\.intValue) ?? []

        return ForceRenderEffectTable(effectIDs: Set(effectIDs))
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
