//
//  ShadowFactorTable.swift
//  RagnarokScript
//
//  Created by Leon Li on 2026/11/29.
//

import RagnarokLua
import RagnarokResources

final public class ShadowFactorTable: Resource {
    private let factorsByJobID: [Int : Double]

    public init(factorsByJobID: [Int : Double] = [:]) {
        self.factorsByJobID = factorsByJobID
    }

    public func shadowFactor(forJobID jobID: Int) -> Double? {
        factorsByJobID[jobID]
    }
}

extension ResourceManager {
    public func shadowFactorTable() async -> ShadowFactorTable {
        await cachedResource(forIdentifier: "ShadowFactorTable") { [self] in
            let loader = ShadowFactorTableLoader()
            return await loader.shadowFactorTable(using: self)
        }
    }
}

private struct ShadowFactorTableLoader {
    private let scriptNames = [
        "NPCIdentity",
        "JobIdentity",
        "ShadowTable",
        "ShadowTable_F",
    ]

    func shadowFactorTable(using resourceManager: ResourceManager) async -> ShadowFactorTable {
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
            function GetShadowJobIDs()
                local ids = {}
                if ShadowFactorTable ~= nil then
                    for key, _ in pairs(ShadowFactorTable) do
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
            return ShadowFactorTable()
        }

        let jobIDs = call("GetShadowJobIDs", with: [], in: context).arrayValue ?? []
        var factorsByJobID: [Int : Double] = [:]
        factorsByJobID.reserveCapacity(jobIDs.count)

        for jobID in jobIDs.compactMap(\.intValue) {
            if let factor = call("ReqshadowFactor", with: [.number(Double(jobID))], in: context).numberValue,
               factor >= 0 {
                factorsByJobID[jobID] = factor
            }
        }

        return ShadowFactorTable(factorsByJobID: factorsByJobID)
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
