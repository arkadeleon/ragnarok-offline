//
//  Inventory.swift
//  RagnarokModels
//
//  Created by Leon Li on 2025/4/10.
//

import RagnarokConstants
import RagnarokPackets

public struct Inventory {
    public static let baseSize = 100

    public var items: [Int : InventoryItem] = [:]
    public var swapEquipPositions: [Int : EquipPositions] = [:]
    public var expansionSize = 0

    public var maxSize: Int {
        Self.baseSize + expansionSize
    }

    public var usableItems: [InventoryItem] {
        let usableItems = items.values.filter(\.isUsable)
        return usableItems.sorted()
    }

    public var equipItems: [InventoryItem] {
        let equipItems = items.values.filter(\.isEquippable)
        return equipItems.sorted()
    }

    public var etcItems: [InventoryItem] {
        let etcItems = items.values.filter(\.isEtc)
        return etcItems.sorted()
    }

    public var hasTokenOfSiegfried: Bool {
        // F_Token_Of_Siegfried, E_Token_Of_Siegfried, Token_Of_Siegfried, DF_Token_Of_Siegfried
        let itemIDs: Set<Int> = [6293, 6316, 7621, 25310]
        return items.values.contains {
            itemIDs.contains($0.itemID) && $0.amount > 0
        }
    }

    public init() {
    }

    // MARK: - Query

    public func item(equippedAt location: EquipPositions) -> InventoryItem? {
        items.values.first {
            $0.equippedLocation.contains(location)
        }
    }

    public func item(swapEquippedAt location: EquipPositions) -> InventoryItem? {
        guard let index = swapEquipPositions.first(where: { $0.value.contains(location) })?.key else {
            return nil
        }
        return items[index]
    }

    public func isSwapEquipped(at index: Int) -> Bool {
        swapEquipPositions[index].map({ !$0.isEmpty }) ?? false
    }

    // MARK: - List

    public mutating func reset() {
        items.removeAll()
        swapEquipPositions.removeAll()
    }

    public mutating func append(item: InventoryItem) {
        items[item.index] = item
    }

    public mutating func update(from packet: PACKET_ZC_EXTEND_BODYITEM_SIZE) {
        if packet.expansionSize >= 0 {
            expansionSize = Int(packet.expansionSize)
        }
    }

    public mutating func update(from packet: packet_itemlist_normal) {
        let items = packet.list.map(InventoryItem.init(from:))
        for item in items {
            self.items[item.index] = item
        }
    }

    public mutating func update(from packet: packet_itemlist_equip) {
        let items = packet.list.map(InventoryItem.init(from:))
        for item in items {
            self.items[item.index] = item
        }
    }

    // MARK: - Item

    public mutating func update(from packet: PACKET_ZC_ITEM_PICKUP_ACK) {
        guard packet.result == 0 else {
            return
        }

        let index = Int(packet.Index)
        let amount = Int(packet.count)

        if var item = items[index] {
            item.amount += amount
            items[index] = item
        } else {
            items[index] = InventoryItem(from: packet)
        }
    }

    public mutating func update(from packet: PACKET_ZC_USE_ITEM_ACK) {
        let usedItem = UsedItem(from: packet)
        guard usedItem.isSuccess, var item = items[usedItem.index] else {
            return
        }

        if usedItem.amount > 0 {
            item.amount = usedItem.amount
            items[usedItem.index] = item
        } else {
            items.removeValue(forKey: usedItem.index)
            swapEquipPositions.removeValue(forKey: usedItem.index)
        }
    }

    public mutating func update(from packet: PACKET_ZC_ITEM_THROW_ACK) {
        let index = Int(packet.index)
        let amount = Int(packet.count)
        guard amount > 0, var item = items[index] else {
            return
        }

        item.amount -= amount
        if item.amount > 0 {
            items[index] = item
        } else {
            items.removeValue(forKey: index)
            swapEquipPositions.removeValue(forKey: index)
        }
    }

    public mutating func update(from packet: PACKET_ZC_DELETE_ITEM_FROM_BODY) {
        let index = Int(packet.index)
        let amount = Int(packet.count)
        guard amount > 0, var item = items[index] else {
            return
        }

        item.amount -= amount
        if item.amount > 0 {
            items[index] = item
        } else {
            items.removeValue(forKey: index)
            swapEquipPositions.removeValue(forKey: index)
        }
    }

