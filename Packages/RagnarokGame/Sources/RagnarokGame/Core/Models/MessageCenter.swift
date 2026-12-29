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
import RagnarokModels
import RagnarokNetwork
import RagnarokPackets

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

    struct Message: Identifiable {
        let id = UUID()
        var content: String
        var type: MessageCenter.MessageType?
        var category: MessageCenter.MessageCategory?

        init(content: String, type: MessageCenter.MessageType, category: MessageCenter.MessageCategory) {
            self.content = content
            self.type = type
            self.category = category
        }

        init(from message: ChatMessage) {
            self.content = message.content
        }
    }

    let itemInfoTable: ItemInfoTable
    let messageStringTable: MessageStringTable

    private let messageCapacity = 400

    var messages: [MessageCenter.Message] = [] {
        didSet {
            if messages.count > messageCapacity {
                messages.removeFirst(messages.count - messageCapacity)
            }
        }
    }

    var inputHistory = ChatInputHistory()

    init(itemInfoTable: ItemInfoTable, messageStringTable: MessageStringTable) {
        self.itemInfoTable = itemInfoTable
        self.messageStringTable = messageStringTable
    }

    // MARK: - Map

    func addMessage(for packet: PACKET_ZC_ACK_REQ_DISCONNECT) {
        guard packet.result != 0 else {
            return
        }

        let messageString = messageStringTable.localizedMessageString(forID: 502)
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
                    let messageString = messageStringTable.localizedMessageString(forID: 3311, arguments: overweightThresholdPercent)
                    let message = MessageCenter.Message(content: messageString, type: .error, category: .general)
                    messages.append(message)
                }
                if percent >= 90 && oldPercent < 90 {
                    let messageString = messageStringTable.localizedMessageString(forID: 307)
                    let message = MessageCenter.Message(content: messageString, type: .error, category: .general)
                    messages.append(message)
                }
            } else if percent < oldPercent {
                if percent < overweightThresholdPercent && oldPercent >= overweightThresholdPercent {
                    let messageString = messageStringTable.localizedMessageString(forID: 308)
                    let message = MessageCenter.Message(content: messageString, type: .system, category: .general)
                    messages.append(message)
                }
                if percent < 90 && oldPercent >= 90 {
                    let messageString = messageStringTable.localizedMessageString(forID: 309)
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
                let messageString = messageStringTable.localizedMessageString(forID: 308)
                let message = MessageCenter.Message(content: messageString, type: .system, category: .general)
                messages.append(message)
            }
            if percent < 90 && oldPercent >= 90 {
                let messageString = messageStringTable.localizedMessageString(forID: 309)
                let message = MessageCenter.Message(content: messageString, type: .system, category: .general)
                messages.append(message)
            }
        case .manner:
            if newStatus.manner < 0 {
                let messageString = messageStringTable.localizedMessageString(forID: 664, arguments: -newStatus.manner)
                let message = MessageCenter.Message(content: messageString, type: .error, category: .general)
                messages.append(message)
            } else if oldStatus.manner < 0 {
                let messageString = messageStringTable.localizedMessageString(forID: 665)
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
                let messageString = messageStringTable.localizedMessageString(forID: 1613, arguments: packet.amount)
                let message = MessageCenter.Message(content: messageString, type: .info, category: .exp)
                messages.append(message)
            } else if packet.varID == 2 {
                let messageString = messageStringTable.localizedMessageString(forID: 1614, arguments: packet.amount)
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
            let messageString = messageStringTable.localizedMessageString(forID: 153, arguments: itemName, packet.count)
            let message = MessageCenter.Message(content: messageString, type: .system, category: .item)
            messages.append(message)
        } else {
            let pickupFailedMessage = ItemPickupFailedMessage(from: packet)
            let messageString = messageStringTable.localizedMessageString(forID: pickupFailedMessage.messageID)
            let message = MessageCenter.Message(content: messageString, type: .error, category: .item)
            messages.append(message)
        }
    }

    func addMessage(for packet: PACKET_ZC_ACK_OPEN_MSGBOX_EXTEND_BODYITEM_SIZE) {
        guard let expansionMessage = InventoryExpansionMessage(from: packet) else {
            return
        }

        let messageString = messageStringTable.localizedMessageString(forID: expansionMessage.messageID)
        let message = MessageCenter.Message(content: messageString, type: .error, category: .item)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_ACK_EXTEND_BODYITEM_SIZE) {
        guard let expansionMessage = InventoryExpansionMessage(from: packet) else {
            return
        }

        let messageString = messageStringTable.localizedMessageString(forID: expansionMessage.messageID)
        let message = MessageCenter.Message(content: messageString, type: packet.result == 0 ? .system : .error, category: .item)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_REQ_WEAR_EQUIP_ACK, itemID: Int) {
        guard let flag = ItemEquipAcknowledgeFlag(rawValue: Int(packet.result)) else {
            return
        }

        if flag == .ok {
            let itemName = itemInfoTable.localizedIdentifiedItemName(forItemID: itemID) ?? "\(itemID)"
            let messageString = messageStringTable.localizedMessageString(forID: 170)
            let message = MessageCenter.Message(content: "\(itemName) " + messageString, type: .system, category: .item)
            messages.append(message)
        } else {
            let messageString = messageStringTable.localizedMessageString(forID: 372)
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
            let messageString = messageStringTable.localizedMessageString(forID: 171)
            let message = MessageCenter.Message(content: "\(itemName) " + messageString, type: .error, category: .item)
            messages.append(message)
        }
    }

    func addMessage(for packet: PACKET_ZC_ACK_TAKEOFF_EQUIP_ALL) {
        guard packet.result == 1 || packet.result == 2 else {
            return
        }

        let messageString = messageStringTable.localizedMessageString(forID: 3956)
        let message = MessageCenter.Message(content: messageString, type: .error, category: .item)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_REQ_WEAR_SWITCHEQUIP_ADD_RESULT, itemID: Int?) {
        if packet.flag == 0 {
            guard let itemID else {
                return
            }

            let itemName = itemInfoTable.localizedIdentifiedItemName(forItemID: itemID) ?? "\(itemID)"
            let messageString = messageStringTable.localizedMessageString(forID: 3143)
            let message = MessageCenter.Message(content: "\(itemName)\(messageString)", type: .system, category: .item)
            messages.append(message)
        } else {
            let messageString = messageStringTable.localizedMessageString(forID: 3033)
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
            let messageString = messageStringTable.localizedMessageString(forID: 3144)
            let message = MessageCenter.Message(content: "\(itemName)\(messageString)", type: .system, category: .item)
            messages.append(message)
        } else {
            let messageString = messageStringTable.localizedMessageString(forID: 3009)
            let message = MessageCenter.Message(content: messageString, type: .error, category: .item)
            messages.append(message)
        }
    }

    func addMessage(for packet: PACKET_ZC_REQ_FULLSWITCH_RESULT) {
        guard packet.failed != 0 else {
            return
        }

        let messageString = messageStringTable.localizedMessageString(forID: 3040)
        let message = MessageCenter.Message(content: messageString, type: .error, category: .item)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_NOTIFY_BIND_ON_EQUIP, itemID: Int) {
        let itemName = itemInfoTable.localizedIdentifiedItemName(forItemID: itemID) ?? "\(itemID)"
        let messageString = messageStringTable.localizedMessageString(forID: 1328, arguments: itemName)
        let message = MessageCenter.Message(content: messageString, type: .system, category: .item)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_ACK_ITEMIDENTIFY) {
        let messageID = packet.result == 0 ? 491 : 492
        let messageString = messageStringTable.localizedMessageString(forID: messageID)
        let message = MessageCenter.Message(content: messageString, type: packet.result == 0 ? .system : .error, category: .item)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_ACK_ITEMCOMPOSITION) {
        let messageID = packet.result == 0 ? 493 : 494
        let messageString = messageStringTable.localizedMessageString(forID: messageID)
        let message = MessageCenter.Message(content: messageString, type: packet.result == 0 ? .system : .error, category: .item)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_ACK_ITEMREPAIR) {
        let messageID = packet.result == 0 ? 813 : 814
        let messageString = messageStringTable.localizedMessageString(forID: messageID)
        let message = MessageCenter.Message(content: messageString, type: packet.result == 0 ? .system : .error, category: .item)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_NOTIFY_WEAPONITEMLIST) {
        guard packet.items.isEmpty else {
            return
        }

        let messageString = messageStringTable.localizedMessageString(forID: 424)
        let message = MessageCenter.Message(content: messageString, type: .error, category: .item)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_ACK_WEAPONREFINE) {
        guard let weaponRefineUsedMessage = WeaponRefineUsedMessage(from: packet) else {
            return
        }

        let itemID = Int(packet.itemId)
        let itemName = itemInfoTable.localizedIdentifiedItemName(forItemID: itemID) ?? "\(itemID)"
        let messageString = messageStringTable.localizedMessageString(forID: weaponRefineUsedMessage.messageID, arguments: itemName)
        let message = MessageCenter.Message(content: messageString, type: packet.result == 0 ? .system : .error, category: .item)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_ACK_ITEMREFINING) {
        guard let itemRefinedMessage = ItemRefinedMessage(from: packet) else {
            return
        }

        let messageString = messageStringTable.localizedMessageString(forID: itemRefinedMessage.messageID)
        let message = MessageCenter.Message(content: messageString, type: packet.result == 0 ? .system : .error, category: .item)
        messages.append(message)
    }

    func addItemRefinementUnavailableMessage() {
        let messageString = messageStringTable.localizedMessageString(forID: 2970)
        let message = MessageCenter.Message(content: messageString, type: .error, category: .item)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_MAKABLEITEMLIST) {
        guard packet.items.isEmpty else {
            return
        }

        let messageString = messageStringTable.localizedMessageString(forID: 424)
        let message = MessageCenter.Message(content: messageString, type: .error, category: .item)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_ACK_REQMAKINGITEM) {
        guard let itemMakingResultMessage = ItemMakingResultMessage(from: packet) else {
            return
        }

        let itemID = Int(packet.itemId)
        let itemName = itemInfoTable.localizedIdentifiedItemName(forItemID: itemID) ?? "\(itemID)"
        let messageString = messageStringTable.localizedMessageString(forID: itemMakingResultMessage.messageID, arguments: itemName)
        let isSuccess = packet.result % 2 == 0
        let message = MessageCenter.Message(content: messageString, type: isSuccess ? .system : .error, category: .item)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_ACK_MERGE_ITEM) {
        guard let itemMergeResultMessage = ItemMergeResultMessage(from: packet) else {
            return
        }

        let messageString = messageStringTable.localizedMessageString(forID: itemMergeResultMessage.messageID)
        let message = MessageCenter.Message(content: messageString, type: packet.reason == 0 ? .system : .error, category: .item)
        messages.append(message)
    }

    func addItemMergeSelectionErrorMessage() {
        let messageString = messageStringTable.localizedMessageString(forID: 2170)
        let message = MessageCenter.Message(content: messageString, type: .error, category: .item)
        messages.append(message)
    }

    // MARK: - Storage

    // MARK: - Cart

    func addMessage(for packet: PACKET_ZC_ACK_ADDITEM_TO_CART) {
        if packet.result == 0 {
            let messageString = messageStringTable.localizedMessageString(forID: 220)
            let message = MessageCenter.Message(content: messageString, type: .error, category: .item)
            messages.append(message)
        } else if packet.result == 1 {
            let messageString = messageStringTable.localizedMessageString(forID: 221)
            let message = MessageCenter.Message(content: messageString, type: .error, category: .item)
            messages.append(message)
        }
    }

    // MARK: - Action

    func addMessage(for objectAction: MapObjectAction, account: AccountInfo?) {
        if objectAction.damage > 0 {
            if objectAction.sourceObjectID == account?.accountID {
                // I deal damage
                let messageString = messageStringTable.localizedMessageString(forID: 1607, arguments: "\(objectAction.targetObjectID)", objectAction.damage)
                let message = MessageCenter.Message(content: messageString, type: .info, category: .battle)
                messages.append(message)
            } else if objectAction.targetObjectID == account?.accountID {
                // I receive damage
                let messageString = messageStringTable.localizedMessageString(forID: 1605, arguments: "\(objectAction.sourceObjectID)", objectAction.damage)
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

        let messageString = messageStringTable.localizedMessageString(forID: attackFailedMessage.messageID)
        let message = MessageCenter.Message(content: messageString, type: packet.type == 3 ? .system : .error, category: .item)
        messages.append(message)
    }

    // MARK: - Skill

    func addMessage(for packet: PACKET_ZC_ACK_TOUSESKILL) {
        guard packet.flag == 0 else {
            return
        }

        let useSkillFailedMessage = UseSkillFailedMessage(from: packet)
        let messageString = messageStringTable.localizedMessageString(forID: useSkillFailedMessage.messageID)
        let message = MessageCenter.Message(content: messageString, type: .error, category: .skill)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_ACK_REMEMBER_WARPPOINT) {
        guard let warpPointRememberedMessage = WarpPointRememberedMessage(from: packet) else {
            return
        }

        let messageString = messageStringTable.localizedMessageString(forID: warpPointRememberedMessage.messageID)
        let messageType: MessageCenter.MessageType = packet.type == 0 ? .system : .error
        let message = MessageCenter.Message(content: messageString, type: messageType, category: .skill)
        messages.append(message)
    }

    // MARK: - Chat

    func add(_ message: ChatMessage) {
        messages.append(.init(from: message))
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
        let messageString = messageStringTable.localizedMessageString(forID: messageID)
        let message = MessageCenter.Message(content: messageString, type: packet.result == 0 ? .system : .error, category: .item)
        messages.append(message)
    }

    func addMessage(for packet: PACKET_ZC_PC_SELL_RESULT) {
        let messageID = packet.result == 0 ? 54 : 57
        let messageString = messageStringTable.localizedMessageString(forID: messageID)
        let message = MessageCenter.Message(content: messageString, type: packet.result == 0 ? .system : .error, category: .item)
        messages.append(message)
    }

    func addInsufficientZenyMessage() {
        let messageString = messageStringTable.localizedMessageString(forID: 55)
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
