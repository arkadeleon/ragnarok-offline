//
//  NPCNameTable.swift
//  RagnarokScript
//
//  Created by Leon Li on 2026/11/29.
//

import RagnarokLua
import RagnarokResources

final public class NPCNameTable: Resource {
    private let namesByJobID: [Int : String]

    public init(namesByJobID: [Int : String] = [:]) {
        self.namesByJobID = namesByJobID
    }

    public func npcName(forJobID jobID: Int) -> String? {
        namesByJobID[jobID]
    }
}

extension ResourceManager {
    public func npcNameTable() async -> NPCNameTable {
        await cachedResource(forIdentifier: "NPCNameTable") { [self] in
            let loader = NPCNameTableLoader()
            return await loader.npcNameTable(using: self)
        }
    }
}

private struct NPCNameTableLoader {
    private let scriptNames = [
        "JobIdentity",
        "NPCIdentity",
        "JobName",
        "JobName_F",
    ]

    func npcNameTable(using resourceManager: ResourceManager) async -> NPCNameTable {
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
            function GetJobIDs()
                local ids = {}
                if JobNameTable ~= nil then
                    for key, _ in pairs(JobNameTable) do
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
            return NPCNameTable()
        }

        let jobIDs = call("GetJobIDs", with: [], in: context).arrayValue ?? []
        var namesByJobID: [Int : String] = [:]
        namesByJobID.reserveCapacity(jobIDs.count)

        for jobID in jobIDs.compactMap(\.intValue) {
            if let name = call("ReqJobName", with: [.number(Double(jobID))], in: context).koreanStringValue,
               !name.isEmpty {
                namesByJobID[jobID] = name
            }
        }

        return NPCNameTable(namesByJobID: namesByJobID)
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
