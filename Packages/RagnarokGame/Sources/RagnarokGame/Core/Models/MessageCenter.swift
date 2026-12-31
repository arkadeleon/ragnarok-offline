//
//  MessageCenter.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/1/23.
//

import Foundation
import Observation
import RagnarokConstants
import RagnarokLocalization
import RagnarokNetwork
import RagnarokPackets

@MainActor
@Observable
final class MessageCenter {
    enum MessageType {
        case system
        case info
        case error
    }

    enum MessageCategory {
        case general
        case item
        case skill
        case battle
        case exp
    }

    struct MessageColor: Equatable, Sendable {
        static let red = MessageColor(red: 255, green: 0, blue: 0)
        static let yellow = MessageColor(red: 255, green: 255, blue: 0)
        static let cyan = MessageColor(red: 0, green: 255, blue: 255)

        var red: UInt8
        var green: UInt8
        var blue: UInt8

        init(red: UInt8, green: UInt8, blue: UInt8) {
            self.red = red
            self.green = green
            self.blue = blue
        }

        init(bgr: UInt32) {
            self.red = UInt8(bgr & 0xFF)
            self.green = UInt8((bgr >> 8) & 0xFF)
            self.blue = UInt8((bgr >> 16) & 0xFF)
        }

        init(rgb: UInt32) {
            self.red = UInt8((rgb >> 16) & 0xFF)
            self.green = UInt8((rgb >> 8) & 0xFF)
            self.blue = UInt8(rgb & 0xFF)
        }
    }

    struct Message: Identifiable {
        let id = UUID()
        var content: String
        var type: MessageCenter.MessageType?
        var category: MessageCenter.MessageCategory?
        var color: MessageCenter.MessageColor?

        init(
            content: String,
            type: MessageCenter.MessageType,
            category: MessageCenter.MessageCategory,
            color: MessageCenter.MessageColor? = nil
        ) {
            self.content = content
            self.type = type
            self.category = category
            self.color = color
        }

        init(from message: ChatMessage) {
            self.content = message.content
            self.color = message.color != 0 ? MessageCenter.MessageColor(bgr: message.color) : nil
        }
    }

    struct Broadcast: Identifiable {
        let id = UUID()
        var content: String
        var color: MessageCenter.MessageColor
        var fontSize: Int

        init(
            content: String,
            color: MessageCenter.MessageColor,
            fontSize: Int = 12
        ) {
            self.content = content
            self.color = color
            self.fontSize = fontSize
        }
    }

    let itemInfoTable: ItemInfoTable
    let skillInfoTable: SkillInfoTable
    let messageStringTable: MessageStringTable

    private let messageCapacity = 400
    private let broadcastCapacity = 3
    private let broadcastDuration: Duration = .seconds(20)

    var messages: [MessageCenter.Message] = [] {
        didSet {
            if messages.count > messageCapacity {
                messages.removeFirst(messages.count - messageCapacity)
            }
        }
    }

    var broadcasts: [MessageCenter.Broadcast] = []

    var inputHistory = ChatInputHistory()

    @ObservationIgnored private var broadcastExpirationTasks: [UUID : Task<Void, Never>] = [:]

    init(itemInfoTable: ItemInfoTable, skillInfoTable: SkillInfoTable, messageStringTable: MessageStringTable) {
        self.itemInfoTable = itemInfoTable
        self.skillInfoTable = skillInfoTable
        self.messageStringTable = messageStringTable
    }

    // MARK: - Map

    func addMessage(for packet: PACKET_ZC_ACK_REQ_DISCONNECT) {
        guard packet.result != 0 else {
            return
        }

        let messageString = messageStringTable[502]
        let message = MessageCenter.Message(content: messageString, type: .error, category: .general)
        messages.append(message)
    }

    // MARK: - Status

