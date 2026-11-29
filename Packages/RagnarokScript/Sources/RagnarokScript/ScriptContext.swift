//
//  ScriptContext.swift
//  RagnarokScript
//
//  Created by Leon Li on 2025/3/3.
//

import RagnarokLua
import RagnarokResources

final public class ScriptContext: Resource {
    let context: LuaContext

    init(context: LuaContext) {
        self.context = context
    }

    public func jobName(forJobID jobID: Int) -> String? {
        let result = call("ReqJobName", with: [.number(Double(jobID))]).stringValue
        return result
    }

    public func shadowFactor(forJobID jobID: Int) -> Double? {
        let result = call("ReqshadowFactor", with: [.number(Double(jobID))]).numberValue
        return result
    }

    public func drawOnTop(forRobeID robeID: Int, genderID: Int, jobID: Int, actionIndex: Int, frameIndex: Int) -> Bool {
        let arguments: [LuaValue] = [robeID, genderID, jobID, actionIndex, frameIndex].map { .number(Double($0)) }
        let result = call("_New_DrawOnTop", with: arguments).booleanValue
        return result ?? false
    }

    private func call(_ name: String, with arguments: [LuaValue]) -> LuaValue {
        do {
            return try context.call(name, with: arguments)
        } catch {
            logger.warning("\(error)")
            return .nil
        }
    }
}

extension ResourceManager {
    public func scriptContext() async -> ScriptContext {
        await cachedResource(forIdentifier: "ScriptContext") { [self] in
            let contextLoader = ContextLoader()
            let context = await contextLoader.context(using: self)
            return ScriptContext(context: context)
        }
    }
}
