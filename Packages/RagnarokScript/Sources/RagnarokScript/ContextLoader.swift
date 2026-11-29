//
//  ContextLoader.swift
//  RagnarokScript
//
//  Created by Leon Li on 2026/6/23.
//

import Foundation
import RagnarokLua
import RagnarokResources

actor ContextLoader {
    static let shared = ContextLoader()

    private enum Phase {
        case inProgress(Task<LuaContext, Never>)
        case loaded(LuaContext)
    }

    private var phase: ContextLoader.Phase?

    func context(using resourceManager: ResourceManager) async -> LuaContext {
        if let phase {
            switch phase {
            case .inProgress(let task):
                return await task.value
            case .loaded(let value):
                return value
            }
        }

        let task = Task {
            await load(using: resourceManager)
        }
        phase = .inProgress(task)

        let value = await task.value
        phase = .loaded(value)
        return value
    }

    private func load(using resourceManager: ResourceManager) async -> LuaContext {
        let context = LuaContext()

        async let jobidentity = resourceManager.script(at: ["datainfo", "jobidentity"])
        async let npcidentity = resourceManager.script(at: ["datainfo", "npcidentity"])
        async let jobname = resourceManager.script(at: ["datainfo", "jobname"])
        async let jobname_f = resourceManager.script(at: ["datainfo", "jobname_f"])

        async let jobinheritlist = resourceManager.script(at: ["skillinfoz", "jobinheritlist"])
        async let skillid = resourceManager.script(at: ["skillinfoz", "skillid"])

        async let offsetitempos_f = resourceManager.script(at: ["offsetitempos", "offsetitempos_f"])
        async let offsetitempos = resourceManager.script(at: ["offsetitempos", "offsetitempos"])

        await loadScript(jobidentity, in: context)
        await loadScript(npcidentity, in: context)
        await loadScript(jobname, in: context)
        await loadScript(jobname_f, in: context)

        await loadScript(jobinheritlist, in: context)
        await loadScript(skillid, in: context)

        await loadScript(offsetitempos_f, in: context)
        await loadScript(offsetitempos, in: context)

        do {
            try context.evaluate("""
            function GetSkillName(skillID)
                return SKILL_INFO_LIST[skillID]["SkillName"]
            end
            function GetSkillDescript(skillID)
                return SKILL_DESCRIPT[skillID]
            end
            """)
        } catch {
            logger.warning("\(error)")
        }

        return context
    }

    private func loadScript(_ script: Data?, in context: LuaContext) {
        guard let script else {
            return
        }

        do {
            try context.load(script)
        } catch {
            logger.warning("\(error)")
        }
    }
}