    func addMessages(for property: StatusProperty, oldStatus: CharacterStatus, newStatus: CharacterStatus, overweightThresholdPercent: Int) {
        switch property {
        case .weight:
            guard newStatus.maxWeight > 0 else {
                return
            }

            let oldPercent = (oldStatus.weight * 100) / newStatus.maxWeight
            let percent = (newStatus.weight * 100) / newStatus.maxWeight

            if percent > oldPercent {
                if percent >= overweightThresholdPercent && oldPercent < overweightThresholdPercent {
                    let messageString = messageStringTable[3311, arguments: overweightThresholdPercent]
                    let message = MessageCenter.Message(content: messageString, type: .error, category: .general)
                    messages.append(message)
                }
                if percent >= 90 && oldPercent < 90 {
                    let messageString = messageStringTable[307]
                    let message = MessageCenter.Message(content: messageString, type: .error, category: .general)
                    messages.append(message)
                }
            } else if percent < oldPercent {
                if percent < overweightThresholdPercent && oldPercent >= overweightThresholdPercent {
                    let messageString = messageStringTable[308]
                    let message = MessageCenter.Message(content: messageString, type: .system, category: .general)
                    messages.append(message)
                }
                if percent < 90 && oldPercent >= 90 {
                    let messageString = messageStringTable[309]
                    let message = MessageCenter.Message(content: messageString, type: .system, category: .general)
                    messages.append(message)
                }
            }
        case .maxweight:
            guard oldStatus.maxWeight > 0 && newStatus.maxWeight > oldStatus.maxWeight else {
                return
            }

            let oldPercent = (newStatus.weight * 100) / oldStatus.maxWeight
            let percent = (newStatus.weight * 100) / newStatus.maxWeight

            if percent < overweightThresholdPercent && oldPercent >= overweightThresholdPercent {
                let messageString = messageStringTable[308]
                let message = MessageCenter.Message(content: messageString, type: .system, category: .general)
                messages.append(message)
            }
            if percent < 90 && oldPercent >= 90 {
                let messageString = messageStringTable[309]
                let message = MessageCenter.Message(content: messageString, type: .system, category: .general)
                messages.append(message)
            }
        case .manner:
            if newStatus.manner < 0 {
                let messageString = messageStringTable[664, arguments: -newStatus.manner]
                let message = MessageCenter.Message(content: messageString, type: .error, category: .general)
                messages.append(message)
            } else if oldStatus.manner < 0 {
                let messageString = messageStringTable[665]
                let message = MessageCenter.Message(content: messageString, type: .system, category: .general)
                messages.append(message)
            }
        default:
            break
        }
    }

    func addMessage(for packet: PACKET_ZC_NOTIFY_EXP) {
        if packet.expType == 0 {
            if packet.varID == 1 {
                let messageString = messageStringTable[1613, arguments: packet.amount]
                let message = MessageCenter.Message(content: messageString, type: .info, category: .exp)
                messages.append(message)
            } else if packet.varID == 2 {
                let messageString = messageStringTable[1614, arguments: packet.amount]
                let message = MessageCenter.Message(content: messageString, type: .info, category: .exp)
                messages.append(message)
            }
        } else if packet.expType == 1 {
            if packet.varID == 1 {
                // TODO: Experience gained from Quest, Base:
            } else if packet.varID == 2 {
                // TODO: Experience gained from Quest, Job:
            }
        }
    }

    // MARK: - Item

    func addMessage(for packet: PACKET_ZC_ITEM_PICKUP_ACK) {
        if packet.result == 0 {
            let itemID = Int(packet.nameid)
            let itemName: String = if packet.IsIdentified != 0 {
                itemInfoTable.localizedIdentifiedItemName(forItemID: itemID) ?? "\(itemID)"
            } else {
                itemInfoTable.localizedUnidentifiedItemName(forItemID: itemID) ?? "\(itemID)"
            }
            let messageString = messageStringTable[153, arguments: itemName, packet.count]
            let message = MessageCenter.Message(content: messageString, type: .system, category: .item)
            messages.append(message)
        } else {
            let pickupFailedMessage = ItemPickupFailedMessage(from: packet)
            let messageString = messageStringTable[pickupFailedMessage.messageID]
            let message = MessageCenter.Message(content: messageString, type: .error, category: .item)
            messages.append(message)
        }
    }

    func addMessage(for packet: PACKET_ZC_ACK_OPEN_MSGBOX_EXTEND_BODYITEM_SIZE) {
        guard let expansionMessage = InventoryExpansionMessage(from: packet) else {
            return
        }

        let messageString = messageStringTable[expansionMessage.messageID]
        let message = MessageCenter.Message(content: messageString, type: .error, category: .item)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_ACK_EXTEND_BODYITEM_SIZE) {
        guard let expansionMessage = InventoryExpansionMessage(from: packet) else {
            return
        }

        let messageString = messageStringTable[expansionMessage.messageID]
        let message = MessageCenter.Message(content: messageString, type: packet.result == 0 ? .system : .error, category: .item)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_REQ_WEAR_EQUIP_ACK, itemID: Int) {
        guard let flag = ItemEquipAcknowledgeFlag(rawValue: Int(packet.result)) else {
            return
        }

        if flag == .ok {
            let itemName = itemInfoTable.localizedIdentifiedItemName(forItemID: itemID) ?? "\(itemID)"
            let messageString = messageStringTable[170]
            let message = MessageCenter.Message(content: "\(itemName) " + messageString, type: .system, category: .item)
            messages.append(message)
        } else {
            let messageString = messageStringTable[372]
            let message = MessageCenter.Message(content: messageString, type: .error, category: .item)
            messages.append(message)
        }
    }

