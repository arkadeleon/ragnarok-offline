//
//  EmotionList.swift
//  RagnarokScript
//
//  Created by Leon Li on 2026/12/31.
//

import Foundation
import RagnarokLua
import RagnarokResources

final public class EmotionList: Resource {
    public struct Entry: Equatable, Sendable {
        public let emotionID: Int
        public let messageStringID: Int?
        public let messageStringIDs: [Int]
        public let actionIndex: Int
        public let commands: [String]

        public var isChatProhibit: Bool {
            actionIndex == 1000
        }
    }

    public let entries: [EmotionList.Entry]
    public let order: [Int]
    public let emotionIDsByName: [String : Int]

    private let entriesByEmotionID: [Int : EmotionList.Entry]
    private let emotionIDsByCommand: [String : Int]

    public var diceEmotionID: Int? {
        emotionIDsByName["ET_DICE1"]
    }

    public var yutEmotionID: Int? {
        emotionIDsByName["ET_YUT1"]
    }

    public var chatProhibitEmotionID: Int? {
        emotionIDsByName["ET_CHAT_PROHIBIT"]
    }

    public init(
        entries: [EmotionList.Entry] = [],
        order: [Int] = [],
        emotionIDsByName: [String : Int] = [:]
    ) {
        self.entries = entries
        self.order = order
        self.emotionIDsByName = emotionIDsByName
        self.entriesByEmotionID = Dictionary(uniqueKeysWithValues: entries.map { ($0.emotionID, $0) })

        var emotionIDsByCommand: [String : Int] = [:]
        for entry in entries {
            for command in entry.commands {
                let normalizedCommand = command.normalizedEmotionCommand
                if !normalizedCommand.isEmpty, emotionIDsByCommand[normalizedCommand] == nil {
                    emotionIDsByCommand[normalizedCommand] = entry.emotionID
                }
            }
        }
        self.emotionIDsByCommand = emotionIDsByCommand
    }

    public func entry(forEmotionID emotionID: Int) -> EmotionList.Entry? {
        entriesByEmotionID[emotionID]
    }

    public func emotionID(forCommand command: String) -> Int? {
        emotionIDsByCommand[command.normalizedEmotionCommand]
    }

    public func emotionID(named name: String) -> Int? {
        emotionIDsByName[name]
    }
}

extension ResourceManager {
    public func emotionList() async -> EmotionList {
        await cachedResource(forIdentifier: "EmotionList") { [self] in
            let loader = EmotionListLoader()
            return await loader.emotionList(using: self)
        }
    }
}

