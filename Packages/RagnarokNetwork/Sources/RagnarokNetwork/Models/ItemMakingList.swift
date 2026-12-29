//
//  ItemMakingList.swift
//  RagnarokNetwork
//
//  Created by Leon Li on 2026/12/27.
//

import RagnarokPackets

public struct ItemMakingList: Equatable, Hashable, Sendable {
    public enum Kind: Equatable, Hashable, Sendable {
        case arrow
        case item(type: Int)
        case makable
    }

    public let kind: ItemMakingList.Kind
    public let itemIDs: [Int]

    public init(kind: ItemMakingList.Kind, itemIDs: [Int]) {
        self.kind = kind
        self.itemIDs = itemIDs
    }

    public init(from packet: PACKET_ZC_MAKINGARROW_LIST) {
        kind = .arrow
        itemIDs = packet.items.map { Int($0.itemId) }
    }

    public init(from packet: PACKET_ZC_MAKINGITEM_LIST) {
        kind = .item(type: Int(packet.makeItem))
        itemIDs = packet.items.map { Int($0.itemId) }
    }

    public init(from packet: PACKET_ZC_MAKABLEITEMLIST) {
        kind = .makable
        itemIDs = packet.items.map { Int($0.itemId) }
    }
}