    func addMessage(for packet: PACKET_ZC_REQ_TAKEOFF_EQUIP_ACK, itemID: Int) {
        guard let flag = ItemEquipAcknowledgeFlag(rawValue: Int(packet.flag)) else {
            return
        }

        if flag != .ok {
            let itemName = itemInfoTable.localizedIdentifiedItemName(forItemID: itemID) ?? "\(itemID)"
            let messageString = messageStringTable[171]
            let message = MessageCenter.Message(content: "\(itemName) " + messageString, type: .error, category: .item)
            messages.append(message)
        }
    }

    func addMessage(for packet: PACKET_ZC_ACK_TAKEOFF_EQUIP_ALL) {
        guard packet.result == 1 || packet.result == 2 else {
            return
        }

        let messageString = messageStringTable[3956]
        let message = MessageCenter.Message(content: messageString, type: .error, category: .item)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_REQ_WEAR_SWITCHEQUIP_ADD_RESULT, itemID: Int?) {
        if packet.flag == 0 {
            guard let itemID else {
                return
            }

            let itemName = itemInfoTable.localizedIdentifiedItemName(forItemID: itemID) ?? "\(itemID)"
            let messageString = messageStringTable[3143]
            let message = MessageCenter.Message(content: "\(itemName)\(messageString)", type: .system, category: .item)
            messages.append(message)
        } else {
            let messageString = messageStringTable[3033]
            let message = MessageCenter.Message(content: messageString, type: .error, category: .item)
            messages.append(message)
        }
    }

    func addMessage(for packet: PACKET_ZC_REQ_WEAR_SWITCHEQUIP_REMOVE_RESULT, itemID: Int?) {
        if packet.failure == 0 {
            guard let itemID else {
                return
            }

            let itemName = itemInfoTable.localizedIdentifiedItemName(forItemID: itemID) ?? "\(itemID)"
            let messageString = messageStringTable[3144]
            let message = MessageCenter.Message(content: "\(itemName)\(messageString)", type: .system, category: .item)
            messages.append(message)
        } else {
            let messageString = messageStringTable[3009]
            let message = MessageCenter.Message(content: messageString, type: .error, category: .item)
            messages.append(message)
        }
    }

    func addMessage(for packet: PACKET_ZC_REQ_FULLSWITCH_RESULT) {
        guard packet.failed != 0 else {
            return
        }

        let messageString = messageStringTable[3040]
        let message = MessageCenter.Message(content: messageString, type: .error, category: .item)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_NOTIFY_BIND_ON_EQUIP, itemID: Int) {
        let itemName = itemInfoTable.localizedIdentifiedItemName(forItemID: itemID) ?? "\(itemID)"
        let messageString = messageStringTable[1328, arguments: itemName]
        let message = MessageCenter.Message(content: messageString, type: .system, category: .item)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_ACK_ITEMIDENTIFY) {
        let messageID = packet.result == 0 ? 491 : 492
        let messageString = messageStringTable[messageID]
        let message = MessageCenter.Message(content: messageString, type: packet.result == 0 ? .system : .error, category: .item)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_ACK_ITEMCOMPOSITION) {
        let messageID = packet.result == 0 ? 493 : 494
        let messageString = messageStringTable[messageID]
        let message = MessageCenter.Message(content: messageString, type: packet.result == 0 ? .system : .error, category: .item)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_ACK_ITEMREPAIR) {
        let messageID = packet.result == 0 ? 813 : 814
        let messageString = messageStringTable[messageID]
        let message = MessageCenter.Message(content: messageString, type: packet.result == 0 ? .system : .error, category: .item)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_NOTIFY_WEAPONITEMLIST) {
        guard packet.items.isEmpty else {
            return
        }

        let messageString = messageStringTable[424]
        let message = MessageCenter.Message(content: messageString, type: .error, category: .item)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_ACK_WEAPONREFINE) {
        guard let weaponRefineUsedMessage = WeaponRefineUsedMessage(from: packet) else {
            return
        }

        let itemID = Int(packet.itemId)
        let itemName = itemInfoTable.localizedIdentifiedItemName(forItemID: itemID) ?? "\(itemID)"
        let messageString = messageStringTable[weaponRefineUsedMessage.messageID, arguments: itemName]
        let message = MessageCenter.Message(content: messageString, type: packet.result == 0 ? .system : .error, category: .item)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_ACK_ITEMREFINING) {
        guard let itemRefinedMessage = ItemRefinedMessage(from: packet) else {
            return
        }

        let messageString = messageStringTable[itemRefinedMessage.messageID]
        let message = MessageCenter.Message(content: messageString, type: packet.result == 0 ? .system : .error, category: .item)
        messages.append(message)
    }