    public mutating func update(from packet: PACKET_ZC_ACK_MERGE_ITEM) {
        guard packet.reason == 0 else {
            return
        }

        items[Int(packet.index)]?.amount = Int(packet.amount)
    }

    // MARK: - Equipment

    public mutating func update(from packet: PACKET_ZC_REQ_WEAR_EQUIP_ACK) {
        guard let flag = ItemEquipAcknowledgeFlag(rawValue: Int(packet.result)), flag == .ok else {
            return
        }

        let index = Int(packet.index)
        let location = EquipPositions(rawValue: Int(packet.wearLocation))
        items[index]?.equippedLocation = location
    }

    public mutating func update(from packet: PACKET_ZC_REQ_TAKEOFF_EQUIP_ACK) {
        guard let flag = ItemEquipAcknowledgeFlag(rawValue: Int(packet.flag)), flag == .ok else {
            return
        }

        let index = Int(packet.index)
        items[index]?.equippedLocation = EquipPositions(rawValue: 0)
    }

    public mutating func update(from packet: PACKET_ZC_EQUIP_ARROW) {
        for key in items.keys where items[key]?.equippedLocation == .ammo {
            items[key]?.equippedLocation = EquipPositions(rawValue: 0)
        }

        let index = Int(packet.index)
        items[index]?.equippedLocation = .ammo
    }

    // MARK: - Swap Equipment

    public mutating func update(from packet: PACKET_ZC_SEND_SWAP_EQUIPITEM_INFO) {
        swapEquipPositions.removeAll()

        for entry in packet.items {
            let index = Int(entry.index)
            let position = EquipPositions(rawValue: Int(entry.position))
            swapEquipPositions[index] = position
        }
    }

    public mutating func update(from packet: PACKET_ZC_REQ_WEAR_SWITCHEQUIP_ADD_RESULT) {
        guard packet.flag == 0 else {
            return
        }

        let index = Int(packet.index)
        let position = EquipPositions(rawValue: Int(packet.position))
        swapEquipPositions[index] = position
    }

    public mutating func update(from packet: PACKET_ZC_REQ_WEAR_SWITCHEQUIP_REMOVE_RESULT) {
        guard packet.failure == 0 else {
            return
        }

        let index = Int(packet.index)
        swapEquipPositions.removeValue(forKey: index)
    }

    // MARK: - Modification

    public mutating func update(from packet: PACKET_ZC_CHANGE_ITEM_OPTION) {
        let index = Int(packet.index)
        guard var item = items[index] else {
            return
        }

        item.isDamaged = packet.isDamaged != 0
        item.refine = Int(packet.refiningLevel)
        item.slots = packet.slot.card.map(Int.init)
        item.options = packet.option_data.filter({ $0.index != 0 }).map(InventoryItem.Option.init(from:))
        item.grade = Int(packet.grade)
        items[index] = item
    }

    public mutating func update(from packet: PACKET_ZC_NOTIFY_BIND_ON_EQUIP) {
        items[Int(packet.index)]?.bindOnEquipType = 2
    }

    public mutating func update(from packet: PACKET_ZC_ACK_ITEMIDENTIFY) {
        guard packet.result == 0 else {
            return
        }

        items[Int(packet.index)]?.isIdentified = true
    }

    public mutating func update(from packet: PACKET_ZC_ACK_ITEMCOMPOSITION) {
        guard packet.result == 0 else {
            return
        }

        let cardIndex = Int(packet.cardIndex)
        let equipIndex = Int(packet.equipIndex)
        guard var card = items[cardIndex], var equip = items[equipIndex] else {
            return
        }

        if let slotIndex = equip.slots.firstIndex(of: 0) {
            equip.slots[slotIndex] = card.itemID
            items[equipIndex] = equip
        }

        card.amount -= 1
        if card.amount > 0 {
            items[cardIndex] = card
        } else {
            items.removeValue(forKey: cardIndex)
        }
    }

    public mutating func update(from packet: PACKET_ZC_ACK_ITEMREFINING) {
        items[Int(packet.index)]?.refine = Int(packet.value)
    }
}
