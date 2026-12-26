//
//  InventoryItem.swift
//  RagnarokModels
//
//  Created by Leon Li on 2025/4/15.
//

import RagnarokConstants
import RagnarokPackets

public struct InventoryItem: Sendable {
    public struct Option: Equatable, Hashable, Sendable {
        public var index: Int
        public var value: Int
        public var param: Int

        public init(index: Int = 0, value: Int = 0, param: Int = 0) {
            self.index = index
            self.value = value
            self.param = param
        }

        public init(from option: ItemOptions) {
            index = Int(option.index)
            value = Int(option.value)
            param = Int(option.param)
        }
    }

    public var index: Int
    public var itemID: Int
    public var type: ItemType
    public var amount: Int
    public var location: EquipPositions
    public var equippedLocation: EquipPositions
    public var slots: [Int]
    public var refine: Int
    public var isIdentified: Bool
    public var isDamaged: Bool
    public var isFavorite: Bool
    public var hireExpireDate: Int
    public var bindOnEquipType: Int
    public var spriteNumber: Int
    public var options: [InventoryItem.Option]
    public var grade: Int

    public var isUsable: Bool {
        switch type {
        case .healing, .usable, .delayconsume, .cash: true
        default: false
        }
    }

    public var isEquippable: Bool {
        switch type {
        case .weapon, .armor, .shadowgear, .petegg, .petarmor, .ammo: true
        default: false
        }
    }

    public var isEquipped: Bool {
        !equippedLocation.isEmpty && type != .card
    }

    public var isEtc: Bool {
        switch type {
        case .etc, .card: true
        default: false
        }
    }

    public init() {
        index = 0
        itemID = 0
        type = .etc
        amount = 0
        location = EquipPositions(rawValue: 0)
        equippedLocation = EquipPositions(rawValue: 0)
        slots = [0, 0, 0, 0]
        refine = 0
        isIdentified = true
        isDamaged = false
        isFavorite = false
        hireExpireDate = 0
        bindOnEquipType = 0
        spriteNumber = 0
        options = []
        grade = 0
    }

    public init(from item: NORMALITEM_INFO) {
        index = Int(item.index)
        itemID = Int(item.ITID)
        type = ItemType(rawValue: Int(item.type)) ?? .etc
        amount = Int(item.count)
        location = EquipPositions(rawValue: 0)
        equippedLocation = EquipPositions(rawValue: Int(item.WearState))
        slots = item.slot.card.map(Int.init)
        refine = 0
        isIdentified = (item.Flag & 0x01) != 0
        isDamaged = false
        isFavorite = (item.Flag & 0x02) != 0
        hireExpireDate = Int(item.HireExpireDate)
        bindOnEquipType = 0
        spriteNumber = 0
        options = []
        grade = 0
    }

    public init(from item: EQUIPITEM_INFO) {
        index = Int(item.index)
        itemID = Int(item.ITID)
        type = ItemType(rawValue: Int(item.type)) ?? .etc
        amount = 1
        location = EquipPositions(rawValue: Int(item.location))
        equippedLocation = EquipPositions(rawValue: Int(item.WearState))
        slots = item.slot.card.map(Int.init)
        refine = Int(item.RefiningLevel)
        isIdentified = (item.Flag & 0x01) != 0
        isDamaged = (item.Flag & 0x02) != 0
        isFavorite = (item.Flag & 0x04) != 0
        hireExpireDate = Int(item.HireExpireDate)
        bindOnEquipType = Int(item.bindOnEquipType)
        spriteNumber = Int(item.wItemSpriteNumber)
        options = item.option_data.filter({ $0.index != 0 }).map(InventoryItem.Option.init(from:))
        grade = Int(item.grade)
    }

    public init(from packet: PACKET_ZC_ITEM_PICKUP_ACK) {
        index = Int(packet.Index)
        itemID = Int(packet.nameid)
        type = ItemType(rawValue: Int(packet.type)) ?? .etc
        amount = Int(packet.count)
        location = EquipPositions(rawValue: Int(packet.location))
        equippedLocation = EquipPositions(rawValue: 0)
        slots = packet.slot.card.map(Int.init)
        refine = Int(packet.refiningLevel)
        isIdentified = packet.IsIdentified != 0
        isDamaged = packet.IsDamaged != 0
        isFavorite = packet.favorite != 0
        hireExpireDate = Int(packet.HireExpireDate)
        bindOnEquipType = Int(packet.bindOnEquipType)
        spriteNumber = Int(packet.look)
        options = packet.option_data.filter({ $0.index != 0 }).map(InventoryItem.Option.init(from:))
        grade = Int(packet.grade)
    }
}

extension InventoryItem: Comparable {
    public static func < (lhs: InventoryItem, rhs: InventoryItem) -> Bool {
        lhs.index < rhs.index
    }
}