    func addItemRefinementUnavailableMessage() {
        let messageString = messageStringTable[2970]
        let message = MessageCenter.Message(content: messageString, type: .error, category: .item)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_MAKABLEITEMLIST) {
        guard packet.items.isEmpty else {
            return
        }

        let messageString = messageStringTable[424]
        let message = MessageCenter.Message(content: messageString, type: .error, category: .item)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_ACK_REQMAKINGITEM) {
        guard let itemMakingResultMessage = ItemMakingResultMessage(from: packet) else {
            return
        }

        let itemID = Int(packet.itemId)
        let itemName = itemInfoTable.localizedIdentifiedItemName(forItemID: itemID) ?? "\(itemID)"
        let messageString = messageStringTable[itemMakingResultMessage.messageID, arguments: itemName]
        let isSuccess = packet.result % 2 == 0
        let message = MessageCenter.Message(content: messageString, type: isSuccess ? .system : .error, category: .item)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_ACK_MERGE_ITEM) {
        guard let itemMergeResultMessage = ItemMergeResultMessage(from: packet) else {
            return
        }

        let messageString = messageStringTable[itemMergeResultMessage.messageID]
        let message = MessageCenter.Message(content: messageString, type: packet.reason == 0 ? .system : .error, category: .item)
        messages.append(message)
    }

    func addItemMergeSelectionErrorMessage() {
        let messageString = messageStringTable[2170]
        let message = MessageCenter.Message(content: messageString, type: .error, category: .item)
        messages.append(message)
    }

    // MARK: - Storage

    // MARK: - Cart

    func addMessage(for packet: PACKET_ZC_ACK_ADDITEM_TO_CART) {
        if packet.result == 0 {
            let messageString = messageStringTable[220]
            let message = MessageCenter.Message(content: messageString, type: .error, category: .item)
            messages.append(message)
        } else if packet.result == 1 {
            let messageString = messageStringTable[221]
            let message = MessageCenter.Message(content: messageString, type: .error, category: .item)
            messages.append(message)
        }
    }

    // MARK: - Action

    func addMessage(for objectAction: MapObjectAction, account: AccountInfo?) {
        if objectAction.damage > 0 {
            if objectAction.sourceObjectID == account?.accountID {
                // I deal damage
                let messageString = messageStringTable[1607, arguments: "\(objectAction.targetObjectID)", objectAction.damage]
                let message = MessageCenter.Message(content: messageString, type: .info, category: .battle)
                messages.append(message)
            } else if objectAction.targetObjectID == account?.accountID {
                // I receive damage
                let messageString = messageStringTable[1605, arguments: "\(objectAction.sourceObjectID)", objectAction.damage]
                let message = MessageCenter.Message(content: messageString, type: .info, category: .battle)
                messages.append(message)
            }

            // TODO: My buddy deals damage

            // TODO: My buddy receives damage

            // TODO: Party member deals damage

            // TODO: Party member receives damage
        }
    }

    func addMessage(for packet: PACKET_ZC_ACTION_FAILURE, jobID: JobID?) {
        guard let attackFailedMessage = AttackFailedMessage(from: packet, jobID: jobID) else {
            return
        }

        let messageString = messageStringTable[attackFailedMessage.messageID]
        let message = MessageCenter.Message(content: messageString, type: packet.type == 3 ? .system : .error, category: .item)
        messages.append(message)
    }

    // MARK: - Skill