private struct EmotionListLoader {
    func emotionList(using resourceManager: ResourceManager) async -> EmotionList {
        guard let script = await resourceManager.script(at: ["Emotion", "EmotionList"]) else {
            return EmotionList()
        }

        let context = LuaContext()

        do {
            try context.evaluate("""
            __emotionEntries = {}
            __emotionEntryOrder = {}
            __emotionCommands = {}
            __emotionMsgStringIDs = {}

            function c_GetMsgString(msgStringID)
                if type(msgStringID) == "number" and msgStringID >= 0 then
                    return { __msgStringID = msgStringID }
                end
                return ""
            end

            function InsertEmotionListTable(emotionID, msgStringID, actionIndex)
                if type(emotionID) ~= "number" or type(actionIndex) ~= "number" then
                    return
                end
                if __emotionEntries[emotionID] == nil then
                    __emotionEntryOrder[#__emotionEntryOrder + 1] = emotionID
                end
                __emotionEntries[emotionID] = {
                    emotionID,
                    type(msgStringID) == "number" and msgStringID or -1,
                    actionIndex,
                }
                if type(msgStringID) == "number" and msgStringID >= 0 then
                    local ids = __emotionMsgStringIDs[emotionID]
                    if ids == nil then
                        ids = {}
                        __emotionMsgStringIDs[emotionID] = ids
                    end
                    ids[#ids + 1] = msgStringID
                end
            end

            function InsertEmotionMsgListTable(emotionID, ...)
                if type(emotionID) ~= "number" then
                    return
                end
                local list = __emotionCommands[emotionID]
                if list == nil then
                    list = {}
                    __emotionCommands[emotionID] = list
                end
                local ids = __emotionMsgStringIDs[emotionID]
                if ids == nil then
                    ids = {}
                    __emotionMsgStringIDs[emotionID] = ids
                end
                local args = { ... }
                for i = 1, #args do
                    local arg = args[i]
                    if type(arg) == "string" and #arg > 0 then
                        list[#list + 1] = arg
                    elseif type(arg) == "table" and type(arg.__msgStringID) == "number" then
                        ids[#ids + 1] = arg.__msgStringID
                    end
                end
            end
            """)
        } catch {
            logger.warning("\(error)")
            return EmotionList()
        }

        do {
            try context.load(script)
        } catch {
            logger.warning("\(error)")
            return EmotionList()
        }

        do {
            try context.evaluate("""
            function GetEmotionEntries()
                local result = {}
                for i = 1, #__emotionEntryOrder do
                    local id = __emotionEntryOrder[i]
                    local entry = __emotionEntries[id]
                    if entry ~= nil then
                        result[#result + 1] = {
                            entry[1],
                            entry[2],
                            entry[3],
                            __emotionCommands[id] or {},
                            __emotionMsgStringIDs[id] or {},
                        }
                    end
                end
                return result
            end

            function GetEmotionOrderList()
                if type(EMOTION_ORDERLIST) ~= "table" then
                    return {}
                end
                local result = {}
                for i = 1, #EMOTION_ORDERLIST do
                    if type(EMOTION_ORDERLIST[i]) == "number" then
                        result[#result + 1] = EMOTION_ORDERLIST[i]
                    end
                end
                return result
            end

            function GetEmotionEnumPairs()
                local result = {}
                for name, value in pairs(_G) do
                    if type(name) == "string" and string.sub(name, 1, 3) == "ET_" and type(value) == "number" then
                        result[#result + 1] = { name, value }
                    end
                end
                return result
            end
            """)
        } catch {
            logger.warning("\(error)")
            return EmotionList()
        }

        let rawEntries = call("GetEmotionEntries", with: [], in: context).arrayValue ?? []
        var entries: [EmotionList.Entry] = []
        for rawEntry in rawEntries {
            guard let columns = rawEntry.arrayValue,
                  columns.count >= 5,
                  let emotionID = columns[0].intValue,
                  let rawMessageStringID = columns[1].intValue,
                  let actionIndex = columns[2].intValue else {
                continue
            }

            let messageStringID = rawMessageStringID >= 0 ? rawMessageStringID : nil
            let commands = (columns[3].arrayValue ?? []).compactMap(\.koreanStringValue)
            var messageStringIDs: [Int] = []
            for id in (columns[4].arrayValue ?? []).compactMap(\.intValue) where !messageStringIDs.contains(id) {
                messageStringIDs.append(id)
            }

            let entry = EmotionList.Entry(
                emotionID: emotionID,
                messageStringID: messageStringID,
                messageStringIDs: messageStringIDs,
                actionIndex: actionIndex,
                commands: commands
            )
            entries.append(entry)
        }

        let rawOrder = (call("GetEmotionOrderList", with: [], in: context).arrayValue ?? []).compactMap(\.intValue)
        var order: [Int] = []
        for emotionID in rawOrder where !order.contains(emotionID) {
            order.append(emotionID)
        }

        let rawEnumPairs = call("GetEmotionEnumPairs", with: [], in: context).arrayValue ?? []
        var emotionIDsByName: [String : Int] = [:]
        for pair in rawEnumPairs {
            guard let columns = pair.arrayValue,
                  columns.count >= 2,
                  let name = columns[0].stringValue,
                  let value = columns[1].intValue else {
                continue
            }
            emotionIDsByName[name] = value
        }

        return EmotionList(entries: entries, order: order, emotionIDsByName: emotionIDsByName)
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

private extension String {
    var normalizedEmotionCommand: String {
        let trimmedString = trimmingCharacters(in: .whitespaces)
        if trimmedString.hasPrefix("/") {
            return String(trimmedString.dropFirst()).lowercased()
        }
        return trimmedString.lowercased()
    }
}