    func addMessage(for packet: PACKET_ZC_ACK_TOUSESKILL) {
        guard packet.flag == 0 else {
            return
        }

        let useSkillFailedMessage = UseSkillFailedMessage(from: packet)
        let messageString = messageStringTable[useSkillFailedMessage.messageID]
        let message = MessageCenter.Message(content: messageString, type: .error, category: .skill)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_ACK_REMEMBER_WARPPOINT) {
        guard let warpPointRememberedMessage = WarpPointRememberedMessage(from: packet) else {
            return
        }

        let messageString = messageStringTable[warpPointRememberedMessage.messageID]
        let messageType: MessageCenter.MessageType = packet.type == 0 ? .system : .error
        let message = MessageCenter.Message(content: messageString, type: messageType, category: .skill)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_MSG_SKILL) {
        let skillID = Int(packet.skillId)
        let skillName = skillInfoTable.localizedSkillName(forSkillID: skillID) ?? "\(skillID)"
        let messageString = messageStringTable[Int(packet.msgId)]
        let messageColor = MessageCenter.MessageColor(bgr: 0xFFCDCD)
        let message = MessageCenter.Message(content: "[\(skillName)] \(messageString)", type: .system, category: .skill, color: messageColor)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_SKILLMSG) {
        guard let skillMessage = SkillMessage(from: packet) else {
            return
        }

        let messageString = messageStringTable[skillMessage.messageID]
        let messageColor = MessageCenter.MessageColor(bgr: 0x9B9BFF)
        let message = MessageCenter.Message(content: messageString, type: .system, category: .skill, color: messageColor)
        messages.append(message)
    }

    // MARK: - Chat

    func add(_ message: ChatMessage) {
        messages.append(.init(from: message))
    }

    func addMessage(for packet: PACKET_ZC_MSG) {
        let messageID = Int(packet.msgId)
        let messageString = messageStringTable[messageID]
        let messageType: MessageCenter.MessageType = switch messageID {
        case 1221, 1222, 1879, 1880, 2182: .error
        default: .system
        }
        let message = MessageCenter.Message(content: messageString, type: messageType, category: .general)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_MSG_VALUE) {
        let messageID = Int(packet.message)
        let messageString: String
        if messageID == 3278 {
            let itemID = Int(packet.value)
            let itemName = itemInfoTable.localizedIdentifiedItemName(forItemID: itemID) ?? "\(itemID)"
            messageString = messageStringTable[messageID, arguments: itemName]
        } else {
            messageString = messageStringTable[messageID, arguments: Int(packet.value)]
        }
        let message = MessageCenter.Message(content: messageString, type: .info, category: .general)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_MSG_COLOR) {
        let messageID = Int(packet.MessageId)
        let messageString = messageStringTable[messageID]
        let messageType: MessageCenter.MessageType
        let messageColor: MessageCenter.MessageColor
        switch messageID {
        case 1221, 1222, 1879, 1880, 2182:
            messageType = .error
            messageColor = .red
        default:
            messageType = .system
            messageColor = MessageCenter.MessageColor(bgr: packet.MessageColor)
        }
        let message = MessageCenter.Message(content: messageString, type: messageType, category: .general, color: messageColor)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_FORMATSTRING_MSG) {
        let messageID = Int(packet.MessageId)
        let format = messageStringTable[messageID]
        let placeholderCount = format.components(separatedBy: "%s").count - 1
        let arguments = packet.MessageString.split(separator: "\0", omittingEmptySubsequences: false).map(String.init)
        let messageString: String
        switch placeholderCount {
        case 0:
            messageString = format
        case 1:
            messageString = messageStringTable[messageID, arguments: arguments[0]]
        case 2 where arguments.count >= 2:
            messageString = messageStringTable[messageID, arguments: arguments[0], arguments[1]]
        case 3 where arguments.count >= 3:
            messageString = messageStringTable[messageID, arguments: arguments[0], arguments[1], arguments[2]]
        default:
            return
        }
        let message = MessageCenter.Message(content: messageString, type: .system, category: .general)
        messages.append(message)
    }

    // MARK: - Broadcast

    func addMessage(for packet: PACKET_ZC_BROADCAST) {
        var content = packet.message
        var color: MessageCenter.MessageColor = .yellow

        let prefix = String(content.prefix(4)).lowercased()
        if prefix == "tool", content.count >= 10 {
            let colorStart = content.index(content.startIndex, offsetBy: 4)
            let colorEnd = content.index(colorStart, offsetBy: 6)
            if let rgb = UInt32(content[colorStart..<colorEnd], radix: 16) {
                color = MessageCenter.MessageColor(rgb: rgb)
            }
            content = String(content[colorEnd...])
        } else if prefix == "blue" {
            color = .cyan
            content = String(content.dropFirst(4))
        } else if content.hasPrefix("블루") {
            color = .cyan
            content = String(content.dropFirst(2))
        } else if prefix == "micc", content.utf8.count >= 34 {
            let utf8 = content.utf8
            let colorStart = utf8.index(utf8.startIndex, offsetBy: 28)
            let colorEnd = utf8.index(colorStart, offsetBy: 6)
            if let hex = String(utf8[colorStart..<colorEnd]), let rgb = UInt32(hex, radix: 16) {
                color = MessageCenter.MessageColor(rgb: rgb)
            }
            content = String(utf8[colorEnd...]) ?? ""
        } else if prefix == "ssss" {
            content = String(content.dropFirst(4))
        } else {
            content = stripBroadcastTag(in: content)
        }

        guard !content.isEmpty else {
            return
        }

        let broadcast = MessageCenter.Broadcast(content: content, color: color)
        addBroadcast(broadcast)
    }

    func addMessage(for packet: PACKET_ZC_BROADCAST2) {
        let content = stripBroadcastTag(in: packet.message)
        guard !content.isEmpty else {
            return
        }

        let color = MessageCenter.MessageColor(rgb: packet.fontColor)
        let fontSize = packet.fontSize > 0 ? min(max(Int(packet.fontSize), 12), 20) : 12
        let broadcast = MessageCenter.Broadcast(content: content, color: color, fontSize: fontSize)
        addBroadcast(broadcast)
    }

    func clearBroadcasts() {
        for task in broadcastExpirationTasks.values {
            task.cancel()
        }
        broadcastExpirationTasks.removeAll()
        broadcasts.removeAll()
    }

    private func addBroadcast(_ broadcast: MessageCenter.Broadcast) {
        let message = MessageCenter.Message(content: broadcast.content, type: .system, category: .general, color: broadcast.color)
        messages.append(message)

        broadcasts.append(broadcast)
        if broadcasts.count > broadcastCapacity {
            let overflowCount = broadcasts.count - broadcastCapacity
            for removedBroadcast in broadcasts.prefix(overflowCount) {
                broadcastExpirationTasks.removeValue(forKey: removedBroadcast.id)?.cancel()
            }
            broadcasts.removeFirst(overflowCount)
        }

        let broadcastID = broadcast.id
        let duration = broadcastDuration
        broadcastExpirationTasks[broadcastID] = Task { [weak self] in
            try? await Task.sleep(for: duration)
            guard !Task.isCancelled else {
                return
            }
            self?.removeBroadcast(id: broadcastID)
        }
    }

    private func removeBroadcast(id: UUID) {
        broadcastExpirationTasks.removeValue(forKey: id)
        broadcasts.removeAll(where: { $0.id == id })
    }

    private func stripBroadcastTag(in text: String) -> String {
        guard let hashIndex = text.firstIndex(of: "#"), hashIndex > text.startIndex else {
            return text
        }
        if let colonIndex = text.firstIndex(of: ":") {
            guard hashIndex < colonIndex else {
                return text
            }
            return String(text[..<hashIndex]) + String(text[colonIndex...])
        }
        return String(text[..<hashIndex])
    }

    // MARK: - NPC Shop

    func addMessage(for packet: PACKET_ZC_PC_PURCHASE_RESULT) {
        let messageID: Int = switch packet.result {
        case 0: 54
        case 1: 55
        case 2: 56
        case 4: 230
        case 5: 281
        case 7: 1797
        default: 57
        }
        let messageString = messageStringTable[messageID]
        let message = MessageCenter.Message(content: messageString, type: packet.result == 0 ? .system : .error, category: .item)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_PC_SELL_RESULT) {
        let messageID = packet.result == 0 ? 54 : 57
        let messageString = messageStringTable[messageID]
        let message = MessageCenter.Message(content: messageString, type: packet.result == 0 ? .system : .error, category: .item)
        messages.append(message)
    }

    func addInsufficientZenyMessage() {
        let messageString = messageStringTable[55]
        let message = MessageCenter.Message(content: messageString, type: .error, category: .item)
        messages.append(message)
    }

    // MARK: - Banking

    // MARK: - Quest

    // MARK: - Memorial Dungeon

    // MARK: - Pet

    // MARK: - Homunculus

    // MARK: - Mercenary
}
